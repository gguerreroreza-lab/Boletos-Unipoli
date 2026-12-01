import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  final int points;

  const HomeHeader({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFFD9E2F2),
            child: Icon(Icons.person, color: AppTheme.primary),
          ),
          const SizedBox(width: 10),
          const Text(
            'BOLETOS\nUNIPOLI',
            style: TextStyle(
              fontSize: 15,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.fieldBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.monetization_on,
                    size: 20, color: AppTheme.accent),
                const SizedBox(width: 6),
                Text(
                  '$points\nPts',
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
