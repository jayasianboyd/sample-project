import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'Product.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const JokeListScreen(),
    );
  }
}

class JokeListScreen extends StatefulWidget {
  const JokeListScreen({super.key});

  @override
  State<JokeListScreen> createState() => _JokeListScreenState();
}

class _JokeListScreenState extends State<JokeListScreen> {
  List _jokesList = [];
  bool _isLoading = false;

  Future<void> fetchJokes() async {
    setState(() { _isLoading = true; });
    final url = Uri.parse('http://10.0.2.2:5000/api/Products');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() { _jokesList = jsonDecode(response.body); _isLoading = false; });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchJokes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text('รายการสินค้า', style: TextStyle(fontWeight: FontWeight.bold))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _jokesList.isEmpty
              ? const Center(child: Text('ไม่พบข้อมูล กรุณากดปุ่ม Refresh'))
              : ListView.builder(
                  itemCount: _jokesList.length,
                  itemBuilder: (context, index) {
                    final item = _jokesList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(item['name'] ?? 'ไม่มีชื่อ'),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailScreen(item: item))),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(onPressed: fetchJokes, child: const Icon(Icons.refresh)),
    );
  }
}