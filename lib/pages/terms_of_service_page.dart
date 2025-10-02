import 'package:flutter/material.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Terms of Service',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSection(
              'Acceptance of Terms',
              [
                'By downloading, installing, or using RunApp, you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use our application.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Description of Service',
              [
                'RunApp is a fitness tracking application that allows users to:',
                '• Track running, cycling, walking, hiking, and driving activities',
                '• Record GPS-based routes and distances',
                '• View activity statistics and progress',
                '• Store activity history locally on your device',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'User Responsibilities',
              [
                '• Use the app responsibly and in accordance with local laws and regulations',
                '• Ensure you have proper permissions to access location services',
                '• Do not use the app while operating a vehicle unless it is safe to do so',
                '• Respect others\' privacy when using location features',
                '• Provide accurate information when manually logging activities',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Location Services',
              [
                '• Location services are required for GPS tracking functionality',
                '• You are responsible for ensuring location permissions are granted',
                '• Location data is stored locally on your device',
                '• You can disable location services at any time in your device settings',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Data and Privacy',
              [
                '• Your activity data is stored locally on your device',
                '• We do not collect or transmit personal information to external servers',
                '• You are responsible for backing up your data if desired',
                '• Uninstalling the app will delete all stored data',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'App Availability',
              [
                '• We strive to maintain app availability but cannot guarantee 100% uptime',
                '• Features may be updated or modified without prior notice',
                '• We reserve the right to discontinue the app with reasonable notice',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Limitation of Liability',
              [
                '• RunApp is provided "as is" without warranties of any kind',
                '• We are not responsible for any injuries or accidents that may occur during activity tracking',
                '• Use the app at your own risk and exercise caution during physical activities',
                '• We are not liable for any data loss or device issues',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Intellectual Property',
              [
                '• All app content, design, and functionality are protected by copyright',
                '• You may not reverse engineer, modify, or distribute the app',
                '• The RunApp name and logo are trademarks',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Termination',
              [
                '• You may stop using the app at any time',
                '• We may terminate access for violation of these terms',
                '• Upon termination, your data will be deleted from your device',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Changes to Terms',
              [
                '• We may update these terms from time to time',
                '• Continued use of the app constitutes acceptance of new terms',
                '• We will notify users of significant changes through app updates',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Contact Information',
              [
                'For questions about these Terms of Service, contact us at:',
                '',
                'Email: support@runapp.com',
                'Address: RunApp Support Team, 123 Fitness Street, Health City, HC 12345',
              ],
            ),
            const SizedBox(height: 20),
            _buildFooter(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[600],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.gavel_outlined,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          const Text(
            'Terms of Service',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Last updated: December 2024',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<String> content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        const SizedBox(height: 12),
        ...content.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            item,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.gavel_outlined,
            size: 32,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text(
            'By using RunApp, you acknowledge that you have read, understood, and agree to be bound by these Terms of Service.',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
