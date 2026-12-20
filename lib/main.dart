import 'dart:typed_data';
import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

@JS('wastelessClassifier.classify')
external JSPromise<JSString> classifyWasteImage(JSString dataUrl);

const forest = Color(0xff123b2d);
const leaf = Color(0xff4caa75);
const lime = Color(0xffd7f37a);
const paper = Color(0xfff6f5ed);

void main() => runApp(const WastelessApp());

class WastelessApp extends StatefulWidget {
  const WastelessApp({super.key});
  @override
  State<WastelessApp> createState() => _WastelessAppState();
}

class _WastelessAppState extends State<WastelessApp> {
  bool dark = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'WASTELESS',
        debugShowCheckedModeBanner: false,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: leaf),
            scaffoldBackgroundColor: paper,
            cardTheme: const CardThemeData(
                color: Colors.white,
                elevation: 0,
                margin: EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24))))),
        darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
                seedColor: leaf, brightness: Brightness.dark)),
        home: HomeShell(onTheme: (v) => setState(() => dark = v)),
      );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onTheme});
  final ValueChanged<bool> onTheme;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0, points = 120, reused = 3, recycled = 5;
  final completed = <String>{};
  final records = <String>[];
  String name = 'Norai',
      bio = 'Making small changes for a greener world.',
      email = 'norai@example.com';
  Uint8List? avatar;
  void saveAction(String action, String item) {
    setState(() {
      if (action == 'Recycle') recycled++;
      if (action == 'Reuse') reused++;
      points += 10;
      records.insert(0, '$action · $item · +10 Eco Points');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: IndexedStack(index: tab, children: [
          Dashboard(
              name: name,
              points: points,
              reused: reused,
              recycled: recycled,
              onScan: () => setState(() => tab = 2),
              onExplore: () => setState(() => tab = 1),
              records: records),
          IdeasPage(
              completed: completed,
              onComplete: (title) => setState(() {
                    completed.add(title);
                    reused++;
                    points += 15;
                    records.insert(0, 'Idea · $title · +15 Eco Points');
                  })),
          ScannerPage(onAction: saveAction),
          ImpactPage(
              points: points,
              reused: reused,
              recycled: recycled,
              records: records),
          ProfilePage(
              name: name,
              bio: bio,
              email: email,
              avatar: avatar,
              onTheme: widget.onTheme,
              onChanged: (n, b, e, a) => setState(() {
                    name = n;
                    bio = b;
                    email = e;
                    avatar = a;
                  })),
        ])),
        bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome),
                  label: 'Explore'),
              NavigationDestination(
                  icon: Icon(Icons.center_focus_strong),
                  selectedIcon: Icon(Icons.center_focus_strong),
                  label: 'Scan'),
              NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights),
                  label: 'Impact'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile'),
            ]),
      );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, [this.subtitle]);
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8)),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(subtitle!, style: TextStyle(color: Colors.grey.shade700))
        ]
      ]));
}

class Dashboard extends StatelessWidget {
  const Dashboard(
      {super.key,
      required this.name,
      required this.points,
      required this.reused,
      required this.recycled,
      required this.onScan,
      required this.onExplore,
      required this.records});
  final String name;
  final int points, reused, recycled;
  final VoidCallback onScan, onExplore;
  final List<String> records;
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
        Row(children: [
          Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: forest, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.eco_rounded, color: lime)),
          const SizedBox(width: 11),
          const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('WASTELESS',
                    style: TextStyle(
                        fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                Text('Don’t throw it away',
                    style: TextStyle(fontSize: 12, color: Colors.black54))
              ])),
          CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xffdff0d8),
              child: Text(name.isEmpty ? 'N' : name[0].toUpperCase(),
                  style: const TextStyle(
                      color: forest, fontWeight: FontWeight.bold)))
        ]),
        const SizedBox(height: 22),
        Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                    colors: [forest, Color(0xff1d6143)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight)),
            child: Stack(children: [
              Positioned(
                  right: -15,
                  top: -20,
                  child: Icon(Icons.eco,
                      size: 115, color: Colors.white.withValues(alpha: .07))),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('GOOD MORNING, ${name.toUpperCase()}  ☀️',
                    style: const TextStyle(
                        color: lime,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1)),
                const SizedBox(height: 12),
                const Text('A lighter footprint\nstarts right here.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1.12,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 15),
                Text('Give everyday items a second life.',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: .78))),
                const SizedBox(height: 18),
                FilledButton.icon(
                    onPressed: onScan,
                    style: FilledButton.styleFrom(
                        backgroundColor: lime, foregroundColor: forest),
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Scan an item'))
              ])
            ])),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: MiniStat(
                  value: '$points',
                  label: 'eco points',
                  icon: Icons.bolt_rounded)),
          const SizedBox(width: 10),
          Expanded(
              child: MiniStat(
                  value: '${reused + recycled}',
                  label: 'items saved',
                  icon: Icons.recycling_rounded))
        ]),
        const SizedBox(height: 22),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Small actions, real impact',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          TextButton(onPressed: onExplore, child: const Text('Explore ideas →'))
        ]),
        Row(children: [
          Expanded(
              child: ActionCard(
                  icon: Icons.local_florist_rounded,
                  title: 'Jar planter',
                  caption: 'Give glass a new job',
                  imageUrl: photoJars,
                  color: const Color(0xffe4f1d6),
                  onTap: onExplore)),
          const SizedBox(width: 10),
          Expanded(
              child: ActionCard(
                  icon: Icons.checkroom_rounded,
                  title: 'Cloth again',
                  caption: 'Reuse old cotton',
                  imageUrl: photoClothes,
                  color: const Color(0xffe0edf0),
                  onTap: onExplore))
        ]),
        const SizedBox(height: 20),
        const Text('Your latest actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        if (records.isEmpty)
          const Text('Your completed actions will appear here.')
        else
          ...records.take(3).map((r) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                  backgroundColor: Color(0xffe4f1d6),
                  child: Icon(Icons.check, color: forest)),
              title: Text(r, style: const TextStyle(fontSize: 13)),
              dense: true)),
      ]);
}

class MiniStat extends StatelessWidget {
  const MiniStat(
      {super.key,
      required this.value,
      required this.label,
      required this.icon});
  final String value, label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(21)),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: const Color(0xffe8f3dd),
            child: Icon(icon, color: forest)),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.black54))
        ])
      ]));
}

class ActionCard extends StatelessWidget {
  const ActionCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.caption,
      required this.imageUrl,
      required this.color,
      required this.onTap});
  final IconData icon;
  final String title, caption;
  final String imageUrl;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(22)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                    height: 86,
                    width: double.infinity,
                    child: Image.network(imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: color,
                            child: Icon(icon, color: forest, size: 35))))),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(caption, style: const TextStyle(fontSize: 11))
          ])));
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key, required this.onAction});
  final void Function(String, String) onAction;
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final picker = ImagePicker();
  Uint8List? bytes;
  String category = 'Plastic';
  bool busy = false;
  bool showResult = false;
  String chosenAction = '';
  String detectedLabel = '';
  bool confirmed = false;
  Future<void> choose(ImageSource source) async {
    setState(() => busy = true);
    try {
      final file = await picker.pickImage(
          source: source, imageQuality: 82, maxWidth: 1600);
      if (file != null) {
        final data = await file.readAsBytes();
        setState(() {
          bytes = data;
          showResult = true;
          chosenAction = '';
          confirmed = false;
          detectedLabel = 'Checking the photo…';
        });
        try {
          final result = await classifyWasteImage(
                  ('data:image/jpeg;base64,${base64Encode(data)}').toJS)
              .toDart;
          final parts = result.toDart.split('|');
          if (mounted && parts.length >= 2) {
            setState(() {
              category = parts[0];
              detectedLabel = parts[0] == 'Other'
                  ? 'Model sees “${parts[1]}” · please correct the material if needed'
                  : 'Suggested from “${parts[1]}” · please check the result';
            });
          }
        } catch (_) {
          if (mounted)
            setState(() {
              category = 'Other';
              detectedLabel =
                  'Could not identify this photo. You can correct the material.';
            });
        }
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not open this image source. Try the gallery.')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(20), children: [
        PageTitle(
            showResult ? 'Scan results' : 'Scan & rehome',
            showResult
                ? 'Here is a simple next step for your item.'
                : 'Snap a photo or choose one from your gallery.'),
        Container(
            height: 250,
            decoration: BoxDecoration(
                color: const Color(0xffdcebd7),
                borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: bytes == null
                ? Stack(alignment: Alignment.center, children: [
                    Positioned.fill(
                        child: Image.network(photoRecycle,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const ColoredBox(color: Color(0xffdcebd7)))),
                    Positioned.fill(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                          Colors.black.withValues(alpha: .05),
                          Colors.black.withValues(alpha: .42)
                        ])))),
                    const Icon(Icons.recycling_rounded,
                        size: 100, color: Color(0x99ffffff)),
                    Positioned(
                        top: 18,
                        left: 18,
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18)),
                            child: const Text('YOUR NEXT GOOD CHOICE',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 10,
                                    letterSpacing: .7)))),
                    if (bytes == null)
                      const Positioned(
                          bottom: 20,
                          child: Text(
                              'A better next step starts with one photo',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15)))
                  ])
                : Image.memory(bytes!,
                    fit: BoxFit.cover, width: double.infinity)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  onPressed: busy ? null : () => choose(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Take photo'),
                  style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15)))),
          const SizedBox(width: 10),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: busy ? null : () => choose(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose photo'),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15))))
        ]),
        if (bytes != null) ...[
          const SizedBox(height: 18),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const CircleAvatar(
                              backgroundColor: Color(0xffe7f1dd),
                              child: Icon(Icons.recycling, color: forest)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(
                                    category == 'Plastic'
                                        ? 'Plastic packaging'
                                        : '$category item',
                                    style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800)),
                                Text(detectedLabel,
                                    style: TextStyle(color: Colors.black54))
                              ])),
                          IconButton(
                              onPressed: () => setState(() {
                                    bytes = null;
                                    showResult = false;
                                    chosenAction = '';
                                  }),
                              icon: const Icon(Icons.close))
                        ]),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                            onPressed: () => _chooseMaterial(context),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Change material'),
                            style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact)),
                        const SizedBox(height: 8),
                        if (confirmed)
                          Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: const Color(0xffeaf4e3),
                                  borderRadius: BorderRadius.circular(16)),
                              child: Text(_scanAdvice(category, chosenAction),
                                  style: const TextStyle(height: 1.45))),
                        const SizedBox(height: 12),
                        Text(
                            confirmed
                                ? '$chosenAction instructions'
                                : 'Choose what you want to do',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 12, runSpacing: 10, children: [
                          _scanActionChip('Reuse'),
                          _scanActionChip('Recycle'),
                          _scanActionChip('Dispose')
                        ]),
                        if (chosenAction.isNotEmpty && !confirmed) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                  onPressed: () =>
                                      setState(() => confirmed = true),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label:
                                      Text('See $chosenAction instructions')))
                        ],
                        if (confirmed) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                  onPressed: () {
                                    widget.onAction(chosenAction, category);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                '$chosenAction saved to your Impact')));
                                    setState(() {
                                      bytes = null;
                                      showResult = false;
                                      chosenAction = '';
                                      confirmed = false;
                                    });
                                  },
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text('Mark as done')))
                        ]
                      ])))
        ],
        if (bytes == null) ...[
          const SizedBox(height: 16),
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: const Color(0xfffff0cb),
                  borderRadius: BorderRadius.circular(22)),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.tips_and_updates_outlined,
                    color: Color(0xff8b6920)),
                const SizedBox(width: 12),
                const Expanded(
                    child: Text(
                        'Choose a photo and WASTELESS will suggest its material and next steps. You can correct the suggestion if needed.',
                        style: TextStyle(height: 1.4)))
              ]))
        ],
        const SizedBox(height: 22)
      ]);

  Widget _scanActionChip(String action) => ActionChip(
      label: Text(chosenAction == action ? '$action ✓' : action),
      avatar: Icon(
          action == 'Reuse'
              ? Icons.auto_awesome
              : action == 'Recycle'
                  ? Icons.recycling
                  : Icons.delete_outline,
          size: 18),
      backgroundColor: chosenAction == action ? const Color(0xffd8edc7) : null,
      onPressed: () => setState(() {
            chosenAction = action;
            confirmed = false;
          }));

  void _chooseMaterial(BuildContext context) {
    const materials = [
      'Plastic',
      'Paper',
      'Glass',
      'Metal',
      'Organic',
      'Textile',
      'Electronics',
      'Other'
    ];
    showModalBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Correct the suggested material',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800))),
              ...materials.map((material) => ListTile(
                  title: Text(material),
                  trailing: material == category
                      ? const Icon(Icons.check, color: forest)
                      : null,
                  onTap: () {
                    setState(() {
                      category = material;
                      detectedLabel = 'Material corrected by you';
                      chosenAction = '';
                      confirmed = false;
                    });
                    Navigator.pop(context);
                  }))
            ])));
  }

  String _scanAdvice(String material, String action) {
    if (action == 'Dispose') {
      return switch (material) {
        'Plastic' =>
          'Empty and rinse it first. If your local service does not accept this plastic type, use a specialist drop-off or the general waste bin.',
        'Paper' =>
          'If the paper is wet, greasy, or food-soiled, place it in organics where accepted; otherwise use general waste.',
        'Glass' =>
          'Do not put broken glass in loose household recycling. Wrap sharp pieces safely and follow your local glass or general-waste guidance.',
        'Metal' =>
          'Empty it and check whether your local collection takes cans. If it is not accepted, use a metals drop-off.',
        'Organic' =>
          'Put food scraps in a home compost or municipal organics bin. Keep plastic and ordinary bags out.',
        'Textile' =>
          'Donate wearable fabric. For worn-out textiles, use a textile collection point; use household waste only when no route is available.',
        'Electronics' =>
          'Do not use household waste. Take the item and removable batteries to an e-waste collection point.',
        _ =>
          'Check the local waste guide before disposal. Keep batteries, chemicals, and electronics out of household waste.'
      };
    }
    return switch (material) {
      'Plastic' => action == 'Reuse'
          ? 'Wash and dry the container. Reuse it for storage or a small planter, away from heat and food unless it is food-safe.'
          : 'Rinse the container and check its resin number. PET 1 is commonly accepted; caps and soft films may need a separate drop-off.',
      'Paper' => action == 'Reuse'
          ? 'Use clean paper for notes, gift wrap, or a small organiser before recycling it.'
          : 'Keep paper clean and dry. Greasy or food-soiled paper usually belongs in compost or general waste, depending on local rules.',
      'Glass' => action == 'Reuse'
          ? 'Wash the jar and use it for storage, a vase, or a windowsill planter.'
          : 'Empty and rinse the jar or bottle. Remove the lid and follow local rules for glass colours and collection points.',
      'Metal' => action == 'Reuse'
          ? 'After washing, a can can become a desk holder or small planter. Smooth or cover sharp edges.'
          : 'Empty and rinse the can. Flatten only if your local collection instructions allow it.',
      'Organic' =>
        'Food scraps can go to a home compost or organics collection. Avoid packaging, stickers, and non-compostable bags.',
      'Textile' => action == 'Reuse'
          ? 'Repair the item, turn it into cleaning cloths, or pass wearable clothes to someone who can use them.'
          : 'Repair or donate wearable pieces. Put worn-out fabric into a textile collection point when available.',
      'Electronics' =>
        'Keep electronics and batteries out of household bins. Take them to an e-waste collection point.',
      _ =>
        'Check the item label and your local waste guide. When the material is unclear, keep it out of recycling until confirmed.'
    };
  }
}

class Idea {
  const Idea(this.title, this.description, this.time, this.icon, this.color,
      this.imageUrl);
  final String title, description, time, imageUrl;
  final IconData icon;
  final Color color;
}

const ideas = [
  Idea(
      'Jar to herb planter',
      'Turn a clean glass jar into a sunny windowsill home for herbs.',
      '20 min',
      Icons.local_florist_rounded,
      Color(0xffe3efd5),
      photoJars),
  Idea(
      'T-shirt to cleaning cloth',
      'Give soft old cotton a practical second life around the house.',
      '10 min',
      Icons.checkroom_rounded,
      Color(0xffe2edf0),
      photoClothes),
  Idea(
      'Box to desk organiser',
      'Transform cardboard packaging into a tidy desk companion.',
      '30 min',
      Icons.inventory_2_rounded,
      Color(0xffffebd8),
      photoRecycle),
  Idea('Tin can lantern', 'Make a warm little lantern from a rinsed tin can.',
      '25 min', Icons.light_rounded, Color(0xffeee5f6), photoWindowsill)
];

const photoJars =
    'https://images.unsplash.com/photo-1754859919030-e8c75918913c?auto=format&fit=crop&w=900&q=78';
const photoWindowsill =
    'https://images.unsplash.com/photo-1694827892620-e89ba89bf1c0?auto=format&fit=crop&w=900&q=78';
const photoRecycle =
    'https://images.unsplash.com/photo-1683084484325-7fec816f4e9b?auto=format&fit=crop&w=900&q=78';
const photoClothes =
    'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=900&q=78';

class IdeasPage extends StatelessWidget {
  const IdeasPage(
      {super.key, required this.completed, required this.onComplete});
  final Set<String> completed;
  final ValueChanged<String> onComplete;
  @override
  Widget build(BuildContext context) {
    final active = ideas.where((i) => !completed.contains(i.title)).toList();
    final done = ideas.where((i) => completed.contains(i.title)).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle('Give things a second life',
          'Little creative projects, one item at a time.'),
      Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
              color: forest, borderRadius: BorderRadius.circular(25)),
          child: Row(children: [
            const Icon(Icons.auto_awesome, color: lime, size: 31),
            const SizedBox(width: 14),
            Expanded(
                child: Text(
                    '${completed.length} of ${ideas.length} ideas completed',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)))
          ])),
      const SizedBox(height: 22),
      const Text('READY TO TRY',
          style: TextStyle(
              letterSpacing: 1.2,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: forest)),
      const SizedBox(height: 10),
      if (active.isEmpty)
        const Text('Lovely work — all ideas are complete!')
      else
        ...active.map((i) => IdeaCard(
            idea: i,
            done: false,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => IdeaDetail(
                        idea: i, onComplete: () => onComplete(i.title)))))),
      const SizedBox(height: 22),
      Row(children: [
        const Icon(Icons.task_alt, color: leaf),
        const SizedBox(width: 8),
        Text('COMPLETED (${done.length})',
            style: const TextStyle(
                letterSpacing: 1.2,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: forest))
      ]),
      const SizedBox(height: 10),
      if (done.isEmpty)
        const Text('Completed ideas will move here.')
      else
        ...done.map((i) => IdeaCard(
            idea: i,
            done: true,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => IdeaDetail(idea: i)))))
    ]);
  }
}

class IdeaCard extends StatelessWidget {
  const IdeaCard(
      {super.key, required this.idea, required this.done, required this.onTap});
  final Idea idea;
  final bool done;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(children: [
                Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                        color: idea.color,
                        borderRadius: BorderRadius.circular(18)),
                    clipBehavior: Clip.antiAlias,
                    child: Image.network(idea.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Icon(idea.icon, color: forest, size: 29))),
                const SizedBox(width: 13),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(idea.title,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text(idea.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 5),
                      Text('Easy · ${idea.time}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: forest,
                              fontWeight: FontWeight.w700))
                    ])),
                Icon(done ? Icons.check_circle : Icons.chevron_right,
                    color: done ? leaf : forest)
              ]))));
}

class IdeaDetail extends StatelessWidget {
  const IdeaDetail({super.key, required this.idea, this.onComplete});
  final Idea idea;
  final VoidCallback? onComplete;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Reuse idea')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        Container(
            height: 160,
            decoration: BoxDecoration(
                color: idea.color, borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Image.network(idea.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Icon(idea.icon, size: 75, color: forest))),
        const SizedBox(height: 18),
        Text(idea.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(idea.description),
        const SizedBox(height: 20),
        const Text('YOU WILL NEED',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 10),
        ...[
          'A clean item to reuse',
          'A few simple household supplies',
          'A little time and imagination'
        ].map((x) => ListTile(
            leading: const Icon(Icons.check_circle_outline, color: leaf),
            title: Text(x))),
        const SizedBox(height: 10),
        const Text('HOW TO START',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        const ListTile(
            leading: CircleAvatar(child: Text('1')),
            title: Text('Gather the materials and prepare a clean workspace.')),
        const ListTile(
            leading: CircleAvatar(child: Text('2')),
            title:
                Text('Follow the idea and adapt it to what you already have.')),
        if (onComplete != null)
          FilledButton.icon(
              onPressed: () {
                onComplete!();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check),
              label: const Text('Mark as completed'))
      ]));
}

class ImpactPage extends StatelessWidget {
  const ImpactPage(
      {super.key,
      required this.points,
      required this.reused,
      required this.recycled,
      required this.records});
  final int points, reused, recycled;
  final List<String> records;
  @override
  Widget build(BuildContext context) {
    final total = reused + recycled;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle(
          'Your impact', 'Every saved item is a small win for the planet.'),
      Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
              color: forest, borderRadius: BorderRadius.circular(28)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('YOUR ECO SCORE',
                style: TextStyle(
                    color: lime,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2)),
            const SizedBox(height: 9),
            Text('$points',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 44)),
            const Text('Eco Points collected',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 18),
            ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: LinearProgressIndicator(
                    value: (points % 200) / 200,
                    minHeight: 9,
                    backgroundColor: Colors.white24,
                    color: lime)),
            const SizedBox(height: 7),
            Text('${200 - (points % 200)} points to your next green level',
                style: const TextStyle(color: Colors.white70, fontSize: 11))
          ])),
      const SizedBox(height: 15),
      Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Your actions at a glance',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 14),
            SizedBox(
                height: 150,
                child: Row(children: [
                  Expanded(
                      child: CustomPaint(
                          painter:
                              DonutPainter(reused: reused, recycled: recycled),
                          child: Center(
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                Text('$total',
                                    style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w900)),
                                const Text('items',
                                    style: TextStyle(fontSize: 11))
                              ])))),
                  const SizedBox(width: 10),
                  Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LegendDot(color: leaf, label: 'Reused  $reused'),
                        const SizedBox(height: 13),
                        LegendDot(
                            color: Color(0xffa6d16c),
                            label: 'Recycled  $recycled')
                      ])
                ]))
          ])),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: MiniStat(
                value: '$reused',
                label: 'reused',
                icon: Icons.favorite_outline)),
        const SizedBox(width: 10),
        Expanded(
            child: MiniStat(
                value: '$recycled', label: 'recycled', icon: Icons.recycling))
      ]),
      const SizedBox(height: 20),
      const Text('Your journey',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      if (records.isEmpty)
        const Text('Save your first action and your journey starts here.')
      else
        ...records.map((r) => ListTile(
            leading: const Icon(Icons.check_circle_outline, color: leaf),
            title: Text(r, style: const TextStyle(fontSize: 13))))
    ]);
  }
}

class DonutPainter extends CustomPainter {
  DonutPainter({required this.reused, required this.recycled});
  final int reused, recycled;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2),
        radius = size.shortestSide * .37;
    final bg = Paint()
      ..color = const Color(0xffedf0e8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17;
    canvas.drawCircle(center, radius, bg);
    final sum = (reused + recycled).clamp(1, 9999);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    p.color = leaf;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -1.57,
        6.283 * reused / sum, false, p);
    p.color = const Color(0xffa6d16c);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        -1.57 + 6.283 * reused / sum, 6.283 * recycled / sum, false, p);
  }

  @override
  bool shouldRepaint(covariant DonutPainter old) =>
      old.reused != reused || old.recycled != recycled;
}

class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(fontSize: 12))
      ]);
}

class ProfilePage extends StatefulWidget {
  const ProfilePage(
      {super.key,
      required this.name,
      required this.bio,
      required this.email,
      required this.avatar,
      required this.onTheme,
      required this.onChanged});
  final String name, bio, email;
  final Uint8List? avatar;
  final ValueChanged<bool> onTheme;
  final void Function(String, String, String, Uint8List?) onChanged;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final nameCtrl = TextEditingController(text: widget.name),
      bioCtrl = TextEditingController(text: widget.bio),
      emailCtrl = TextEditingController(text: widget.email);
  final picker = ImagePicker();
  Uint8List? photo;
  bool dark = false;
  Future<void> pickPhoto() async {
    final f = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80, maxWidth: 1000);
    if (f != null) {
      final data = await f.readAsBytes();
      setState(() => photo = data);
    }
  }

  Future<void> edit() async {
    await showDialog(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Edit your profile'),
                content: SizedBox(
                    width: 380,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Name')),
                      TextField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Contact email')),
                      TextField(
                          controller: bioCtrl,
                          decoration:
                              const InputDecoration(labelText: 'About me'),
                          maxLines: 3)
                    ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () {
                        widget.onChanged(
                            nameCtrl.text, bioCtrl.text, emailCtrl.text, photo);
                        Navigator.pop(c);
                      },
                      child: const Text('Save'))
                ]));
  }

  @override
  Widget build(BuildContext context) {
    final image = photo ?? widget.avatar;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle('Your profile', 'Your little corner of WASTELESS.'),
      Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              color: forest, borderRadius: BorderRadius.circular(28)),
          child: Column(children: [
            Stack(children: [
              CircleAvatar(
                  radius: 48,
                  backgroundColor: lime,
                  backgroundImage: image == null ? null : MemoryImage(image),
                  child: image == null
                      ? Text(
                          widget.name.isEmpty
                              ? 'N'
                              : widget.name[0].toUpperCase(),
                          style: const TextStyle(
                              fontSize: 35,
                              color: forest,
                              fontWeight: FontWeight.w900))
                      : null),
              Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                      onPressed: pickPhoto,
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: forest),
                      icon: const Icon(Icons.add_a_photo_outlined, size: 17)))
            ]),
            const SizedBox(height: 12),
            Text(widget.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            Text(widget.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70))
          ])),
      const SizedBox(height: 14),
      Card(
          child: Column(children: [
        ListTile(
            leading: const Icon(Icons.alternate_email, color: forest),
            title: const Text('Contact'),
            subtitle: Text(widget.email),
            trailing: IconButton(
                onPressed: edit, icon: const Icon(Icons.edit_outlined))),
        const Divider(height: 1, indent: 18, endIndent: 18),
        ListTile(
            leading: const Icon(Icons.person_outline, color: forest),
            title: const Text('About me'),
            subtitle: Text(widget.bio),
            isThreeLine: true,
            trailing: IconButton(
                onPressed: edit, icon: const Icon(Icons.edit_outlined)))
      ])),
      const SizedBox(height: 12),
      Card(
          child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined, color: forest),
              title: const Text('Dark appearance'),
              value: dark,
              onChanged: (v) {
                setState(() => dark = v);
                widget.onTheme(v);
              })),
      const SizedBox(height: 12),
      FilledButton.icon(
          onPressed: edit,
          icon: const Icon(Icons.manage_accounts_outlined),
          label: const Text('Edit profile')),
      TextButton.icon(
          onPressed: () => setState(() => photo = null),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Remove profile photo'))
    ]);
  }
}
