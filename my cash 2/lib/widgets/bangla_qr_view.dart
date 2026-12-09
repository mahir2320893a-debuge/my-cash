import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/bangla_qr.dart';

class BanglaQrView extends StatelessWidget {
  final String data;
  final double size;
  final Color moduleColor;

  const BanglaQrView({
    Key? key,
    required this.data,
    this.size = 220,
    this.moduleColor = AppColors.primaryDeep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matrix = QrCodeMatrix.encode(data);

    return Container(
      width: size + 28,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primaryBorder, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF006A4E), AppColors.primary],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 15, color: Colors.white),
                SizedBox(width: 5),
                Text(
                  'বাংলা QR  •  Bangla QR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CustomPaint(
            size: Size.square(size),
            painter: _QrPainter(matrix: matrix, color: moduleColor),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrCodeMatrix matrix;
  final Color color;

  const _QrPainter({required this.matrix, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final n = matrix.size;
    final cell = size.width / n;
    final radius = Radius.circular(cell * 0.2);

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (!matrix.modules[r][c]) continue;
        final rect = Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) {
    return oldDelegate.matrix != matrix || oldDelegate.color != color;
  }
}
