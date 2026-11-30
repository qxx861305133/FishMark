import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 0.3.1 用户协议 / 0.3.2 隐私政策（底部弹出 sheet）
class AgreementPage extends StatelessWidget {
  final String title;
  final VoidCallback? onConfirm;

  const AgreementPage({super.key, required this.title, this.onConfirm});

  /// 从底部弹出（sheet 形式）
  static void show(
    BuildContext context, {
    required String title,
    VoidCallback? onConfirm,
  }) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        // 遮罩由路由 barrier 提供：固定淡入淡出，不随 sheet 滑动
        barrierColor: Colors.black54,
        barrierDismissible: true,
        pageBuilder: (_, __, ___) => AgreementPage(title: title, onConfirm: onConfirm),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
            child: child,
          );
        },
        reverseTransitionDuration: const Duration(milliseconds: 260),
      ),
    );
  }

  /// 正文段落：每段为 (文本, 是否加粗) 列表，与设计稿文案一致
  static const List<List<(String, bool)>> _userAgreement = [
    [
      ('欢迎使用', false),
      ('“路记”', true),
      ('APP（以下简称“本应用”）。本协议由您与', false),
      ('【运营主体公司全称】', true),
      ('（以下简称“我”或“运营方”）订立，约定您使用本应用及相关服务的权利和义务。', false),
    ],
    [
      ('请在注册、登录或使用服务前阅读本协议，尤其关注涉及个人信息、用户发布内容、付费会员、责任承担及争议解决等条款。您通过主动勾选确认本协议，表示您已阅读并同意本协议；如不同意，可停止注册或使用相关服务。隐私处理事项另见', false),
      ('《路记APP隐私政策》', true),
      ('。', false),
    ],
    [('一、服务内容与适用范围', true)],
    [
      ('1. 本应用面向钓鱼及户外运动爱好者，拟提供鱼获记录、鱼种图鉴、个人装备管理、装备组合、钓点记录与分享、挑战活动、互动交流等服务；部分版本可能提供智能辅助、会员权益或其他功能。实际开放功能以应用内页面为准。', false),
    ],
    [
      ('2. 本应用提供的鱼类识别、钓点资料、天气或其他辅助信息（如有）仅供参考，不构成对安全、鱼种识别准确性、捕获结果或当地法律许可的保证。用户应自行核实实际情况。', false),
    ],
    [
      ('3. 我们可依法对功能进行维护、优化、更新或调整，并按法律要求履行必要告知义务。', false),
    ],
    [('二、账号注册与安全', true)],
    [
      ('1. 您应使用合法、真实且有权使用的信息注册账号，妥善保管登录凭证，不得出售、出借或非法转让账号。', false),
    ],
    [
      ('2. 如发现账号被盗用或异常登录，请通过本协议载明的渠道及时联系我们。我们可根据核实情况采取必要保护措施。', false),
    ],
  ];

  static const List<List<(String, bool)>> _privacyPolicy = [
    [
      ('“路记”', true),
      ('是一款以鱼获记录、鱼种图鉴、装备管理、钓点记录及分享为主要场景的应用。钓点精编坐标、连续活动轨迹等信息一旦泄露，可能暴露您的活动地点与习惯；公开发布鱼获照片还可能包含照片内的位置信息。请在授权和分享前仔细确认。', false),
    ],
    [
      ('本政策说明', false),
      ('【运营主体公司全称】', true),
      ('如何处理个人信息。文中带【】的内容必须根据真实产品、技术架构和运营材料填写；“如提供/如使用”的功能在未上线时应删除相关条款，不得直接作为最终上架版本。', false),
    ],
    [('一、个人处理者及联系方式', true)],
    [('个人信息处理者：【运营主体公司全称】', false)],
    [('注册地址/联系地址：【地址】', false)],
    [('个人信息保护联系邮箱：【邮箱】；联系电话：【电话】', false)],
    [('服务适用范围：路记APP及其明确关联的官方服务。', false)],
    [('二、我们如何收集和使用个人信息', true)],
    [
      ('1. 注册与登录：当您选择注册、登录时，我们可能处理手机号、短信验证结果、账号标识等，用于创建账号、身份核验与安全管理；昵称、头像等由您自主填写的信息用于完善个人主页。若支持第三方登录，我们仅在您授权后接收对应平台提供且为登录所需的信息。', false),
    ],
    [
      ('2. 鱼获记录与鱼种图鉴：当您主动记录鱼获时，我们处理您提交的照片/视频、鱼种、长度、重量、捕获时间、钓点、装备、备注等，用于保存、检索、统计和展示记录；收藏进度、挑战完成情况等根据您的操作生成。若记录设为公开，还将按您选择的范围展示。', false),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final paragraphs =
        title.contains('隐私') ? _privacyPolicy : _userAgreement;
    // 背景透明：黑色遮罩由路由 barrierColor 提供（固定不动），本页只放 sheet
    return Scaffold(
      backgroundColor: Colors.transparent,
      // sheet 固定在底部、直接顶到屏幕底部（不留出底部安全区，避免下缘露出黑色遮罩）
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 88.w),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              SizedBox(height: 28.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Constants.INK,
                ),
              ),
              SizedBox(height: 20.w),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final segments in paragraphs)
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.w),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                for (final (text, bold) in segments)
                                  TextSpan(
                                    text: text,
                                    style: bold
                                        ? TextStyle(
                                            fontSize: 14.sp,
                                            height: 1.7,
                                            fontWeight: FontWeight.w700,
                                            color: Constants.INK,
                                          )
                                        : null,
                                  ),
                              ],
                              style: TextStyle(
                                fontSize: 14.sp,
                                height: 1.7,
                                color: const Color(0xFF333333),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // 底部按钮包 SafeArea，内容不被 Home Indicator 压住
              Padding(
                padding: EdgeInsets.fromLTRB(pagePadding, 8.w, pagePadding, 8.w),
                child: SafeArea(
                  top: false,
                  child: InkButton(
                    text: '我已知晓',
                    onPressed: onConfirm ?? () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
