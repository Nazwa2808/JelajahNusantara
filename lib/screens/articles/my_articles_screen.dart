import 'package:flutter/material.dart';

import 'package:jelajahnusantara/screens/articles/from_screen.dart';
import '../../controllers/artikel_controller.dart';
import '../../models/artikel_model.dart';
import '../../widgets/grid_my_artikel.dart';

class MyArticlesScreen extends StatefulWidget {
  const MyArticlesScreen({super.key});

  @override
  State<MyArticlesScreen> createState() => _MyArticlesScreenState();
}

class _MyArticlesScreenState extends State<MyArticlesScreen> {
  List<Artikel> _artikelList = [];
  int _page = 1;
  final int _limit = 3;
  bool _isLoading = false;
  bool _hasMore = true;

  Future<void> _loadArtikel({bool reset = false}) async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      if (reset) {
        _page = 1;
        _artikelList.clear();
        _hasMore = true;
      }

      final data = await ArtikelController.getMyArtikel(_page, _limit);
      setState(() {
        _artikelList.addAll(data);
        if (data.length < _limit) {
          _hasMore = false;
        } else {
          _page++;
        }
      });
    } catch (e) {
      debugPrint("Gagal memuat artikel: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat artikel: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadArtikel();
  }

  Future<void> _goToCreateArticle() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ArticlesFormScreen(isEdit: false),
      ),
    );

    // Jika artikel baru dibuat, refresh list
    if (result == true) {
      _loadArtikel(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: const [
                    CircleAvatar(
                      backgroundImage: AssetImage('assets/images/Loopy.jpeg'),
                      radius: 25,
                    ),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hello",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("Username", style: TextStyle(fontSize: 15)),
                      ],
                    ),
                    Spacer(),
                    Icon(Icons.notifications, color: Color(0XFFD1A824), size: 30),
                  ],
                ),

                const SizedBox(height: 20),

                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari Tempat Wisata',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0XFFD1A824).withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Header List Artikel
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("List Artikel Kamu",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500)),
                    TextButton.icon(
                      onPressed: _goToCreateArticle,
                      icon: const Icon(Icons.add_circle_outline,
                          color: Color(0XFFD1A824), size: 20),
                      label: const Text("Buat Artikel Saya",
                          style: TextStyle(
                              color: Color(0XFFD1A824),
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    )
                  ],
                ),

                const SizedBox(height: 10),

                // Grid Artikel
                GridMyArtikel(artikelList: _artikelList),

                const SizedBox(height: 10),
                if (_hasMore)
                  Center(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => _loadArtikel(),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0XFFD1A824)),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text("Load More"),
                    ),
                  )
                else
                  const Center(
                    child: Text(
                      "Semua Artikel Sudah Dimuat",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
