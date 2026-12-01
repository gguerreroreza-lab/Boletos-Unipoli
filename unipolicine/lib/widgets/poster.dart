import 'package:flutter/material.dart';
import '../models/movie.dart';

/// Póster de la película: imagen si existe `poster_url`, si no un degradado con el título.
class Poster extends StatelessWidget {
  final Movie movie;
  final double? width;
  final double height;
  final double radius;
  final double titleSize;
  final Widget? overlay;

  const Poster({
    super.key,
    required this.movie,
    required this.height,
    this.width,
    this.radius = 12,
    this.titleSize = 14,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [movie.colorA, movie.colorB],
                ),
              ),
            ),
            if (movie.posterUrl == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    movie.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: titleSize,
                    ),
                  ),
                ),
              )
            else
              Image.network(
                movie.posterUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ?overlay,
          ],
        ),
      ),
    );
  }
}