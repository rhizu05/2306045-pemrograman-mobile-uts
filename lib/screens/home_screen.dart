import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/bubble_sort.dart';
import '../utils/linear_search.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _numberCount = 10;
  static const int _autoFillMin = 1;
  static const int _autoFillMax = 99;

  final _random = Random();
  final _scrollController = ScrollController();
  final _numbersFormKey = GlobalKey<FormState>();
  final _searchFormKey = GlobalKey<FormState>();
  final _sortingResultKey = GlobalKey();
  final _searchResultKey = GlobalKey();
  final List<TextEditingController> _numberControllers = List.generate(
    _numberCount,
    (_) => TextEditingController(),
  );
  final TextEditingController _searchController = TextEditingController();

  List<int>? _sortedNumbers;
  List<int> _currentNumbers = [];
  int? _searchTarget;
  int? _searchIndex;
  String _statusMessage =
      'Isi 10 angka terlebih dahulu, lalu pilih urutkan atau cari.';
  bool _statusIsError = false;

  @override
  void dispose() {
    _scrollController.dispose();
    for (final controller in _numberControllers) {
      controller.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  void _updateCurrentNumbers() {
    _currentNumbers = _numberControllers
        .map((controller) => int.tryParse(controller.text.trim()) ?? 0)
        .toList(growable: false);
  }

  void _showStatus(String message, {bool isError = false}) {
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
    });
  }

  Future<void> _scrollToSection(GlobalKey key) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }

    final context = key.currentContext;
    if (context == null) {
      return;
    }

    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
      alignment: 0.08,
    );
  }

  void _autoFillNumbers() {
    final generatedNumbers = List<int>.generate(
      _numberCount,
      (_) => _autoFillMin + _random.nextInt(_autoFillMax - _autoFillMin + 1),
    );

    for (var i = 0; i < _numberControllers.length; i++) {
      _numberControllers[i].text = generatedNumbers[i].toString();
    }

    setState(() {
      _currentNumbers = generatedNumbers;
      _sortedNumbers = null;
      _searchTarget = null;
      _searchIndex = null;
    });

    _showStatus(
      '10 angka berhasil diisi otomatis. Silakan langsung tekan Urutkan atau Cari.',
    );
  }

  void _sortNumbers() {
    final isValid = _numbersFormKey.currentState?.validate() ?? false;
    if (!isValid) {
      _showStatus(
        'Periksa kembali input angka. Semua kolom harus diisi dengan bilangan bulat.',
        isError: true,
      );
      return;
    }

    _updateCurrentNumbers();
    final sorted = bubbleSort(_currentNumbers);

    setState(() {
      _sortedNumbers = sorted;
      _searchIndex = null;
      _searchTarget = null;
    });

    _showStatus(
      'Bubble Sort berhasil dijalankan. Hasil telah diurutkan dari kecil ke besar.',
    );

    _scrollToSection(_sortingResultKey);
  }

  void _searchNumber() {
    final numbersValid = _numbersFormKey.currentState?.validate() ?? false;
    final searchValid = _searchFormKey.currentState?.validate() ?? false;

    if (!numbersValid || !searchValid) {
      _showStatus(
        'Periksa input angka dan angka yang dicari sebelum menjalankan Linear Search.',
        isError: true,
      );
      return;
    }

    _updateCurrentNumbers();
    final target = int.parse(_searchController.text.trim());
    final index = linearSearch(_currentNumbers, target);

    setState(() {
      _searchTarget = target;
      _searchIndex = index >= 0 ? index : null;
    });

    if (index >= 0) {
      _showStatus(
        'Linear Search menemukan angka $target pada data ke-${index + 1}.',
      );
    } else {
      _showStatus(
        'Angka $target tidak ditemukan pada 10 data yang dimasukkan.',
        isError: true,
      );
    }

    _scrollToSection(_searchResultKey);
  }

  void _resetAll() {
    for (final controller in _numberControllers) {
      controller.clear();
    }
    _searchController.clear();

    setState(() {
      _sortedNumbers = null;
      _currentNumbers = [];
      _searchTarget = null;
      _searchIndex = null;
      _statusMessage =
          'Isi 10 angka terlebih dahulu, lalu pilih urutkan atau cari.';
      _statusIsError = false;
    });
  }

  String? _validateNumberField(String? value, int index) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Angka ${index + 1} wajib diisi';
    }
    if (int.tryParse(text) == null) {
      return 'Masukkan bilangan bulat';
    }
    return null;
  }

  String? _validateSearchField(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Masukkan angka yang ingin dicari';
    }
    if (int.tryParse(text) == null) {
      return 'Masukkan bilangan bulat';
    }
    return null;
  }

  Widget _numberChip(int value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        value.toString(),
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _resultCard({
    Key? key,
    required String title,
    required IconData icon,
    required Color accent,
    required Widget child,
  }) {
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.12)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _statusBanner() {
    final background = _statusIsError
        ? const Color(0xFFFFF1F2)
        : const Color(0xFFF0FDF4);
    final accent = _statusIsError
        ? const Color(0xFFE11D48)
        : const Color(0xFF16A34A);
    final icon = _statusIsError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF0F172A),
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedNumbers = _sortedNumbers;
    final searchFound = _searchIndex != null && _searchTarget != null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE0F2FE), Color(0xFFF8FAFC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF1D4ED8),
                            Color(0xFF2563EB),
                            Color(0xFF38BDF8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF1D4ED8,
                            ).withValues(alpha: 0.18),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UTS Pemrograman Mobile - Bubble Sort dan Linear Search',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Muhamad Ar Rasyid Rizki Oktavian • NIM 2306045',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: const [
                              _HeaderChip(label: 'Input 10 angka'),
                              _HeaderChip(label: 'Bubble Sort'),
                              _HeaderChip(label: 'Linear Search'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _statusBanner(),
                    const SizedBox(height: 18),
                    _resultCard(
                      title: 'Petunjuk alur penggunaan',
                      icon: Icons.route_rounded,
                      accent: const Color(0xFF2563EB),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _FlowStep(
                            number: '1',
                            text: 'Isi semua angka pada 10 kolom input.',
                          ),
                          SizedBox(height: 10),
                          _FlowStep(
                            number: '2',
                            text:
                                'Tekan Urutkan untuk melihat hasil Bubble Sort.',
                          ),
                          SizedBox(height: 10),
                          _FlowStep(
                            number: '3',
                            text: 'Isi angka yang dicari lalu tekan Cari.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Form(
                      key: _numbersFormKey,
                      child: _resultCard(
                        title: 'Input 10 angka',
                        icon: Icons.grid_view_rounded,
                        accent: const Color(0xFF2563EB),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 700 ? 2 : 1;
                            return Column(
                              children: [
                                GridView.builder(
                                  itemCount: _numberCount,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                        mainAxisExtent: 78,
                                      ),
                                  itemBuilder: (context, index) {
                                    return TextFormField(
                                      controller: _numberControllers[index],
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[-0-9]'),
                                        ),
                                      ],
                                      decoration: InputDecoration(
                                        labelText: 'Angka ${index + 1}',
                                        prefixIcon: const Icon(
                                          Icons.tag_rounded,
                                        ),
                                      ),
                                      validator: (value) =>
                                          _validateNumberField(value, index),
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                    );
                                  },
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: _autoFillNumbers,
                                      icon: const Icon(
                                        Icons.auto_awesome_rounded,
                                      ),
                                      label: const Text('Isi Otomatis'),
                                    ),
                                    FilledButton.icon(
                                      onPressed: _sortNumbers,
                                      icon: const Icon(Icons.sort_rounded),
                                      label: const Text(
                                        'Urutkan dengan Bubble Sort',
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: _resetAll,
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('Reset'),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Form(
                      key: _searchFormKey,
                      child: _resultCard(
                        title: 'Linear Search',
                        icon: Icons.manage_search_rounded,
                        accent: const Color(0xFF16A34A),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _searchController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[-0-9]'),
                                ),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Angka yang dicari',
                                prefixIcon: Icon(Icons.numbers_rounded),
                              ),
                              validator: _validateSearchField,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _searchNumber,
                              icon: const Icon(Icons.search_rounded),
                              label: const Text('Cari dengan Linear Search'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _resultCard(
                      key: _sortingResultKey,
                      title: 'Hasil sorting',
                      icon: Icons.sort_by_alpha_rounded,
                      accent: const Color(0xFF2563EB),
                      child: sortedNumbers == null
                          ? const Text(
                              'Belum ada hasil sorting. Tekan tombol Urutkan setelah 10 angka diisi.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Data asli',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: const Color(0xFF475569),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _currentNumbers.isEmpty
                                      ? const [Text('Belum tersedia')]
                                      : _currentNumbers
                                            .map((value) => _numberChip(value))
                                            .toList(),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Hasil Bubble Sort',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: const Color(0xFF475569),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: sortedNumbers
                                      .map(
                                        (value) => _numberChip(
                                          value,
                                          color: const Color(0xFFD1FAE5),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 18),
                    _resultCard(
                      key: _searchResultKey,
                      title: 'Hasil pencarian',
                      icon: Icons.travel_explore_rounded,
                      accent: const Color(0xFF16A34A),
                      child: _searchTarget == null
                          ? const Text(
                              'Belum ada pencarian. Masukkan angka target lalu tekan Cari.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            )
                          : searchFound
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Angka ${_searchTarget!} ditemukan pada data ke-${_searchIndex! + 1}.',
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF14532D),
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _numberChip(
                                      _searchTarget!,
                                      color: const Color(0xFFD1FAE5),
                                    ),
                                    _numberChip(
                                      _searchIndex! + 1,
                                      color: const Color(0xFFDCFCE7),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Text(
                              'Angka ${_searchTarget!} tidak ditemukan.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF991B1B),
                                  ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FlowStep extends StatelessWidget {
  const _FlowStep({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFE0F2FE),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF0369A1),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF334155),
                height: 1.45,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
