// lib/features/home/presentation/pages/transactions_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:installment/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late Future<List<dynamic>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = _fetchTransactions();
  }

  Future<List<dynamic>> _fetchTransactions() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final String url = '${AppConstants.baseUrl}/user/transactions';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);

        // استخراج المصفوفة الموجودة داخل مفتاح 'data' حسب الـ JSON المرسل
        if (decoded.containsKey('data')) {
          return decoded['data'] as List<dynamic>;
        }
        return [];
      } else {
        throw Exception('فشل الاتصال: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Error: $e");
      return [];
    }
  }

  Future<void> _generateAndDownloadPDF(List<dynamic> transactions) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoRegular();

    pdf.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: font),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              children: [
                pw.Center(
                  child: pw.Text(
                    'كشف الحساب المالي',
                    style: const pw.TextStyle(fontSize: 20),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  context: context,
                  data: [
                    ['المنتج', 'النوع', 'المبلغ'],
                    ...transactions.map(
                      (tx) => [
                        tx['order']?['product']?['product_name'] ?? '-',
                        tx['type'] ?? '-',
                        '${tx['amount']} ر.س',
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل العمليات')),
      body: FutureBuilder<List<dynamic>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد عمليات مسجلة.'));
          }

          final list = snapshot.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: () => _generateAndDownloadPDF(list),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('تنزيل كشف الحساب (PDF)'),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    // استخراج اسم المنتج من خلال علاقة order ثم product
                    final String prodName =
                        item['order']?['product']?['product_name'] ??
                        'منتج غير محدد';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.shopping_bag,
                          color: Colors.blue,
                        ),
                        title: Text(prodName),
                        subtitle: Text(item['type'] ?? ''),
                        trailing: Text(
                          '${item['amount']} ر.س',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
