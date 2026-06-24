import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class TargetHarianWidget extends StatefulWidget {
  const TargetHarianWidget({super.key});

  @override
  State<TargetHarianWidget> createState() => _TargetHarianWidgetState();
}

class _TargetHarianWidgetState extends State<TargetHarianWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  int _target = 0;
  int _totalHariIni = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final target = await AuthService.getTargetHarian();
    final total = await StorageService.getTotalHariIni();
    setState(() {
      _target = target;
      _totalHariIni = total;
      _isLoading = false;
    });
    _controller.reset();
    _controller.forward();
  }

  double get _persentase {
    if (_target <= 0) return 0;
    final p = _totalHariIni / _target;
    return p > 1.0 ? 1.0 : p;
  }

  String get _motivasi {
    if (_target <= 0) return 'Yuk set target harian kamu! 💪';
    final persen = (_persentase * 100).toInt();
    if (persen >= 100) return 'Target tercapai! Luar biasa! 🎉';
    if (persen >= 75) return 'Hampir sampai! Semangat! 🔥';
    if (persen >= 50) return 'Sudah setengah jalan! Terus! 💪';
    if (persen >= 25) return 'Baru mulai, ayo gas! 🚀';
    return 'Semangat buka warungnya! ☀️';
  }

  Color get _progressColor {
    final persen = _persentase * 100;
    if (persen >= 100) return const Color(0xFF16A34A);
    if (persen >= 75) return const Color(0xFFF97316);
    if (persen >= 50) return const Color(0xFFF97316);
    return const Color(0xFFF97316);
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  void _showSetTargetDialog() {
    final controller = TextEditingController(
      text: _target > 0 ? _target.toString() : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '🎯 Set Target Harian',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Masukkan target pendapatan yang ingin dicapai hari ini',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 20),

            // Pilihan cepat
            const Text('Pilihan cepat:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [100000, 200000, 300000, 500000, 1000000].map((val) {
                return GestureDetector(
                  onTap: () => controller.text = val.toString(),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0E6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color(0xFFF97316).withOpacity(0.3)),
                    ),
                    child: Text(
                      val >= 1000000
                          ? '${(val / 1000000).toStringAsFixed(0)}jt'
                          : '${(val / 1000).toStringAsFixed(0)}rb',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFF97316),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Target Pendapatan',
                prefixText: 'Rp ',
                hintText: 'cth: 500000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFFF97316), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final val = int.tryParse(controller.text) ?? 0;
                      await AuthService.saveTargetHarian(val);
                      Navigator.pop(context);
                      _loadData();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF97316),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SizedBox();

    final persen = (_persentase * 100).toInt();
    final tercapai = persen >= 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: tercapai
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFF0E6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      tercapai
                          ? Icons.emoji_events_rounded
                          : Icons.track_changes_rounded,
                      color: tercapai
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFF97316),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Target Harian',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _showSetTargetDialog,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined,
                          size: 12, color: Color(0xFFF97316)),
                      const SizedBox(width: 4),
                      Text(
                        _target > 0 ? 'Ubah' : 'Set Target',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFF97316),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_target <= 0) ...[
            // Belum set target
            GestureDetector(
              onTap: _showSetTargetDialog,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF97316).withOpacity(0.3),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_circle_outline,
                        color: Color(0xFFF97316), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Belum ada target',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Tap untuk set target harian kamu',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFFF97316)),
                  ],
                ),
              ),
            ),
          ] else ...[
            // Progress info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rp ${_formatHarga(_totalHariIni)}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: tercapai
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFF97316),
                      ),
                    ),
                    Text(
                      'dari Rp ${_formatHarga(_target)}',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
                // Persentase bulat
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (_, __) {
                    final animPersen =
                        (persen * _progressAnimation.value).toInt();
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tercapai
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFF0E6),
                        border: Border.all(
                          color: tercapai
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFF97316),
                          width: 2.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$animPersen%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: tercapai
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFF97316),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Progress bar animasi
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AnimatedBuilder(
                animation: _progressAnimation,
                builder: (_, __) {
                  return LinearProgressIndicator(
                    value: _persentase * _progressAnimation.value,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _progressColor,
                    ),
                    minHeight: 12,
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Motivasi
            Row(
              children: [
                Expanded(
                  child: Text(
                    _motivasi,
                    style: TextStyle(
                      fontSize: 12,
                      color: tercapai
                          ? const Color(0xFF16A34A)
                          : Colors.grey.shade600,
                      fontWeight:
                          tercapai ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                if (tercapai)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '✅ Tercapai!',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF16A34A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
