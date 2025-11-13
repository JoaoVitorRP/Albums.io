import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../widgets/profile_card.dart';
import './albums_screen.dart';

class HomeScreen extends StatefulWidget {
  final Future<List<User>> users;
  final String lastQuery;

  const HomeScreen({super.key, required this.users, required this.lastQuery});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.lastQuery.isNotEmpty
                  ? Text(
                      'Você pesquisou por "${widget.lastQuery}"',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    )
                  : const Text(
                      'Perfis',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

              SizedBox(height: 4),
              Text(
                'Selecione um perfil para visualizar seus álbuns',
                style: TextStyle(fontSize: 15, color: Colors.black),
              ),
            ],
          ),
        ),
        Divider(color: Colors.grey, thickness: 1),

        Expanded(
          child: FutureBuilder<List<User>>(
            future: widget.users,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'Erro: ${snapshot.error}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                );
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                final users = snapshot.data!;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15.0,
                    vertical: 20.0,
                  ),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.7,
                        ),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return ProfileCard(
                        user: user,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AlbumsScreen(user: user),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              } else {
                return const Center(child: Text('Nenhum usuário encontrado.'));
              }
            },
          ),
        ),
      ],
    );
  }
}
