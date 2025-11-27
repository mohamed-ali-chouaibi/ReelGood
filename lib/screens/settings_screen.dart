import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _publicProfile = true;
  bool _privateWatchlist = false;
  String _theme = 'Auto';
  String _videoQuality = 'HD';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Paramètres',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Compte'),
          _buildMenuItem(
            icon: Icons.person_outline,
            title: 'Modifier le profil',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.lock_outline,
            title: 'Changer le mot de passe',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.link,
            title: 'Comptes connectés',
            onTap: () {},
          ),
          const Divider(height: 32),
          _buildSectionHeader('Préférences de l\'application'),
          _buildSwitchTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          _buildMenuItem(
            icon: Icons.video_settings_outlined,
            title: 'Qualité vidéo',
            trailing: Text(
              _videoQuality,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            onTap: () => _showQualityDialog('Qualité vidéo', _videoQuality, (value) {
              setState(() {
                _videoQuality = value;
              });
            }),
          ),
          _buildMenuItem(
            icon: Icons.download_outlined,
            title: 'Qualité de téléchargement',
            trailing: const Text(
              'HD',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.palette_outlined,
            title: 'Thème',
            trailing: Text(
              _theme,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            onTap: () => _showThemeDialog(),
          ),
          const Divider(height: 32),
          _buildSectionHeader('Confidentialité'),
          _buildSwitchTile(
            icon: Icons.public,
            title: 'Rendre mon profil public',
            value: _publicProfile,
            onChanged: (value) {
              setState(() {
                _publicProfile = value;
              });
            },
          ),
          _buildSwitchTile(
            icon: Icons.visibility_off_outlined,
            title: 'Rendre ma liste privée',
            value: _privateWatchlist,
            onChanged: (value) {
              setState(() {
                _privateWatchlist = value;
              });
            },
          ),
          const Divider(height: 32),
          _buildSectionHeader('À propos'),
          _buildMenuItem(
            icon: Icons.description_outlined,
            title: 'Conditions d\'utilisation',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Politique de confidentialité',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.feedback_outlined,
            title: 'Envoyer un commentaire',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.info_outline,
            title: 'Version',
            trailing: const Text(
              '1.0.0',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            onTap: () {},
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryAccent,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCardBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryAccent, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCardBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryAccent, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppTheme.primaryAccent,
      ),
    );
  }

  void _showQualityDialog(String title, String currentValue, ValueChanged<String> onSelect) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['SD', 'HD', 'Full HD', '4K'].map((quality) {
            final isSelected = quality == currentValue;
            return InkWell(
              onTap: () {
                onSelect(quality);
                Navigator.pop(context);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Row(
                  children: [
                    Radio<String>(
                      value: quality,
                      groupValue: currentValue,
                      activeColor: AppTheme.primaryAccent,
                      onChanged: (value) {
                        onSelect(value!);
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      quality,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir le thème'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Clair', 'Sombre', 'Auto'].map((theme) {
            final isSelected = theme == _theme;
            return InkWell(
              onTap: () {
                setState(() {
                  _theme = theme;
                });
                Navigator.pop(context);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Row(
                  children: [
                    Radio<String>(
                      value: theme,
                      groupValue: _theme,
                      activeColor: AppTheme.primaryAccent,
                      onChanged: (value) {
                        setState(() {
                          _theme = value!;
                        });
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      theme,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
