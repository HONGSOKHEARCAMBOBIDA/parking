import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_11/core/theme/constants/the_colors.dart';
import 'package:flutter_application_11/core/theme/custom_theme/text_styles.dart';
import 'package:flutter_application_11/shared/widgets/app_bar.dart';
import 'package:flutter_application_11/utils/sqlite_utils.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DBHelper dbHelper = DBHelper();
  List<Map<String, dynamic>> _vehicles = [];
  bool _isLoading = true;
  String _filter = 'all'; // 'all', 'entered', 'exited'

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await dbHelper.getVehicleHistory();
    setState(() {
      _vehicles = history;
      _isLoading = false;
    });
  }

  String _formatDateTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  Widget _buildVehicleCard(Map<String, dynamic> vehicle) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        // leading: Container(
        //   width: 50,
        //   height: 50,
        //   decoration: BoxDecoration(
        //     color: _getStatusColor(vehicle['status']),
        //     borderRadius: BorderRadius.circular(8),
        //   ),
        //   child: Icon(_getStatusIcon(vehicle['status']), color: Colors.white),
        // ),
        title: Text(
          'លេខសម្គាល់: ${vehicle['vehicle_id']}',
          style: TextStyles.siemreap(context, fontweight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ម៉ោងចូល: ${_formatDateTime(vehicle['entry_time'])}',
              style: TextStyles.siemreap(context),
            ),
            if (vehicle['exit_time'] != null)
              Text(
                'ម៉ោង​ចេញ: ${_formatDateTime(vehicle['exit_time'])}',
                style: TextStyles.siemreap(context),
              ),
          ],
        ),
        trailing: Chip(
          label: Text(
            vehicle['status'] == 'entered' ? 'កំពុងនៅ' : 'បានចេញ',
            style: TextStyles.siemreap(context, color: Colors.white),
          ),
          backgroundColor: _getStatusColor(vehicle['status']),
        ),
        onTap: () {
          _showVehicleDetails(vehicle);
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'entered':
        return TheColors.successColor;
      case 'exited':
        return TheColors.red;
      default:
        return Colors.grey;
    }
  }

  // IconData _getStatusIcon(String status) {
  //   switch (status) {
  //     case 'entered':
  //       return Icons.login;
  //     case 'exited':
  //       return Icons.logout;
  //     default:
  //       return Icons.car_repair;
  //   }
  // }

  void _showVehicleDetails(Map<String, dynamic> vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.details, color: Colors.green),
            SizedBox(width: 10),
            Text('ព័ត៌មានលម្អិត', style: TextStyles.siemreap(context)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('លេខសម្គាល់:', vehicle['vehicle_id']),
              _buildDetailRow(
                'ម៉ោង​ចូល:',
                _formatDateTime(vehicle['entry_time']),
              ),
              if (vehicle['exit_time'] != null)
                _buildDetailRow(
                  'ម៉ោង​ចេញ:',
                  _formatDateTime(vehicle['exit_time']),
                ),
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
            onPressed: () => Navigator.pop(context),
            child: Text('បិទ', style: TextStyles.siemreap(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label ',
            style: TextStyles.siemreap(context, fontweight: FontWeight.bold),
          ),
          Expanded(child: Text(value, style: TextStyles.siemreap(context))),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredVehicles() {
    if (_filter == 'all') return _vehicles;
    return _vehicles.where((v) => v['status'] == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredVehicles = _getFilteredVehicles();

    return Scaffold(
      appBar: CustomAppBar(title: "ប្រវត្តិការចូលចេញ"),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: EdgeInsets.all(12),
            color: TheColors.bgColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                FilterChip(
                  label: Text('ទាំងអស់', style: TextStyles.siemreap(context)),
                  selected: _filter == 'all',
                  onSelected: (_) {
                    setState(() => _filter = 'all');
                  },
                ),
                FilterChip(
                  label: Text('កំពុងនៅ', style: TextStyles.siemreap(context)),
                  selected: _filter == 'entered',
                  onSelected: (_) {
                    setState(() => _filter = 'entered');
                  },
                ),
                FilterChip(
                  label: Text('បានចេញ', style: TextStyles.siemreap(context)),
                  selected: _filter == 'exited',
                  onSelected: (_) {
                    setState(() => _filter = 'exited');
                  },
                ),
              ],
            ),
          ),

          // Statistics
          Card(
            margin: EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatCard(
                    'ទាំងអស់',
                    _vehicles.length.toString(),
                    Icons.directions_car,
                  ),
                  _buildStatCard(
                    'កំពុងនៅ',
                    _vehicles
                        .where((v) => v['status'] == 'entered')
                        .length
                        .toString(),
                    Icons.pending,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'បានចេញ',
                    _vehicles
                        .where((v) => v['status'] == 'exited')
                        .length
                        .toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),

          // Vehicle List
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredVehicles.isEmpty
                ? Center(
                    child: Text(
                      'មិនមានទិន្នន័យ',
                      style: TextStyles.siemreap(context),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: ListView.builder(
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        return _buildVehicleCard(filteredVehicles[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadHistory,
        tooltip: 'Refresh',
        child: Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon, [
    Color? color,
  ]) {
    return Column(
      children: [
        Icon(icon, size: 30, color: color ?? TheColors.warningColor),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyles.siemreap(
            context,
            fontSize: 24,
            fontweight: FontWeight.bold,
          ),
        ),
        Text(title, style: TextStyles.siemreap(context, fontSize: 12)),
      ],
    );
  }
}
