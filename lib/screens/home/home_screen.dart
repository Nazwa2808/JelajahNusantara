import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:jelajahnusantara/services/artikel_service.dart';
import '../../models/artikel_model.dart';
import '../../widgets/grid_artikel_populer.dart';
import '../../controllers/artikel_controller.dart';
import '../../widgets/grid_artikel_all.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Artikel> artikelAll = [];
  int page = 1;
  final int limit = 5;
  bool isLoading = false;
  bool hasMore = true;

  late Future<List<Artikel>> _futureArtikelPopuler;

  Future<void> loadArtikel() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    try {
      final getArtikel = await ArtikelService.getArtikel(page, limit);
      final totalData = jsonDecode(getArtikel.body)["totalData"];

      final data = await ArtikelController.getArtikel(page, limit);

      setState(() {
        artikelAll.addAll(data);
        if (artikelAll.length >= totalData) {
          hasMore = false;
        } else {
          page++;
        }
      });
    } catch (e) {
      debugPrint("Gagal memuat artikel: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _futureArtikelPopuler = ArtikelController.getArtikel(1, 4);
    loadArtikel();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0XFFD1A824);

    return SafeArea(
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // HEADER
            Row(
              children: [
                const CircleAvatar(
                  backgroundImage: AssetImage('assets/images/Loopy.jpeg'),
                  radius: 23,
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hello",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("Shin Tae Yong", style: TextStyle(fontSize: 14)),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.notifications, color: gold, size: 28)
              ],
            ),

            const SizedBox(height: 18),

            // SEARCH BAR
            TextField(
              decoration: InputDecoration(
                hintText: "Cari Tempat Wisata",
                hintStyle: const TextStyle(fontSize: 14),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: gold.withOpacity(0.12),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 22),

            // POPULER TITLE
            const Text(
              "Populer",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // POPULER GRID
            FutureBuilder(
              future: _futureArtikelPopuler,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }

                final artikelList = snapshot.data ?? [];

                return Column(
                  children: [
                    GridArtikelPopuler(artikelList: artikelList),
                    const SizedBox(height: 20),

                    // CARD CTA
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Image.asset(
                            "assets/icons/newspaper.png",
                            width: 38,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lihat Artikel Kamu',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Yuk, Mulai Buat Artikel Kamu Sendiri',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.arrow_forward,
                                color: gold, size: 20),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                );
              },
            ),

            // ARTIKEL LAINNYA TITLE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  "Artikel Lainnya",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "See All",
                  style: TextStyle(
                    fontSize: 12,
                    color: gold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // GRID ALL
            GridArtikelAll(artikelList: artikelAll),

            const SizedBox(height: 12),

            // LOAD MORE
            if (hasMore)
              Center(
                child: ElevatedButton(
                  onPressed: isLoading ? null : loadArtikel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                  ),
                  child: isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(8),
                          child:
                              CircularProgressIndicator(color: Colors.white),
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

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
