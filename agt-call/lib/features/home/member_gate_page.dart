import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_page.dart';

class MemberGatePage extends StatelessWidget {
  const MemberGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    // This screen is intentionally a temporary authenticated preview.
    // Real AGT membership authorization must be enforced by server-side RLS
    // before private member data, chat, or voice is enabled.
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
                const Text('Conta autenticada', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(user?.email ?? 'Conta AGT', style: const TextStyle(color: Color(0xFFB9A9C9))),
                const SizedBox(height: 18),
                const Text(
                  'A interface inicial está pronta para prévia. A entrada nas funções privadas continuará bloqueada até a autorização de membro AGT ser validada no servidor.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.5),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DashboardPage()),
                  ),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Visualizar estrutura do aplicativo'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B35FF)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Prévia visual: conversas, amigos e chamadas ainda não estão conectados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9B8DAA), fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
