import 'package:jewelcase/shared/models/json.dart';

/// A Navidrome library.
class MusicFolder {
  const MusicFolder({required this.id, required this.name});

  final String id;
  final String name;

  factory MusicFolder.fromJson(Json j) => MusicFolder(id: '${j['id']}', name: jsonString(j['name']) ?? 'Library');
}
