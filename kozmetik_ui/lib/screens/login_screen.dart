// Giriş / Kayıt ekranı — Coquette Tasarımı.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart'; // Fontlar için
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Fiyonk ikonu için
import '../core/theme.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(bool isLogin) async {
    if (!_formKey.currentState!.validate()) return;
    final auth = ref.read(authProvider.notifier);
    bool success;

    if (isLogin) {
      success = await auth.login(_emailController.text, _passwordController.text);
    } else {
      success = await auth.register(
        _emailController.text,
        _passwordController.text,
        phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
      );
    }

    if (success && mounted) {
      Navigator.pushReplacementNamed(
        context,
        isLogin ? '/home' : '/profile-setup',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);
    final isLoading = authState == AuthState.loading;

    return Scaffold(
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 60),
                // --- COQUETTE LOGO ALANI ---
                Column(
                  children: [
                    const Icon(
                      FontAwesomeIcons.ribbon, // Zarif Fiyonk
                      color: Color(0xFFF06292),
                      size: 45,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Kozmetik Analiz',
                      style: GoogleFonts.parisienne(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF880E4F), // Koyu Pembe
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Ürün içeriklerini tarayın, güzelliğinizi koruyun.',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: AppTheme.textDarkBrown.withValues(alpha: 0.7), // Yumuşak Kahverengi
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                // --- TAB BAR (Giriş / Kayıt Geçişi) ---
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6), // Şeffaf Beyaz Kutu
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.3)),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppTheme.primaryPink, // Pembe seçili arka plan
                      borderRadius: BorderRadius.circular(30),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: const Color(0xFF880E4F), // Seçili yazılar koyu pembe
                    unselectedLabelColor: AppTheme.textDarkBrown.withValues(alpha: 0.5), // Seçili olmayanlar kahverengi
                    labelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Giriş Yap'),
                      Tab(text: 'Kayıt Ol'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // --- FORM ALANI ---
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: AppTheme.textDarkBrown), // Yazılan metin kahverengi
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                        ),
                        validator: (v) => v == null || !v.contains('@') ? 'Geçerli e-posta girin' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: TextStyle(color: AppTheme.textDarkBrown), // Yazılan metin kahverengi
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: const Color(0xFFF06292), // Göz ikonu pembe
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 6 ? 'En az 6 karakter' : null,
                      ),
                      // Telefon alanı sadece kayıt sekmesinde
                      AnimatedBuilder(
                        animation: _tabController,
                        builder: (ctx, _) {
                          if (_tabController.index == 0) return const SizedBox.shrink();
                          return Column(
                            children: [
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                style: TextStyle(color: AppTheme.textDarkBrown), // Yazılan metin kahverengi
                                decoration: const InputDecoration(
                                  labelText: 'Telefon (opsiyonel)',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      // Hata mesajı alanı
                      if (authState == AuthState.error)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.scoreBad.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: AppTheme.scoreBad),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Color(0xFFD32F2F), size: 18), // Koyu Kırmızı Hata
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authNotifier.errorMessage ?? 'Bir hata oluştu',
                                    style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 13), // Koyu Kırmızı Metin
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // --- GÖNDER BUTONU ---
                      AnimatedBuilder(
                        animation: _tabController,
                        builder: (ctx, _) {
                          return SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : () => _handleSubmit(_tabController.index == 0),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 22, height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF880E4F)), // Yükleniyor halkası koyu pembe
                                    )
                                  : Text(_tabController.index == 0 ? 'Giriş Yap' : 'Kayıt Ol'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}