import 'package:flutter/material.dart';

void main() => runApp(const AgriculturalIrrigationApp());

const Color forest = Color(0xFF1B5E20);
const Color leaf = Color(0xFF43A047);
const Color pale = Color(0xFFEAF5EA);
const Color water = Color(0xFF1687D9);
const Color ink = Color(0xFF1D2B22);

class AgriculturalIrrigationApp extends StatelessWidget {
  const AgriculturalIrrigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'الري الزراعي',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAF7),
        colorScheme: ColorScheme.fromSeed(seedColor: forest, primary: forest),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7FAF7),
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainShell(),
      ),
    );
  }
}

class FarmField {
  FarmField({required this.name, required this.crop, required this.area, this.moisture = 42});
  String name;
  String crop;
  String area;
  int moisture;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  bool pumpOn = false;
  bool autoMode = true;
  final List<FarmField> fields = [
    FarmField(name: 'الأرض الشرقية', crop: 'قمح', area: '5 أفدنة', moisture: 42),
    FarmField(name: 'الأرض الغربية', crop: 'ذرة', area: '3 أفدنة', moisture: 67),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(fields: fields, pumpOn: pumpOn, onPumpChanged: (v) => setState(() => pumpOn = v)),
      FieldsPage(fields: fields, onAdd: _addField),
      IrrigationPage(
        pumpOn: pumpOn,
        autoMode: autoMode,
        onPumpChanged: (v) => setState(() => pumpOn = v),
        onModeChanged: (v) => setState(() => autoMode = v),
      ),
      const SettingsPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.water_drop_rounded, color: forest),
          ),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('الري الزراعي', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            Text('إدارة ذكية لري أرضك', style: TextStyle(fontSize: 11, color: Colors.black54)),
          ]),
        ]),
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('لا توجد تنبيهات جديدة')),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: IndexedStack(index: selected, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (v) => setState(() => selected = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grass_outlined), selectedIcon: Icon(Icons.grass), label: 'أراضيّ'),
          NavigationDestination(icon: Icon(Icons.water_outlined), selectedIcon: Icon(Icons.water), label: 'الري'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }

  void _addField() {
    final name = TextEditingController();
    final crop = TextEditingController();
    final area = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة أرض جديدة'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الأرض')),
          TextField(controller: crop, decoration: const InputDecoration(labelText: 'نوع المحصول')),
          TextField(controller: area, decoration: const InputDecoration(labelText: 'المساحة')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty) {
                setState(() => fields.add(FarmField(
                  name: name.text.trim(),
                  crop: crop.text.trim().isEmpty ? 'غير محدد' : crop.text.trim(),
                  area: area.text.trim().isEmpty ? 'غير محددة' : area.text.trim(),
                )));
                Navigator.pop(ctx);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.fields, required this.pumpOn, required this.onPumpChanged});
  final List<FarmField> fields;
  final bool pumpOn;
  final ValueChanged<bool> onPumpChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [forest, Color(0xFF2E8B45)], begin: Alignment.topRight, end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('أهلاً بيك 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 6),
          const Text('خلّي ري أرضك أسهل وأذكى', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Row(children: [
            const Icon(Icons.wb_sunny_rounded, color: Colors.amber),
            const SizedBox(width: 8),
            const Text('الطقس تجريبي', style: TextStyle(color: Colors.white)),
            const Spacer(),
            const Text('٢٤°', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
          ]),
        ]),
      ),
      const SizedBox(height: 20),
      const SectionTitle('ملخص المزرعة', subtitle: 'نظرة سريعة على حالة أرضك'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatCard(icon: Icons.grass, title: 'الأراضي', value: '${fields.length}', unit: 'أرض', color: forest)),
        const SizedBox(width: 10),
        const Expanded(child: StatCard(icon: Icons.water_drop, title: 'رطوبة التربة', value: '54', unit: '% متوسط', color: water)),
      ]),
      const SizedBox(height: 10),
      Row(children: const [
        Expanded(child: StatCard(icon: Icons.opacity, title: 'استهلاك المياه', value: '1,250', unit: 'لتر اليوم', color: Color(0xFF7B61A8))),
        SizedBox(width: 10),
        Expanded(child: StatCard(icon: Icons.schedule, title: 'الري القادم', value: '06:00', unit: 'صباحاً', color: Color(0xFFE18A32))),
      ]),
      const SizedBox(height: 22),
      const SectionTitle('التحكم السريع', subtitle: 'تشغيل أو إيقاف المضخة'),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE7EEE7))),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: pumpOn ? pale : const Color(0xFFFFF2E8), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.water_pump_rounded, color: pumpOn ? forest : Colors.deepOrange)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('مضخة المياه', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(pumpOn ? 'المضخة تعمل (وضع تجريبي)' : 'المضخة متوقفة', style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ])),
          Switch(value: pumpOn, onChanged: onPumpChanged, activeColor: forest),
        ]),
      ),
      const SizedBox(height: 22),
      const SectionTitle('أراضيّ', subtitle: 'متابعة سريعة للمحاصيل'),
      const SizedBox(height: 10),
      ...fields.take(3).map((f) => FieldTile(field: f)),
      const SizedBox(height: 8),
      const Text('ملاحظة: القراءات الحالية بيانات تجريبية وليست قادمة من حساسات حقيقية.', style: TextStyle(color: Colors.black54, fontSize: 11)),
    ]);
  }
}

class FieldsPage extends StatelessWidget {
  const FieldsPage({super.key, required this.fields, required this.onAdd});
  final List<FarmField> fields;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Row(children: [
      const Expanded(child: SectionTitle('الأراضي والمحاصيل', subtitle: 'أضف أرضك وتابع حالتها')),
      FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('إضافة')),
    ]),
    const SizedBox(height: 14),
    ...fields.map((f) => FieldTile(field: f, tall: true)),
    if (fields.isEmpty) const EmptyState(text: 'لسه مفيش أراضي مضافة. اضغط إضافة أرض للبدء.'),
  ]);
}

class IrrigationPage extends StatelessWidget {
  const IrrigationPage({super.key, required this.pumpOn, required this.autoMode, required this.onPumpChanged, required this.onModeChanged});
  final bool pumpOn, autoMode;
  final ValueChanged<bool> onPumpChanged, onModeChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const SectionTitle('إدارة الري', subtitle: 'تحكم في المضخة وجدول الري'),
    const SizedBox(height: 14),
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE7EEE7))),
      child: Column(children: [
        Container(width: 76, height: 76, decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(24)), child: const Icon(Icons.water_pump_rounded, color: forest, size: 40)),
        const SizedBox(height: 12),
        const Text('مضخة الري الرئيسية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(pumpOn ? 'حالة المضخة: تعمل تجريبياً' : 'حالة المضخة: متوقفة', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: pumpOn ? Colors.deepOrange : forest, minimumSize: const Size(double.infinity, 48)),
          onPressed: () => onPumpChanged(!pumpOn),
          icon: Icon(pumpOn ? Icons.stop_circle_outlined : Icons.play_circle_outline),
          label: Text(pumpOn ? 'إيقاف المضخة' : 'تشغيل المضخة'),
        ),
      ]),
    ),
    const SizedBox(height: 14),
    SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      value: autoMode,
      activeColor: forest,
      onChanged: onModeChanged,
      title: const Text('الري التلقائي', style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('تفعيل الجدولة التلقائية (واجهة تجريبية)'),
      secondary: const Icon(Icons.auto_mode, color: forest),
    ),
    const SizedBox(height: 22),
    const SectionTitle('جدول الري', subtitle: 'المواعيد المقترحة'),
    const SizedBox(height: 10),
    const ScheduleTile(time: '06:00 صباحاً', title: 'ري الأرض الشرقية', duration: '30 دقيقة', active: true),
    const ScheduleTile(time: '05:30 مساءً', title: 'ري الأرض الغربية', duration: '20 دقيقة', active: false),
    const SizedBox(height: 10),
    const Text('تنبيه: أزرار المضخة والري التلقائي تحاكي التشغيل داخل التطبيق فقط، ولا تتحكم في جهاز فعلي حالياً.', style: TextStyle(color: Colors.deepOrange, fontSize: 12)),
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const SectionTitle('الإعدادات', subtitle: 'إعدادات التطبيق والحساب'),
    const SizedBox(height: 14),
    const ListTile(leading: Icon(Icons.person_outline, color: forest), title: Text('الملف الشخصي'), subtitle: Text('بيانات المزارع')),
    const Divider(),
    const ListTile(leading: Icon(Icons.notifications_outlined, color: forest), title: Text('التنبيهات'), subtitle: Text('إعداد إشعارات الري')),
    const Divider(),
    const ListTile(leading: Icon(Icons.sensors_outlined, color: forest), title: Text('ربط الحساسات'), subtitle: Text('سيتم تفعيل الربط في مرحلة الأجهزة')),
    const Divider(),
    const ListTile(leading: Icon(Icons.info_outline, color: forest), title: Text('عن التطبيق'), subtitle: Text('الري الزراعي - الإصدار التجريبي 1.0')),
  ]);
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
    if (subtitle != null) ...[const SizedBox(height: 3), Text(subtitle!, style: const TextStyle(fontSize: 12, color: Colors.black54))],
  ]);
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.title, required this.value, required this.unit, required this.color});
  final IconData icon;
  final String title, value, unit;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7EEE7))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
      const SizedBox(height: 3),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(width: 4),
        Flexible(child: Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(unit, style: const TextStyle(fontSize: 9, color: Colors.black54)))),
      ]),
    ]),
  );
}

class FieldTile extends StatelessWidget {
  const FieldTile({super.key, required this.field, this.tall = false});
  final FarmField field;
  final bool tall;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7EEE7))),
    child: Column(children: [
      Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.grass, color: forest)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(field.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('${field.crop} • ${field.area}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ])),
        const Icon(Icons.chevron_left, color: Colors.black38),
      ]),
      if (tall) ...[
        const SizedBox(height: 14),
        Row(children: [
          const Text('رطوبة التربة', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const Spacer(),
          Text('${field.moisture}%', style: const TextStyle(fontWeight: FontWeight.bold, color: forest)),
        ]),
        const SizedBox(height: 7),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: field.moisture / 100, minHeight: 8, backgroundColor: pale, color: leaf)),
      ],
    ]),
  );
}

class ScheduleTile extends StatelessWidget {
  const ScheduleTile({super.key, required this.time, required this.title, required this.duration, required this.active});
  final String time, title, duration;
  final bool active;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE7EEE7))),
    child: Row(children: [
      Container(width: 44, height: 44, decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.schedule, color: forest)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('$time • $duration', style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
      Icon(active ? Icons.check_circle : Icons.radio_button_unchecked, color: active ? leaf : Colors.black26),
    ]),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54))));
}
