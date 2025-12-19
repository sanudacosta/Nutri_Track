import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../shared/presentation/providers/user_provider.dart';
import '../../../shared/data/models/user_profile_model.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final String section; // 'personal', 'goals', 'preferences'
  
  const EditProfileScreen({super.key, required this.section});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  
  // Personal info controllers
  late TextEditingController _nameController;
  String _selectedGender = 'male';
  DateTime? _selectedDOB;
  
  // Measurements controllers
  late TextEditingController _heightController;
  late TextEditingController _currentWeightController;
  late TextEditingController _targetWeightController;
  String _selectedActivityLevel = 'moderately_active';
  String _selectedGoal = 'maintain';
  
  // Goals controllers
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  
  // Preferences
  List<String> _selectedPreferences = [];
  
  final List<String> _activityLevels = [
    'sedentary',
    'lightly_active',
    'moderately_active',
    'very_active',
    'extra_active',
  ];
  
  final List<String> _goals = ['lose', 'maintain', 'gain'];
  
  final List<String> _allPreferences = [
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Dairy-Free',
    'Keto',
    'Paleo',
    'Low-Carb',
    'High-Protein',
    'Low-Sodium',
    'No Nuts',
  ];
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _heightController = TextEditingController();
    _currentWeightController = TextEditingController();
    _targetWeightController = TextEditingController();
    _caloriesController = TextEditingController();
    _proteinController = TextEditingController();
    _carbsController = TextEditingController();
    _fatController = TextEditingController();
    
    // Load current data after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentData();
    });
  }
  
  void _loadCurrentData() {
    final profile = ref.read(userProfileStreamProvider).valueOrNull;
    if (profile != null) {
      setState(() {
        _nameController.text = profile.displayName;
        // Normalize gender to lowercase and ensure it's a valid option
        final gender = (profile.gender ?? 'male').toLowerCase();
        _selectedGender = ['male', 'female', 'other'].contains(gender) ? gender : 'male';
        _selectedDOB = profile.dateOfBirth;
        _heightController.text = profile.heightCm?.toString() ?? '';
        _currentWeightController.text = profile.currentWeightKg?.toString() ?? '';
        _targetWeightController.text = profile.targetWeightKg?.toString() ?? '';
        // Normalize activity level
        final activity = (profile.activityLevel ?? 'moderately_active').toLowerCase();
        _selectedActivityLevel = _activityLevels.contains(activity) ? activity : 'moderately_active';
        // Normalize weight goal
        final goal = (profile.weightGoal ?? 'maintain').toLowerCase();
        _selectedGoal = _goals.contains(goal) ? goal : 'maintain';
        _caloriesController.text = profile.dailyCalorieGoal?.toString() ?? '';
        _proteinController.text = profile.proteinGoalG?.toString() ?? '';
        _carbsController.text = profile.carbsGoalG?.toString() ?? '';
        _fatController.text = profile.fatGoalG?.toString() ?? '';
        _selectedPreferences = List<String>.from(profile.dietaryPreferences ?? []);
      });
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _currentWeightController.dispose();
    _targetWeightController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }
  
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    final currentProfile = ref.read(userProfileStreamProvider).valueOrNull;
    if (currentProfile == null) {
      setState(() => _isSaving = false);
      return;
    }
    
    UserProfileModel updatedProfile;
    
    switch (widget.section) {
      case 'personal':
        updatedProfile = currentProfile.copyWith(
          displayName: _nameController.text,
          gender: _selectedGender,
          dateOfBirth: _selectedDOB,
          heightCm: double.tryParse(_heightController.text),
          currentWeightKg: double.tryParse(_currentWeightController.text),
          updatedAt: DateTime.now(),
        );
        break;
      case 'goals':
        updatedProfile = currentProfile.copyWith(
          targetWeightKg: double.tryParse(_targetWeightController.text),
          activityLevel: _selectedActivityLevel,
          weightGoal: _selectedGoal,
          dailyCalorieGoal: int.tryParse(_caloriesController.text),
          proteinGoalG: int.tryParse(_proteinController.text),
          carbsGoalG: int.tryParse(_carbsController.text),
          fatGoalG: int.tryParse(_fatController.text),
          updatedAt: DateTime.now(),
        );
        break;
      case 'preferences':
        updatedProfile = currentProfile.copyWith(
          dietaryPreferences: _selectedPreferences,
          updatedAt: DateTime.now(),
        );
        break;
      default:
        updatedProfile = currentProfile;
    }
    
    final success = await ref.read(userStateProvider.notifier).updateProfile(updatedProfile);
    
    setState(() => _isSaving = false);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    
    String title;
    String subtitle;
    IconData icon;
    
    switch (widget.section) {
      case 'personal':
        title = 'Personal Info';
        subtitle = 'Update your details';
        icon = Icons.person_outline;
        break;
      case 'goals':
        title = 'Goals & Targets';
        subtitle = 'Manage your fitness goals';
        icon = Icons.flag_outlined;
        break;
      case 'preferences':
        title = 'Preferences';
        subtitle = 'Set dietary preferences';
        icon = Icons.restaurant_menu;
        break;
      default:
        title = 'Edit Profile';
        subtitle = 'Update your information';
        icon = Icons.edit;
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ).animate().fadeIn(),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().fadeIn(delay: 100.ms),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ).animate().fadeIn(delay: 200.ms).scale(),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.paddingLG),
                children: [
                  if (widget.section == 'personal') ..._buildPersonalInfoFields(),
                  if (widget.section == 'goals') ..._buildGoalsFields(),
                  if (widget.section == 'preferences') ..._buildPreferencesFields(),
                  
                  const SizedBox(height: 32),
                  
                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.6),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPersonalInfoFields() {
    return [
      // Name
      _buildTextField(
        controller: _nameController,
        label: 'Display Name',
        hint: 'Enter your name',
        icon: Icons.person_outline,
        delay: 200,
      ),
      const SizedBox(height: 16),
      
      // Gender
      _buildDropdownField(
        label: 'Gender',
        value: _selectedGender,
        items: ['male', 'female', 'other'],
        itemLabels: ['Male', 'Female', 'Other'],
        icon: Icons.wc,
        onChanged: (value) => setState(() => _selectedGender = value ?? 'male'),
        delay: 300,
      ),
      const SizedBox(height: 16),
      
      // Date of Birth
      _buildDateField(
        label: 'Date of Birth',
        value: _selectedDOB,
        icon: Icons.cake_outlined,
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: _selectedDOB ?? DateTime(1990, 1, 1),
            firstDate: DateTime(1920),
            lastDate: DateTime.now(),
          );
          if (date != null) {
            setState(() => _selectedDOB = date);
          }
        },
        delay: 400,
      ),
      const SizedBox(height: 16),
      
      // Height
      _buildTextField(
        controller: _heightController,
        label: 'Height',
        hint: 'Your height',
        icon: Icons.height,
        suffix: 'cm',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
        delay: 500,
      ),
      const SizedBox(height: 16),
      
      // Current Weight
      _buildTextField(
        controller: _currentWeightController,
        label: 'Current Weight',
        hint: 'Your current weight',
        icon: Icons.monitor_weight_outlined,
        suffix: 'kg',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
        delay: 600,
      ),
    ];
  }

  List<Widget> _buildGoalsFields() {
    return [
      // Target Weight
      _buildTextField(
        controller: _targetWeightController,
        label: 'Target Weight',
        hint: 'Your goal weight',
        icon: Icons.flag_outlined,
        suffix: 'kg',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
        delay: 200,
      ),
      const SizedBox(height: 16),
      
      // Activity Level
      _buildDropdownField(
        label: 'Activity Level',
        value: _selectedActivityLevel,
        items: _activityLevels,
        itemLabels: ['Sedentary', 'Lightly Active', 'Moderately Active', 'Very Active', 'Extra Active'],
        icon: Icons.directions_run,
        onChanged: (value) => setState(() => _selectedActivityLevel = value ?? 'moderately_active'),
        delay: 300,
      ),
      const SizedBox(height: 16),
      
      // Weight Goal
      _buildDropdownField(
        label: 'Weight Goal',
        value: _selectedGoal,
        items: _goals,
        itemLabels: ['Lose Weight', 'Maintain Weight', 'Gain Weight'],
        icon: Icons.trending_up,
        onChanged: (value) => setState(() => _selectedGoal = value ?? 'maintain'),
        delay: 400,
      ),
      const SizedBox(height: 24),
      
      Text(
        'Daily Nutrition Goals',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
      ).animate().fadeIn(delay: 450.ms),
      const SizedBox(height: 16),
      
      // Calories
      _buildTextField(
        controller: _caloriesController,
        label: 'Daily Calories',
        hint: 'Calorie goal',
        icon: Icons.local_fire_department_outlined,
        suffix: 'kcal',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        delay: 500,
      ),
      const SizedBox(height: 16),
      
      // Macros Row
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              controller: _proteinController,
              label: 'Protein',
              hint: '',
              icon: Icons.fitness_center,
              suffix: 'g',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              delay: 550,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _carbsController,
              label: 'Carbs',
              hint: '',
              icon: Icons.bakery_dining,
              suffix: 'g',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              delay: 600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              controller: _fatController,
              label: 'Fat',
              hint: '',
              icon: Icons.opacity,
              suffix: 'g',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              delay: 650,
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildPreferencesFields() {
    return [
      Text(
        'Select your dietary preferences:',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey.shade700,
            ),
      ).animate().fadeIn(delay: 200.ms),
      const SizedBox(height: 16),
      
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _allPreferences.asMap().entries.map((entry) {
          final pref = entry.value;
          final isSelected = _selectedPreferences.contains(pref);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedPreferences.remove(pref);
                } else {
                  _selectedPreferences.add(pref);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.primaryGradient : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.shade300,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(Icons.check, size: 16, color: Colors.white),
                    ),
                  Text(
                    pref,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 250 + entry.key * 50));
        }).toList(),
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? suffix,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    required int delay,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(
        fontSize: 16,
        color: Colors.grey.shade800,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        suffixText: suffix,
        suffixStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: AppTheme.primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1, end: 0);
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required List<String> itemLabels,
    required IconData icon,
    required Function(String?) onChanged,
    required int delay,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: Colors.white,
      style: TextStyle(
        fontSize: 16,
        color: Colors.grey.shade800,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        prefixIcon: Icon(icon, color: AppTheme.primaryColor),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
      items: items.asMap().entries.map((entry) {
        return DropdownMenuItem(
          value: entry.value,
          child: Text(
            itemLabels[entry.key],
            style: TextStyle(
              color: Colors.grey.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1, end: 0);
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required IconData icon,
    required VoidCallback onTap,
    required int delay,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value != null
                        ? '${value.day}/${value.month}/${value.year}'
                        : 'Select date',
                    style: TextStyle(
                      fontSize: 16,
                      color: value != null ? Colors.grey.shade800 : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.calendar_today, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.1, end: 0);
  }
}
