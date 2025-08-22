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

class HitungJarakPage extends StatefulWidget {
  const HitungJarakPage({super.key});

  @override
  State<HitungJarakPage> createState() => _HitungJarakPageState();
}

class _HitungJarakPageState extends State<HitungJarakPage> {
  List<Trafo> daftarTrafo = [];
  Trafo? selectedTrafo;

  final TextEditingController latController = TextEditingController();
  final TextEditingController longController = TextEditingController();

  double? jarak;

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
      selectedTrafo = null;
    });
  }

  // fungsi menghitung jarak (Haversine Formula)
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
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

              // Dropdown pilih trafo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: DropdownButtonFormField<Trafo>(
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFE0EDFF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  hint: const Text("Pilih Trafo", style: 
                    TextStyle(
                      fontSize: 18,
                      fontWeight:FontWeight.w600,
                      color: Color(0xFF395886))),
                  value: selectedTrafo,
                  items: daftarTrafo
                      .map((trafo) => DropdownMenuItem(
                            value: trafo,
                            child: Text(trafo.nama, style: const TextStyle(
                              fontSize: 18,
                              color: Color(0xFF395886))),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedTrafo = value;
                      jarak = null;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Informasi Trafo
              if (selectedTrafo != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCADAFF),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow("Nomor Gardu Distribusi", selectedTrafo!.nomorGardu),
                        _infoRow("Kode Feeder", selectedTrafo!.kodeFeeder),
                        _infoRow("No Tiang", selectedTrafo!.noTiang),
                        _infoRow("Nama", selectedTrafo!.nama),
                        _infoRow("Alamat", selectedTrafo!.alamat),
                        _infoRow("Jumlah Pelanggan", selectedTrafo!.jumlahPelanggan),
                        _infoRow("Total Daya (KVA)", selectedTrafo!.totalDaya),
                        _infoRow("Rasio Pembebanan", selectedTrafo!.rasioPembebanan),
                        _infoRow("ULP", selectedTrafo!.ulp),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              _inputField(controller: latController, label: "Masukkan Latitude"),
              const SizedBox(height: 20),
              _inputField(controller: longController, label: "Masukkan Longitude"),

              const SizedBox(height: 30),

              // Tombol Hitung & Refresh
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEFFAF),
                      foregroundColor: const Color(0xFF395886),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    ),
                    onPressed: () {
                      if (selectedTrafo != null &&
                          latController.text.isNotEmpty &&
                          longController.text.isNotEmpty) {
                        double userLat = double.tryParse(latController.text) ?? 0;
                        double userLon = double.tryParse(longController.text) ?? 0;
                        double distance = hitungJarak(
                          userLat,
                          userLon,
                          selectedTrafo!.latitude,
                          selectedTrafo!.longitude,
                        );
                        setState(() {
                          jarak = distance;
                        });
                      }
                    },
                    child: const Text("Hitung Jarak",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF395886),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    onPressed: () {
                      setState(() {
                        selectedTrafo = null;
                        latController.clear();
                        longController.clear();
                        jarak = null;
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text("Refresh",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            
            const SizedBox(height: 25),

            if (jarak != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEFFAF), // kuning muda
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Jarak Pelanggan ke Trafo adalah",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily:'Sen',
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF395886),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${jarak!.toStringAsFixed(2)} km",
                        style: const TextStyle(
                          fontSize: 36, // lebih gede
                          fontFamily: 'Sen',
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF395886),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF395886))),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: "0.0000",
              hintStyle: const TextStyle(
                fontSize: 16,
                color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFF0F3FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  // Helper untuk format label bold + isi normal
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(
                fontFamily: 'Sen',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF395886),
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 16,
                color: Color(0xFF395886),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
