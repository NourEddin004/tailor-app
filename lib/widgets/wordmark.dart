import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';

/// Logo mark: a black rounded square with a saffron stitch line and scissors.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(size * 0.28)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.content_cut_rounded, color: Colors.white, size: size * 0.46),
          PositionedDirectional(
            bottom: size * 0.16,
            child: Row(
              children: List.generate(
                4,
                (_) => Container(
                  width: size * 0.07,
                  height: size * 0.035,
                  margin: EdgeInsets.symmetric(horizontal: size * 0.02),
                  decoration: BoxDecoration(color: Brand.accent, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
