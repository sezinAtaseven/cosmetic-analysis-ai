/// Cilt profili kurulum ekranı — cilt tipi + alerjenler.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/constants.dart';
import '../providers/profile_provider.dart';
import '../widgets/skin_type_selector.dart';
import '../widgets/allergen_chip.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  int _step = 0; // 0 = cilt tipi, 1 = hassasiyetler
  String? _selectedSkinType;
  final Set<String> _selectedAllergens = {};
  final Set<String> _selectedConditions = {};
  bool _isLoading = false;

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);

    final allAllergies = [
      ..._selectedAllergens,
      ..._selectedConditions,
    ];

    final success = await updateUserProfile(
      skinType: _selectedSkinType ?? 'combination',
      allergies: allAllergies.toList(),
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ref.read(skinTypeProvider.notifier).state = _selectedSkinType;
        ref.read(allergiesProvider.notifier).state = allAllergies.toList();
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil kaydedilemedi, tekrar deneyin')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // İlerleme
                Row(
                  children: [
                    _stepDot(0), const SizedBox(width: 8),
                    Expanded(child: Container(height: 2, color: _step >= 1 ? AppTheme.primaryTeal : Colors.white24)),
                    const SizedBox(width: 8), _stepDot(1),
                  ],
                ),
                const SizedBox(height: 32),
                // Başlık
                Text(
                  _step == 0 ? 'Cilt Tipiniz Nedir?' : 'Hassasiyetleriniz',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  _step == 0
                      ? 'Size özel analiz için cilt tipinizi seçin'
                      : 'Alerjenlerinizi ve cilt rahatsızlıklarınızı belirtin',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 32),
                // İçerik
                Expanded(
                  child: SingleChildScrollView(
                    child: _step == 0 ? _buildSkinTypeStep() : _buildAllergensStep(),
                  ),
                ),
                const SizedBox(height: 16),
                // Butonlar
                Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step = 0),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.primaryTeal),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Geri', style: TextStyle(color: AppTheme.primaryTeal)),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                if (_step == 0) {
                                  if (_selectedSkinType != null) {
                                    setState(() => _step = 1);
                                  }
                                } else {
                                  _saveProfile();
                                }
                              },
                        child: _isLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_step == 0 ? 'Devam' : 'Tamamla'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepDot(int step) {
    final isActive = _step >= step;
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryTeal : Colors.white24,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text('${step + 1}', style: TextStyle(color: isActive ? Colors.white : Colors.white54, fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }

  Widget _buildSkinTypeStep() {
    return SkinTypeSelector(
      selected: _selectedSkinType,
      onSelected: (type) => setState(() => _selectedSkinType = type),
    );
  }

  Widget _buildAllergensStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Alerjenler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: AppConstants.commonAllergens.map((a) {
            final id = a['id']!;
            return AllergenChip(
              label: a['name']!,
              emoji: a['emoji']!,
              isSelected: _selectedAllergens.contains(id),
              onTap: () => setState(() {
                _selectedAllergens.contains(id) ? _selectedAllergens.remove(id) : _selectedAllergens.add(id);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        const Text('Cilt Rahatsızlıkları', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: AppConstants.skinConditions.map((c) {
            final id = c['id']!;
            return AllergenChip(
              label: c['name']!,
              emoji: c['emoji']!,
              isSelected: _selectedConditions.contains(id),
              onTap: () => setState(() {
                _selectedConditions.contains(id) ? _selectedConditions.remove(id) : _selectedConditions.add(id);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'Seçim yapmak zorunda değilsiniz. Daha sonra profilinizden güncelleyebilirsiniz.',
          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.4)),
        ),
      ],
    );
  }
}
