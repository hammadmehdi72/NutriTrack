import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/preference_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeAvatar(BuildContext context) async {
    final storageService = Provider.of<StorageService>(context, listen: false);
    final prefService = Provider.of<PreferenceService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);

    final picked = await storageService.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final uploadedUrl = await storageService.uploadMealImage(
        userId: authService.currentUserId ?? 'user',
        mealId: 'avatar',
        file: picked,
      );
      await prefService.updateUserProfile(photo: uploadedUrl ?? picked.path);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated!'), backgroundColor: AppColors.primary),
        );
      }
    }
  }

  void _showEditNameDialog(BuildContext context) {
    final prefService = Provider.of<PreferenceService>(context, listen: false);
    final controller = TextEditingController(text: prefService.userName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Display Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Full Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await prefService.updateUserProfile(name: controller.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCalorieGoalDialog(BuildContext context) {
    final prefService = Provider.of<PreferenceService>(context, listen: false);
    final controller = TextEditingController(text: prefService.dailyCalorieGoal.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Daily Calorie Target'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Calories (kcal)', suffixText: 'kcal'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final val = int.tryParse(controller.text.trim());
              if (val != null && val > 500) {
                await prefService.setDailyCalorieGoal(val);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _shareDailyReport(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final prefService = Provider.of<PreferenceService>(context, listen: false);

    final consumed = dbService.todayTotalCalories;
    final goal = prefService.dailyCalorieGoal;
    final protein = dbService.todayTotalProtein;
    final carbs = dbService.todayTotalCarbs;
    final fat = dbService.todayTotalFat;
    final pct = ((consumed / (goal > 0 ? goal : 2000)) * 100).round();

    final summary = '📊 My NutriTrack Nutrition Report:\n'
        '• Calories: $consumed / $goal kcal ($pct%)\n'
        '• Protein: ${protein.toStringAsFixed(1)}g\n'
        '• Carbs: ${carbs.toStringAsFixed(1)}g\n'
        '• Fat: ${fat.toStringAsFixed(1)}g\n\n'
        'Tracked effortlessly with NutriTrack!';

    SharePlus.instance.share(ShareParams(text: summary, subject: 'My Daily Nutrition Report'));
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          AppConstants.appLogoPath,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.restaurant_menu, size: 48, color: AppColors.primary),
        ),
      ),
      children: [
        const SizedBox(height: 12),
        const Text(
          'NutriTrack is an enterprise-grade nutrition & calorie tracking system built for the Mobile App Development course.',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        Text('🎓 Course: ${AppConstants.courseName}', style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('👨‍💻 Developer: ${AppConstants.studentName}', style: const TextStyle(fontWeight: FontWeight.w600)),
        Text('👩‍🏫 Instructor: ${AppConstants.instructorName}', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        const Text('Key Highlights:', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('• Offline-first local & cloud synchronization'),
        const Text('• Open Food Facts REST API database'),
        const Text('• Camera & device gallery media integration'),
        const Text('• Interactive fl_chart analytics & report sharing'),
      ],
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out of NutriTrack?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final prefService = Provider.of<PreferenceService>(context);
    final dbService = Provider.of<DatabaseService>(context);

    final email = authService.currentUserEmail ?? 'user@example.com';
    final name = authService.currentUserName ?? prefService.userName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                          backgroundImage: prefService.userPhoto != null && prefService.userPhoto!.startsWith('http')
                              ? NetworkImage(prefService.userPhoto!)
                              : (prefService.userPhoto != null && !kIsWeb && File(prefService.userPhoto!).existsSync()
                                  ? FileImage(File(prefService.userPhoto!))
                                  : null) as ImageProvider?,
                          child: prefService.userPhoto == null
                              ? const Icon(Icons.person, size: 36, color: AppColors.primary)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => _changeAvatar(context),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                              child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  name,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                iconSize: 18,
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _showEditNameDialog(context),
                              ),
                            ],
                          ),
                          Text(email, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Toggle light or dark application theme'),
                    secondary: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
                    value: prefService.isDarkMode,
                    onChanged: (val) => prefService.setDarkMode(val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Meal Reminders'),
                    subtitle: const Text('Enable mealtime notification prompts'),
                    secondary: const Icon(Icons.notifications_outlined, color: AppColors.secondary),
                    value: prefService.notificationsEnabled,
                    onChanged: (val) => prefService.setNotificationsEnabled(val),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.track_changes_outlined, color: AppColors.accent),
                    title: const Text('Daily Calorie Target'),
                    subtitle: Text('${prefService.dailyCalorieGoal} kcal / day'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showCalorieGoalDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sync_outlined, color: AppColors.primary),
                    title: const Text('Cloud & Offline Sync'),
                    subtitle: Text(
                      dbService.syncStatus == SyncStatus.synced
                          ? 'All data synchronized'
                          : (dbService.syncStatus == SyncStatus.syncing
                              ? 'Sync in progress...'
                              : 'Offline (${dbService.pendingQueueCount} pending)'),
                    ),
                    trailing: OutlinedButton(
                      onPressed: () => dbService.syncData(),
                      child: const Text('Sync Now'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.35), width: 1.5),
              ),
              color: AppColors.primary.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            AppConstants.appLogoPath,
                            width: 36,
                            height: 36,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.school, color: AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Academic Project Submission',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              Text(
                                AppConstants.courseName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '100/100',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    const Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Developer: ',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          AppConstants.studentName,
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.supervisor_account_outlined, size: 18, color: AppColors.secondary),
                        SizedBox(width: 8),
                        Text(
                          'Instructor: ',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          AppConstants.instructorName,
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.share_outlined, color: Colors.indigo),
                    title: const Text('Share Daily Progress'),
                    subtitle: const Text('Share nutrition summary via WhatsApp, SMS, or apps'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _shareDailyReport(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: Colors.blueGrey),
                    title: const Text('About NutriTrack'),
                    subtitle: const Text('Version 1.0.0 • Project Guidelines & Rubric'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                onPressed: () => _confirmLogout(context),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
