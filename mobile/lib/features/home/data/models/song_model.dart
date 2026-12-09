import 'package:flutter/material.dart';

/// Mirrors the backend `SongFeedItem` JSON shape
/// (api/internal/mobile/song/model.go).
class Song {
  final int id;
  final String title;
  final String artist;
  final String audioUrl;
  final String? coverUrl;
  final int durationSeconds;
  final String category;
  final int playCount;
  final int likeCount;
  final bool liked;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioUrl,
    required this.coverUrl,
    required this.durationSeconds,
    required this.category,
    required this.playCount,
    required this.likeCount,
    required this.liked,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] as int,
      title: (json['title'] as String? ?? '').trim(),
      artist: json['artist'] as String? ?? '',
      audioUrl: json['audio_url'] as String? ?? '',
      coverUrl: json['cover_url'] as String?,
      durationSeconds: json['duration_seconds'] as int? ?? 0,
      category: json['category'] as String? ?? '',
      playCount: json['play_count'] as int? ?? 0,
      likeCount: json['like_count'] as int? ?? 0,
      liked: json['liked'] as bool? ?? false,
    );
  }

  Song copyWith({bool? liked, int? likeCount}) {
    return Song(
      id: id,
      title: title,
      artist: artist,
      audioUrl: audioUrl,
      coverUrl: coverUrl,
      durationSeconds: durationSeconds,
      category: category,
      playCount: playCount,
      likeCount: likeCount ?? this.likeCount,
      liked: liked ?? this.liked,
    );
  }

  /// "3:40" style duration text (matches the old mock UI).
  String get durationText {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get fullAudioUrl {
    if (audioUrl.startsWith('http')) return audioUrl;
    return 'http://127.0.0.1:5000$audioUrl';
  }

  /// Full cover image URL — same relative-path issue as audioUrl.
  String? get fullCoverUrl {
    if (coverUrl == null || coverUrl!.isEmpty) return null;
    if (coverUrl!.startsWith('http')) return coverUrl;
    return 'http://127.0.0.1:5000$coverUrl';
  }

  /// Deterministic fallback color (used only when the cover image
  /// fails to load), picked from the id so it stays stable per song.
  Color get fallbackColor {
    const palette = [
      Color(0xFF6C63FF),
      Color(0xFFEF476F),
      Color(0xFF264653),
      Color(0xFFF4A261),
      Color(0xFF2A9D8F),
      Color(0xFF7B2CBF),
      Color(0xFFE76F51),
      Color(0xFF457B9D),
      Color(0xFF6A4C93),
      Color(0xFF386641),
    ];
    return palette[id % palette.length];
  }
}
