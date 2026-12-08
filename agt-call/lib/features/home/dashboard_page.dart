import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'social_pages.dart';

class DashboardPage extends StatefulWidget {
 const DashboardPage({super.key, this.isAdmin = false});
 final bool isAdmin;
 @override State<DashboardPage> createState()=>_DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage>{
 final db=Supabase.instance.client;
 final composer=TextEditingController();
 List<Map<String,dynamic>> messages=[];
 String? channelId,error;
 bool loading=true,sending=false;
 RealtimeChannel? realtime;
 @override void initState(){super.initState();_initialize();}
 Future<void> _initialize()async{
  try{
   final c=await db.from('agt_call_channels').select('id').eq('slug','geral-agt').single();
   channelId=c['id'].toString();
   await _loadMessages();
   realtime=db.channel('agt-call-geral-$channelId').onPostgresChanges(event:PostgresChangeEvent.insert,schema:'public',table:'agt_call_messages',filter:PostgresChangeFilter(type:PostgresChangeFilterType.eq,column:'channel_id',value:channelId!),callback:(p){
    final m=Map<String,dynamic>.from(p.newRecord);
    if(mounted&&!messages.any((x)=>x['id']==m['id']))setState(()=>messages.add(m));
   }).subscribe();
  }catch(_){if(mounted)setState(()=>error='Não foi possível conectar ao GERAL AGT.');}
 }
 Future<void> _loadMessages()async{
  try{final r=await db.from('agt_call_messages').select('id,channel_id,sender_id,body,created_at').eq('channel_id',channelId!).order('created_at').limit(100);if(mounted)setState(()=>messages=List<Map<String,dynamic>>.from(r));}
  catch(_){if(mounted)setState(()=>error='Não foi possível carregar mensagens.');}
  if(mounted)setState(()=>loading=false);
 }
 Future<void> _send()async{
  final body=composer.text.trim();if(body.isEmpty||sending||channelId==null)return;
  setState(()=>sending=true);
  try{await db.from('agt_call_messages').insert({'channel_id':channelId,'sender_id':db.auth.currentUser!.id,'body':body});composer.clear();}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Falha ao enviar mensagem.')));}
  if(mounted)setState(()=>sending=false);
 }
 Widget _general(){
  final uid=db.auth.currentUser?.id;
  return Column(children:[
   Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),color:const Color(0xFF20142F),child:const Row(children:[Icon(Icons.circle,size:9,color:Colors.greenAccent),SizedBox(width:9),Expanded(child:Text('Canal oficial do clã • mensagens em tempo real',style:TextStyle(fontSize:12,color:Color(0xFFDEC9F5)))),Icon(Icons.forum_outlined,color:Color(0xFFBD75FF))])),
   Expanded(child:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):messages.isEmpty?const Center(child:Text('O GERAL AGT está pronto. Envie a primeira mensagem!')):ListView.builder(padding:const EdgeInsets.all(14),itemCount:messages.length,itemBuilder:(context,i){
    final m=messages[i],mine=m['sender_id']==uid;
    final time=DateTime.tryParse(m['created_at'].toString())?.toLocal();
    return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:const BoxConstraints(maxWidth:560),margin:const EdgeInsets.symmetric(vertical:5),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:mine?const Color(0xFF46206C):const Color(0xFF191322),borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF7540A1))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(mine?'Você':'Membro AGT',style:const TextStyle(color:Color(0xFFBD75FF),fontSize:11,fontWeight:FontWeight.bold)),const SizedBox(height:4),Text(m['body'].toString()),if(time!=null)Align(alignment:Alignment.bottomRight,child:Text('${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}',style:const TextStyle(color:Color(0xFFAA9AB9),fontSize:10)))])));
   })),
   SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[Expanded(child:TextField(controller:composer,minLines:1,maxLines:4,textInputAction:TextInputAction.send,onSubmitted:(_)=>_send(),decoration:InputDecoration(hintText:'Mensagem para o clã...',filled:true,fillColor:const Color(0xFF191322),border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:18,vertical:12)))),const SizedBox(width:8),IconButton.filled(onPressed:sending?null:_send,icon:const Icon(Icons.send_rounded),style:IconButton.styleFrom(backgroundColor:const Color(0xFF8B35FF)))])))
  ]);
 }
 @override void dispose(){composer.dispose();if(realtime!=null)db.removeChannel(realtime!);super.dispose();}
 @override Widget build(BuildContext context)=>DefaultTabController(length:3,child:Scaffold(
  appBar:AppBar(title:const Text('AGT CALL',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.2)),actions:[if(widget.isAdmin)IconButton(tooltip:'Administrar membros',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminMembersPage())),icon:const Icon(Icons.admin_panel_settings,color:Color(0xFFBD75FF))),IconButton(tooltip:'Sair',onPressed:()=>db.auth.signOut(),icon:const Icon(Icons.logout))],bottom:const TabBar(tabs:[Tab(icon:Icon(Icons.forum),text:'GERAL'),Tab(icon:Icon(Icons.people_alt),text:'AMIGOS'),Tab(icon:Icon(Icons.headset_mic),text:'VOZ')])),
  body:TabBarView(children:[_general(),const FriendsPage(),const VoiceRoomsPage()])
 ));
}
