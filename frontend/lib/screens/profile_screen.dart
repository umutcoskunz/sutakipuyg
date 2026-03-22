import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/formatters.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();
    final user = provider.user;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Profil', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            title: Text(user.fullName),
            subtitle: Text(user.email),
            trailing: Text(formatMl(user.dailyGoalMl)),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: const Text('Aktivite seviyesi'),
            subtitle: Text(mapActivityLevel(user.activityLevel)),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: provider.logout,
          child: const Text('Çıkış yap'),
        ),
      ],
    );
  }
}
