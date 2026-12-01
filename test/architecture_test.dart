import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The structural rules from CLAUDE.md, checked on every `flutter test`.
void main() {
  final files = [
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f,
  ];
  String path(File f) => f.path.replaceAll(r'\', '/');
  List<String> lines(File f) => f.readAsLinesSync();

  /// `file:line: text` for every line of [scope] files matching [pattern].
  List<String> offending(RegExp pattern, {bool Function(String path)? scope, bool Function(String line)? allow}) => [
    for (final f in files)
      if (scope?.call(path(f)) ?? true)
        for (final (i, line) in lines(f).indexed)
          if (pattern.hasMatch(line) && !(allow?.call(line) ?? false)) '${path(f)}:${i + 1}: ${line.trim()}',
  ];

  bool outsideTheme(String p) => !p.contains('lib/shared/theme/') && !p.contains('lib/shared/widgets/brand/');

  test('shared/ never imports features/ or app/, features/ never import app/', () {
    expect(
      offending(RegExp(r"import 'package:jewelcase/(features|app)/"), scope: (p) => p.startsWith('lib/shared/')),
      isEmpty,
    );
    expect(offending(RegExp(r"import 'package:jewelcase/app/"), scope: (p) => p.startsWith('lib/features/')), isEmpty);
  });

  test('a feature never imports another feature\'s screens (open them with an AppRoute)', () {
    final screenImport = RegExp(r"import 'package:jewelcase/features/(\w+)/screens/");
    final found = <String>[];
    for (final f in files.where((f) => path(f).startsWith('lib/features/'))) {
      final own = path(f).split('/')[2];
      for (final line in lines(f)) {
        final m = screenImport.firstMatch(line);
        if (m != null && m[1] != own) found.add('${path(f)}: ${line.trim()}');
      }
    }
    expect(found, isEmpty);
  });

  test('files stay small', () {
    expect([
      for (final f in files)
        if (lines(f).length > 300) '${path(f)}: ${lines(f).length} lines',
    ], isEmpty);
  });

  test('one way of doing things', () {
    expect(offending(RegExp(r"package:flutter/material\.dart")), isEmpty, reason: 'import material_ui');
    expect(offending(RegExp(r'(?<![A-Za-z])Icons\.')), isEmpty, reason: 'Lucide icons only');
    expect(offending(RegExp(r'\b(showMenu|PopupMenuButton|MenuAnchor)\b')), isEmpty, reason: 'use showActionMenu');
    expect(offending(RegExp(r'(?<!\w)Slider\(')), isEmpty, reason: 'use ThinSlider');
    expect(offending(RegExp(r'Navigator\.push\(')), isEmpty, reason: 'open pages with context.open');
    expect(
      offending(RegExp(r'defaultTargetPlatform|Platform\.is'), scope: (p) => !p.startsWith('lib/shared/platform/')),
      isEmpty,
      reason: 'platform checks go through Device',
    );
    expect(
      offending(RegExp(r'SharedPreferences\.'), scope: (p) => !p.endsWith('services/preferences.dart')),
      isEmpty,
      reason: 'settings go through Preferences',
    );
  });

  test('style values come from the theme tokens', () {
    expect(
      offending(RegExp(r'Color\(0x|(?<!\w)Colors\.(?!transparent)'), scope: outsideTheme),
      isEmpty,
      reason: 'Palette',
    );
    expect(
      offending(RegExp(r'(?<!\w)Theme\.of\('), scope: outsideTheme),
      isEmpty,
      reason: 'context.colors / context.text',
    );
    expect(offending(RegExp(r'BorderRadius\.circular\(\d'), scope: outsideTheme), isEmpty, reason: 'Radii');
    expect(offending(RegExp(r'BoxShadow\('), scope: outsideTheme), isEmpty, reason: 'Shadows');
    expect(
      offending(RegExp(r'EdgeInsets\.\w+\([^)]*(?<![\w.])[1-9]\d*(\.\d+)?\b'), scope: outsideTheme),
      isEmpty,
      reason: 'Space',
    );
    expect(offending(RegExp(r'SizedBox\((width|height): [1-9]'), scope: outsideTheme), isEmpty, reason: 'Space');
    expect(
      offending(
        RegExp(r'Duration\((milli)?seconds:'),
        scope: (p) => outsideTheme(p) && _isUi(p),
        // Named constants (timeouts, debounces) are fine; animations use Motion.
        allow: (line) => line.contains('const _'),
      ),
      isEmpty,
      reason: 'Motion',
    );
  });
}

/// Widget code: where animation durations appear.
bool _isUi(String path) => !RegExp(r'lib/shared/(api|models|state|services|utils)/').hasMatch(path);
