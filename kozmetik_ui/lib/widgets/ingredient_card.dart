import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ingredient_model.dart';
import '../core/theme.dart';

class IngredientCard extends StatelessWidget {
  final IngredientModel ingredient;
  final VoidCallback? onTap;

  const IngredientCard({super.key, required this.ingredient, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scoreColor = AppTheme.getScoreColor(ingredient.score);

    return GestureDetector(
      onTap: onTap ?? () => _showDetailSheet(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8), // Hafif şeffaf beyaz
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: ingredient.isFlagged ? AppTheme.scoreBad : AppTheme.primaryPink.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Puan badge
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: scoreColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  ingredient.score.toStringAsFixed(1),
                  style: GoogleFonts.montserrat(
                    color: AppTheme.textDarkBrown, // Kahverengi puan
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // İsim ve kategori
            // İsim ve kategori kısmını şu şekilde değiştir:
Expanded(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        ingredient.inciName,
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: const Color(0xFF4A148C), // Daha koyu, daha belirgin bir mor/kahve tonu
        ),
      ),
      const SizedBox(height: 4),
      // İşte sihirli dokunuş: Yazıyı biraz daha koyu ve belirgin yaptık
      Text(
        ingredient.categories.join(' • '),
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w500, // Yazıyı biraz kalınlaştırdık
          color: const Color(0xFF880E4F).withValues(alpha: 0.8), // Koyu pembe/vişne tonu
        ),
      ),
    ],
  ),
),
            // İkonlar
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ingredient.isFlagged)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 18),
                  ),
                if (ingredient.allergen)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(Icons.healing, color: Color(0xFFFBC02D), size: 18),
                  ),
                if (ingredient.organic)
                  const Icon(Icons.eco, color: Color(0xFF388E3C), size: 18),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: AppTheme.primaryPink, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.primaryPink, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text(ingredient.inciName, style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF880E4F))),
            const SizedBox(height: 12),
            Text(ingredient.description, style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown, fontSize: 14, height: 1.5)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}