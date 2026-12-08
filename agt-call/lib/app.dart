import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/login_page.dart';
import 'features/home/member_gate_page.dart';

class AgtCallApp extends StatelessWidget {
  const AgtCallApp({super.key, required this.isConfigured});

  final bool isConfigured;

  static const background = Color(0xFF090611);
  static const surface = Color(0xFF151020);
  static const purple = Color(0xFF8B35FF);
  static const neon = Color(0xFFBD75FF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AGT CALL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: purple,
          secondary: neon,
          surface: surface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF563078)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF563078)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: neon, width: 1.5),
          ),
        ),
        useMaterial3: true,
      ),
      home: !isConfigured
          ? const _ConfigurationPage()
          : const _AuthGate(),
    );
  }
}

class _ConfigurationPage extends StatelessWidget {
  const _ConfigurationPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.headset_mic_rounded, size: 64, color: AgtCallApp.neon),
                SizedBox(height: 18),
                Text('AGT CALL', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                SizedBox(height: 12),
                Text(
                  'Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY para iniciar o aplicativo.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  Session? _session;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    final client = Supabase.instance.client;
    _session = client.auth.currentSession;
    _authSubscription = client.auth.onAuthStateChange.listen((state) {
      if (mounted) setState(() => _session = state.session);
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) return const LoginPage();
    return const MemberGatePage();
  }
}
