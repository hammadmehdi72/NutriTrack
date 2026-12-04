// PURPOSE:  Add or edit a meal.
// USES:     Form, image_picker, PopScope.
// STRATEGY: Validate before saving, and ask before throwing away typed changes.
// DOES:     Collects meal details and photo, then saves them.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/meal_item.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/ai_food_scanner_dialog.dart';
import '../widgets/app_image.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class MealFormScreen extends StatefulWidget {
  final MealItem? existingMeal;
  final String? initialCategory;

  const MealFormScreen({super.key, this.existingMeal, this.initialCategory});

  @override
  State<MealFormScreen> createState() => _MealFormScreenState();
}

class _MealFormScreenState extends State<MealFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _notesController;

  String _selectedCategory = 'Breakfast';
  bool _isFavorite = false;
  XFile? _selectedImageFile;
  String? _existingImageUrl;
  String? _existingLocalPath;
  bool _isSubmitting = false;
  bool _saved = false;
  late String _initialSnapshot;

  bool get _isEditing => widget.existingMeal != null;

  /// A fingerprint of everything the user can change, used to detect edits.
  String _snapshot() => [
        _nameController.text,
        _caloriesController.text,
        _proteinController.text,
        _carbsController.text,
        _fatController.text,
        _notesController.text,
        _selectedCategory,
        _isFavorite,
        _selectedImageFile?.path,
        _existingImageUrl,
      ].join('|');

  bool get _hasUnsavedChanges => !_saved && _snapshot() != _initialSnapshot;

  // Back button: ask before losing typed changes.
  /// Back button handling: ask before throwing away a half-filled form.
  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes to this meal. Leave without saving?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Editing')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _saved = true); // lets the pop go through
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    final m = widget.existingMeal;
    _nameController = TextEditingController(text: m?.name ?? '');
    _caloriesController = TextEditingController(text: m != null ? m.calories.toString() : '');
    _proteinController = TextEditingController(text: m != null && m.protein > 0 ? m.protein.toString() : '');
    _carbsController = TextEditingController(text: m != null && m.carbs > 0 ? m.carbs.toString() : '');
    _fatController = TextEditingController(text: m != null && m.fat > 0 ? m.fat.toString() : '');
    _notesController = TextEditingController(text: m?.notes ?? '');
    _selectedCategory = m?.category ?? widget.initialCategory ?? 'Breakfast';
    _isFavorite = m?.isFavorite ?? false;
    _existingImageUrl = m?.imageUrl;
    _existingLocalPath = m?.localImagePath;
    _initialSnapshot = _snapshot();
  }

  Future<void> _openAiScanner() async {
    final result = await showDialog<AiFoodResult>(
      context: context,
      builder: (ctx) => const AiFoodScannerDialog(),
    );
    if (result != null) {
      setState(() {
        _nameController.text = result.foodName;
        _caloriesController.text = result.calories.toString();
        _proteinController.text = result.protein.toString();
        _carbsController.text = result.carbs.toString();
        _fatController.text = result.fat.toString();
        _selectedCategory = result.category;
        if (result.imagePath != null) {
          _selectedImageFile = XFile(result.imagePath!);
        } else if (result.imageUrl != null) {
          _existingImageUrl = result.imageUrl;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✨ AI recognized ${result.foodName}! Form pre-filled.'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final storageService = Provider.of<StorageService>(context, listen: false);
    final picked = await storageService.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _selectedImageFile = picked;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add Meal Photo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.auto_awesome, color: AppColors.accent),
                title: const Text('AI Food Recognition Scanner'),
                subtitle: const Text('Auto-detect meal photo and estimate macros'),
                onTap: () {
                  Navigator.pop(ctx);
                  _openAiScanner();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.secondary),
                title: const Text('Choose from Device Gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_selectedImageFile != null || _existingImageUrl != null || _existingLocalPath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text('Remove Current Photo', style: TextStyle(color: Colors.redAccent)),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _selectedImageFile = null;
                      _existingImageUrl = null;
                      _existingLocalPath = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Validate, upload the photo, then add or update the meal.
  Future<void> _saveMeal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final storageService = Provider.of<StorageService>(context, listen: false);

      final userId = authService.currentUserId ?? 'guest';
      final mealId = widget.existingMeal?.id ?? const Uuid().v4();

      String? finalImageUrl = _existingImageUrl;
      String? finalLocalPath = _existingLocalPath;

      // Handle image upload if a new photo was selected
      if (_selectedImageFile != null) {
        final uploaded = await storageService.uploadMealImage(
          userId: userId,
          mealId: mealId,
          file: _selectedImageFile!,
        );
        // A Storage URL or an inline data: URL both sync through Firestore
        if (uploaded != null && (uploaded.startsWith('http') || isDataUrl(uploaded))) {
          // Replacing a photo: remove the old one from Firebase Storage
          if (_existingImageUrl != null && _existingImageUrl != uploaded) {
            await storageService.deleteImage(_existingImageUrl);
          }
          finalImageUrl = uploaded;
          finalLocalPath = null;
        } else {
          finalLocalPath = _selectedImageFile!.path;
        }
      }

      final mealItem = MealItem(
        id: mealId,
        userId: userId,
        name: _nameController.text.trim(),
        calories: int.parse(_caloriesController.text.trim()),
        protein: double.tryParse(_proteinController.text.trim()) ?? 0.0,
        carbs: double.tryParse(_carbsController.text.trim()) ?? 0.0,
        fat: double.tryParse(_fatController.text.trim()) ?? 0.0,
        category: _selectedCategory,
        imageUrl: finalImageUrl,
        localImagePath: finalLocalPath,
        notes: _notesController.text.trim(),
        isFavorite: _isFavorite,
        createdAt: widget.existingMeal?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await dbService.updateMeal(mealItem);
      } else {
        await dbService.addMeal(mealItem);
      }

      if (!mounted) return;
      _saved = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Meal updated successfully!' : 'Meal added to diary!'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving meal: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Back is always intercepted (typing doesn't rebuild the widget, so canPop
    // can't track edits). Leave straight away if nothing changed, else confirm.
    return PopScope(
      canPop: _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_hasUnsavedChanges) {
          _confirmDiscard();
        } else {
          setState(() => _saved = true);
          Navigator.pop(context);
        }
      },
      child: _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Meal' : 'Log New Meal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppColors.primary),
            onPressed: _openAiScanner,
            tooltip: 'AI Food Scanner',
          ),
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
            tooltip: 'Toggle Favorite',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // AI Fast Scanner Banner
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _openAiScanner,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Food Recognition Scanner',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryDark),
                              ),
                              Text(
                                'Snap a photo to auto-fill meal & estimated macros',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Media / Photo Section
                Center(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _showImageSourceDialog,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                      ),
                      child: _buildImagePreview(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _showImageSourceDialog,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(
                      _selectedImageFile != null || _existingImageUrl != null || _existingLocalPath != null
                          ? 'Change Photo'
                          : 'Add Meal Photo (Camera/Gallery)',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Meal Name
                CustomTextField(
                  controller: _nameController,
                  label: 'Meal Name *',
                  hint: 'e.g. Avocado Toast with Poached Egg',
                  prefixIcon: Icons.restaurant,
                  validator: (v) => AppValidators.validateRequired(v, 'Meal name'),
                ),
                const SizedBox(height: 16),

                // Category Selector
                const Text('Category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: AppConstants.mealCategories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedCategory = cat);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Nutritional Values
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _caloriesController,
                        label: 'Calories (kcal) *',
                        hint: 'e.g. 450',
                        prefixIcon: Icons.local_fire_department_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.validatePositiveNumber(v, 'Calories'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Macronutrients Row
                const Text('Macronutrients (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _proteinController,
                        label: 'Protein (g)',
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        controller: _carbsController,
                        label: 'Carbs (g)',
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        controller: _fatController,
                        label: 'Fat (g)',
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Notes
                CustomTextField(
                  controller: _notesController,
                  label: 'Notes & Recipe',
                  hint: 'Add ingredients, preparation notes, or location...',
                  prefixIcon: Icons.notes_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: _isEditing ? 'Save Changes' : 'Add to Diary',
                  isLoading: _isSubmitting,
                  icon: Icons.check_circle_outline,
                  onPressed: _saveMeal,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: kIsWeb
            ? Image.network(_selectedImageFile!.path, fit: BoxFit.cover, width: double.infinity)
            : Image.file(File(_selectedImageFile!.path), fit: BoxFit.cover, width: double.infinity),
      );
    }

    if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AppImage(_existingImageUrl, width: double.infinity),
      );
    }

    if (!kIsWeb && _existingLocalPath != null && _existingLocalPath!.isNotEmpty) {
      final file = File(_existingLocalPath!);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(file, fit: BoxFit.cover, width: double.infinity),
        );
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.camera_alt_outlined, size: 48, color: Colors.grey.shade400),
        const SizedBox(height: 8),
        Text('Tap to take photo or choose image', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
      ],
    );
  }
}
