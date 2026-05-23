// Ana ekran — Coquette Tasarımı.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart'; // Coquette fontları
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Fiyonk ikonu için
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/analysis_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SafeArea(
          child: _currentTab == 0 ? _buildHome() : _buildProfile(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/camera'),
        backgroundColor: AppTheme.primaryPink, // Yumuşak Pembe Buton
        icon: const Icon(Icons.camera_alt, color: Color(0xFF880E4F)), // Koyu Pembe İkon
        label: Text('Tara', style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontWeight: FontWeight.w600)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white, // Alt bar beyaz
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(Icons.home_rounded, color: _currentTab == 0 ? const Color(0xFF880E4F) : AppTheme.primaryPink), // Koyu Pembe / Açık Pembe
              onPressed: () => setState(() => _currentTab = 0),
            ),
            const SizedBox(width: 48),
            IconButton(
              icon: Icon(Icons.person_outline, color: _currentTab == 1 ? const Color(0xFF880E4F) : AppTheme.primaryPink),
              onPressed: () => setState(() => _currentTab = 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHome() {
    final historyAsync = ref.watch(scanHistoryProvider);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Karşılama
          Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppTheme.primaryPink, width: 2), // Pembe çerçeve
                  shape: BoxShape.circle, // Yuvarlak logo
                ),
                child: const Center(
                  child: Icon(FontAwesomeIcons.ribbon, color: Color(0xFFF06292), size: 24), // Fiyonk ikonu
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Merhaba! ✨', style: GoogleFonts.parisienne(fontSize: 28, fontWeight: FontWeight.w700, color: const Color(0xFF880E4F))), // El yazısı merhaba
                    Text('Bugün güzelliğin için ne taramak istersin?', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown, fontSize: 13, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Hızlı eylem kartları
          Row(
            children: [
              Expanded(child: _quickCard('📸', 'Ürün Tara', 'Kamerayı aç', () => Navigator.pushNamed(context, '/camera'))),
              const SizedBox(width: 12),
              Expanded(child: _quickCard('✍️', 'Metin Gir', 'İçerikleri yaz', () => _showManualInput())),
            ],
          ),
          const SizedBox(height: 35),
          // Son taramalar Başlık
          Row(
            children: [
              const Icon(FontAwesomeIcons.heart, color: AppTheme.primaryPink, size: 18),
              const SizedBox(width: 8),
              Text('Son Taramalar', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w600, color: const Color(0xFF880E4F))),
            ],
          ),
          const SizedBox(height: 15),
          Expanded(
            child: historyAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history, size: 64, color: AppTheme.primaryPink),
                        const SizedBox(height: 12),
                        Text('Henüz tarama yok', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.6))),
                        const SizedBox(height: 4),
                        Text('İlk ürününüzü tarayın!', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.4), fontSize: 12)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (ctx, i) => _historyCard(items[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryPink)),
              error: (_, __) => Center(child: Text('Geçmiş yüklenemedi', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickCard(String emoji, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryPink, width: 1.5), // Pembe Çerçeve
          boxShadow: [
             BoxShadow(color: AppTheme.primaryPink.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, color: const Color(0xFF880E4F))),
            Text(subtitle, style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textDarkBrown.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(Map<String, dynamic> item) {
    final score = double.tryParse(item['overall_score']?.toString() ?? '') ?? 0;
    final scoreColor = AppTheme.getScoreColor(score);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: scoreColor, borderRadius: BorderRadius.circular(15)), // Puan kutusu yuvarlak
            child: Center(child: Text(score.toStringAsFixed(1), style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown, fontWeight: FontWeight.w700, fontSize: 14))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['product_name'] ?? 'Ürün Taraması',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, color: AppTheme.textDarkBrown, fontSize: 14),
                ),
                Text(
                  item['timestamp']?.toString().substring(0, 10) ?? '',
                  style: GoogleFonts.montserrat(fontSize: 11, color: AppTheme.textDarkBrown.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppTheme.primaryPink),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final userAsync = ref.watch(userProfileProvider);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profilim', style: GoogleFonts.parisienne(fontSize: 36, fontWeight: FontWeight.w700, color: const Color(0xFF880E4F))),
          const SizedBox(height: 24),
          userAsync.when(
            data: (user) => Column(
              children: [
                _profileTile(Icons.email_outlined, 'E-posta', user?.email ?? '-'),
                _profileTile(Icons.face, 'Cilt Tipi', user?.skinType ?? 'Belirlenmedi'),
                _profileTile(Icons.warning_amber, 'Alerjenler', user?.allergies.isEmpty == true ? 'Yok' : (user?.allergies.join(', ') ?? '-')),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryPink)),
            error: (_, __) => Center(child: Text('Profil yüklenemedi', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown))),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(authProvider.notifier).logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout, color: Color(0xFFD32F2F)), // Kırmızı çıkış
              label: Text('Çıkış Yap', style: GoogleFonts.montserrat(color: const Color(0xFFD32F2F))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFD32F2F)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), // Yuvarlak buton
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF06292), size: 22), // Pembe ikon
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.montserrat(fontSize: 12, color: AppTheme.textDarkBrown.withValues(alpha: 0.6))),
              Text(value, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, color: AppTheme.textDarkBrown)),
            ],
          ),
        ],
      ),
    );
  }

  void _showManualInput() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // Alt menü beyaz
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.primaryPink, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('İçerikleri Girin', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w600, color: const Color(0xFF880E4F))),
            const SizedBox(height: 8),
            Text('Ürünün içindekiler listesini buraya yapıştırın.', style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.7), fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 5,
              style: TextStyle(color: AppTheme.textDarkBrown),
              decoration: InputDecoration(
                hintText: 'Aqua, Glycerin, Niacinamide...', 
                hintStyle: TextStyle(color: AppTheme.primaryPink),
                filled: true,
                fillColor: AppTheme.backgroundCream,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().length > 3) {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/analysis', arguments: controller.text.trim());
                  }
                },
                child: const Text('Analiz Et'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}