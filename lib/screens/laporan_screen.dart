import 'dart:math';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/transaksi.dart';
import '../services/storage_service.dart';
import 'detail_transaksi_screen.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0;

  DateTime _selectedDate = DateTime.now();
  List<Transaksi> _transaksiHarian = [];
  int _highlightIndex = -1;

  DateTime _selectedWeekStart = _getWeekStart(DateTime.now());
  List<Transaksi> _transaksiMingguan = [];

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<Transaksi> _transaksiMingguanBulanan = [];

  List<Transaksi> _allTransaksi = [];
  bool _isLoading = true;

  late AnimationController _chartController;
  late Animation<double> _chartAnimation;

  static DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  final List<String> _namaHari = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min'
  ];
  final List<String> _namaBulan = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];
  final List<String> _namaBulanShort = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des'
  ];

  @override
  void initState() {
    super.initState();
    _chartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartController, curve: Curves.easeOutCubic),
    );
    _loadData();
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final all = await StorageService.getTransaksiList();
    setState(() {
      _allTransaksi = all;
      _filterData();
      _isLoading = false;
    });
    _chartController.reset();
    _chartController.forward();
  }

  void _filterData() {
    _transaksiHarian = _allTransaksi
        .where((t) =>
            t.tanggal.year == _selectedDate.year &&
            t.tanggal.month == _selectedDate.month &&
            t.tanggal.day == _selectedDate.day)
        .toList();

    final weekEnd = _selectedWeekStart.add(const Duration(days: 6));
    _transaksiMingguan = _allTransaksi
        .where((t) =>
            !t.tanggal.isBefore(_selectedWeekStart) &&
            !t.tanggal.isAfter(
                DateTime(weekEnd.year, weekEnd.month, weekEnd.day, 23, 59, 59)))
        .toList();

    _transaksiMingguanBulanan = _allTransaksi
        .where((t) =>
            t.tanggal.year == _selectedMonth.year &&
            t.tanggal.month == _selectedMonth.month)
        .toList();
  }

  void _animateChart() {
    _chartController.reset();
    _chartController.forward();
    setState(() => _highlightIndex = -1);
  }

  String _formatHarga(int harga) {
    if (harga >= 1000000) return '${(harga / 1000000).toStringAsFixed(1)}jt';
    if (harga >= 1000) return '${(harga / 1000).toStringAsFixed(0)}k';
    return harga.toString();
  }

  String _formatHargaFull(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  String _formatTanggalShort(DateTime date) {
    return '${date.day} ${_namaBulanShort[date.month]}';
  }

  String _formatTanggalHarian(DateTime date) {
    final isToday = date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    if (isToday)
      return 'Hari Ini, ${date.day} ${_namaBulanShort[date.month]} ${date.year}';
    return '${date.day} ${_namaBulanShort[date.month]} ${date.year}';
  }

  // ─── PICKER MINGGUAN ──────────────────────────
  Future<void> _showWeekPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedWeekStart,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFF97316),
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedWeekStart = _getWeekStart(picked);
        _filterData();
      });
      _animateChart();
    }
  }

  // ─── PICKER BULANAN ───────────────────────────
  Future<void> _showMonthPicker() async {
    final now = DateTime.now();
    int tempYear = _selectedMonth.year;
    int tempMonth = _selectedMonth.month;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Pilih Bulan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Navigasi tahun
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setSheet(() => tempYear--),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.chevron_left, size: 20),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text('$tempYear',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () {
                      if (tempYear < now.year) {
                        setSheet(() => tempYear++);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tempYear < now.year
                            ? Colors.grey.shade100
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.chevron_right,
                          size: 20,
                          color: tempYear < now.year
                              ? Colors.black
                              : Colors.grey.shade300),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Grid bulan
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                childAspectRatio: 1.8,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: List.generate(12, (i) {
                  final m = i + 1;
                  final isSelected = tempMonth == m;
                  final isFuture = DateTime(tempYear, m)
                      .isAfter(DateTime(now.year, now.month));
                  return GestureDetector(
                    onTap:
                        isFuture ? null : () => setSheet(() => tempMonth = m),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFF97316)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          _namaBulanShort[m],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : isFuture
                                    ? Colors.grey.shade300
                                    : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedMonth = DateTime(tempYear, tempMonth);
                      _filterData();
                    });
                    _animateChart();
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Pilih',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => MainScreen.globalKey.currentState?.pindahTab(0),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.store_outlined, color: Color(0xFFF97316)),
          ),
        ),
        title: const Text(
          'WamiApp',
          style:
              TextStyle(color: Color(0xFFF97316), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.notifications_outlined, color: Color(0xFFF97316)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF97316)))
          : Column(
              children: [
                _buildTabSelector(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: _selectedTab == 0
                          ? _buildHarian()
                          : _selectedTab == 1
                              ? _buildMingguan()
                              : _buildBulanan(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ─── TAB SELECTOR ───────────────────────────────
  Widget _buildTabSelector() {
    final tabs = ['Harian', 'Mingguan', 'Bulanan'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: List.generate(tabs.length, (i) {
            final isActive = _selectedTab == i;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedTab = i);
                  _animateChart();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color:
                        isActive ? const Color(0xFFF97316) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tabs[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ─── HARIAN ─────────────────────────────────────
  Widget _buildHarian() {
    final total = _transaksiHarian.fold(0, (s, t) => s + t.totalHarga);
    final totalItem = _transaksiHarian.fold(
        0, (s, t) => s + t.items.fold(0, (ss, i) => ss + i.jumlah));
    final rataRata =
        _transaksiHarian.isEmpty ? 0 : total ~/ _transaksiHarian.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHarianHeader(),
        const SizedBox(height: 16),
        _buildSummaryRow([
          _summaryCard('Pendapatan', 'Rp${_formatHarga(total)}',
              isOrange: true),
          _summaryCard('Transaksi', '${_transaksiHarian.length}'),
          _summaryCard('Item', '$totalItem'),
        ]),
        const SizedBox(height: 8),
        _buildSummaryRow([
          _extraCard(
              Icons.access_time_rounded,
              'Jam Tersibuk',
              _jamTersibukHarian(),
              const Color(0xFF3B82F6),
              const Color(0xFFE0EEFF)),
          _extraCard(
              Icons.calculate_outlined,
              'Rata-rata',
              'Rp${_formatHarga(rataRata)}',
              const Color(0xFF16A34A),
              const Color(0xFFE8F5E9)),
        ]),
        const SizedBox(height: 16),
        _buildGrafikHarian(),
        const SizedBox(height: 16),
        _buildRiwayatHarian(),
      ],
    );
  }

  Widget _buildHarianHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laporan Harian',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDate =
                              _selectedDate.subtract(const Duration(days: 1));
                          _filterData();
                        });
                        _animateChart();
                      },
                      child: const Icon(Icons.chevron_left, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Text(_formatTanggalHarian(_selectedDate),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        if (_selectedDate.isBefore(DateTime.now())) {
                          setState(() {
                            _selectedDate =
                                _selectedDate.add(const Duration(days: 1));
                            _filterData();
                          });
                          _animateChart();
                        }
                      },
                      child: Icon(Icons.chevron_right,
                          size: 20,
                          color: _selectedDate.day == DateTime.now().day &&
                                  _selectedDate.month == DateTime.now().month
                              ? Colors.grey.shade300
                              : Colors.black),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              locale: const Locale('id', 'ID'),
              builder: (ctx, child) => Theme(
                data: Theme.of(ctx).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFFF97316),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              setState(() {
                _selectedDate = picked;
                _filterData();
              });
              _animateChart();
            }
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF97316),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_month, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Map<String, int> _getJamData() {
    final data = <String, int>{
      '06': 0,
      '08': 0,
      '10': 0,
      '12': 0,
      '14': 0,
      '16': 0,
      '18': 0
    };
    for (var t in _transaksiHarian) {
      final jam = t.tanggal.hour;
      if (jam < 8)
        data['06'] = data['06']! + t.totalHarga;
      else if (jam < 10)
        data['08'] = data['08']! + t.totalHarga;
      else if (jam < 12)
        data['10'] = data['10']! + t.totalHarga;
      else if (jam < 14)
        data['12'] = data['12']! + t.totalHarga;
      else if (jam < 16)
        data['14'] = data['14']! + t.totalHarga;
      else if (jam < 18)
        data['16'] = data['16']! + t.totalHarga;
      else
        data['18'] = data['18']! + t.totalHarga;
    }
    return data;
  }

  String _jamTersibukHarian() {
    final data = _getJamData();
    if (data.values.every((v) => v == 0)) return '-';
    return '${data.entries.reduce((a, b) => a.value > b.value ? a : b).key}:00';
  }

  Widget _buildGrafikHarian() {
    final jamData = _getJamData();
    final entries = jamData.entries.toList();
    final maxVal = jamData.values.isEmpty ? 1 : jamData.values.reduce(max);
    final total = _transaksiHarian.fold(0, (s, t) => s + t.totalHarga);

    return _buildGrafikContainer(
      title: 'Grafik Pendapatan',
      subtitle: 'Total: Rp ${_formatHargaFull(total)}',
      tag: 'Per Jam',
      child: AnimatedBuilder(
        animation: _chartAnimation,
        builder: (_, __) => _buildBarChart(
          entries.map((e) => MapEntry('${e.key}:00', e.value)).toList(),
          maxVal,
        ),
      ),
    );
  }

  Widget _buildRiwayatHarian() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Transaksi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_transaksiHarian.isEmpty)
          _emptyState(
              'Belum ada transaksi\n${_formatTanggalHarian(_selectedDate)}')
        else
          _transaksiContainer(_transaksiHarian.reversed.toList()),
      ],
    );
  }

  // ─── MINGGUAN ────────────────────────────────────
  Widget _buildMingguan() {
    final weekEnd = _selectedWeekStart.add(const Duration(days: 6));
    final total = _transaksiMingguan.fold(0, (s, t) => s + t.totalHarga);
    final totalItem = _transaksiMingguan.fold(
        0, (s, t) => s + t.items.fold(0, (ss, i) => ss + i.jumlah));

    final hariData = List.generate(7, (i) {
      final day = _selectedWeekStart.add(Duration(days: i));
      final dayTotal = _transaksiMingguan
          .where((t) =>
              t.tanggal.year == day.year &&
              t.tanggal.month == day.month &&
              t.tanggal.day == day.day)
          .fold(0, (s, t) => s + t.totalHarga);
      return MapEntry(_namaHari[i], dayTotal);
    });

    final hariBest = hariData.reduce((a, b) => a.value > b.value ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Laporan Mingguan',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedWeekStart = _selectedWeekStart
                                  .subtract(const Duration(days: 7));
                              _filterData();
                            });
                            _animateChart();
                          },
                          child: const Icon(Icons.chevron_left, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatTanggalShort(_selectedWeekStart)} — ${_formatTanggalShort(weekEnd)}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            final nextWeek =
                                _selectedWeekStart.add(const Duration(days: 7));
                            if (!nextWeek.isAfter(DateTime.now())) {
                              setState(() {
                                _selectedWeekStart = nextWeek;
                                _filterData();
                              });
                              _animateChart();
                            }
                          },
                          child: Icon(Icons.chevron_right,
                              size: 20,
                              color: _selectedWeekStart
                                      .add(const Duration(days: 7))
                                      .isAfter(DateTime.now())
                                  ? Colors.grey.shade300
                                  : Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _showWeekPicker,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSummaryRow([
          _summaryCard('Total', 'Rp${_formatHarga(total)}', isOrange: true),
          _summaryCard('Transaksi', '${_transaksiMingguan.length}'),
          _summaryCard('Item', '$totalItem'),
        ]),
        const SizedBox(height: 8),
        _buildSummaryRow([
          _extraCard(
              Icons.star_rounded,
              'Hari Terbaik',
              hariBest.value > 0 ? hariBest.key : '-',
              const Color(0xFFF97316),
              const Color(0xFFFFF0E6)),
          _extraCard(
              Icons.calculate_outlined,
              'Rata-rata/Hari',
              'Rp${_formatHarga(total ~/ 7)}',
              const Color(0xFF16A34A),
              const Color(0xFFE8F5E9)),
        ]),
        const SizedBox(height: 16),
        _buildGrafikContainer(
          title: 'Grafik Mingguan',
          subtitle: 'Total: Rp ${_formatHargaFull(total)}',
          tag: 'Per Hari',
          child: AnimatedBuilder(
            animation: _chartAnimation,
            builder: (_, __) => _buildBarChart(
              hariData,
              hariData.map((e) => e.value).reduce(max),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Detail Per Hari',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 7,
            separatorBuilder: (_, __) =>
                Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (_, i) {
              final day = _selectedWeekStart.add(Duration(days: i));
              final dayTotal = hariData[i].value;
              final dayCount = _transaksiMingguan
                  .where((t) =>
                      t.tanggal.year == day.year &&
                      t.tanggal.month == day.month &&
                      t.tanggal.day == day.day)
                  .length;
              final isToday = day.year == DateTime.now().year &&
                  day.month == DateTime.now().month &&
                  day.day == DateTime.now().day;

              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isToday
                        ? const Color(0xFFFFF0E6)
                        : dayTotal > 0
                            ? Colors.grey.shade100
                            : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(_namaHari[i],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isToday
                              ? const Color(0xFFF97316)
                              : Colors.grey.shade600,
                        )),
                  ),
                ),
                title: Text(_formatTanggalShort(day),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text('$dayCount transaksi',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text(
                  dayTotal > 0 ? 'Rp ${_formatHargaFull(dayTotal)}' : '-',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: dayTotal > 0 ? const Color(0xFFF97316) : Colors.grey,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── BULANAN ─────────────────────────────────────
  Widget _buildBulanan() {
    final total = _transaksiMingguanBulanan.fold(0, (s, t) => s + t.totalHarga);
    final totalItem = _transaksiMingguanBulanan.fold(
        0, (s, t) => s + t.items.fold(0, (ss, i) => ss + i.jumlah));
    final daysInMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;

    final weeks = <MapEntry<String, int>>[];
    int weekNum = 1;
    for (int start = 1; start <= daysInMonth; start += 7) {
      final end = (start + 6).clamp(1, daysInMonth);
      final weekTotal = _transaksiMingguanBulanan
          .where((t) => t.tanggal.day >= start && t.tanggal.day <= end)
          .fold(0, (s, t) => s + t.totalHarga);
      weeks.add(MapEntry('W$weekNum\n$start-$end', weekTotal));
      weekNum++;
    }

    final maxWeek = weeks.isEmpty
        ? const MapEntry('', 0)
        : weeks.reduce((a, b) => a.value > b.value ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Laporan Bulanan',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMonth = DateTime(_selectedMonth.year,
                                  _selectedMonth.month - 1);
                              _filterData();
                            });
                            _animateChart();
                          },
                          child: const Icon(Icons.chevron_left, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_namaBulan[_selectedMonth.month]} ${_selectedMonth.year}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            final next = DateTime(
                                _selectedMonth.year, _selectedMonth.month + 1);
                            if (!next.isAfter(DateTime(
                                DateTime.now().year, DateTime.now().month))) {
                              setState(() {
                                _selectedMonth = next;
                                _filterData();
                              });
                              _animateChart();
                            }
                          },
                          child: Icon(Icons.chevron_right,
                              size: 20,
                              color:
                                  _selectedMonth.year == DateTime.now().year &&
                                          _selectedMonth.month ==
                                              DateTime.now().month
                                      ? Colors.grey.shade300
                                      : Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _showMonthPicker,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSummaryRow([
          _summaryCard('Total', 'Rp${_formatHarga(total)}', isOrange: true),
          _summaryCard('Transaksi', '${_transaksiMingguanBulanan.length}'),
          _summaryCard('Item', '$totalItem'),
        ]),
        const SizedBox(height: 8),
        _buildSummaryRow([
          _extraCard(
              Icons.star_rounded,
              'Minggu Terbaik',
              maxWeek.value > 0 ? maxWeek.key.split('\n')[0] : '-',
              const Color(0xFFF97316),
              const Color(0xFFFFF0E6)),
          _extraCard(
              Icons.calculate_outlined,
              'Rata-rata/Hari',
              'Rp${_formatHarga(total ~/ daysInMonth)}',
              const Color(0xFF16A34A),
              const Color(0xFFE8F5E9)),
        ]),
        const SizedBox(height: 16),
        _buildGrafikContainer(
          title: 'Grafik Bulanan',
          subtitle: 'Total: Rp ${_formatHargaFull(total)}',
          tag: 'Per Minggu',
          child: AnimatedBuilder(
            animation: _chartAnimation,
            builder: (_, __) => _buildBarChart(
              weeks
                  .map((e) => MapEntry(e.key.split('\n')[0], e.value))
                  .toList(),
              weeks.map((e) => e.value).fold(0, max),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Detail Per Minggu',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: weeks.length,
            separatorBuilder: (_, __) =>
                Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (_, i) {
              final parts = weeks[i].key.split('\n');
              final range = parts[1].split('-');
              final startDay = int.parse(range[0]);
              final endDay = int.parse(range[1]);
              final weekTotal = weeks[i].value;
              final weekCount = _transaksiMingguanBulanan
                  .where((t) =>
                      t.tanggal.day >= startDay && t.tanggal.day <= endDay)
                  .length;

              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: weekTotal > 0
                        ? const Color(0xFFFFF0E6)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text('W${i + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: weekTotal > 0
                              ? const Color(0xFFF97316)
                              : Colors.grey.shade400,
                        )),
                  ),
                ),
                title: Text(
                  '$startDay–$endDay ${_namaBulanShort[_selectedMonth.month]}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text('$weekCount transaksi',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text(
                  weekTotal > 0 ? 'Rp ${_formatHargaFull(weekTotal)}' : '-',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        weekTotal > 0 ? const Color(0xFFF97316) : Colors.grey,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── SHARED WIDGETS ──────────────────────────────
  Widget _buildSummaryRow(List<Widget> children) {
    final expanded = children.map((w) => Expanded(child: w)).toList();
    final withSpacing = <Widget>[];
    for (int i = 0; i < expanded.length; i++) {
      withSpacing.add(expanded[i]);
      if (i < expanded.length - 1) {
        withSpacing.add(const SizedBox(width: 8));
      }
    }
    return Row(children: withSpacing);
  }

  Widget _summaryCard(String label, String value, {bool isOrange = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isOrange ? const Color(0xFFF97316) : Colors.black)),
        ],
      ),
    );
  }

  Widget _extraCard(
      IconData icon, String label, String value, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: bgColor, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                Text(value,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrafikContainer({
    required String title,
    required String subtitle,
    required String tag,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(tag,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          const SizedBox(height: 16),
          child,
          const SizedBox(height: 12),
          Row(
            children: [
              _dot(const Color(0xFFF97316), 'Dipilih'),
              const SizedBox(width: 12),
              _dot(const Color(0xFFFFD9BC), 'Ada data'),
              const SizedBox(width: 12),
              _dot(Colors.grey.shade200, 'Kosong'),
              const Spacer(),
              Text('Tap untuk detail',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<MapEntry<String, int>> entries, int maxVal) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(entries.length, (i) {
              final entry = entries[i];
              final ratio = maxVal > 0 ? entry.value / maxVal : 0.0;
              final animHeight = ratio * _chartAnimation.value * 120;
              final isHighlight = _highlightIndex == i;
              final hasValue = entry.value > 0;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _highlightIndex = _highlightIndex == i ? -1 : i;
                  }),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedOpacity(
                        opacity: isHighlight && hasValue ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF97316),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Rp${_formatHarga(entry.value)}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: animHeight < 4 ? 4 : animHeight,
                        decoration: BoxDecoration(
                          color: isHighlight
                              ? const Color(0xFFF97316)
                              : hasValue
                                  ? const Color(0xFFFFD9BC)
                                  : Colors.grey.shade200,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(5),
                            topRight: Radius.circular(5),
                          ),
                          boxShadow: isHighlight
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFF97316)
                                        .withOpacity(0.4),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: Colors.grey.shade100),
        const SizedBox(height: 8),
        Row(
          children: List.generate(entries.length, (i) {
            final isHighlight = _highlightIndex == i;
            return Expanded(
              child: Text(
                entries[i].key,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                  color: isHighlight
                      ? const Color(0xFFF97316)
                      : Colors.grey.shade500,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _dot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _emptyState(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(Icons.calendar_today_outlined,
              size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _transaksiContainer(List<Transaksi> list) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade100),
        itemBuilder: (_, index) {
          final t = list[index];
          final nomorUrut = list.length - index;
          return ListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DetailTransaksiScreen(transaksi: t)),
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.receipt_outlined,
                  color: Colors.grey, size: 20),
            ),
            title: Text('#${nomorUrut.toString().padLeft(3, '0')}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Row(
              children: [
                Text(
                  '${t.tanggal.day}/${t.tanggal.month} ${t.tanggal.hour.toString().padLeft(2, '0')}:${t.tanggal.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: t.metodePembayaran == 'Tunai'
                        ? const Color(0xFFFFF0E6)
                        : t.metodePembayaran == 'QRIS'
                            ? const Color(0xFFE0EEFF)
                            : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    t.metodePembayaran,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: t.metodePembayaran == 'Tunai'
                          ? const Color(0xFFF97316)
                          : t.metodePembayaran == 'QRIS'
                              ? const Color(0xFF3B82F6)
                              : const Color(0xFF16A34A),
                    ),
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Rp ${_formatHargaFull(t.totalHarga)}',
                    style: const TextStyle(
                        color: Color(0xFFF97316), fontWeight: FontWeight.bold)),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
