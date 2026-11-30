import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/mock/mine_data.dart';
import 'package:FishMark/pages/home.dart';
import 'package:FishMark/utils/location_permission_util.dart';
import 'package:FishMark/utils/media_picker_util.dart';
import 'package:FishMark/utils/tdt_api.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 0.4.1 基础信息（登录后完善昵称/头像/位置，均接真实交互）
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String? _avatarPath;
  bool _uploadingAvatar = false;
  bool _locating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // 更换头像：相册选图 → 本地预览（头像上传端点待服务端上线后接入）
  Future<void> _changeAvatar() async {
    if (_uploadingAvatar) return;
    final file = await MediaPickerUtil.pickSingleImage(context);
    if (!mounted || file == null) return;
    setState(() {
      _avatarPath = file.path;
      _uploadingAvatar = false;
    });
    // TODO: 图片上传端点待服务端上线后接入，届时上传照片换取 avatar_asset_id 并 PUT /users/me
  }

  // 定位获取所在地：定位权限 → 当前坐标 → 天地图逆地理编码
  Future<void> _pickLocation() async {
    if (_locating) return;
    final ok = await ensureLocationPermission(context);
    if (!ok || !mounted) return;
    setState(() => _locating = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final text = await TdtApi.reverseGeocode(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        if (text != null && text.isNotEmpty) {
          _locationController.text = text;
        }
      });
    } catch (e) {
      LogUtil.e('获取定位失败: $e');
      if (mounted) Fluttertoast.showToast(msg: '定位失败，请检查定位权限');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  // 确认：保存昵称 → PUT /users/me（所在地字段服务端暂未提供，仅本地保留）
  Future<void> _confirm() async {
    final nickname = _nameController.text.trim();
    try {
      await Api().put('user_update', data: {
        if (nickname.isNotEmpty) 'nickname': nickname,
      });
    } catch (e) {
      LogUtil.e('资料保存失败: $e');
    }
    if (!mounted) return;
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: OceanBackgroundBox(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 右上角跳过：半透明白胶囊
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(pagePadding),
                    child: GestureDetector(
                      onTap: _goHome,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 18.w, vertical: 8.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Text(
                          Global.t('跳过', 'Skip'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                // 头像：白色虚线圆环 + 荧光绿相机角标（点击更换）
                Center(child: _buildAvatar()),
                const Spacer(flex: 2),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: Column(
                    children: [
                      GlassInput(
                        controller: _nameController,
                        hint: Global.t('请输入您的昵称', 'Enter your nickname'),
                      ),
                      SizedBox(height: 16.w),
                      // 所在地（点击定位）
                      GestureDetector(
                        onTap: _pickLocation,
                        child: GlassInput(
                          readOnly: true,
                          controller: _locationController,
                          hint: Global.t('请选择您的位置', 'Select your location'),
                          suffix: Padding(
                            padding: EdgeInsets.only(left: 10.w),
                            child: Icon(
                              RemixIcons.map_pin_2_fill,
                              size: 20.w,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                // 确定：白色胶囊大按钮
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: LimeButton(
                    text: Global.t('确定', 'Confirm'),
                    height: 52,
                    fontSize: 16,
                    background: Colors.white,
                    textColor: Constants.INK,
                    onPressed: _confirm,
                  ),
                ),
                SizedBox(height: 24.w),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return GestureDetector(
      onTap: _changeAvatar,
      child: SizedBox(
        width: 124.w,
        height: 124.w,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // 白色虚线圆环
            CustomPaint(
              size: Size(124.w, 124.w),
              painter: _DashedCirclePainter(
                color: Colors.white.withValues(alpha: 0.9),
                strokeWidth: 1.5.w,
              ),
            ),
            // 头像
            ClipOval(
              child: _avatarPath != null
                  ? Image.file(
                      File(_avatarPath!),
                      width: 96.w,
                      height: 96.w,
                      fit: BoxFit.cover,
                    )
                  : NetImage(
                      url: MineData.user.avatar,
                      width: 96.w,
                      height: 96.w,
                      borderRadius: 48.w,
                    ),
            ),
            // 荧光绿相机角标
            Positioned(
              right: 0,
              bottom: 6.w,
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: Constants.LIME,
                  shape: BoxShape.circle,
                ),
                child: _uploadingAvatar
                    ? Padding(
                        padding: EdgeInsets.all(10.w),
                        child: const CircularProgressIndicator(
                            strokeWidth: 1.5),
                      )
                    : Icon(
                        RemixIcons.camera_fill,
                        size: 20.w,
                        color: Constants.INK,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 白色虚线圆环
class _DashedCirclePainter extends CustomPainter {
  static const double dashWidth = 5;
  static const double dashGap = 4;

  final Color color;
  final double strokeWidth;

  _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final circumference = 2 * 3.14159265 * radius;
    final count = circumference / (dashWidth + dashGap);
    final sweep = (dashWidth / circumference) * 2 * 3.14159265;
    final step = 2 * 3.14159265 / count;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * step,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
