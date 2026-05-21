import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ventura/features/auth/presentation/widgets/profile_user_image.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/ventura_app_bar.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/app_bar_type.dart';

class ViewPersonalProfilePage extends StatelessWidget {
  const ViewPersonalProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: VenturaAppBar(
        type: AppBarType.secondary,
        title: 'Personal Information',
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed('/edit-profile-page'),
            icon: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedPencilEdit02,
                color: theme.appBarTheme.foregroundColor,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! Authenticated) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = state.user;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    children: [
                      ProfileUserImage(profileHeight: 72, imageUrl: user.avatarUrl),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${user.firstName} ${user.lastName ?? ''}'.trim(),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Account Information section
                  _SectionLabel(label: 'Account Information'),
                  const SizedBox(height: 8),
                  _InfoCard(
                    items: [
                      _InfoItem(
                        label: 'Profile Type',
                        value: user.isSystem ? 'Owner' : 'Team Member',
                      ),
                      _InfoItem(
                        label: 'Account Status',
                        value: user.isActive ? 'Active' : 'Inactive',
                        valueColor: user.isActive ? Colors.green : Colors.red,
                      ),
                      _InfoItem(
                        label: 'Email Status',
                        value: user.isEmailVerified ? 'Verified' : 'Unverified',
                        valueColor: user.isEmailVerified ? Colors.green : Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Data & Privacy section
                  _SectionLabel(label: 'Data & Privacy'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Column(
                      children: [
                        _ActionTile(
                          icon: HugeIcons.strokeRoundedDownload01,
                          title: 'Download Data',
                          onTap: () {},
                        ),
                        SizedBox(height: 1, child: Divider(height: 1, color: theme.dividerColor)),
                        _ActionTile(
                          icon: HugeIcons.strokeRoundedDelete02,
                          title: 'Delete Account',
                          color: theme.colorScheme.error,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurface.withAlpha(102),
        letterSpacing: 1.0,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: 1, child: Divider(height: 1, color: theme.dividerColor)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    items[i].label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    items[i].value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: items[i].valueColor ?? theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoItem({required this.label, required this.value, this.valueColor});
}

class _ActionTile extends StatelessWidget {
  final dynamic icon;
  final String title;
  final Color? color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tileColor = color ?? theme.colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            HugeIcon(icon: icon, color: tileColor, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tileColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              color: tileColor.withAlpha(153),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
