import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/pages/auth/captcha_login.dart';
import 'package:FishMark/pages/auth/login.dart';
import 'package:FishMark/pages/auth/profile_setup.dart';
import 'package:FishMark/pages/explore/fish_species_list.dart';
import 'package:FishMark/pages/footer/explore_tab.dart';
import 'package:FishMark/pages/home.dart';
import 'package:FishMark/pages/gear/gear_library.dart';
import 'package:FishMark/pages/gear/gear_page.dart';
import 'package:FishMark/pages/medal/medal_detail_page.dart';
import 'package:FishMark/pages/medal/medal_list_page.dart';
import 'package:FishMark/pages/mine/about_page.dart';
import 'package:FishMark/pages/mine/language_settings_page.dart';
import 'package:FishMark/pages/mine/more_settings_page.dart';
import 'package:FishMark/pages/gear/article_detail_page.dart';
import 'package:FishMark/pages/notification/notification_page.dart';
import 'package:FishMark/pages/report/catch_detail_page.dart';
import 'package:FishMark/pages/splash_gate.dart';
import 'package:FishMark/pages/subscription/subscription.dart';
import 'package:FishMark/pages/upload/spot_info_page.dart';
import 'package:FishMark/pages/upload/spot_map_page.dart';
import 'package:FishMark/provider/profile.dart';
import 'package:FishMark/provider/tab_provider.dart';
import 'package:FishMark/utils/wechat_share_util.dart';
import 'dart:async';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 强制等待初始化完成
  await Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    Global.init(), // 仅做不需授权的初始化
  ]);

  runApp(const MyApp());

  // 注册微信分享（fluwx，非阻塞；未安装微信时分享走模拟提示）
  WechatShareUtil.ensureRegistered();

  FlutterError.onError = (details) {
    LogUtil.v('❌ 全局异常: ${details.exception}');
    FlutterError.presentError(details); // 确保异常被处理
    debugPrint("📍 Stack Trace: ${details.stack}");
  };

  // Android 状态栏透明
  if (Platform.isAndroid) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
  }
}

/// APP入口 Widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // 390宽设计稿基准（1170px@3x，.w/.sp 数值按 390 标注换算）
      designSize: const Size(390, 884),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => TabProvider()),
            ChangeNotifierProvider(create: (_) => UserNotifier()),
          ],
          child: Builder(
            builder: (BuildContext context) {
              return _buildMaterialApp(context);
            },
          ),
        );
      },
    );
  }
}

Widget _buildMaterialApp(BuildContext context) {
  return MaterialApp(
    theme: Global.themes['light']!.copyWith(
      splashColor: Colors.transparent,
    ),
    title: '路记',
    navigatorKey: Global.navigatorKey,
    home: _uiTestOverride() ?? const SplashGate(),
    debugShowCheckedModeBanner: false,
  );
}

/// UI 自测用：--dart-define=UI_TEST=<route|tour> 直接打开指定页面（SIMCTL_CHILD 环境变量在当前工具链下不可靠，故用编译期注入）
Widget? _uiTestOverride() {
  final t = kUiTest.isNotEmpty ? kUiTest : Platform.environment['UI_TEST'];
  switch (t) {
    case 'login':
      return const LoginPage();
    case 'captcha':
      return const CaptchaLoginPage();
    case 'profileSetup':
      return const ProfileSetupPage();
    case 'explore':
      return const ExploreTab();
    case 'exploreDetail':
      // 完整 HomePage（含悬浮 tab）直接进探索 tab(1)，并自动打开钓点详情，验证 tab 显隐
      return const HomePage(tabIndex: 1);
    case 'gearTab':
      // 完整 HomePage 直接进装备 tab(2)，验证装备大厅布局
      return const HomePage(tabIndex: 2);
    case 'fishSpecies':
      return const FishSpeciesListPage();
    case 'gearLibrary':
      return const GearLibraryPage();
    case 'gearPage':
      return const GearPage();
    case 'subscription':
      return const SubscriptionPage();
    case 'medalList':
      return const MedalListPage();
    case 'medalDetail':
      return MedalDetailPage(challenge: DesignData.medalGrid.first);
    case 'notification':
      return const NotificationPage();
    case 'moreSettings':
      return const MoreSettingsPage();
    case 'about':
      return const AboutPage();
    case 'spotInfo':
      return const SpotInfoPage();
    case 'spotUpload':
      return const SpotMapPage();
    case 'languageSettings':
      return const LanguageSettingsPage();
    case 'articleDetail':
      return const ArticleDetailPage();
    case 'catchDetail':
      return const CatchDetailPage();
    case 'tour':
      return const _UiTestTour();
    default:
      return null;
  }
}

/// UI 自测巡游器：每 8 秒切换一个页面，供截图自测（TODO: 验证后删除）
class _UiTestTour extends StatefulWidget {
  const _UiTestTour();

  @override
  State<_UiTestTour> createState() => _UiTestTourState();
}

class _UiTestTourState extends State<_UiTestTour> {
  static final List<Widget Function()> _pages = [
    () => const LoginPage(),
    () => const CaptchaLoginPage(),
    () => const ProfileSetupPage(),
    () => const ExploreTab(),
    () => const FishSpeciesListPage(),
    () => const GearLibraryPage(),
    () => const GearPage(),
    () => const SubscriptionPage(),
    () => const MedalListPage(),
    () => MedalDetailPage(challenge: DesignData.medalGrid.first),
    () => const NotificationPage(),
    () => const MoreSettingsPage(),
    () => const LanguageSettingsPage(),
    () => const ArticleDetailPage(),
    () => const AboutPage(),
    () => const CatchDetailPage(),
    () => const SpotInfoPage(),
  ];

  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 8), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_i < _pages.length - 1) {
        setState(() => _i++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _pages[_i]();
}

// Must be top-level function
dynamic _parseAndDecode(String response) {
  return jsonDecode(response);
}

Future<dynamic> parseJson(String text) {
  return compute(_parseAndDecode, text);
}
