import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const LivestockApp());
}

class LivestockApp extends StatelessWidget {
  const LivestockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة المواشي والأعلاف',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: const Color(0xFF1B5E20),
        scaffoldBackgroundColor: const Color(0xFFF4F6F4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class Batch {
  String id;
  String name;
  String buyDate;
  int initialCount;
  int remainingCount;
  double buyPricePerHead;
  double totalMedCost;

  Batch({
    required this.id,
    required this.name,
    required this.buyDate,
    required this.initialCount,
    required this.remainingCount,
    required this.buyPricePerHead,
    required this.totalMedCost,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'buyDate': buyDate,
        'initialCount': initialCount,
        'remainingCount': remainingCount,
        'buyPricePerHead': buyPricePerHead,
        'totalMedCost': totalMedCost,
      };

  factory Batch.fromJson(Map<String, dynamic> json) => Batch(
        id: json['id'],
        name: json['name'],
        buyDate: json['buyDate'],
        initialCount: json['initialCount'],
        remainingCount: json['remainingCount'],
        buyPricePerHead: (json['buyPricePerHead'] as num).toDouble(),
        totalMedCost: (json['totalMedCost'] as num).toDouble(),
      );
}

class SaleRecord {
  String id;
  String batchName;
  String buyDate;
  String sellDate;
  int daysStayed;
  int count;
  double buyPricePerHead;
  double sellPricePerHead;
  double feedCost;
  double medCost;
  double netProfit;

  SaleRecord({
    required this.id,
    required this.batchName,
    required this.buyDate,
    required this.sellDate,
    required this.daysStayed,
    required this.count,
    required this.buyPricePerHead,
    required this.sellPricePerHead,
    required this.feedCost,
    required this.medCost,
    required this.netProfit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'batchName': batchName,
        'buyDate': buyDate,
        'sellDate': sellDate,
        'daysStayed': daysStayed,
        'count': count,
        'buyPricePerHead': buyPricePerHead,
        'sellPricePerHead': sellPricePerHead,
        'feedCost': feedCost,
        'medCost': medCost,
        'netProfit': netProfit,
      };

  factory SaleRecord.fromJson(Map<String, dynamic> json) => SaleRecord(
        id: json['id'],
        batchName: json['batchName'],
        buyDate: json['buyDate'],
        sellDate: json['sellDate'],
        daysStayed: json['daysStayed'],
        count: json['count'],
        buyPricePerHead: (json['buyPricePerHead'] as num).toDouble(),
        sellPricePerHead: (json['sellPricePerHead'] as num).toDouble(),
        feedCost: (json['feedCost'] as num).toDouble(),
        medCost: (json['medCost'] as num).toDouble(),
        netProfit: (json['netProfit'] as num).toDouble(),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<Batch> batches = [];
  List<SaleRecord> sales = [];

  double barleyBagPrice = 65.0;
  double barleyBagsPerMonth = 0.75;
  double alfalfaBalePrice = 22.0;
  double alfalfaBalesPerMonth = 1.5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  double get monthlyFeedPerHead =>
      (barleyBagPrice * barleyBagsPerMonth) +
      (alfalfaBalePrice * alfalfaBalesPerMonth);

  double get dailyFeedPerHead => monthlyFeedPerHead / 30.0;

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      barleyBagPrice = prefs.getDouble('barleyBagPrice') ?? 65.0;
      barleyBagsPerMonth = prefs.getDouble('barleyBagsPerMonth') ?? 0.75;
      alfalfaBalePrice = prefs.getDouble('alfalfaBalePrice') ?? 22.0;
      alfalfaBalesPerMonth = prefs.getDouble('alfalfaBalesPerMonth') ?? 1.5;

      final batchesStr = prefs.getString('batches');
      if (batchesStr != null) {
        batches = (jsonDecode(batchesStr) as List)
            .map((e) => Batch.fromJson(e))
            .toList();
      }

      final salesStr = prefs.getString('sales');
      if (salesStr != null) {
        sales = (jsonDecode(salesStr) as List)
            .map((e) => SaleRecord.fromJson(e))
            .toList();
      }
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('barleyBagPrice', barleyBagPrice);
    await prefs.setDouble('barleyBagsPerMonth', barleyBagsPerMonth);
    await prefs.setDouble('alfalfaBalePrice', alfalfaBalePrice);
    await prefs.setDouble('alfalfaBalesPerMonth', alfalfaBalesPerMonth);
    await prefs.setString(
        'batches', jsonEncode(batches.map((e) => e.toJson()).toList()));
    await prefs.setString(
        'sales', jsonEncode(sales.map((e) => e.toJson()).toList()));
  }

  int _calculateDays(String start, String end) {
    final d1 = DateTime.parse(start);
    final d2 = DateTime.parse(end);
    final diff = d2.difference(d1).inDays;
    return diff < 1 ? 1 : diff;
  }

  void _showAddBatchDialog() {
    final nameCtrl = TextEditingController();
    final countCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final medCtrl = TextEditingController(text: '0');
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('إضافة شرية (دفعة) جديدة',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم / وصف الشرية (مثال: شرية 1 - حري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  title: Text(
                      'تاريخ الشراء: ${DateFormat('yyyy-MM-dd').format(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: countCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'عدد الرؤوس',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'سعر شراء الرأس الواحد (ريال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: medCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'تكلفة علاج مبدئية للشرية كاملة (ريال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final count = int.tryParse(countCtrl.text) ?? 0;
                    final price = double.tryParse(priceCtrl.text) ?? 0;
                    final med = double.tryParse(medCtrl.text) ?? 0;
                    if (count <= 0 || price <= 0) return;

                    setState(() {
                      batches.insert(
                        0,
                        Batch(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: nameCtrl.text.trim().isEmpty
                              ? 'شرية #${batches.length + 1}'
                              : nameCtrl.text.trim(),
                          buyDate:
                              DateFormat('yyyy-MM-dd').format(selectedDate),
                          initialCount: count,
                          remainingCount: count,
                          buyPricePerHead: price,
                          totalMedCost: med,
                        ),
                      );
                    });
                    _saveData();
                    Navigator.pop(ctx);
                  },
                  child: const Text('حفظ الشرية',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddMedDialog(Batch batch) {
    final medCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('إضافة علاج لـ (${batch.name})'),
        content: TextField(
          controller: medCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'مبلغ العلاج الإضافي (ريال)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(medCtrl.text) ?? 0;
              if (val > 0) {
                setState(() => batch.totalMedCost += val);
                _saveData();
              }
              Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showSellDialog(Batch batch) {
    final qtyCtrl =
        TextEditingController(text: batch.remainingCount.toString());
    final priceCtrl = TextEditingController();
    DateTime sellDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('تسجيل بيع من (${batch.name})'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('المتبقي في هذه الشرية: ${batch.remainingCount} رأس'),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'عدد الرؤوس المباعة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'سعر بيع الرأس الواحد (ريال)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.grey.shade200,
                  title: Text(
                      'تاريخ البيع: ${DateFormat('yyyy-MM-dd').format(sellDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: sellDate,
                      firstDate: DateTime.parse(batch.buyDate),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setModalState(() => sellDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white),
              onPressed: () {
                final qty = int.tryParse(qtyCtrl.text) ?? 0;
                final sellPrice = double.tryParse(priceCtrl.text) ?? 0;
                if (qty <= 0 || qty > batch.remainingCount || sellPrice <= 0) {
                  return;
                }

                final sellDateStr = DateFormat('yyyy-MM-dd').format(sellDate);
                final days = _calculateDays(batch.buyDate, sellDateStr);
                final feedCost = dailyFeedPerHead * days * qty;
                final medCost =
                    (batch.totalMedCost / batch.initialCount) * qty;
                final buyCost = batch.buyPricePerHead * qty;
                final revenue = sellPrice * qty;
                final profit = revenue - (buyCost + feedCost + medCost);

                setState(() {
                  batch.remainingCount -= qty;
                  sales.insert(
                    0,
                    SaleRecord(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      batchName: batch.name,
                      buyDate: batch.buyDate,
                      sellDate: sellDateStr,
                      daysStayed: days,
                      count: qty,
                      buyPricePerHead: batch.buyPricePerHead,
                      sellPricePerHead: sellPrice,
                      feedCost: feedCost,
                      medCost: medCost,
                      netProfit: profit,
                    ),
                  );
                });
                _saveData();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'تم البيع! صافي الربح: ${profit.toStringAsFixed(1)} ريال'),
                    backgroundColor: profit >= 0 ? Colors.green : Colors.red,
                  ),
                );
              },
              child: const Text('تأكيد البيع'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchesTab() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (batches.isEmpty) {
      return const Center(
        child: Text('لا توجد شريات مسجلة.\nاضغط على زر (+) لإضافة شرية جديدة.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: batches.length,
      itemBuilder: (ctx, i) {
        final b = batches[i];
        final days = _calculateDays(b.buyDate, today);
        final medPerHead = b.totalMedCost / b.initialCount;
        final feedPerHead = dailyFeedPerHead * days;
        final totalCostPerHead = b.buyPricePerHead + medPerHead + feedPerHead;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(b.name,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20))),
                    ),
                    Chip(
                      label: Text(
                        b.remainingCount == 0
                            ? 'مباعة بالكامل'
                            : 'متبقي: ${b.remainingCount} من ${b.initialCount}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: b.remainingCount == 0
                          ? Colors.amber.shade100
                          : Colors.green.shade100,
                    ),
                  ],
                ),
                const Divider(),
                Text('📅 تاريخ الشراء: ${b.buyDate} ($days يوم بالحظيرة)'),
                Text(
                    '💰 سعر شراء الرأس: ${b.buyPricePerHead.toStringAsFixed(1)} ريال'),
                Text(
                    '🌾 علف الرأس حتى اليوم (شعير وبرسيم): ${feedPerHead.toStringAsFixed(1)} ريال'),
                Text(
                    '💉 علاج الرأس: ${medPerHead.toStringAsFixed(1)} ريال (إجمالي: ${b.totalMedCost.toStringAsFixed(0)} ريال)'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '📌 تكلفة الرأس الصافية عليك اليوم: ${totalCostPerHead.toStringAsFixed(1)} ريال',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (b.remainingCount > 0)
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade800,
                              foregroundColor: Colors.white),
                          onPressed: () => _showSellDialog(b),
                          icon: const Icon(Icons.sell, size: 18),
                          label: const Text('بيع'),
                        ),
                      ),
                    if (b.remainingCount > 0) const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white),
                        onPressed: () => _showAddMedDialog(b),
                        icon: const Icon(Icons.medical_services, size: 18),
                        label: const Text('+ علاج'),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() => batches.removeAt(i));
                        _saveData();
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeedSettingsTab() {
    final bpCtrl = TextEditingController(text: barleyBagPrice.toString());
    final bqCtrl = TextEditingController(text: barleyBagsPerMonth.toString());
    final apCtrl = TextEditingController(text: alfalfaBalePrice.toString());
    final aqCtrl = TextEditingController(text: alfalfaBalesPerMonth.toString());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('حاسبة تكلفة العلف للرأس الواحد شهرياً',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: bpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'سعر كيس الشعير (40 كيلو) بالريال',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bqCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'استهلاك الرأس الشهري من الشعير (بالكيس)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: apCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'سعر ربطة البرسيم بالريال',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: aqCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'استهلاك الرأس الشهري من البرسيم (بالربطة)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'تكلفة علف الرأس بالشهر: ${monthlyFeedPerHead.toStringAsFixed(2)} ريال',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                        'تكلفة علف الرأس باليوم: ${dailyFeedPerHead.toStringAsFixed(2)} ريال',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () {
                  setState(() {
                    barleyBagPrice = double.tryParse(bpCtrl.text) ?? 65.0;
                    barleyBagsPerMonth = double.tryParse(bqCtrl.text) ?? 0.75;
                    alfalfaBalePrice = double.tryParse(apCtrl.text) ?? 22.0;
                    alfalfaBalesPerMonth = double.tryParse(aqCtrl.text) ?? 1.5;
                  });
                  _saveData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حفظ إعدادات العلف بنجاح')),
                  );
                },
                child: const Text('حفظ الأسعار',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportsTab() {
    double totalRev = 0, totalFeed = 0, totalMed = 0, totalProfit = 0;
    for (var s in sales) {
      totalRev += s.sellPricePerHead * s.count;
      totalFeed += s.feedCost;
      totalMed += s.medCost;
      totalProfit += s.netProfit;
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.8,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          children: [
            _statCard('إجمالي المبيعات', '${totalRev.toStringAsFixed(0)} ريال',
                Colors.black87),
            _statCard(
                'صافي الربح المحقق',
                '${totalProfit.toStringAsFixed(0)} ريال',
                totalProfit >= 0 ? Colors.green.shade800 : Colors.red),
            _statCard('تكلفة علف المباع',
                '${totalFeed.toStringAsFixed(0)} ريال', Colors.brown),
            _statCard('تكلفة علاج المباع',
                '${totalMed.toStringAsFixed(0)} ريال', Colors.blue.shade800),
          ],
        ),
        const SizedBox(height: 14),
        const Text('سجل المبيعات المفروز حسب كل شرية:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (sales.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('لا توجد مبيعات مسجلة بعد.'))),
        ...sales.map((s) => Card(
              child: ListTile(
                title: Text('${s.batchName} (${s.count} رأس)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    'شراء: ${s.buyDate} ⬅️ بيع: ${s.sellDate} (${s.daysStayed} يوم)\n'
                    'سعر البيع: ${s.sellPricePerHead} | علف: ${s.feedCost.toStringAsFixed(1)} | علاج: ${s.medCost.toStringAsFixed(1)}'),
                trailing: Text(
                  '${s.netProfit >= 0 ? '+' : ''}${s.netProfit.toStringAsFixed(1)} ريال',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: s.netProfit >= 0 ? Colors.green : Colors.red),
                ),
              ),
            )),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildBatchesTab(),
      _buildFeedSettingsTab(),
      _buildReportsTab(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('🐑 إدارة المواشي والأعلاف')),
      body: tabs[_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              onPressed: _showAddBatchDialog,
              icon: const Icon(Icons.add),
              label: const Text('شرية جديدة'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF1B5E20),
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.list_alt), label: 'الشريات (الدفعات)'),
          BottomNavigationBarItem(
              icon: Icon(Icons.grass), label: 'إعدادات العلف'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'الأرباح والتقارير'),
        ],
      ),
    );
  }
}
