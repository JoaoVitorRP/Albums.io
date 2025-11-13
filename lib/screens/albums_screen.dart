import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:projeto_fase_2/screens/photo_list_screen.dart';

import 'package:projeto_fase_2/widgets/custom_app_bar.dart';
import '../models/user_model.dart';
import '../models/album_model.dart';
import '../widgets/album_card.dart';

class AlbumsScreen extends StatefulWidget {
  final User user;

  const AlbumsScreen({super.key, required this.user});

  @override
  State<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends State<AlbumsScreen> {
  late Future<List<Album>> _albumsFuture;

  @override
  void initState() {
    super.initState();
    _albumsFuture = _fetchAlbums(widget.user.id);
  }

  // Função para buscar álbuns do usuário
  Future<List<Album>> _fetchAlbums(int userId) async {
    final url =
        'https://my-json-server.typicode.com/JoaoVitorRP/jsplaceholder/albums?userId=$userId';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => Album.fromJson(json)).toList();
      } else {
        throw Exception(
          'Falha ao carregar álbuns. Status Code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erro na requisição (http) para álbuns: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isHomeActive: false,
        isSearchActive: false,
        isSearchVisible: false,
        onHomeTap: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
        onSearchTap: () {},
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20.0),
        children: [
          _buildProfileHeader(context),

          Divider(color: Colors.grey, thickness: 1),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Álbuns de ${widget.user.name}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Selecione um álbum para visualizar suas fotos',
                  style: TextStyle(fontSize: 15, color: Colors.black),
                ),
              ],
            ),
          ),

          Divider(color: Colors.grey, thickness: 1),

          FutureBuilder<List<Album>>(
            future: _albumsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Erro ao carregar álbuns: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                );
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                return _buildAlbumList(snapshot.data!);
              } else {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('Nenhum álbum encontrado para este usuário.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(widget.user.pfpLink),
            onBackgroundImageError: (exception, stackTrace) =>
                const Icon(Icons.person, size: 30, color: Colors.grey),
          ),
          const SizedBox(width: 15),
          Text(
            widget.user.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumList(List<Album> albums) {
    return Column(
      children: albums.map((album) {
        return AlbumCard(
          album: album,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    PhotoListScreen(user: widget.user, album: album),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
