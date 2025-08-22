import 'package:flutter/material.dart';

class HasilTrafoPage extends StatelessWidget {
  final List<Map<String, dynamic>> hasil;

  const HasilTrafoPage({Key? key, required this.hasil}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF628ECB),
        foregroundColor: const Color(0xFFFEFFAF),
        title: const Text(
          "5 Trafo Terdekat",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 4,
      ),
      body: hasil.isEmpty
          ? const Center(
              child: Text(
                'Tidak ada data trafo ditemukan',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF395886),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: hasil.length,
              itemBuilder: (context, index) {
                final trafo = hasil[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFFF0F3FA),
                          const Color(0xFFCADAFF).withOpacity(0.5),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header dengan ranking
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF628ECB),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trafo["nama"] ?? "Nama tidak tersedia",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF395886),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.red,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${(trafo["jarak"] as double).toStringAsFixed(2)} km",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Detail informasi trafo
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _infoRow("No. Gardu", trafo["nomorGardu"]),
                              _infoRow("Kode Feeder", trafo["kodeFeeder"]),
                              _infoRow("No. Tiang", trafo["noTiang"]),
                              _infoRow("Alamat", trafo["alamat"]),
                              _infoRow("Jumlah Pelanggan", trafo["jumlahPelanggan"]),
                              _infoRow("Total Daya (KVA)", trafo["totalDaya"]),
                              _infoRow("Rasio Pembebanan", trafo["rasioPembebanan"]),
                              _infoRow("ULP", trafo["ulp"]),
                              _infoRow("Koordinat", 
                                "${trafo["lat"]?.toStringAsFixed(6)}, ${trafo["lng"]?.toStringAsFixed(6)}"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      // Tombol kembali floating
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context),
        backgroundColor: const Color(0xFF395886),
        foregroundColor: Colors.white,
        label: const Text(
          "Kembali",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.arrow_back),
      ),
    );
  }

  Widget _infoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              "$label:",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF395886),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? "Tidak tersedia",
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF395886),
              ),
            ),
          ),
        ],
      ),
    );
  }
}