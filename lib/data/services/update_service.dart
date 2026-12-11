import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';

class AppUpdateInfo {
  final String latestVersion;
  final String releaseNotes;
  final String downloadUrl;
  final bool hasUpdate;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.hasUpdate,
  });
}

class UpdateService {
  UpdateService._();

  static Future<AppUpdateInfo> checkForUpdates() async {
    final uri = Uri.parse(AppConstants.githubLatestReleaseUrl);
    final response = await http.get(
      uri,
      headers: {'Accept': 'application/vnd.github+json'},
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode == 404) {
      return const AppUpdateInfo(
        latestVersion: AppConstants.appVersion,
        releaseNotes: 'لا توجد إصدارات منشورة بعد في مستودع GitHub.',
        downloadUrl: '',
        hasUpdate: false,
      );
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر الاتصال بخادم GitHub (رمز ${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rawTag = (data['tag_name']?.toString() ?? AppConstants.appVersion)
        .replaceFirst(RegExp(r'^[vV]'), '')
        .trim();
    final body = data['body']?.toString() ?? 'تحسينات في الأداء وإصلاحات عامة.';
    String apkUrl = data['html_url']?.toString() ?? '';

    final assets = data['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is Map<String, dynamic>) {
          final name = asset['name']?.toString() ?? '';
          final browserUrl = asset['browser_download_url']?.toString() ?? '';
          if (name.endsWith('.apk') && browserUrl.isNotEmpty) {
            apkUrl = browserUrl;
            break;
          }
        }
      }
    }

    final isNewer = _isVersionNewer(AppConstants.appVersion, rawTag);

    return AppUpdateInfo(
      latestVersion: rawTag,
      releaseNotes: body,
      downloadUrl: apkUrl,
      hasUpdate: isNewer,
    );
  }

  static bool _isVersionNewer(String current, String latest) {
    final currParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final latParts =
        latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLen =
        currParts.length > latParts.length ? currParts.length : latParts.length;

    for (int i = 0; i < maxLen; i++) {
      final c = i < currParts.length ? currParts[i] : 0;
      final l = i < latParts.length ? latParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}