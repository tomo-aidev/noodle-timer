import 'package:flutter/material.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        centerTitle: true,
        title: Text(
          AppL10n.t('settings_title'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.slate800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 24),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              children: [
                _buildNavRow(
                  Icons.info_outline,
                  Colors.blue,
                  AppL10n.t('about'),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _AboutPage())),
                ),
                const Divider(height: 1, indent: 60),
                _buildNavRow(
                  Icons.description_outlined,
                  Colors.orange,
                  AppL10n.t('terms'),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _TermsPage())),
                ),
                const Divider(height: 1, indent: 60),
                _buildNavRow(
                  Icons.lock_outline,
                  Colors.green,
                  AppL10n.t('privacy'),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _PrivacyPage())),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 12, color: AppColors.slate400),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  static Widget _buildNavRow(IconData icon, Color iconColor, String title,
      {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right, color: AppColors.slate400),
          ],
        ),
      ),
    );
  }
}

// ===== About Page =====
class _AboutPage extends StatelessWidget {
  const _AboutPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        title: Text(AppL10n.t('about'),
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.slate800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset('icon.png', width: 80, height: 80,
                  errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.ramen_dining,
                            color: Colors.white, size: 40),
                      )),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(AppL10n.t('app_title'),
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text('Version 1.0.0',
                style: TextStyle(fontSize: 14, color: AppColors.slate400)),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              AppL10n.isJapanese
                  ? 'カップ麺タイマーは、カップ麺をベストな状態で食べるための'
                    'シンプルなタイマーアプリです。\n\n'
                    '麺の硬さをリアルタイムで確認しながら、あなた好みの'
                    'タイミングでストップ。食べた記録を自動で残して、'
                    'あなたのカップ麺ライフを可視化します。'
                  : 'Noodle Timer is a simple timer app designed to help you '
                    'enjoy your cup noodles at the perfect texture.\n\n'
                    'Monitor firmness in real-time, stop at your preferred '
                    'moment, and automatically track your noodle history.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppColors.slate800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Terms Page =====
class _TermsPage extends StatelessWidget {
  const _TermsPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        title: Text(AppL10n.t('terms'),
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.slate800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              AppL10n.isJapanese
                  ? '利用規約\n\n'
                    '第1条（適用）\n'
                    'この利用規約は、本アプリケーション「カップ麺タイマー」'
                    '（以下「本アプリ」）の利用条件を定めるものです。\n\n'
                    '第2条（禁止事項）\n'
                    'ユーザーは、本アプリの利用にあたり、以下の行為をしてはなりません。\n'
                    '・法令または公序良俗に違反する行為\n'
                    '・本アプリの運営を妨害する行為\n'
                    '・リバースエンジニアリング等の行為\n\n'
                    '第3条（免責事項）\n'
                    '本アプリの利用により生じた損害について、当方は一切の責任を負いません。'
                    'タイマーの精度は端末の性能に依存します。\n\n'
                    '第4条（変更）\n'
                    '本規約は予告なく変更される場合があります。'
                  : 'Terms of Service\n\n'
                    '1. Acceptance\n'
                    'By using this application ("Noodle Timer"), you agree to '
                    'these terms of service.\n\n'
                    '2. Prohibited Uses\n'
                    'You may not:\n'
                    '- Use the app in violation of any law\n'
                    '- Interfere with the app\'s operation\n'
                    '- Reverse engineer or decompile the app\n\n'
                    '3. Disclaimer\n'
                    'The app is provided "as is" without warranties. Timer '
                    'accuracy depends on device performance.\n\n'
                    '4. Changes\n'
                    'These terms may be updated without prior notice.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: AppColors.slate800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Privacy Page =====
class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        title: Text(AppL10n.t('privacy'),
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.slate800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              AppL10n.isJapanese
                  ? 'プライバシーポリシー\n\n'
                    '1. 収集する情報\n'
                    '本アプリは、タイマーの使用記録およびラーメン図鑑の登録データを'
                    '端末内にのみ保存します。外部サーバーへの送信は行いません。\n\n'
                    '2. 広告について\n'
                    '本アプリはGoogle AdMobを利用した広告を表示します。'
                    'AdMobは広告配信のために端末識別子等の情報を収集する場合があります。'
                    '詳細はGoogleのプライバシーポリシーをご確認ください。\n\n'
                    '3. データの保管\n'
                    'すべてのデータはお使いの端末内に保存されます。'
                    'アプリを削除するとデータも削除されます。\n\n'
                    '4. お問い合わせ\n'
                    '本ポリシーに関するお問い合わせは、アプリストアの'
                    '連絡先からお願いいたします。'
                  : 'Privacy Policy\n\n'
                    '1. Information We Collect\n'
                    'This app stores timer usage logs and ramen collection '
                    'data locally on your device only. No data is sent to '
                    'external servers.\n\n'
                    '2. Advertising\n'
                    'This app displays ads via Google AdMob. AdMob may collect '
                    'device identifiers for ad delivery. See Google\'s privacy '
                    'policy for details.\n\n'
                    '3. Data Storage\n'
                    'All data is stored on your device. Uninstalling the app '
                    'will delete all data.\n\n'
                    '4. Contact\n'
                    'For questions about this policy, please contact us '
                    'through the app store listing.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.7,
                color: AppColors.slate800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
