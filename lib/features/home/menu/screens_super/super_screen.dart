import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../encryption/super/super_service.dart';

class SuperScreen extends StatefulWidget {
  const SuperScreen({super.key});

  @override
  State<SuperScreen> createState() => _SuperScreenState();
}

class _SuperScreenState extends State<SuperScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _resultController = TextEditingController();
  final TextEditingController _caesarController = TextEditingController(
    text: '3',
  );
  final TextEditingController _railsController = TextEditingController(
    text: '3',
  );
  final TextEditingController _streamKeyController = TextEditingController();
  final TextEditingController _blockKeyController = TextEditingController();

  bool _isEncrypting = true;
  Map<String, String> _processSteps = {};
  Map<String, dynamic> _securityAnalysis = {};
  Map<String, dynamic> _algorithmInfo = {};
  bool _showSteps = false;

  @override
  void initState() {
    super.initState();
    _algorithmInfo = SuperService.getAlgorithmInfo();
    _generateRandomKeys();
  }

  @override
  void dispose() {
    _textController.dispose();
    _resultController.dispose();
    _caesarController.dispose();
    _railsController.dispose();
    _streamKeyController.dispose();
    _blockKeyController.dispose();
    super.dispose();
  }

  void _generateRandomKeys() {
    var params = SuperService.generateRandomParameters();
    setState(() {
      _caesarController.text = params['caesarShift'].toString();
      _railsController.text = params['railFenceRails'].toString();
      _streamKeyController.text = params['streamKey'];
      _blockKeyController.text = params['blockKey'];
    });
    _updateSecurityAnalysis();
  }

  void _updateSecurityAnalysis() {
    if (_caesarController.text.isNotEmpty &&
        _railsController.text.isNotEmpty &&
        _streamKeyController.text.isNotEmpty &&
        _blockKeyController.text.isNotEmpty) {
      setState(() {
        _securityAnalysis = SuperService.calculateSecurity(
          caesarShift: int.tryParse(_caesarController.text) ?? 1,
          railFenceRails: int.tryParse(_railsController.text) ?? 3,
          streamKey: _streamKeyController.text,
          blockKey: _blockKeyController.text,
        );
      });
    }
  }

  void _processText() {
    final text = _textController.text;
    final caesarShift = int.tryParse(_caesarController.text) ?? 1;
    final railFenceRails = int.tryParse(_railsController.text) ?? 3;
    final streamKey = _streamKeyController.text;
    final blockKey = _blockKeyController.text;

    if (text.isEmpty) {
      _showSnackBar('Masukkan teks yang akan diproses', isError: true);
      return;
    }

    if (!SuperService.isValidInput(
      text: text,
      caesarShift: caesarShift,
      railFenceRails: railFenceRails,
      streamKey: streamKey,
      blockKey: blockKey,
    )) {
      _showSnackBar('Parameter input tidak valid', isError: true);
      return;
    }

    try {
      String result;
      Map<String, String> steps;

      if (_isEncrypting) {
        result = SuperService.encrypt(
          text,
          caesarShift: caesarShift,
          railFenceRails: railFenceRails,
          streamKey: streamKey,
          blockKey: blockKey,
        );
        steps = SuperService.visualizeEncryption(
          text,
          caesarShift: caesarShift,
          railFenceRails: railFenceRails,
          streamKey: streamKey,
          blockKey: blockKey,
        );
      } else {
        result = SuperService.decrypt(
          text,
          caesarShift: caesarShift,
          railFenceRails: railFenceRails,
          streamKey: streamKey,
          blockKey: blockKey,
        );
        steps = SuperService.visualizeDecryption(
          text,
          caesarShift: caesarShift,
          railFenceRails: railFenceRails,
          streamKey: streamKey,
          blockKey: blockKey,
        );
      }

      setState(() {
        _resultController.text = result;
        _processSteps = steps;
      });

      _showSnackBar(
        _isEncrypting ? 'Super Enkripsi berhasil!' : 'Super Dekripsi berhasil!',
        isError: false,
      );
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFFFFD700),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _copyResult() {
    if (_resultController.text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _resultController.text));
      _showSnackBar('Hasil disalin ke clipboard', isError: false);
    }
  }

  void _clearAll() {
    setState(() {
      _textController.clear();
      _resultController.clear();
      _processSteps = {};
    });
  }

  void _swapInputOutput() {
    if (_resultController.text.isNotEmpty) {
      final temp = _textController.text;
      setState(() {
        _textController.text = _resultController.text;
        _resultController.text = temp;
        _isEncrypting = !_isEncrypting;
        _processSteps = {};
      });
    }
  }

  void _testConsistency() {
    final text = _textController.text;
    if (text.isEmpty) {
      _showSnackBar('Masukkan teks untuk test konsistensi', isError: true);
      return;
    }

    bool isConsistent = SuperService.testConsistency(
      text,
      caesarShift: int.tryParse(_caesarController.text) ?? 1,
      railFenceRails: int.tryParse(_railsController.text) ?? 3,
      streamKey: _streamKeyController.text,
      blockKey: _blockKeyController.text,
    );

    _showSnackBar(
      isConsistent
          ? 'Test konsistensi: BERHASIL ✓'
          : 'Test konsistensi: GAGAL ✗',
      isError: !isConsistent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/main_layout'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Super Encryption',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Info
                _buildHeaderInfo(),

                const SizedBox(height: 20),

                // Algorithm Steps
                _buildAlgorithmSteps(),

                const SizedBox(height: 20),

                // Mode Toggle
                _buildModeToggle(),

                const SizedBox(height: 20),

                // Input Section
                _buildInputSection(),

                const SizedBox(height: 20),

                // Parameters Section
                _buildParametersSection(),

                const SizedBox(height: 20),

                // Security Analysis
                if (_securityAnalysis.isNotEmpty) _buildSecurityAnalysis(),

                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 20),

                // Process Steps
                if (_processSteps.isNotEmpty && _showSteps)
                  _buildProcessSteps(),

                const SizedBox(height: 20),

                // Result Section
                _buildResultSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.security_rounded, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Text(
                'Super Encryption',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Kombinasi 4 algoritma enkripsi untuk keamanan maksimal: Caesar → Rail Fence → Stream → Block Cipher',
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildAlgorithmSteps() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.5),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Langkah Algoritma:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 12),
          ...(_algorithmInfo['algorithms'] as List).map(
            (algo) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFD700)),
                    ),
                    child: Center(
                      child: Text(
                        '${algo['step']}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          algo['name'],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${algo['type']} - ${algo['function']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white60,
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
    );
  }

  Widget _buildModeToggle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E),
        border: Border.all(color: const Color(0xFFFFD700)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isEncrypting = true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color:
                      _isEncrypting
                          ? const Color(0xFFFFD700)
                          : Colors.transparent,
                ),
                child: Text(
                  'Super Enkripsi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isEncrypting ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isEncrypting = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color:
                      !_isEncrypting
                          ? const Color(0xFFFFD700)
                          : Colors.transparent,
                ),
                child: Text(
                  'Super Dekripsi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: !_isEncrypting ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Input Text',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _textController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Masukkan teks untuk super enkripsi...',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParametersSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.7),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Parameter Enkripsi:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                ),
              ),
              IconButton(
                onPressed: _generateRandomKeys,
                icon: const Icon(Icons.refresh),
                color: const Color(0xFFFFD700),
                iconSize: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Caesar Shift
          _buildParameterField('Caesar Shift (1-25):', _caesarController),
          const SizedBox(height: 12),

          // Rail Fence Rails
          _buildParameterField('Rail Fence Rails (3-10):', _railsController),
          const SizedBox(height: 12),

          // Stream Key
          _buildParameterField('Stream Key:', _streamKeyController),
          const SizedBox(height: 12),

          // Block Key
          _buildParameterField('Block Key:', _blockKeyController),
        ],
      ),
    );
  }

  Widget _buildParameterField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white.withOpacity(0.05),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: controller,
            onChanged: (_) => _updateSecurityAnalysis(),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityAnalysis() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.7),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Analisis Keamanan:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Security Level: ${_securityAnalysis['securityLevel']}',
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Total Security Bits: ${_securityAnalysis['totalSecurityBits']}',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _processText,
                icon: Icon(_isEncrypting ? Icons.lock : Icons.lock_open),
                label: Text(
                  _isEncrypting ? 'Super Enkripsi' : 'Super Dekripsi',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: _swapInputOutput,
              icon: const Icon(Icons.swap_vert),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A2E),
                foregroundColor: const Color(0xFFFFD700),
                padding: const EdgeInsets.all(15),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _testConsistency,
                icon: const Icon(Icons.verified_user),
                label: const Text('Test Konsistensi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A2E),
                  foregroundColor: const Color(0xFFFFD700),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFFFD700)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => setState(() => _showSteps = !_showSteps),
              icon: Icon(_showSteps ? Icons.visibility_off : Icons.visibility),
              label: Text(_showSteps ? 'Sembunyikan' : 'Tampilkan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A2E),
                foregroundColor: const Color(0xFFFFD700),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFFFD700)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: _clearAll,
              icon: const Icon(Icons.clear_all),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A2E),
                foregroundColor: Colors.red,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProcessSteps() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.7),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEncrypting ? 'Langkah Enkripsi:' : 'Langkah Dekripsi:',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 12),
          ..._processSteps.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getStepLabel(entry.key),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: Colors.black.withOpacity(0.3),
                    ),
                    child: Text(
                      entry.value.length > 100
                          ? '${entry.value.substring(0, 100)}...'
                          : entry.value,
                      style: const TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepLabel(String key) {
    switch (key) {
      case '0_original':
        return 'Original Text';
      case '1_caesar':
        return 'After Caesar Cipher';
      case '2_railfence':
        return 'After Rail Fence';
      case '3_stream':
        return 'After Stream Cipher';
      case '4_block':
        return 'Final (Block Cipher)';
      case '0_encrypted':
        return 'Encrypted Text';
      case '1_unblock':
        return 'After Block Decrypt';
      case '2_unstream':
        return 'After Stream Decrypt';
      case '3_unrailfence':
        return 'After Rail Fence Decrypt';
      case '4_uncaesar':
        return 'Final (Caesar Decrypt)';
      default:
        return key;
    }
  }

  Widget _buildResultSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Result',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (_resultController.text.isNotEmpty)
              IconButton(
                onPressed: _copyResult,
                icon: const Icon(Icons.copy, color: Color(0xFFFFD700)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _resultController,
            maxLines: 3,
            readOnly: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Hasil super enkripsi akan muncul di sini...',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}
