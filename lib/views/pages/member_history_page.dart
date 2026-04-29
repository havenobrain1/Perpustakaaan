import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'invoice_detail_page.dart';

class MemberHistoryPage extends StatefulWidget {
  const MemberHistoryPage({super.key});

  @override
  State<MemberHistoryPage> createState() => _MemberHistoryPageState();
}

class _MemberHistoryPageState extends State<MemberHistoryPage> {
  List data = [];
  String selectedStatus = 'semua';
  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    var query = supabase.from('invoices').select().eq('user_id', user!.id);

    // 🔥 FILTER STATUS
    if (selectedStatus != 'semua') {
      query = query.eq('status', selectedStatus);
    }

    // 🔥 FILTER TANGGAL
    if (startDate != null) {
      query = query.gte('tanggal_pinjam', startDate!.toIso8601String());
    }

    if (endDate != null) {
      query = query.lte('tanggal_pinjam', endDate!.toIso8601String());
    }

    final res = await query.order('tanggal_pinjam', ascending: false);

    setState(() {
      data = res;
    });
  }

  // 🔥 CHIP STATUS MODERN
  Widget buildChip(String label, String value) {
    final isSelected = selectedStatus == value;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Colors.blue.shade200,
      backgroundColor: Colors.grey.shade200,
      onSelected: (_) {
        setState(() {
          selectedStatus = value;
        });
        loadData();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Peminjaman")),
      body: Column(
        children: [
          // 🔥 FILTER STATUS (CHIP)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Status",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    buildChip("Semua", "semua"),
                    buildChip("Dipinjam", "dipinjam"),
                    buildChip("Dikembalikan", "dikembalikan"),
                  ],
                ),
              ],
            ),
          ),

          // 🔥 FILTER TANGGAL
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Filter Tanggal",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // 📅 TANGGAL AWAL
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(
                          startDate == null
                              ? "Dari"
                              : startDate.toString().split(' ')[0],
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (picked != null) {
                            setState(() => startDate = picked);
                            loadData();
                          }
                        },
                      ),
                    ),

                    const SizedBox(width: 10),

                    // 📅 TANGGAL AKHIR
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(
                          endDate == null
                              ? "Sampai"
                              : endDate.toString().split(' ')[0],
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (picked != null) {
                            setState(() => endDate = picked);
                            loadData();
                          }
                        },
                      ),
                    ),

                    const SizedBox(width: 10),

                    // 🔄 RESET
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            startDate = null;
                            endDate = null;
                            selectedStatus = 'semua';
                          });
                          loadData();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 🔥 LIST DATA
          Expanded(
            child: data.isEmpty
                ? const Center(child: Text("Belum ada riwayat"))
                : ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (_, i) {
                      final item = data[i];

                      final statusColor = item['status'] == 'dikembalikan'
                          ? Colors.green
                          : Colors.orange;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            item['status'],
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(item['tanggal_pinjam']),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => InvoiceDetailPage(
                                  invoiceId: item['id'],
                                  status: item['status'],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
