// Alternatif ürün önerileri ekranı — Coquette Tasarımı.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/theme.dart';
import '../models/product_model.dart';

class AlternativesScreen extends StatelessWidget {
  const AlternativesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alternatives = ModalRoute.of(context)?.settings.arguments as List<ProductModel>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Alternatif Öneriler', style: GoogleFonts.parisienne(fontWeight: FontWeight.bold, fontSize: 28, color: const Color(0xFF880E4F))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF880E4F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: alternatives.isEmpty ? _buildEmpty() : _buildList(alternatives),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(FontAwesomeIcons.faceKissWinkHeart, size: 64, color: AppTheme.primaryPink),
          const SizedBox(height: 16),
          Text('Alternatif gerekmiyor! 🎀', style: GoogleFonts.playfairDisplay(color: const Color(0xFF880E4F), fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Mevcut ürününüz yeterince temiz ve güvenli.', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.7), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildList(List<ProductModel> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length + 1,
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              'Güzelliğiniz için ${items.length} daha temiz alternatif bulduk ✨',
              style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontSize: 14, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          );
        }
        final product = items[i - 1];
        final scoreColor = AppTheme.getScoreColor(product.score);
        
        // Puan rengi açık renkse yazıyı kahverengi, koyuysa kendi rengi yapıyoruz
        final scoreTextColor = scoreColor == AppTheme.scoreGood || scoreColor == const Color(0xFFFFF9C4)
            ? AppTheme.textDarkBrown
            : scoreColor;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(color: AppTheme.primaryPink.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: scoreColor, // Arka plan doğrudan puan rengi
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: Text(
                        product.score.toStringAsFixed(1),
                        style: GoogleFonts.montserrat(color: scoreTextColor, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.textDarkBrown)),
                        const SizedBox(height: 2),
                        Text(product.brand, style: GoogleFonts.montserrat(fontSize: 13, color: AppTheme.textDarkBrown.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                ],
              ),
              if (product.keyIngredients.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: product.keyIngredients.map((k) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryPink.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.4)),
                    ),
                    child: Text(k, style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontSize: 11, fontWeight: FontWeight.w500)),
                  )).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}