import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/providers/theme_provider.dart';
import '../../auth/presentation/login_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailAlerts = false;
  double _threshold = 80;

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(themeProvider) == ThemeMode.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Settings',
              style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
            const SizedBox(height: 24),

            // ── Profile Card ─────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF2E2E2E)),
              ),
              child: Row(children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4FF)
                        .withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFF00D4FF),
                        width: 1.5),
                  ),
                  child: const Icon(Icons.person,
                      color: Color(0xFF00D4FF),
                      size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text('Admin User',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        )),
                      const SizedBox(height: 2),
                      Text(
                        FirebaseAuth.instance
                                .currentUser?.email ??
                            'admin@wattwarriors.com',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        )),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4FF)
                        .withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Text('Admin',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00D4FF),
                    )),
                ),
              ]),
            ),

            const SizedBox(height: 24),

            // ── Notifications ────────────────────────────
            _sectionLabel('Notifications'),
            const SizedBox(height: 10),
            _switchTile(
              icon: Icons.notifications_outlined,
              label: 'Push Notifications',
              subtitle: 'Real-time energy alerts',
              value: _pushNotifications,
              onChanged: (v) {
                setState(() => _pushNotifications = v);
                _showSnack(v
                    ? 'Push notifications enabled'
                    : 'Push notifications disabled');
              },
            ),
            const SizedBox(height: 8),
            _switchTile(
              icon: Icons.email_outlined,
              label: 'Email Alerts',
              subtitle: 'Daily summary reports',
              value: _emailAlerts,
              onChanged: (v) {
                setState(() => _emailAlerts = v);
                _showSnack(v
                    ? 'Email alerts enabled'
                    : 'Email alerts disabled');
              },
            ),

            const SizedBox(height: 24),

            // ── Appearance ───────────────────────────────
            _sectionLabel('Appearance'),
            const SizedBox(height: 10),
            _switchTile(
              icon: Icons.dark_mode_outlined,
              label: 'Dark Mode',
              subtitle: 'Easy on the eyes',
              value: isDark,
              onChanged: (v) {
                ref
                    .read(themeProvider.notifier)
                    .toggleTheme();
                _showSnack(v
                    ? 'Dark mode enabled'
                    : 'Light mode enabled');
              },
            ),

            const SizedBox(height: 24),

            // ── Threshold ────────────────────────────────
            _sectionLabel('Alert Threshold'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFF2E2E2E)),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.tune,
                      color: Color(0xFF00D4FF),
                      size: 18),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Overconsumption Alert',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        )),
                    ),
                    Text('${_threshold.toInt()}%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF00D4FF),
                      )),
                  ]),
                  const SizedBox(height: 12),
                  SliderTheme(
                    data: SliderTheme.of(context)
                        .copyWith(
                      activeTrackColor:
                          const Color(0xFF00D4FF),
                      inactiveTrackColor:
                          const Color(0xFF2E2E2E),
                      thumbColor:
                          const Color(0xFF00D4FF),
                      overlayColor:
                          const Color(0xFF00D4FF)
                              .withOpacity(0.1),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: _threshold,
                      min: 50,
                      max: 100,
                      divisions: 10,
                      onChanged: (v) =>
                          setState(() =>
                              _threshold = v),
                    ),
                  ),
                  const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text('50%',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey)),
                      Text('100%',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── About ────────────────────────────────────
            _sectionLabel('About'),
            const SizedBox(height: 10),
            _infoTile(Icons.info_outline,
                'Version', 'v1.0.0'),
            const SizedBox(height: 8),
            _infoTile(Icons.school_outlined,
                'Institution', 'Campus Energy Monitor'),
            const SizedBox(height: 8),
            _infoTile(Icons.code_outlined,
                'Built with', 'Flutter + Firebase'),

            const SizedBox(height: 24),

            // ── Logout ───────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.red.withOpacity(0.15),
                  foregroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                    side: const BorderSide(
                        color: Colors.red, width: 1),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.logout,
                    size: 18),
                label: const Text('Logout',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  )),
                onPressed: () async {
                  await FirebaseAuth.instance
                      .signOut();
                  if (!context.mounted) return;
                  Navigator.of(context)
                      .pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen()),
                    (_) => false,
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
          style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11, color: Colors.grey,
        letterSpacing: 1,
        fontWeight: FontWeight.w600,
      ));
  }

  Widget _switchTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: const Color(0xFF2E2E2E)),
      ),
      child: Row(children: [
        Icon(icon,
            color: const Color(0xFF00D4FF),
            size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                )),
              Text(subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF00D4FF),
          activeTrackColor:
              const Color(0xFF00D4FF)
                  .withOpacity(0.3),
          inactiveTrackColor:
              const Color(0xFF2E2E2E),
          inactiveThumbColor: Colors.grey,
        ),
      ]),
    );
  }

  Widget _infoTile(
      IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: const Color(0xFF2E2E2E)),
      ),
      child: Row(children: [
        Icon(icon, color: Colors.grey, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white)),
        ),
        Text(value,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey)),
      ]),
    );
  }
}