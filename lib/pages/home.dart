import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/pages/footer/explore_tab.dart';
import 'package:FishMark/pages/footer/home_tab.dart';
import 'package:FishMark/pages/footer/mine_tab.dart';
import 'package:FishMark/pages/footer/gear_tab.dart';
import 'package:FishMark/pages/upload/publish_sheet.dart';
import 'package:FishMark/provider/tab_provider.dart';

/// @desc 主框架：底部导航（首页/探索/上传/装备/我的）
/// 对照「首页方案4」：黑色悬浮胶囊 tab 条（无文字），中央鱼 logo 绿钮凸出
class HomePage extends StatefulWidget {
  final int tabIndex;
  const HomePage({super.key, this.tabIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final pageController = PageController();
  late List<Widget> _bodys;

  @override
  void initState() {
    super.initState();

    _bodys = [
      const HomeTab(),
      const ExploreTab(),
      const GearTab(),
      const MineTab(),
    ];

    if (widget.tabIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onTabTap(widget.tabIndex);
      });
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void onTabTap(int index) {
    // 页面顺序：0首页 1探索 2装备 3我的
    Provider.of<TabProvider>(context, listen: false).updateTabIndex(index);
    pageController.jumpToPage(index);
  }

  /// 中间上传按钮：唤起上传面板
  void onPublishTap() {
    PublishSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TabProvider>(
      builder: (context, tabProvider, _) {
        final bottomPad = MediaQuery.of(context).padding.bottom;
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: PageView(
                  controller: pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _bodys,
                  onPageChanged: (index) {
                    Provider.of<TabProvider>(
                      context,
                      listen: false,
                    ).updateTabIndex(index);
                  },
                ),
              ),
              // 悬浮黑色胶囊 tab 条（距底 8，左右 18，高 52，全圆）
              // 探索页详情模式（isHide=true）时隐藏，避免遮住「打卡记录」按钮；
              // 切到其他 tab 时兜底恢复显示
              if (!tabProvider.isHide || tabProvider.tabIndex != 1)
                Positioned(
                  left: 18.w,
                  right: 18.w,
                  bottom: bottomPad + 2.w,
                  child: Container(
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(26.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 16.w,
                          offset: Offset(0, 4.w),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildTabItem(
                          index: 0,
                          asset: 'assets/icons/tab_home.svg',
                          active_asset: 'assets/icons/tab_home_active.svg',
                          isActive: tabProvider.tabIndex == 0,
                        ),
                        _buildTabItem(
                          index: 1,
                          asset: 'assets/icons/tab_flag.svg',
                          active_asset: 'assets/icons/tab_flag_active.svg',
                          isActive: tabProvider.tabIndex == 1,
                        ),
                        _buildPublishItem(),
                        _buildTabItem(
                          index: 2,
                          asset: 'assets/icons/tab_case.svg',
                          active_asset: 'assets/icons/tab_case_active.svg',
                          isActive: tabProvider.tabIndex == 2,
                        ),
                        _buildTabItem(
                          index: 3,
                          asset: 'assets/icons/tab_user.svg',
                          active_asset: 'assets/icons/tab_user_active.svg',
                          isActive: tabProvider.tabIndex == 3,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabItem({
    required int index,
    required String asset,
    required String active_asset,
    required bool isActive,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => onTabTap(index),
        child: Center(
          child: Opacity(
            opacity: isActive ? 1 : 0.9,
            child: SvgPicture.asset(
              isActive ? active_asset : asset,
              width: 24.w,
              height: 24.w,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                RemixIcons.circle_line,
                size: 22.w,
                color: isActive ? Constants.LIME : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 中间上传按钮：鱼形+上传箭头绿圆钮（蓝湖高清导出 publish_fish_lg，自带黑环），
  /// 凸出胶囊顶部和底部（对照设计稿：顶部凸出多、底部略凸出）
  Widget _buildPublishItem() {
    return Expanded(
      // Row 的纵向约束会把子钳在胶囊高 48 内，OverflowBox 解除限制让钮上下突出
      child: OverflowBox(
        minHeight: 80.w,
        maxHeight: 80.w,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: onPublishTap,
          child: Image.asset(
            'assets/images/tab_publish.png',
            width: 56.w,
            height: 56.w,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 56.w,
              height: 56.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Constants.LIME,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66C7FF3F),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                RemixIcons.add_line,
                size: 26.w,
                color: Constants.INK,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
