import 'package:flutter/material.dart';

void main() => runApp(const WastelessApp());

class WastelessApp extends StatefulWidget {
  const WastelessApp({super.key});
  @override
  State<WastelessApp> createState() => _WastelessAppState();
}

class _WastelessAppState extends State<WastelessApp> {
  ThemeMode mode = ThemeMode.light;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WASTELESS', debugShowCheckedModeBanner: false, themeMode: mode,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176b4d), brightness: Brightness.light), scaffoldBackgroundColor: const Color(0xfff8f7f0), cardTheme: const CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))))),
    darkTheme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff48c78e), brightness: Brightness.dark)),
    home: HomeShell(onThemeChanged: (dark) => setState(() => mode = dark ? ThemeMode.dark : ThemeMode.light)),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onThemeChanged});
  final ValueChanged<bool> onThemeChanged;
  @override State<HomeShell> createState() => _HomeShellState();
}
class _HomeShellState extends State<HomeShell> {
  int index = 0; int points = 120; int reused = 3; int recycled = 5;
  final records = <String>[];
  @override Widget build(BuildContext context) {
    final pages = [
      Dashboard(points: points, reused: reused, recycled: recycled, onScan: () => setState(() => index = 2), records: records),
      IdeasPage(onComplete: (name) { setState(() { reused++; points += 15; records.insert(0, 'Reuse · $name · +15 Eco Points'); }); _notice('Idea completed · +15 Eco Points'); }),
      ScannerPage(onAction: (action, category) { setState(() { if(action == 'Recycle') recycled++; if(action == 'Reuse') reused++; points += 10; records.insert(0, '$action · $category · +10 Eco Points'); index = 0; }); _notice('$action saved · +10 Eco Points'); }),
      ImpactPage(points: points, reused: reused, recycled: recycled, records: records),
      SettingsPage(onThemeChanged: widget.onThemeChanged),
    ];
    return Scaffold(body: SafeArea(child: pages[index]), bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (v) => setState(() => index=v), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label:'Home'), NavigationDestination(icon: Icon(Icons.lightbulb_outline), label:'Explore'), NavigationDestination(icon: Icon(Icons.center_focus_strong), label:'Scan'), NavigationDestination(icon: Icon(Icons.insights_outlined), label:'Impact'), NavigationDestination(icon: Icon(Icons.person_outline), label:'Profile')]));
  }
  void _notice(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.points, required this.reused, required this.recycled, required this.onScan, required this.records});
  final int points, reused, recycled; final VoidCallback onScan; final List<String> records;
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    Row(children:[const CircleAvatar(backgroundColor: Color(0xffdff4dc), child: Icon(Icons.eco, color: Color(0xff176b4d))), const SizedBox(width:12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text('WASTELESS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing:1.2)), Text('Small actions, lighter footprint')])), IconButton(onPressed: onScan, icon: const Icon(Icons.notifications_none))]),
    const SizedBox(height:22), const Text('Make waste matter less.', style: TextStyle(fontSize:30, height:1.1, fontWeight:FontWeight.w800)), const SizedBox(height:8), const Text('Choose a better next step for the things you no longer need.'),
    const SizedBox(height:20), Card(color: const Color(0xff102b23), child: Padding(padding: const EdgeInsets.all(20), child: Row(children:[const Expanded(child: Column(crossAxisAlignment:CrossAxisAlignment.start, children:[Text('YOUR ECO LEVEL', style: TextStyle(color: Color(0xffc7f36b), fontSize:11, letterSpacing:1.2)), SizedBox(height:5), Text('Green Starter', style: TextStyle(color:Colors.white, fontSize:20,fontWeight:FontWeight.bold)), Text('Keep your good habits growing', style:TextStyle(color:Colors.white70))])), Text('$points', style: const TextStyle(color:Color(0xffc7f36b), fontSize:34,fontWeight:FontWeight.w800)), const Text(' pts', style:TextStyle(color:Colors.white))]))),
    const SizedBox(height:12), FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:const Color(0xff176b4d), foregroundColor:Colors.white, padding:const EdgeInsets.symmetric(vertical:18), shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))), onPressed:onScan, icon:const Icon(Icons.center_focus_strong), label:const Text('Scan your waste', style:TextStyle(fontWeight:FontWeight.bold))),
    const SizedBox(height:22), const SectionTitle('Your impact'), Row(children:[Expanded(child:MetricCard(label:'Reused', value:'$reused', icon:Icons.recycling)), const SizedBox(width:10), Expanded(child:MetricCard(label:'Recycled', value:'$recycled', icon:Icons.loop))]),
    const SizedBox(height:22), const SectionTitle('Give it a second life'), ...ideaData.take(2).map((idea) => IdeaTile(idea:idea, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => IdeaDetail(idea:idea))))),
    const SizedBox(height:18), const SectionTitle('Recent activity'), if(records.isEmpty) const Text('Your saved actions will show up here.') else ...records.take(3).map((r)=>ListTile(leading:const Icon(Icons.check_circle_outline), title:Text(r))),
  ]);
}
class SectionTitle extends StatelessWidget { const SectionTitle(this.title,{super.key}); final String title; @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:10), child:Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold))); }
class MetricCard extends StatelessWidget { const MetricCard({super.key, required this.label, required this.value, required this.icon}); final String label,value; final IconData icon; @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:const Color(0xff176b4d)),const SizedBox(height:8),Text(value,style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold)),Text(label)]))); }

class WasteScannerPage extends StatefulWidget { const WasteScannerPage({super.key, required this.onAction}); final void Function(String,String) onAction; @override State<WasteScannerPage> createState()=>_WasteScannerPageState(); }
class ScannerPage extends WasteScannerPage { const ScannerPage({super.key,required super.onAction}); }
class _WasteScannerPageState extends State<WasteScannerPage> { String category='Plastic'; @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Waste scanner',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('Choose a category manually. Image recognition is not connected.'),const SizedBox(height:22),Card(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Icon(Icons.photo_camera_outlined,size:56,color:Color(0xff176b4d)),const SizedBox(height:12),const Text('Camera and gallery support can be enabled after plugin setup.'),const SizedBox(height:12),DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Item category'),items:['Plastic','Paper','Glass','Metal','Organic','Textile','Electronic Waste','Other'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>setState(()=>category=v!))]))),const SizedBox(height:16),const Text('What would you like to do?',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),...['Reuse','Recycle','Dispose'].map((action)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Card(child:ListTile(title:Text(action,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(action=='Reuse'?'Find another purpose for it':action=='Recycle'?'Check local sorting guidance':'Choose a safe disposal route'),trailing:const Icon(Icons.arrow_forward),onTap:()=>widget.onAction(action,category)))))]); }

const ideaData=[Idea('Jar to herb planter','Turn a glass jar into a compact windowsill planter.','Easy','20 min',['Clean jar','Small stones','Potting soil','Herb seedling'],['Wash and dry the jar.','Add a thin drainage layer of stones.','Add soil and plant the herb.','Place in a bright spot and water lightly.']),Idea('T-shirt to cleaning cloth','Give a worn cotton shirt a useful second life.','Easy','10 min',['Old cotton T-shirt','Fabric scissors'],['Wash and dry the shirt.','Cut away seams and buttons.','Cut fabric into practical cloth sizes.','Use for dusting or household cleaning.']),Idea('Box to desk organiser','Reuse cardboard packaging to tidy small supplies.','Easy','30 min',['Cardboard box','Scissors','Paper or paint'],['Trim the box to the desired height.','Reinforce edges with folded card.','Decorate with reused paper.','Sort stationery into the organiser.'])];
class Idea { const Idea(this.title,this.description,this.difficulty,this.time,this.materials,this.steps); final String title,description,difficulty,time; final List<String> materials,steps; }
class IdeasPage extends StatelessWidget { const IdeasPage({super.key,required this.onComplete}); final ValueChanged<String> onComplete; @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Second life ideas',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),const Text('Simple projects that keep useful materials in circulation.'),const SizedBox(height:16),...ideaData.map((i)=>IdeaTile(idea:i,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>IdeaDetail(idea:i,onComplete:()=>onComplete(i.title)))))]); }
class IdeaTile extends StatelessWidget { const IdeaTile({super.key,required this.idea,required this.onTap}); final Idea idea; final VoidCallback onTap; @override Widget build(BuildContext context)=>Card(child:ListTile(contentPadding:const EdgeInsets.all(14),leading:CircleAvatar(backgroundColor:const Color(0xffe5f5df),child:Icon(idea.title.startsWith('Jar')?Icons.local_florist:Icons.auto_awesome,color:const Color(0xff176b4d))),title:Text(idea.title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${idea.difficulty} · ${idea.time}\n${idea.description}'),isThreeLine:true,trailing:const Icon(Icons.chevron_right),onTap:onTap)); }
class IdeaDetail extends StatelessWidget { const IdeaDetail({super.key,required this.idea,this.onComplete}); final Idea idea; final VoidCallback? onComplete; @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Reuse idea')),body:ListView(padding:const EdgeInsets.all(22),children:[Text(idea.title,style:const TextStyle(fontSize:27,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(idea.description),const SizedBox(height:18),Text('${idea.difficulty} · ${idea.time}'),const SizedBox(height:20),const SectionTitle('Materials'),...idea.materials.map((m)=>ListTile(leading:const Icon(Icons.circle,size:9),title:Text(m))),const SizedBox(height:16),const SectionTitle('Steps'),...idea.steps.asMap().entries.map((e)=>ListTile(leading:CircleAvatar(radius:14,child:Text('${e.key+1}')),title:Text(e.value))),if(onComplete!=null)FilledButton(onPressed:(){onComplete!();Navigator.pop(context);},child:const Text('Mark as completed'))])); }

class ImpactPage extends StatelessWidget { const ImpactPage({super.key,required this.points,required this.reused,required this.recycled,required this.records}); final int points,reused,recycled; final List<String> records; @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Eco impact',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),const Text('Your figures come from actions saved in this session.'),const SizedBox(height:18),MetricCard(label:'Eco Points',value:'$points',icon:Icons.stars),MetricCard(label:'Items reused',value:'$reused',icon:Icons.recycling),MetricCard(label:'Items recycled',value:'$recycled',icon:Icons.loop),const SizedBox(height:14),const Text('Impact counts actions only. No carbon or weight estimates are shown because no verified calculation method is configured.'),const SizedBox(height:20),const SectionTitle('Action history'),if(records.isEmpty)const Text('No actions saved yet.') else ...records.map((r)=>ListTile(leading:const Icon(Icons.history),title:Text(r)))]); }
class SettingsPage extends StatefulWidget { const SettingsPage({super.key,required this.onThemeChanged}); final ValueChanged<bool> onThemeChanged; @override State<SettingsPage> createState()=>_SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage> { bool dark=false; @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Profile & settings',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),const SizedBox(height:20),const CircleAvatar(radius:34,child:Icon(Icons.person,size:34)),const SizedBox(height:10),const Text('Guest eco explorer',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold)),const Text('Local demo profile',textAlign:TextAlign.center),const SizedBox(height:20),SwitchListTile(title:const Text('Dark theme'),value:dark,onChanged:(v){setState(()=>dark=v);widget.onThemeChanged(v);}),const ListTile(leading:Icon(Icons.info_outline),title:Text('About WASTELESS'),subtitle:Text('A local demo. Sign-in and cloud sync are not configured.'))]); }
