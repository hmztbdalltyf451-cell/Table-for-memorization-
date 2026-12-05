import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const ch = MethodChannel('guard');

const cLeather1 = Color(0xFF4E342E);
const cLeather2 = Color(0xFF2D1B17);
const cBronze = Color(0xFFB8860B);
const cGold = Color(0xFFC5A059);
const cDark = Color(0xFF1A0F0D);
const cCream = Color(0xFFF5E6D3);
const cParch = Color(0xFFD7C4A3);
const cWood = Color(0xFF3B2516);
const cWood2 = Color(0xFF26160C);
const cIron = Color(0xFF545B61);
const cSlate1 = Color(0xFF4A5559);
const cSlate2 = Color(0xFF2B3236);
const cPewter = Color(0xFF8C969E);
const cAmber1 = Color(0xFFD48817);
const cAmber2 = Color(0xFF9C5B08);
const cBright = Color(0xFFFFD54F);
const cBrass = Color(0xFFA68346);

const dayOrder = [7, 1, 2, 3, 4, 5, 6];
const dayNames = {7: 'السبت', 1: 'الأحد', 2: 'الاثنين', 3: 'الثلاثاء', 4: 'الأربعاء', 5: 'الخميس', 6: 'الجمعة'};
const typeNames = {'study': 'مذاكرة', 'rest': 'راحة', 'inst': 'معهد', 'off': 'عطلة'};

const defBlocked = [
  'com.whatsapp',
  'com.whatsapp.w4b',
  'com.dts.freefiremax',
  'com.dts.freefireth',
  'com.instagram.android',
  'com.google.android.youtube',
  'com.facebook.katana',
  'com.zhiliaoapp.musically',
  'com.snapchat.android',
  'org.telegram.messenger',
];

// ---------------------------------------------------------------- model
class S {
  String id;
  int dow, start, end;
  String type, subject, task;
  S(this.id, this.dow, this.start, this.end, this.type, this.subject, this.task);
  Map<String, dynamic> toJson() => {
        'id': id,
        'dow': dow,
        'start': start,
        'end': end,
        'type': type,
        'subject': subject,
        'task': task,
      };
  factory S.fromJson(Map<String, dynamic> j) =>
      S(j['id'] as String, j['dow'] as int, j['start'] as int, j['end'] as int, j['type'] as String,
          (j['subject'] ?? '') as String, (j['task'] ?? '') as String);
}

int tm(String t) {
  final p = t.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String fmt(int m) {
  final h = m ~/ 60;
  final mi = m % 60;
  final ap = h >= 12 ? 'م' : 'ص';
  var h12 = h % 12;
  if (h12 == 0) h12 = 12;
  return '$h12:${mi.toString().padLeft(2, '0')} $ap';
}

List<String> evA(String s1, String rv, String s2, String s3) => [
      '12:30-13:30|rest|غداء وراحة',
      '13:30-15:30|study|$s1',
      '15:30-15:45|rest|راحة وتجهيز',
      '15:45-16:15|study|مراجعة: $rv',
      '16:30-20:00|inst|المعهد',
      '20:00-20:30|rest|عشاء وراحة',
      '20:30-22:00|study|$s2',
      '22:00-22:30|rest|راحة بدون جوال',
      '22:30-23:30|study|$s3',
      '23:30-23:59|rest|وقت النوم',
    ];

List<String> evB(String s1, String rv, String s2) => [
      '12:30-13:30|rest|غداء وراحة',
      '13:30-15:30|study|$s1',
      '15:30-15:45|rest|راحة وتجهيز',
      '15:45-16:15|study|مراجعة: $rv',
      '16:30-21:15|inst|المعهد',
      '21:15-21:45|rest|عشاء وراحة',
      '21:45-23:15|study|$s2',
      '23:30-23:59|rest|وقت النوم',
    ];

List<S> defaults() {
  final out = <S>[];
  var n = 0;
  void day(int d, List<String> rows) {
    for (final r in rows) {
      final p = r.split('|');
      final t = p[0].split('-');
      out.add(S('s${n++}', d, tm(t[0]), tm(t[1]), p[1], p[2], ''));
    }
  }

  day(7, evA('تاريخ', 'إنجليزي', 'فلسفة', 'عربي'));
  day(1, evB('جغرافيا', 'تاريخ', 'إنجليزي'));
  day(2, evA('فلسفة', 'جغرافيا', 'تاريخ', 'عربي'));
  day(3, evB('إنجليزي', 'عربي', 'جغرافيا'));
  day(4, evA('تاريخ', 'فلسفة', 'فلسفة', 'إنجليزي'));
  day(5, [
    '12:30-13:30|rest|غداء وراحة',
    '13:30-15:30|study|جغرافيا',
    '15:30-15:45|rest|راحة وتجهيز',
    '15:45-16:15|study|مراجعة: إنجليزي',
    '16:30-20:30|inst|المعهد',
    '20:30-23:59|off|عطلة',
  ]);
  day(6, [
    '12:00-13:00|rest|استيقاظ وفطور',
    '13:00-15:00|study|تاريخ',
    '15:00-15:15|rest|راحة',
    '15:15-17:15|study|جغرافيا',
    '17:15-18:00|rest|غداء وراحة',
    '18:00-20:00|study|فلسفة',
    '20:00-20:15|rest|راحة',
    '20:15-22:15|study|إنجليزي',
    '22:15-22:45|rest|عشاء وراحة',
    '22:45-23:30|study|تربية إسلامية وعربي',
    '23:30-23:59|rest|وقت النوم',
  ]);
  return out;
}

// ---------------------------------------------------------------- widgets
enum Kind { primary, secondary, premium }

class WButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final Kind kind;
  final bool small;
  final IconData? icon;
  const WButton(this.text, this.onTap, {super.key, this.kind = Kind.primary, this.small = false, this.icon});
  @override
  State<WButton> createState() => _WBState();
}

class _WBState extends State<WButton> {
  bool down = false;

  Widget dot() => Container(
        width: 5,
        height: 5,
        decoration: const BoxDecoration(color: cPewter, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    final k = widget.kind;
    final g = k == Kind.primary
        ? [cLeather1, cLeather2]
        : k == Kind.secondary
            ? [cSlate1, cSlate2]
            : [cAmber1, cAmber2];
    final bc = k == Kind.primary ? cBronze : (k == Kind.secondary ? cPewter : cBright);
    final tc = k == Kind.primary ? cCream : (k == Kind.secondary ? const Color(0xFFECEFF1) : Colors.white);
    return GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapUp: (_) {
        setState(() => down = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => down = false),
      child: Transform.translate(
        offset: Offset(0, down ? 2 : 0),
        child: Container(
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: cDark,
            borderRadius: BorderRadius.circular(5),
            boxShadow: down ? [] : const [BoxShadow(color: Colors.black87, offset: Offset(0, 3))],
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: widget.small ? 12 : 18, vertical: widget.small ? 8 : 13),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: down ? [g[1], g[1]] : g,
              ),
              border: Border.all(color: bc, width: 2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (k == Kind.secondary) dot(),
                if (k == Kind.secondary) const SizedBox(width: 8),
                if (widget.icon != null) Icon(widget.icon, color: tc, size: widget.small ? 16 : 20),
                if (widget.icon != null) const SizedBox(width: 6),
                Text(
                  widget.text,
                  style: TextStyle(
                    color: tc,
                    fontWeight: FontWeight.w900,
                    fontSize: widget.small ? 14 : 16,
                    shadows: const [Shadow(color: cDark, offset: Offset(1, 1))],
                  ),
                ),
                if (k == Kind.secondary) const SizedBox(width: 8),
                if (k == Kind.secondary) dot(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CloseX extends StatelessWidget {
  final VoidCallback onTap;
  const CloseX(this.onTap, {super.key});

  Widget rivet(double? t, double? b, double? l, double? r) => Positioned(
        top: t,
        bottom: b,
        left: l,
        right: r,
        child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: cGold, shape: BoxShape.circle)),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform.rotate(
        angle: 0.052,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF5D3A24),
            border: Border.all(color: cBronze, width: 2),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Stack(children: [
            rivet(2, null, 2, null),
            rivet(2, null, null, 2),
            rivet(null, 2, 2, null),
            rivet(null, 2, null, 2),
            const Center(child: Text('X', style: TextStyle(color: cCream, fontWeight: FontWeight.w900, fontSize: 17))),
          ]),
        ),
      ),
    );
  }
}

class Hud extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const Hud(this.icon, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cBrass, width: 2)),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: cBrass, width: 1),
            gradient: const RadialGradient(colors: [Color(0xFF3A2E27), Color(0xFF14100D)]),
          ),
          child: Icon(icon, color: cCream),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  final String? title;
  final Widget child;
  final VoidCallback? onClose;
  final bool fill;
  const Panel({super.key, this.title, required this.child, this.onClose, this.fill = false});

  Widget corner(double? t, double? b, double? l, double? r) => Positioned(
        top: t,
        bottom: b,
        left: l,
        right: r,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: cIron, border: Border.all(color: cDark), borderRadius: BorderRadius.circular(2)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final body = Container(
      width: double.infinity,
      color: cParch,
      padding: EdgeInsets.fromLTRB(14, title == null ? 14 : 58, 14, 14),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: cLeather2, fontSize: 16),
        child: child,
      ),
    );
    return Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: cWood2,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: cWood2, width: 6),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Stack(children: [
        fill ? Positioned.fill(child: body) : body,
        if (title != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 46,
              color: cWood,
              alignment: Alignment.center,
              child: Text(title!, style: const TextStyle(color: cCream, fontSize: 20, fontWeight: FontWeight.w900)),
            ),
          ),
        if (onClose != null) Positioned(top: 6, left: 6, child: CloseX(onClose!)),
        corner(0, null, 0, null),
        corner(0, null, null, 0),
        corner(null, 0, 0, null),
        corner(null, 0, null, 0),
      ]),
    );
  }
}

InputDecoration deco(String h) => InputDecoration(
      hintText: h,
      hintStyle: const TextStyle(color: Color(0x99261A12)),
      filled: true,
      fillColor: const Color(0x33FFFFFF),
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(3)), borderSide: BorderSide(color: cBronze, width: 2)),
      enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(3)), borderSide: BorderSide(color: cBronze, width: 2)),
      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(3)), borderSide: BorderSide(color: cAmber1, width: 2)),
    );

// ---------------------------------------------------------------- app
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حارس الدراسة',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: cWood2,
        colorScheme: const ColorScheme.dark(primary: cGold),
      ),
      builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w ?? const SizedBox()),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  int tab = 0;
  int day = DateTime.now().weekday % 7 + 1;
  List<S> sched = [];
  Set<String> blocked = {};
  List<Map<String, String>> apps = [];
  bool musicOn = false;
  String musicName = '';
  Map<String, bool> st = {};
  bool loaded = false;
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> load() async {
    final m = await ch.invokeMapMethod<String, dynamic>('load') ?? <String, dynamic>{};
    final sj = m['sched'] as String?;
    if (sj == null) {
      sched = defaults();
    } else {
      sched = (jsonDecode(sj) as List).map((e) => S.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    final bj = m['blocked'] as String?;
    if (bj == null) {
      blocked = defBlocked.toSet();
    } else {
      blocked = (jsonDecode(bj) as List).map((e) => e.toString()).toSet();
    }
    musicOn = m['musicOn'] == true;
    musicName = (m['musicName'] as String?) ?? '';
    if (sj == null || bj == null) await save();
    final l = await ch.invokeListMethod<dynamic>('apps') ?? [];
    apps = l.map((e) => Map<String, String>.from(e as Map)).toList();
    await refresh();
    if (mounted) setState(() => loaded = true);
  }

  Future<void> refresh() async {
    final r = await ch.invokeMapMethod<String, dynamic>('status') ?? <String, dynamic>{};
    if (mounted) setState(() => st = r.map((k, v) => MapEntry(k, v == true)));
  }

  Future<void> save() {
    return ch.invokeMethod('save', {
      'sched': jsonEncode(sched.map((e) => e.toJson()).toList()),
      'blocked': jsonEncode(blocked.toList()),
      'musicOn': musicOn,
    });
  }

  void snack(String t) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: cWood));
  }

  // ------------------------------------------------------------ pages
  Widget chk(String title, String key, String method) {
    final ok = st[key] == true;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? const Color(0xFF2E7D32) : const Color(0xFFB71C1C)),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
        if (!ok)
          WButton('تفعيل', () async {
            await ch.invokeMethod(method);
            await Future.delayed(const Duration(seconds: 2));
            refresh();
          }, kind: Kind.premium, small: true),
      ]),
    );
  }

  Widget homePage() {
    final ready = st.values.where((v) => v).length;
    return ListView(padding: const EdgeInsets.all(8), children: [
      Panel(
        title: 'الحماية ($ready/5)',
        child: Column(children: [
          chk('خدمة منع التطبيقات (إمكانية الوصول)', 'acc', 'openAcc'),
          chk('الظهور فوق التطبيقات', 'ovl', 'openOvl'),
          chk('الإشعارات', 'ntf', 'askNtf'),
          chk('منع الحذف (مسؤول الجهاز)', 'adm', 'askAdm'),
          chk('عدم تقييد البطارية', 'bat', 'askBat'),
          const SizedBox(height: 6),
          const Text('فعّل الخمسة كلها ليعمل المنبه والمنع بدون إنترنت.', style: TextStyle(fontSize: 13)),
        ]),
      ),
      Panel(
        title: 'تجربة',
        child: Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
          WButton('شاشة المذاكرة', () => ch.invokeMethod('testStudy'), kind: Kind.secondary, icon: Icons.alarm),
          WButton('شاشة المنع', () => ch.invokeMethod('testBlock'), kind: Kind.secondary, icon: Icons.block),
        ]),
      ),
      Panel(
        title: 'الموسيقى',
        child: Column(children: [
          Text(musicName.isEmpty ? 'لم تختر موسيقى بعد' : 'الملف: $musicName', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            WButton('اختر موسيقى', () async {
              final n = await ch.invokeMethod<String>('pickMusic');
              if (n != null) {
                setState(() => musicName = n);
              }
            }, icon: Icons.library_music),
            WButton(musicOn ? 'الموسيقى: تعمل' : 'الموسيقى: متوقفة', () {
              setState(() => musicOn = !musicOn);
              save();
            }, kind: musicOn ? Kind.premium : Kind.secondary, small: true),
            Hud(Icons.play_arrow, () => ch.invokeMethod('musicTest')),
            Hud(Icons.stop, () => ch.invokeMethod('musicStop')),
          ]),
          const SizedBox(height: 8),
          const Text('تبدأ الموسيقى عندما تضغط "ابدأ المذاكرة" وتتوقف عند نهاية الحصة.', style: TextStyle(fontSize: 13)),
        ]),
      ),
    ]);
  }

  Widget sessionTile(S s) {
    final ic = s.type == 'study'
        ? Icons.menu_book
        : s.type == 'rest'
            ? Icons.coffee
            : s.type == 'inst'
                ? Icons.account_balance
                : Icons.beach_access;
    return GestureDetector(
      onTap: () => edit(s),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: s.type == 'study' ? const Color(0x33B8860B) : const Color(0x22000000),
          border: Border.all(color: cBronze, width: 1.5),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(children: [
          Icon(ic, color: cLeather1),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.subject.isEmpty ? typeNames[s.type]! : s.subject, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              Text('من ${fmt(s.start)} إلى ${fmt(s.end)}', style: const TextStyle(fontSize: 13)),
              if (s.task.isNotEmpty) Text('احفظ: ${s.task}', style: const TextStyle(fontSize: 13, color: Color(0xFF7A2E0E))),
            ]),
          ),
          const Icon(Icons.edit, size: 18, color: cLeather1),
        ]),
      ),
    );
  }

  Widget schedulePage() {
    final list = sched.where((s) => s.dow == day).toList()..sort((a, b) => a.start.compareTo(b.start));
    return ListView(padding: const EdgeInsets.all(8), children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final d in dayOrder)
            Padding(
              padding: const EdgeInsets.all(3),
              child: WButton(dayNames[d]!, () => setState(() => day = d), kind: day == d ? Kind.premium : Kind.secondary, small: true),
            ),
        ]),
      ),
      Panel(
        title: 'حصص ${dayNames[day]}',
        child: Column(children: [
          for (final s in list) sessionTile(s),
          const SizedBox(height: 10),
          WButton('إضافة حصة', () => edit(null), icon: Icons.add),
        ]),
      ),
    ]);
  }

  Widget appsPage() {
    final q = search.text.trim().toLowerCase();
    final shown = apps.where((a) => q.isEmpty || a['name']!.toLowerCase().contains(q)).toList();
    return Panel(
      title: 'التطبيقات الممنوعة (${blocked.length})',
      fill: true,
      child: Column(children: [
        TextField(
          controller: search,
          style: const TextStyle(color: cLeather2),
          decoration: deco('ابحث عن تطبيق'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (c, i) {
              final a = shown[i];
              final on = blocked.contains(a['pkg']);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (on) {
                      blocked.remove(a['pkg']);
                    } else {
                      blocked.add(a['pkg']!);
                    }
                  });
                  save();
                },
                child: Row(children: [
                  Checkbox(value: on, activeColor: cBronze, onChanged: (_) {}),
                  Expanded(child: Text(a['name']!, style: const TextStyle(fontWeight: FontWeight.bold))),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }

  // ------------------------------------------------------------ edit dialog
  Future<void> edit(S? old) async {
    final isNew = old == null;
    final s = old ?? S('n${DateTime.now().millisecondsSinceEpoch}', day, tm('18:00'), tm('19:00'), 'study', '', '');
    final sub = TextEditingController(text: s.subject);
    final task = TextEditingController(text: s.task);
    int a = s.start;
    int b = s.end;
    String ty = s.type;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        Future<void> pick(bool first) async {
          final cur = first ? a : b;
          final t = await showTimePicker(context: ctx, initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60));
          if (t != null) {
            setS(() {
              if (first) {
                a = t.hour * 60 + t.minute;
              } else {
                b = t.hour * 60 + t.minute;
              }
            });
          }
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Panel(
            title: isNew ? 'حصة جديدة' : 'تعديل الحصة',
            onClose: () => Navigator.pop(ctx),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: sub, style: const TextStyle(color: cLeather2), decoration: deco('المادة (مثال: تاريخ)')),
                const SizedBox(height: 8),
                TextField(controller: task, style: const TextStyle(color: cLeather2), decoration: deco('ما يجب أن تحفظه (يظهر على الشاشة السوداء)'), maxLines: 3),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final e in typeNames.entries)
                    WButton(e.value, () => setS(() => ty = e.key), kind: ty == e.key ? Kind.premium : Kind.secondary, small: true),
                ]),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 6, alignment: WrapAlignment.center, children: [
                  WButton('من ${fmt(a)}', () => pick(true), kind: Kind.secondary, small: true),
                  WButton('إلى ${fmt(b)}', () => pick(false), kind: Kind.secondary, small: true),
                ]),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                  WButton('حفظ', () {
                    if (b <= a) {
                      snack('وقت النهاية يجب أن يكون بعد البداية');
                      return;
                    }
                    s.subject = sub.text.trim();
                    s.task = task.text.trim();
                    s.start = a;
                    s.end = b;
                    s.type = ty;
                    if (isNew) sched.add(s);
                    setState(() {});
                    save();
                    Navigator.pop(ctx);
                  }),
                  if (!isNew)
                    WButton('حذف', () {
                      sched.remove(old);
                      setState(() {});
                      save();
                      Navigator.pop(ctx);
                    }, kind: Kind.secondary),
                ]),
              ]),
            ),
          ),
        );
      }),
    );
  }

  // ------------------------------------------------------------ build
  @override
  Widget build(BuildContext context) {
    final pages = [homePage(), schedulePage(), appsPage()];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              color: cWood,
              border: Border(bottom: BorderSide(color: cBronze, width: 3)),
            ),
            child: const Text(
              'حارس الدراسة',
              textAlign: TextAlign.center,
              style: TextStyle(color: cGold, fontSize: 26, fontWeight: FontWeight.w900, shadows: [Shadow(color: cDark, offset: Offset(2, 2))]),
            ),
          ),
          Expanded(child: loaded ? pages[tab] : const Center(child: CircularProgressIndicator(color: cGold))),
          Container(
            padding: const EdgeInsets.all(8),
            color: cWood,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              WButton('الحماية', () => setState(() => tab = 0), kind: tab == 0 ? Kind.premium : Kind.secondary, small: true, icon: Icons.shield),
              WButton('الجدول', () => setState(() => tab = 1), kind: tab == 1 ? Kind.premium : Kind.secondary, small: true, icon: Icons.calendar_month),
              WButton('الممنوع', () => setState(() => tab = 2), kind: tab == 2 ? Kind.premium : Kind.secondary, small: true, icon: Icons.block),
            ]),
          ),
        ]),
      ),
    );
  }
}
