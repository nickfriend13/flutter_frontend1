import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movies & People',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Movie>> moviesFuture;
  late Future<List<Person>> peopleFuture;

  @override
  void initState() {
    super.initState();
    moviesFuture = fetchMovies();
    peopleFuture = fetchPeople();
  }

  Future<List<Movie>> fetchMovies() async {
    final response = await http.get(Uri.parse('http://localhost:5000/movies'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  Future<List<Person>> fetchPeople() async {
    final response = await http.get(Uri.parse('http://localhost:5000/people'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Person.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load people');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movies & People')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Movies',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            FutureBuilder<List<Movie>>(
              future: moviesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else {
                  final movies = snapshot.data!;
                  return Column(
                    children: movies.map((m) => MovieCard(movie: m)).toList(),
                  );
                }
              },
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('People',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            FutureBuilder<List<Person>>(
              future: peopleFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else {
                  final people = snapshot.data!;
                  return Column(
                    children: people.map((p) => PersonCard(person: p)).toList(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class Movie {
  final int id;
  final String title;
  final int released;
  final String? tagline;

  Movie(
      {required this.id,
      required this.title,
      required this.released,
      required this.tagline});

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['Id'],
      title: json['Properties']['title'],
      released: json['Properties']['released'],
      tagline: json['Properties']['tagline'],
    );
  }
}

class Person {
  final String name;
  final int? born;

  Person({required this.name, this.born});

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      name: json['Properties']['name'],
      born: json['Properties']['born'], // nullable
    );
  }
}

class MovieCard extends StatelessWidget {
  final Movie movie;
  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(movie.title),
        subtitle: Text('${movie.released} • ${movie.tagline}'),
        trailing: Text('ID: ${movie.id}'),
      ),
    );
  }
}

class PersonCard extends StatelessWidget {
  final Person person;
  const PersonCard({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(person.name),
        subtitle: Text(
            person.born != null ? 'Born: ${person.born}' : 'Born: Unknown'),
      ),
    );
  }
}
