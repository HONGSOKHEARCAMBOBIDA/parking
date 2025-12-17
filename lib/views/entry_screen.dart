import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/utils/sqlite_utils.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  String? _qrData;
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  final int _maxRetries = 3;
  int _retryCount = 0;
  final DBHelper dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        final requested = await Permission.camera.request();

        if (!requested.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Camera permission is required',
                style: TextStyles.siemreap(context),
              ),
            ),
          );

          return;
        }
      }

      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      final backCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();

      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      _retryCamera();
    }
  }

  void _retryCamera() {
    if (_retryCount < _maxRetries) {
      _retryCount++;

      Future.delayed(const Duration(seconds: 1), () {
        _initializeCamera();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to initialize camera')),
      );
    }
  }

  Future<String> _saveImageToLocalStorage(File imageFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'entry_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedImage = File('${appDir.path}/$fileName');

    await imageFile.copy(savedImage.path);
    return savedImage.path;
  }

  Future<void> _captureAndSave() async {
    if (!_isCameraInitialized || _cameraController == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Camera not ready')));
      return;
    }

    try {
      setState(() => _isProcessing = true);

      // Pause camera preview before capture
      await _cameraController!.pausePreview();

      // 1. Capture image
      final image = await _cameraController!.takePicture();

      // Resume preview quickly
      await _cameraController!.resumePreview();

      // 2. Save image to local storage
      final savedImagePath = await _saveImageToLocalStorage(File(image.path));

      // 3. Generate unique vehicle ID
      final vehicleId = 'VH-${DateTime.now().millisecondsSinceEpoch % 100000}';

      // 4. Generate QR Data
      final qrData = jsonEncode({
        'vehicle_id': vehicleId,
        'entry_time': DateTime.now().millisecondsSinceEpoch,
        'type': 'entry',
      });

      // 5. Save to database
      await dbHelper.insertVehicle(
        photoPath: savedImagePath,
        vehicleId: vehicleId,
        qrData: qrData,
      );

      setState(() {
        _qrData = qrData;
      });

      // 6. Show success and QR
      _showQRDialog(qrData, vehicleId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error: ${e.toString()}',
            style: TextStyles.siemreap(context),
          ),
        ),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showQRDialog(String qrData, String vehicleId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.qr_code, color: Colors.green),
            SizedBox(width: 10),
            Text('QR Code អតិថិជន', style: TextStyles.siemreap(context)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: QrImageView(
                  data: qrData,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'ផ្តល់ QR Code នេះដល់អតិថិជនសម្រាប់ការផ្ទៀងផ្ទាត់ការចាកចេញ',
                textAlign: TextAlign.center,
                style: TextStyles.siemreap(
                  context,
                  fontSize: 12,
                  color: TheColors.gray,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: TheColors.warningColor,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 20,
                            child: Icon(Icons.info, size: 16),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'លេខសម្គាល់: $vehicleId',
                            style: TextStyles.siemreap(
                              context,
                              fontSize: 14,
                              fontweight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const SizedBox(width: 20),
                          const SizedBox(width: 5),
                          Text(
                            'ម៉ោងចូល​: ${DateTime.now().toString().substring(11, 19)}',
                            style: TextStyles.siemreap(
                              context,
                              fontSize: 14,
                              fontweight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // TextButton.icon(
          //   onPressed: () {
          //     Navigator.pop(context);
          //     _printQRInstructions();
          //   },
          //   icon: Icon(Icons.print),
          //   label: Text('បោះពុម្ព', style: TextStyles.siemreap(context)),
          // ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('យល់ព្រម', style: TextStyles.siemreap(context)),
          ),
        ],
      ),
    );
  }

  // void _printQRInstructions() {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Save or print this QR code for the customer'),
  //       duration: Duration(seconds: 2),
  //     ),
  //   );
  // }

  void _releaseCamera() {
    if (_cameraController != null) {
      _cameraController!.dispose();
      _cameraController = null;
    }
    _isCameraInitialized = false;
  }

  @override
  void dispose() {
    _releaseCamera();
    super.dispose();
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _cameraController == null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 20),
              Text(
                'Initializing Camera...',
                style: TextStyles.siemreap(
                  context,
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              if (_retryCount > 0)
                Text(
                  'Retry $_retryCount/$_maxRetries',
                  style: TextStyles.siemreap(
                    context,
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.7,
            child: CameraPreview(_cameraController!),
          ),

          Center(
            child: Container(
              width: 300,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: TheColors.red, width: 2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.car_rental, color: TheColors.red, size: 40),
                  SizedBox(height: 10),
                  Text(
                    'តម្រឹមផ្លាកលេខ',
                    style: TextStyles.siemreap(
                      context,
                      fontSize: 16,
                      color: TheColors.red,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "ថតរូបយានយន្ត​ចូល​​"),
      body: Column(
        children: [
          // Camera Preview
          Expanded(flex: 3, child: _buildCameraPreview()),

          // Controls
          Container(
            padding: const EdgeInsets.all(20),
            color: TheColors.bgColor,
            child: Column(
              children: [
                Text(
                  'ថតរូបយានយន្តអតិថិជន​',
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
                          onPressed: _isProcessing || !_isCameraInitialized
                              ? null
                              : _captureAndSave,
                          icon: _isProcessing
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(Icons.camera_alt),
                          label: _isProcessing
                              ? Text(
                                  'កំពុងរក្សាទុក...',
                                  style: TextStyles.siemreap(
                                    context,
                                    color: TheColors.bgColor,
                                  ),
                                )
                              : Text(
                                  'ថតរូប',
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

                      // QR Display (if exists)
                      if (_qrData != null) ...[
                        SizedBox(height: 20),

                        Card(
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'QR Code ចុងក្រោយ​​',
                                      style: TextStyles.siemreap(
                                        context,
                                        fontweight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 10),

                                Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: QrImageView(data: _qrData!, size: 120),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'ពេលវេលា: ${DateTime.now().toString().substring(11, 19)}',
                                  style: TextStyles.siemreap(
                                    context,
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}
