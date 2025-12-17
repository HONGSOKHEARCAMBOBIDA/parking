// lib/services/telegram_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class TelegramService {
  // ⚠️ HARDCODED VALUES - REPLACE WITH YOUR ACTUAL VALUES
  static const String _botToken = '7994410384:AAFzZY8paFjHx8n7PUH6XmXysDJLzi2HN8o';
  static const String _chatId = '-5016164498';
  
  // Upload image to Telegram and get FILE_ID
  static Future<String> uploadImageToTelegram(File imageFile) async {
    try {
      print('📤 Uploading image to Telegram...');
      print('📁 File: ${imageFile.path}');
      print('🤖 Bot Token: ${_botToken.substring(0, 10)}...');
      print('💬 Chat ID: $_chatId');
      
      final url = Uri.parse('https://api.telegram.org/bot$_botToken/sendPhoto');
      
      var request = http.MultipartRequest('POST', url)
        ..fields['chat_id'] = _chatId
        ..fields['caption'] = '🚗 License Plate - ${DateTime.now().toString()}'
        ..files.add(await http.MultipartFile.fromPath(
          'photo', 
          imageFile.path,
        ));
      
      var response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonData = jsonDecode(responseData);
      
      print('📡 Telegram Response: $jsonData');
      
      // Extract FILE_ID from response
      if (jsonData['ok'] == true) {
        final fileId = jsonData['result']['photo'].last['file_id'];
        print('✅ Upload successful! File ID: $fileId');
        return fileId;
      } else {
        print('❌ Telegram API error: ${jsonData['description']}');
        throw Exception('Telegram API error: ${jsonData['description']}');
      }
    } catch (e) {
      print('❌ Upload failed: $e');
      rethrow;
    }
  }
  
  // Get image URL from FILE_ID
  static Future<String> getImageUrlFromFileId(String fileId) async {
    try {
      print('📥 Fetching image for File ID: $fileId');
      
      // First get file path
      final filePathUrl = Uri.parse(
        'https://api.telegram.org/bot$_botToken/getFile?file_id=$fileId'
      );
      
      print('🔗 GET: $filePathUrl');
      final response = await http.get(filePathUrl);
      final jsonData = jsonDecode(response.body);
      
      print('📡 File info response: $jsonData');
      
      if (jsonData['ok'] == true) {
        final filePath = jsonData['result']['file_path'];
        final imageUrl = 'https://api.telegram.org/file/bot$_botToken/$filePath';
        print('✅ Image URL: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Failed to get file path: ${jsonData['description']}');
        throw Exception('Failed to get image URL: ${jsonData['description']}');
      }
    } catch (e) {
      print('❌ Get image failed: $e');
      rethrow;
    }
  }
  
  // Test function to verify bot is working
  static Future<bool> testBotConnection() async {
    try {
      final testUrl = Uri.parse('https://api.telegram.org/bot$_botToken/getMe');
      print('🧪 Testing bot connection...');
      print('🔗 URL: $testUrl');
      
      final response = await http.get(testUrl);
      final jsonData = jsonDecode(response.body);
      
      print('📡 Bot test response: $jsonData');
      
      if (jsonData['ok'] == true) {
        final botName = jsonData['result']['username'];
        print('✅ Bot connection successful! Bot: @$botName');
        return true;
      } else {
        print('❌ Bot test failed: ${jsonData['description']}');
        return false;
      }
    } catch (e) {
      print('❌ Bot test error: $e');
      return false;
    }
  }
}