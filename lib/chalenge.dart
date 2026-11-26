import 'package:flutter/material.dart';

import 'penukaranPoin.dart';

class ChallengeApp extends StatelessWidget {
  const ChallengeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChallengeScreen();
  }
}

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final List<Challenge> challenges = [
    const Challenge(
      'Membuka aplikasi setiap hari',
      5,
      true,
      Color(0xFFF8B4C5),
      Icons.calendar_today_rounded,
    ),
    const Challenge(
      'Melakukan kegiatan ramah lingkungan',
      10,
      true,
      Color(0xFFD8C3F5),
      Icons.eco_rounded,
    ),
    const Challenge(
      'Membuka halaman statistik',
      17,
      true,
      Color(0xFFB8D8F7),
      Icons.bar_chart_rounded,
    ),
    const Challenge(
      'Membaca minimal 3 artikel edukasi',
      30,
      false,
      Color(0xFFFFE3A3),
      Icons.menu_book_rounded,
    ),
    const Challenge(
      'Melakukan penukaran poin',
      35,
      false,
      Color(0xFFFFC79C),
      Icons.redeem_rounded,
    ),
  ];

  final int currentPoints = 147;

  void showChallengeDetails(Challenge challenge) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE5E1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Detail misi',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAF8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    challenge.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: Color(0xFF18312B),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _detailChip(
                      Icons.stars_rounded,
                      '${challenge.points} poin',
                      const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    _detailChip(
                      Icons.schedule_rounded,
                      '05.00 - 23.59',
                      const Color(0xFF49A078),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.upload_rounded),
                    label: const Text(
                      'Upload Bukti',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  void goToPoinPage() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PenukaranPoinPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed =
        challenges.where((challenge) => challenge.isCompleted).length;
    final progress = challenges.isEmpty ? 0.0 : completed / challenges.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text(
          'Challenge',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: [
                  Container(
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
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Poin kamu',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '147',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                foregroundColor: const Color(0xFF2F7D62),
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                              onPressed: goToPoinPage,
                              child: const Text(
                                'Tukar Poin',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progress hari ini',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$completed dari ${challenges.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Misi Hari Ini',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF18312B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final challenge = challenges[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => showChallengeDetails(challenge),
                        child: Ink(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE8EFEB),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: challenge.color,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  challenge.icon,
                                  color: const Color(0xFF18312B),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      challenge.description,
                                      style: const TextStyle(
                                        height: 1.25,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF18312B),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${challenge.points} poin',
                                      style: const TextStyle(
                                        color: Color(0xFF6E7F79),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                challenge.isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: challenge.isCompleted
                                    ? const Color(0xFF49A078)
                                    : const Color(0xFFA4B0AC),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
                childCount: challenges.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Challenge {
  final String description;
  final int points;
  final bool isCompleted;
  final Color color;
  final IconData icon;

  const Challenge(
    this.description,
    this.points,
    this.isCompleted,
    this.color,
    this.icon,
  );
}
