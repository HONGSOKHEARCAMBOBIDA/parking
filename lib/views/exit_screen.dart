import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/services/telegram_service.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/views/comparison_screen.dart';
import 'package:get/get.dart';
import '../controllers/ticket_controller.dart';
import 'package:barcode_scan2/barcode_scan2.dart';  // ADD THIS IMPORT
// lib/screens/exit_screen.dart
class ExitScreen extends StatefulWidget {
  @override
  State<ExitScreen> createState() => _ExitScreenState();
}

class _ExitScreenState extends State<ExitScreen> {
  String? _fetchedImageUrl;
  Map<String, dynamic>? _qrData;
  bool _isLoading = false;

  Future<void> _scanQRAndFetchImage() async {
    try {
      // 1. Scan QR Code
      final scanResult = await BarcodeScanner.scan();
      final qrData = jsonDecode(scanResult.rawContent);
      
      setState(() {
        _qrData = qrData;
        _isLoading = true;
      });
      
      // 2. Get image URL from Telegram using FILE_ID
      final imageUrl = await TelegramService.getImageUrlFromFileId(
        qrData['file_id'],
      );
      
      setState(() {
        _fetchedImageUrl = imageUrl;
        _isLoading = false;
      });
      
      // 3. Show comparison screen
      _showComparisonScreen(imageUrl, qrData);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  void _showComparisonScreen(String imageUrl, Map<String, dynamic> qrData) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: ComparisonScreen(
          telegramImageUrl: imageUrl,
          qrData: qrData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "ស្កែនដេីម្បីចាកចេញ"),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Scan Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _scanQRAndFetchImage,
              icon: const Icon(Icons.qr_code_scanner),
              label:  Text('ស្កែន QR Code អតិថិជន',style: TextStyles.siemreap(context),),
              style: ElevatedButton.styleFrom(
                backgroundColor: TheColors.warningColor,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
            
            if (_isLoading) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
              const SizedBox(height: 10),
               Text('ទាញទិន្ន័យពី Server...',style: TextStyles.siemreap(context),),
            ],
            
            if (_fetchedImageUrl != null) ...[
              const SizedBox(height: 30),
               Text('រូបទទួលបានចុងក្រោយ:',style: TextStyles.siemreap(context),),
              const SizedBox(height: 10),
              Image.network(
                _fetchedImageUrl!,
                width: 150,
                height: 100,
                fit: BoxFit.cover,
              ),
            ],
          ],
        ),
      ),
    );
  }
}