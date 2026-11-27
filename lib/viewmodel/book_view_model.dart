import 'package:flutter/material.dart';
import 'package:supabase_proj/core/book_service.dart';
import 'package:supabase_proj/models/book_model.dart';

class BookViewModel extends ChangeNotifier {
  final BookService _bookService = BookService();

  // privata perché la modifica avviene solo dentro il view model
  List<Book> _books = [];
  bool isLoading = false;

  // getter pubblico per la lista di libri
  List<Book> get books => _books;

  Future<void> loadAllBooks() async {
    isLoading = true;
    notifyListeners();
    try {
      _books = await _bookService.fetchBooks();
    } catch (e) {
      print('errore nel caricamento della lista di libri: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // carimaneto dei libri
  Future<void> loadBooks() async {
    isLoading = true;
    notifyListeners();

    try {
      _books = await _bookService.fetchBookForCurrentUser();
    } catch (e) {
      print('Errore caricamento libri: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // aggiungere nuovo libro
  Future<void> addBook(Book book) async {
    try {
      await _bookService.createBook(book);
      _books.insert(0, book);
      notifyListeners();
    } catch (e) {
      print('Errore nella creazione del libro: $e');
    }
  }

  // modifica libro
  Future<void> updateBook(Book updatedBook) async {
    try {
      await _bookService.updateBook(updatedBook);
      final index = _books.indexWhere((b) => b.id == updatedBook.id);
      if (index != -1) {
        _books[index] = updatedBook;
      }
      notifyListeners();
    } catch (e) {
      print('Errore aggiornamento libro: $e');
    }
  }

  // cancellazone libro
  Future<void> deleteBook(String bookId) async {
    try {
      await _bookService.deleteBook(bookId);
      _books.removeWhere((b) => b.id == bookId);
      notifyListeners();
    } catch (e) {
      print('Errore cancellazione libro: $e');
    }
  }
}
