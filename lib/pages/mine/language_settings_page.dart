import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';

/// @desc 5.3.4 语言设置
class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  // 语言选项：code 与 Global.lang 对应
  static const List<(String, String)> _options = [
    ('zh', '中文（简体）'),
    ('en', 'English'),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Constants.INPUT_BG,
        appBar: _buildAppBar(context),
        body: ListView(
          padding: EdgeInsets.fromLTRB(12.w, 12.w, 12.w, 40.w),
          children: [_buildCard()],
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
                  Global.t('语言设置', 'Language'),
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
                    icon: Icon(RemixIcons.arrow_left_s_line,
                        size: 26.w, color: Constants.INK),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 语言选项卡片
  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: List.generate(_options.length, (index) {
          return Column(
            children: [
              _buildRow(_options[index]),
              if (index != _options.length - 1)
                Container(
                  margin: EdgeInsets.only(left: 16.w),
                  height: 0.5.w,
                  color: const Color(0xFFEFEFEF),
                ),
            ],
          );
        }),
      ),
    );
  }

  // 语言行
  Widget _buildRow((String, String) option) {
    final bool selected = Global.lang == option.$1;
    return InkWell(
      onTap: () {
        if (Global.lang != option.$1) {
          setState(() => Global.lang = option.$1);
          Fluttertoast.showToast(
            msg:
                option.$1 == 'en' ? 'Switched to English' : '已切换为中文（简体）',
          );
        }
      },
      child: Container(
        height: 56.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.$2,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Constants.INK,
                ),
              ),
            ),
            _checkDot(selected),
          ],
        ),
      ),
    );
  }

  // 选中/未选中圆点（选中：荧光绿底白勾；未选中：灰色描边空心圆）
  Widget _checkDot(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? Constants.LIME : Colors.white,
        border: selected
            ? null
            : Border.all(color: const Color(0xFFC9CED6), width: 1.5.w),
      ),
      child: selected
          ? Icon(RemixIcons.check_line, size: 14.w, color: Colors.white)
          : null,
    );
  }
}
