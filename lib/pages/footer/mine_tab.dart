import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/mock/mine_data.dart';
import 'package:FishMark/pages/explore/fish_species_list.dart';
import 'package:FishMark/pages/medal/medal_list_page.dart';
import 'package:FishMark/pages/mine/more_settings_page.dart';
import 'package:FishMark/pages/subscription/subscription.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 5.1 我的
class MineTab extends StatefulWidget {
  const MineTab({super.key});

  @override
  State<MineTab> createState() => _MineTabState();
}

class _MineTabState extends State<MineTab> {
  // 我的挑战：5×2 勋章样式（与设计稿一致）
  static const _challengeStyles = [
    MedalStyle.bronze,
    MedalStyle.silver,
    MedalStyle.gold,
    MedalStyle.blue,
    MedalStyle.gold,
    MedalStyle.bronze,
    MedalStyle.silver,
    MedalStyle.gold,
    MedalStyle.blue,
    MedalStyle.gold,
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Constants.INPUT_BG,
        body: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_buildBody(context)],
          ),
        ),
      ),
    );
  }

  // ===== 顶部：照片头 + VIP条 + 内容面板 =====
  Widget _buildBody(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 照片头部：照片只铺头部区域（底部多留 20，被 VIP 深色条上移遮盖）
        Stack(
          children: [
            // 背景照片（带占位兜底）
            Positioned.fill(
              child: NetImage(
                url: 'https://picsum.photos/seed/luji-mine-hero/1170/720',
                fit: BoxFit.cover,
              ),
            ),
            // 暗色遮罩（非 positioned 子组件，决定 Stack 尺寸）
            Container(
              color: Colors.black.withValues(alpha: 0.30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SafeArea(bottom: false, child: _buildHeader(context)),
                  SizedBox(height: 30.w),
                  SizedBox(height: 42.w),
                ],
              ),
            ),
          ],
        ),
        // VIP 深色条 + 浅色面板整体上移 20，盖住照片头部底部（与首页面板遮 banner 同方式）
        Transform.translate(
          offset: Offset(0, -20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // VIP 会员条：圆角+金边压在照片上
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E1E1E), Color(0xFF3C3C3C)],
                  ),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFC9962A),
                      width: 1.2.w,
                    ),
                  ),
                ),
                child: GestureDetector(
                  onTap: () => _goSubscription(context),
                  child: _buildVipBar(),
                ),
              ),
              // 浅色内容面板：紧贴 VIP 条下方（页尾下方透出同色背景）
              Container(
                color: Constants.INPUT_BG,
                padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 120.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStatsCard(),
                    SizedBox(height: 16.w),
                    _buildGalleryCard(context),
                    SizedBox(height: 16.w),
                    _buildChallengeCard(context),
                    SizedBox(height: 16.w),
                    _buildCountCards(),
                    SizedBox(height: 16.w),
                    _buildTimelineCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===== 用户信息 =====
  Widget _buildHeader(BuildContext context) {
    final user = MineData.user;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.w, 20.w, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 头像
          Container(
            padding: EdgeInsets.all(2.5.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5.w),
            ),
            child: NetImage(
              url: user.avatar,
              width: 52.w,
              height: 52.w,
              borderRadius: 26.w,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 昵称 + 徽章
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    _nameBadge('Lv.5', const [
                      Color(0xFFE3B367),
                      Color(0xFFD9A24A),
                    ]),
                    SizedBox(width: 6.w),
                    _nameBadge('路亚先锋', const [
                      Color(0xFF1C91F5),
                      Color(0xFF1384E5),
                    ]),
                  ],
                ),
                SizedBox(height: 8.w),
                // 位置
                Row(
                  children: [
                    Icon(
                      RemixIcons.map_pin_2_fill,
                      size: 14.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      user.location,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // 设置入口（磨砂浅白圆底 + 白色齿轮，对照设计稿）
          GestureDetector(
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MoreSettingsPage()),
              );
              if (mounted) setState(() {});
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.38),
              ),
              child: Icon(
                RemixIcons.settings_fill,
                size: 22.w,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 昵称小徽章
  Widget _nameBadge(String text, List<Color> colors) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.5.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  // 统计标签中英文对照（与 MineData.stats 顺序一致）
  static const enLabels = [
    'Total Catches',
    'Max Length',
    'Max Weight',
    'Species Unlocked',
  ];

  // ===== 数据统计（深色卡片：荧光绿图标 + 数字 + 单位水印 + 标签）=====
  Widget _buildStatsCard() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF262626), Color(0xFF161616)],
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          for (final e in MineData.stats.asMap().entries) ...[
            if (e.key > 0)
              Container(
                width: 0.5.w,
                height: 46.w,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            Expanded(child: _statColumn(e.value, e.key)),
          ],
        ],
      ),
    );
  }

  // 单列统计：lime 图标 + 幽灵水印 + 数字 + 标签（样式同首页统计卡）
  Widget _statColumn(Map<String, String> item, int index) {
    return Column(
      children: [
        SizedBox(
          height: 20.w,
          child: Center(child: _statIcon(index)),
        ),
        SizedBox(height: 6.w),
        Stack(
          alignment: Alignment.center,
          children: [
            Text(
              item['ghost']!,
              maxLines: 1,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1
                  ..color = Colors.white.withValues(alpha: 0.10),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item['value']!,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.w),
        Text(
          Global.t(item['label']!, enLabels[index]),
          style: TextStyle(
            fontSize: 11.5.sp,
            color: Colors.white.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }

  // 统计图标（蓝湖导出荧光绿图标）
  Widget _statIcon(int index) {
    switch (index) {
      case 0:
        return Image.asset('assets/icons/fish_sunfish_lime.png',
            width: 24.w, height: 24.w);
      case 1:
        return Image.asset('assets/icons/cm_scale_lime.png',
            width: 24.w, height: 24.w);
      case 2:
        return Image.asset('assets/icons/kg_lime.png',
            width: 24.w, height: 24.w);
      default:
        return Image.asset('assets/icons/chart_lime.png',
            width: 24.w, height: 22.w);
    }
  }

  // ===== VIP 会员中心条 =====
  Widget _buildVipBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.w, 20.w, 14.w),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFF8DE8B), Color(0xFFD9A24A)],
            ).createShader(bounds),
            child: Text(
              'VIP',
              style: TextStyle(
                fontSize: 19.sp,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            Global.t('会员中心', 'Membership'),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Text(
            Global.t('解锁', 'Unlock'),
            style: TextStyle(fontSize: 12.sp, color: Colors.white),
          ),
          Expanded(
            flex: 3,
            child: Text(
              Global.t(
                ' 无限鱼获记录 · 私密钓点 · AI识鱼额度',
                ' Unlimited records · Private spots · AI ID',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF9C9C9C)),
            ),
          ),
        ],
      ),
    );
  }

  // ===== 我的图鉴（5×3 网格）=====
  Widget _buildGalleryCard(BuildContext context) {
    final tiles = List.generate(
      15,
      (i) => MineData.gallery[i % MineData.gallery.length],
    );
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                Global.t('我的图鉴', 'My Collection'),
                style: _cardTitleStyle(),
              ),
              const Spacer(),
              Text(
                '16',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: Constants.INK,
                ),
              ),
              Text(
                ' /245',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Constants.GRAY_LIGHT,
                ),
              ),
              SizedBox(width: 10.w),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FishSpeciesListPage(),
                    ),
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Row(
                    children: [
                      Text(
                        Global.t('查看全部', 'View All'),
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Icon(
                        RemixIcons.arrow_right_s_line,
                        size: 14.w,
                        color: Constants.GRAY,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.w),
          // 5 列 3 行鱼种网格（超出部分收进卡片，不可滚动）
          GridView.count(
            crossAxisCount: 5,
            mainAxisSpacing: 8.w,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: List.generate(tiles.length, (index) {
              return _fishTile(tiles[index]);
            }),
          ),
        ],
      ),
    );
  }

  // 图鉴鱼种卡
  Widget _fishTile(GalleryFish fish) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: SizedBox(
        width: 62.w,
        height: 62.w,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetImage(url: fish.image),
            Positioned(
              left: 0,
              right: 0,
              bottom: 5.w,
              child: Center(
                child: Text(
                  fish.name,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    shadows: const [
                      Shadow(color: Colors.black45, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== 我的挑战（5×2 勋章网格）=====
  Widget _buildChallengeCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                Global.t('我的挑战', 'My Challenges'),
                style: _cardTitleStyle(),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MedalListPage()),
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Row(
                    children: [
                      Text(
                        Global.t('查看全部', 'View All'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Constants.GRAY_LIGHT,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Icon(
                        RemixIcons.arrow_right_s_line,
                        size: 15.w,
                        color: Constants.GRAY_LIGHT,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.w),
          GridView.count(
            crossAxisCount: 5,
            mainAxisSpacing: 14.w,
            childAspectRatio: 1,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: List.generate(_challengeStyles.length, (index) {
              return Center(child: HexMedal(style: _challengeStyles[index], size: 50));
            }),
          ),
        ],
      ),
    );
  }

  // ===== 获赞数量 / 标点数量 =====
  Widget _buildCountCards() {
    return Row(
      children: [
        Expanded(
          child: _countCard(
            title: Global.t('获赞数量', 'Likes'),
            count: '13990',
            colors: const [Color(0xFFFF6257), Color(0xFFF5372C)],
            icon: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              child: Center(
                child: CustomPaint(size: Size(18.w, 16.w), painter: _PawPainter()),
              ),
            ),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: _countCard(
            title: Global.t('标点数量', 'Spots'),
            count: '128',
            colors: const [Color(0xFF5AA0FA), Color(0xFF3D7EF6)],
            icon: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              child: Center(
                child: Icon(
                  RemixIcons.map_pin_2_fill,
                  size: 19.w,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _countCard({
    required String title,
    required String count,
    required List<Color> colors,
    required Widget icon,
  }) {
    return Container(
      height: 100.w,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              icon,
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  count,
                  style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== 我的时间轴 =====
  Widget _buildTimelineCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Global.t('我的时间轴', 'My Timeline'), style: _cardTitleStyle()),
          SizedBox(height: 20.w),
          ...List.generate(MineData.timeline.length, (index) {
            final isLast = index == MineData.timeline.length - 1;
            return _timelineItem(MineData.timeline[index], isLast: isLast);
          }),
        ],
      ),
    );
  }

  // 时间轴单项
  Widget _timelineItem(TimelineEvent event, {required bool isLast}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 左列：图标块 + 节点 + 虚线
        SizedBox(
          width: 64.w,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  _timelineTile(event),
                  Positioned(
                    bottom: -7.w,
                    child: Container(
                      width: 13.w,
                      height: 13.w,
                      decoration: BoxDecoration(
                        color: Constants.LIME,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5.w),
                      ),
                    ),
                  ),
                ],
              ),
              if (!isLast)
                CustomPaint(
                  size: Size(1.5.w, 30.w),
                  painter: _DashedLinePainter(),
                ),
            ],
          ),
        ),
        SizedBox(width: 20.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4.w, bottom: isLast ? 0 : 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: event.title
                        .map(
                          (seg) => TextSpan(
                            text: seg.text,
                            style: TextStyle(
                              fontSize: 16.5.sp,
                              fontWeight: seg.bold
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: Constants.INK,
                              height: 1.35,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(height: 6.w),
                Text(
                  event.date,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Constants.GRAY_LIGHT,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 时间轴图标块
  Widget _timelineTile(TimelineEvent event) {
    Widget child;
    switch (event.type) {
      case TimelineType.record:
        child = NetImage(
          url: event.image,
          width: 64.w,
          height: 64.w,
          borderRadius: 16.r,
        );
        break;
      case TimelineType.spot:
        child = Container(
          width: 64.w,
          height: 64.w,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Center(
            child: Icon(
              RemixIcons.map_pin_2_fill,
              size: 30.w,
              color: const Color(0xFF1B8DF0),
            ),
          ),
        );
        break;
      case TimelineType.medal:
        child = Container(
          width: 64.w,
          height: 64.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10.w,
                offset: Offset(0, 3.w),
              ),
            ],
          ),
          child: Center(child: HexMedal(style: MedalStyle.gold, size: 52)),
        );
        break;
    }
    return child;
  }

  // ===== 通用小部件 =====

  // 卡片标题
  TextStyle _cardTitleStyle() {
    return TextStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w700,
      color: Constants.INK,
    );
  }

  void _goSubscription(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SubscriptionPage()));
  }
}

/// 小鱼剪影（荧光绿，统计图标）
/// 爪印剪影（白色，获赞卡片图标）
class _PawPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final w = size.width;
    final h = size.height;
    // 主掌
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.66),
        width: w * 0.56,
        height: h * 0.52,
      ),
      paint,
    );
    // 四趾
    final toes = [
      Offset(w * 0.14, h * 0.38),
      Offset(w * 0.38, h * 0.22),
      Offset(w * 0.62, h * 0.22),
      Offset(w * 0.86, h * 0.38),
    ];
    for (final toe in toes) {
      canvas.drawCircle(toe, w * 0.115, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PawPainter oldDelegate) => false;
}

/// 时间轴垂直虚线
class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Constants.INK
      ..strokeWidth = 1.5.w
      ..style = PaintingStyle.stroke;
    const dash = 3.0;
    const gap = 3.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + dash).clamp(0.0, size.height)),
        paint,
      );
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => false;
}
