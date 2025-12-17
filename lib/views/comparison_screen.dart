import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../controllers/ticket_controller.dart';

// lib/screens/comparison_screen.dart
class ComparisonScreen extends StatefulWidget {
  final String telegramImageUrl;
  final Map<String, dynamic> qrData;
  
  const ComparisonScreen({
    super.key,
    required this.telegramImageUrl,
    required this.qrData,
  });

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  CameraController? _cameraController;
  XFile? _currentImage;

  Future<void> _captureCurrentPlate() async {
    final cameras = await availableCameras();
    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.medium,
    );
    await _cameraController!.initialize();
    
    final image = await _cameraController!.takePicture();
    setState(() => _currentImage = image);
  }

  Widget _buildComparisonView() {
    return Row(
      children: [
        // Stored Image from Telegram
        Expanded(
          child: Column(
            children: [
              const Text('Stored Image (Entry)'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 3),
                ),
                child: Image.network(
                  widget.telegramImageUrl,
                  fit: BoxFit.cover,
                  height: 200,
                ),
              ),
              const SizedBox(height: 10),
              Text('Time: ${_formatTimestamp(widget.qrData['timestamp'])}'),
            ],
          ),
        ),
    
      ],
    );
  }

  String _formatTimestamp(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.hour}:${date.minute}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "ការប្រៀបធៀបស្លាកលេខ"),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Comparison View
            _buildComparisonView(),
            
            const SizedBox(height: 30),
            
            // Verification Controls
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                     Text(
                      'ផ្ទៀងផ្ទាត់',
                      style: TextStyles.siemreap(fontSize: 18, fontweight: FontWeight.bold,context),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vehicle REJECTED!')),
                            );
                          },
                          icon: const Icon(Icons.close),
                          label:  Text('បដិសេដ',style: TextStyles.siemreap(context),),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: TheColors.red,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vehicle APPROVED!')),
                            );
                          },
                          icon: const Icon(Icons.check),
                          label:  Text('អាចចេញបាន',style: TextStyles.siemreap(context),),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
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
    );
  }
}