import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/global.dart';
import 'package:FishMark/mock/mine_data.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 6.1 订阅系统 - 会员中心（深蓝底 + 用户条 + 月/年切换 + 三档套餐卡 + 权益对比表 + 金色开通按钮）
class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  static const Color _gold = Color(0xFFE8B34B);
  static const Color _goldLight = Color(0xFFF0C060);
  static const Color _navy = Color(0xFF0E1B2E);
  static const Color _panel = Color(0xFF16233A);
  static const Color _panelLine = Color(0xFF24334E);

  /// 套餐档位（对照设计稿：FREE / PRO / MASTER）
  static const _planEn = ['FREE', 'PRO', 'MASTER'];
  static const _planPrices = ['0', '9.9', '29'];

  /// 默认选中 PRO（专业版），与设计稿一致
  int _planIndex = 1;
  int _billingIndex = 0;

  /// 权益对比表（对照设计稿 8 行）
  static const _benefitRows = <List<String>>[
    ['基础记录', '有限', '无限', '无限'],
    ['AI 识鱼功能', '--', '✓', '✓'],
    ['渔获记录', '有限', '无限', '无限'],
    ['私密钓点', '--', '✓', '✓'],
    ['AI 识鱼额度', '--', '更多', '更多'],
    ['专属活动', '--', '✓', '✓'],
    ['高阶荣誉', '--', '✓', '✓'],
    ['高级战报模板', '--', '✓', '✓'],
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _navy,
        body: Stack(
          children: [
            // 整页水面照片背景（对照设计稿深蓝海面氛围）
            Positioned.fill(
              child: Image.asset(
                'assets/images/water_bg.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.30),
                      _navy.withValues(alpha: 0.92),
                      _navy,
                    ],
                    stops: const [0, 0.35, 0.65],
                  ),
                ),
              ),
            ),
            // 头部跃鱼装饰照片（右上角贴边，宽 140 不进入居中标题区域）
            Positioned(
              top: MediaQuery.of(context).padding.top,
              right: 0,
              width: 140.w,
              height: 120.w,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/sub_fish_deco.png',
                  width: 140.w,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                  // 装饰图未就位时保留原网络图兜底
                  errorBuilder: (_, _, _) => Container(
                    width: 140.w,
                    height: 120.w,
                    foregroundDecoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [_navy, _navy.withValues(alpha: 0.0)],
                        stops: const [0.05, 0.55],
                      ),
                    ),
                    child: Opacity(
                      opacity: 0.9,
                      child: NetImage(
                        url: 'https://picsum.photos/seed/luji-vip-fish/380/260',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // 内容
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildNavBar(context),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildUserInfo(),
                          SizedBox(height: 18.w),
                          _buildBillingSegment(),
                          SizedBox(height: 40.w),
                          _buildPlanCards(),
                          SizedBox(height: 28.w),
                          _buildBenefitTable(),
                        ],
                      ),
                    ),
                  ),
                  // 底部开通按钮
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 12.w, 20.w, 20.w),
                      child: _buildSubscribeButton(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== 顶部导航：左返回 / 中标题 / 右恢复购买 =====
  Widget _buildNavBar(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      // height: 56.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.max,
        children: [
          Container(
            padding: EdgeInsets.only(left: 16.w, right: 60.w),
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Icon(
                Icons.arrow_back_ios,
                size: 20.w,
                color: Colors.white,
              ),
            ),
          ),

          Text(
            Global.t('会员中心', 'Membership'),
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          GestureDetector(
            onTap: () => Fluttertoast.showToast(
              msg: Global.t('已发起恢复购买（演示）', 'Restore initiated (demo)'),
            ),
            child: Container(
              width: 80.w,
              padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 7.w),
              margin: EdgeInsets.only(right: 16.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99.r),
                color: Colors.white.withValues(alpha: 0.15),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Text(
                Global.t('恢复购买', 'Restore'),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== 用户信息条：头像 + 昵称 + 有效期 =====
  Widget _buildUserInfo() {
    return Container(
      margin: EdgeInsets.only(top: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          NetAvatar(url: MineData.user.avatar, size: 46),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MineData.user.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.w),
                Text(
                  '有效期至 2025年12月28日',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== 月度 / 年度 分段切换 =====
  Widget _buildBillingSegment() {
    return Container(
      height: 40.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        // 1. 外层：作为边框
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99.r), // 100px 圆角
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF406897), // rgba(64, 104, 151, 1)
              Color(0xFF5579A8), // rgba(85, 121, 168, 1)
            ],
          ),
        ),
        padding: const EdgeInsets.all(1), // 边框宽度 1px
        child: Container(
          padding: EdgeInsets.all(2.w),
          // 2. 内层：背景
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99.r), // 减去边框宽度，避免圆角溢出（100 - 1）
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF132438), // #132438
                Color(0xFF2A4261), // #2A4261
              ],
            ),
          ),
          // 你的内容
          child: Row(
            children: [
              for (int i = 0; i < MineData.vipBillings.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _billingIndex = i),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _billingIndex == i
                                ? Color(0xFFFFFFFF)
                                : Colors.transparent, // #FFFFFF
                            _billingIndex == i
                                ? Color(0xFFD7E8FF)
                                : Colors.transparent, // #D7E8FF
                            _billingIndex == i
                                ? Color(0xFFFFFFFF)
                                : Colors.transparent, // #FFFFFF
                          ],
                          stops: [
                            0.0, // 0% 位置
                            0.6, // 60% 位置
                            1.0, // 100% 位置
                          ],
                        ),
                        borderRadius: BorderRadius.circular(99.r),
                      ),

                      child: Text(
                        MineData.vipBillings[i].name,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: _billingIndex == i
                              ? const Color(0xFF101010)
                              : const Color(0xFF8A94A8),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== 三档套餐卡：FREE / PRO / MASTER（金属徽章图悬浮卡顶）=====
  static const _emblemAssets = [
    'assets/images/badge_shield_blue.png',
    'assets/images/badge_shield_gold.png',
    'assets/images/badge_hex_gold.png',
  ];

  Widget _buildPlanCards() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < MineData.vipPlans.length; i++) ...[
            if (i > 0) SizedBox(width: 10.w),
            Expanded(child: _buildPlanCard(i)),
          ],
        ],
      ),
    );
  }

  Widget _buildPlanCard(int index) {
    final active = index == _planIndex;

    BoxDecoration cardDecoration;
    Color enColor;
    Color cnColor;
    Color priceColor;
    Color unitColor;
    switch (index) {
      case 1: // PRO：金色渐变
        cardDecoration = BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6D488), Color(0xFFD9A32F)],
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: active ? const Color(0xFFFFE9B8) : Colors.transparent,
            width: 1.5.w,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.4),
                    blurRadius: 16.w,
                    offset: Offset(0, 6.w),
                  ),
                ]
              : null,
        );
        enColor = const Color(0xFF5A400D);
        cnColor = const Color(0xFF7A5A14);
        priceColor = const Color(0xFF3D2B05);
        unitColor = const Color(0xFF8A6B2C);
        break;
      case 2: // MASTER：铜金渐变（对照设计稿）
        cardDecoration = BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFDDBA6E), Color(0xFFA87E2B)],
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: active ? const Color(0xFFFFE9B8) : Colors.transparent,
            width: 1.5.w,
          ),
        );
        enColor = const Color(0xFF3D2B05);
        cnColor = Colors.white.withValues(alpha: 0.85);
        priceColor = Colors.white;
        unitColor = Colors.white.withValues(alpha: 0.75);
        break;
      default: // FREE：蓝银
        cardDecoration = BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFAEBBD0), Color(0xFF7C8AA3)],
          ),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: active ? Colors.white : Colors.transparent,
            width: 1.5.w,
          ),
        );
        enColor = const Color(0xFF1D2635);
        cnColor = const Color(0xFF3C4658);
        priceColor = const Color(0xFF141A26);
        unitColor = const Color(0xFF3C4658);
        break;
    }

    return GestureDetector(
      onTap: () => setState(() => _planIndex = index),
      child: Column(
        children: [
          // 金属徽章图（悬浮卡片顶部，对照设计稿）
          Image.asset(
            _emblemAssets[index],
            width: 52.w,
            height: 52.w,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => SizedBox(height: 40.w),
          ),
          SizedBox(height: 8.w),
          Container(
            height: 118.w,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: cardDecoration,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _planEn[index],
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 0.5,
                    color: enColor,
                  ),
                ),
                SizedBox(height: 2.w),
                Text(
                  MineData.vipPlans[index].name,
                  style: TextStyle(fontSize: 11.sp, color: cnColor),
                ),
                SizedBox(height: 14.w),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: _planPrices[index],
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                          color: priceColor,
                        ),
                      ),
                      TextSpan(
                        text: ' /月',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: unitColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== 权益对比表 =====
  Widget _buildBenefitTable() {
    Widget headerCell(String text, Color color, {int flex = 1}) => Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: _panelLine),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // 表头
            Container(
              height: 44.w,
              color: const Color(0xFF101B30),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  headerCell('权益对比', Colors.white, flex: 2),
                  headerCell('体验版', const Color(0xFF8A94A8)),
                  headerCell('专业版', _goldLight),
                  headerCell('大师版', _goldLight),
                ],
              ),
            ),
            // 数据行
            for (int r = 0; r < _benefitRows.length; r++)
              Container(
                decoration: BoxDecoration(
                  color: r.isOdd
                      ? Colors.white.withValues(alpha: 0.02)
                      : Colors.transparent,
                  border: Border(
                    top: BorderSide(color: _panelLine, width: 0.5.w),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SizedBox(
                  height: 40.w,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          _benefitRows[r][0],
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (int c = 1; c < 4; c++)
                        _valueCellFor(_benefitRows[r][c], c),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 表格取值单元格（✓ → 图标；无限/更多 → 金色文字；有限 → 白色；-- → 灰色）
  Widget _valueCellFor(String v, int col) {
    final isCheck = v == '✓';
    final gold = col >= 2;
    final color = isCheck
        ? _goldLight
        : gold
        ? _goldLight
        : v == '--'
        ? const Color(0xFF5B6680)
        : Colors.white;
    return Expanded(
      child: SizedBox(
        height: 40.w,
        child: Center(
          child: isCheck
              ? Icon(RemixIcons.check_line, size: 16.w, color: _goldLight)
              : Text(
                  v,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
        ),
      ),
    );
  }

  // ===== 底部开通按钮 =====
  Widget _buildSubscribeButton() {
    final billing = MineData.vipBillings[_billingIndex];
    return GestureDetector(
      onTap: () => Fluttertoast.showToast(msg: '订阅成功，尽享权益（演示）'),
      child: Container(
        height: 54.w,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE3A0), Color(0xFFF0BC55)],
          ),
          borderRadius: BorderRadius.circular(27.r),
          boxShadow: [
            BoxShadow(
              color: _gold.withValues(alpha: 0.35),
              blurRadius: 16.w,
              offset: Offset(0, 6.w),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          '¥${billing.price} 立即开通',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF241A06),
          ),
        ),
      ),
    );
  }
}
