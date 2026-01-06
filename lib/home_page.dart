import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../api/config.dart';
import '../providers/product_provider.dart';
import './crud/detail_produk.dart';
import './crud/tambah_produk.dart';
import './crud/ubah_produk.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<String> _pageTitles = [
    "Home (Data Produk)",
    "Pencarian Produk",
    "Notifikasi",
    "Profil Pengguna"
  ];

  @override
  void initState() {
    super.initState();
    _muatDataAwal();
  }

  Future<void> _muatDataAwal() async {
    final res = await http.get(Uri.parse("${ApiConfig.baseUrl}/read.php"));
    if (res.statusCode == 200) {
      List responseData = json.decode(res.body);
      context.read<ProductProvider>().setProduk(
            responseData.map((e) => Map<String, dynamic>.from(e)).toList(),
          );
    }
  }

  Future<void> hapusProduk(String id, int index) async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/delete.php"),
      body: {"id_produk": id},
    );
    context.read<ProductProvider>().hapusProduk(index);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 0) _muatDataAwal();
    });
  }

  Widget _buildProductList(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        if (provider.produkList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: provider.produkList.length,
          itemBuilder: (context, i) {
            var item = provider.produkList[i];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailProduk(data: item),
                  ),
                );
              },
              child: Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Image.network(
                    "${item['gambar_produk']}",
                    width: 55,
                    fit: BoxFit.cover,
                  ),
                  title: Text(item['nama_produk']),
                  subtitle: Text("Rp ${item['harga_produk']}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UbahProduk(
                                data: item,
                                index: i,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Konfirmasi"),
                              content: const Text("Ingin hapus data ini?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Batal"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    hapusProduk(item['id_produk'], i);
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Hapus"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> get _pages => <Widget>[
        _buildProductList(context),
        const Center(child: Text('Konten Halaman Pencarian')),
        const Center(child: Text('Konten Halaman Notifikasi')),
        const ProfilePage(),
      ];

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: _selectedIndex == 3 
      ? null 
      : AppBar(
          title: Text(_pageTitles[_selectedIndex]),
          backgroundColor: Colors.orange,
        ),
    floatingActionButton: _selectedIndex == 0 
        ? FloatingActionButton(
            backgroundColor: Colors.orange,
            child: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TambahProduk()),
              );
            },
          )
        : null,
    body: IndexedStack(
      index: _selectedIndex,
      children: _pages,
    ),
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.orange,
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: "Pencarian"),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Notifikasi"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
      ],
    ),
  );
}
}
