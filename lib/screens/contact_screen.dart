import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/colors.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  final String myPhone = "0375159244";
  final String myZalo = "https://zalo.me/0375159244";
  final String myEmail = "nghuyhoang211104@gmail.com";
  final String myFacebook =
      "https://www.facebook.com/lam.ba.75491?locale=vi_VN";

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Không thể mở liên kết này!")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Liên hệ Hỗ trợ",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withOpacity(0.1),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Huy Hoàng - Developer",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Luôn sẵn sàng hỗ trợ bạn giải đáp mọi thắc mắc về phần mềm quản lý trọ.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 40),

            _buildContactCard(
              context: context,
              icon: Icons.phone_in_talk,
              color: Colors.green,
              title: "Gọi điện thoại",
              subtitle: myPhone,
              onTap: () => _launchUrl(context, "tel:$myPhone"),
            ),
            _buildContactCard(
              context: context,
              icon: Icons.chat_rounded,
              color: Colors.blue,
              title: "Nhắn tin Zalo",
              subtitle: "Hỗ trợ nhanh 24/7",
              onTap: () => _launchUrl(context, myZalo),
            ),
            _buildContactCard(
              context: context,
              icon: Icons.email_rounded,
              color: Colors.redAccent,
              title: "Gửi Email",
              subtitle: myEmail,
              onTap: () => _launchUrl(
                context,
                "mailto:$myEmail?subject=Hỗ trợ App Quản Lý Trọ",
              ),
            ),
            _buildContactCard(
              context: context,
              icon: Icons.facebook_rounded,
              color: Colors.indigo,
              title: "Facebook",
              subtitle: "Theo dõi cập nhật mới",
              onTap: () => _launchUrl(context, myFacebook),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: isDark ? 0 : 1,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isDark ? Colors.white12 : Colors.transparent),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
