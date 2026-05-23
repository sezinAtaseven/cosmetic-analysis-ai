// Analiz sonuçları ekranı — Coquette Tasarımı.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart'; // Fontlar eklendi
import '../core/theme.dart';
import '../models/analysis_result_model.dart';
import '../providers/analysis_provider.dart';
import '../services/api_service.dart';
import '../widgets/score_indicator.dart';
import '../widgets/ingredient_card.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  bool _isLoading = true;
  String? _error;
  AnalysisResultModel? _result;
  String? _selectedCategory;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scannedText = ModalRoute.of(context)?.settings.arguments as String?;
    if (scannedText != null && _result == null && _isLoading) {
      _analyzeText(scannedText);
    }
  }

  Future<void> _analyzeText(String text) async {
    try {
      final result = await ApiService.analyzeIngredients(
        text,
        productCategory: _selectedCategory,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });
        ref.read(analysisResultProvider.notifier).state = result;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Analiz Sonuçları', style: GoogleFonts.parisienne(fontWeight: FontWeight.bold, fontSize: 28, color: const Color(0xFF880E4F))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF880E4F)), // Koyu Pembe Geri Butonu
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.primaryPink), // Pembe yükleme çarkı
                    const SizedBox(height: 16),
                    Text('Güzellik sırları analiz ediliyor...', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.7))),
                  ],
                ),
              )
            : _error != null
                ? Center(child: Text('Hata: $_error', style: const TextStyle(color: Color(0xFFD32F2F)))) // Kırmızı Hata
                : _buildResults(),
      ),
    );
  }

  Widget _buildResults() {
    if (_result == null) return const SizedBox.shrink();
    final r = _result!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Genel puan
          Center(child: ScoreIndicator(score: r.overallScore, size: 140, strokeWidth: 12)),
          const SizedBox(height: 16),

          // Özet
          if (r.summary.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
                boxShadow: [
                  BoxShadow(color: AppTheme.primaryPink.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Text(r.summary, style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown, fontSize: 14, height: 1.5, fontStyle: FontStyle.italic)),
            ),
          const SizedBox(height: 20),

          // Organik/Sentetik bar
          _buildRatioBar(r),
          const SizedBox(height: 16),

          // Vegan + istatistikler
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statChip(r.vegan ? '🌿 Vegan' : '❌ Vegan Değil', r.vegan ? AppTheme.scoreGood : const Color(0xFFF8BBD0)),
                const SizedBox(width: 8),
                _statChip('${r.ingredients.length} Bileşen', AppTheme.primaryPink),
                if (r.unknownIngredients.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _statChip('${r.unknownIngredients.length} Bilinmeyen', const Color(0xFFFFF9C4)), // Pastel Sarı
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Alerjen uyarıları
          if (r.allergenWarnings.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFCDD2).withValues(alpha: 0.3), // Açık Pastel Kırmızı
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD32F2F).withValues(alpha: 0.5)), // Koyu kırmızı çerçeve
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 22),
                      const SizedBox(width: 8),
                      Text('Alerjen Uyarıları', style: GoogleFonts.playfairDisplay(color: const Color(0xFFD32F2F), fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...r.allergenWarnings.map((w) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $w', style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontSize: 13, fontWeight: FontWeight.w500)), // Koyu pembe metin
                  )),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Bileşen listesi Başlık
          Text('İçerik Analizi', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w600, color: const Color(0xFF880E4F))),
          const SizedBox(height: 12),
          ...r.ingredients.map((ing) => IngredientCard(ingredient: ing)),

          // Alternatif öneriler butonu
          if (r.overallScore < 2.5 || r.alternatives.isNotEmpty) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/alternatives', arguments: r.alternatives),
                icon: const Icon(Icons.auto_awesome, color: Colors.white), // Yıldız İkonu
                label: Text('Daha Temiz Alternatifler Bul', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF06292), // Canlı Pembe
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 3,
                ),
              ),
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRatioBar(AnalysisResultModel r) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🍃 Doğal ${(r.organicRatio * 100).toInt()}%', style: GoogleFonts.montserrat(color: const Color(0xFF388E3C), fontSize: 13, fontWeight: FontWeight.bold)), // Koyu Yeşil
              Text('⚗️ Sentetik ${(r.syntheticRatio * 100).toInt()}%', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.6), fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: r.organicRatio,
              minHeight: 10, // Barı biraz kalınlaştırdık
              backgroundColor: AppTheme.primaryPink.withValues(alpha: 0.2), // Arka plan açık pembe
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGreen), // Dolgu pastel yeşil
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, Color color) {
    // Rengi çok açık olanların metnini okunaklı yapmak için ayarlama
    Color textColor = color == AppTheme.scoreGood || color == AppTheme.primaryPink || color == const Color(0xFFFFF9C4) 
        ? AppTheme.textDarkBrown 
        : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color, // Kartın içi seçili renk
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.textDarkBrown.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(label, style: GoogleFonts.montserrat(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}