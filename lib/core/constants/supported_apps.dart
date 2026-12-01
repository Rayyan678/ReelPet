import 'package:flutter/material.dart';

class SupportedAppInfo {
  final String packageName;
  final String name;
  final String shortName;
  final Color brandColor;
  final IconData icon;
  final int defaultLimitMinutes;

  const SupportedAppInfo({
    required this.packageName,
    required this.name,
    required this.shortName,
    required this.brandColor,
    required this.icon,
    this.defaultLimitMinutes = 20,
  });
}

class SupportedAppsCatalog {
  static const String instagram = 'com.instagram.android';
  static const String tiktok = 'com.zhiliaoapp.musically';
  static const String youtube = 'com.google.android.youtube';
  static const String facebook = 'com.facebook.katana';
  static const String snapchat = 'com.snapchat.android';

  static const List<SupportedAppInfo> all = [
    SupportedAppInfo(
      packageName: instagram,
      name: 'Instagram Reels',
      shortName: 'Reels',
      brandColor: Color(0xFF475B6E),
      icon: Icons.camera_alt_rounded,
      defaultLimitMinutes: 20,
    ),
    SupportedAppInfo(
      packageName: tiktok,
      name: 'TikTok Feed',
      shortName: 'TikTok',
      brandColor: Color(0xFF92B6CD),
      icon: Icons.music_note_rounded,
      defaultLimitMinutes: 15,
    ),
    SupportedAppInfo(
      packageName: youtube,
      name: 'YouTube Shorts',
      shortName: 'Shorts',
      brandColor: Color(0xFF2D3C4C),
      icon: Icons.play_arrow_rounded,
      defaultLimitMinutes: 25,
    ),
    SupportedAppInfo(
      packageName: facebook,
      name: 'Facebook Reels',
      shortName: 'FB Reels',
      brandColor: Color(0xFF556C7F),
      icon: Icons.public_rounded,
      defaultLimitMinutes: 20,
    ),
    SupportedAppInfo(
      packageName: snapchat,
      name: 'Snapchat Spotlight',
      shortName: 'Spotlight',
      brandColor: Color(0xFFB0DBF4),
      icon: Icons.flash_on_rounded,
      defaultLimitMinutes: 15,
    ),
  ];

  static SupportedAppInfo getByPackage(String pkg) {
    return all.firstWhere(
      (app) => app.packageName == pkg,
      orElse: () => SupportedAppInfo(
        packageName: pkg,
        name: 'Shorts App',
        shortName: 'Shorts',
        brandColor: const Color(0xFF586F82),
        icon: Icons.video_collection_rounded,
      ),
    );
  }
}

