import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _supabase = Supabase.instance.client;
  final _composer = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  String? _channelId;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  RealtimeChannel? _realtime;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    try {
      final channel = await _supabase.from('agt_call_channels').select('id').eq('slug', 'geral-agt').single();
      _channelId = channel['id'].toString();
      await _loadMessages();
      if (!mounted) return;
      _realtime = _supabase.channel('agt-call-geral-$_channelId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'agt_call_messages',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'channel_id', value: _channelId!),
          callback: (payload) {
            final row = Map<String, dynamic>.from(payload.newRecord);
            if (mounted && !_messages.any((m) => m['id'] == row['id'])) {
              setState(() => _messages.add(row));
              _loadSenderNick(row['sender_id']?.toString());
            }
          },
        ).subscribe();
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Não foi possível conectar ao canal GERAL AGT.'; });
    }
  }

  Future<void> _loadMessages() async {
    try {
      final rows = await _supabase.from('agt_call_messages').select('id,channel_id,sender_id,body,created_at').eq('channel_id', _channelId!).order('created_at').limit(100);
      if (!mounted) return;
      setState(() { _messages = List<Map<String, dynamic>>.from(rows); _loading = false; _error = null; });
      for (final m in _messages) { _loadSenderNick(m['sender_id']?.toString()); }
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Não foi possível carregar as mensagens.'; });
    }
  }

  Future<void> _loadSenderNick(String? id) async {
    if (id == null) return;
    try {
      final row = await _supabase.from('profiles').select('id,nick').eq('id', id).maybeSingle();
      if (row != null && mounted) setState(() {
        for (final m in _messages) { if (m['sender_id'] == id) m['sender_nick'] = row['nick']; }
      });
    } catch (_) {}
  }

  Future<void> _send() async {
    final body = _composer.text.trim();
    if (body.isEmpty || _sending || _channelId == null) return;
    setState(() => _sending = true);
    try {
      await _supabase.from('agt_call_messages').insert({
        'channel_id': _channelId,
        'sender_id': _supabase.auth.currentUser!.id,
        'body': body,
      });
      _composer.clear();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Falha ao enviar. Confira sua conexão.')));
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  void dispose() {
    _composer.dispose();
    if (_realtime != null) _supabase.removeChannel(_realtime!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _supabase.auth.currentUser?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('AGT CALL', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          Text('GERAL AGT', style: TextStyle(fontSize: 11, color: Color(0xFFBD75FF))),
        ]),
        actions: [
          IconButton(tooltip: 'Atualizar', onPressed: _channelId == null ? null : _loadMessages, icon: const Icon(Icons.refresh)),
          IconButton(tooltip: 'Sair', onPressed: () => _supabase.auth.signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFF20142F),
          child: const Row(children: [
            Icon(Icons.circle, size: 9, color: Colors.greenAccent),
            SizedBox(width: 9),
            Expanded(child: Text('Canal oficial do clã • mensagens em tempo real', style: TextStyle(fontSize: 12, color: Color(0xFFDEC9F5)))),
            Icon(Icons.headset_mic_outlined, color: Color(0xFFBD75FF)),
            SizedBox(width: 5),
            Text('Voz em preparação', style: TextStyle(fontSize: 11, color: Color(0xFFBD75FF))),
          ]),
        ),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
            ? Center(child: Text(_error!))
            : _messages.isEmpty
              ? const Center(child: Text('O GERAL AGT está pronto. Envie a primeira mensagem!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final m = _messages[index];
                    final mine = m['sender_id'] == uid;
                    final nick = m['sender_nick']?.toString() ?? (mine ? 'Você' : 'Membro AGT');
                    final time = DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal();
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 560),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? const Color(0xFF46206C) : const Color(0xFF191322),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF7540A1)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(nick, style: const TextStyle(color: Color(0xFFBD75FF), fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(m['body']?.toString() ?? ''),
                          if (time != null) Align(alignment: Alignment.bottomRight, child: Text('${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}', style: const TextStyle(color: Color(0xFFAA9AB9), fontSize: 10))),
                        ]),
                      ),
                    );
                  },
                )),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(child: TextField(
                controller: _composer,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Mensagem para o clã...',
                  filled: true,
                  fillColor: const Color(0xFF191322),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
              )),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _sending || _channelId == null ? null : _send, icon: const Icon(Icons.send_rounded), style: IconButton.styleFrom(backgroundColor: const Color(0xFF8B35FF))),
            ]),
          ),
        ),
      ]),
    );
  }
}
