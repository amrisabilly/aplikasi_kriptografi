import 'dart:convert';
import 'dart:math';

class BlockService {
  static const int _blockSize = 8; // 8 bytes = 64 bits
  static const int _keySize = 8; // 8 bytes = 64 bits

  /// Enkripsi menggunakan Block Cipher sederhana
  static String encrypt(String plaintext, String key) {
    if (plaintext.isEmpty) return plaintext;
    if (key.isEmpty) throw ArgumentError('Key tidak boleh kosong');

    // Padding key ke ukuran yang tepat
    String paddedKey = _padKey(key);

    // Konversi ke bytes
    List<int> keyBytes = utf8.encode(paddedKey);
    List<int> plaintextBytes = utf8.encode(plaintext);

    // Padding plaintext ke kelipatan block size
    plaintextBytes = _padPlaintext(plaintextBytes);

    List<int> cipherBytes = [];

    // Enkripsi per blok
    for (int i = 0; i < plaintextBytes.length; i += _blockSize) {
      List<int> block = plaintextBytes.sublist(i, i + _blockSize);
      List<int> encryptedBlock = _encryptBlock(block, keyBytes);
      cipherBytes.addAll(encryptedBlock);
    }

    // Konversi ke base64 untuk representasi yang aman
    return base64.encode(cipherBytes);
  }

  /// Dekripsi menggunakan Block Cipher sederhana
  static String decrypt(String ciphertext, String key) {
    if (ciphertext.isEmpty) return ciphertext;
    if (key.isEmpty) throw ArgumentError('Key tidak boleh kosong');

    try {
      // Decode dari base64
      List<int> cipherBytes = base64.decode(ciphertext);

      // Padding key ke ukuran yang tepat
      String paddedKey = _padKey(key);
      List<int> keyBytes = utf8.encode(paddedKey);

      List<int> plaintextBytes = [];

      // Dekripsi per blok
      for (int i = 0; i < cipherBytes.length; i += _blockSize) {
        List<int> block = cipherBytes.sublist(i, i + _blockSize);
        List<int> decryptedBlock = _decryptBlock(block, keyBytes);
        plaintextBytes.addAll(decryptedBlock);
      }

      // Hapus padding
      plaintextBytes = _removePadding(plaintextBytes);

      return utf8.decode(plaintextBytes);
    } catch (e) {
      throw ArgumentError('Invalid ciphertext or key');
    }
  }

  /// Enkripsi satu blok menggunakan Feistel Network sederhana
  static List<int> _encryptBlock(List<int> block, List<int> key) {
    List<int> left = block.sublist(0, 4);
    List<int> right = block.sublist(4, 8);

    // 4 rounds Feistel Network
    for (int round = 0; round < 4; round++) {
      List<int> roundKey = _generateRoundKey(key, round);
      List<int> temp = List.from(right);
      right = _xorLists(left, _feistelFunction(right, roundKey));
      left = temp;
    }

    // Swap final
    return [...right, ...left];
  }

  /// Dekripsi satu blok (reverse dari enkripsi)
  static List<int> _decryptBlock(List<int> block, List<int> key) {
    List<int> left = block.sublist(0, 4);
    List<int> right = block.sublist(4, 8);

    // 4 rounds Feistel Network (reverse order)
    for (int round = 3; round >= 0; round--) {
      List<int> roundKey = _generateRoundKey(key, round);
      List<int> temp = List.from(right);
      right = _xorLists(left, _feistelFunction(right, roundKey));
      left = temp;
    }

    // Swap final
    return [...right, ...left];
  }

  /// Fungsi Feistel sederhana
  static List<int> _feistelFunction(List<int> data, List<int> roundKey) {
    List<int> result = List.filled(4, 0);

    for (int i = 0; i < 4; i++) {
      // S-Box substitution (sederhana)
      int sBoxValue = _sBox(data[i] ^ roundKey[i % roundKey.length]);

      // Permutation
      result[i] = sBoxValue;
    }

    return result;
  }

  /// S-Box sederhana untuk substitusi
  static int _sBox(int input) {
    const List<int> sbox = [
      0x63,
      0x7c,
      0x77,
      0x7b,
      0xf2,
      0x6b,
      0x6f,
      0xc5,
      0x30,
      0x01,
      0x67,
      0x2b,
      0xfe,
      0xd7,
      0xab,
      0x76,
      0xca,
      0x82,
      0xc9,
      0x7d,
      0xfa,
      0x59,
      0x47,
      0xf0,
      0xad,
      0xd4,
      0xa2,
      0xaf,
      0x9c,
      0xa4,
      0x72,
      0xc0,
      0xb7,
      0xfd,
      0x93,
      0x26,
      0x36,
      0x3f,
      0xf7,
      0xcc,
      0x34,
      0xa5,
      0xe5,
      0xf1,
      0x71,
      0xd8,
      0x31,
      0x15,
      0x04,
      0xc7,
      0x23,
      0xc3,
      0x18,
      0x96,
      0x05,
      0x9a,
      0x07,
      0x12,
      0x80,
      0xe2,
      0xeb,
      0x27,
      0xb2,
      0x75,
      0x09,
      0x83,
      0x2c,
      0x1a,
      0x1b,
      0x6e,
      0x5a,
      0xa0,
      0x52,
      0x3b,
      0xd6,
      0xb3,
      0x29,
      0xe3,
      0x2f,
      0x84,
      0x53,
      0xd1,
      0x00,
      0xed,
      0x20,
      0xfc,
      0xb1,
      0x5b,
      0x6a,
      0xcb,
      0xbe,
      0x39,
      0x4a,
      0x4c,
      0x58,
      0xcf,
      0xd0,
      0xef,
      0xaa,
      0xfb,
      0x43,
      0x4d,
      0x33,
      0x85,
      0x45,
      0xf9,
      0x02,
      0x7f,
      0x50,
      0x3c,
      0x9f,
      0xa8,
      0x51,
      0xa3,
      0x40,
      0x8f,
      0x92,
      0x9d,
      0x38,
      0xf5,
      0xbc,
      0xb6,
      0xda,
      0x21,
      0x10,
      0xff,
      0xf3,
      0xd2,
      0xcd,
      0x0c,
      0x13,
      0xec,
      0x5f,
      0x97,
      0x44,
      0x17,
      0xc4,
      0xa7,
      0x7e,
      0x3d,
      0x64,
      0x5d,
      0x19,
      0x73,
      0x60,
      0x81,
      0x4f,
      0xdc,
      0x22,
      0x2a,
      0x90,
      0x88,
      0x46,
      0xee,
      0xb8,
      0x14,
      0xde,
      0x5e,
      0x0b,
      0xdb,
      0xe0,
      0x32,
      0x3a,
      0x0a,
      0x49,
      0x06,
      0x24,
      0x5c,
      0xc2,
      0xd3,
      0xac,
      0x62,
      0x91,
      0x95,
      0xe4,
      0x79,
      0xe7,
      0xc8,
      0x37,
      0x6d,
      0x8d,
      0xd5,
      0x4e,
      0xa9,
      0x6c,
      0x56,
      0xf4,
      0xea,
      0x65,
      0x7a,
      0xae,
      0x08,
      0xba,
      0x78,
      0x25,
      0x2e,
      0x1c,
      0xa6,
      0xb4,
      0xc6,
      0xe8,
      0xdd,
      0x74,
      0x1f,
      0x4b,
      0xbd,
      0x8b,
      0x8a,
      0x70,
      0x3e,
      0xb5,
      0x66,
      0x48,
      0x03,
      0xf6,
      0x0e,
      0x61,
      0x35,
      0x57,
      0xb9,
      0x86,
      0xc1,
      0x1d,
      0x9e,
      0xe1,
      0xf8,
      0x98,
      0x11,
      0x69,
      0xd9,
      0x8e,
      0x94,
      0x9b,
      0x1e,
      0x87,
      0xe9,
      0xce,
      0x55,
      0x28,
      0xdf,
      0x8c,
      0xa1,
      0x89,
      0x0d,
      0xbf,
      0xe6,
      0x42,
      0x68,
      0x41,
      0x99,
      0x2d,
      0x0f,
      0xb0,
      0x54,
      0xbb,
      0x16,
    ];

    return sbox[input & 0xFF];
  }

  /// Generate round key untuk setiap round
  static List<int> _generateRoundKey(List<int> key, int round) {
    List<int> roundKey = List.from(key);

    // Rotasi key berdasarkan round
    for (int i = 0; i < round + 1; i++) {
      roundKey = _rotateLeft(roundKey);
    }

    return roundKey;
  }

  /// Rotasi left untuk key scheduling
  static List<int> _rotateLeft(List<int> data) {
    List<int> result = List.from(data);
    int temp = result[0];
    for (int i = 0; i < result.length - 1; i++) {
      result[i] = result[i + 1];
    }
    result[result.length - 1] = temp;
    return result;
  }

  /// XOR dua list
  static List<int> _xorLists(List<int> a, List<int> b) {
    List<int> result = List.filled(a.length, 0);
    for (int i = 0; i < a.length; i++) {
      result[i] = a[i] ^ b[i % b.length];
    }
    return result;
  }

  /// Padding key ke ukuran yang tepat
  static String _padKey(String key) {
    if (key.length >= _keySize) {
      return key.substring(0, _keySize);
    } else {
      return key.padRight(_keySize, '0');
    }
  }

  /// Padding plaintext ke kelipatan block size
  static List<int> _padPlaintext(List<int> data) {
    int paddingLength = _blockSize - (data.length % _blockSize);
    if (paddingLength == _blockSize) paddingLength = 0;

    List<int> result = List.from(data);
    for (int i = 0; i < paddingLength; i++) {
      result.add(paddingLength);
    }

    return result;
  }

  /// Hapus padding dari plaintext
  static List<int> _removePadding(List<int> data) {
    if (data.isEmpty) return data;

    int paddingLength = data.last;
    if (paddingLength > 0 && paddingLength <= _blockSize) {
      return data.sublist(0, data.length - paddingLength);
    }

    return data;
  }

  /// Validasi input untuk Block Cipher
  static bool isValidInput(String text, String key) {
    return text.isNotEmpty && key.isNotEmpty;
  }

  /// Generate random key untuk Block Cipher
  static String generateRandomKey([int length = _keySize]) {
    const String chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    Random random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  /// Visualisasi struktur blok
  static String visualizeBlocks(String text) {
    if (text.isEmpty) return '';

    List<int> bytes = utf8.encode(text);
    bytes = _padPlaintext(bytes);

    String visualization = '';
    for (int i = 0; i < bytes.length; i += _blockSize) {
      List<int> block = bytes.sublist(i, i + _blockSize);
      visualization += 'Block ${(i ~/ _blockSize) + 1}: ';
      visualization += block
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      visualization += '\n';
    }

    return visualization;
  }

  /// Hitung jumlah blok yang dibutuhkan
  static int calculateBlockCount(String text) {
    if (text.isEmpty) return 0;
    List<int> bytes = utf8.encode(text);
    return ((bytes.length + _blockSize - 1) ~/ _blockSize);
  }

  /// Info tentang algoritma
  static Map<String, dynamic> getAlgorithmInfo() {
    return {
      'name': 'Simple Block Cipher',
      'blockSize': _blockSize,
      'keySize': _keySize,
      'rounds': 4,
      'structure': 'Feistel Network',
      'description':
          'Implementasi sederhana block cipher dengan Feistel Network 4 round',
    };
  }
}
