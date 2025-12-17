import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/utils/sqlite_utils.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camera/camera.dart';

class ExitScreen extends StatefulWidget {
  const ExitScreen({super.key});

  @override
  State<ExitScreen> createState() => _ExitScreenState();
}

class _ExitScreenState extends State<ExitScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? qrController;
  bool _isScanning = true;
  Map<String, dynamic>? _vehicleData;
  bool _isProcessing = false;
  final DBHelper dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
  }

  void _onQRViewCreated(QRViewController controller) {
    qrController = controller;
    controller.scannedDataStream.listen((scanData) {
      if (_isScanning && scanData.code != null) {
        setState(() {
          _isScanning = false;
        });
        _processQRCode(scanData.code!);
        controller.pauseCamera();
      }
    });
  }

  Future<void> _processQRCode(String qrData) async {
    try {
      setState(() => _isProcessing = true);

      final decodedData = jsonDecode(qrData);
      final vehicleId = decodedData['vehicle_id'];

      // Get vehicle data from database
      final vehicles = await dbHelper.getEnteredVehicles();
      final vehicle = vehicles.firstWhere(
        (v) => v['vehicle_id'] == vehicleId,
        orElse: () => {},
      );

      if (vehicle.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('រកមិនឃើញទិន្នន័យយានយន្ត')));
        _resetScanner();
        return;
      }

      setState(() {
        _vehicleData = vehicle;
      });

      // Show confirmation dialog
      _showVehicleInfoDialog(vehicle);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('QR Code មិនត្រឹមត្រូវ')));
      _resetScanner();
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showVehicleInfoDialog(Map<String, dynamic> vehicle) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.car_repair, color: Colors.blue),
            SizedBox(width: 10),
            Text('ព័ត៌មានយានយន្ត', style: TextStyles.siemreap(context)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('លេខសម្គាល់:', vehicle['vehicle_id']),
              _buildInfoRow('ពេលចូល:', _formatTime(vehicle['entry_time'])),
              SizedBox(height: 20),
              if (vehicle['photo_path'] != null)
                Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.file(
                    File(vehicle['photo_path']),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(child: Icon(Icons.car_rental, size: 60));
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetScanner();
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all(Colors.red),
            ),
            child: Text('បោះបង់', style: TextStyles.siemreap(context)),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processExit(vehicle);
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all(TheColors.errorColor),
            ),
            child: Text('បញ្ជាក់ចេញ', style: TextStyles.siemreap(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyles.siemreap(context, fontweight: FontWeight.bold),
          ),
          SizedBox(width: 10),
          Expanded(child: Text(value, style: TextStyles.siemreap(context))),
        ],
      ),
    );
  }

  Future<void> _processExit(Map<String, dynamic> vehicle) async {
    try {
      setState(() => _isProcessing = true);

      // Take exit photo
      final exitPhotoPath = await _captureExitPhoto();

      // Update database
      await dbHelper.updateVehicleExit(
        vehicleId: vehicle['id'],
        exitPhotoPath: exitPhotoPath,
      );

      // Add exit photo record
      await dbHelper.addExitPhoto(
        vehicleId: vehicle['id'],
        photoPath: exitPhotoPath,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('យានយន្តបានចេញដោយជោគជ័យ'),
          backgroundColor: Colors.green,
        ),
      );

      _resetScanner();
    } catch (e) {
      print('Error processing exit: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('មានបញ្ហាក្នុងការចេញ')));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<String> _captureExitPhoto() async {
    // Initialize camera for exit photo
    final cameras = await availableCameras();
    final camera = cameras.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(camera, ResolutionPreset.medium);

    await controller.initialize();
    final image = await controller.takePicture();
    await controller.dispose();

    // Save to local storage
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'exit_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedImage = File('${appDir.path}/$fileName');

    await File(image.path).copy(savedImage.path);
    return savedImage.path;
  }

  void _resetScanner() {
    setState(() {
      _isScanning = true;
      _vehicleData = null;
    });
    qrController?.resumeCamera();
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.hour}:${date.minute}:${date.second}';
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "ស្កេន QR ចេញ"),
      body: Column(
        children: [
          // QR Scanner
          Expanded(
            flex: 3,
            child: _isScanning
                ? QRView(
                    key: qrKey,
                    onQRViewCreated: _onQRViewCreated,
                    overlay: QrScannerOverlayShape(
                      borderColor: Colors.red,
                      borderRadius: 10,
                      borderLength: 30,
                      borderWidth: 10,
                      cutOutSize: 250,
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 60),
                        SizedBox(height: 20),
                        Text(
                          'បានស្កេនរួចរាល់',
                          style: TextStyles.siemreap(
                            context,
                            fontSize: 18,
                            fontweight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // Status Panel
          Container(
            padding: EdgeInsets.all(20),
            color: TheColors.bgColor,
            child: Column(
              children: [
                if (_isProcessing)
                  CircularProgressIndicator()
                else if (_vehicleData != null)
                  _buildVehicleInfoCard()
                else
                  Text(
                    'ស្កេន QR កូដអតិថិជន',
                    style: TextStyles.siemreap(
                      context,
                      fontSize: 16,
                      color: TheColors.gray,
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _resetScanner,
                          icon: Icon(Icons.refresh),
                          label: Text(
                            'ស្កេនម្តងទៀត',
                            style: TextStyles.siemreap(
                              context,
                              color: TheColors.bgColor,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: TheColors.errorColor,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      if (_vehicleData != null && !_isProcessing)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _processExit(_vehicleData!),
                            icon: Icon(Icons.exit_to_app),
                            label: Text(
                              'បញ្ជាក់ចេញ',
                              style: TextStyles.siemreap(
                                context,
                                color: TheColors.bgColor,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleInfoCard() {
    if (_vehicleData == null) return Container();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.car_repair, color: Colors.blue),
                SizedBox(width: 10),
                Text(
                  'ព័ត៌មានយានយន្ត',
                  style: TextStyles.siemreap(
                    context,
                    fontweight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            _buildInfoRow('ស្លាកលេខ:', _vehicleData!['plate_number'] ?? 'N/A'),
            _buildInfoRow('លេខសម្គាល់:', _vehicleData!['vehicle_id']),
            _buildInfoRow('ពេលចូល:', _formatTime(_vehicleData!['entry_time'])),
          ],
        ),
      ),
    );
  }
}
