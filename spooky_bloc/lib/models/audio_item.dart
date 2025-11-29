// lib/models/audio_item.dart
class AudioItem {
  final int? id;
  final String assetPath;
  final String title;
  final String artist;
  final String imagePath;

  AudioItem({
    this.id,
    required this.assetPath,
    required this.title,
    required this.artist,
    required this.imagePath,
  });

  factory AudioItem.fromMap(Map<String, dynamic> map) {
    return AudioItem(
      id: map['id'] as int?,
      assetPath: map['assetPath'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      imagePath: map['imagePath'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'assetPath': assetPath,
      'title': title,
      'artist': artist,
      'imagePath': imagePath,
    };
  }
}
