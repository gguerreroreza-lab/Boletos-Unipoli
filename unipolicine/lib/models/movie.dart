import 'package:flutter/material.dart';
import '../utils/format.dart';

class Movie {
  final int id;
  final String title;
  final String synopsis;
  final String genre;
  final int durationMin;
  final String rating;
  final String? posterUrl;
  final Color colorA;
  final Color colorB;
  final String category;
  final bool isPremiere;

  const Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.genre,
    required this.durationMin,
    required this.rating,
    required this.posterUrl,
    required this.colorA,
    required this.colorB,
    required this.category,
    required this.isPremiere,
  });

  factory Movie.fromJson(Map<String, dynamic> j) => Movie(
        id: j['id'] as int,
        title: j['title'] as String,
        synopsis: (j['synopsis'] ?? '') as String,
        genre: (j['genre'] ?? '') as String,
        durationMin: (j['duration_min'] ?? 0) as int,
        rating: (j['rating'] ?? 'A') as String,
        posterUrl: j['poster_url'] as String?,
        colorA: hexToColor(j['color_a'] as String?),
        colorB: hexToColor(
          j['color_b'] as String?,
          fallback: const Color(0xFF14264F),
        ),
        category: (j['category'] ?? 'cine') as String,
        isPremiere: (j['is_premiere'] ?? false) as bool,
      );

  String get durationText =>
      durationMin > 0 ? '${durationMin ~/ 60} h ${durationMin % 60} min' : '';
}
