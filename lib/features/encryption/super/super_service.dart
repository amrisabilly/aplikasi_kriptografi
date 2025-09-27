import '../klasik/caesar_service.dart';
import '../klasik/rail_fence_service.dart';
import '../modern/stream_service.dart';
import '../modern/block_service.dart';
import 'dart:math' as math;

class SuperService {
  /// Super Enkripsi: Caesar → Rail Fence → Stream → Block
  static String encrypt(
    String plaintext, {
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    if (plaintext.isEmpty) return plaintext;

    String result = plaintext;

    try {
      // Step 1: Caesar Cipher
      result = CaesarService.encrypt(result, caesarShift);

      // Step 2: Rail Fence Cipher
      result = RailFenceService.encrypt(result, railFenceRails);

      // Step 3: Stream Cipher
      result = StreamService.encrypt(result, streamKey);

      // Step 4: Block Cipher
      result = BlockService.encrypt(result, blockKey);

      return result;
    } catch (e) {
      throw ArgumentError('Super encryption failed: ${e.toString()}');
    }
  }

  /// Super Dekripsi: Block → Stream → Rail Fence → Caesar (reverse order)
  static String decrypt(
    String ciphertext, {
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    if (ciphertext.isEmpty) return ciphertext;

    String result = ciphertext;

    try {
      // Step 1: Block Cipher (reverse)
      result = BlockService.decrypt(result, blockKey);

      // Step 2: Stream Cipher (reverse)
      result = StreamService.decrypt(result, streamKey);

      // Step 3: Rail Fence Cipher (reverse)
      result = RailFenceService.decrypt(result, railFenceRails);

      // Step 4: Caesar Cipher (reverse)
      result = CaesarService.decrypt(result, caesarShift);

      return result;
    } catch (e) {
      throw ArgumentError('Super decryption failed: ${e.toString()}');
    }
  }

  /// Validasi semua parameter input
  static bool isValidInput({
    required String text,
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    return text.isNotEmpty &&
        caesarShift > 0 &&
        caesarShift < 26 &&
        railFenceRails >= 3 &&
        railFenceRails <= 10 &&
        streamKey.isNotEmpty &&
        streamKey.length >= 8 &&
        blockKey.isNotEmpty &&
        blockKey.length >= 8;
  }

  /// Generate parameter random untuk Super Enkripsi
  static Map<String, dynamic> generateRandomParameters() {
    final random = math.Random();
    return {
      'caesarShift': random.nextInt(25) + 1, // 1-25
      'railFenceRails': random.nextInt(8) + 3, // 3-10
      'streamKey': _generateRandomKey(16),
      'blockKey': _generateRandomKey(8),
    };
  }

  /// Generate random key internal
  static String _generateRandomKey(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*()_+-=[]{}|;:,.<>?';
    final random = math.Random();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  /// Visualisasi proses enkripsi step by step
  static Map<String, String> visualizeEncryption(
    String plaintext, {
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    Map<String, String> steps = {};
    String current = plaintext;

    steps['0_original'] = current;

    try {
      // Step 1: Caesar
      current = CaesarService.encrypt(current, caesarShift);
      steps['1_caesar'] = current;

      // Step 2: Rail Fence
      current = RailFenceService.encrypt(current, railFenceRails);
      steps['2_railfence'] = current;

      // Step 3: Stream
      current = StreamService.encrypt(current, streamKey);
      steps['3_stream'] = current;

      // Step 4: Block
      current = BlockService.encrypt(current, blockKey);
      steps['4_block'] = current;
    } catch (e) {
      steps['error'] = 'Error in visualization: ${e.toString()}';
    }

    return steps;
  }

  /// Visualisasi proses dekripsi step by step
  static Map<String, String> visualizeDecryption(
    String ciphertext, {
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    Map<String, String> steps = {};
    String current = ciphertext;

    steps['0_encrypted'] = current;

    try {
      // Step 1: Block (reverse)
      current = BlockService.decrypt(current, blockKey);
      steps['1_unblock'] = current;

      // Step 2: Stream (reverse)
      current = StreamService.decrypt(current, streamKey);
      steps['2_unstream'] = current;

      // Step 3: Rail Fence (reverse)
      current = RailFenceService.decrypt(current, railFenceRails);
      steps['3_unrailfence'] = current;

      // Step 4: Caesar (reverse)
      current = CaesarService.decrypt(current, caesarShift);
      steps['4_uncaesar'] = current;
    } catch (e) {
      steps['error'] = 'Error in visualization: ${e.toString()}';
    }

    return steps;
  }

  /// Informasi tentang Super Enkripsi
  static Map<String, dynamic> getAlgorithmInfo() {
    return {
      'name': 'Super Encryption',
      'description': 'Kombinasi 4 algoritma enkripsi untuk keamanan maksimal',
      'algorithms': [
        {
          'step': 1,
          'name': 'Caesar Cipher',
          'type': 'Klasik',
          'function': 'Substitusi',
        },
        {
          'step': 2,
          'name': 'Rail Fence',
          'type': 'Klasik',
          'function': 'Transposisi',
        },
        {
          'step': 3,
          'name': 'Stream Cipher',
          'type': 'Modern',
          'function': 'XOR Keystream',
        },
        {
          'step': 4,
          'name': 'Block Cipher',
          'type': 'Modern',
          'function': 'Feistel Network',
        },
      ],
      'security': 'Sangat Tinggi',
      'complexity': 'O(n) per algoritma',
      'keySpace': 'Kombinatorial (26 × rails × 2^128 × 2^64)',
    };
  }

  /// Estimasi tingkat keamanan - DIPERBAIKI untuk menghindari overflow
  static Map<String, dynamic> calculateSecurity({
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    try {
      // Gunakan perhitungan yang lebih aman untuk menghindari overflow
      double caesarBits = math.log(26) / math.log(2);
      double railFenceBits = math.log(railFenceRails) / math.log(2);

      // Batasi panjang key untuk menghindari overflow
      int streamKeyLength = math.min(streamKey.length, 32); // Max 32 karakter
      int blockKeyLength = math.min(blockKey.length, 32); // Max 32 karakter

      double streamBits = streamKeyLength * 6.6; // ~6.6 bits per karakter
      double blockBits = blockKeyLength * 6.6;

      // Total security bits
      double totalBits = caesarBits + railFenceBits + streamBits + blockBits;

      return {
        'caesarKeySpace': 26,
        'railFenceKeySpace': railFenceRails,
        'streamKeyBits': streamBits.round(),
        'blockKeyBits': blockBits.round(),
        'totalSecurityBits': totalBits.round(),
        'securityLevel': _getSecurityLevel(totalBits.round()),
      };
    } catch (e) {
      // Fallback jika terjadi error
      return {
        'caesarKeySpace': 26,
        'railFenceKeySpace': railFenceRails,
        'streamKeyBits': streamKey.length * 6,
        'blockKeyBits': blockKey.length * 6,
        'totalSecurityBits': 128, // Default security level
        'securityLevel': 'Tinggi (Banking Grade)',
      };
    }
  }

  static String _getSecurityLevel(int bits) {
    if (bits >= 256) return 'Sangat Tinggi (Military Grade)';
    if (bits >= 128) return 'Tinggi (Banking Grade)';
    if (bits >= 80) return 'Sedang';
    if (bits >= 40) return 'Rendah';
    return 'Sangat Rendah';
  }

  /// Test enkripsi dan dekripsi untuk memastikan konsistensi
  static bool testConsistency(
    String plaintext, {
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    try {
      String encrypted = encrypt(
        plaintext,
        caesarShift: caesarShift,
        railFenceRails: railFenceRails,
        streamKey: streamKey,
        blockKey: blockKey,
      );

      String decrypted = decrypt(
        encrypted,
        caesarShift: caesarShift,
        railFenceRails: railFenceRails,
        streamKey: streamKey,
        blockKey: blockKey,
      );

      return plaintext == decrypted;
    } catch (e) {
      return false;
    }
  }

  /// Helper method untuk mendapatkan detail setiap step
  static List<Map<String, String>> getStepDetails() {
    return [
      {
        'step': '1',
        'name': 'Caesar Cipher',
        'description': 'Substitusi karakter dengan pergeseran alfabetis',
        'type': 'Klasik',
      },
      {
        'step': '2',
        'name': 'Rail Fence Cipher',
        'description': 'Transposisi karakter dalam pola zigzag',
        'type': 'Klasik',
      },
      {
        'step': '3',
        'name': 'Stream Cipher',
        'description': 'XOR dengan keystream menggunakan LFSR',
        'type': 'Modern',
      },
      {
        'step': '4',
        'name': 'Block Cipher',
        'description': 'Enkripsi blok menggunakan Feistel Network',
        'type': 'Modern',
      },
    ];
  }

  /// Validasi parameter individual
  static Map<String, bool> validateParameters({
    required int caesarShift,
    required int railFenceRails,
    required String streamKey,
    required String blockKey,
  }) {
    return {
      'caesarValid': caesarShift > 0 && caesarShift < 26,
      'railFenceValid': railFenceRails >= 3 && railFenceRails <= 10,
      'streamKeyValid': streamKey.isNotEmpty && streamKey.length >= 8,
      'blockKeyValid': blockKey.isNotEmpty && blockKey.length >= 8,
    };
  }

  /// Generate contoh parameter yang valid
  static Map<String, dynamic> getExampleParameters() {
    return {
      'caesarShift': 7,
      'railFenceRails': 4,
      'streamKey': 'SecretKey123!@#',
      'blockKey': 'BlockKey',
    };
  }
}
