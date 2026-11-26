import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  bool _isLoading = true;
  List<String> dates = []; // Untuk menyimpan tanggal
  List<double> coValues = []; // Nilai karbon monoksida per hari
  List<double> pm25Values = []; // Nilai PM2.5 per hari
  List<double> so2Values = []; // Nilai SO2 per hari
  List<double> no2Values = []; // Nilai NO2 per hari

  @override
  void initState() {
    super.initState();
    _getAirQualityData(); // Memanggil fungsi untuk mengambil data kualitas udara
  }

  // Fungsi untuk mendapatkan data kualitas udara dari Realtime Database
  void _getAirQualityData() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      String userId = user.uid;

      DatabaseReference databaseReference =
          FirebaseDatabase.instance.ref().child('air_quality').child(userId);

      databaseReference.once().then((DatabaseEvent snapshot) {
        if (!mounted) return;
        if (snapshot.snapshot.exists) {
          final data = snapshot.snapshot.value as Map<dynamic, dynamic>;

          // Menyimpan data ke dalam list
          Map<String, List<Map<String, dynamic>>> groupedData = {};

          data.forEach((key, entry) {
            String date = entry['date'];
            double co = entry['co']?.toDouble() ?? 0.0;
            double pm25 = entry['pm25']?.toDouble() ?? 0.0;
            double so2 = entry['so2']?.toDouble() ?? 0.0;
            double no2 = entry['no2']?.toDouble() ?? 0.0;

            // Mengelompokkan data berdasarkan tanggal
            if (groupedData.containsKey(date)) {
              groupedData[date]!.add({
                'co': co,
                'pm25': pm25,
                'so2': so2,
                'no2': no2,
              });
            } else {
              groupedData[date] = [
                {
                  'co': co,
                  'pm25': pm25,
                  'so2': so2,
                  'no2': no2,
                }
              ];
            }
          });

          // Hitung rata-rata per tanggal
          groupedData.forEach((date, entries) {
            double totalCO = 0;
            double totalPM25 = 0;
            double totalSO2 = 0;
            double totalNO2 = 0;

            entries.forEach((value) {
              totalCO += value['co'];
              totalPM25 += value['pm25'];
              totalSO2 += value['so2'];
              totalNO2 += value['no2'];
            });

            dates.add(date);
            coValues.add(totalCO / entries.length);
            pm25Values.add(totalPM25 / entries.length);
            so2Values.add(totalSO2 / entries.length);
            no2Values.add(totalNO2 / entries.length);
          });

          // Mengurutkan data berdasarkan tanggal
          _sortAndAlignData();
          setState(() => _isLoading = false);
        } else {
          setState(() => _isLoading = false);
        }
      }).catchError((error) {
        if (mounted) setState(() => _isLoading = false);
      });
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _sortAndAlignData() {
    // Mengurutkan berdasarkan tanggal
    var combinedData = List.generate(
        dates.length,
        (index) => {
              'date': dates[index],
              'co': coValues[index],
              'pm25': pm25Values[index],
              'so2': so2Values[index],
              'no2': no2Values[index],
            });

    combinedData.sort((a, b) {
      final dateA = a['date'] as String? ?? '';
      final dateB = b['date'] as String? ?? '';
      return dateA.compareTo(dateB);
    });

    // Clear the original lists
    dates.clear();
    coValues.clear();
    pm25Values.clear();
    so2Values.clear();
    no2Values.clear();

    // Masukkan kembali data yang terurut ke dalam lists yang sesuai
    for (var entry in combinedData) {
      dates.add(entry['date'] as String);
      coValues.add((entry['co'] as num).toDouble());
      pm25Values.add((entry['pm25'] as num).toDouble());
      so2Values.add((entry['so2'] as num).toDouble());
      no2Values.add((entry['no2'] as num).toDouble());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text(
          'Statistik',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _getAirQualityData(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _buildSummaryCard(),
                  const SizedBox(height: 16),
                  _buildChartCard(
                    'Karbon Monoksida',
                    'CO',
                    const Color(0xFF5B8FF9),
                    dates,
                    coValues,
                  ),
                  const SizedBox(height: 12),
                  _buildChartCard(
                    'Particulate Matter',
                    'PM2.5',
                    const Color(0xFF49A078),
                    dates,
                    pm25Values,
                  ),
                  const SizedBox(height: 12),
                  _buildChartCard(
                    'Sulfur Dioksida',
                    'SO2',
                    const Color(0xFFF59E0B),
                    dates,
                    so2Values,
                  ),
                  const SizedBox(height: 12),
                  _buildChartCard(
                    'Nitrogen Dioksida',
                    'NO2',
                    const Color(0xFF06A6B7),
                    dates,
                    no2Values,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard() {
    final latestIndex = dates.isEmpty ? null : dates.length - 1;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF49A078), Color(0xFF2F7D62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.monitor_heart_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan terbaru',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  latestIndex == null
                      ? 'Belum ada data'
                      : '${dates.length} hari tercatat',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, String unit, Color color,
      List<String> chartDates, List<double> data) {
    final isEmpty = chartDates.isEmpty || data.isEmpty;
    final latest = isEmpty ? null : data.last;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EFEB)),
      ),
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF18312B),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    latest == null
                        ? unit
                        : '${latest.toStringAsFixed(1)} $unit',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data untuk ditampilkan',
                        style: TextStyle(color: Color(0xFF91A09A)),
                      ),
                    )
                  : SfCartesianChart(
                      margin: EdgeInsets.zero,
                      plotAreaBorderWidth: 0,
                      primaryXAxis: const CategoryAxis(
                        majorGridLines: MajorGridLines(width: 0),
                        labelStyle: TextStyle(
                          color: Color(0xFF91A09A),
                          fontSize: 10,
                        ),
                      ),
                      primaryYAxis: const NumericAxis(
                        majorGridLines: MajorGridLines(
                          width: 1,
                          color: Color(0xFFEFF3F1),
                        ),
                        axisLine: AxisLine(width: 0),
                        labelStyle: TextStyle(
                          color: Color(0xFF91A09A),
                          fontSize: 10,
                        ),
                      ),
                      series: <CartesianSeries>[
                        SplineSeries<double, String>(
                          dataSource: data,
                          xValueMapper: (value, index) => chartDates[index],
                          yValueMapper: (value, _) => value,
                          color: color,
                          width: 3,
                          markerSettings: const MarkerSettings(
                            isVisible: true,
                            height: 6,
                            width: 6,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
