import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_proj/models/book_image.dart';
import 'package:supabase_proj/models/book_model.dart';

class BookService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Book>> fetchBookForCurrentUser() async {
    final userId = _client.auth.currentUser?.id;

    if (userId == null) {
      return [];
    }

    final response = await _client
        .from('books')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((book) => Book.fromMap(book)).toList();
  }

  Future<void> createBook(Book book) async {
    final response = await _client.from('books').insert(book.toMap()).select();

    print('inserimento del libro $response');
  }

  Future<void> updateBook(Book book) async {
    await _client.from('book').update(book.toMap()).eq('id', book.id);
    // con eq mi assicuro che peschi solo la riga giusta
  }

  // eliminiamo solo il libro corrispondente all'id
  Future<void> deleteBook(String bookId) async {
    await _client.from('book').delete().eq('id', bookId);
  }

  Future<List<Book>> fetchBooks() async {
    final response = await _client
        .from('books')
        .select('*, book_images (id, book_id, image_url)')
        .order('created_at', ascending: false);

    // facciamo in modo che i dati che otteniamo vengano resi una lista
    // la risposta da supabase che è una lita di mappe
    final data = response as List;
    // processo di mappatura annidato
    return data.map((map) {
      // estraiamo la mappa di images dalla mappa del libro e usiamo as list con ?
      final images = (map['book_images'] as List<dynamic>?)
          // se ci sono immagini iteriamo su ciascuna immagine
          ?.map((img) => BookImage.fromMap(img))
          .toList();
      // restituiamo un libro che non avrà solo i campi dell'oggetto libro ma anche i campi dell'oggetto immagine associati tramite bookId al libro stesso
      return Book.fromMap(map, images: images);
    }).toList();
  }
}
