import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'invoice_detail_page.dart';
import 'package:intl/intl.dart';

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  List invoices = [];

  @override
  void initState() {
    super.initState();
    loadInvoices();
  }

  Future<void> loadInvoices() async {
    final supabase = Supabase.instance.client;

    final data = await supabase
        .from('invoices')
        .select('*, users(email)')
        .order('tanggal_pinjam', ascending: false);

    print("DATA INVOICE: $data"); // 🔥 debug

    setState(() {
      invoices = data;
    });
  }

  String formatDate(String date) {
    final parsed = DateTime.parse(date);
    return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Data Peminjaman")),

      body: invoices.isEmpty
          ? const Center(child: Text("Belum ada transaksi"))
          : ListView.builder(
              itemCount: invoices.length,
              itemBuilder: (context, i) {
                final item = invoices[i];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InvoiceDetailPage(
                            invoiceId: item['id'],
                            status: item['status'], // 🔥 WAJIB
                          ),
                        ),
                      );
                    },
                    title: Text("User ID: ${item['user_id']}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Tanggal: ${item['tanggal_pinjam']}"),
                        Text("Status: ${item['status']}"),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
