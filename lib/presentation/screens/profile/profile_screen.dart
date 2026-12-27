import 'package:flutter/material.dart';
import 'package:teinte/data/services/account_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/presentation/widgets/teinte_gradient.dart';

const _styleOptions = [
  'Casual',
  'Classic',
  'Bohemian',
  'Minimalist',
  'Streetwear',
  'Elegant',
  'Sporty',
  'Eclectic',
];

const _genderOptions = [
  'Feminine',
  'Masculine',
  'Androgynous',
  'Prefer not to say',
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.go('/capture'),
        ),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            final profile = state.profile;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Avatar with gradient ring
                  Center(
                    child: TeinteGradientRing(
                      size: 96,
                      strokeWidth: 3,
                      child: Container(
                        color: AppColors.blush,
                        child: Center(
                          child: Text(
                            (profile.displayName ?? profile.email)[0]
                                .toUpperCase(),
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                              color: AppColors.lavender,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile.displayName ?? 'No name set',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.email,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),

                  // Preferences
                  Text(
                    'PREFERENCES',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 10),
                  _Section(
                    children: [
                      _SettingsTile(
                        icon: Icons.style_outlined,
                        title: 'Style Preference',
                        subtitle: profile.preferences.stylePreference ?? 'Not set',
                        onTap: () => _showPicker(
                          context,
                          title: 'Style Preference',
                          options: _styleOptions,
                          selected: profile.preferences.stylePreference,
                          onSelected: (value) {
                            context.read<AuthBloc>().add(
                              AuthPreferencesUpdated(
                                preferences: profile.preferences.copyWith(
                                  stylePreference: value.isEmpty ? null : value,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(),
                      _SettingsTile(
                        icon: Icons.person_outlined,
                        title: 'Gender Presentation',
                        subtitle: profile.preferences.genderPresentation ?? 'Not set',
                        onTap: () => _showPicker(
                          context,
                          title: 'Gender Presentation',
                          options: _genderOptions,
                          selected: profile.preferences.genderPresentation,
                          onSelected: (value) {
                            context.read<AuthBloc>().add(
                              AuthPreferencesUpdated(
                                preferences: profile.preferences.copyWith(
                                  genderPresentation: value.isEmpty ? null : value,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Data & Privacy
                  Text(
                    'DATA & PRIVACY',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 10),
                  _Section(
                    children: [
                      _SettingsTile(
                        icon: Icons.history,
                        title: 'Analysis History',
                        subtitle: 'View past analyses',
                        onTap: () => context.go('/history'),
                      ),
                      const Divider(),
                      _SettingsTile(
                        icon: Icons.delete_outline,
                        title: 'Delete All Data',
                        subtitle: 'Remove all your analyses',
                        titleColor: AppColors.mutedError,
                        onTap: () => _showDeleteDataDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Account
                  Text(
                    'ACCOUNT',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 10),
                  _Section(
                    children: [
                      _SettingsTile(
                        icon: Icons.logout,
                        title: 'Sign Out',
                        onTap: () => _showSignOutDialog(context),
                      ),
                      const Divider(),
                      _SettingsTile(
                        icon: Icons.delete_forever,
                        title: 'Delete Account',
                        subtitle: 'Permanently delete your account and data',
                        titleColor: AppColors.mutedError,
                        onTap: () => _showDeleteAccountDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Teinte v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Data'),
        content: const Text(
          'This will permanently delete all your analysis history. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _run(context, AccountService().deleteData, 'Data deleted');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.mutedError),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _run(
      BuildContext context, Future<void> Function() action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final password = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password to confirm permanent deletion',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _run(context,
                      () => AccountService().deleteAccount(password.text),
                  'Account deleted');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.mutedError),
            ),
          ),
        ],
      ),
    );
  }

  void _showPicker(
      BuildContext context, {
        required String title,
        required List<String> options,
        required String? selected,
        required ValueChanged<String> onSelected,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.dustyRose,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: RadioGroup<String>(
                    groupValue: selected,
                    onChanged: (value) {
                      if (value != null) onSelected(value);
                      Navigator.of(ctx).pop();
                    },
                    child: Column(
                      children: options.map((option) => RadioListTile<String>(
                        value: option,
                        activeColor: AppColors.lavender,
                        title: Text(option),
                      )).toList(),
                    ),
                  ),
                ),
              ),
              if (selected != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        onSelected('');
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Clear selection'),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final List<Widget> children;

  const _Section({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dustyRose,
          width: 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(children: children),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? AppColors.inkSoft, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
        subtitle!,
        style: Theme.of(context).textTheme.bodySmall,
      )
          : null,
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.textTertiary,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}