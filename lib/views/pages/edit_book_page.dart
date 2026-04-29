import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditBookPage extends StatefulWidget {
  final Map<String, dynamic> book;

  const EditBookPage({super.key, required this.book});

  @override
  State<EditBookPage> createState() => _EditBookPageState();
}

class _EditBookPageState extends State<EditBookPage> {
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final stockController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 🔥 isi awal dari data lama
    titleController.text = widget.book['title'];
    authorController.text = widget.book['author'];
    stockController.text = widget.book['stock'].toString();
  }

  Future<void> updateBook() async {
    final supabase = Supabase.instance.client;

    try {
      await supabase
          .from('books')
          .update({
            'title': titleController.text,
            'author': authorController.text,
            'stock': int.parse(stockController.text),
          })
          .eq('id', widget.book['id']);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Buku berhasil diupdate")));

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Buku")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Judul Buku"),
            ),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(labelText: "Penulis"),
            ),
            TextField(
              controller: stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stok"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(onPressed: updateBook, child: const Text("Update")),
          ],
        ),
      ),
    );
  }
}
