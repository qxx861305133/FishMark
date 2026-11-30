import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/pages/report/catch_capture_page.dart';
import 'package:FishMark/widgets/ui_kit.dart';
import 'package:FishMark/pages/report/gear_add_page.dart';
import 'package:FishMark/pages/upload/ai_fish_capture_page.dart';
import 'package:FishMark/pages/upload/spot_map_page.dart';

/// @desc 3.1 上传：渔获 / 钓点 / 装备入口（2×2 卡片网格）
class PublishSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      isScrollControlled: true,
      builder: (_) => const _PublishSheetBody(),
    );
  }
}

class _PublishSheetBody extends StatelessWidget {
  const _PublishSheetBody();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(pagePadding, 0, pagePadding, 96.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _SheetCard(
                    label: 'AI识鱼',
                    icon: RemixIcons.scan_2_line,
                    highlight: true,
                    onTap: () => _push(context, const AiFishCapturePage()),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: _SheetCard(
                    label: '渔获记录',
                    icon: Icons.set_meal_outlined, // remixicon 无鱼形图标，取最接近的鱼形
                    onTap: () => _push(context, const CatchCapturePage()),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.w),
            Row(
              children: [
                Expanded(
                  child: _SheetCard(
                    label: '钓点上传',
                    icon: RemixIcons.map_pin_2_line,
                    onTap: () => _push(context, const SpotMapPage()),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: _SheetCard(
                    label: '装备上传',
                    icon: RemixIcons.briefcase_line,
                    onTap: () => _push(context, const GearAddPage()),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.w),
            // 关闭按钮：荧光绿圆形
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 52.w,
                height: 52.w,
                decoration: const BoxDecoration(
                  color: Constants.LIME,
                  shape: BoxShape.circle,
                ),
                child: Icon(RemixIcons.close_line, size: 26.w, color: Constants.INK),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 关闭面板后跳转对应页面
  void _push(BuildContext context, Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

/// 面板入口卡片：首项荧光绿，其余白色；图标居上、文字居下
class _SheetCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool highlight;
  final VoidCallback onTap;

  const _SheetCard({
    required this.label,
    required this.icon,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 190.w,
        decoration: BoxDecoration(
          color: highlight ? Constants.LIME : Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24.w,
              offset: Offset(0, 8.w),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 44.w, color: Constants.INK),
            SizedBox(height: 18.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: Constants.INK,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
