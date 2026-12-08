import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:livekit_client/livekit_client.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});
  @override
  State<FriendsPage> createState() => _FriendsPageState();
}
class _FriendsPageState extends State<FriendsPage> {
  final db=Supabase.instance.client;
  final search=TextEditingController();
  List<Map<String,dynamic>> results=[], incoming=[], friends=[];
  bool loading=false;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    setState(()=>loading=true);
    try{
      final req=await db.from('agt_call_friend_requests').select('id,sender_id,created_at').eq('receiver_id',db.auth.currentUser!.id).eq('status','pending').order('created_at',ascending:false);
      final f=await db.from('agt_call_friendships').select('user_low,user_high').or('user_low.eq.${db.auth.currentUser!.id},user_high.eq.${db.auth.currentUser!.id}');
      final all=await db.rpc('agt_call_search_members',params:{'p_term':''});
      final lookup={for(final x in List<Map<String,dynamic>>.from(all)) x['user_id'].toString():x};
      final friendIds=List<Map<String,dynamic>>.from(f).map((x)=>x['user_low']==db.auth.currentUser!.id?x['user_high'].toString():x['user_low'].toString()).toList();
      if(mounted)setState((){
        incoming=List<Map<String,dynamic>>.from(req);
        friends=friendIds.map((id)=>Map<String,dynamic>.from(lookup[id]??{'user_id':id,'nick':'Membro AGT'})).toList();
        loading=false;
      });
    }catch(_){if(mounted)setState(()=>loading=false);}
  }
  Future<void> _search() async {
    setState(()=>loading=true);
    try{final r=await db.rpc('agt_call_search_members',params:{'p_term':search.text.trim()});if(mounted)setState(()=>results=List<Map<String,dynamic>>.from(r));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível pesquisar membros.')));}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _request(String id) async {
    try{await db.from('agt_call_friend_requests').insert({'sender_id':db.auth.currentUser!.id,'receiver_id':id});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Solicitação enviada!')));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pedido já enviado ou não foi possível enviar.')));}
  }
  Future<void> _respond(String id,bool accept) async {
    try{await db.rpc('agt_call_respond_friend_request',params:{'p_request_id':id,'p_accept':accept});await _load();}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível responder.')));}
  }
  Future<void> _createGroup() async {
    if(friends.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Adicione amigos antes de criar um grupo.')));return;}
    final title=TextEditingController(text:'Grupo AGT');
    final selected=<String>{};
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
      title:const Text('Novo grupo'),
      content:SizedBox(width:360,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:title,decoration:const InputDecoration(labelText:'Nome do grupo')),
        const SizedBox(height:8),
        const Align(alignment:Alignment.centerLeft,child:Text('Participantes')),
        SizedBox(height:240,child:ListView(children:friends.map((f){final id=f['user_id'].toString();return CheckboxListTile(value:selected.contains(id),title:Text(f['nick'].toString()),onChanged:(v)=>setDialog((){if(v==true){selected.add(id);}else{selected.remove(id);}}));}).toList()))
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'title':title.text.trim(),'ids':selected.toList()}),child:const Text('Criar grupo'))]
    )));
    if(result==null||result['title'].toString().isEmpty)return;
    try{final id=await db.rpc('agt_call_create_group',params:{'p_title':result['title'],'p_member_ids':result['ids']});if(!mounted)return;Navigator.push(context,MaterialPageRoute(builder:(_)=>DirectChatPage(conversationId:id.toString(),title:result['title'].toString())));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível criar o grupo.')));}
  }
  Future<void> _openDm(Map<String,dynamic> friend) async {
    try{
      final id=await db.rpc('agt_call_create_direct',params:{'p_other_user':friend['user_id']});
      if(!mounted)return;
      Navigator.push(context,MaterialPageRoute(builder:(_)=>DirectChatPage(conversationId:id.toString(),title:friend['nick'].toString())));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível abrir a conversa.')));}
  }
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>RefreshIndicator(onRefresh:_load,child:ListView(padding:const EdgeInsets.all(14),children:[
    const Text('ENCONTRAR MEMBROS',style:TextStyle(color:Color(0xFFBD75FF),fontWeight:FontWeight.bold)),
    const SizedBox(height:8),
    Row(children:[Expanded(child:TextField(controller:search,decoration:const InputDecoration(hintText:'Buscar pelo nick AGT'))),IconButton.filled(onPressed:_search,icon:const Icon(Icons.search))]),
    const SizedBox(height:8),
    Align(alignment:Alignment.centerRight,child:OutlinedButton.icon(onPressed:_createGroup,icon:const Icon(Icons.group_add),label:const Text('CRIAR GRUPO'))),
    if(results.isNotEmpty) ...results.map((m)=>ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(m['nick'].toString()),subtitle:const Text('Membro aprovado'),trailing:IconButton(onPressed:()=>_request(m['user_id'].toString()),icon:const Icon(Icons.person_add_alt_1,color:Color(0xFFBD75FF))))),
    const Divider(height:28),
    const Text('SOLICITAÇÕES RECEBIDAS',style:TextStyle(color:Color(0xFFBD75FF),fontWeight:FontWeight.bold)),
    if(loading) const LinearProgressIndicator(),
    if(incoming.isEmpty) const Padding(padding:EdgeInsets.all(12),child:Text('Nenhuma solicitação pendente.')),
    ...incoming.map((r)=>ListTile(leading:const Icon(Icons.person_add),title:Text('Pedido de amizade'),subtitle:Text(r['sender_id'].toString()),trailing:Wrap(children:[IconButton(onPressed:()=>_respond(r['id'].toString(),true),icon:const Icon(Icons.check,color:Colors.green)),IconButton(onPressed:()=>_respond(r['id'].toString(),false),icon:const Icon(Icons.close,color:Colors.redAccent))]))),
    const Divider(height:28),
    const Text('MEUS AMIGOS',style:TextStyle(color:Color(0xFFBD75FF),fontWeight:FontWeight.bold)),
    if(friends.isEmpty) const Padding(padding:EdgeInsets.all(12),child:Text('Você ainda não tem amigos adicionados.')),
    ...friends.map((f)=>ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(f['nick'].toString()),trailing:IconButton(onPressed:()=>_openDm(f),icon:const Icon(Icons.chat_bubble_outline,color:Color(0xFFBD75FF)))))
  ]));
}

class DirectChatPage extends StatefulWidget {
  const DirectChatPage({super.key,required this.conversationId,required this.title});
  final String conversationId,title;
  @override State<DirectChatPage> createState()=>_DirectChatPageState();
}
class _DirectChatPageState extends State<DirectChatPage>{
  final db=Supabase.instance.client, composer=TextEditingController();
  List<Map<String,dynamic>> messages=[];
  RealtimeChannel? channel;
  bool loading=true,sending=false;
  @override void initState(){super.initState();_load();channel=db.channel('agt-dm-${widget.conversationId}').onPostgresChanges(event:PostgresChangeEvent.insert,schema:'public',table:'agt_call_private_messages',callback:(p){final m=Map<String,dynamic>.from(p.newRecord);if(m['conversation_id']==widget.conversationId&&mounted&&!messages.any((x)=>x['id']==m['id']))setState(()=>messages.add(m));}).subscribe();}
  Future<void> _load()async{try{final r=await db.from('agt_call_private_messages').select().eq('conversation_id',widget.conversationId).order('created_at').limit(100);if(mounted)setState(()=>messages=List<Map<String,dynamic>>.from(r));}catch(_){}if(mounted)setState(()=>loading=false);}
  Future<void> _send()async{final body=composer.text.trim();if(body.isEmpty||sending)return;setState(()=>sending=true);try{await db.from('agt_call_private_messages').insert({'conversation_id':widget.conversationId,'sender_id':db.auth.currentUser!.id,'body':body});composer.clear();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Falha ao enviar mensagem.')));}if(mounted)setState(()=>sending=false);}
  @override void dispose(){composer.dispose();if(channel!=null)db.removeChannel(channel!);super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:Column(children:[Expanded(child:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(12),children:messages.map((m){final mine=m['sender_id']==db.auth.currentUser!.id;return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:4),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:mine?const Color(0xFF46206C):const Color(0xFF191322),borderRadius:BorderRadius.circular(12)),child:Text(m['body'].toString())));}).toList())),SafeArea(child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[Expanded(child:TextField(controller:composer,decoration:const InputDecoration(hintText:'Mensagem...'),onSubmitted:(_)=>_send())),IconButton.filled(onPressed:sending?null:_send,icon:const Icon(Icons.send))])))]));
}

class VoiceRoomsPage extends StatefulWidget {
 const VoiceRoomsPage({super.key});
 @override State<VoiceRoomsPage> createState()=>_VoiceRoomsPageState();
}
class _VoiceRoomsPageState extends State<VoiceRoomsPage>{
 final db=Supabase.instance.client;
 List<Map<String,dynamic>> rooms=[];
 Room? activeRoom;
 bool loading=true,connecting=false,mic=true;
 String? activeName, activeRoomId;
 @override void initState(){super.initState();_load();}
 Future<void> _load()async{try{final r=await db.from('agt_call_call_rooms').select('id,title,room_kind,created_by,created_at').eq('status','open').order('created_at',ascending:false);if(mounted)setState(()=>rooms=List<Map<String,dynamic>>.from(r));}catch(_){}if(mounted)setState(()=>loading=false);}
 Future<void> _create()async{final ctrl=TextEditingController(text:'Sala GERAL AGT');final title=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:const Text('Criar sala de voz'),content:TextField(controller:ctrl,decoration:const InputDecoration(labelText:'Nome da sala')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,ctrl.text.trim()),child:const Text('Criar'))]));if(title==null||title.isEmpty)return;try{final id=await db.rpc('agt_call_start_voice_room',params:{'p_title':title,'p_kind':'voice_room'});await _join(id.toString(),title);}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível criar a sala.')));}}
 Future<void> _join(String id,String title)async{setState(()=>connecting=true);try{await db.rpc('agt_call_join_voice_room',params:{'p_room_id':id});final roomName='agt-$id';final result=await db.functions.invoke('agt-call-livekit-token',body:{'roomName':roomName});final data=Map<String,dynamic>.from(result.data as Map);final room=Room();await room.connect(data['serverUrl'].toString(),data['token'].toString());await room.localParticipant?.setMicrophoneEnabled(true);if(!mounted){await room.disconnect();return;}setState(() { activeRoom=room; activeName=title; activeRoomId=id; mic=true; }); }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Não foi possível entrar na voz. Serviço pode estar sem configuração LiveKit.')));}if(mounted)setState(()=>connecting=false);}
 Future<void> _leave()async{final r=activeRoom;if(r!=null){await r.localParticipant?.setMicrophoneEnabled(false);await r.disconnect();}try{if(activeRoomId!=null)await db.rpc('agt_call_leave_voice_room',params:{'p_room_id':activeRoomId});}catch(_){}if(mounted)setState(() { activeRoom=null; activeName=null; activeRoomId=null; });_load();}
 Future<void> _toggleMic()async{final next=!mic;await activeRoom?.localParticipant?.setMicrophoneEnabled(next);if(mounted)setState(()=>mic=next);}
 @override void dispose(){activeRoom?.disconnect();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const Text('SALAS DE VOZ AGT',style:TextStyle(color:Color(0xFFBD75FF),fontWeight:FontWeight.w900,fontSize:18)),
  const SizedBox(height:8),
  if(activeRoom!=null)Card(child:ListTile(leading:const Icon(Icons.graphic_eq,color:Colors.greenAccent),title:Text(activeName??'Conectado'),subtitle:const Text('Você está conectado à sala'),trailing:Wrap(children:[IconButton(onPressed:_toggleMic,icon:Icon(mic?Icons.mic:Icons.mic_off)),IconButton(onPressed:_leave,icon:const Icon(Icons.call_end,color:Colors.redAccent))]))),
  FilledButton.icon(onPressed:connecting||activeRoom!=null?null:_create,icon:const Icon(Icons.add_call),label:Text(connecting?'Conectando...':'Criar sala de voz')),
  const Divider(height:28),
  const Text('SALAS ABERTAS',style:TextStyle(color:Color(0xFFBD75FF),fontWeight:FontWeight.bold)),
  if(loading)const LinearProgressIndicator(),
  if(rooms.isEmpty&&!loading)const Text('Nenhuma sala aberta. Crie a primeira!'),
  ...rooms.map((r)=>Card(child:ListTile(leading:const Icon(Icons.headset_mic,color:Color(0xFFBD75FF)),title:Text(r['title'].toString()),subtitle:const Text('Sala de voz do clã'),trailing:TextButton(onPressed:connecting||activeRoom!=null?null:()=>_join(r['id'].toString(),r['title'].toString()),child:const Text('ENTRAR')))))
 ]);
}

class AdminMembersPage extends StatefulWidget {
 const AdminMembersPage({super.key});
 @override State<AdminMembersPage> createState()=>_AdminMembersPageState();
}
class _AdminMembersPageState extends State<AdminMembersPage>{
 final db=Supabase.instance.client;
 List<Map<String,dynamic>> members=[];
 bool loading=true,allowed=false;
 @override void initState(){super.initState();_load();}
 Future<void> _load()async{
  try{
   final a=await db.from('agt_call_admins').select('user_id').eq('user_id',db.auth.currentUser!.id).maybeSingle();
   if(a==null){if(mounted)setState(()=>loading=false);return;}
   final r=await db.from('agt_call_members').select('user_id,nick,status,requested_at').order('requested_at',ascending:false).limit(300);
   if(mounted)setState(() { allowed=true; members=List<Map<String,dynamic>>.from(r); loading=false; });
  }catch(_){if(mounted)setState(()=>loading=false);}
 }
 Future<void> _set(String id,String status)async{
  try{await db.from('agt_call_members').update({'status':status,'reviewed_at':DateTime.now().toUtc().toIso8601String(),'reviewed_by':db.auth.currentUser!.id}).eq('user_id',id);await _load();}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Não foi possível atualizar membro.')));}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('ADMINISTRAÇÃO AGT')),body:loading?const Center(child:CircularProgressIndicator()):!allowed?const Center(child:Text('Acesso exclusivo do administrador.')):RefreshIndicator(onRefresh:_load,child:ListView(padding:const EdgeInsets.all(12),children:members.map((m){final status=m['status'].toString();return Card(child:ListTile(title:Text(m['nick'].toString()),subtitle:Text(status.toUpperCase()),trailing:Wrap(children:[
  if(status=='pending')IconButton(onPressed:()=>_set(m['user_id'].toString(),'approved'),icon:const Icon(Icons.check_circle,color:Colors.green)),
  if(status=='pending')IconButton(onPressed:()=>_set(m['user_id'].toString(),'rejected'),icon:const Icon(Icons.cancel,color:Colors.redAccent)),
  if(status=='approved')IconButton(onPressed:()=>_set(m['user_id'].toString(),'blocked'),icon:const Icon(Icons.block,color:Colors.redAccent)),
  if(status=='blocked'||status=='rejected')IconButton(onPressed:()=>_set(m['user_id'].toString(),'approved'),icon:const Icon(Icons.lock_open,color:Colors.green)),
 ])));}).toList())));
}

