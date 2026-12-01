import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/design_data.dart';

/// @desc 1104 设计稿通用 UI 组件

/// 页面水平边距 24
double get pagePadding => 24.w;

/// 查看全部小胶囊按钮
class ViewAllPill extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const ViewAllPill({super.key, this.text = '查看全部', this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26.w,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: Constants.INPUT_BG,
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(fontSize: 12.sp, color: Constants.GRAY),
          ),
        ),
      ),
    );
  }
}

/// 黑色数据条：多列统计（荧光绿图标 + 斜体数字 + 幽灵单位水印 + 标签）
/// stats 项结构：{'value': '128', 'ghost': 'PCS', 'label': '累计渔获'}
class StatsBar extends StatelessWidget {
  final List<Map<String, String>> stats;
  final double height;
  final EdgeInsetsGeometry? margin;

  const StatsBar({
    super.key,
    required this.stats,
    this.height = 90,
    this.margin,
  });

  // 蓝湖导出荧光绿图标（末列为图表 icon，稍矮）
  static const _icons = [
    'assets/icons/fish_sunfish_lime.svg',
    'assets/icons/cm_scale_lime.svg',
    'assets/icons/kg_lime.svg',
    'assets/icons/chart_lime.svg',
  ];
  static const _iconHeights = [18.0, 18.0, 18.0, 16.0];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.w,
      margin: margin ?? EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        children: [
          for (int i = 0; i < stats.length; i++) ...[
            if (i > 0)
              Container(
                width: 1.w,
                height: 56.w,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    _icons[i % _icons.length],
                    width: 18.w,
                    height: _iconHeights[i % _iconHeights.length].w,
                  ),
                  SizedBox(height: 2.w),
                  // 斜体数字 + 幽灵单位水印（水印贴在图标正下方，整体压低）
                  SizedBox(
                    height: 28.w,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          top: -8.w,
                          left: 0,
                          right: 0,
                          child: Text(
                            stats[i]['ghost']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -0.5,
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                        ),
                        Text(
                          stats[i]['value']!,
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.w),
                  Text(
                    stats[i]['label']!,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.white.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 区块标题行：左侧标题 + 右侧查看全部
class SectionRow extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;

  const SectionRow({super.key, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pagePadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: Constants.INK,
            ),
          ),
          ViewAllPill(onTap: onViewAll),
        ],
      ),
    );
  }
}

/// 六边形勋章占位图
class HexMedal extends StatelessWidget {
  final MedalStyle style;
  final double size;

  const HexMedal({super.key, required this.style, this.size = 56});

  static const Map<MedalStyle, List<Color>> _gradients = {
    MedalStyle.bronze: [Color(0xFFE29A5B), Color(0xFF9C5B2B)],
    MedalStyle.silver: [Color(0xFFE8EAEE), Color(0xFFB4BAC4)],
    MedalStyle.gold: [Color(0xFFF7D774), Color(0xFFC9962A)],
    MedalStyle.blue: [Color(0xFF7FB5F5), Color(0xFF2E6BC0)],
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.w,
      height: size.w,
      child: CustomPaint(
        painter: _HexPainter(_gradients[style]!),
        child: Center(
          child: FishIcon(
            size: size * 0.46,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  final List<Color> colors;

  _HexPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(Offset.zero & size);

    Path hexPath(Size s) => Path()
      ..moveTo(s.width * 0.5, 0)
      ..lineTo(s.width, s.height * 0.25)
      ..lineTo(s.width, s.height * 0.75)
      ..lineTo(s.width * 0.5, s.height)
      ..lineTo(0, s.height * 0.75)
      ..lineTo(0, s.height * 0.25)
      ..close();

    final path = hexPath(size);
    canvas.drawPath(path, paint);
    // 内圈描边（勋章立体感）
    canvas.drawPath(
      hexPath(Size(size.width * 0.82, size.height * 0.82)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.022
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _HexPainter oldDelegate) => oldDelegate.colors != colors;
}

/// 小鱼剪影（RemixIcons 无鱼形图标，CustomPaint 近似）
class FishIcon extends StatelessWidget {
  final double size;
  final Color color;

  const FishIcon({super.key, required this.size, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size.w,
      height: size.w * 0.62,
      child: CustomPaint(painter: _FishPainter(color)),
    );
  }
}

class _FishPainter extends CustomPainter {
  final Color color;

  _FishPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    // 身体（椭圆，头朝左）
    canvas.drawOval(Rect.fromLTWH(0, h * 0.14, w * 0.6, h * 0.72), paint);
    // 尾鳍（燕尾三角）
    final tail = Path()
      ..moveTo(w * 0.56, h * 0.5)
      ..lineTo(w * 0.94, h * 0.05)
      ..lineTo(w * 0.78, h * 0.5)
      ..lineTo(w * 0.94, h * 0.95)
      ..close();
    canvas.drawPath(tail, paint);
    // 背鳍
    final fin = Path()
      ..moveTo(w * 0.14, h * 0.2)
      ..quadraticBezierTo(w * 0.32, 0, w * 0.46, h * 0.18)
      ..close();
    canvas.drawPath(fin, paint);
  }

  @override
  bool shouldRepaint(covariant _FishPainter oldDelegate) =>
      oldDelegate.color != color;
}


/// 主按钮：荧光柠檬绿胶囊
class LimeButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final Color? background;
  final Color? textColor;

  const LimeButton({
    super.key,
    required this.text,
    this.onPressed,
    this.height = 44,
    this.fontSize = 16,
    this.background,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? Constants.LIME,
      borderRadius: BorderRadius.circular(height / 2),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height.w,
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize.sp,
              fontWeight: FontWeight.w600,
              color: textColor ?? Constants.INK,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// 次按钮：白底描边胶囊
class GhostButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;

  const GhostButton({
    super.key,
    required this.text,
    this.onPressed,
    this.height = 44,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: StadiumBorder(side: BorderSide(color: const Color(0xFFD9D9D9), width: 1.w)),
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Container(
          height: height.w,
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize.sp,
              fontWeight: FontWeight.w500,
              color: Constants.INK,
            ),
          ),
        ),
      ),
    );
  }
}

/// 黑色胶囊按钮（协议页「我已知晓」）
class InkButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double height;

  const InkButton({super.key, required this.text, this.onPressed, this.height = 48});

  @override
  Widget build(BuildContext context) {
    return LimeButton(
      text: text,
      onPressed: onPressed,
      height: height,
      background: Constants.INK,
      textColor: Colors.white,
    );
  }
}

/// APP Logo：圆角方块 + 小熊钓鱼剪影（默认白底，弹窗内可用荧光绿底）
class AppLogo extends StatelessWidget {
  final double size;
  final Color? background;

  const AppLogo({super.key, this.size = 88, this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: background ?? Colors.white,
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      padding: EdgeInsets.all(size * 0.16),
      child: Image.asset(
        'assets/logo/logo_bear.png',
        fit: BoxFit.contain,
      ),
    );
  }
}

/// 顶部柠檬渐变背景（#EEFFC5 → 白）
class TopGradientBox extends StatelessWidget {
  final Widget child;

  const TopGradientBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.45],
          colors: [Constants.GRAD_TOP, Colors.white],
        ),
      ),
      child: child,
    );
  }
}

/// 深蓝海洋背景（0.1x 登录流程设计稿）：蓝湖导出海洋大图，缺失时渐变兜底
class OceanBackgroundBox extends StatelessWidget {
  final Widget child;

  const OceanBackgroundBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Constants.OCEAN_DEEP, Constants.OCEAN_LIGHT],
        ),
        // 蓝湖导出海洋大图（拼合自 0.1.1/0.2.1/0.4.1 三张设计稿）
        image: DecorationImage(
          image: AssetImage('assets/images/login_bg.png'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      child: child,
    );
  }
}

/// 毛玻璃输入条（深色海洋背景页）：半透明白胶囊 + 白色图标/文字
class GlassInput extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData? prefixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final double height;

  const GlassInput({
    super.key,
    this.controller,
    required this.hint,
    this.prefixIcon,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.onChanged,
    this.readOnly = false,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.w,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        children: [
          if (prefix != null) ...[prefix!, SizedBox(width: 12.w)] else if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 20.w, color: Colors.white),
            SizedBox(width: 12.w),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              onChanged: onChanged,
              readOnly: readOnly,
              style: TextStyle(fontSize: 15.sp, color: Colors.white),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 15.sp,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }
}

/// 圆形返回按钮（荧光绿底、黑色箭头）
class CircleBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color background;

  const CircleBackButton({super.key, this.onTap, this.background = Constants.LIME});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(RemixIcons.arrow_left_s_line, size: 24.w, color: Constants.INK),
      ),
    );
  }
}

/// 底部协议文案：登录即代表您已阅读并同意《用户协议》和《隐私政策》
class AgreementFooter extends StatelessWidget {
  final VoidCallback? onUserAgreement;
  final VoidCallback? onPrivacyAgreement;
  // 深色海洋背景页配色：正文白色半透明、链接荧光绿
  final Color? textColor;
  final Color? linkColor;

  const AgreementFooter({
    super.key,
    this.onUserAgreement,
    this.onPrivacyAgreement,
    this.textColor,
    this.linkColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 12.sp, color: textColor ?? Constants.GRAY),
        children: [
          const TextSpan(text: '登录即代表您已阅读并同意'),
          _linkSpan(context, '《用户协议》', onUserAgreement),
          const TextSpan(text: '和'),
          _linkSpan(context, '《隐私政策》', onPrivacyAgreement),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  TextSpan _linkSpan(BuildContext context, String text, VoidCallback? onTap) {
    return TextSpan(
      text: text,
      style: TextStyle(
        color: linkColor ?? Constants.INK,
        fontWeight: FontWeight.w600,
      ),
      recognizer: onTap == null
          ? null
          : (TapGestureRecognizer()..onTap = onTap),
    );
  }
}

/// 浅灰输入框（#F5F7FB，圆角 12）
class FillInput extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final bool readOnly;

  const FillInput({
    super.key,
    this.controller,
    required this.hint,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.focusNode,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.w,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Constants.INPUT_BG,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 20.w, color: Constants.INK),
            SizedBox(width: 10.w),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              obscureText: obscureText,
              onChanged: onChanged,
              readOnly: readOnly,
              style: TextStyle(fontSize: 15.sp, color: Constants.INK),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 15.sp,
                  color: Constants.GRAY_LIGHT,
                ),
              ),
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }
}
