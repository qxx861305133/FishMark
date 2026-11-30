import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 1.2.3 获得徽章（全屏模糊遮罩弹窗：桂冠标题 + 发光勋章 + 领取按钮）
class MedalAchievedSheet extends StatelessWidget {
  final String title;
  final String goal;

  const MedalAchievedSheet({
    super.key,
    this.title = '精准猎手挑战',
    this.goal = '125',
  });

  static void show(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => const MedalAchievedSheet(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          alignment: Alignment.center,
          padding: EdgeInsets.only(bottom: 60.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题：桂冠 + 恭喜您获得新徽章
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _Laurel(),
                  SizedBox(width: 10.w),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '恭喜您获得',
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: '新徽章',
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [Color(0xFFF7D774), Color(0xFFC9962A)],
                              ).createShader(const Rect.fromLTWH(0, 0, 120, 40)),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(width: 10.w),
                const _Laurel(flipped: true),
              ],
            ),
            SizedBox(height: 52.w),
            // 发光勋章
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF7D774).withValues(alpha: 0.45),
                    blurRadius: 46.w,
                    spreadRadius: 6.w,
                  ),
                ],
              ),
              child: HexMedal(style: MedalStyle.gold, size: 150),
            ),
            SizedBox(height: 44.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.w),
            Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 13.sp, color: Colors.white60),
                children: [
                  const TextSpan(text: '解锁条件 '),
                  TextSpan(
                    text: goal,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const TextSpan(text: ' 条马口鱼'),
                ],
              ),
            ),
            SizedBox(height: 44.w),
            SizedBox(
              width: 220.w,
              child: LimeButton(
                text: '领取徽章',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 桂冠枝叶（RemixIcons 无对应图标，CustomPaint 近似）
class _Laurel extends StatelessWidget {
  final bool flipped;

  const _Laurel({this.flipped = false});

  @override
  Widget build(BuildContext context) {
    const size = 26.0;
    final widget = SizedBox(
      width: size.w,
      height: size.w,
      child: CustomPaint(
        painter: _LaurelPainter(Colors.white.withValues(alpha: 0.75)),
      ),
    );
    if (!flipped) return widget;
    return Transform.flip(flipX: true, child: widget);
  }
}

class _LaurelPainter extends CustomPainter {
  final Color color;

  _LaurelPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 主茎：弧线
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.92, h * 0.95)
        ..quadraticBezierTo(w * 0.05, h * 0.8, w * 0.32, h * 0.08),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );

    // 叶片
    void leaf(Offset c, double angle) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.34,
          height: w * 0.16,
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }

    leaf(Offset(w * 0.62, h * 0.2), -0.9);
    leaf(Offset(w * 0.34, h * 0.45), -1.25);
    leaf(Offset(w * 0.36, h * 0.72), -1.6);
  }

  @override
  bool shouldRepaint(covariant _LaurelPainter oldDelegate) =>
      oldDelegate.color != color;
}
