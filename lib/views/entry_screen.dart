import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/services/telegram_service.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class EntryScreen extends StatefulWidget {
  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  String? _fileId;
  String? _qrData;
  bool _isUploading = false;
  bool _isCameraInitialized = false;
  int _maxRetries = 3;
  int _retryCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      // Check camera permission
      final cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        final requested = await Permission.camera.request();
        if (!requested.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera permission is required')),
          );
          return;
        }
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      // Use back camera
      final backCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      // Initialize camera controller with LIMITED resolution
      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium, // Changed from high to medium
        enableAudio: false, // Disable audio to save resources
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      
      setState(() {
        _isCameraInitialized = true;
      });
      
      print('✅ Camera initialized successfully');
      
    } catch (e) {
      print('❌ Camera initialization error: $e');
      _retryCamera();
    }
  }

  void _retryCamera() {
    if (_retryCount < _maxRetries) {
      _retryCount++;
      print('🔄 Retrying camera initialization ($_retryCount/$_maxRetries)');
      Future.delayed(const Duration(seconds: 1), () {
        _initializeCamera();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to initialize camera')),
      );
    }
  }

  Future<void> _captureAndUpload() async {
    if (!_isCameraInitialized || _cameraController == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera not ready')),
      );
      return;
    }

    try {
      setState(() => _isUploading = true);
      
      // Pause camera preview before capture
      await _cameraController!.pausePreview();
      
      // 1. Capture image
      final image = await _cameraController!.takePicture();
      print('📸 Image captured: ${image.path}');
      
      // Resume preview quickly
      await _cameraController!.resumePreview();
      
      // 2. Upload to Telegram and get FILE_ID
      final fileId = await TelegramService.uploadImageToTelegram(
        File(image.path),
      );
      
      // 3. Generate QR with FILE_ID + timestamp
      final qrData = jsonEncode({
        'file_id': fileId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'vehicle_id': 'VH-${DateTime.now().millisecondsSinceEpoch % 10000}',
      });
      
      setState(() {
        _fileId = fileId;
        _qrData = qrData;
      });
      
      // 4. Show success and QR
      _showQRDialog(qrData);
      
    } catch (e) {
      print('❌ Capture/upload error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _showQRDialog(String qrData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title:  Row(
          children: [
            Icon(Icons.qr_code, color: Colors.green),
            SizedBox(width: 10),
            Text('QR Code អតិថិជន',style: TextStyles.siemreap(context),),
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
                'ផ្តល់ QR នេះដល់អតិថិជនសម្រាប់ការផ្ទៀងផ្ទាត់ការចាកចេញ',
                textAlign: TextAlign.center,
                style: TextStyles.siemreap(context,fontSize: 16,color: TheColors.gray),
              ),
              const SizedBox(height: 10),
              Card(
                color: TheColors.warningColor,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.info, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'File ID: ${_fileId!.substring(0, 15)}...',
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // Optionally, print the QR
              _printQRInstructions();
            },
            icon: const Icon(Icons.print),
            label:  Text('បោះពុម្ព'),
          ),
          ElevatedButton(
            
            onPressed: () => Navigator.pop(context),
            child:  Text('យល់ព្រម',style: TextStyles.siemreap(context),),
          ),
        ],
      ),
    );
  }

  void _printQRInstructions() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Save or print this QR code for the customer'),
        duration: Duration(seconds: 2),
      ),
    );
  }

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
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 20),
              const Text(
                'Initializing Camera...',
                style: TextStyle(color: Colors.white),
              ),
              if (_retryCount > 0)
                Text(
                  'Retry $_retryCount/$_maxRetries',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      child: Stack(
        children: [
          CameraPreview(_cameraController!),
          
          // License plate overlay guide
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
                    style: TextStyles.siemreap(context,fontSize: 16,color: TheColors.red),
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
      // appBar: AppBar(
      //   title: const Text('Entry - License Plate Scan'),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: _initializeCamera,
      //       tooltip: 'Restart Camera',
      //     ),
      //   ],
      // ),
      appBar: CustomAppBar(title: "ថតស្លាកលេខ"),
      body: Column(
        children: [
          // Camera Preview
          Expanded(
            child: _buildCameraPreview(),
          ),
          
          // Controls
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Capture Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isUploading || !_isCameraInitialized
                        ? null
                        : _captureAndUpload,
                    icon: _isUploading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.camera_alt),
                    label: _isUploading
                        ?  Text('កំពុងអាប់ឡូតទៅកាន់ Server...',style: TextStyles.siemreap(context,color: TheColors.bgColor),)
                        :  Text('ចាប់យកផ្លាកលេខ',style: TextStyles.siemreap(context,color: TheColors.bgColor),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TheColors.errorColor,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // QR Display (if exists)
                if (_qrData != null) ...[
                  Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                'Last Scan QR',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: QrImageView(
                              data: _qrData!,
                              size: 120,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Time: ${DateTime.now().toString().substring(11, 19)}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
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
    );
  }
}