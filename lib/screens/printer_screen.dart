import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/printer_service.dart';
import '../models/transaksi.dart';
import '../services/auth_service.dart';

class PrinterScreen extends StatefulWidget {
  final Transaksi transaksi;
  const PrinterScreen({super.key, required this.transaksi});

  @override
  State<PrinterScreen> createState() => _PrinterScreenState();
}

class _PrinterScreenState extends State<PrinterScreen> {
  List<BluetoothInfo> _devices = [];
  BluetoothInfo? _selectedDevice;
  bool _isConnected = false;
  bool _isLoading = false;
  bool _isPrinting = false;
  String _status = 'Pilih printer Bluetooth';

  @override
  void initState() {
    super.initState();
    _requestPermissionAndLoad();
    _checkConnection();
  }

  Future<void> _requestPermissionAndLoad() async {
    // Request semua permission Bluetooth
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
    ].request();

    final allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    if (allGranted) {
      _loadDevices();
    } else {
      setState(() {
        _status = 'Izin Bluetooth ditolak. Tap refresh untuk coba lagi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDevices() async {
    setState(() {
      _isLoading = true;
      _status = 'Mencari printer...';
    });
    try {
      final devices = await PrinterService.getDevices();
      setState(() {
        _devices = devices;
        _isLoading = false;
        _status = devices.isEmpty
            ? 'Tidak ada printer ditemukan'
            : 'Pilih printer Bluetooth';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _status = 'Gagal memuat perangkat: $e';
      });
    }
  }

  Future<void> _checkConnection() async {
    final connected = await PrinterService.isConnected();
    setState(() => _isConnected = connected);
  }

  Future<void> _connect(BluetoothInfo device) async {
    setState(() {
      _isLoading = true;
      _status = 'Menghubungkan ke ${device.name}...';
    });

    final success = await PrinterService.connect(device.macAdress);
    setState(() {
      _isLoading = false;
      _isConnected = success;
      _selectedDevice = success ? device : null;
      _status = success
          ? 'Terhubung ke ${device.name} ✅'
          : 'Gagal menghubungkan ke ${device.name}';
    });
  }

  Future<void> _disconnect() async {
    await PrinterService.disconnect();
    setState(() {
      _isConnected = false;
      _selectedDevice = null;
      _status = 'Terputus dari printer';
    });
  }

  Future<void> _cetak() async {
    setState(() {
      _isPrinting = true;
      _status = 'Mencetak struk...';
    });

    try {
      final namaWarung = await AuthService.getNamaWarung();
      final alamat = await AuthService.getAlamat();
      final noHp = await AuthService.getNoHp();

      await PrinterService.cetakStruk(
        transaksi: widget.transaksi,
        namaWarung: namaWarung,
        alamat: alamat,
        noHp: noHp,
      );

      setState(() {
        _isPrinting = false;
        _status = 'Struk berhasil dicetak! ✅';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Struk berhasil dicetak!'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isPrinting = false;
        _status = 'Gagal mencetak: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cetak Struk',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFF97316)),
            onPressed: _requestPermissionAndLoad,
            tooltip: 'Refresh perangkat',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isConnected
                    ? const Color(0xFFE8F5E9)
                    : const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isConnected
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFF97316),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isConnected
                        ? Icons.bluetooth_connected
                        : Icons.bluetooth_disabled,
                    color: _isConnected
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFF97316),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _status,
                      style: TextStyle(
                        color: _isConnected
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFF97316),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_isConnected)
                    TextButton(
                      onPressed: _disconnect,
                      child: const Text('Putus',
                          style: TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Pilih Printer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Pastikan printer sudah dinyalakan dan dipasangkan (paired) di pengaturan Bluetooth HP',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 12),

            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFFF97316)),
              )
            else if (_devices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.bluetooth_searching,
                        size: 48, color: Colors.grey.shade300),
                    const SizedBox(height: 8),
                    const Text(
                      'Tidak ada perangkat ditemukan\nPastikan printer sudah di-pair di Pengaturan Bluetooth HP',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _requestPermissionAndLoad,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text('Cari Ulang',
                          style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _devices.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final device = _devices[index];
                    final isSelected =
                        _selectedDevice?.macAdress == device.macAdress;
                    return ListTile(
                      leading: Icon(
                        Icons.print,
                        color:
                            isSelected ? const Color(0xFFF97316) : Colors.grey,
                      ),
                      title: Text(
                        device.name,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? const Color(0xFFF97316)
                              : Colors.black,
                        ),
                      ),
                      subtitle: Text(device.macAdress),
                      trailing: isSelected && _isConnected
                          ? const Icon(Icons.check_circle,
                              color: Color(0xFF16A34A))
                          : null,
                      onTap: () => _connect(device),
                    );
                  },
                ),
              ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: !_isConnected || _isPrinting ? null : _cetak,
                icon: _isPrinting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.print, color: Colors.white),
                label: Text(
                  _isPrinting ? 'Mencetak...' : 'Cetak Struk',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Text(
              '💡 Tips: Printer thermal 58mm harus sudah di-pair di Pengaturan Bluetooth HP sebelum muncul di daftar',
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
