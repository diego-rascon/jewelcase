import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app's sections: the sidebar items on desktop, the tabs on phones.
enum Destination {
  home('Home', LucideIcons.house),
  search('Search', LucideIcons.search),
  albums('Albums', LucideIcons.disc3),
  artists('Artists', LucideIcons.user),
  songs('Songs', LucideIcons.music),
  genres('Genres', LucideIcons.tags),
  playlists('Playlists', LucideIcons.listMusic),

  /// Phone-only tab with an overview of albums, artists, songs, genres and playlists.
  library('Library', LucideIcons.libraryBig);

  const Destination(this.label, this.icon);

  final String label;
  final IconData icon;

  /// The phone tabs.
  static const tabs = [home, search, library];

  /// The sections the phone library tab stands in for.
  static const libraryTabs = [albums, artists, songs, genres, playlists];
}
