import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:get/get.dart';
import '../utils/image_utils.dart';

class TicketController extends GetxController {
  Rx<Uint8List?> plateImage = Rx<Uint8List?>(null);
  RxString qrData = ''.obs;
  RxMap<String, dynamic> scannedTicket = <String, dynamic>{}.obs;

  // Compress and set image
  Future<void> setImage(Uint8List bytes) async {
    final compressed = await ImageUtils.compressImage(bytes);
    plateImage.value = compressed;
  }

  void generateQR() {
    if (plateImage.value == null) return;

    final data = {
      "time": DateTime.now().toIso8601String(),
      "image": base64Encode(plateImage.value!),
    };

    qrData.value = jsonEncode(data);
    Get.toNamed('/qr');
  }

  void decodeQR(String raw) {
    try {
      final decoded = jsonDecode(raw);

      // Validate the decoded data structure
      if (decoded is Map<String, dynamic>) {
        scannedTicket.value = decoded;

        // Add a check for required fields
        if (!decoded.containsKey('time') || !decoded.containsKey('image')) {
          throw FormatException('Invalid ticket format');
        }
      } else {
        throw FormatException('QR data is not a valid JSON object');
      }
    } catch (e) {
      Get.snackbar(
        'Decode Error',
        'Failed to decode QR: ${e.toString()}',
        backgroundColor: TheColors.red,
        colorText: TheColors.bgColor,
      );
      scannedTicket.value = {};
      rethrow;
    }
  }

  void resetScan() {
    scannedTicket.clear();
  }
}
