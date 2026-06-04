import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/features/auth/presentation/bloc/auth_bloc.dart';

class NotSignedInPage extends StatelessWidget {
  const NotSignedInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text("UnAuthenticated"),
          TextButton(
            onPressed: () {
              // Clear the session and let the reactive home (app.dart) route to
              // SignInPage, rather than tearing down the home with removeUntil.
              context.read<AuthBloc>().add(AuthSignOut());
            },
            child: Row(
              children: [
                HugeIcon(icon: HugeIcons.strokeRoundedTissuePaper),
                Text("SigIn"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
