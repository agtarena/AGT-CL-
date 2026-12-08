import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MemberGatePage extends StatelessWidget {
  const MemberGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AGT CALL'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_user_outlined, size: 64, color: Color(0xFFBD75FF)),
                const SizedBox(height: 18),
                const Text(
                  'Conta autenticada',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.email ?? 'Conta AGT',
                  style: const TextStyle(color: Color(0xFFB9A9C9)),
                ),
                const SizedBox(height: 18),
                const Text(
                  'A próxima etapa é validar sua autorização de membro AGT no servidor. As conversas e chamadas não serão liberadas até essa verificação estar ativa.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
