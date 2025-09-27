import 'package:flutter/material.dart';

class KelompokPage extends StatelessWidget {
  const KelompokPage({super.key});

  final List<Map<String, dynamic>> _anggotaKelompok = const [
    {
      'nama': 'Fikriansyah T N',
      'nim': '124230131',
      'foto': 'assets/images/fikri.jpg',
      'bio':
          'Spesialis dalam algoritma enkripsi simetris dan implementasi Caesar Cipher untuk keamanan data.',
      'role': 'Team Leader',
      'skill': 'Cryptography Algorithm',
    },
    {
      'nama': 'Amri Sabilly',
      'nim': '124230147',
      'foto': 'assets/images/billy.jpg',
      'bio':
          'Ahli dalam pengembangan UI/UX dan implementasi sistem keamanan berbasis mobile application.',
      'role': 'UI/UX Designer',
      'skill': 'Flutter Development',
    },
    {
      'nama': 'Luh Putu Rachel N',
      'nim': '124230170',
      'foto': 'assets/images/billy.jpg',
      'bio':
          'Backend developer yang fokus pada implementasi algoritma hash dan sistem autentikasi yang aman.',
      'role': 'Backend Developer',
      'skill': 'Security Systems',
    },
    {
      'nama': 'Jihan Naura Z',
      'nim': '124230171',
      'foto': 'assets/images/billy.jpg',
      'bio':
          'Quality assurance dan dokumentasi teknis, memastikan implementasi kriptografi berjalan optimal.',
      'role': 'QA & Documentation',
      'skill': 'Testing & Analysis',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A0A0A),
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
            Color(0xFF0F3460),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(
            top: 30,
            left: 20,
            right: 20,
            bottom: 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00D4AA), Color(0xFF00A8CC)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00D4AA).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.group_rounded, color: Colors.white, size: 30),
                    SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tim CryptoGuard",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "4 Anggota Kelompok",
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Anggota Kelompok",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Mata Kuliah Kriptografi",
                style: TextStyle(fontSize: 16, color: Color(0xFF00F5FF)),
              ),

              const SizedBox(height: 20),

              // List Anggota
              Expanded(
                child: ListView.builder(
                  itemCount: _anggotaKelompok.length,
                  itemBuilder: (context, index) {
                    final anggota = _anggotaKelompok[index];
                    return _buildMemberCard(
                      anggota,
                      index,
                      context,
                    ); // Pass context
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(
    Map<String, dynamic> anggota,
    int index,
    BuildContext context,
  ) {
    final List<List<Color>> cardColors = [
      [const Color(0xFF00F5FF), const Color(0xFF0080FF)], // Cyan
      [const Color(0xFF8A2BE2), const Color(0xFF4B0082)], // Purple
      [const Color(0xFF00FF7F), const Color(0xFF00CED1)], // Green
      [const Color(0xFFFF6347), const Color(0xFFFF4500)], // Orange
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: cardColors[index % cardColors.length]),
        boxShadow: [
          BoxShadow(
            color: cardColors[index % cardColors.length][0].withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showMemberDetail(context, anggota),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                // Foto Profile
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage(
                      anggota['foto'],
                    ), // Gunakan foto dari assets
                    onBackgroundImageError: (exception, stackTrace) {
                      // Jika foto tidak ditemukan, akan menampilkan fallback
                    },
                    child:
                        anggota['foto'] == null || anggota['foto'].isEmpty
                            ? CircleAvatar(
                              radius: 32,
                              backgroundColor:
                                  cardColors[index % cardColors.length][1],
                              child: Text(
                                anggota['nama']
                                    .toString()
                                    .split(' ')
                                    .map((e) => e[0])
                                    .take(2)
                                    .join(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            )
                            : null, // Jika ada foto, child akan null
                  ),
                ),

                const SizedBox(width: 20),

                // Info Anggota
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        anggota['nama'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'NIM: ${anggota['nim']}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          anggota['role'],
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow Icon
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMemberDetail(BuildContext context, Map<String, dynamic> anggota) {
    // Definisikan cardColors di dalam method ini
    final List<List<Color>> cardColors = [
      [const Color(0xFF00F5FF), const Color(0xFF0080FF)], // Cyan
      [const Color(0xFF8A2BE2), const Color(0xFF4B0082)], // Purple
      [const Color(0xFF00FF7F), const Color(0xFF00CED1)], // Green
      [const Color(0xFFFF6347), const Color(0xFFFF4500)], // Orange
    ];

    // Cari index anggota untuk menentukan warna
    int index = _anggotaKelompok.indexOf(anggota);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
              border: Border.all(color: const Color(0xFF00D4AA), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D4AA).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Profile Photo
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00D4AA), Color(0xFF00A8CC)],
                    ),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00D4AA).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: Colors.transparent,
                    backgroundImage: AssetImage(anggota['foto']),
                    onBackgroundImageError: (exception, stackTrace) {
                      // Jika foto tidak ditemukan, akan menampilkan fallback
                    },
                    child:
                        anggota['foto'] == null || anggota['foto'].isEmpty
                            ? Text(
                              anggota['nama']
                                  .toString()
                                  .split(' ')
                                  .map((e) => e[0])
                                  .take(2)
                                  .join(),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            )
                            : null, // Jika ada foto, child akan null
                  ),
                ),

                const SizedBox(height: 20),

                // Name
                Text(
                  anggota['nama'],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // NIM
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4AA).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00D4AA)),
                  ),
                  child: Text(
                    'NIM: ${anggota['nim']}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF00D4AA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Role & Skill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00F5FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFF00F5FF)),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.work_rounded,
                              color: Color(0xFF00F5FF),
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              anggota['role'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF00F5FF),
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6347).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFFF6347)),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFF6347),
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              anggota['skill'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFF6347),
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Bio Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF00D4AA).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.person_rounded,
                            color: Color(0xFF00D4AA),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Tentang Anggota",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00D4AA),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        anggota['bio'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    label: const Text(
                      'Tutup',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D4AA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                      shadowColor: const Color(0xFF00D4AA).withOpacity(0.4),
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
}
