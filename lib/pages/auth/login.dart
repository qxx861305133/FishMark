import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/models/user.dart';
import 'package:FishMark/pages/auth/agreement_page.dart';
import 'package:FishMark/pages/auth/captcha_login.dart';
import 'package:FishMark/pages/home.dart';
import 'package:FishMark/services/one_click_login_service.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 0.1.1 选择登录方式（深蓝海洋背景，暂以渐变替代背景图）
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _loggingIn = false;

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  /// 本机号码一键登录：预取号 → loading 蒙层 → 换 token → 保存会话 → 进首页
  ///
  /// 运营商 SDK 流程见 OneClickLoginService（当前为模拟实现）；
  /// 模拟失败时提示改走「其他手机号登录」。
  Future<void> _oneClickLogin() async {
    if (_loggingIn) return;
    setState(() => _loggingIn = true);
    try {
      final masked = await OneClickLoginService.instance.preGetPhoneNumber();
      if (masked == null) {
        Fluttertoast.showToast(msg: '一键登录不可用，请使用其他手机号登录');
        return;
      }
      final data =
          await OneClickLoginService.instance.quickLogin(masked);
      if (!mounted) return;
      if (data == null) {
        Fluttertoast.showToast(msg: '一键登录失败，请使用其他手机号登录');
        return;
      }
      // 与 CaptchaLoginPage._login 相同的会话保存逻辑
      Global.profile.token = data['token'];
      Global.profile.refreshToken = data['refresh_token'];
      Global.profile.user = User.fromApiUser(data['user']);
      Global.saveProfile();
      if (!mounted) return;
      _goHome();
    } catch (e, st) {
      debugPrint('oneClickLogin error: $e\n$st');
      Fluttertoast.showToast(msg: '一键登录失败，请使用其他手机号登录');
    } finally {
      if (mounted) setState(() => _loggingIn = false);
    }
  }

  /// 本机号码：展示已保存手机号的掩码号，无则用设计稿占位文案
  String get _maskedPhone {
    final mobile = Global.profile.user?.mobile;
    if (mobile != null && mobile.length == 11) {
      return '${mobile.substring(0, 3)} **** ${mobile.substring(7)}';
    }
    return '138 **** 9044';
  }

  @override
  void initState() {
    super.initState();
    // UI 自测钩子：--dart-define=UI_TEST_AUTOLOGIN=1 时自动触发一键登录，验证端到端流程
    if (kUiTestAutoLogin == '1') {
      Future.delayed(const Duration(milliseconds: 1500), _oneClickLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 已登录直接进首页
    if (Global.profile.user?.is_login == true) {
      Future.microtask(_goHome);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            OceanBackgroundBox(
              child: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppLogo(size: 84),
                          SizedBox(height: 52.w),
                          Text(
                            _maskedPhone,
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 16.w),
                          Text(
                            '认证服务由中国移动提供',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                          SizedBox(height: 8.w),
                          Text(
                            '未注册手机号验证通过后自动注册',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: pagePadding),
                      child: Column(
                        children: [
                          // 主按钮：白色胶囊「本机号码一键登录」（点击直接登录）
                          LimeButton(
                            text: '本机号码一键登录',
                            height: 52,
                            fontSize: 16,
                            background: Colors.white,
                            textColor: Constants.INK,
                            onPressed: _oneClickLogin,
                          ),
                          SizedBox(height: 16.w),
                          // 次按钮：透明底白描边「其他手机号登录」
                          Material(
                            color: Colors.transparent,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.7),
                                width: 1.w,
                              ),
                            ),
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CaptchaLoginPage(),
                                  ),
                                );
                              },
                              customBorder: const StadiumBorder(),
                              child: Container(
                                height: 52.w,
                                alignment: Alignment.center,
                                child: Text(
                                  '其他手机号登录',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 44.w),
                          _thirdPartyRow(),
                        ],
                      ),
                    ),
                    SizedBox(height: 52.w),
                    AgreementFooter(
                      textColor: Colors.white.withValues(alpha: 0.7),
                      linkColor: Constants.LIME,
                      onUserAgreement: () {
                        AgreementPage.show(context, title: '用户协议');
                      },
                      onPrivacyAgreement: () {
                        AgreementPage.show(context, title: '隐私政策');
                      },
                    ),
                    SizedBox(height: 28.w),
                  ],
                ),
              ),
            ),
            // 一键登录 loading 蒙层
            if (_loggingIn)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 第三方登录：微信 / Apple ID / Google（蓝湖导出圆底图标）
  Widget _thirdPartyRow() {
    final items = [
      ('微信登录', 'assets/icons/wechat_circle.png'),
      ('Apple ID', 'assets/icons/apple_circle.png'),
      ('Google', 'assets/icons/google_circle.png'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (label, asset) in items)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Fluttertoast.showToast(msg: '演示环境暂不支持'),
            child: Column(
              children: [
                Image.asset(
                  asset,
                  width: 52.w,
                  height: 52.w,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    width: 52.w,
                    height: 52.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.55),
                        width: 1.2.w,
                      ),
                    ),
                    child: Center(
                      child: Icon(RemixIcons.user_smile_fill,
                          size: 26.w, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 12.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
