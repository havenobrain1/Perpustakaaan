import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'invoice_detail_page.dart'; // 🔥 TAMBAHAN

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  // 🔥 CHECKOUT FUNCTION (AUTO KE STRUK)
  Future<void> checkout() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) return;

    try {
      // 🔥 VALIDASI STOK
      for (var item in widget.cart) {
        final book = await supabase
            .from('books')
            .select('stock')
            .eq('id', item['id'])
            .single();

        if (book['stock'] < item['qty']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Stok tidak cukup untuk ${item['title']}")),
          );
          return;
        }
      }

      // 1️⃣ INSERT INVOICE
      final invoiceRes = await supabase
          .from('invoices')
          .insert({'user_id': user.id, 'status': 'dipinjam'})
          .select()
          .single();

      final invoiceId = invoiceRes['id'];

      // 2️⃣ INSERT ITEM + UPDATE STOK
      for (var item in widget.cart) {
        await supabase.from('invoice_items').insert({
          'invoice_id': invoiceId,
          'book_id': item['id'],
          'qty': item['qty'],
        });

        final currentBook = await supabase
            .from('books')
            .select('stock')
            .eq('id', item['id'])
            .single();

        final currentStock = currentBook['stock'];

        await supabase
            .from('books')
            .update({'stock': currentStock - item['qty']})
            .eq('id', item['id']);
      }

      // 3️⃣ CLEAR CART
      setState(() {
        widget.cart.clear();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Berhasil meminjam buku")));

      // 🔥 PINDAH KE HALAMAN STRUK
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              InvoiceDetailPage(invoiceId: invoiceId, status: 'dipinjam'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // 🔥 TAMBAH QTY
  Future<void> increaseQty(int i) async {
    final supabase = Supabase.instance.client;
    final item = widget.cart[i];

    final book = await supabase
        .from('books')
        .select('stock')
        .eq('id', item['id'])
        .single();

    if (book['stock'] <= item['qty']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Stok tidak cukup untuk ${item['title']}")),
      );
      return;
    }

    setState(() {
      item['qty'] += 1;
    });
  }

  // 🔥 KURANG QTY
  void decreaseQty(int i) {
    final item = widget.cart[i];

    setState(() {
      if (item['qty'] > 1) {
        item['qty'] -= 1;
      } else {
        widget.cart.removeAt(i);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Keranjang")),

      body: widget.cart.isEmpty
          ? const Center(child: Text("Keranjang kosong"))
          : ListView.builder(
              itemCount: widget.cart.length,
              itemBuilder: (context, i) {
                final item = widget.cart[i];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(item['title']),
                    subtitle: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => decreaseQty(i),
                        ),
                        Text(item['qty'].toString()),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => increaseQty(i),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              widget.cart.removeAt(i);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: widget.cart.isEmpty ? null : checkout,
          child: const Text("Pinjam Sekarang"),
        ),
      ),
    );
  }
}
