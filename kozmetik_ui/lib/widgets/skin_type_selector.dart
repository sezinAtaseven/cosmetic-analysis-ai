/// Animasyonlu cilt tipi seçim kartları.

import 'package:flutter/material.dart';
import '../core/theme.dart';

class SkinTypeSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  const SkinTypeSelector({super.key, this.selected, required this.onSelected});

  static const _types = [
    {'key': 'dry', 'label': 'Kuru', 'icon': Icons.wb_sunny_outlined, 'emoji': '🏜️', 'desc': 'Sıkılık hissi, pullanma'},
    {'key': 'oily', 'label': 'Yağlı', 'icon': Icons.water_drop_outlined, 'emoji': '💧', 'desc': 'Parlaklık, geniş gözenekler'},
    {'key': 'combination', 'label': 'Karma', 'icon': Icons.compare_arrows, 'emoji': '🔄', 'desc': 'T-bölgesi yağlı, yanaklar kuru'},
    {'key': 'sensitive', 'label': 'Hassas', 'icon': Icons.favorite_border, 'emoji': '🌸', 'desc': 'Kızarıklık, tahriş eğilimi'},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: _types.length,
      itemBuilder: (ctx, i) {
        final type = _types[i];
        final isSelected = selected == type['key'];

        return GestureDetector(
          onTap: () => onSelected(type['key'] as String),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryTeal.withValues(alpha: 0.15)
                  : AppTheme.darkCard.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppTheme.primaryTeal : Colors.white.withValues(alpha: 0.1),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(type['emoji'] as String, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 8),
                Text(
                  type['label'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isSelected ? AppTheme.primaryTeal : Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  type['desc'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
