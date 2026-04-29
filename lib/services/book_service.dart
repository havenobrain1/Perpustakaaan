import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class BookService {
  final supabase = Supabase.instance.client;

  Future<List> getBooks() async {
    return await supabase.from('books').select();
  }

  Future<void> addBook(
    String title,
    String author,
    int stock,
    String cover,
  ) async {
    await supabase.from('books').insert({
      'title': title,
      'author': author,
      'stock': stock,
      'cover': cover,
    });
  }

  Future<String?> uploadCoverWeb(Uint8List bytes) async {
    try {
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final filePath = 'covers/$fileName.jpg';

      final res = await supabase.storage
          .from('book-covers')
          .uploadBinary(filePath, bytes);

      print("UPLOAD SUCCESS: $res");

      final url = supabase.storage.from('book-covers').getPublicUrl(filePath);

      return url;
    } catch (e) {
      print("🔥 ERROR ASLI SUPABASE: $e"); // ⬅️ INI PENTING
      return null;
    }
  }
}
