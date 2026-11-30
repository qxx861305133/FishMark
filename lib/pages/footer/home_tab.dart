import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/pages/medal/medal_list_page.dart';
import 'package:FishMark/pages/medal/medal_achieved_sheet.dart';
import 'package:FishMark/pages/notification/notification_page.dart';
import 'package:FishMark/widgets/net_image.dart';

/// @desc 1.1.1 首页（方案4 1:1：暗色头图照片 + 黑色数据条圆角4 + 挑战徽章卡 +
/// 赛事 banner 圆角4 + 渔获双列内容叠加卡；素材均从蓝湖设计稿导出）

/// hero 头图高度（设计稿 0-318，含状态栏照片背景）
const double _kHeroH = 318;

/// 统计卡：黑底圆角 4，左右 16，高 110
const double _kStatsH = 90;

/// 挑战卡：白底圆角 4，左右 16，高 150
const double _kChallengeH = 150;

/// 赛事 banner 高（圆角 4，左右 16）
const double _kBannerH = 80;

/// 渔获卡（双列）尺寸：宽 (358-13)/2=173 高 242 圆角 4
const double _kFeedH = 242;

/// 首页统计（对照首页方案4：累计渔获/最长长度/最大重量/解锁鱼种）
const List<Map<String, String>> _homeStats = [
  {'value': '128', 'ghost': 'PCS', 'label': '累计渔获'},
  {'value': '86.4', 'ghost': 'CM', 'label': '最长长度'},
  {'value': '27.28', 'ghost': 'KG', 'label': '最大重量'},
  {'value': '34', 'ghost': 'USPC', 'label': '解锁鱼种'},
];

/// 我的挑战徽章（蓝湖设计稿导出图）
/// label 非空时在徽章中央叠加状态胶囊（跟随语言切换：领取徽章/挑战中）
const List<Map<String, String>> _badges = [
  {'asset': 'assets/images/badge_1.png', 'name': '精准猎手'},
  {
    'asset': 'assets/images/badge_2.png',
    'name': '年度鱼种',
    'label': '领取徽章',
    'labelEn': 'Claim',
  },
  {
    'asset': 'assets/images/badge_3.png',
    'name': '月度鱼获',
    'label': '挑战中',
    'labelEn': 'Ongoing',
  },
  {'asset': 'assets/images/badge_4.png', 'name': '月度鱼获'},
];

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ScrollController _scrollController = ScrollController();
  late List<MockFeed> _feeds;
  int _feedPage = 1;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _feeds = _generateFeeds(1);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 复制 mock 渔获生成分页数据
  List<MockFeed> _generateFeeds(int page) {
    return [
      for (final f in DesignData.feeds)
        MockFeed(
          userName: f.userName,
          avatar: f.avatar,
          date: f.date,
          image: page > 1
              ? f.image.replaceFirst('seed/luji-', 'seed/luji-p$page-')
              : f.image,
          fishName: f.fishName,
          weight: f.weight,
          length: f.length,
          location: f.location,
          likes: f.likes,
          comments: f.comments,
          liked: f.liked,
        ),
    ];
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _feedPage = 1;
      _feeds = _generateFeeds(1);
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _feedPage += 1;
      _feeds.addAll(_generateFeeds(_feedPage));
      _loadingMore = false;
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (!_loadingMore && pos.maxScrollExtent - pos.pixels < 300) _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFEDEFF4),
        body: RefreshIndicator(
          color: Constants.INK,
          onRefresh: _onRefresh,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [SliverToBoxAdapter(child: _buildScrollBody())],
          ),
        ),
      ),
    );
  }

  /// 滚动主体：hero 照片（含头部信息）+ 数据条 + 挑战 + 赛事 + 渔获瀑布
  /// 头部元素直接以 Positioned 摆在外层 Stack（避免嵌套空尺寸 Stack 不渲染）
  Widget _buildScrollBody() {
    final top = MediaQuery.of(context).padding.top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // hero 头图照片（蓝湖「首页方案4」导出，含 FISHING 装饰字/闪电）
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: _kHeroH.w + 12.w,
            width: double.infinity,
            child: Image.asset(
              'assets/images/home_hero_clean.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => Container(color: const Color(0xFF17191B)),
            ),
          ),
        ),
        // ===== 头部信息行（按设计稿坐标对位）=====
        // 头像（白色描边圆，对照设计稿）
        Positioned(
          left: 16.w,
          top: top + 8.w,
          child: Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
            ),
            child: ClipOval(
              child: NetAvatar(url: DesignData.user.avatar, size: 48),
            ),
          ),
        ),
        // 昵称
        Positioned(
          left: 84.w,
          top: top + 14.w,
          child: Text(
            DesignData.user.name,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        // Lv.5 等级胶囊
        Positioned(
          left: 139.w,
          top: top + 13.w,
          child: Container(
            height: 19.w,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Constants.LIME,
              borderRadius: BorderRadius.circular(9.5.r),
            ),
            child: Text(
              DesignData.user.level,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: Constants.INK,
              ),
            ),
          ),
        ),
        // 路亚先锋称号胶囊
        Positioned(
          left: 183.w,
          top: top + 13.w,
          child: Container(
            height: 19.w,
            padding: EdgeInsets.symmetric(horizontal: 7.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(9.5.r),
            ),
            child: Text(
              DesignData.user.badge,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
        // 地址行
        Positioned(
          left: 82.w,
          top: top + 38.w,
          child: Row(
            children: [
              Icon(RemixIcons.map_pin_2_fill, size: 12.w, color: Colors.white),
              SizedBox(width: 3.w),
              Text(
                DesignData.user.location,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
        // 铃铛按钮
        Positioned(
          left: 344.w,
          top: top + 18.w,
          child: _buildBell(),
        ),
        // 下方内容（统计卡一半叠在头图上、一半在背景上，对照设计稿）
        Padding(
          padding: EdgeInsets.only(top: (_kHeroH - _kStatsH / 2).w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsBar(),
              SizedBox(height: 14.w),
              _buildChallengeCard(),
              SizedBox(height: 14.w),
              _buildEventBanners(),
              SizedBox(height: 12.w),
              ..._buildFeedGrid(),
              if (_loadingMore)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.w),
                  child: Center(
                    child: SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Constants.GRAY,
                      ),
                    ),
                  ),
                ),
              // 底部留出悬浮 footer 空间
              SizedBox(height: 100.w),
            ],
          ),
        ),
      ],
    );
  }

  /// 铃铛按钮：圆形深色背景 + 白铃铛 + 右上绿点（对照设计稿）
  Widget _buildBell() {
    final unread =
        DesignData.officialMessages.where((m) => m.unread).length;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotificationPage()),
      ),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36.w,
        height: 36.w,
        margin: EdgeInsets.only(top: 2.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 0.5.w,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(RemixIcons.notification_3_fill,
                size: 17.w, color: Colors.white),
            if (unread > 0)
              Positioned(
                top: 2.w,
                right: 3.w,
                child: Container(
                  width: 7.w,
                  height: 7.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Constants.LIME,
                    border: Border.all(
                      color: const Color(0xFF2A2D30),
                      width: 1.w,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 黑色数据条：4 列统计，圆角 4（绿 icon + 斜体数字 + 幽灵单位水印 + 标签）
  Widget _buildStatsBar() {
    final icons = <Widget>[
      Image.asset('assets/icons/fish_sunfish_lime.png',
          width: 18.w, height: 18.w),
      Image.asset('assets/icons/cm_scale_lime.png',
          width: 18.w, height: 18.w),
      Image.asset('assets/icons/kg_lime.png', width: 18.w, height: 18.w),
      Image.asset('assets/icons/chart_lime.png', width: 18.w, height: 16.w),
    ];
    return Container(
      height: _kStatsH.w,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _homeStats.length; i++) ...[
            if (i > 0)
              Container(
                width: 1.w,
                height: 56.w,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icons[i],
                  SizedBox(height: 2.w),
                  // 斜体数字 + 幽灵单位水印（水印贴在图标正下方，整体压低）
                  SizedBox(
                    height: 28.w,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          top: -8.w,
                          left: 0,
                          right: 0,
                          child: Text(
                            _homeStats[i]['ghost']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -0.5,
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                        ),
                      Text(
                        _homeStats[i]['value']!,
                        style: TextStyle(
                          fontSize: 21.sp,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                        ),
                      ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.w),
                  Text(
                    _homeStats[i]['label']!,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.white.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 我的挑战卡：白底圆角 4，4 个徽章（蓝湖导出图，badge_2/3 自带状态标签）
  Widget _buildChallengeCard() {
    return Container(
      height: _kChallengeH.w,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '我的挑战',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: Constants.INK,
                ),
              ),
              GestureDetector(
                onTap: _pushMedalList,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Text(
                      '查看全部',
                      style: TextStyle(
                          fontSize: 12.sp, color: const Color(0xFF9AA0A6)),
                    ),
                    Icon(RemixIcons.arrow_right_s_fill,
                        size: 14.w, color: const Color(0xFF9AA0A6)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 6.w),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (int i = 0; i < _badges.length; i++)
                  GestureDetector(
                    onTap: _showAchieved,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 徽章（加大到 52）+ 中央状态胶囊（跟随语言）
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              _badges[i]['asset']!,
                              width: 64.w,
                              height: 64.w,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => SizedBox(
                                width: 64.w,
                                height: 64.w,
                              ),
                            ),
                            if (_badges[i].containsKey('label'))
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 2.5.w,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(7.r),
                                ),
                                child: Text(
                                  Global.t(
                                    _badges[i]['label']!,
                                    _badges[i]['labelEn']!,
                                  ),
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 4.w),
                        Text(
                          _badges[i]['name']!,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Constants.INK,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

  /// 赛事 banner：蓝湖导出图，圆角 4，左右 16
  Widget _buildEventBanners() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          _banner('assets/images/banner_cup.png'),
          SizedBox(height: 12.w),
          _banner('assets/images/banner_world.png'),
        ],
      ),
    );
  }

  Widget _banner(String asset) {
    return GestureDetector(
      onTap: () => Fluttertoast.showToast(msg: '赛事活动（演示）'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: SizedBox(
          height: _kBannerH.w,
          width: double.infinity,
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: const Color(0xFF17253A)),
          ),
        ),
      ),
    );
  }

  /// 渔获瀑布流：双列独立排列，卡片高度按序变化（圆角 4，左右 16，列间距 13）
  List<Widget> _buildFeedGrid() {
    final left = <Widget>[];
    final right = <Widget>[];
    for (int i = 0; i < _feeds.length; i++) {
      final card = Padding(
        padding: EdgeInsets.only(bottom: 13.w),
        child: _FeedCard(
          feed: _feeds[i],
          dark: i.isOdd,
          height: _feedHeight(i),
        ),
      );
      (i.isEven ? left : right).add(card);
    }
    return [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: left)),
            SizedBox(width: 13.w),
            Expanded(child: Column(children: right)),
          ],
        ),
      ),
    ];
  }

  /// 瀑布流卡片高度：按序循环变化，形成错落效果
  double _feedHeight(int index) {
    const heights = [242.0, 208.0, 264.0, 224.0];
    return heights[index % heights.length];
  }

  void _pushMedalList() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MedalListPage()),
    );
  }

  void _showAchieved() {
    MedalAchievedSheet.show(context);
  }
}

/// 数据徽标（白色 CM / KG 图标，用户设计稿导出）
Widget _unitChip(String asset) {
  return Image.asset(
    asset,
    width: 15.w,
    height: 15.w,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => const SizedBox(),
  );
}

/// 渔获卡（对照首页方案4：内容直接叠加在照片/黑底上，圆角 4）
/// dark=true 为右侧黑卡：深灰渐变 + 中央鱼 logo 剪影，无鱼名/数据行
/// height 由瀑布流按序指定，不再固定
class _FeedCard extends StatefulWidget {
  final MockFeed feed;
  final bool dark;
  final double height;

  const _FeedCard({
    required this.feed,
    this.dark = false,
    this.height = _kFeedH,
  });

  @override
  State<_FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends State<_FeedCard> {
  @override
  Widget build(BuildContext context) {
    final feed = widget.feed;
    return GestureDetector(
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Container(
          height: widget.height.w,
          color: const Color(0xFF343434),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 背景：左卡干净水面照片（无烤入文字）/ 右卡深灰渐变
              if (!widget.dark)
                Image.asset(
                  'assets/images/water_bg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(),
                )
              else ...[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF454545), Color(0xFF2E2E2E)],
                    ),
                  ),
                ),
                // 中央鱼形剪影 logo（蓝湖导出）
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 60.w),
                    child: Image.asset(
                      'assets/images/list_fish_logo.png',
                      width: 82.w,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
                  ),
                ),
              ],
              // 底部压暗渐变（盖住底图旧文字，承托新内容）
              if (!widget.dark)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: widget.height.w * 0.58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.55, 1],
                        colors: [
                          Colors.black.withValues(alpha: 0),
                          Colors.black.withValues(alpha: 0.72),
                          Colors.black.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                ),
              // 内容层
              if (!widget.dark)
                Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        feed.fishName,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 5.w),
                      Row(
                        children: [
                          Icon(RemixIcons.map_pin_2_fill,
                              size: 10.w, color: Colors.white70),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              feed.location,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.w),
                      Row(
                        children: [
                          _unitChip('assets/icons/cm_white.png'),
                          SizedBox(width: 5.w),
                          Text(
                            _numOnly(feed.length),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Constants.LIME,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          _unitChip('assets/icons/kg_white.png'),
                          SizedBox(width: 6.w),
                          Text(
                            _numOnly(feed.weight),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Constants.LIME,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 9.w),
                      _authorRow(feed),
                    ],
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    children: [
                      const Spacer(),
                      SizedBox(height: 9.w),
                      _authorRow(feed),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 作者行：头像 + 昵称 + 爪印打卡数
  Widget _authorRow(MockFeed feed) {
    return Row(
      children: [
        NetAvatar(url: feed.avatar, size: 20),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            feed.userName,
            style: TextStyle(fontSize: 11.sp, color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: () => setState(() {
            feed.liked = !feed.liked;
            feed.likes += feed.liked ? 1 : -1;
          }),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              // 爪印点赞：未点赞白爪印 / 已点赞橙爪印（设计稿导出）
              Image.asset(
                feed.liked
                    ? 'assets/icons/like.png'
                    : 'assets/icons/no-like.png',
                width: 14.w,
                height: 14.w,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  RemixIcons.footprint_fill,
                  size: 13.w,
                  color: feed.liked
                      ? const Color(0xFFFF5E59)
                      : Colors.white54,
                ),
              ),
              if (!widget.dark) ...[
                SizedBox(width: 4.w),
                Text(
                  feed.likes.toString(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _numOnly(String v) {
    final match = RegExp(r'[\d.]+').firstMatch(v);
    return match?.group(0) ?? v;
  }
}
