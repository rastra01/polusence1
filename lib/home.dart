import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:coba2/formlapor.dart';
import 'services/air_quality_service.dart';
import 'artikel.dart'; // Import service Anda

class AirQualityPage extends StatefulWidget {
  const AirQualityPage({super.key});

  @override
  State<AirQualityPage> createState() => _AirQualityPageState();
}

class _AirQualityPageState extends State<AirQualityPage> {
  String userName = '';
  String currentDate = '';
  int airQualityIndex = 0; // Variabel untuk menyimpan indeks kualitas udara
  double coValue = 0.0; // Nilai karbon monoksida
  double pm25Value = 0.0; // Nilai bahan partikulat (PM2.5)
  double so2Value = 0.0; // Nilai Sulfur Dioksida
  double no2Value = 0.0; // Nilai Nitrogen Dioksida

  @override
  void initState() {
    super.initState();
    _getUserInfo(); // Ambil informasi pengguna
    _getAirQualityData(); // Ambil data kualitas udara
  }

  // Fungsi untuk mendapatkan informasi pengguna
  void _getUserInfo() async {
    User? user = FirebaseAuth.instance.currentUser; // Ambil pengguna saat ini
    if (user != null) {
      String userId = user.uid; // Mengambil UID pengguna
      DatabaseReference databaseReference = FirebaseDatabase.instance.ref();

      // Mengambil data pengguna dari Realtime Database berdasarkan UID
      databaseReference
          .child("users")
          .child(userId) // Menggunakan UID pengguna
          .once()
          .then((DatabaseEvent snapshot) {
        if (snapshot.snapshot.exists) {
          // Jika data ada
          final userData = snapshot.snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            userName = userData['fullName'] != null
                ? userData['fullName']
                : user.email!.split('@')[0]; // Ambil nama lengkap jika ada
            currentDate = userData['dob'] != null
                ? userData['dob'] // Menggunakan tanggal lahir jika ada
                : DateTime.now()
                    .toLocal()
                    .toString()
                    .split(' ')[0]; // Format tanggal YYYY-MM-DD
          });
        } else {
          // Data tidak ada, berikan nilai default
          setState(() {
            userName = user.email!.split('@')[0]; // Ambil nama dari email
            currentDate = DateTime.now()
                .toLocal()
                .toString()
                .split(' ')[0]; // Tanggal sekarang
          });
        }
      }).catchError((error) {
        print("Gagal mengambil data pengguna: $error");
      });
    } else {
      print('Pengguna tidak terautentikasi');
    }
  }

  // Fungsi untuk mendapatkan data kualitas udara
  void _getAirQualityData() async {
    AirQualityService airQualityService = AirQualityService();
    double lat = -7.7956; // Latitude Yogyakarta
    double lon = 110.3695; // Longitude Yogyakarta

    try {
      Map<String, dynamic> airQualityData =
          await airQualityService.getAirQuality(lat, lon);

      setState(() {
        airQualityIndex = airQualityData['list'][0]['main']['aqi'];
        coValue = airQualityData['list'][0]['components']['co'];
        pm25Value = airQualityData['list'][0]['components']['pm2_5'];
        so2Value =
            airQualityData['list'][0]['components']['so2']; // Ambil data SO2
        no2Value =
            airQualityData['list'][0]['components']['no2']; // Ambil data NO2
      });

      // Ambil UID pengguna untuk digunakan sebagai referensi penyimpanan
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String userId = user.uid;
        String timestamp = DateTime.now()
            .millisecondsSinceEpoch
            .toString(); // Menggunakan timestamp sebagai ID yang valid

        // Simpan data ke Realtime Database dengan UID sebagai referensi
        DatabaseReference databaseReference = FirebaseDatabase.instance
            .ref()
            .child('air_quality')
            .child(userId)
            .child(timestamp);
        await databaseReference.set({
          'date': DateTime.now().toString(), // Tanggal pengambilan data
          'aqi': airQualityIndex,
          'co': coValue,
          'pm25': pm25Value,
          'so2': so2Value,
          'no2': no2Value,
        });
      } else {
        print('Pengguna tidak terautentikasi');
      }
    } catch (error) {
      print("Gagal mengambil data kualitas udara: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selamat datang',
                            style: TextStyle(
                              color: Color(0xFF6E7F79),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userName.isEmpty ? 'Pengguna' : userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF18312B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentDate,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF91A09A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: true,
                      onChanged: (value) {},
                      activeThumbColor: const Color(0xFF49A078),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildAirQualityCard(),
                const SizedBox(height: 16),
                _buildStatisticsGrid(),
                const SizedBox(height: 20),
                _buildArticleSection(),
                const SizedBox(height: 20),
                _buildReportSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAirQualityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF49A078), Color(0xFF2F7D62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Indeks kualitas udara',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                airQualityIndex.toString(),
                style: const TextStyle(
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  'AQI',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF63C174),
                  Color(0xFFA5D46E),
                  Color(0xFFFFD166),
                  Color(0xFFFF9F43),
                  Color(0xFFEF6262),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var item in ['Baik', 'Sedang', 'Waspada'])
                Text(
                  item,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildInfoCard(
            'Karbon Monoksida (CO)', coValue.toStringAsFixed(2), Icons.air),
        _buildInfoCard('Bahan Partikulat (PM2.5)', pm25Value.toStringAsFixed(2),
            Icons.cloud),
        _buildInfoCard('Sulfur Dioksida (SO2)', so2Value.toStringAsFixed(2),
            Icons.cloud), // Data SO2
        _buildInfoCard('Nitrogen Dioksida (NO2)', no2Value.toStringAsFixed(2),
            Icons.cloud), // Data NO2
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EFEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF49A078).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: const Color(0xFF49A078)),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFF18312B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.25,
              color: Color(0xFF6E7F79),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Artikel Terkait',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF18312B),
          ),
        ),
        const SizedBox(height: 12),
        // Slider Artikel
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildImageCard('12 Dampak polusi udara bagi kesehatan',
                  'assets/polusi1.jpg'),
              SizedBox(width: 16),
              _buildImageCard('10 tips mengurangi dampak polusi udara',
                  'assets/polusi2.jpg'),
              SizedBox(width: 16),
              _buildImageCard('5 Langkah sederhana menjaga kualitas udara',
                  'assets/polusi3.jpg'),
              SizedBox(width: 16),
              _buildImageCard(
                  'Bahaya polusi udara untuk anak-anak', 'assets/polusi4.jpg'),
            ],
          ),
        ),
        SizedBox(height: 8),
        // Tombol "Lainnya"
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ArtikelPage()),
            );
          },
          child: Text(
            'Lihat lainnya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(String title, String imagePath) {
    return Container(
      width: 240,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.5),
              Colors.transparent,
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            title,
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildReportSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8EFEB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.campaign_rounded,
                    color: Color(0xFF49A078),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Laporkan aktivitas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF18312B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Laporkan kegiatan yang berpotensi mencemari udara di sekitarmu.',
                style: TextStyle(
                  color: Color(0xFF6E7F79),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => ReportPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text(
                    'Buat laporan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
