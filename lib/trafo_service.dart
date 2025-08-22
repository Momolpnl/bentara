import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import 'dart:math';

class Trafo {
  final String nama;
  final String nomorGardu;
  final String kodeFeeder;
  final String noTiang;
  final String alamat;
  final String jumlahPelanggan;
  final String totalDaya;
  final String rasioPembebanan;
  final String ulp;
  final double lat;
  final double lng;

  Trafo({
    required this.nama,
    required this.nomorGardu,
    required this.kodeFeeder,
    required this.noTiang,
    required this.alamat,
    required this.jumlahPelanggan,
    required this.totalDaya,
    required this.rasioPembebanan,
    required this.ulp,
    required this.lat,
    required this.lng,
  });

  factory Trafo.fromCsv(List<dynamic> row) {
    return Trafo(
      nama: row[0].toString(),
      nomorGardu: row[1].toString(),
      kodeFeeder: row[2].toString(),
      noTiang: row[3].toString(),
      alamat: row[4].toString(),
      jumlahPelanggan: row[5].toString(),
      totalDaya: row[6].toString(),
      rasioPembebanan: row[7].toString(),
      ulp: row[8].toString(),
      lat: double.tryParse(row[9].toString()) ?? 0.0,
      lng: double.tryParse(row[10].toString()) ?? 0.0,
    );
  }
}

class TrafoService {
  Future<List<Trafo>> _loadData() async {
    try {
      final rawData = await rootBundle.loadString("assets/data/data.csv");
      List<List<dynamic>> csvTable = const CsvToListConverter().convert(rawData);
      
      // Skip header row dan convert ke Trafo objects
      return csvTable.skip(1).map((row) => Trafo.fromCsv(row)).toList();
    } catch (e) {
      print('Error loading CSV data: $e');
      throw Exception('Gagal memuat data trafo: $e');
    }
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371; // radius bumi dalam kilometer
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = 
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) *
        (sin(dLon / 2) * sin(dLon / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  Future<List<Map<String, dynamic>>> cariTrafoTerdekat(double lat, double lng) async {
    try {
      final trafoList = await _loadData();

      if (trafoList.isEmpty) {
        throw Exception('Data trafo tidak ditemukan');
      }

      // Hitung jarak untuk setiap trafo
      final hasil = trafoList.map((trafo) {
        final jarak = _haversine(lat, lng, trafo.lat, trafo.lng);
        return {
          "nama": trafo.nama,
          "nomorGardu": trafo.nomorGardu,
          "kodeFeeder": trafo.kodeFeeder,
          "noTiang": trafo.noTiang,
          "alamat": trafo.alamat,
          "jumlahPelanggan": trafo.jumlahPelanggan,
          "totalDaya": trafo.totalDaya,
          "rasioPembebanan": trafo.rasioPembebanan,
          "ulp": trafo.ulp,
          "lat": trafo.lat,
          "lng": trafo.lng,
          "jarak": jarak,
        };
      }).toList();

      // Urutkan berdasarkan jarak terdekat
      hasil.sort((a, b) => (a["jarak"] as double).compareTo(b["jarak"] as double));

      // Ambil 5 terdekat
      return hasil.take(5).toList();
    } catch (e) {
      print('Error in cariTrafoTerdekat: $e');
      throw Exception('Gagal mencari trafo terdekat: $e');
    }
  }
}