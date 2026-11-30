import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/models/user.dart';
import 'package:FishMark/pages/auth/agreement_page.dart';
import 'package:FishMark/pages/auth/profile_setup.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 0.2.1 验证码登录（手机号 + 短信验证码）
class CaptchaLoginPage extends StatefulWidget {
  const CaptchaLoginPage({super.key});

  @override
  State<CaptchaLoginPage> createState() => _CaptchaLoginPageState();
}

class _CaptchaLoginPageState extends State<CaptchaLoginPage> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _captchaController = TextEditingController();
  Timer? _timer;
  int _countdown = 0;
  bool _loading = false;

  @override
  void dispose() {
    _timer?.cancel();
    _mobileController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  // 获取验证码：POST send_sms → 60s 倒计时
  Future<void> _sendCode() async {
    if (_countdown > 0 || _loading) return;
    final phone = _mobileController.text.trim();
    if (phone.length != 11) {
      Fluttertoast.showToast(msg: '请输入正确的手机号');
      return;
    }
    try {
      final result = await Api().post('send_sms', data: {'phone': phone});
      if (!mounted) return;
      Fluttertoast.showToast(msg: result['message'] ?? '验证码已发送');
      if (result['success'] == true) {
        setState(() => _countdown = 60);
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) return timer.cancel();
          setState(() => _countdown--);
          if (_countdown <= 0) timer.cancel();
        });
      }
    } catch (e) {
      LogUtil.e('发送验证码失败: $e');
      if (!mounted) return;
      Fluttertoast.showToast(msg: '$e'.replaceAll('Exception: ', ''));
    }
  }

  // 登录：POST sms_login → 保存会话 → 完善基础信息页
  Future<void> _login() async {
    if (_loading) return;
    final phone = _mobileController.text.trim();
    final code = _captchaController.text.trim();
    if (phone.length != 11) {
      Fluttertoast.showToast(msg: '请输入正确的手机号');
      return;
    }
    if (code.isEmpty) {
      Fluttertoast.showToast(msg: '请输入验证码');
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await Api().post('sms_login', data: {
        'phone': phone,
        'code': code,
      });
      if (!mounted) return;
      final data = result['data'];
      if (result['success'] == true && data != null) {
        final user = data['user'];
        Global.profile.token = data['access_token'] ?? data['token'];
        Global.profile.refreshToken = data['refresh_token'];
        Global.profile.user = User.fromApiUser(user, phone: phone);
        Global.saveProfile();
        Fluttertoast.showToast(msg: '登录成功');
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ProfileSetupPage()),
          (route) => false,
        );
      } else {
        Fluttertoast.showToast(msg: result['message'] ?? '登录失败，请稍后再试');
      }
    } catch (e) {
      LogUtil.e('登录失败: $e');
      if (!mounted) return;
      if (_isNetworkError(e)) {
        // 真机 API 不通（连接失败/超时）时降级为本地演示模式，保证能进入主界面
        _enterDemoMode();
      } else {
        Fluttertoast.showToast(msg: '$e'.replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// 网络类异常判断：连接失败 / 超时等
  bool _isNetworkError(Object e) {
    if (e is SocketException || e is TimeoutException) return true;
    final msg = '$e';
    return msg.contains('网络请求失败') ||
        msg.contains('SocketException') ||
        msg.contains('Connection refused') ||
        msg.contains('Connection timed out') ||
        msg.contains('TimeoutException') ||
        msg.contains('Failed host lookup') ||
        msg.contains('Network is unreachable');
  }

  /// 演示模式：构造本地 mock 会话，走完整登录后流程
  void _enterDemoMode() {
    final phone = _mobileController.text.trim();
    Global.profile.token = 'mock_token';
    Global.profile.user = User(
      is_login: true,
      nickname: '路亚新手',
      mobile: phone,
      account: phone,
    );
    Global.saveProfile();
    Fluttertoast.showToast(msg: '网络异常，已进入演示模式');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ProfileSetupPage()),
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
                // 返回：半透明白圆角方块 + 白色箭头
                Padding(
                  padding: EdgeInsets.all(pagePadding),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(
                        RemixIcons.arrow_left_s_line,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.w),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Hi ',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: '欢迎来到路记',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.w),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: Text(
                    '未注册手机号验证通过后自动注册',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                SizedBox(height: 56.w),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pagePadding),
                  child: Column(
                    children: [
                      // 手机号：+86 前缀（国际区号下拉暂仅支持中国大陆）
                      GlassInput(
                        controller: _mobileController,
                        hint: '请输入手机号',
                        keyboardType: TextInputType.phone,
                        prefix: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              RemixIcons.smartphone_line,
                              size: 20.w,
                              color: Colors.white,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              '+86',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              RemixIcons.arrow_down_s_fill,
                              size: 14.w,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.w),
                      // 验证码 + 「获取验证码」（设计稿：输入框内右侧纯白加粗文字，无背景胶囊）
                      GlassInput(
                        controller: _captchaController,
                        hint: '请输入验证码',
                        keyboardType: TextInputType.number,
                        prefixIcon: RemixIcons.shield_keyhole_line,
                        suffix: GestureDetector(
                          onTap: _sendCode,
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: EdgeInsets.only(left: 10.w),
                            child: Text(
                              _countdown > 0 ? '${_countdown}s后重试' : '获取验证码',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: _countdown > 0
                                    ? Colors.white.withValues(alpha: 0.6)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 64.w),
                      // 登录：白色胶囊大按钮
                      LimeButton(
                        text: _loading ? '登录中...' : '登录',
                        height: 52,
                        fontSize: 17,
                        background: Colors.white,
                        textColor: Constants.INK,
                        onPressed: _login,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Center(
                  child: AgreementFooter(
                    textColor: Colors.white.withValues(alpha: 0.7),
                    linkColor: Constants.LIME,
                    onUserAgreement: () {
                      AgreementPage.show(context, title: '用户协议');
                    },
                    onPrivacyAgreement: () {
                      AgreementPage.show(context, title: '隐私政策');
                    },
                  ),
                ),
                SizedBox(height: 28.w),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
