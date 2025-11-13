import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  ThemeMode _selectedThemeMode = ThemeMode.system;
  Color _selectedPrimaryColor = AppTheme.primaryColor;
  double _fontSize = 16.0;
  bool _enableAnimations = true;
  bool _enableHapticFeedback = true;

  final List<Color> _availableColors = [
    const Color(0xFF2E7D32), // Green (default)
    const Color(0xFF1976D2), // Blue
    const Color(0xFF7B1FA2), // Purple
    const Color(0xFFD32F2F), // Red
    const Color(0xFFE64A19), // Deep Orange
    const Color(0xFF455A64), // Blue Grey
    const Color(0xFF5D4037), // Brown
    const Color(0xFF424242), // Grey
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات المظهر'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Theme Mode Section
            _buildSection(
              title: 'وضع المظهر',
              children: [
                _buildThemeModeCard(
                  title: 'فاتح',
                  subtitle: 'مظهر فاتح دائماً',
                  icon: Icons.light_mode,
                  mode: ThemeMode.light,
                ),
                _buildThemeModeCard(
                  title: 'داكن',
                  subtitle: 'مظهر داكن دائماً',
                  icon: Icons.dark_mode,
                  mode: ThemeMode.dark,
                ),
                _buildThemeModeCard(
                  title: 'تلقائي',
                  subtitle: 'حسب إعدادات النظام',
                  icon: Icons.auto_mode,
                  mode: ThemeMode.system,
                ),
              ],
            ),

            // Color Theme Section
            _buildSection(
              title: 'لون التطبيق',
              children: [
                Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اختر اللون الأساسي',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _availableColors.map((color) {
                            final isSelected =
                                color.value == _selectedPrimaryColor.value;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPrimaryColor = color;
                                });
                              },
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.black, width: 3)
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 24,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Font Size Section
            _buildSection(
              title: 'حجم الخط',
              children: [
                Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'حجم الخط',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${_fontSize.round()}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Slider(
                          value: _fontSize,
                          min: 12.0,
                          max: 24.0,
                          divisions: 12,
                          activeColor: AppTheme.primaryColor,
                          onChanged: (value) {
                            setState(() {
                              _fontSize = value;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'نص تجريبي بحجم الخط المحدد',
                          style: TextStyle(fontSize: _fontSize),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Accessibility Section
            _buildSection(
              title: 'إمكانية الوصول',
              children: [
                _buildSwitchTile(
                  title: 'الحركات والانتقالات',
                  subtitle: 'تفعيل الحركات المتحركة',
                  value: _enableAnimations,
                  onChanged: (value) {
                    setState(() {
                      _enableAnimations = value;
                    });
                  },
                ),
                _buildSwitchTile(
                  title: 'الاستجابة اللمسية',
                  subtitle: 'اهتزاز خفيف عند اللمس',
                  value: _enableHapticFeedback,
                  onChanged: (value) {
                    setState(() {
                      _enableHapticFeedback = value;
                    });
                  },
                ),
              ],
            ),

            // Note: Quiet Hours moved to Notification Settings

            // Reset Section
            _buildSection(
              title: 'إعادة تعيين',
              children: [
                Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.restore, color: Colors.orange),
                    title: const Text('إعادة تعيين المظهر'),
                    subtitle: const Text('العودة للإعدادات الافتراضية'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _resetToDefaults,
                  ),
                ),
              ],
            ),

            // Save Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  child: const Text('حفظ الإعدادات'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: AppTheme.subHeadingStyle.copyWith(
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildThemeModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
  }) {
    final isSelected = _selectedThemeMode == mode;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: isSelected ? 4 : 1,
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.primaryColor : Colors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: isSelected
            ? const Icon(Icons.check, color: AppTheme.primaryColor)
            : null,
        onTap: () {
          setState(() {
            _selectedThemeMode = mode;
          });
        },
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildTimeTile({
    required String title,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: ListTile(
        leading: const Icon(Icons.access_time, color: AppTheme.primaryColor),
        title: Text(title),
        subtitle: Text(time.format(context)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _resetToDefaults() {
    setState(() {
      _selectedThemeMode = ThemeMode.system;
      _selectedPrimaryColor = AppTheme.primaryColor;
      _fontSize = 16.0;
      _enableAnimations = true;
      _enableHapticFeedback = true;
    });

    Helpers.showSuccessSnackBar(context, 'تم إعادة تعيين الإعدادات');
  }

  void _saveSettings() {
    // TODO: Save theme settings to preferences
    Helpers.showSuccessSnackBar(context, 'تم حفظ إعدادات المظهر');
  }
}
