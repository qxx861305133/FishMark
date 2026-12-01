import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/pages/auth/agreement_page.dart';
import 'package:FishMark/pages/mine/version_update_dialog.dart';

/// @desc 5.3.7 关于路记（整页水面照片背景 + Logo + 深色操作卡）
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // 整页背景照片（蓝色水面，对照设计稿）
            Positioned.fill(
              child: Image.asset(
                'assets/images/water_bg.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            // 轻微压暗，保证白色文字可读
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.18)),
            ),
            // 内容
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 顶部导航：白色返回 + 居中标题
                  SizedBox(
                    height: 44.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          Global.t('关于路记', 'About'),
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          left: 12.w,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              RemixIcons.arrow_left_s_line,
                              size: 26.w,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Logo：白色圆角方形 + 黑熊钓鱼图案（对照设计稿）
                  SizedBox(height: 64.w),
                  Center(
                    child: Container(
                      width: 96.w,
                      height: 96.w,
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Image.asset(
                        'assets/logo/logo_bear.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.w),
                  Center(
                    child: Text(
                      Constants.APP_NAME,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 10.w),
                  Center(
                    child: Text(
                      Global.t(
                        '记录每一次出钓 · 遇见更大的水域',
                        'Record every trip · Meet bigger waters',
                      ),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.w),
                  // 深色半透明操作卡
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: _buildActionCard(context),
                  ),

                  const Spacer(),
                  // 备案号
                  Center(
                    child: Text(
                      'APP备案号 浙ICP备2023004716号',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.w),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 深色半透明操作卡：检测更新 / 服务协议
  Widget _buildActionCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Column(
        children: [
          _buildRow(
            Global.t('检测更新', 'Check Updates'),
            Global.t('版本号 2.1.1', 'Version 2.1.1'),
            onTap: () => showDialog(
              context: context,
              barrierColor: Colors.black54,
              builder: (_) => const VersionUpdateDialog(),
            ),
          ),
          Container(
            margin: EdgeInsets.only(left: 16.w),
            height: 0.5.w,
            color: Colors.white.withValues(alpha: 0.14),
          ),
          _buildRow(
            Global.t('服务协议', 'Terms of Service'),
            null,
            onTap: () => AgreementPage.show(context, title: '用户协议'),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String? value, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            if (value != null) ...[
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: Colors.white.withValues(alpha: 0.70),
                ),
              ),
              SizedBox(width: 6.w),
            ],
            Icon(
              RemixIcons.arrow_right_s_line,
              size: 20.w,
              color: Colors.white.withValues(alpha: 0.70),
            ),
          ],
        ),
      ),
    );
  }
}
