import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/models/catch_record.dart';
import 'package:FishMark/pages/explore/fish_species_detail.dart';
import 'package:FishMark/widgets/empty_widget.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 2.2.1 鱼种图鉴列表页（收集进度 + 分类标签 + 双列图鉴卡，已解锁带稀有角标）
class FishSpeciesListPage extends StatefulWidget {
  const FishSpeciesListPage({super.key});

  @override
  State<FishSpeciesListPage> createState() => _FishSpeciesListPageState();
}

class _FishSpeciesListPageState extends State<FishSpeciesListPage> {
  final List<FishSpecies> _species = [];
  final ScrollController _gridCtrl = ScrollController();
  bool _loading = true;
  bool _loadingMore = false;
  int _loadMoreCount = 0;
  int _unlockedCount = 0;

  // 分类标签（2.2.1：全部 / 淡水 / 海水 / 合川 / 水库）
  static const List<String> _tabs = ['全部', '淡水', '海水', '合川', '水库'];
  static const Map<String, Set<String>> _tabHabitats = {
    '淡水': {'river', 'lake', 'stream', '江河', '湖泊', '溪流', '淡水', '合川'},
    '海水': {'sea', '海水'},
    '合川': {'stream', '合川', '溪流'},
    '水库': {'reservoir', '水库'},
  };
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _gridCtrl.addListener(_onGridScroll);
    _loadSpecies();
  }

  @override
  void dispose() {
    _gridCtrl.dispose();
    super.dispose();
  }

  // 上拉加载：网格滚动到底时追加 mock 数据
  void _onGridScroll() {
    if (!_gridCtrl.hasClients || _loadingMore || _loadMoreCount >= 3) return;
    final pos = _gridCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 80) _loadMore();
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted || _species.isEmpty) return;
    setState(() {
      _species.addAll(_species.take(6).toList());
      _loadMoreCount++;
      _loadingMore = false;
    });
  }

  Future<void> _loadSpecies() async {
    try {
      // GET /fish-species：data.species 数组
      final result = await Api().get('fish_species', queryParameters: {
        'page': 1,
        'per_page': 50,
      });
      if (!mounted) return;
      if (result['success'] == true) {
        int unlocked = 0;
        _species.clear();
        _loadMoreCount = 0;
        final data = Map<String, dynamic>.from(result['data'] ?? {});
        final items = data['species'];
        if (items is List) {
          for (final item in items) {
            final species = FishSpecies.fromApi(
              Map<String, dynamic>.from(item),
            );
            _species.add(species);
            if (species.unlocked == true) unlocked++;
          }
        }
        setState(() {
          _unlockedCount = unlocked;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      LogUtil.e('鱼种图鉴加载失败: $e');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<FishSpecies> get _filteredSpecies {
    if (_tabIndex == 0) return _species;
    final keys = _tabHabitats[_tabs[_tabIndex]] ?? {};
    return _species
        .where((s) => keys.contains((s.habitat ?? '').toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredSpecies;
    final total = _species.isEmpty ? 0 : _species.length;
    final percent =
        total == 0 ? 0 : (_unlockedCount / total * 100).round().clamp(0, 100);
    return Scaffold(
      backgroundColor: Constants.BG_COLOR,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _species.isEmpty
              ? SafeArea(
                  child: Column(
                    children: [
                      _buildHeroHeader(percent, total),
                      const Expanded(child: EmptyWidget(text: '图鉴收录中')),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // 收集进度头图
                    _buildHeroHeader(percent, total),
                    // 分类标签
                    _buildTabs(),
                    // 图鉴网格（下拉刷新 + 上拉加载更多）
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadSpecies,
                        child: GridView.builder(
                          controller: _gridCtrl,
                          padding: EdgeInsets.fromLTRB(
                              16.w, 12.w, 16.w, 80.w),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12.w,
                            crossAxisSpacing: 12.w,
                            childAspectRatio: 0.74,
                          ),
                          itemCount: list.length + 1,
                          itemBuilder: (context, index) {
                            if (index == list.length) {
                              return _loadingMore
                                  ? const Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      ),
                                    )
                                  : const SizedBox.shrink();
                            }
                            return _buildSpeciesCard(list[index]);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  // 头图：背景 + 标题 + 收集进度条
  Widget _buildHeroHeader(int percent, int total) {
    return Container(
      height: 216.w,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: Color(0xFF20272B)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(
            url: 'https://picsum.photos/seed/lj-guide-head/780/432',
            width: double.infinity,
            height: double.infinity,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.1, 1],
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BackCircle(onTap: () => Navigator.of(context).maybePop()),
                  const Spacer(),
                  Text(
                    '鱼种图鉴',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6.w),
                  Text(
                    '路亚 x 台钓 x 全球鱼种库',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  SizedBox(height: 16.w),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '收集进度 ',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      Text(
                        '$_unlockedCount',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          color: Constants.LIME,
                        ),
                      ),
                      Text(
                        ' / $total',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.w),
                  // 进度条
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3.r),
                    child: SizedBox(
                      height: 6.w,
                      child: Stack(
                        children: [
                          Container(
                              color: Colors.white.withValues(alpha: 0.28)),
                          FractionallySizedBox(
                            widthFactor: percent / 100,
                            child: Container(color: Constants.LIME),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 分类标签行（选中项荧光绿下划线）
  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SizedBox(
        height: 46.w,
        child: Row(
          children: [
            for (var i = 0; i < _tabs.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _tabIndex = i),
                child: Container(
                  margin: EdgeInsets.only(right: 28.w),
                  padding: EdgeInsets.symmetric(vertical: 8.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _tabs[i],
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight:
                              i == _tabIndex ? FontWeight.w700 : FontWeight.w400,
                          color: i == _tabIndex
                              ? Constants.INK
                              : Constants.GRAY,
                        ),
                      ),
                      Container(
                        width: 24.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: i == _tabIndex
                              ? Constants.LIME
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 图鉴卡片（金色稀有角标 + 鱼名 + 记录数据胶囊）
  Widget _buildSpeciesCard(FishSpecies species) {
    final unlocked = species.unlocked == true;
    final isNew = unlocked && (species.unlocked_at ?? '').isNotEmpty;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FishSpeciesDetailPage(species: species),
          ),
        );
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 封面
            NetImage(
              url: unlocked ? species.cover : null,
              width: double.infinity,
              height: double.infinity,
            ),
            // 未解锁遮罩
            if (!unlocked)
              Container(
                color: Colors.white.withValues(alpha: 0.86),
                child: Center(
                  child: Icon(
                    RemixIcons.question_mark,
                    size: 34.w,
                    color: Colors.black26,
                  ),
                ),
              ),
            // 底部信息
            Positioned(
              left: 12.w,
              right: 12.w,
              bottom: 10.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unlocked ? (species.name ?? '') : '？？？',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: unlocked ? Colors.white : Colors.black38,
                    ),
                  ),
                  if (unlocked) ...[
                    SizedBox(height: 6.w),
                    Row(
                      children: [
                        Text(
                          '记录 ',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                        if (species.record_length != null)
                          _RecordPill(text: species.record_length!),
                        if (species.record_weight != null) ...[
                          SizedBox(width: 6.w),
                          _RecordPill(text: species.record_weight!),
                        ],
                        if (species.record_length == null &&
                            species.record_weight == null)
                          _RecordPill(
                              text: '已解锁 ${species.catch_count ?? 0} 尾'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // 金色稀有鱼种角标
            if (unlocked)
              Positioned(
                left: 8.w,
                top: 8.w,
                child: HexMedal(
                  style: MedalStyle.gold,
                  size: 40,
                ),
              ),
            // 新解锁角标
            if (isNew)
              Positioned(
                right: 8.w,
                top: 8.w,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.w),
                  decoration: BoxDecoration(
                    color: Constants.LIME,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    'NEW',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: Constants.INK,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 记录数据小胶囊（17.31cm / 4.2kg）
class _RecordPill extends StatelessWidget {
  final String text;

  const _RecordPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// 头图返回按钮（深色半透明圆形）
class _BackCircle extends StatelessWidget {
  final VoidCallback? onTap;

  const _BackCircle({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
        ),
        child: Icon(RemixIcons.arrow_left_s_line,
            size: 22.w, color: Colors.white),
      ),
    );
  }
}
