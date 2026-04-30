import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../screens/auth/login_screen.dart';

class ProfileContent extends StatelessWidget {
  final String userType;
  const ProfileContent({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
              boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            padding: const EdgeInsets.all(4),
            child: const DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
              child: Icon(Icons.person, size: 50, color: Colors.blue),
            ),
          ),
          const SizedBox(height: 16),
          // Name
          Obx(() => Text(
            authController.userName,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
          )),
          const SizedBox(height: 4),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(20)),
            child: Text(userType, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
          const SizedBox(height: 32),
          // Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      IconButton(icon: const Icon(Icons.edit, size: 20, color: Colors.blue), onPressed: () => _showEditDialog(context)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Obx(() => Column(
                    children: [
                      _infoRow(context, Icons.email, 'Email', authController.currentUser.value?.email ?? 'Not set', Colors.blue),
                      const SizedBox(height: 16),
                      _infoRow(context, Icons.phone, 'Phone', authController.currentUser.value?.phone ?? 'Not set', Colors.green),
                      const SizedBox(height: 16),
                      _infoRow(context, Icons.location_on, 'Location', authController.currentUser.value?.location ?? 'Not set', Colors.orange),
                    ],
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Logout
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () { authController.logout(); Get.offAll(() => const LoginScreen()); },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Logout', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context) {
    final auth = Get.find<AuthController>();
    final name = TextEditingController(text: auth.currentUser.value?.name ?? '');
    final email = TextEditingController(text: auth.currentUser.value?.email ?? '');
    final phone = TextEditingController(text: auth.currentUser.value?.phone ?? '');
    final location = TextEditingController(text: auth.currentUser.value?.location ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Personal Information'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: name, decoration: const InputDecoration(hintText: 'Name', prefixIcon: Icon(Icons.person)), validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
                const SizedBox(height: 16),
                TextFormField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Email', prefixIcon: Icon(Icons.email)), validator: (v) => v?.isEmpty ?? true ? 'Required' : !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v!) ? 'Invalid email' : null),
                const SizedBox(height: 16),
                TextFormField(controller: phone, keyboardType: TextInputType.phone, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(hintText: 'Phone', prefixIcon: Icon(Icons.phone)), validator: (v) => v?.isEmpty ?? true ? 'Required' : v!.length < 10 ? 'Min 10 digits' : null),
                const SizedBox(height: 16),
                TextFormField(controller: location, decoration: const InputDecoration(hintText: 'Location', prefixIcon: Icon(Icons.location_on)), validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final user = auth.currentUser.value;
              if (user != null) {
                await auth.updateProfile(user.copyWith(name: name.text.trim(), email: email.text.trim(), phone: phone.text.trim(), location: location.text.trim()));
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
