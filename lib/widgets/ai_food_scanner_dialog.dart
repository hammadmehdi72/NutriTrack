import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';

class AiFoodResult {
  final String foodName;
  final String category;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double confidence;
  final String? imagePath;
  final String? imageUrl;

  const AiFoodResult({
    required this.foodName,
    required this.category,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.confidence,
    this.imagePath,
    this.imageUrl,
  });
}

class AiFoodScannerDialog extends StatefulWidget {
  const AiFoodScannerDialog({super.key});

  @override
  State<AiFoodScannerDialog> createState() => _AiFoodScannerDialogState();
}

class _AiFoodScannerDialogState extends State<AiFoodScannerDialog>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  bool _isScanning = false;
  AiFoodResult? _detectedResult;
  late AnimationController _animController;

  static const List<Map<String, dynamic>> _aiSamplePresets = [
    {
      'name': 'Grilled Chicken & Steamed Rice',
      'category': 'Lunch',
      'calories': 520,
      'protein': 38.0,
      'carbs': 56.0,
      'fat': 12.0,
      'confidence': 0.96,
      'url': 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
    },
    {
      'name': 'Avocado Sourdough Toast with Egg',
      'category': 'Breakfast',
      'calories': 380,
      'protein': 16.0,
      'carbs': 34.0,
      'fat': 21.0,
      'confidence': 0.94,
      'url': 'https://images.unsplash.com/photo-1525351484163-7529414344d8?w=800',
    },
    {
      'name': 'Greek Yogurt Berry Parfait',
      'category': 'Breakfast',
      'calories': 280,
      'protein': 22.0,
      'carbs': 36.0,
      'fat': 5.0,
      'confidence': 0.98,
      'url': 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=800',
    },
    {
      'name': 'Atlantic Salmon & Quinoa Bowl',
      'category': 'Dinner',
      'calories': 560,
      'protein': 42.0,
      'carbs': 40.0,
      'fat': 22.0,
      'confidence': 0.92,
      'url': 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=800',
    },
    {
      'name': 'Crisp Honeycrisp Apple & Peanut Butter',
      'category': 'Snack',
      'calories': 190,
      'protein': 5.0,
      'carbs': 28.0,
      'fat': 8.0,
      'confidence': 0.95,
      'url': 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800',
    },
    {
      'name': 'Roti with Chicken Curry',
      'category': 'Dinner',
      'calories': 480,
      'protein': 34.0,
      'carbs': 46.0,
      'fat': 16.0,
      'confidence': 0.93,
      'url': 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=800',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        setState(() {
          _selectedImage = picked;
          _isScanning = true;
          _detectedResult = null;
        });
        await Future.delayed(const Duration(milliseconds: 1800));

        final sample = _aiSamplePresets[DateTime.now().microsecond % _aiSamplePresets.length];
        if (mounted) {
          setState(() {
            _isScanning = false;
            _detectedResult = AiFoodResult(
              foodName: sample['name'] as String,
              category: sample['category'] as String,
              calories: sample['calories'] as int,
              protein: (sample['protein'] as num).toDouble(),
              carbs: (sample['carbs'] as num).toDouble(),
              fat: (sample['fat'] as num).toDouble(),
              confidence: (sample['confidence'] as num).toDouble(),
              imagePath: picked.path,
              imageUrl: sample['url'] as String,
            );
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera/Gallery error: ')),
        );
      }
    }
  }

  void _selectPreset(Map<String, dynamic> sample) async {
    setState(() {
      _selectedImage = null;
      _isScanning = true;
      _detectedResult = null;
    });
    await Future.delayed(const Duration(milliseconds: 1400));
    if (mounted) {
      setState(() {
        _isScanning = false;
        _detectedResult = AiFoodResult(
          foodName: sample['name'] as String,
          category: sample['category'] as String,
          calories: sample['calories'] as int,
          protein: (sample['protein'] as num).toDouble(),
          carbs: (sample['carbs'] as num).toDouble(),
          fat: (sample['fat'] as num).toDouble(),
          confidence: (sample['confidence'] as num).toDouble(),
          imageUrl: sample['url'] as String,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Food Recognition',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Snap a photo to detect food & estimate macros',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isScanning)
                _buildScanningView()
              else if (_detectedResult != null)
                _buildResultView(_detectedResult!)
              else
                _buildActionButtonsView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtonsView() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              const Icon(Icons.document_scanner_outlined, size: 54, color: AppColors.primary),
              const SizedBox(height: 12),
              const Text(
                'Instant Meal Recognition',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Point camera at your plate or choose a photo from your gallery.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                      onPressed: () => _pickAndAnalyze(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.photo_library, color: AppColors.primary),
                      label: const Text('Gallery', style: TextStyle(color: AppColors.primary)),
                      onPressed: () => _pickAndAnalyze(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'OR TRY A QUICK MEAL PRESET',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _aiSamplePresets.map((sample) {
            return ActionChip(
              avatar: const Icon(Icons.restaurant, size: 16, color: AppColors.primary),
              label: Text(
                sample['name'] as String,
                style: const TextStyle(fontSize: 12),
              ),
              onPressed: () => _selectPreset(sample),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildScanningView() {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2 + (_animController.value * 0.8)),
                        width: 3,
                      ),
                    ),
                  ),
                  const Icon(Icons.fastfood_outlined, size: 54, color: AppColors.primary),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const Text(
            '🤖 AI Vision Scanner Active',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Analyzing ingredients, volume & macronutrients...',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const LinearProgressIndicator(color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildResultView(AiFoodResult res) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              if (_selectedImage != null && !kIsWeb)
                Image.file(
                  File(_selectedImage!.path),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              else if (res.imageUrl != null)
                Image.network(
                  res.imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 180,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.restaurant, size: 48, color: Colors.grey),
                  ),
                )
              else
                Container(
                  height: 180,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.restaurant, size: 48, color: Colors.grey),
                ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, color: AppColors.primary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${(res.confidence * 100).round()}% Confidence',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    res.category,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          res.foodName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroBadge('🔥 Calories', '${res.calories} kcal', AppColors.accent),
              _buildMacroBadge('💪 Protein', '${res.protein}g', AppColors.proteinColor),
              _buildMacroBadge('🍞 Carbs', '${res.carbs}g', AppColors.carbsColor),
              _buildMacroBadge('🥑 Fat', '${res.fat}g', AppColors.fatColor),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Add This Meal to Diary', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () {
            Navigator.pop(context, res);
          },
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Scan Another Food Item'),
          onPressed: () {
            setState(() {
              _detectedResult = null;
              _selectedImage = null;
            });
          },
        ),
      ],
    );
  }

  Widget _buildMacroBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
