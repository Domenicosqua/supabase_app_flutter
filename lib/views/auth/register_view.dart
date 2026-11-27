import 'package:flutter/material.dart';
import 'package:supabase_proj/viewmodel/auth_view_model.dart';
import 'package:provider/provider.dart';
import 'package:supabase_proj/views/auth/login_view.dart';
import 'package:supabase_proj/views/home_view.dart';

// lo stato non viene gestito qua ma dal AuthViewModel, la ui si ricostruisce in modo automatico.
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AuthViewModel>(context);
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Registrati')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // textfiel for email
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(labelText: 'Email'),
                  ),
                  // textfiel for password
                  TextField(
                    controller: passwordController,
                    decoration: InputDecoration(labelText: 'Password'),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      await vm.register(
                        emailController.text,
                        passwordController.text,
                      );
                      // context.mounted è una best practice per evitare errori quando si naviga, si assicura che sia ancora nell'ambito del widget prima di tentare la navigazione
                      if (vm.session != null && context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => HomeView()),
                        );
                      }
                    },
                    child: const Text('Registrati'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginView()),
                      );
                    },
                    child: const Text('Hai un account? Accedi'),
                  ),
                ],
              ),
            ),
    );
  }
}
