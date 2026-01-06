import 'package:flutter/material.dart';

class ProductProvider extends ChangeNotifier {
  List<Map<String, dynamic>> produkList = [];

  void setProduk(List<Map<String, dynamic>> data) {
    produkList = data;
    notifyListeners();
  }

  void tambahProduk(Map<String, dynamic> data) {
    produkList.add(data);
    notifyListeners();
  }

  void ubahProduk(int index, Map<String, dynamic> data) {
    produkList[index] = data;
    notifyListeners();
  }

  void hapusProduk(int index) {
    produkList.removeAt(index);
    notifyListeners();
  }
}
