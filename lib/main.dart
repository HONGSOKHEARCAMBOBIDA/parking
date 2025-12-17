import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/shared/widgets/elevated_button.dart';
import 'package:flutter_application_11/views/history.dart';
import 'views/entry_screen.dart';
import 'views/exit_screen.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VehicleSecurityApp());
}

class VehicleSecurityApp extends StatelessWidget {
  const VehicleSecurityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'License Plate Tracker - SQL Version',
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
          border: Border.all(color: TheColors.warningColor, width: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: TheColors.warningColor, width: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 20,
                  bottom: 30,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.security,
                      size: 80,
                      color: TheColors.warningColor,
                    ),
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

                    // Exit Button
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

                    const SizedBox(height: 20),

                    // History Button
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: CustomElevatedButton(
                        text: "ប្រវត្តិការចូលចេញ",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => HistoryScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
