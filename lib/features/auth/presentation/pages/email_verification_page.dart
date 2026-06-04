import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/core/domain/entities/user_entity.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ventura/features/auth/presentation/cubit/email_verification_cubit.dart';
import 'package:ventura/init_dependencies.dart';

/// Shown when the signed-in user's email is not yet verified
/// (AuthState == AuthenticatedButEmailUnverified).
///
/// On open it automatically sends a verification code to the user's email and
/// lets them confirm it. Once verified it pushes the updated user into the
/// [AuthBloc], which re-evaluates the session and routes the user onward
/// (business profile creation or the main app). A "use a different account"
/// action lets the user escape back to sign-in so they are never trapped.
class EmailVerificationPage extends StatefulWidget {
  final User user;

  const EmailVerificationPage({super.key, required this.user});

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  /// Token returned by the server when a code is sent; required to confirm.
  String? _shortToken;
  bool _isDisabled = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleConfirm(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    if (_shortToken == null) {
      ToastService.showInfo('Still sending your code, please wait a moment...');
      context.read<EmailVerificationCubit>().sendVerificationCode(
        email: widget.user.email,
      );
      return;
    }

    setState(() => _isDisabled = true);
    context.read<EmailVerificationCubit>().verifyCode(
      code: _codeController.text.trim(),
      email: widget.user.email,
      shortToken: _shortToken!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) => serviceLocator<EmailVerificationCubit>()
        ..sendVerificationCode(email: widget.user.email),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
            listener: (context, state) {
              if (state is EmailVerificationCodeSent) {
                setState(() {
                  _shortToken = state.shortToken;
                  _isDisabled = false;
                });
                ToastService.showInfo('Verification code sent to your email');
              } else if (state is EmailVerificationError) {
                setState(() => _isDisabled = false);
                ToastService.showError(state.message);
              } else if (state is EmailVerificationVerified) {
                ToastService.showSuccess('Email verified successfully!');
                // Hand the verified user back to the session bloc, which
                // re-routes to the next required step (business profile / main).
                context.read<AuthBloc>().add(AuthSessionUpdated(state.user));
              }
            },
            builder: (context, state) {
              final isSending = state is EmailVerificationSending;
              final isVerifying = state is EmailVerificationVerifying;
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 32),
                      Center(
                        child: Image.asset(
                          'assets/images/ventura-logo.png',
                          height: 56,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Verify Your Email',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter the code we sent to ${widget.user.email} to '
                        'finish setting up your account.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withAlpha(153),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _AuthCard(
                        children: [
                          _FieldSection(
                            label: 'Verification Code',
                            child: TextFormField(
                              controller: _codeController,
                              keyboardType: TextInputType.text,
                              autocorrect: false,
                              enableSuggestions: false,
                              maxLength: 6,
                              style: theme.textTheme.bodyMedium,
                              decoration: _fieldDecoration(
                                context,
                                hint: 'Enter 6-character code',
                                icon: HugeIcons.strokeRoundedMailSecure01,
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'You must enter a verification code'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isSending
                              ? null
                              : () => context
                                    .read<EmailVerificationCubit>()
                                    .sendVerificationCode(
                                      email: widget.user.email,
                                    ),
                          child: Text(
                            isSending ? 'Sending...' : 'Resend Code',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: (_isDisabled || isVerifying)
                            ? null
                            : () => _handleConfirm(context),
                        child: isVerifying
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Confirm Code',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () =>
                            context.read<AuthBloc>().add(AuthSignOut()),
                        child: Text(
                          'Use a different account',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withAlpha(153),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Shared auth UI helpers ────────────────────────────────────────────────────

class _AuthCard extends StatelessWidget {
  final List<Widget> children;
  const _AuthCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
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

InputDecoration _fieldDecoration(
  BuildContext context, {
  required String hint,
  dynamic icon,
}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: theme.colorScheme.onSurface.withAlpha(77),
      fontSize: 14,
    ),
    prefixIcon: icon != null
        ? HugeIcon(
            icon: icon,
            size: 18,
            color: theme.colorScheme.onSurface.withAlpha(102),
          )
        : null,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    errorStyle: TextStyle(color: theme.colorScheme.error, fontSize: 11),
  );
}
