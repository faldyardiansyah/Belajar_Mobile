import 'package:flutter/material.dart';

class DetailProduk extends StatelessWidget {
  final Map data;

  const DetailProduk({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Produk"),
        backgroundColor: Colors.orange,
      ),
      body: Center( 
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15), 
          ),
          
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network("${data['gambar_produk']}", height: 300,),
                const SizedBox(height: 10),
                Text(
                  "${data['nama_produk']}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "Rp ${data['harga_produk']}",
                  style: const TextStyle(fontSize: 18, color: Colors.green),
                ),
                const SizedBox(height: 10),
                Text("${data['deskripsi_produk']}"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}