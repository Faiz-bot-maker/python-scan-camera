import 'dart:convert';
import 'dart:typed_data';

class Album {
  final String judul;
  final String? catatan;
  final Uint8List? imageBytes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Album({
    required this.judul,
    this.catatan,
    this.imageBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Album copyWith({
    String? judul,
    String? catatan,
    Uint8List? imageBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Album(
      judul: judul ?? this.judul,
      catatan: catatan ?? this.catatan,
      imageBytes: imageBytes ?? this.imageBytes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'catatan': catatan,
      'imageBase64': imageBytes != null ? base64Encode(imageBytes!) : null,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Album.fromMap(Map<String, dynamic> map) {
    final imageBase64 = map['imageBase64'] as String?;
    Uint8List? bytes;
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        bytes = base64Decode(imageBase64);
      } catch (_) {
        bytes = null;
      }
    }
    return Album(
      judul: map['judul'] as String,
      catatan: map['catatan'] as String?,
      imageBytes: bytes,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
