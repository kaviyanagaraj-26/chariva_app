import 'dart:math' as math;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class HeritageBackground extends StatelessWidget {
  const HeritageBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isLight
              ? const [Color(0xFFFFF8EF), Color(0xFFFBEBD6), Color(0xFFF8F1E8)]
              : const [Color(0xFF1A1411), Color(0xFF241A14), Color(0xFF1A1411)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MandalaPainter(isLight: isLight))),
          child,
        ],
      ),
    );
  }
}

class _MandalaPainter extends CustomPainter {
  _MandalaPainter({required this.isLight});
  final bool isLight;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = (isLight ? const Color(0xFFD4A017) : const Color(0xFFD4A017)).withValues(alpha: isLight ? 0.08 : 0.06);
    void mandala(Offset c, double r) {
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(c, r + i * r * 0.28, paint);
      }
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        canvas.drawLine(c + Offset(math.cos(a) * r * 0.4, math.sin(a) * r * 0.4),
            c + Offset(math.cos(a) * r * 1.6, math.sin(a) * r * 1.6), paint);
      }
    }
    mandala(Offset(size.width * 0.9, size.height * 0.12), 48);
    mandala(Offset(size.width * 0.08, size.height * 0.82), 56);
    mandala(Offset(size.width * 0.85, size.height * 0.78), 34);
  }
  @override
  bool shouldRepaint(covariant _MandalaPainter old) => old.isLight != isLight;
}

class CharacterImage extends StatelessWidget {
  const CharacterImage({super.key, required this.image, this.size = 64, this.fallbackIcon = Icons.auto_stories});
  final String image;
  final double size;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) return Icon(fallbackIcon, size: size * 0.6, color: const Color(0xFF7A1F2B));
    final name = image.split('/').last;
    return SvgPicture.asset(
      'assets/images/$name',
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholderBuilder: (_) => Icon(fallbackIcon, size: size * 0.6, color: const Color(0xFFB45309)),
    );
  }
}

class StoryArt extends StatelessWidget {
  const StoryArt({super.key, required this.culture, required this.characterImage, this.height = 120});
  final String culture;
  final String characterImage;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = _palette(culture);
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(
        children: [
          Positioned(right: -10, bottom: -10, child: Icon(Icons.auto_stories, size: height * 0.9, color: Colors.white.withValues(alpha: 0.12))),
          Positioned(left: 12, top: 10, child: Icon(_cultureIcon(culture), color: Colors.white.withValues(alpha: 0.25), size: 28)),
          Center(child: CharacterImage(image: characterImage, size: height * 0.55, fallbackIcon: Icons.menu_book)),
          Positioned(
            left: 10, bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(10)),
              child: Text(culture, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  static List<Color> _palette(String culture) {
    switch (culture) {
      case 'Ramayana': return const [Color(0xFFB45309), Color(0xFF7A1F2B)];
      case 'Mahabharata': return const [Color(0xFF8B5E1A), Color(0xFF4A2C2A)];
      case 'Greek Mythology': return const [Color(0xFF355C7D), Color(0xFF6C5B7B)];
      case 'Japanese Mythology': return const [Color(0xFFB23A48), Color(0xFFE88A1A)];
      case 'West African Folklore': return const [Color(0xFF1F6F5C), Color(0xFF8B5E1A)];
      case 'Malay Folklore': return const [Color(0xFF0F766E), Color(0xFFB45309)];
      case 'Indonesian Folklore': return const [Color(0xFF7A4A1F), Color(0xFFD97706)];
      default: return const [Color(0xFFB45309), Color(0xFF7A1F2B)];
    }
  }

  static IconData _cultureIcon(String culture) {
    switch (culture) {
      case 'Ramayana':
      case 'Mahabharata': return Icons.temple_hindu_outlined;
      case 'Greek Mythology': return Icons.account_balance_outlined;
      case 'Japanese Mythology': return Icons.wb_sunny_outlined;
      default: return Icons.public_outlined;
    }
  }
}
