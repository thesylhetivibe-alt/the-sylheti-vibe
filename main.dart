import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/backend_config.dart';
import 'services/content_service.dart';

const purple = Color(0xFF5936CC);
const deepPurple = Color(0xFF4322B6);
const pageBg = Color(0xFFF7F6FF);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var connected = false;
  try {
    await Supabase.initialize(url: BackendConfig.supabaseUrl, anonKey: BackendConfig.supabaseAnonKey);
    connected = true;
  } catch (_) { connected = false; }
  runApp(SylhetiVibeApp(connected: connected));
}

class SylhetiVibeApp extends StatefulWidget {
  final bool connected;
  const SylhetiVibeApp({super.key, required this.connected});
  @override State<SylhetiVibeApp> createState() => _SylhetiVibeAppState();
}
class _SylhetiVibeAppState extends State<SylhetiVibeApp> {
  bool english = false;
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'The Sylheti Vibe',
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: pageBg,
      colorScheme: ColorScheme.fromSeed(seedColor: purple),
      appBarTheme: const AppBarTheme(backgroundColor: purple, foregroundColor: Colors.white)),
    home: MainShell(connected: widget.connected, english: english, onLanguage: () => setState(() => english = !english)),
  );
}

class MainShell extends StatefulWidget {
  final bool connected, english; final VoidCallback onLanguage;
  const MainShell({super.key, required this.connected, required this.english, required this.onLanguage});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final client = widget.connected ? Supabase.instance.client : null;
    final service = client == null ? null : ContentService(client);
    final pages = [
      CollectionPage(service: service, english: widget.english, onLanguage: widget.onLanguage),
      MarketPage(service: service, english: widget.english, onLanguage: widget.onLanguage),
      StudioPage(service: service, english: widget.english, onLanguage: widget.onLanguage),
    ];
    return Scaffold(body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(backgroundColor: purple, indicatorColor: Colors.white,
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined,color:Colors.white), selectedIcon: const Icon(Icons.home,color:purple), label: widget.english?'Collection':'আমার সংগ্রহ'),
          NavigationDestination(icon: const Icon(Icons.storefront_outlined,color:Colors.white), selectedIcon: const Icon(Icons.storefront,color:purple), label: widget.english?'Music Market':'গানের ভাণ্ডার'),
          NavigationDestination(icon: const Icon(Icons.cell_tower,color:Colors.white), selectedIcon: const Icon(Icons.cell_tower,color:purple), label: widget.english?'Studio':'স্টুডিও'),
        ]));
  }
}

class Header extends StatelessWidget {
  final bool english; final VoidCallback onLanguage;
  const Header({super.key, required this.english, required this.onLanguage});
  @override Widget build(BuildContext context) => Container(height:66,padding:const EdgeInsets.symmetric(horizontal:18),
    decoration:BoxDecoration(color:purple,borderRadius:BorderRadius.circular(40),boxShadow:[BoxShadow(color:purple.withOpacity(.2),blurRadius:12,offset:const Offset(0,5))]),
    child:Row(children:[const Icon(Icons.search,color:Colors.white,size:28),const SizedBox(width:14),const Expanded(child:Text('THE SYLHETI VIBE',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,letterSpacing:1))),TextButton(onPressed:onLanguage,child:Text(english?'বাংলা':'EN',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),const Icon(Icons.more_vert,color:Colors.white)]));
}

class CollectionPage extends StatelessWidget {
  final ContentService? service; final bool english; final VoidCallback onLanguage;
  const CollectionPage({super.key,required this.service,required this.english,required this.onLanguage});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(18,14,18,24),children:[
    Header(english:english,onLanguage:onLanguage),const SizedBox(height:22),
    Text(english?'Baul Mahajans':'বাউল মহাজন',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800,color:purple)),
    const SizedBox(height:14),
    if(service==null) const Notice(textBn:'ইন্টারনেট সংযোগ বা Supabase কনফিগারেশন পাওয়া যায়নি।',textEn:'Supabase connection is unavailable.',english:false)
    else FutureBuilder<List<Map<String,dynamic>>>(future:service!.getArtists(),builder:(context,s){
      if(s.connectionState==ConnectionState.waiting)return const Center(child:Padding(padding:EdgeInsets.all(30),child:CircularProgressIndicator(color:purple)));
      if(s.hasError)return ErrorNotice(error:s.error.toString(),english:english,onRetry:()=> (context as Element).markNeedsBuild());
      final rows=s.data??[]; if(rows.isEmpty)return Notice(textBn:'এখনো কোনো শিল্পী যোগ করা হয়নি।',textEn:'No artists have been added yet.',english:english);
      return GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:rows.length,
        gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:.78,crossAxisSpacing:14,mainAxisSpacing:16),
        itemBuilder:(context,i)=>ArtistCard(row:rows[i],service:service!,english:english));
    })
  ]);
}

class ArtistCard extends StatelessWidget {
  final Map<String,dynamic> row; final ContentService service; final bool english;
  const ArtistCard({super.key,required this.row,required this.service,required this.english});
  @override Widget build(BuildContext context){
    final name=(english?row['name_en']:row['name_bn'])?.toString()??''; final image=row['image_url']?.toString()??'';
    return Material(color:Colors.white,borderRadius:BorderRadius.circular(20),elevation:3,clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ArtistDetail(row:row,service:service,english:english))),child:Column(children:[
        Expanded(child:Container(width:double.infinity,color:deepPurple,child:image.isNotEmpty?Image.network(image,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.person,size:75,color:Colors.white)):const Icon(Icons.person,size:75,color:Colors.white))),
        Padding(padding:const EdgeInsets.fromLTRB(6,12,6,4),child:Text(name,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800))),
        Padding(padding:const EdgeInsets.only(bottom:12),child:Text(english?'View songs':'গান দেখুন',style:const TextStyle(color:Colors.black54)))
      ])));
  }
}

class ArtistDetail extends StatelessWidget {
  final Map<String,dynamic> row; final ContentService service; final bool english;
  const ArtistDetail({super.key,required this.row,required this.service,required this.english});
  @override Widget build(BuildContext context){final title=(english?row['name_en']:row['name_bn'])?.toString()??'';final bio=(english?row['bio_en']:row['bio_bn'])?.toString()??'';
    return Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(18),children:[
      if((row['image_url']??'').toString().isNotEmpty)ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.network(row['image_url'],height:210,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:150,child:Icon(Icons.person,size:90))))
      else Container(height:170,decoration:BoxDecoration(color:purple,borderRadius:BorderRadius.circular(18)),child:const Icon(Icons.person,color:Colors.white,size:90)),
      if(bio.isNotEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:14),child:Text(bio,style:const TextStyle(fontSize:16))),
      const SizedBox(height:10),Text(english?'Songs':'গানের সংগ্রহ',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:purple)),
      FutureBuilder<List<Map<String,dynamic>>>(future:service.getPublishedSongs(artistId:row['id'].toString()),builder:(context,s){
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(s.hasError)return Text('${english?'Could not load songs':'গান লোড করা যায়নি'}: ${s.error}');
        final songs=s.data??[];if(songs.isEmpty)return Notice(textBn:'এই শিল্পীর প্রকাশিত গান পাওয়া যায়নি।',textEn:'No published songs found for this artist.',english:english);
        return Column(children:songs.map((song)=>SongTile(song:song,english:english)).toList());
      })
    ])));
  }
}

class MarketPage extends StatelessWidget {
  final ContentService? service; final bool english; final VoidCallback onLanguage;
  const MarketPage({super.key,required this.service,required this.english,required this.onLanguage});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[Header(english:english,onLanguage:onLanguage),const SizedBox(height:22),Text(english?'All published songs':'প্রকাশিত সকল গান',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:purple)),const SizedBox(height:12),
    if(service==null)Notice(textBn:'সার্ভার সংযোগ নেই।',textEn:'Server unavailable.',english:english)
    else FutureBuilder<List<Map<String,dynamic>>>(future:service!.getPublishedSongs(),builder:(context,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return Text('${s.error}');final songs=s.data??[];if(songs.isEmpty)return Notice(textBn:'এখনো কোনো প্রকাশিত গান নেই।',textEn:'No published songs yet.',english:english);return Column(children:songs.map((song)=>SongTile(song:song,english:english)).toList());})
  ]);
}

class SongTile extends StatefulWidget {final Map<String,dynamic> song;final bool english;const SongTile({super.key,required this.song,required this.english});@override State<SongTile> createState()=>_SongTileState();}
class _SongTileState extends State<SongTile>{bool loading=false,playing=false;final AudioPlayer player=AudioPlayer();
 @override void dispose(){player.dispose();super.dispose();}
 Future<void> play()async{final url=(widget.song['audio_url']??'').toString();if(url.isEmpty)return;try{setState(()=>loading=true);if(playing){await player.pause();setState(()=>playing=false);}else{await player.setUrl(url);await player.play();setState(()=>playing=true);}}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Audio error: $e')));}finally{if(mounted)setState(()=>loading=false);}}
 @override Widget build(BuildContext context){final title=(widget.english?widget.song['title_en']:widget.song['title_bn'])?.toString()??'';final cover=widget.song['cover_url']?.toString()??'';return Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)),child:ListTile(leading:ClipRRect(borderRadius:BorderRadius.circular(8),child:cover.isNotEmpty?Image.network(cover,width:54,height:54,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.music_note,color:purple)):const Icon(Icons.music_note,color:purple,size:35)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text((widget.song['singer']??'').toString()),trailing:IconButton(onPressed:loading?null:play,icon:loading?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):Icon(playing?Icons.pause_circle:Icons.play_circle,color:purple,size:34))));}
}

class StudioPage extends StatelessWidget {
 final ContentService? service;final bool english;final VoidCallback onLanguage;
 const StudioPage({super.key,required this.service,required this.english,required this.onLanguage});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[Header(english:english,onLanguage:onLanguage),const SizedBox(height:22),Text(english?'Studio':'স্টুডিও',style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:purple)),const SizedBox(height:8),Text(english?'Listen to live radio and studio programmes':'লাইভ রেডিও ও স্টুডিওর অনুষ্ঠান শুনুন',style:const TextStyle(color:Colors.black54)),const SizedBox(height:20),StudioTile(icon:Icons.album,title:english?'Studio Albums':'স্টুডিও অ্যালবাম',sub:english?'Music collections':'গানের সংকলন'),StudioTile(icon:Icons.people,title:english?'Baul Gathering':'বৈরাগী আড্ডা',sub:english?'Live sessions':'লাইভ সেশন'),StudioTile(icon:Icons.headphones,title:english?'Live Radio':'লাইভ রেডিও',sub:english?'Online radio stream':'অনলাইন রেডিও সম্প্রচার',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RadioPage(service:service,english:english))))]);
}
class StudioTile extends StatelessWidget {final IconData icon;final String title,sub;final VoidCallback? onTap;const StudioTile({super.key,required this.icon,required this.title,required this.sub,this.onTap});@override Widget build(BuildContext context)=>Card(color:purple,elevation:3,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),child:ListTile(onTap:onTap,contentPadding:const EdgeInsets.symmetric(horizontal:25,vertical:23),leading:Icon(icon,color:Colors.white,size:48),title:Text(title,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),subtitle:Text(sub,style:const TextStyle(color:Colors.white70)),trailing:const Icon(Icons.arrow_forward_ios,color:Colors.white,size:17)));}

class RadioPage extends StatefulWidget {final ContentService? service;final bool english;const RadioPage({super.key,required this.service,required this.english});@override State<RadioPage> createState()=>_RadioPageState();}
class _RadioPageState extends State<RadioPage>{final player=AudioPlayer();String stream='',station='';bool loading=false;String? error;
 @override void initState(){super.initState();load();}
 Future<void> load()async{try{final data=await widget.service?.getRadio();if(data!=null&&mounted)setState((){stream=(data['stream_url']??'').toString();station=(widget.english?data['title_en']:data['title_bn'])?.toString()??'';});}catch(e){if(mounted)setState(()=>error=e.toString());}}
 Future<void> toggle()async{if(stream.isEmpty){setState(()=>error=widget.english?'Radio stream URL has not been configured by admin.':'অ্যাডমিন এখনো রেডিও স্ট্রিম URL যুক্ত করেননি।');return;}try{setState(()=>loading=true);if(player.playing){await player.pause();}else{await player.setUrl(stream);await player.play();}setState(()=>error=null);}catch(e){setState(()=>error=e.toString());}finally{if(mounted)setState(()=>loading=false);}}
 @override void dispose(){player.dispose();super.dispose();}
 @override Widget build(BuildContext context){final configured=stream.trim().isNotEmpty;return Scaffold(appBar:AppBar(title:Text(widget.english?'Live Radio':'লাইভ রেডিও')),body:Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Container(width:190,height:190,decoration:const BoxDecoration(color:purple,shape:BoxShape.circle),child:const Icon(Icons.radio,color:Colors.white,size:100)),const SizedBox(height:25),const Text('THE SYLHETI VIBE RADIO',style:TextStyle(color:purple,fontWeight:FontWeight.w900,fontSize:20)),const SizedBox(height:8),Text(station.isEmpty?(widget.english?'Folk • Baul • Mormi':'লোকসংগীত • বাউল • মরমি'):station,style:const TextStyle(color:Colors.black54)),const SizedBox(height:20),if(!configured)Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:purple.withOpacity(.08),borderRadius:BorderRadius.circular(16)),child:Column(children:[const Icon(Icons.schedule,color:purple,size:30),const SizedBox(height:8),Text(widget.english?'Live broadcast coming soon':'লাইভ সম্প্রচার শিগগিরই শুরু হবে',textAlign:TextAlign.center,style:const TextStyle(color:purple,fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(height:5),Text(widget.english?'The radio stream will be enabled by the admin later.':'অ্যাডমিন পরবর্তীতে রেডিও স্ট্রিম লিংক যুক্ত করলে সম্প্রচার চালু হবে।',textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54))])),const SizedBox(height:20),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:purple,padding:const EdgeInsets.symmetric(horizontal:30,vertical:15)),onPressed:(!configured||loading)?null:toggle,icon:Icon(player.playing?Icons.pause:Icons.play_arrow),label:Text(loading?'...':(player.playing?(widget.english?'Pause':'বিরতি'):(widget.english?'Listen Live':'লাইভ শুনুন')))),if(error!=null)Padding(padding:const EdgeInsets.only(top:15),child:Text(error!,textAlign:TextAlign.center,style:const TextStyle(color:Colors.red)))]))));}}

class Notice extends StatelessWidget {final String textBn,textEn;final bool english;const Notice({super.key,required this.textBn,required this.textEn,required this.english});@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(18),child:Text(english?textEn:textBn,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54)));}
class ErrorNotice extends StatelessWidget {final String error;final bool english;final VoidCallback onRetry;const ErrorNotice({super.key,required this.error,required this.english,required this.onRetry});@override Widget build(BuildContext context)=>Column(children:[Text('${english?'Could not load':'লোড করা যায়নি'}: $error'),TextButton(onPressed:onRetry,child:Text(english?'Retry':'আবার চেষ্টা করুন'))]);}
