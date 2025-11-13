import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:projeto_fase_2/widgets/custom_app_bar.dart';
import 'package:projeto_fase_2/screens/home_screen.dart';
import '../models/user_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Future<List<User>> _usersFuture;
  bool _isSearchActive = false;
  bool _isHomeActive = false;
  String _currentQuery = '';
  String _lastSubmittedQuery = '';

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers('');
  }

  Future<List<User>> _fetchUsers(String query) async {
    const url =
        'https://my-json-server.typicode.com/JoaoVitorRP/jsplaceholder/users';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);

        final List<User> allUsers = jsonList
            .map((json) => User.fromJson(json))
            .toList();

        if (query.isEmpty) {
          setState(() {
            _isHomeActive = true;
          });
          return allUsers;
        }

        final lowercaseQuery = query.toLowerCase();

        return allUsers.where((user) {
          return user.name.toLowerCase().contains(lowercaseQuery);
        }).toList();
      } else {
        throw Exception(
          'Falha ao carregar usuários. Status Code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erro na requisição (http): $e');
    }
  }

  void _toggleSearchState() {
    setState(() {
      _isSearchActive = !_isSearchActive;
    });
  }

  void _handleSearchChanged(String query) {
    _currentQuery = query;
  }

  void _handleSearchSubmit(String query) {
    setState(() {
      _isHomeActive = false;
      _usersFuture = _fetchUsers(query);
      _lastSubmittedQuery = query;
    });
  }

  void _resetSearch() {
    if (_lastSubmittedQuery.isNotEmpty) {
      setState(() {
        _isHomeActive = true;
        _usersFuture = _fetchUsers('');
        _lastSubmittedQuery = '';
        _isSearchActive = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isHomeActive: _isHomeActive,
        isSearchActive: _isSearchActive,
        isSearchVisible: true,
        onHomeTap: _resetSearch,
        onSearchTap: _toggleSearchState,
        onSearchChanged: _handleSearchChanged,
        onSearchSubmit: _handleSearchSubmit,
      ),
      body: HomeScreen(users: _usersFuture, lastQuery: _lastSubmittedQuery),
    );
  }
}
