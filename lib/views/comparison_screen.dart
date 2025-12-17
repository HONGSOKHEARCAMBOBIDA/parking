import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';

class ComparisonScreen extends StatefulWidget {
  final Map<String, dynamic> vehicleData;
  final File exitImage;

  const ComparisonScreen({
    super.key,
    required this.vehicleData,
    required this.exitImage,
  });

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  bool _isVerified = false;

  Widget _buildImageComparison() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'រូបភាពចូល',
                  style: TextStyles.siemreap(
                    context,
                    fontweight: FontWeight.bold,
                  ),
                ),
                Text(
                  'រូបភាពចេញ',
                  style: TextStyles.siemreap(
                    context,
                    fontweight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                // Entry Image
                Expanded(
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isVerified ? Colors.green : Colors.blue,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: widget.vehicleData['photo_path'] != null
                        ? Image.file(
                            File(widget.vehicleData['photo_path']),
                            fit: BoxFit.cover,
                          )
                        : Center(child: Icon(Icons.car_rental, size: 60)),
                  ),
                ),
                SizedBox(width: 20),
                // Exit Image
                Expanded(
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isVerified ? Colors.green : Colors.red,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.file(widget.exitImage, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ពេលចូល: ${_formatTime(widget.vehicleData['entry_time'])}',
                  style: TextStyles.siemreap(
                    context,
                    fontweight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'ពេលចេញ: ${_formatTime(DateTime.now().millisecondsSinceEpoch)}',
                  style: TextStyles.siemreap(
                    context,
                    fontweight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ព័ត៌មានយានយន្ត',
              style: TextStyles.siemreap(
                context,
                fontSize: 18,
                fontweight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            _buildInfoRow(
              'ស្លាកលេខ:',
              widget.vehicleData['plate_number'] ?? 'N/A',
            ),
            _buildInfoRow('លេខសម្គាល់:', widget.vehicleData['vehicle_id']),
            _buildInfoRow(
              'ពេលចូល:',
              _formatTime(widget.vehicleData['entry_time']),
            ),
          ],
        ),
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
          Text(value, style: TextStyles.siemreap(context)),
        ],
      ),
    );
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.hour}:${date.minute}:${date.second}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "ការប្រៀបធៀបស្លាកលេខ"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Image Comparison
            _buildImageComparison(),

            SizedBox(height: 20),

            // Vehicle Info
            _buildVehicleInfo(),

            SizedBox(height: 30),

            // Verification Controls
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'ផ្ទៀងផ្ទាត់',
                      style: TextStyles.siemreap(
                        context,
                        fontSize: 18,
                        fontweight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _isVerified = false);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vehicle REJECTED!'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          },
                          icon: Icon(Icons.close),
                          label: Text(
                            'បដិសេដ',
                            style: TextStyles.siemreap(context),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: TheColors.red,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _isVerified = true);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vehicle APPROVED!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          icon: Icon(Icons.check),
                          label: Text(
                            'អាចចេញបាន',
                            style: TextStyles.siemreap(context),
                          ),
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
