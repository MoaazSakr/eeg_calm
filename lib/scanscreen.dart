import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart'; // استيراد الحزمة
import 'dart:async';
import 'flutterAppColors.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  List<ScanResult> _scanResults = []; // قائمة لنتائج البحث
  bool _isScanning = false;
  StreamSubscription? _scanSubscription;

  // 1. متغيرات حالة جديدة لتتبع الاتصال
  bool _isConnecting = false;
  String _connectingDeviceId = '';
  BluetoothDevice? _connectedDevice; // 8. حفظ الجهاز المتصل

  @override
  void initState() {
    super.initState();
    startScan();
  }

  @override
  void dispose() {
    stopScan();
    // 9. قطع الاتصال عند إغلاق الشاشة
    _connectedDevice?.disconnect();
    super.dispose();
  }

  void startScan() {
    setState(() {
      _isScanning = true;
      _scanResults = []; // مسح النتائج القديمة
    });

    // بدء البحث
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      // تحديث قائمة النتائج
      setState(() {
        // فلترة النتائج لعرض الأجهزة ذات الأسماء فقط
        _scanResults = results.where((r) => r.device.platformName.isNotEmpty).toList();
      });
    }, onError: (e) {
      _showErrorSnackbar('فشل البحث: ${e.toString()}', isError: true);
    });

    FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

    // إيقاف البحث بعد 15 ثانية
    Future.delayed(const Duration(seconds: 15), () {
      if (_isScanning) {
        stopScan();
      }
    });
  }

  void stopScan() {
    FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    setState(() {
      _isScanning = false;
    });
  }

  // 2. دالة للاتصال بالجهاز
  Future<void> _connectToDevice(BluetoothDevice device) async {
    if (_isConnecting) return; // منع الضغط المتكرر

    setState(() {
      _isConnecting = true;
      _connectingDeviceId = device.remoteId.toString();
    });

    try {
      // 3. محاولة الاتصال بالجهاز
      await device.connect(timeout: const Duration(seconds: 10));

      if (!mounted) return;

      // 4. إذا نجح الاتصال، احفظ الجهاز
      setState(() {
        _connectedDevice = device;
      });
      
      _showErrorSnackbar('تم الاتصال بنجاح بـ ${device.platformName}!', isError: false);
      
      // ❗️ الخطوة التالية: اكتشاف الخدمات والخصائص
      // await _discoverServices(device);

      // (اختياري: إغلاق الشاشة بعد الاتصال)
      // Navigator.of(context).pop();


    } catch (e) {
      if (mounted) {
        _showErrorSnackbar('فشل الاتصال: ${e.toString()}', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _connectingDeviceId = '';
        });
      }
    }
  }
  
  // 10. دالة لقطع الاتصال
  Future<void> _disconnectFromDevice(BluetoothDevice device) async {
    try {
      await device.disconnect();
      _showErrorSnackbar('تم قطع الاتصال', isError: false);
      setState(() {
         _connectedDevice = null;
      });
    } catch (e) {
       _showErrorSnackbar('فشل قطع الاتصال: ${e.toString()}', isError: true);
    }
  }


  // دالة لإظهار رسالة خطأ
  void _showErrorSnackbar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EEG البحث عن أجهزة'),
        actions: [
          _isScanning
              ? IconButton(
                  icon: const Icon(Icons.stop),
                  onPressed: stopScan,
                  tooltip: 'إيقاف البحث',
                )
              : IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: startScan,
                  tooltip: 'إعادة البحث',
                ),
        ],
      ),
      body: _buildScanResultList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _isScanning ? stopScan : startScan,
        backgroundColor: _isScanning ? Colors.red : AppColors.primaryBlue,
        child: _isScanning
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.search, color: Colors.white),
      ),
    );
  }

  // بناء قائمة النتائج
  Widget _buildScanResultList() {
    if (_scanResults.isEmpty) {
      return Center(
        child: _isScanning
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري البحث عن أجهزة...'),
                ],
              )
            : const Text('لم يتم العثور على أجهزة. حاول مرة أخرى.'),
      );
    }

    // ⭐️ هذا هو الكود الجديد الذي يعرض بطاقات تفاعلية
    return ListView.builder(
      itemCount: _scanResults.length,
      itemBuilder: (context, index) {
        final result = _scanResults[index];
        final device = result.device;
        
        final bool isConnectingToThisDevice = _isConnecting && 
                                              _connectingDeviceId == device.remoteId.toString();
                                              
        // 11. التحقق مما إذا كان هذا الجهاز هو المتصل حالياً
        final bool isConnected = _connectedDevice?.remoteId == device.remoteId;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: Icon(
              isConnected ? Icons.bluetooth_connected : Icons.bluetooth, 
              color: isConnected ? Colors.green : AppColors.primaryBlue
            ),
            title: Text(device.platformName.isNotEmpty ? device.platformName : 'جهاز غير معروف'),
            subtitle: Text('ID: ${device.remoteId.toString()}'),
            
            // 12. تحديث منطق الضغط (onTap)
            onTap: isConnected 
              ? () => _disconnectFromDevice(device) // إذا كان متصلاً، اقطع الاتصال
              : () => _connectToDevice(device), // وإلا، قم بالاتصال
              
            trailing: isConnectingToThisDevice
                ? const SizedBox(
                    width: 20, 
                    height: 20, 
                    child: CircularProgressIndicator(strokeWidth: 2)
                  )
                : Icon(
                    isConnected ? Icons.link_off : Icons.arrow_forward_ios_rounded, 
                    size: 16
                  ),
          ),
        );
      },
    );
  }
}