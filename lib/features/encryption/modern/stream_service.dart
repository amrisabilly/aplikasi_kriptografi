import 'dart:convert';
import 'dart:math';

class StreamService {
  static const int _registerSize = 16; // LFSR 16-bit
  static const int _tapMask = 0xB400; // Tap positions untuk LFSR maksimal periode

  /// Enkripsi menggunakan Stream Cipher dengan LFSR
  static String encrypt(String plaintext, String key) {
    if (plaintext.isEmpty) return plaintext;
    if (key.isEmpty) throw ArgumentError('Key tidak boleh kosong');

    // Generate seed dari key
    int seed = _generateSeed(key);
    
    // Konversi plaintext ke bytes
    List<int> plaintextBytes = utf8.encode(plaintext);
    
    // Generate keystream dan XOR dengan plaintext
    List<int> cipherBytes = [];
    LFSR lfsr = LFSR(seed);
    
    for (int byte in plaintextBytes) {
      int keyByte = lfsr.nextByte();
      cipherBytes.add(byte ^ keyByte);
    }
    
    // Konversi ke base64 untuk representasi yang aman
    return base64.encode(cipherBytes);
  }

  /// Dekripsi menggunakan Stream Cipher dengan LFSR
  static String decrypt(String ciphertext, String key) {
    if (ciphertext.isEmpty) return ciphertext;
    if (key.isEmpty) throw ArgumentError('Key tidak boleh kosong');

    try {
      // Decode dari base64
      List<int> cipherBytes = base64.decode(ciphertext);
      
      // Generate seed dari key (sama dengan enkripsi)
      int seed = _generateSeed(key);
      
      // Generate keystream yang sama dan XOR dengan ciphertext
      List<int> plaintextBytes = [];
      LFSR lfsr = LFSR(seed);
      
      for (int byte in cipherBytes) {
        int keyByte = lfsr.nextByte();
        plaintextBytes.add(byte ^ keyByte);
      }
      
      return utf8.decode(plaintextBytes);
    } catch (e) {
      throw ArgumentError('Invalid ciphertext or key');
    }
  }

  /// Generate seed dari key string
  static int _generateSeed(String key) {
    int seed = 0;
    List<int> keyBytes = utf8.encode(key);
    
    for (int i = 0; i < keyBytes.length; i++) {
      seed ^= keyBytes[i] << ((i % 4) * 8);
    }
    
    // Pastikan seed tidak nol (akan membuat LFSR stuck)
    if (seed == 0) seed = 1;
    
    // Pastikan seed dalam range 16-bit
    return seed & 0xFFFF;
  }

  /// Generate random key untuk Stream Cipher
  static String generateRandomKey([int length = 16]) {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*';
    Random random = Random();
    return String.fromCharCodes(Iterable.generate(
      length, (_) => chars.codeUnitAt(random.nextInt(chars.length))
    ));
  }

  /// Visualisasi keystream untuk debugging
  static String visualizeKeystream(String key, int length) {
    if (key.isEmpty) return '';
    
    int seed = _generateSeed(key);
    LFSR lfsr = LFSR(seed);
    
    String visualization = 'Seed: ${seed.toRadixString(16).padLeft(4, '0').toUpperCase()}\n';
    visualization += 'Keystream: ';
    
    for (int i = 0; i < length && i < 32; i++) {
      int keyByte = lfsr.nextByte();
      visualization += keyByte.toRadixString(16).padLeft(2, '0').toUpperCase() + ' ';
    }
    
    if (length > 32) {
      visualization += '...';
    }
    
    return visualization;
  }

  /// Validasi input untuk Stream Cipher
  static bool isValidInput(String text, String key) {
    return text.isNotEmpty && key.isNotEmpty;
  }

  /// Analisis periode LFSR
  static Map<String, int> analyzeLFSR(String key) {
    if (key.isEmpty) return {};
    
    int seed = _generateSeed(key);
    LFSR lfsr = LFSR(seed);
    
    Set<int> seenStates = {};
    int period = 0;
    int currentState = lfsr.state;
    
    do {
      seenStates.add(currentState);
      lfsr.nextBit();
      currentState = lfsr.state;
      period++;
    } while (!seenStates.contains(currentState) && period < 65536);
    
    return {
      'seed': seed,
      'period': period,
      'maxPeriod': 65535, // 2^16 - 1 untuk LFSR 16-bit
      'efficiency': ((period / 65535) * 100).round(),
    };
  }

  /// Info tentang algoritma
  static Map<String, dynamic> getAlgorithmInfo() {
    return {
      'name': 'Stream Cipher (LFSR)',
      'registerSize': _registerSize,
      'tapMask': '0x${_tapMask.toRadixString(16).toUpperCase()}',
      'maxPeriod': 65535,
      'description': 'Stream cipher menggunakan Linear Feedback Shift Register',
      'keyLength': 'Variable (recommended: 8-32 characters)'
    };
  }

  /// Hitung entropy dari key
  static double calculateKeyEntropy(String key) {
    if (key.isEmpty) return 0.0;
    
    Map<int, int> frequency = {};
    for (int byte in utf8.encode(key)) {
      frequency[byte] = (frequency[byte] ?? 0) + 1;
    }
    
    double entropy = 0.0;
    int totalLength = key.length;
    
    for (int count in frequency.values) {
      double probability = count / totalLength;
      entropy -= probability * (log(probability) / log(2));
    }
    
    return entropy;
  }

  /// Generate keystream preview
  static List<int> generateKeystreamPreview(String key, int length) {
    if (key.isEmpty) return [];
    
    int seed = _generateSeed(key);
    LFSR lfsr = LFSR(seed);
    
    List<int> keystream = [];
    for (int i = 0; i < length; i++) {
      keystream.add(lfsr.nextByte());
    }
    
    return keystream;
  }
}

/// Implementasi Linear Feedback Shift Register (LFSR)
class LFSR {
  int _state;
  static const int _tapMask = 0xB400; // Tap positions: bit 15, 13, 12, 10

  LFSR(int seed) : _state = seed & 0xFFFF {
    if (_state == 0) _state = 1; // Prevent locked state
  }

  int get state => _state;

  /// Generate next bit dari LFSR
  int nextBit() {
    // Calculate feedback bit menggunakan XOR dari tap positions
    int feedback = 0;
    int temp = _state & _tapMask;
    
    // XOR semua bit yang di-tap
    while (temp > 0) {
      feedback ^= temp & 1;
      temp >>= 1;
    }
    
    // Shift register dan masukkan feedback bit
    _state = ((_state >> 1) | (feedback << 15)) & 0xFFFF;
    
    return _state & 1;
  }

  /// Generate next byte (8 bits) dari LFSR
  int nextByte() {
    int byte = 0;
    for (int i = 0; i < 8; i++) {
      byte = (byte << 1) | nextBit();
    }
    return byte;
  }

  /// Reset LFSR ke state awal
  void reset(int seed) {
    _state = seed & 0xFFFF;
    if (_state == 0) _state = 1;
  }
}

/// Extension untuk logaritma natural
double log(double x) {
  // Implementasi sederhana logaritma natural menggunakan series
  if (x <= 0) return double.negativeInfinity;
  if (x == 1) return 0;
  
  // Menggunakan built-in math library jika tersedia
  return x.log();
}

extension on double {
  double log() {
    // Menggunakan pendekatan Newton-Raphson untuk ln(x)
    if (this <= 0) return double.negativeInfinity;
    if (this == 1) return 0;
    
    double result = 0;
    double x = this;
    
    // Normalisasi ke range [1, 2)
    int exponent = 0;
    while (x >= 2) {
      x /= 2;
      exponent++;
    }
    while (x < 1) {
      x *= 2;
      exponent--;
    }
    
    // Taylor series untuk ln(1 + t) where x = 1 + t
    double t = x - 1;
    double term = t;
    
    for (int i = 1; i <= 20; i++) {
      result += (i % 2 == 1 ? term : -term) / i;
      term *= t;
    }
    
    return result + exponent * 0.6931471805599453; // ln(2)
  }
}