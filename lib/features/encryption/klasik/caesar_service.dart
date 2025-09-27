class CaesarService {
  /// Enkripsi menggunakan Caesar Cipher
  static String encrypt(String plaintext, int shift) {
    if (plaintext.isEmpty) return plaintext;

    // Normalisasi shift agar dalam rentang 0-25
    shift = shift % 26;
    if (shift < 0) shift += 26;

    String result = '';

    for (int i = 0; i < plaintext.length; i++) {
      String char = plaintext[i];

      if (char.toLowerCase().codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
          char.toLowerCase().codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
        // Karakter adalah huruf
        bool isUpperCase =
            char.codeUnitAt(0) >= 'A'.codeUnitAt(0) &&
            char.codeUnitAt(0) <= 'Z'.codeUnitAt(0);

        // Konversi ke lowercase untuk proses
        int charCode = char.toLowerCase().codeUnitAt(0);

        // Geser karakter
        int shiftedCode =
            ((charCode - 'a'.codeUnitAt(0) + shift) % 26) + 'a'.codeUnitAt(0);

        // Kembalikan ke uppercase jika diperlukan
        String shiftedChar = String.fromCharCode(shiftedCode);
        if (isUpperCase) {
          shiftedChar = shiftedChar.toUpperCase();
        }

        result += shiftedChar;
      } else {
        // Karakter bukan huruf, tambahkan tanpa perubahan
        result += char;
      }
    }

    return result;
  }

  /// Dekripsi menggunakan Caesar Cipher
  static String decrypt(String ciphertext, int shift) {
    // Dekripsi adalah enkripsi dengan shift negatif
    return encrypt(ciphertext, -shift);
  }

  /// Brute force untuk mencari semua kemungkinan shift
  static Map<int, String> bruteForce(String ciphertext) {
    Map<int, String> results = {};

    for (int shift = 0; shift < 26; shift++) {
      results[shift] = decrypt(ciphertext, shift);
    }

    return results;
  }

  /// Analisis frekuensi huruf untuk membantu dekripsi
  static Map<String, int> frequencyAnalysis(String text) {
    Map<String, int> frequency = {};

    for (int i = 0; i < text.length; i++) {
      String char = text[i].toLowerCase();
      if (char.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
          char.codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
        frequency[char] = (frequency[char] ?? 0) + 1;
      }
    }

    return frequency;
  }

  /// Validasi input untuk Caesar Cipher
  static bool isValidInput(String text, int shift) {
    return text.isNotEmpty && shift >= -25 && shift <= 25;
  }

  /// Hitung persentase huruf dalam teks
  static double calculateLetterPercentage(String text) {
    if (text.isEmpty) return 0.0;

    int letterCount = 0;
    for (int i = 0; i < text.length; i++) {
      String char = text[i].toLowerCase();
      if (char.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
          char.codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
        letterCount++;
      }
    }

    return (letterCount / text.length) * 100;
  }

  /// Visualisasi pergeseran alphabet
  static String visualizeShift(int shift) {
    const String alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    shift = shift % 26;
    if (shift < 0) shift += 26;

    String shiftedAlphabet = '';
    for (int i = 0; i < 26; i++) {
      int newIndex = (i + shift) % 26;
      shiftedAlphabet += alphabet[newIndex];
    }

    return 'Original:  $alphabet\nShifted:   $shiftedAlphabet\nShift: $shift';
  }
}
