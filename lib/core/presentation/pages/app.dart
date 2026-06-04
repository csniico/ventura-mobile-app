import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ventura/core/presentation/cubit/app_user_cubit/app_user_cubit.dart';
import 'package:ventura/core/presentation/pages/main_screen.dart';
import 'package:ventura/config/routes.dart';
import 'package:ventura/core/presentation/themes/app_theme.dart';
import 'package:ventura/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ventura/features/auth/presentation/pages/create_business_profile_page.dart';
import 'package:ventura/features/auth/presentation/pages/email_verification_page.dart';
import 'package:ventura/features/auth/presentation/pages/sign_in_page.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          switch (state) {
            case Authenticated(:final user) ||
                AuthenticatedButEmailUnverified(:final user) ||
                AuthenticatedButNoBusinessProfile(:final user):
              context.read<AppUserCubit>().updateUser(user);
            case Unauthenticated():
              context.read<AppUserCubit>().clearUser();
          }

          // The screen is driven reactively by the auth state below, but auth
          // sub-flows (sign-up, post-signup verify-code, etc.) are pushed on
          // top of this root. Once the session settles into a new state, clear
          // those stale routes so the correct screen for the state is shown.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final navigator = navigatorKey.currentState;
            if (navigator != null && navigator.canPop()) {
              navigator.popUntil((route) => route.isFirst);
            }
          });
        },
        builder: (context, state) {
          return switch (state) {
            Authenticated() => const MainScreen(),
            AuthenticatedButEmailUnverified(:final user) =>
              EmailVerificationPage(user: user),
            AuthenticatedButNoBusinessProfile(:final user) =>
              CreateBusinessProfilePage(user: user),
            Unauthenticated() => const SignInPage(),
          };
        },
      ),
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
