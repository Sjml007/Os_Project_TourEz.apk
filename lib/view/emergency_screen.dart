import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
import 'package:mohan/utils/app_teststyle.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Emergency Contacts', style: AppTextStyle.h2)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildEmergencyTile(
            context: context,
            title: 'Police',
            number: '100',
            icon: Icons.local_police_outlined,
          ),
          _buildEmergencyTile(
            context: context,
            title: 'Ambulance',
            number: '108',
            icon: Icons.emergency_outlined,
          ),
          _buildEmergencyTile(
            context: context,
            title: 'Fire',
            number: '101',
            icon: Icons.fire_truck_outlined,
          ),
          _buildEmergencyTile(
            context: context,
            title: 'Tourist Helpline',
            number: '1363',
            icon: Icons.support_agent_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyTile({
    required BuildContext context,
    required String title,
    required String number,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor, size: 40),
        title: Text(title, style: AppTextStyle.h3),
        subtitle: Text(number, style: AppTextStyle.bodyLarge),
        trailing: const Icon(Icons.phone_outlined),
        onTap: () {
          Get.snackbar("Calling", "Dialing $number...");
        },
      ),
    );
  }
}
