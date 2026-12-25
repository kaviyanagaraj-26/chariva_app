import 'package:material_ui/material_ui.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.characterCount, required this.cultureCount});
  final int characterCount;
  final int cultureCount;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 500;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF7A1F2B), Color(0xFFB45309), Color(0xFFD4A017)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: const Color(0xFF7A1F2B).withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(right: -20, top: -20, child: _ring(140)),
          Positioned(right: 50, bottom: -30, child: _ring(100)),
          Positioned(left: -30, bottom: -20, child: Icon(Icons.temple_hindu, size: 140, color: Colors.white.withValues(alpha: 0.07))),
          Padding(
            padding: EdgeInsets.all(compact ? 18 : 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.auto_awesome, color: Color(0xFFFFE7A3), size: 14),
                          SizedBox(width: 6),
                          Text('CULTURE & HERITAGE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      const Text('CHARIVA', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1)),
                      const SizedBox(height: 8),
                      Text('Traditional Story Characters', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.45)),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        _Badge(icon: Icons.person_outline, label: '$characterCount Legends'),
                        _Badge(icon: Icons.public_outlined, label: '$cultureCount traditions'),
                        const _Badge(icon: Icons.menu_book_outlined, label: 'Epic stories'),
                      ]),
                    ],
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12), border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 2)),
                    child: const Icon(Icons.auto_stories, color: Colors.white, size: 52),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring(double size) => Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.5)));
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withValues(alpha: 0.12))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
