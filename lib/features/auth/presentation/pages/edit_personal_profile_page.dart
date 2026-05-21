import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ventura/core/domain/entities/user_entity.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/ventura_app_bar.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ventura/features/auth/presentation/cubit/user_profile_cubit.dart';
import 'package:ventura/features/auth/presentation/widgets/profile_user_image.dart';
import 'package:ventura/init_dependencies.dart';

class EditPersonalProfilePage extends StatefulWidget {
  const EditPersonalProfilePage({super.key});

  @override
  State<EditPersonalProfilePage> createState() => _EditPersonalProfilePageState();
}

class _EditPersonalProfilePageState extends State<EditPersonalProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  String? _uploadedAvatarUrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state;
    if (user is Authenticated) {
      _firstNameController.text = user.user.firstName;
      _lastNameController.text = user.user.lastName ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _pickAndUploadImage(File pickedFile, User user) {
    context.read<UserProfileCubit>().uploadAvatar(imageFile: pickedFile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) => serviceLocator<UserProfileCubit>(),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: VenturaAppBar(title: 'Edit Profile'),
        body: SafeArea(
          child: BlocListener<UserProfileCubit, UserProfileState>(
            listener: (context, profileState) {
              if (profileState is UserProfileAvatarUploaded) {
                setState(() => _uploadedAvatarUrl = profileState.imageUrl);
                ToastService.showSuccess('Avatar uploaded successfully');
              } else if (profileState is UserProfileUpdated) {
                context.read<AuthBloc>().add(AuthSessionUpdated(profileState.user));
                ToastService.showSuccess('Profile updated successfully');
                Navigator.pop(context);
              } else if (profileState is UserProfileError) {
                ToastService.showError(profileState.message);
              }
            },
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }
                return BlocBuilder<UserProfileCubit, UserProfileState>(
                  builder: (context, profileState) {
                    final isLoading = profileState is UserProfileUploading ||
                        profileState is UserProfileUpdating;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Avatar
                            Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  ProfileUserImage(
                                    profileHeight: 120,
                                    imageUrl: _uploadedAvatarUrl ?? state.user.avatarUrl,
                                  ),
                                  if (profileState is UserProfileUploading)
                                    Positioned(
                                      child: Container(
                                        width: 120,
                                        height: 120,
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: CircularProgressIndicator(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: isLoading
                                          ? null
                                          : () async {
                                              final XFile? picked =
                                                  await ImagePicker().pickImage(
                                                source: ImageSource.gallery,
                                              );
                                              if (picked != null) {
                                                _pickAndUploadImage(
                                                  File(picked.path),
                                                  state.user,
                                                );
                                              }
                                            },
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: isLoading
                                              ? theme.disabledColor
                                              : theme.colorScheme.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            width: 2,
                                            color: theme.scaffoldBackgroundColor,
                                          ),
                                        ),
                                        child: HugeIcon(
                                          icon: HugeIcons.strokeRoundedCameraAdd01,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Form card
                            Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: theme.dividerColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _FieldSection(
                                    label: 'First Name',
                                    child: TextFormField(
                                      controller: _firstNameController,
                                      style: theme.textTheme.bodyMedium,
                                      decoration: _inputDecoration(
                                        context,
                                        hint: 'Enter your first name',
                                      ),
                                      validator: (v) =>
                                          (v == null || v.isEmpty) ? 'Required' : null,
                                    ),
                                  ),
                                  Divider(height: 1, color: theme.dividerColor),
                                  _FieldSection(
                                    label: 'Last Name',
                                    child: TextFormField(
                                      controller: _lastNameController,
                                      style: theme.textTheme.bodyMedium,
                                      decoration: _inputDecoration(
                                        context,
                                        hint: 'Enter your last name',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      if (_formKey.currentState!.validate()) {
                                        context.read<UserProfileCubit>().updateProfile(
                                          userId: state.user.id,
                                          firstName: _firstNameController.text.trim(),
                                          lastName: _lastNameController.text.trim(),
                                          avatarUrl: _uploadedAvatarUrl ?? state.user.avatarUrl,
                                        );
                                      }
                                    },
                              child: isLoading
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
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldSection extends StatelessWidget {
  final String label;
  final Widget child;
  const _FieldSection({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(102),
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(BuildContext context, {required String hint}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: theme.colorScheme.onSurface.withAlpha(77), fontSize: 14),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    errorStyle: TextStyle(color: theme.colorScheme.error, fontSize: 11),
  );
}
