import 'package:flutter/material.dart';
import '../../services/book_service.dart';
import 'cart_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'edit_book_page.dart';
import 'dart:io';

class BookPage extends StatefulWidget {
  final String role;

  const BookPage({super.key, required this.role});

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  final supabase = Supabase.instance.client;
  final service = BookService();
  List books = [];
  List<Map<String, dynamic>> cart = [];

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  // FUNGSI UPLOAD COVER
  Future<String?> uploadCover(File file) async {
    try {
      // 🔹 buat nama file unik
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();

      // 🔹 path di storage
      final filePath = 'covers/$fileName.jpg';

      // 🔹 upload ke Supabase Storage
      await supabase.storage.from('book-covers').upload(filePath, file);

      // 🔹 ambil URL public
      final publicUrl = supabase.storage
          .from('book-covers')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  void loadBooks() async {
    final data = await service.getBooks();
    setState(() {
      books = data;
    });
  }

  // 🔥 TAMBAH KE CART (SUDAH VALIDASI)
  void addToCart(Map<String, dynamic> book) {
    // ❌ CEK STOK
    if (book['stock'] <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Stok buku habis")));
      return;
    }

    final index = cart.indexWhere((item) => item['id'] == book['id']);

    setState(() {
      if (index != -1) {
        cart[index]['qty'] += 1;
      } else {
        cart.add({'title': book['title'], 'author': book['author'], 'qty': 1});
      }

      // 🔥 KURANGI STOK LANGSUNG DI UI
      book['stock'] -= 1;
    });
  }

  Future<void> deleteBook(String id) async {
    final supabase = Supabase.instance.client;

    try {
      await supabase.from('books').delete().eq('id', id);

      setState(() {
        books.removeWhere((book) => book['id'] == id);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Buku berhasil dihapus")));
    } catch (e) {
      String message = "Gagal menghapus buku";

      // 🔥 DETEKSI ERROR FK
      if (e.toString().contains('violates foreign key constraint')) {
        message = "Buku tidak bisa dihapus karena sudah pernah dipinjam";
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buku"),

        // 🔥 CART + BADGE
        actions: widget.role == 'member'
            ? [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CartPage(cart: cart),
                          ),
                        );
                      },
                    ),

                    // 🔴 BADGE
                    if (cart.isNotEmpty)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            cart.length.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ]
            : [],
      ),

      body: books.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: books.length,
              itemBuilder: (_, i) {
                final book = books[i];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        book['cover'] ?? '',
                        width: 50,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.image_not_supported);
                        },
                      ),
                    ),
                    title: Text(
                      book['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("Penulis: ${book['author']}"),
                        Text(
                          "Stok: ${book['stock']}",
                          style: TextStyle(
                            color: book['stock'] == 0
                                ? Colors.red
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),

                    // 🔥 BUTTON MEMBER ONLY
                    trailing: widget.role == 'admin'
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✏️ EDIT
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditBookPage(book: books[i]),
                                    ),
                                  );

                                  // 🔥 REFRESH DATA SETELAH EDIT
                                  if (result == true) {
                                    loadBooks();
                                  }
                                },
                              ),

                              // 🗑️ DELETE
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text("Hapus Buku"),
                                      content: const Text(
                                        "Yakin ingin menghapus buku ini?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text("Batal"),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            deleteBook(books[i]['id']);
                                            Navigator.pop(context);
                                          },
                                          child: const Text("Hapus"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : ElevatedButton(
                            onPressed: books[i]['stock'] > 0
                                ? () {
                                    addToCart(books[i]);
                                  }
                                : null,
                            child: const Text("Tambah"),
                          ),
                  ),
                );
              },
            ),
    );
  }
}
