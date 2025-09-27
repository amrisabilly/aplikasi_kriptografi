class RailFenceService {
  /// Enkripsi menggunakan Rail Fence Cipher
  static String encrypt(String plaintext, int rails) {
    if (rails <= 1) throw ArgumentError('Rails harus lebih dari 1');
    if (plaintext.isEmpty) return plaintext;

    // Buat array untuk menyimpan karakter di setiap rail
    List<List<String>> fence = List.generate(rails, (index) => <String>[]);

    // Variabel untuk mengontrol arah (naik/turun)
    bool goingDown = true;
    int currentRail = 0;

    // Distribusikan karakter ke rail sesuai pola zigzag
    for (int i = 0; i < plaintext.length; i++) {
      fence[currentRail].add(plaintext[i]);

      // Ubah arah jika mencapai rail teratas atau terbawah
      if (currentRail == 0) {
        goingDown = true;
      } else if (currentRail == rails - 1) {
        goingDown = false;
      }

      // Pindah ke rail berikutnya
      if (goingDown) {
        currentRail++;
      } else {
        currentRail--;
      }
    }

    // Gabungkan semua karakter dari setiap rail
    String ciphertext = '';
    for (int i = 0; i < rails; i++) {
      ciphertext += fence[i].join('');
    }

    return ciphertext;
  }

  /// Dekripsi menggunakan Rail Fence Cipher
  static String decrypt(String ciphertext, int rails) {
    if (rails <= 1) throw ArgumentError('Rails harus lebih dari 1');
    if (ciphertext.isEmpty) return ciphertext;

    // Buat array untuk menyimpan posisi karakter
    List<List<String?>> fence = List.generate(
      rails,
      (index) => List.filled(ciphertext.length, null),
    );

    // Tentukan posisi karakter dengan pola zigzag
    bool goingDown = true;
    int currentRail = 0;

    for (int i = 0; i < ciphertext.length; i++) {
      fence[currentRail][i] = '*'; // Tandai posisi yang akan diisi

      if (currentRail == 0) {
        goingDown = true;
      } else if (currentRail == rails - 1) {
        goingDown = false;
      }

      if (goingDown) {
        currentRail++;
      } else {
        currentRail--;
      }
    }

    // Isi karakter dari ciphertext ke posisi yang sudah ditandai
    int index = 0;
    for (int i = 0; i < rails; i++) {
      for (int j = 0; j < ciphertext.length; j++) {
        if (fence[i][j] == '*' && index < ciphertext.length) {
          fence[i][j] = ciphertext[index];
          index++;
        }
      }
    }

    // Baca karakter sesuai pola zigzag untuk mendapatkan plaintext
    String plaintext = '';
    goingDown = true;
    currentRail = 0;

    for (int i = 0; i < ciphertext.length; i++) {
      plaintext += fence[currentRail][i] ?? '';

      if (currentRail == 0) {
        goingDown = true;
      } else if (currentRail == rails - 1) {
        goingDown = false;
      }

      if (goingDown) {
        currentRail++;
      } else {
        currentRail--;
      }
    }

    return plaintext;
  }

  /// Visualisasi pola Rail Fence untuk debugging
  static String visualize(String text, int rails) {
    if (rails <= 1) return text;
    if (text.isEmpty) return text;

    // Buat grid untuk visualisasi
    List<List<String>> grid = List.generate(
      rails,
      (index) => List.filled(text.length, ' '),
    );

    bool goingDown = true;
    int currentRail = 0;

    // Isi grid dengan karakter
    for (int i = 0; i < text.length; i++) {
      grid[currentRail][i] = text[i];

      if (currentRail == 0) {
        goingDown = true;
      } else if (currentRail == rails - 1) {
        goingDown = false;
      }

      if (goingDown) {
        currentRail++;
      } else {
        currentRail--;
      }
    }

    // Buat string visualisasi
    String visualization = '';
    for (int i = 0; i < rails; i++) {
      visualization += 'Rail ${i + 1}: ${grid[i].join('')}\n';
    }

    return visualization;
  }

  /// Validasi input untuk Rail Fence
  static bool isValidInput(String text, int rails) {
    return text.isNotEmpty && rails > 1 && rails <= text.length;
  }

  /// Hitung jumlah karakter per rail
  static List<int> calculateRailLengths(int textLength, int rails) {
    List<int> railLengths = List.filled(rails, 0);
    
    if (textLength == 0 || rails <= 1) return railLengths;

    bool goingDown = true;
    int currentRail = 0;

    for (int i = 0; i < textLength; i++) {
      railLengths[currentRail]++;

      if (currentRail == 0) {
        goingDown = true;
      } else if (currentRail == rails - 1) {
        goingDown = false;
      }

      if (goingDown) {
        currentRail++;
      } else {
        currentRail--;
      }
    }

    return railLengths;
  }
}