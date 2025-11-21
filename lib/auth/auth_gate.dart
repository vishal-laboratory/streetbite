import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:streetbite/logic/auth/auth_bloc.dart';
import 'package:streetbite/logic/auth/auth_state.dart';
import 'package:streetbite/pages/login_screen.dart';
import 'package:streetbite/pages/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          return const HomeScreen();
        } else if (state.status == AuthStatus.unauthenticated) {
          return const LoginScreen();
        } else {
          // Loading or unknown
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}
