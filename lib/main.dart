// main.dart (simplified without dotenv)
import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/shared/widgets/elevated_button.dart';
import 'package:flutter_application_11/views/exit_screen.dart';
import 'views/entry_screen.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VehicleSecurityApp());
}

class VehicleSecurityApp extends StatelessWidget {
  const VehicleSecurityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'License Plate Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TheColors.bgColor,
      appBar: CustomAppBar(title: "ប្រព័ន្ធសុវត្ថិភាព"),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.security, size: 80, color: TheColors.warningColor),
                const SizedBox(height: 20),
                Text(
                  'ប្រព័ន្ធសុវត្ថិភាពយានយន្ត',
                  style: TextStyles.siemreap(
                    context,
                    fontSize: 24,
                    fontweight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'ការតាមដានស្លាកលេខ',
                  style: TextStyles.siemreap(
                    context,
                    fontSize: 16,
                    fontweight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 40),

                // Test Telegram Connection Button

                // Entry Button
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: CustomElevatedButton(
                    text: "ភ្ញៀវចូល",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EntryScreen()),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: CustomElevatedButton(
                    text: "ភ្ញៀវចេញ",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ExitScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
