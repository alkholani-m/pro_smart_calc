import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Generate KAWLANI Calculator App Icons', (tester) async {
    final fullIconBytes = await _renderIcon(size: 1024, withBackground: true);
    final foregroundBytes = await _renderIcon(size: 1024, withBackground: false);

    // حفظ الأيقونة الرئيسية بدقة 1024x1024
    final assetsDir = Directory('assets/icon');
    if (!assetsDir.existsSync()) assetsDir.createSync(recursive: true);
    File('assets/icon/app_icon.png').writeAsBytesSync(fullIconBytes);
    File('assets/icon/app_icon_foreground.png')
        .writeAsBytesSync(foregroundBytes);

    // مقاسات أندرويد القياسية
    final androidSizes = <String, int>{
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png': 72,
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png': 96,
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png': 144,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
    };

    for (final entry in androidSizes.entries) {
      final resized = await _renderIcon(
        size: entry.value.toDouble(),
        withBackground: true,
      );
      final file = File(entry.key);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(resized);
    }

    // تحديث أيقونات الويب أيضاً
    final webSizes = <String, int>{
      'web/icons/Icon-192.png': 192,
      'web/icons/Icon-512.png': 512,
      'web/icons/Icon-maskable-192.png': 192,
      'web/icons/Icon-maskable-512.png': 512,
      'web/favicon.png': 64,
    };

    for (final entry in webSizes.entries) {
      final file = File(entry.key);
      if (file.parent.existsSync()) {
        final resized = await _renderIcon(
          size: entry.value.toDouble(),
          withBackground: true,
        );
        file.writeAsBytesSync(resized);
      }
    }
  });
}

Future<Uint8List> _renderIcon({
  required double size,
  required bool withBackground,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size, size));

  final center = Offset(size / 2, size / 2);

  // 1. الخلفية الزمردية الملكية المتدرجة
  if (withBackground) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF064E3B), // زمردي عميق
          Color(0xFF0B1F1A), // داكن فاخر
          Color(0xFF042F2E),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size, size));
    canvas.drawRect(Rect.fromLTWH(0, 0, size, size), bgPaint);

    // توهج مركزي ناعم
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size * 0.48));
    canvas.drawCircle(center, size * 0.48, glowPaint);

    // حلقة هندسية خارجية رفيعة
    final ringPaint = Paint()
      ..color = const Color(0xFFEAB308).withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.012;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: size * 0.84,
          height: size * 0.84,
        ),
        Radius.circular(size * 0.20),
      ),
      ringPaint,
    );
  }

  // 2. حرف K الهندسي باللون الذهبي الملكي المتدرج
  final goldShader = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFDE047), // ذهبي ساطع
      Color(0xFFEAB308), // ذهبي ملكي
      Color(0xFFCA8A04), // ذهبي داكن
    ],
  ).createShader(Rect.fromLTWH(size * 0.22, size * 0.22, size * 0.56, size * 0.56));

  final kPaint = Paint()
    ..shader = goldShader
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = size * 0.082;

  // العمود الرأسي لحرف K
  final leftX = size * 0.34;
  final topY = size * 0.28;
  final bottomY = size * 0.72;
  final midY = size * 0.50;

  canvas.drawLine(Offset(leftX, topY), Offset(leftX, bottomY), kPaint);

  // ذراعا حرف K
  final rightX = size * 0.64;
  final kneeX = size * 0.39;
  final kArmPath = Path()
    ..moveTo(rightX, topY)
    ..lineTo(kneeX, midY)
    ..lineTo(rightX, bottomY);
  canvas.drawPath(kArmPath, kPaint);

  // 3. لمسة رموز الحاسبة المتجهة الدقيقة (+ و =) باللون الزمردي المضيء
  final accentPaint = Paint()
    ..color = const Color(0xFF34D399)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = size * 0.032;

  // رمز (=) صغير أنيق في الزاوية السفلية اليمنى للحرف
  final eqX1 = size * 0.66;
  final eqX2 = size * 0.74;
  canvas.drawLine(
    Offset(eqX1, size * 0.465),
    Offset(eqX2, size * 0.465),
    accentPaint,
  );
  canvas.drawLine(
    Offset(eqX1, size * 0.535),
    Offset(eqX2, size * 0.535),
    accentPaint,
  );

  // نقطة هندسية مضيئة أعلى اليمين
  final dotPaint = Paint()..color = const Color(0xFF10B981);
  canvas.drawCircle(
    Offset(size * 0.72, size * 0.28),
    size * 0.026,
    dotPaint,
  );

  // زخرفة قوس زاوية خفيف
  final arcPaint = Paint()
    ..color = const Color(0xFF10B981).withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = size * 0.015;
  canvas.drawArc(
    Rect.fromCircle(center: center, radius: size * 0.36),
    -math.pi * 0.15,
    math.pi * 0.30,
    false,
    arcPaint,
  );

  final picture = recorder.endRecording();
  final img = await picture.toImage(size.toInt(), size.toInt());
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}