// Kamera tarama ekranı — Coquette Tasarımı.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart'; // Fontlar eklendi
import '../core/theme.dart';
import '../services/ocr_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _recognizedText;
  bool _isProcessing = false;
  File? _capturedImage;

  Future<void> _captureImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() {
        _isProcessing = true;
        _capturedImage = File(image.path);
      });

      final text = await OcrService.recognizeTextFromFile(image.path);

      setState(() {
        _recognizedText = text;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}', style: const TextStyle(color: Colors.white)),
            backgroundColor: const Color(0xFFD32F2F), // Kırmızı Hata
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ürün Tara', style: GoogleFonts.parisienne(fontWeight: FontWeight.bold, fontSize: 28)), // Zarif Başlık
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF880E4F)), // Pembe Geri Butonu
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SafeArea(
          child: _recognizedText != null ? _buildResultView() : _buildCaptureView(),
        ),
      ),
    );
  }

  Widget _buildCaptureView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // İkon ve açıklama (Pembe Yuvarlak İçinde)
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryPink, width: 3),
              boxShadow: [
                BoxShadow(color: AppTheme.primaryPink.withValues(alpha: 0.3), blurRadius: 15, spreadRadius: 5),
              ],
            ),
            child: _isProcessing
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryPink))
                : const Icon(Icons.document_scanner_outlined, size: 56, color: Color(0xFFF06292)), // Pembe Tarayıcı İkonu
          ),
          const SizedBox(height: 28),
          Text(
            'İçerikleri Tarayın',
            style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF880E4F)), // Koyu Pembe Başlık
          ),
          const SizedBox(height: 8),
          Text(
            'Kozmetik ürünün arka yüzündeki içindekiler listesini\nkamera ile çekin veya galeriden seçin.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown.withValues(alpha: 0.7), height: 1.5), // Kahverengi Açıklama
          ),
          const SizedBox(height: 48),
          // Kamera butonu
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: _isProcessing ? null : () => _captureImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt, color: Color(0xFF880E4F)),
              label: Text('Kamerayı Aç', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink, // Pembe Buton
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Galeri butonu
          SizedBox(
            width: double.infinity, height: 52,
            child: OutlinedButton.icon(
              onPressed: _isProcessing ? null : () => _captureImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, color: Color(0xFF880E4F)),
              label: Text('Galeriden Seç', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: const Color(0xFF880E4F))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF880E4F), width: 1.5), // Koyu Pembe Çerçeve
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), // Yuvarlak köşeler
                backgroundColor: Colors.white.withValues(alpha: 0.5), // Yarı saydam beyaz
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Çekilen görsel
          if (_capturedImage != null)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primaryPink, width: 2), // Pembe Çerçeve
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(_capturedImage!, height: 150, width: double.infinity, fit: BoxFit.cover),
              ),
            ),
          const SizedBox(height: 20),
          Text('Tanınan Metin:', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF880E4F))),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryPink.withValues(alpha: 0.5)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _recognizedText!.isEmpty ? 'Metin tanınamadı. Lütfen tekrar deneyin.' : _recognizedText!,
                  style: GoogleFonts.montserrat(color: AppTheme.textDarkBrown, height: 1.5, fontSize: 14), // Kahverengi Metin
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Butonlar
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _recognizedText = null;
                    _capturedImage = null;
                  }),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF880E4F), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text('Tekrar Çek', style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _recognizedText!.isEmpty
                      ? null
                      : () => Navigator.pushNamed(context, '/analysis', arguments: _recognizedText),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppTheme.primaryPink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text('Analiz Et →', style: GoogleFonts.montserrat(color: const Color(0xFF880E4F), fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}