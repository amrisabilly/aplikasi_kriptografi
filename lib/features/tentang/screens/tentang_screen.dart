import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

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
                    Icon(Icons.info_rounded, color: Colors.white, size: 30),
                    SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tentang Aplikasi",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "CryptoGuard Information",
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // App Info Section
                      _buildInfoSection(
                        title: "Deskripsi Aplikasi",
                        icon: Icons.security_rounded,
                        colors: [
                          const Color.fromARGB(255, 86, 203, 207),
                          const Color.fromARGB(255, 41, 91, 141),
                        ],
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "CryptoGuard adalah aplikasi yang digunakan untuk melakukan enkripsi dan dekripsi data menggunakan berbagai algoritma kriptografi klasik dan modern.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              "Fitur Utama:",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildFeatureItem("Algoritma kriptografi klasik"),
                            _buildFeatureItem("Algoritma modern"),
                            _buildFeatureItem(
                              "Super enkripsi gabungan 4 algoritma",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Algoritma Section
                      _buildInfoSection(
                        title: "Algoritma Kriptografi",
                        icon: Icons.code_rounded,
                        colors: [
                          const Color(0xFF8A2BE2),
                          const Color(0xFF4B0082),
                        ],
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildAlgorithmCategory("Kriptografi Klasik", [
                              "Caesar Cipher",
                              "Vigenere Cipher",
                            ]),
                            const SizedBox(height: 15),
                            _buildAlgorithmCategory("Kriptografi Modern", [
                              "AES (Advanced Encryption Standard)",
                              "RSA (Rivest-Shamir-Adleman)",
                            ]),
                            const SizedBox(height: 15),
                            _buildAlgorithmCategory("Super Enkripsi", [
                              "Gabungan keempat algoritma",
                              "Keamanan berlapis",
                            ]),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Mata Kuliah Section
                      _buildInfoSection(
                        title: "Informasi Akademik",
                        icon: Icons.school_rounded,
                        colors: [
                          const Color(0xFF00FF7F),
                          const Color.fromARGB(255, 37, 100, 101),
                        ],
                        content: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                SizedBox(width: 30),
                                Text(
                                  "Mata Kuliah: Kriptografi",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                SizedBox(width: 30),
                                Text(
                                  "Program Studi: Sistem Informasi",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                SizedBox(width: 30),
                                Text(
                                  "UPN Veteran Yogyakarta",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Version & Contact Section
                      _buildInfoSection(
                        title: "Informasi Aplikasi",
                        icon: Icons.info_outline_rounded,
                        colors: [
                          const Color(0xFFFF6347),
                          const Color(0xFFFF4500),
                        ],
                        content: Column(
                          children: [
                            _buildInfoRow(Icons.verified, "Versi", "1.0.0"),
                            const SizedBox(height: 10),
                            _buildInfoRow(
                              Icons.calendar_today,
                              "Dibuat",
                              "2025",
                            ),
                            const SizedBox(height: 10),
                            _buildInfoRow(
                              Icons.flutter_dash,
                              "Framework",
                              "Flutter",
                            ),
                            const SizedBox(height: 10),
                            _buildInfoRow(Icons.android, "Platform", "Android"),
                            const SizedBox(height: 15),

                            // Contact Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _showContact(context),
                                icon: const Icon(
                                  Icons.contact_mail,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  "Kontak Developer",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF6347),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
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

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<Color> colors,
    required Widget content,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(colors: colors),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          content,
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF00FF7F), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              feature,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlgorithmCategory(String category, List<String> algorithms) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        ...algorithms
            .map(
              (algorithm) => Padding(
                padding: const EdgeInsets.only(left: 15, bottom: 5),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_right,
                      color: Color(0xFF8A2BE2),
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      algorithm,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFF6347), size: 18),
        const SizedBox(width: 10),
        Text(
          "$label: ",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
      ],
    );
  }

  void _showContact(BuildContext context) {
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
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
              border: Border.all(color: const Color(0xFF00D4AA), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.contact_mail,
                  size: 50,
                  color: Color(0xFF00D4AA),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Kontak Developer",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                _buildContactItem(
                  Icons.email,
                  "Email",
                  "sabillyamri@gmail.com",
                  isClickable: false, // Ubah menjadi false
                ),
                _buildContactItem(
                  Icons.phone,
                  "Phone",
                  "+62 812 3456 7890",
                  isClickable: false, // Ubah menjadi false
                ),
                _buildContactItem(
                  Icons.web,
                  "Website",
                  "https://www.amrisabilly.me/",
                  isClickable: true, // Tetap true untuk website
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D4AA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildContactItem(
    IconData icon,
    String label,
    String value, {
    bool isClickable = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: isClickable ? () => _launchUrl(value) : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration:
              isClickable
                  ? BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF00D4AA).withOpacity(0.5),
                      width: 1.5,
                    ),
                    color: const Color(0xFF00D4AA).withOpacity(0.1),
                  )
                  : BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.withOpacity(0.1),
                  ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isClickable ? const Color(0xFF00D4AA) : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                "$label: ",
                style: TextStyle(
                  color: isClickable ? Colors.white : Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color:
                        isClickable ? const Color(0xFF00F5FF) : Colors.white70,
                    fontSize: 14,
                    decoration: isClickable ? TextDecoration.underline : null,
                  ),
                ),
              ),
              if (isClickable)
                const Icon(
                  Icons.open_in_new,
                  color: Color(0xFF00F5FF),
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Tambahkan method untuk launch URL
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }
}
