import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_page.dart';

class MemberGatePage extends StatefulWidget {
  const MemberGatePage({super.key});

  @override
  State<MemberGatePage> createState() => _MemberGatePageState();
}

class _MemberGatePageState extends State<MemberGatePage> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _membership;
  List<Map<String, dynamic>> _pending = [];
  List<Map<String, dynamic>> _members = [];
  bool _admin = false;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final user = _supabase.auth.currentUser!;
      final adminRow = await _supabase.from('agt_call_admins').select('user_id').eq('user_id', user.id).maybeSingle();
      final member = await _supabase.from('agt_call_members').select().eq('user_id', user.id).maybeSingle();
      List<Map<String, dynamic>> pending = [];
      if (adminRow != null) {
        final rows = await _supabase.from('agt_call_members').select('user_id,nick,status,requested_at').eq('status', 'pending').order('requested_at');
        pending = List<Map<String, dynamic>>.from(rows);
        final allRows = await _supabase.from('agt_call_members').select('user_id,nick,status,requested_at').order('requested_at', ascending: false).limit(200);
        _members = List<Map<String, dynamic>>.from(allRows);
      }
      if (!mounted) return;
      setState(() { _admin = adminRow != null; _membership = member; _pending = pending; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Não foi possível consultar sua autorização. Verifique a conexão e tente novamente.'; _loading = false; });
    }
  }

  Future<void> _requestAccess() async {
    setState(() => _sending = true);
    try {
      final user = _supabase.auth.currentUser!;
      String nick = (user.userMetadata?['nick'] ?? '').toString().trim();
      if (nick.isEmpty) {
        final profile = await _supabase.from('profiles').select('nick').eq('id', user.id).maybeSingle();
        nick = (profile?['nick'] ?? '').toString().trim();
      }
      if (nick.isEmpty) nick = user.email?.split('@').first ?? 'Membro AGT';
      await _supabase.from('agt_call_members').insert({'user_id': user.id, 'nick': nick, 'status': 'pending'});
      await _load();
    } catch (e) {
      if (mounted) setState(() { _error = 'Não foi possível enviar o pedido. Se já enviou, atualize a tela.'; _sending = false; });
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _review(String userId, String status) async {
    try {
      await _supabase.from('agt_call_members').update({
        'status': status,
        'reviewed_at': DateTime.now().toUtc().toIso8601String(),
        'reviewed_by': _supabase.auth.currentUser!.id,
      }).eq('user_id', userId);
      await _load();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível atualizar o pedido.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _membership?['status']?.toString();
    if (!_loading && status == 'approved') {
      return DashboardPage(isAdmin: _admin);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('AGT CALL'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: 'Atualizar'),
          IconButton(onPressed: () => _supabase.auth.signOut(), icon: const Icon(Icons.logout), tooltip: 'Sair'),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(22),
            shrinkWrap: true,
            children: [
              const Icon(Icons.shield_moon_rounded, size: 64, color: Color(0xFFBD75FF)),
              const SizedBox(height: 16),
              const Text('ACESSO AO CLÃ AGT', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text(_loading ? 'Verificando sua autorização...' : _error ?? _statusText(status),
                textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFB9A9C9), height: 1.5)),
              const SizedBox(height: 20),
              if (_loading) const Center(child: CircularProgressIndicator()),
              if (!_loading && _membership == null)
                FilledButton.icon(onPressed: _sending ? null : _requestAccess, icon: const Icon(Icons.send_rounded), label: Text(_sending ? 'Enviando...' : 'Solicitar entrada no AGT CALL')),
              if (!_loading && status == 'pending')
                const Chip(avatar: Icon(Icons.hourglass_top), label: Text('Aguardando aprovação do administrador')),
              if (!_loading && (status == 'rejected' || status == 'blocked'))
                const Chip(avatar: Icon(Icons.lock_outline), label: Text('Acesso não autorizado')),
              if (_admin) ...[
                const SizedBox(height: 28),
                const Text('ADMINISTRAÇÃO • PEDIDOS PENDENTES', style: TextStyle(color: Color(0xFFBD75FF), fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (_pending.isEmpty) const Text('Nenhum pedido pendente.'),
                ..._pending.map((item) => Card(
                  child: ListTile(
                    title: Text(item['nick']?.toString() ?? 'Membro AGT'),
                    subtitle: Text(item['user_id'].toString()),
                    trailing: Wrap(spacing: 4, children: [
                      IconButton(onPressed: () => _review(item['user_id'].toString(), 'approved'), icon: const Icon(Icons.check_circle, color: Colors.green), tooltip: 'Aprovar'),
                      IconButton(onPressed: () => _review(item['user_id'].toString(), 'rejected'), icon: const Icon(Icons.cancel, color: Colors.redAccent), tooltip: 'Rejeitar'),
                    ]),
                  ),
                )),
                const SizedBox(height: 22),
                const Text('GERENCIAR MEMBROS', style: TextStyle(color: Color(0xFFBD75FF), fontWeight: FontWeight.w900)),
                ..._members.map((item) {
                  final memberStatus = item['status']?.toString() ?? '';
                  if (memberStatus == 'pending') return const SizedBox.shrink();
                  final blocked = memberStatus == 'blocked';
                  return Card(child: ListTile(
                    title: Text(item['nick']?.toString() ?? 'Membro AGT'),
                    subtitle: Text(memberStatus.toUpperCase()),
                    trailing: IconButton(
                      tooltip: blocked ? 'Liberar membro' : 'Bloquear membro',
                      onPressed: () => _review(item['user_id'].toString(), blocked ? 'approved' : 'blocked'),
                      icon: Icon(blocked ? Icons.lock_open : Icons.block, color: blocked ? Colors.green : Colors.redAccent),
                    ),
                  ));
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _statusText(String? status) {
    switch (status) {
      case 'pending': return 'Seu pedido já foi enviado. Assim que o administrador aprovar, as áreas do aplicativo serão liberadas.';
      case 'rejected': return 'Seu pedido de entrada foi recusado. Entre em contato com o administrador do clã.';
      case 'blocked': return 'Seu acesso ao AGT CALL está bloqueado.';
      default: return 'Sua conta está autenticada. Solicite entrada para o administrador liberar o acesso.';
    }
  }
}
