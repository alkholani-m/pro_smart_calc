import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showChangePinDialog(BuildContext context, SettingsProvider settings) {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('تغيير رمز الخزنة السرية'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'أدخل 4 أرقام على الأقل. لفتح الخزنة لاحقاً، اكتب الرمز في الحاسبة ثم اضغط (=).',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'الرمز الجديد (الحالي: ${settings.vaultPin})',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final val = pinCtrl.text.trim();
                if (val.length < 4 || int.tryParse(val) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يجب إدخال 4 أرقام على الأقل'),
                    ),
                  );
                  return;
                }
                settings.updateVaultPin(val);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تحديث رمز الخزنة السرية بنجاح'),
                  ),
                );
              },
              child: const Text('حفظ الرمز'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchDownloadUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح رابط التنزيل')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // قسم المظهر والثيمات والصوت
          _SectionCard(
            title: 'المظهر والهوية البصرية',
            icon: Icons.palette_outlined,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'الوضع الليلي (Dark Mode)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('مريح للعين وموفّر للبطارية'),
                value: settings.isDarkMode,
                activeThumbColor: primary,
                onChanged: settings.toggleDarkMode,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'أصوات الضغطات التفاعلية',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('نغمات نقر مميزة للأرقام والنتائج'),
                value: settings.isSoundEnabled,
                activeThumbColor: primary,
                onChanged: settings.toggleSound,
              ),
              const Divider(),
              const SizedBox(height: 6),
              const Text(
                'اختر لون السمة المفضل:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(AppColors.palettes.length, (idx) {
                  final palette = AppColors.palettes[idx];
                  final selected = settings.themeIndex == idx;
                  return InkWell(
                    onTap: () => settings.setThemeIndex(idx),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? palette.primary.withValues(alpha: 0.16)
                            : (isDark
                                ? AppColors.darkCard
                                : AppColors.lightCard),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? palette.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: palette.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            palette.nameAr,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: selected ? palette.primary : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // قسم الخزنة السرية
          _SectionCard(
            title: 'الخزنة السرية الذكية',
            icon: Icons.shield_outlined,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'تغيير الرمز السري للخزنة',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'الرمز الافتراضي: ${AppConstants.defaultVaultPin} • الرمز الحالي: ${settings.vaultPin}',
                ),
                trailing: Icon(Icons.key_rounded, color: primary),
                onTap: () => _showChangePinDialog(context, settings),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // قسم التحديث التلقائي عبر GitHub Releases
          _SectionCard(
            title: 'تحديثات التطبيق (GitHub Releases)',
            icon: Icons.sync_rounded,
            children: [
              Row(
                children: [
                  const Text(
                    'الإصدار المثبّت حالياً:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'v${AppConstants.appVersion}',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: settings.isCheckingUpdate
                      ? null
                      : settings.checkForAppUpdate,
                  icon: settings.isCheckingUpdate
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_download_outlined, size: 19),
                  label: Text(
                    settings.isCheckingUpdate
                        ? 'جارٍ الفحص من GitHub...'
                        : 'فحص وجود تحديثات جديدة',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (settings.updateError != null) ...[
                const SizedBox(height: 10),
                Text(
                  settings.updateError!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 13,
                  ),
                ),
              ],
              if (settings.latestUpdate != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        settings.latestUpdate!.hasUpdate
                            ? 'يتوفر إصدار جديد: v${settings.latestUpdate!.latestVersion}'
                            : 'تطبيقك محدّث إلى آخر إصدار (v${settings.latestUpdate!.latestVersion})',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: settings.latestUpdate!.hasUpdate
                              ? primary
                              : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        settings.latestUpdate!.releaseNotes,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      if (settings.latestUpdate!.hasUpdate &&
                          settings.latestUpdate!.downloadUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () => _launchDownloadUrl(
                            context,
                            settings.latestUpdate!.downloadUrl,
                          ),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: const Text('تنزيل وتثبيت التحديث (APK)'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.07),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, color: primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}