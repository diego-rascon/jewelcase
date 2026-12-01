import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'package:jewelcase/shared/models/json.dart';

/// Credentials in the form Subsonic token auth expects. The plain password is
/// never stored: only the salt and `md5(password + salt)` token are kept.
class ServerCredentials {
  const ServerCredentials({required this.baseUrl, required this.username, required this.salt, required this.token});

  final String baseUrl;
  final String username;
  final String salt;
  final String token;

  factory ServerCredentials.fromPassword({
    required String baseUrl,
    required String username,
    required String password,
  }) {
    final rnd = Random.secure();
    final salt = List.generate(12, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    final token = md5.convert(utf8.encode(password + salt)).toString();
    return ServerCredentials(baseUrl: normalizeUrl(baseUrl), username: username, salt: salt, token: token);
  }

  static String normalizeUrl(String url) {
    var u = url.trim();
    if (!u.startsWith(RegExp(r'https?://'))) u = 'https://$u';
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// Identifies the account, e.g. to rebuild the UI when it changes.
  String get accountKey => '$baseUrl|$username';

  Json toJson() => {'baseUrl': baseUrl, 'username': username, 'salt': salt, 'token': token};

  factory ServerCredentials.fromJson(Json j) => ServerCredentials(
    baseUrl: j['baseUrl'] as String,
    username: j['username'] as String,
    salt: j['salt'] as String,
    token: j['token'] as String,
  );
}
