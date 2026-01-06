import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../api/config.dart';
import '../providers/product_provider.dart';

class UbahProduk extends StatefulWidget {
  final Map data;
  final int index; 

  const UbahProduk({
    super.key, 
    required this.data, 
    required this.index,
  });

  @override
  State<UbahProduk> createState() => _UbahProdukState();
}

class _UbahProdukState extends State<UbahProduk> {
  final namaC = TextEditingController();
  final hargaC = TextEditingController();
  File? gambar;
  late String gambarLama;

  @override
  void initState() {
    super.initState();
    namaC.text = widget.data['nama_produk'];
    hargaC.text = widget.data['harga_produk'];
    gambarLama = widget.data['gambar_produk'];
  }

  Future pilihGambar() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() => gambar = File(img.path));
    }
  }

  Future ubahProduk() async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${ApiConfig.baseUrl}/edit.php"),
    );

    request.fields['id_produk'] = widget.data['id_produk'];
    request.fields['nama_produk'] = namaC.text;
    request.fields['harga_produk'] = hargaC.text;

    if (gambar != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'gambar_produk',
        gambar!.path,
      ));
    }

    var response = await request.send();
    if (response.statusCode == 200) {

      context.read<ProductProvider>().ubahProduk(widget.index, {
        'id_produk': widget.data['id_produk'],
        'nama_produk': namaC.text,
        'harga_produk': hargaC.text,
        'gambar_produk': gambar != null ? gambar!.path : gambarLama,
      });

      Navigator.pop(context);
      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal mengubah produk")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ubah Produk"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: namaC,
              decoration: const InputDecoration(labelText: "Nama Produk"),
            ),
            TextField(
              controller: hargaC,
              decoration: const InputDecoration(labelText: "Harga Produk"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            gambar != null
                ? Image.file(gambar!, height: 150)
                : Image.network(gambarLama, height: 150),
            ElevatedButton(
              onPressed: pilihGambar,
              child: const Text("Pilih Gambar Baru"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: ubahProduk,
              child: const Text("SIMPAN"),
            ),
          ],
        ),
      ),
    );
  }
}
