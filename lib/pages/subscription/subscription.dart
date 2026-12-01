import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/global.dart';
import 'package:FishMark/mock/mine_data.dart';
import 'package:FishMark/widgets/net_image.dart';

/// @desc 6.1 订阅系统 - 会员中心（深蓝底 + 用户条 + 月/年切换 + 三档套餐卡 + 权益对比表 + 金色开通按钮）
class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  static const Color _gold = Color(0xFFE8B34B);
  static const Color _navy = Color(0xFF0E1B2E);
  static const Color _panel = Color(0xFF16233A);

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
                          SizedBox(height: 20.w),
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

  // ===== 三档套餐卡：FREE / PRO / MASTER（金属徽章图顶部突出一部分）=====
  static const _emblemAssets = [
    'assets/images/badge_shield_blue.png',
    'assets/images/badge_hex_gold.png',
    'assets/images/badge_shield_gold.png',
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

    // 卡片配色（对照设计稿：FREE 蓝 / PRO 金 / MASTER 黑金；背景先用渐变色，后续替换为图）
    List<Color> gradient;
    Color borderColor;
    Color textColor;
    switch (index) {
      case 1: // PRO：黑色
        gradient = [Color(0xFFF2D389), Color(0xFFC08E2B)];
        borderColor = Color(0xFFFFE9B8);
        textColor = Color.fromRGBO(234, 168, 63, 1);
        break;
      case 2: // MASTER：金
        gradient = const [Color(0xFF2A251C), Color(0xFF0B0A08)];
        borderColor = Color.fromARGB(255, 249, 232, 201);
        textColor = Color.fromRGBO(255, 228, 179, 1);
        break;
      default: // FREE：蓝
        gradient = [Color(0xFF819FC6), Color(0xFF2F4E7C)];
        borderColor = Color(0xFFB7CBE4);
        textColor = Color.fromRGBO(195, 222, 255, 1);
    }

    return GestureDetector(
      onTap: () => setState(() => _planIndex = index),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // 卡片主体（顶部预留徽章重叠空间）
          Container(
            margin: EdgeInsets.only(top: 30.w),
            height: 132.w,
            padding: EdgeInsets.fromLTRB(8.w, 24.w, 8.w, 12.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradient,
              ),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: active
                    ? borderColor
                    : borderColor.withValues(alpha: 0.4),
                width: active ? 1.5.w : 1.w,
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: _gold.withValues(alpha: 0.35),
                        blurRadius: 16.w,
                        offset: Offset(0, 6.w),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                // 标题：FREE 体验版（英文斜体粗体 + 中文）
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: _planEn[index],
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          // letterSpacing: 0.5,
                          color: textColor,
                        ),
                      ),
                      TextSpan(text: ' '),
                      TextSpan(
                        text: MineData.vipPlans[index].name,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // 价格：斜体大数字 /月
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: _planPrices[index],
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          height: 1,
                          color: textColor,
                        ),
                      ),
                      const TextSpan(text: ' '),
                      TextSpan(
                        text: Global.t('/月', '/mo'),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 金属徽章图（悬浮卡片顶部，对照设计稿）
          Positioned(
            top: 0,
            child: Image.asset(
              _emblemAssets[index],
              width: 80.w,
              height: 80.w,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => SizedBox(height: 40.w),
            ),
          ),
        ],
      ),
    );
  }

  // ===== 权益对比表 =====
  // 表头背景
  static const _tableHeadTop = Color.fromRGBO(57, 89, 127, 1);
  static const _tableHeadBottom = Color.fromRGBO(57, 89, 127, 1);
  // 表格描边
  static const _tableBorder = Color.fromRGBO(28, 55, 84, 1);

  /// 会员金渐变文字 / 图标 (统一使用)
  Widget _goldGradient({
    required Widget child,
    // 图标一般从左上到右下，文字稍微倾斜
    Alignment begin = Alignment.bottomLeft,
    Alignment end = Alignment.topRight,
  }) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: begin,
        end: end,
        colors: const [Color(0xFFFFB01D), Color(0xFFFFF5C8), Color(0xFFFFB01D)],
        stops: const [0, 0.5, 1],
      ).createShader(bounds),
      child: child,
    );
  }

  Widget _buildBenefitTable() {
    // 表头单元格：加上贯穿的竖线
    Widget headerCell(String text, int col) => Expanded(
      flex: col == 0 ? 2 : 1,
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // 表头的后三列也加上左侧竖线，且稍微加粗到 0.8 保证可见度
          border: col > 0
              ? const Border(left: BorderSide(color: _tableBorder, width: 0.8))
              : null,
        ),
        child: col >= 2
            ? _goldGradient(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white, // 占位色
                  ),
                ),
              )
            : Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: col == 0 ? Colors.white : const Color(0xFFD7E1F0),
                ),
              ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: _tableBorder, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // ====== 表头 ======
            Container(
              height: 44.w,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_tableHeadTop, _tableHeadBottom],
                ),
              ),
              child: Row(
                children: [
                  headerCell('权益对比', 0),
                  headerCell('体验版', 1),
                  headerCell('专业版', 2),
                  headerCell('大师版', 3),
                ],
              ),
            ),
            // ====== 数据行 ======
            for (int r = 0; r < _benefitRows.length; r++)
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: _tableBorder, width: 0.5),
                  ),
                ),
                child: SizedBox(
                  height: 40.w,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          alignment: Alignment.center,
                          child: Text(
                            _benefitRows[r][0],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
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

  /// 表格取值单元格（带贯穿竖线）
  Widget _valueCellFor(String v, int col) {
    final isCheck = v == '✓';
    final gold = col >= 2;

    Widget content;
    if (isCheck) {
      // v 符号：用 ShaderMask 包裹 Icon
      content = _goldGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        child: Icon(
          RemixIcons.check_fill,
          size: 18.w,
          color: Colors.white, // 占位色
        ),
      );
    } else if (gold) {
      content = _goldGradient(
        child: Text(
          v,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
    } else {
      content = Text(
        v,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: v == '--' ? const Color(0xFF5B6680) : Colors.white,
        ),
      );
    }

    return Expanded(
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: _tableBorder, width: 0.5)),
        ),
        child: content,
      ),
    );
  }

  // ===== 底部开通按钮 (保持不变) =====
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
