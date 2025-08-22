import 'package:flutter/material.dart';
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
  final double latitude;
  final double longitude;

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
    required this.latitude,
    required this.longitude,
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
      latitude: double.tryParse(row[9].toString()) ?? 0.0,
      longitude: double.tryParse(row[10].toString()) ?? 0.0,
    );
  }
}

class TrafoWithDistance {
  final Trafo trafo;
  final double jarak;

  TrafoWithDistance({required this.trafo, required this.jarak});
}

class CariTrafoPage extends StatefulWidget {
  const CariTrafoPage({super.key});

  @override
  State<CariTrafoPage> createState() => _CariTrafoPageState();
}

class _CariTrafoPageState extends State<CariTrafoPage> {
  final TextEditingController latController = TextEditingController();
  final TextEditingController lngController = TextEditingController();
  
  List<Trafo> daftarTrafo = [];
  List<TrafoWithDistance> hasilPencarian = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadCsvData();
  }

  Future<void> loadCsvData() async {
    final rawData = await rootBundle.loadString("assets/data/data.csv");
    List<List<dynamic>> csvTable = const CsvToListConverter().convert(rawData);

    setState(() {
      daftarTrafo = csvTable.skip(1).map((row) => Trafo.fromCsv(row)).toList();
    });
  }

  // Fungsi menghitung jarak (Haversine Formula)
  double hitungJarak(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371; // km
    double dLat = _deg2rad(lat2 - lat1);
    double dLon = _deg2rad(lon2 - lon1);
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  void cariTrafoTerdekat() {
    if (latController.text.isEmpty || lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi latitude dan longitude')),
      );
      return;
    }

    double userLat = double.tryParse(latController.text) ?? 0;
    double userLng = double.tryParse(lngController.text) ?? 0;

    if (userLat == 0 || userLng == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format koordinat tidak valid')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    List<TrafoWithDistance> allTrafoWithDistance = daftarTrafo.map((trafo) {
      double jarak = hitungJarak(userLat, userLng, trafo.latitude, trafo.longitude);
      return TrafoWithDistance(trafo: trafo, jarak: jarak);
    }).toList();

    // Filter trafo dengan jarak <= 2KM
    List<TrafoWithDistance> trafoInRange = allTrafoWithDistance
        .where((item) => item.jarak <= 2.0)
        .toList();

    // Urutkan berdasarkan jarak
    trafoInRange.sort((a, b) => a.jarak.compareTo(b.jarak));

    // Ambil maksimal 5 trafo terdekat
    setState(() {
      hasilPencarian = trafoInRange.take(5).toList();
      isLoading = false;
    });

    if (hasilPencarian.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada trafo dalam radius 2KM')),
      );
    }
  }

  void clearForm() {
    setState(() {
      latController.clear();
      lngController.clear();
      hasilPencarian.clear();
    });
    
    // Hapus focus dari text field untuk memastikan tidak ada sisa input
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    latController.dispose();
    lngController.dispose();
    super.dispose();
  }
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFCEE3FF), // kiri
                      Color(0xFF628ECB), // tengah
                      Color(0xFFCEE3FF), // kanan
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    "BENTARA",
                    style: TextStyle(
                      fontSize: 45,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFEFFAF),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Judul
              const Text(
                "Cari 5 Trafo Terdekat",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF395886),
                ),
              ),

              const SizedBox(height: 40),

              // Input Latitude
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Masukkan Latitude",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF395886),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: latController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "5.1953",
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFFF0F3FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 12),
                ),
                onChanged: (value) {
                  // Trigger rebuild untuk memastikan UI terupdate
                  setState(() {});
                },
              ),

              const SizedBox(height: 20),

              // Input Longitude
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Masukkan Longitude",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF395886),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: lngController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "97.15587",
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: const Color(0xFFF0F3FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 12),
                ),
                onChanged: (value) {
                  // Trigger rebuild untuk memastikan UI terupdate
                  setState(() {});
                },
              ),

              const SizedBox(height: 40),

              // Tombol Cari dan Clear
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: isLoading ? null : cariTrafoTerdekat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEFFAF),
                      foregroundColor: const Color(0xFF395886),
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 4,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Cari Trafo Terdekat",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: clearForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF628ECB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 4,
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text(
                      "Clear",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Hasil Pencarian
              if (hasilPencarian.isNotEmpty) ...[
                const Text(
                  "5 Trafo Terdekat (≤ 2KM)",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF395886),
                  ),
                ),
                const SizedBox(height: 20),
                ...hasilPencarian.asMap().entries.map((entry) {
                  int index = entry.key;
                  TrafoWithDistance item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F3FA),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color(0xFF628ECB),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.trafo.nama,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF395886),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEFFAF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${item.jarak.toStringAsFixed(2)} km',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF395886),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow('No. Gardu', item.trafo.nomorGardu),
                        _buildInfoRow('Alamat', item.trafo.alamat),
                        _buildInfoRow('Feeder', item.trafo.kodeFeeder),
                        _buildInfoRow('No. Tiang', item.trafo.noTiang),
                        _buildInfoRow('Pelanggan', item.trafo.jumlahPelanggan),
                        _buildInfoRow('Total Daya', '${item.trafo.totalDaya} KVA'),
                        _buildInfoRow('ULP', item.trafo.ulp),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF628ECB),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF395886),
              ),
            ),
          ),
        ],
      ),
    );
  }
}