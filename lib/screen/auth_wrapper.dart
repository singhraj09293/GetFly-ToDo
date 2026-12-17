import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getfly_todo/provider/auth_provider.dart';
import 'package:getfly_todo/screen/home.dart';
import 'package:getfly_todo/screen/login_screen.dart';

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return auth.when(
      data: (isLogedIn) {
        return isLogedIn ? Home() : LoginScreen();
      },
      error: (e, st) {
        return Scaffold(
          body: Center(child: Text('Something wrong!, try again later $e')),
        );
      },
      loading: () {
        return Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
