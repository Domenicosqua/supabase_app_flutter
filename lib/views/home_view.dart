import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_proj/models/book_model.dart';
import 'package:supabase_proj/viewmodel/auth_view_model.dart';
import 'package:supabase_proj/viewmodel/book_view_model.dart';
import 'package:supabase_proj/views/add_book_view.dart';
import 'package:supabase_proj/views/auth/login_view.dart';
import 'package:supabase_proj/views/book_detail_view.dart';
import 'package:supabase_proj/views/widgets/bottom_nav_bar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BookViewModel>().loadAllBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    final bookVm = Provider.of<BookViewModel>(context);
    final books = bookVm.books;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            onPressed: () async {
              await vm.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginView()),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: books.isEmpty
          ? ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddBookView()),
                );
              },
              child: const Text('Aggiungi nuovo libro'),
            )
          : GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemBuilder: ((context, index) {
                final book = books[index];
                final images = book.images ?? [];
                final String? imageUrl = images.isNotEmpty
                    ? images.first.imageUrl
                    : null;
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailView(book: book),
                      ),
                    );
                  },
                  child: Card(
                    child: Column(
                      children: [
                        Expanded(
                          child: imageUrl != null && imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                )
                              : const Icon(Icons.book),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              itemCount: books.length,
            ),
      bottomNavigationBar: BottomNavBar(currentIndex: 0),
      floatingActionButton: IconButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddBookView()),
          );
        },
        icon: const Icon(Icons.add),
      ),
    );
  }
}
