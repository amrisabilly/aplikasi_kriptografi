import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../encryption/modern/block_service.dart';
import 'package:go_router/go_router.dart';

class BlockScreen extends StatefulWidget {
  const BlockScreen({super.key});

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _resultController = TextEditingController();

  bool _isEncrypting = true;
  String _visualBlocks = '';
  int _blockCount = 0;
  Map<String, dynamic> _algorithmInfo = {};

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateVisualization);
    _algorithmInfo = BlockService.getAlgorithmInfo();
  }

  @override
  void dispose() {
    _textController.dispose();
    _keyController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  void _updateVisualization() {
    if (_textController.text.isNotEmpty) {
      setState(() {
        _visualBlocks = BlockService.visualizeBlocks(_textController.text);
        _blockCount = BlockService.calculateBlockCount(_textController.text);
      });
    } else {
      setState(() {
        _visualBlocks = '';
        _blockCount = 0;
      });
    }
  }

  void _processText() {
    final text = _textController.text;
    final key = _keyController.text;

    if (text.isEmpty) {
      _showSnackBar('Masukkan teks yang akan diproses', isError: true);
      return;
    }

    if (key.isEmpty) {
      _showSnackBar('Masukkan kunci enkripsi', isError: true);
      return;
    }

    if (!BlockService.isValidInput(text, key)) {
      _showSnackBar('Input tidak valid', isError: true);
      return;
    }

    try {
      String result;
      if (_isEncrypting) {
        result = BlockService.encrypt(text, key);
      } else {
        result = BlockService.decrypt(text, key);
      }

      setState(() {
        _resultController.text = result;
      });

      _showSnackBar(
        _isEncrypting ? 'Enkripsi berhasil!' : 'Dekripsi berhasil!',
        isError: false,
      );
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    }
  }

  void _generateRandomKey() {
    setState(() {
      _keyController.text = BlockService.generateRandomKey();
    });
    _showSnackBar('Key random berhasil dibuat', isError: false);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF9370DB),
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
      _keyController.clear();
      _resultController.clear();
      _visualBlocks = '';
      _blockCount = 0;
    });
  }

  void _swapInputOutput() {
    if (_resultController.text.isNotEmpty) {
      final temp = _textController.text;
      setState(() {
        _textController.text = _resultController.text;
        _resultController.text = temp;
        _isEncrypting = !_isEncrypting;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.go('/main_layout');
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Block Cipher',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        iconTheme: const IconThemeData(color: Colors.white),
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
                _buildInfoCard(),

                const SizedBox(height: 20),

                // Algorithm Info
                _buildAlgorithmInfo(),

                const SizedBox(height: 20),

                // Mode Toggle
                _buildModeToggle(),

                const SizedBox(height: 20),

                // Input Section
                _buildInputSection(),

                const SizedBox(height: 20),

                // Key Input
                _buildKeyInput(),

                const SizedBox(height: 20),

                // Visualization
                if (_visualBlocks.isNotEmpty) _buildVisualization(),

                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 20),

                // Result Section
                _buildResultSection(),

                const SizedBox(height: 20),

                // Back Button
                _buildBackButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [Color(0xFF9370DB), Color(0xFF6A5ACD)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9370DB).withOpacity(0.3),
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
              Icon(Icons.view_module_rounded, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Text(
                'Block Cipher',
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
            'Algoritma enkripsi yang memproses data dalam blok berukuran tetap menggunakan Feistel Network dengan multiple rounds.',
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildAlgorithmInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.5),
        border: Border.all(color: const Color(0xFF9370DB).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Algoritma:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF9370DB),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Block Size',
                  '${_algorithmInfo['blockSize']} bytes',
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Key Size',
                  '${_algorithmInfo['keySize']} bytes',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Rounds', '${_algorithmInfo['rounds']}'),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Structure',
                  '${_algorithmInfo['structure']}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF9370DB).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.white54),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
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
        border: Border.all(color: const Color(0xFF9370DB)),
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
                          ? const Color(0xFF9370DB)
                          : Colors.transparent,
                ),
                child: Text(
                  'Enkripsi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isEncrypting ? Colors.white : Colors.white70,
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
                          ? const Color(0xFF9370DB)
                          : Colors.transparent,
                ),
                child: Text(
                  'Dekripsi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: !_isEncrypting ? Colors.white : Colors.white70,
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Input Text',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (_blockCount > 0)
              Text(
                'Blok: $_blockCount',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF9370DB).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _textController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Masukkan teks di sini...',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeyInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Encryption Key',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF1A1A2E),
                  border: Border.all(
                    color: const Color(0xFF9370DB).withOpacity(0.3),
                  ),
                ),
                child: TextField(
                  controller: _keyController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Masukkan kunci enkripsi...',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: _generateRandomKey,
              icon: const Icon(Icons.refresh_rounded),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF9370DB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              tooltip: 'Generate Random Key',
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Key akan di-pad atau dipotong menjadi 8 karakter',
          style: TextStyle(fontSize: 12, color: Colors.white54),
        ),
      ],
    );
  }

  Widget _buildVisualization() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.5),
        border: Border.all(color: const Color(0xFF9370DB).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Visualisasi Blok ($_blockCount blok):',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF9370DB),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.black.withOpacity(0.3),
            ),
            child: Text(
              _visualBlocks,
              style: const TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _processText,
            icon: Icon(_isEncrypting ? Icons.lock : Icons.lock_open),
            label: Text(_isEncrypting ? 'Enkripsi' : 'Dekripsi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9370DB),
              foregroundColor: Colors.white,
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
            foregroundColor: const Color(0xFF9370DB),
            padding: const EdgeInsets.all(15),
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
    );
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
                icon: const Icon(Icons.copy, color: Color(0xFF9370DB)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF9370DB).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _resultController,
            maxLines: 3,
            readOnly: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Hasil akan muncul di sini...',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton() {
    return Container(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).pop();
        },
        icon: const Icon(Icons.home_rounded, color: Colors.white),
        label: const Text(
          'Kembali ke Beranda',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF9370DB), width: 1),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
