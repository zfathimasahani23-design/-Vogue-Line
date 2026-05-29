import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_app_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await FirestoreService.getUserProfile();
    if (mounted) setState(() { _user = user; _loading = false; });
  }

  Future<void> _signOut() async {
    await AuthService.signOut();
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  void _showEditDialog() {
    final nameCtrl = TextEditingController(text: _user?.name ?? '');
    final phoneCtrl = TextEditingController(text: _user?.phone ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profile', style: TextStyle(color: AppColors.primary)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirestoreService.updateUserProfile({'name': nameCtrl.text.trim(), 'phone': phoneCtrl.text.trim()});
              _loadUser();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fbUser = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Profile'),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Header card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF7B6B9A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white24,
                          child: Text(
                            ((_user?.name.isNotEmpty == true ? _user!.name[0] : fbUser?.email?[0] ?? 'U')).toUpperCase(),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_user?.name.isNotEmpty == true ? _user!.name : 'Your Name',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                              const SizedBox(height: 4),
                              Text(fbUser?.email ?? '', style: const TextStyle(fontSize: 13, color: Colors.white70)),
                              if (_user?.phone.isNotEmpty == true)
                                Text(_user!.phone, style: const TextStyle(fontSize: 12, color: Colors.white60)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.white), onPressed: _showEditDialog),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  _sectionCard(children: [
                    _menuTile(icon: Icons.receipt_long_outlined, title: 'My Orders', subtitle: 'Track and view order history',
                        onTap: () => Navigator.pushNamed(context, '/orders')),
                    _div(),
                    _menuTile(icon: Icons.location_on_outlined, title: 'Delivery Addresses', subtitle: 'Manage saved addresses',
                        onTap: () => Navigator.pushNamed(context, '/addresses')),
                    _div(),
                    _menuTile(icon: Icons.credit_card_outlined, title: 'Payment Methods', subtitle: 'Manage payment cards',
                        onTap: () => Navigator.pushNamed(context, '/payment_methods')),
                  ]),
                  const SizedBox(height: 14),

                  _sectionCard(children: [
                    _menuTile(icon: Icons.notifications_outlined, title: 'Notifications',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon!')))),
                    _div(),
                    _menuTile(icon: Icons.help_outline, title: 'Help & Support',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon!')))),
                  ]),
                  const SizedBox(height: 14),

                  _sectionCard(children: [
                    _menuTile(
                      icon: Icons.logout, title: 'Sign Out',
                      titleColor: Colors.red, iconColor: Colors.red, showTrailing: false,
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Sign Out'),
                          content: const Text('Are you sure you want to sign out?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                            ElevatedButton(
                              onPressed: () { Navigator.pop(context); _signOut(); },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _sectionCard({required List<Widget> children}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(children: children),
      );

  Widget _div() => const Divider(height: 1, indent: 56);

  Widget _menuTile({required IconData icon, required String title, String? subtitle, required VoidCallback onTap,
      Color? titleColor, Color? iconColor, bool showTrailing = true}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
      ),
      title: Text(title, style: TextStyle(color: titleColor ?? AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)) : null,
      trailing: showTrailing ? const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20) : null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
