import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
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
              'Information We Collect',
              [
                '• Location Data: We collect your GPS location data when you use our tracking features to record your activities.',
                '• Activity Data: Distance, duration, route information, and activity types you record.',
                '• Device Information: Device model, operating system, and app version for technical support.',
                '• Usage Data: How you interact with our app to improve user experience.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'How We Use Your Information',
              [
                '• Activity Tracking: To record and display your fitness activities.',
                '• Statistics: To provide you with progress analytics and insights.',
                '• App Improvement: To enhance app performance and user experience.',
                '• Technical Support: To help resolve any issues you may encounter.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Data Storage and Security',
              [
                '• Local Storage: Your data is primarily stored locally on your device.',
                '• Encryption: Sensitive data is encrypted when stored.',
                '• No Third-Party Sharing: We do not sell or share your personal data with third parties.',
                '• Data Control: You can delete your data at any time through the app settings.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Location Permissions',
              [
                '• Required for GPS tracking of your activities.',
                '• Used only when you actively start a tracking session.',
                '• You can revoke permissions anytime in your device settings.',
                '• Location data is not transmitted to external servers.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Your Rights',
              [
                '• Access: View all data we have about you.',
                '• Correction: Update or correct your information.',
                '• Deletion: Request deletion of your data.',
                '• Portability: Export your activity data.',
              ],
            ),
            const SizedBox(height: 20),
            _buildSection(
              'Contact Us',
              [
                'If you have any questions about this Privacy Policy, please contact us at:',
                '',
                'Email: privacy@runapp.com',
                'Address: RunApp Privacy Team, 123 Fitness Street, Health City, HC 12345',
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
            Icons.privacy_tip_outlined,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          const Text(
            'Privacy Policy',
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
            Icons.info_outline,
            size: 32,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text(
            'This privacy policy may be updated from time to time. We will notify you of any significant changes.',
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
