import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';

/// @desc 5.3.5 通知设置
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  // 开关状态（mock，与设计稿一致：系统消息关 / 活动消息开）
  final Map<String, bool> _switches = {
    'system': false, // 系统消息
    'activity': true, // 活动消息
  };

  String _title(String key) {
    switch (key) {
      case 'system':
        return Global.t('系统消息', 'System messages');
      default:
        return Global.t('活动消息', 'Activity messages');
    }
  }

  String _subtitle(String key) {
    switch (key) {
      case 'system':
        return Global.t('平台公告、评论点赞等系统通知', 'Announcements, likes and comments');
      default:
        return Global.t('平台活动提醒通知', 'Event reminder notifications');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Constants.INPUT_BG,
        appBar: _buildAppBar(context),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 17.w, 16.w, 40.w),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Column(
                children: List.generate(_switches.length, (index) {
                  final key = _switches.keys.elementAt(index);
                  return Column(
                    children: [
                      _buildSwitchRow(key),
                      if (index != _switches.length - 1)
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w),
                          height: 0.5.w,
                          color: const Color(0xFFEFEFEF),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 顶部导航（底色与页面一致）
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final double statusBar = MediaQuery.of(context).padding.top;
    return PreferredSize(
      preferredSize: Size.fromHeight(statusBar + 44.w),
      child: Container(
        color: Constants.INPUT_BG,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 44.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  Global.t('通知设置', 'Notifications'),
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: Constants.INK,
                  ),
                ),
                Positioned(
                  left: 10.w,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      RemixIcons.arrow_left_s_line,
                      size: 26.w,
                      color: Constants.INK,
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

  // 开关行：标题 + 副标题 + iOS 风格开关（开启为荧光绿）
  Widget _buildSwitchRow(String key) {
    return InkWell(
      onTap: () => setState(() => _switches[key] = !_switches[key]!),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(key),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 6.w),
                  Text(
                    _subtitle(key),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Constants.GRAY_LIGHT,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Transform.scale(
              scale: 0.8, // 1.0 为原始大小，0.8 即缩小到 80%
              child: CupertinoSwitch(
                value: _switches[key]!,
                activeTrackColor: Constants.LIME,
                onChanged: (value) => setState(() => _switches[key] = value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
