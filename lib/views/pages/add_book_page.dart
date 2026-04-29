import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final stockController = TextEditingController();
  final service = BookService();

  Uint8List? webImage; // ✅ khusus web
  final picker = ImagePicker();
  bool isLoading = false; // ✅ loading state

  // ✅ PICK IMAGE (WEB SAFE)
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final bytes = await picked.readAsBytes();

      setState(() {
        webImage = bytes;
      });
    }
  }

  // 🔥 SAVE BOOK (SUDAH AMAN)
  Future<void> saveBook() async {
    if (webImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Pilih gambar dulu")));
      return;
    }

    setState(() => isLoading = true);

    try {
      // 🔹 upload
      final imageUrl = await service.uploadCoverWeb(webImage!);

      if (imageUrl == null) {
        throw Exception("Upload gagal");
      }

      // 🔹 simpan data
      await service.addBook(
        titleController.text,
        authorController.text,
        int.parse(stockController.text),
        imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Buku berhasil ditambahkan")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Buku")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔥 PICK IMAGE + PREVIEW
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: webImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(webImage!, fit: BoxFit.cover),
                      )
                    : const Center(child: Text("Pilih Sampul Buku")),
              ),
            ),

            const SizedBox(height: 20),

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
              decoration: const InputDecoration(labelText: "Stok"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            // 🔥 BUTTON (LOADING SAFE)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveBook,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
