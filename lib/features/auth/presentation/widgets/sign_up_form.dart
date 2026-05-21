import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/config/routes.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/features/auth/presentation/cubit/login_cubit.dart';
import 'package:ventura/features/auth/presentation/cubit/registration_cubit.dart';
import 'package:ventura/init_dependencies.dart';
import 'package:ventura/features/auth/presentation/widgets/sign_in_with_google.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final routes = AppRoutes.instance;
  final _formKey = GlobalKey<FormState>();
  String? _email = '';
  String? _password = '';
  String? _firstName = '';
  String? _lastName = '';
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isDisabled = false;

  @override
  void reassemble() {
    super.reassemble();
    _resetButtonState();
  }

  void _resetButtonState() {
    setState(() {
      _isDisabled = false;
      _isLoading = false;
    });
  }

  void _handleSignUp(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _isLoading = true;
        _isDisabled = true;
      });
      context.read<RegistrationCubit>().signUp(
        email: _email!,
        password: _password!,
        firstName: _firstName!,
        avatarUrl: 'https://picsum.photos/200',
        lastName: _lastName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<RegistrationCubit>()),
        BlocProvider(create: (_) => serviceLocator<LoginCubit>()),
      ],
      child: BlocConsumer<RegistrationCubit, RegistrationState>(
        listener: (context, state) {
          if (state is RegistrationLoading) {
            setState(() => _isDisabled = true);
          } else if (state is RegistrationAwaitingVerification) {
            _resetButtonState();
            Navigator.of(context).pushNamed(
              routes.verifyCode,
              arguments: {
                'email': state.serverSignUp.user.email,
                'shortToken': state.serverSignUp.shortToken,
                'userId': state.serverSignUp.user.id,
              },
            );
          } else if (state is RegistrationError) {
            _resetButtonState();
            ToastService.showError(state.message);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _CircleBackButton(),
                      ),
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
                        'Create Account',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Join us today and start your journey',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withAlpha(153),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Fields card
                      _AuthCard(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _FieldSection(
                                  label: 'First Name',
                                  child: TextFormField(
                                    style: theme.textTheme.bodyMedium,
                                    decoration: _fieldDecoration(context, hint: 'John'),
                                    validator: (v) =>
                                        (v == null || v.isEmpty) ? 'Required' : null,
                                    onSaved: (v) => _firstName = v,
                                  ),
                                ),
                              ),
                              Container(width: 1, height: 64, color: theme.dividerColor),
                              Expanded(
                                child: _FieldSection(
                                  label: 'Last Name',
                                  child: TextFormField(
                                    style: theme.textTheme.bodyMedium,
                                    decoration: _fieldDecoration(context, hint: 'Doe'),
                                    onSaved: (v) => _lastName = v,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _CardDivider(),
                          _FieldSection(
                            label: 'Email Address',
                            child: TextFormField(
                              keyboardType: TextInputType.emailAddress,
                              style: theme.textTheme.bodyMedium,
                              decoration: _fieldDecoration(
                                context,
                                hint: 'Enter your email',
                                icon: Icons.email_outlined,
                              ),
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Email is required' : null,
                              onSaved: (v) => _email = v,
                            ),
                          ),
                          _CardDivider(),
                          _FieldSection(
                            label: 'Password',
                            child: TextFormField(
                              obscureText: _obscurePassword,
                              style: theme.textTheme.bodyMedium,
                              decoration: _fieldDecoration(
                                context,
                                hint: 'Create a secure password',
                                icon: Icons.lock_outline_rounded,
                                suffix: IconButton(
                                  icon: HugeIcon(
                                    icon: _obscurePassword
                                        ? HugeIcons.strokeRoundedView
                                        : HugeIcons.strokeRoundedViewOffSlash,
                                    color: theme.colorScheme.onSurface.withAlpha(102),
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (v) =>
                                  (v == null || v.length < 6) ? 'Min 6 characters' : null,
                              onSaved: (v) => _password = v,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isDisabled ? null : () => _handleSignUp(context),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                      const SizedBox(height: 24),
                      _OrDivider(),
                      const SizedBox(height: 24),
                      SignInWithGoogle(title: 'Sign up with Google'),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(153),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                Navigator.of(context).popAndPushNamed(routes.signIn),
                            child: Text(
                              'Sign In',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Shared auth UI helpers ────────────────────────────────────────────────────

class _CircleBackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.maybePop(context),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          border: Border.all(
            color: Theme.of(context).dividerColor,
          ),
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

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

class _CardDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: Theme.of(context).dividerColor);
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withAlpha(51);
    return Row(
      children: [
        Expanded(child: Divider(color: color, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(102),
              fontSize: 13,
            ),
          ),
        ),
        Expanded(child: Divider(color: color, height: 1)),
      ],
    );
  }
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  required String hint,
  IconData? icon,
  Widget? suffix,
}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: theme.colorScheme.onSurface.withAlpha(77),
      fontSize: 14,
    ),
    prefixIcon: icon != null
        ? Icon(icon, size: 18, color: theme.colorScheme.onSurface.withAlpha(102))
        : null,
    suffixIcon: suffix,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    errorStyle: TextStyle(
      color: theme.colorScheme.error,
      fontSize: 11,
    ),
  );
}
