import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../encryption/klasik/caesar_service.dart';
import 'package:go_router/go_router.dart';

class CaesarScreen extends StatefulWidget {
  const CaesarScreen({super.key});

  @override
  State<CaesarScreen> createState() => _CaesarScreenState();
}

class _CaesarScreenState extends State<CaesarScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _shiftController = TextEditingController(
    text: '3',
  );
  final TextEditingController _resultController = TextEditingController();

  bool _isEncrypting = true;
  String _visualShift = '';
  Map<String, int> _frequency = {};
  Map<int, String> _bruteForceResults = {};
  bool _showBruteForce = false;
  bool _showFrequency = false;

  @override
  void initState() {
    super.initState();
    _shiftController.addListener(_updateVisualization);
    _textController.addListener(_updateAnalysis);
    _updateVisualization();
  }

  @override
  void dispose() {
    _textController.dispose();
    _shiftController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  void _updateVisualization() {
    final shift = int.tryParse(_shiftController.text) ?? 3;
    setState(() {
      _visualShift = CaesarService.visualizeShift(shift);
    });
  }

  void _updateAnalysis() {
    if (_textController.text.isNotEmpty) {
      setState(() {
        _frequency = CaesarService.frequencyAnalysis(_textController.text);
        _bruteForceResults = CaesarService.bruteForce(_textController.text);
      });
    }
  }

  void _processText() {
    final text = _textController.text;
    final shift = int.tryParse(_shiftController.text) ?? 3;

    if (text.isEmpty) {
      _showSnackBar('Masukkan teks yang akan diproses', isError: true);
      return;
    }

    if (!CaesarService.isValidInput(text, shift)) {
      _showSnackBar('Shift harus antara -25 dan 25', isError: true);
      return;
    }

    try {
      String result;
      if (_isEncrypting) {
        result = CaesarService.encrypt(text, shift);
      } else {
        result = CaesarService.decrypt(text, shift);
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
      _shiftController.text = '3';
      _frequency = {};
      _bruteForceResults = {};
      _showBruteForce = false;
      _showFrequency = false;
    });
    _updateVisualization();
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
          'Caesar Cipher',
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
                const SizedBox(height: 20),

                // Mode Toggle
                _buildModeToggle(),

                const SizedBox(height: 20),

                // Input Section
                _buildInputSection(),

                const SizedBox(height: 20),

                // Shift Input
                _buildShiftInput(),

                const SizedBox(height: 20),

                // Visualization
                if (_visualShift.isNotEmpty) _buildVisualization(),

                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 20),

                // Analysis Buttons
                _buildAnalysisButtons(),

                const SizedBox(height: 20),

                // Frequency Analysis
                if (_showFrequency && _frequency.isNotEmpty)
                  _buildFrequencyAnalysis(),

                // Brute Force Results
                if (_showBruteForce && _bruteForceResults.isNotEmpty)
                  _buildBruteForceResults(),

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
        border: Border.all(color: const Color(0xFF00F5FF)),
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
                          ? const Color(0xFF00F5FF)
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
                          ? const Color(0xFF00F5FF)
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
    final letterPercentage = CaesarService.calculateLetterPercentage(
      _textController.text,
    );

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
            if (_textController.text.isNotEmpty)
              Text(
                'Huruf: ${letterPercentage.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF00F5FF).withOpacity(0.3)),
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

  Widget _buildShiftInput() {
    return Row(
      children: [
        const Text(
          'Shift Value:',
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
            border: Border.all(color: const Color(0xFF00F5FF).withOpacity(0.3)),
          ),
          child: TextField(
            controller: _shiftController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9]*')),
              LengthLimitingTextInputFormatter(3),
            ],
          ),
        ),
        const SizedBox(width: 15),
        const Expanded(
          child: Text(
            'Nilai -25 hingga 25',
            style: TextStyle(fontSize: 12, color: Colors.white70),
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
        border: Border.all(color: const Color(0xFF00F5FF).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Visualisasi Pergeseran:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00F5FF),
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
              _visualShift,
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
              backgroundColor: const Color(0xFF00F5FF),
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
            foregroundColor: const Color(0xFF00F5FF),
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

  Widget _buildAnalysisButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                _textController.text.isNotEmpty
                    ? () => setState(() => _showFrequency = !_showFrequency)
                    : null,
            icon: const Icon(Icons.analytics_rounded),
            label: const Text('Analisis Frekuensi'),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  _showFrequency
                      ? const Color(0xFF00CED1)
                      : const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                _textController.text.isNotEmpty
                    ? () => setState(() => _showBruteForce = !_showBruteForce)
                    : null,
            icon: const Icon(Icons.psychology_rounded),
            label: const Text('Brute Force'),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  _showBruteForce
                      ? const Color(0xFF00CED1)
                      : const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencyAnalysis() {
    final sortedFrequency =
        _frequency.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.7),
        border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Analisis Frekuensi Huruf:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00CED1),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                sortedFrequency.take(10).map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00CED1).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.key.toUpperCase()}: ${entry.value}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBruteForceResults() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1A2E).withOpacity(0.7),
        border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hasil Brute Force (Semua Kemungkinan):',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00CED1),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: _bruteForceResults.length,
              itemBuilder: (context, index) {
                final shift = _bruteForceResults.keys.elementAt(index);
                final result = _bruteForceResults[shift]!;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shift $shift:',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF00F5FF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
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
                icon: const Icon(Icons.copy, color: Color(0xFF00F5FF)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF1A1A2E),
            border: Border.all(color: const Color(0xFF00F5FF).withOpacity(0.3)),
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
