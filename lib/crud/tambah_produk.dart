import 'dart:io';
import 'package:chicken_food/providers/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../api/config.dart';

class TambahProduk extends StatefulWidget {
  const TambahProduk({super.key});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {
  final namaC = TextEditingController();
  final hargaC = TextEditingController();
  File? gambar;
  late IO.Socket socket;

  @override
  void initState() {
    super.initState();
    connectSocket();
  }

  void connectSocket() {
    socket = IO.io('http://192.168.1.10:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    socket.connect();
  }

  Future pilihGambar() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() => gambar = File(img.path));
    }
  }

  Future simpanProduk() async {
    if (namaC.text.isEmpty || hargaC.text.isEmpty || gambar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi!")),
      );
      return;
    }

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("${ApiConfig.baseUrl}/create.php"),
    );

    request.fields['nama_produk'] = namaC.text;
    request.fields['harga_produk'] = hargaC.text;
    request.files.add(await http.MultipartFile.fromPath(
      'gambar_produk',
      gambar!.path,
    ));

    var response = await request.send();
    if (response.statusCode == 200) {
      socket.emit('announcement:send', {
        'message': 'Produk baru ditambahkan: ${namaC.text}'
      });

      context.read<ProductProvider>().tambahProduk({
        'nama_produk': namaC.text,
        'harga_produk': hargaC.text,
        'gambar_produk': gambar!.path
      });
      
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menyimpan produk")),
      );
    }
  }

  @override
  void dispose() {
    socket.disconnect();
    socket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Produk"),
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
                : const Text("Belum ada gambar"),
            ElevatedButton(
              onPressed: pilihGambar,
              child: const Text("Pilih Gambar"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: simpanProduk,
              child: const Text("SIMPAN"),
            ),
          ],
        ),
      ),
    );
  }
}