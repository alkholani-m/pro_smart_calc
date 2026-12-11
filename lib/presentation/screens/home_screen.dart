import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/calculator_provider.dart';
import 'calculator_screen.dart';
import 'converter_screen.dart';
import 'programmer_screen.dart';
import 'settings_screen.dart';
import 'vault_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    CalculatorScreen(),
    ConverterScreen(),
    ProgrammerScreen(),
    SettingsScreen(),
  ];

  final List<String> _titles = const [
    'KAWLANI',
    'محول الوحدات',
    'حاسبة المبرمجين',
    'الإعدادات',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final calcProvider = context.read<CalculatorProvider>();
      calcProvider.onVaultUnlocked = () {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VaultScreen()),
        );
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // أيقونة هندسية متجهة احترافية
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _KawlaniLogoPainter(
                  strokeColor: theme.colorScheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // اسم KAWLANI بخط مائل احترافي مدمج مع الشعار
            Directionality(
              textDirection: TextDirection.ltr,
              child: _currentIndex == 0
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'KAWLANI',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 1.1,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      _titles[_currentIndex],
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.07),
            ),
          ),
        ),
        child: NavigationBar(
          height: 66,
          selectedIndex: _currentIndex,
          backgroundColor: Colors.transparent,
          elevation: 0,
          indicatorColor: primary.withValues(alpha: 0.16),
          onDestinationSelected: (idx) {
            setState(() => _currentIndex = idx);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.calculate_outlined, size: 22),
              selectedIcon:
                  Icon(Icons.calculate_rounded, size: 22, color: primary),
              label: 'الحاسبة',
            ),
            NavigationDestination(
              icon: const Icon(Icons.swap_horiz_rounded, size: 22),
              selectedIcon:
                  Icon(Icons.swap_horiz_rounded, size: 22, color: primary),
              label: 'الوحدات',
            ),
            NavigationDestination(
              icon: const Icon(Icons.code_rounded, size: 22),
              selectedIcon: Icon(Icons.code_rounded, size: 22, color: primary),
              label: 'المبرمج',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined, size: 22),
              selectedIcon:
                  Icon(Icons.settings_rounded, size: 22, color: primary),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}

class _KawlaniLogoPainter extends CustomPainter {
  final Color strokeColor;

  const _KawlaniLogoPainter({required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final kPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // حرف K مائل ديناميكي
    canvas.drawLine(
      Offset(w * 0.34, h * 0.26),
      Offset(w * 0.28, h * 0.74),
      kPaint,
    );
    final arm = Path()
      ..moveTo(w * 0.62, h * 0.26)
      ..lineTo(w * 0.33, h * 0.50)
      ..lineTo(w * 0.56, h * 0.74);
    canvas.drawPath(arm, kPaint);

    // رمز (=) مدمج في يمين الشعار
    final eqPaint = Paint()
      ..color = strokeColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.64, h * 0.45),
      Offset(w * 0.78, h * 0.45),
      eqPaint,
    );
    canvas.drawLine(
      Offset(w * 0.62, h * 0.55),
      Offset(w * 0.76, h * 0.55),
      eqPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _KawlaniLogoPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor;
}