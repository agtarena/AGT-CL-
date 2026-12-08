import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _tab = 0;

  static const _purple = Color(0xFF8B35FF);
  static const _neon = Color(0xFFBD75FF);
  static const _muted = Color(0xFFB9A9C9);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _section(
        icon: Icons.groups_rounded,
        title: 'GERAL AGT',
        subtitle: 'O ponto de encontro do clã.',
        description: 'A sala geral reunirá os membros AGT para mensagens e chamadas de voz. A conexão de mensagens e áudio será ativada nas próximas etapas.',
        action: 'Sala de voz em preparação',
      ),
      _section(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Conversas',
        subtitle: 'Mensagens privadas e em grupo.',
        description: 'Aqui ficarão suas conversas, mensagens de texto, áudios e compartilhamento de arquivos.',
        action: 'Mensagens em preparação',
      ),
      _section(
        icon: Icons.people_alt_outlined,
        title: 'Amigos AGT',
        subtitle: 'Encontre os membros do clã.',
        description: 'A pesquisa por nick, solicitações de amizade e lista de membros serão conectadas ao banco existente após a auditoria das permissões.',
        action: 'Pesquisa de membros em preparação',
      ),
      _section(
        icon: Icons.person_outline_rounded,
        title: 'Meu perfil',
        subtitle: 'Sua identidade dentro do AGT CALL.',
        description: 'Seu perfil usará a identidade AGT vinculada à conta autenticada. Preferências de áudio e notificações serão adicionadas aqui.',
        action: 'Perfil em preparação',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AGT CALL', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF32164E), Color(0xFF171020)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: _purple.withValues(alpha: .55)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.headset_mic_rounded, size: 38, color: _neon),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('COMUNIDADE AGT', style: TextStyle(color: _neon, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
                              SizedBox(height: 5),
                              Text('Sua equipe. Sua comunicação.', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(child: pages[_tab]),
                  const SizedBox(height: 12),
                  NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: (value) => setState(() => _tab = value),
                    destinations: const [
                      NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Geral'),
                      NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat), label: 'Chats'),
                      NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Amigos'),
                      NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required String action,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF151020),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF563078)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _neon, size: 58),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: _neon, fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: _muted, height: 1.5)),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _purple.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _purple.withValues(alpha: .45)),
            ),
            child: Text(action, style: const TextStyle(color: _neon, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
