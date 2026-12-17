import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class SkinCareApp extends StatelessWidget {
  const SkinCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final outlineRadius = BorderRadius.circular(12);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Skin Care App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF1F6F4),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: outlineRadius),
          enabledBorder: OutlineInputBorder(
            borderRadius: outlineRadius,
            borderSide: const BorderSide(width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: outlineRadius,
            borderSide: const BorderSide(width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          labelStyle: const TextStyle(fontSize: 16),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/// ---------------- SPLASH SCREEN ----------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: const [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF33B7A6), Color(0xFF1C5DB3)],
              ),
            ),
          ),
          _SplashContent(),
        ],
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent();

  static const String _logoAsset = 'assets/images/Dabur_Logo.png';

  @override
  Widget build(BuildContext context) {
    const titleColor = Color(0xFFF8FCFF);
    const taglineColor = Color(0xFFDCEBFF);

    final taglineStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: taglineColor,
      letterSpacing: 0.2,
    );

    return SafeArea(
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(_logoAsset, width: 128, fit: BoxFit.contain),
                const SizedBox(height: 22),
                const Text(
                  'Glow Naturally',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                    letterSpacing: 0.2,
                    shadows: [
                      Shadow(
                        blurRadius: 1.5,
                        offset: Offset(0, 0.8),
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Healthy skin', style: taglineStyle),
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: taglineStyle.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    Text('Honest care', style: taglineStyle),
                  ],
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: SafeArea(
              top: false,
              child: Center(
                child: Text(
                  'by Dabur',
                  style: TextStyle(
                    color: Color(0xFFDCEBFF),
                    fontSize: 14,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- HOME SCREEN ----------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _logoAsset = 'assets/images/Dabur_Logo.png';

  final _formKey = GlobalKey<FormState>();

  final _nameC = TextEditingController();
  final _ageC = TextEditingController();
  String _sex = 'Male';
  String _skinType = 'Normal';
  final _moisturizerC = TextEditingController();
  final _serumC = TextEditingController();
  final _tipsC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _nameC.dispose();
    _ageC.dispose();
    _moisturizerC.dispose();
    _serumC.dispose();
    _tipsC.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final sp = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameC.text = sp.getString('name') ?? '';
      _ageC.text = sp.getString('age') ?? '';
      _sex = sp.getString('sex') ?? 'Male';
      _skinType = sp.getString('skinType') ?? 'Normal';
      _moisturizerC.text = sp.getString('moisturizer') ?? '';
      _serumC.text = sp.getString('serum') ?? '';
      _tipsC.text = sp.getString('tips') ?? '';
    });
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    final sp = await SharedPreferences.getInstance();
    await sp.setString('name', _nameC.text.trim());
    await sp.setString('age', _ageC.text.trim());
    await sp.setString('sex', _sex);
    await sp.setString('skinType', _skinType);
    await sp.setString('moisturizer', _moisturizerC.text.trim());
    await sp.setString('serum', _serumC.text.trim());
    await sp.setString('tips', _tipsC.text.trim());

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data saved successfully')));
    }
  }

  Future<void> _printData() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final pdfBytes = await _generatePdfBytes(
        name: _nameC.text.trim(),
        age: _ageC.text.trim(),
        sex: _sex,
        skinType: _skinType,
        moisturizer: _moisturizerC.text.trim(),
        serum: _serumC.text.trim(),
        tips: _tipsC.text.trim(),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'SkinCare_${_nameC.text.trim().replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Print failed: $e')));
      }
    }
  }

  Future<Uint8List> _generatePdfBytes({
    required String name,
    required String age,
    required String sex,
    required String skinType,
    required String moisturizer,
    required String serum,
    required String tips,
  }) async {
    final doc = pw.Document();

    final logoBytes = (await rootBundle.load(_logoAsset)).buffer.asUint8List();
    final logo = pw.MemoryImage(logoBytes);
    final now = DateTime.now();

    pw.Widget circularLogo({double size = 52}) {
      return pw.Container(
        width: size,
        height: size,
        decoration: pw.BoxDecoration(
          shape: pw.BoxShape.circle,
          color: PdfColors.white,
          border: pw.Border.all(color: PdfColors.green, width: 1.2),
        ),
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Center(child: pw.Image(logo, fit: pw.BoxFit.contain)),
        ),
      );
    }

    pw.TableRow row(String k, String v) {
      return pw.TableRow(
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            color: PdfColors.grey200,
            child: pw.Text(
              k,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Text(v.isEmpty ? '-' : v),
          ),
        ],
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Row(
                    children: [
                      circularLogo(size: 52),
                      pw.SizedBox(width: 12),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Skin Care Report',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.teal700,
                            ),
                          ),
                          pw.Text(
                            'Glow Naturally',
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.Text(
                    '${now.day.toString().padLeft(2, '0')}-'
                    '${now.month.toString().padLeft(2, '0')}-'
                    '${now.year}  '
                    '${now.hour.toString().padLeft(2, '0')}:'
                    '${now.minute.toString().padLeft(2, '0')}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey400,
                  width: 0.6,
                ),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2),
                  1: pw.FlexColumnWidth(5),
                },
                children: [row('Name', name), row('Age', age), row('Sex', sex)],
              ),
              pw.SizedBox(height: 18),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    'Reading',
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey800,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      margin: const pw.EdgeInsets.only(top: 4),
                      height: 0.8,
                      color: PdfColors.grey800,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 18),
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey400,
                  width: 0.6,
                ),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2),
                  1: pw.FlexColumnWidth(5),
                },
                children: [
                  row('Skin Type', skinType),
                  row('Moisturizer', moisturizer),
                  row('Serum', serum),
                  row('Tips', tips),
                ],
              ),
              pw.Spacer(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Generated by Skin Care App',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skin Care Details'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              backgroundImage: AssetImage(_logoAsset),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameC,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ageC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter age';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Enter a valid age';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _sex,
                  decoration: const InputDecoration(labelText: 'Sex'),
                  items: const ['Male', 'Female', 'Other']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _sex = val ?? 'Male'),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      const Text(
                        'Reading',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(height: 1.2, color: Colors.black38),
                      ),
                    ],
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _skinType,
                  decoration: const InputDecoration(labelText: 'Skin Type'),
                  items:
                      const [
                            'Normal',
                            'Dry',
                            'Oily',
                            'Combination',
                            'Sensitive',
                            'Other',
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (val) =>
                      setState(() => _skinType = val ?? 'Normal'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _moisturizerC,
                  decoration: const InputDecoration(labelText: 'Moisturizer'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _serumC,
                  decoration: const InputDecoration(labelText: 'Serum'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tipsC,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Tips',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _saveData,
                        icon: const Icon(Icons.save),
                        label: const Text('Save'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _printData,
                        icon: const Icon(Icons.print),
                        label: const Text('Print'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
