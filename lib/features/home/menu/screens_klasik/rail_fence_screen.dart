import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../encryption/klasik/rail_fence_service.dart';
import 'package:go_router/go_router.dart';

class RailFenceScreen extends StatefulWidget {
  const RailFenceScreen({super.key});

  @override
  State<RailFenceScreen> createState() => _RailFenceScreenState();
}

class _RailFenceScreenState extends State<RailFenceScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _railsController = TextEditingController(
    text: '3',
  );
  final TextEditingController _resultController = TextEditingController();

  bool _isEncrypting = true;
  String _visualPattern = '';
  List<int> _railLengths = [];

  @override
  void initState() {
    super.initState();
    _railsController.addListener(_updateVisualization);
    _textController.addListener(_updateVisualization);
  }

  @override
  void dispose() {
    _textController.dispose();
    _railsController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  void _updateVisualization() {
    if (_textController.text.isNotEmpty && _railsController.text.isNotEmpty) {
      final rails = int.tryParse(_railsController.text) ?? 3;
      if (rails > 1) {
        setState(() {
          _visualPattern = RailFenceService.visualize(
            _textController.text,
            rails,
          );
          _railLengths = RailFenceService.calculateRailLengths(
            _textController.text.length,
            rails,
          );
        });
      }
    }
  }

  void _processText() {
    final text = _textController.text;
    final rails = int.tryParse(_railsController.text) ?? 3;

    if (text.isEmpty) {
      _showSnackBar('Masukkan teks yang akan diproses', isError: true);
      return;
    }

    if (!RailFenceService.isValidInput(text, rails)) {
      _showSnackBar(
        'Jumlah rail harus antara 2 dan ${text.length}',
        isError: true,
      );
      return;
    }

    try {
      String result;
      if (_isEncrypting) {
        result = RailFenceService.encrypt(text, rails);
      } else {
        result = RailFenceService.decrypt(text, rails);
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

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF00D4AA),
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
      _railsController.text = '3';
      _visualPattern = '';
      _railLengths = [];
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
          'Rail Fence Cipher',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Container(
        height: double.infinity,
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
                const SizedBox(height: 20),

                // Mode Toggle
                _buildModeToggle(),

                const SizedBox(height: 20),

                // Input Section
                _buildInputSection(),

                const SizedBox(height: 20),

                // Rails Input
                _buildRailsInput(),

                const SizedBox(height: 20),

                // Visualization
                if (_visualPattern.isNotEmpty) _buildVisualization(),

                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),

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

  Widget _buildModeToggle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E),
        border: Border.all(color: const Color(0xFF00CED1)),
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
                          ? const Color(0xFF00CED1)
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
                          ? const Color(0xFF00CED1)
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
            border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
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

  Widget _buildRailsInput() {
    return Row(
      children: [
        const Text(
          'Jumlah Rails:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 15),
        Container(
          width: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _railsController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
          ),
        ),
        const SizedBox(width: 15),
        if (_railLengths.isNotEmpty)
          Expanded(
            child: Text(
              'Karakter per rail: ${_railLengths.join(', ')}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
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
        border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Visualisasi Pola:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00CED1),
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
              _visualPattern,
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
              backgroundColor: const Color(0xFF00CED1),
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
            foregroundColor: const Color(0xFF00CED1),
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
                icon: const Icon(Icons.copy, color: Color(0xFF00CED1)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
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
}
