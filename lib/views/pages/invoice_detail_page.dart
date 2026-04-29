import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoiceDetailPage extends StatefulWidget {
  final String invoiceId;
  final String status; // 🔥 TAMBAHAN

  const InvoiceDetailPage({
    super.key,
    required this.invoiceId,
    required this.status,
  });

  @override
  State<InvoiceDetailPage> createState() => _InvoiceDetailPageState();
}

class _InvoiceDetailPageState extends State<InvoiceDetailPage> {
  List items = [];
  String currentStatus = '';

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status; // 🔥 simpan status awal
    loadItems();
  }

  Future<void> loadItems() async {
    final supabase = Supabase.instance.client;

    final data = await supabase
        .from('invoice_items')
        .select('*, books(title)')
        .eq('invoice_id', widget.invoiceId);

    setState(() {
      items = data;
    });
  }

  Future<void> returnBook() async {
    final supabase = Supabase.instance.client;

    try {
      // 🔥 ambil semua item
      final data = await supabase
          .from('invoice_items')
          .select()
          .eq('invoice_id', widget.invoiceId);

      // 🔥 loop untuk kembalikan stok
      for (var item in data) {
        final book = await supabase
            .from('books')
            .select('stock')
            .eq('id', item['book_id'])
            .single();

        final currentStock = book['stock'];

        await supabase
            .from('books')
            .update({'stock': currentStock + item['qty']})
            .eq('id', item['book_id']);
      }

      // 🔥 update status invoice
      await supabase
          .from('invoices')
          .update({'status': 'dikembalikan'})
          .eq('id', widget.invoiceId);

      // 🔥 update UI
      setState(() {
        currentStatus = 'dikembalikan';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Buku berhasil dikembalikan")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  "INVOICE PEMINJAMAN",
                  style: pw.TextStyle(fontSize: 18),
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Text("Status: $currentStatus"),

              pw.Divider(),

              pw.Text("Daftar Buku:"),

              ...items.map((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(item['books']['title']),
                    pw.Text("x${item['qty']}"),
                  ],
                );
              }),

              pw.Divider(),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Total Buku"),
                  pw.Text(getTotalQty().toString()),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  int getTotalQty() {
    int total = 0;
    for (var item in items) {
      total += item['qty'] as int;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Detail Invoice"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: generatePdf,
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text("Tidak ada data"))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔥 HEADER
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            "INVOICE PEMINJAMAN",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.invoiceId.substring(0, 8),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 20),

                    // 🔥 STATUS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Status"),
                        Text(
                          currentStatus,
                          style: TextStyle(
                            color: currentStatus == 'dikembalikan'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // 🔥 DAFTAR BUKU
                    const Text(
                      "Daftar Buku",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 8),

                    ...items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(item['books']['title'])),
                            Text("x${item['qty']}"),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 20),

                    // 🔥 TOTAL
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total Buku",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          getTotalQty().toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

      // 🔥 BUTTON RETURN
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: currentStatus == 'dikembalikan' ? null : returnBook,
          style: ElevatedButton.styleFrom(
            backgroundColor: currentStatus == 'dikembalikan'
                ? Colors.grey
                : null,
          ),
          child: Text(
            currentStatus == 'dikembalikan'
                ? "Sudah Dikembalikan"
                : "Kembalikan Buku",
          ),
        ),
      ),
    );
  }
}
