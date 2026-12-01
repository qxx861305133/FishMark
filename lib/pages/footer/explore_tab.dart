import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/explore_data.dart';
import 'package:FishMark/pages/explore/fish_guide_list_page.dart';
import 'package:FishMark/provider/tab_provider.dart';
import 'package:FishMark/utils/location_permission_util.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/tdt_tile_layers.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 2.1.1 探索 - 地图模式 / 2.1.2 探索 - 列表模式·地图模式2 / 2.1.3 探索 - 地图详情

// 地图色板（取色自设计稿）
const Color _kMapBg = Color(0xFFE6E8EB);
const Color _kPinGreen = Color(0xFF3EB549);
const Color _kPinRed = Color(0xFFF04545);
const Color _kCardDark = Color(0xFF1C1F21);
const Color _kPawBg = Color(0xFFE9A254);

enum _ExploreMode { map, detail }

/// 地图初始中心（杭州，与 mock 钓点区域一致）
const LatLng _kMapCenter = LatLng(30.19, 120.10);

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> with WidgetsBindingObserver {
  _ExploreMode _mode = _ExploreMode.map;
  ExploreSpot? _selected;
  TabProvider? _tabProvider;

  // 详情模式隐藏底部 tab（「打卡记录」按钮不被遮挡），退出时恢复
  void _setTabHide(bool hide) => _tabProvider?.updateHide(hide);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tabProvider ??= Provider.of<TabProvider>(context, listen: false);
  }

  @override
  void dispose() {
    // 不在 dispose 里 notifyListeners（切 tab 时 framework 锁定会报错）；
    // tab 显隐由 HomePage 的兜底条件（非探索 tab 恒显示）保证
    WidgetsBinding.instance.removeObserver(this);
    _listCtrl.dispose();
    super.dispose();
  }

  static const Color _iconMuted = Color(0xFFC6CFDA);

  // 底部面板两种状态：收起（地图统计）/ 展开（钓点列表），支持手势拖拽
  bool _expanded = false;
  double? _dragH; // 拖拽中的实时高度（非空时关闭动画跟手）
  double _dragBase = 0;
  double _collapsedH = 190;
  double _expandedH = 400;
  bool _loadingMore = false;
  int _loadMoreCount = 0;
  final ScrollController _listCtrl = ScrollController();
  MapController? _mapCtrl;
  bool _satellite = false; // 底图样式：普通/卫星
  LatLng? _userLatLng; // 当前定位坐标

  // 点击地图选中的位置（绿色圆点标记）
  LatLng? _pickedPoint;

  // mock x/y（0~1）映射到中心附近的经纬度（缩放 15 级可视范围内散开）
  LatLng _spotLatLng(ExploreSpot spot) {
    return LatLng(
      _kMapCenter.latitude + (0.5 - spot.y) * 0.018,
      _kMapCenter.longitude + (spot.x - 0.5) * 0.026,
    );
  }

  // 钓点标点（设计稿样式：白底圆角缩略图 + NEW / 爪印角标，Flutter Widget Marker）
  List<Marker> _buildMarkers() {
    return [
      for (final spot in exploreSpots)
        Marker(
          point: _spotLatLng(spot),
          width: 62.w,
          height: 62.w,
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () => _selectSpot(spot),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 54.w,
                  height: 54.w,
                  padding: EdgeInsets.all(2.5.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 8.w,
                        offset: Offset(0, 2.w),
                      ),
                    ],
                  ),
                  child: NetImage(
                    url: spot.thumb,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 12,
                  ),
                ),
                // NEW 角标（左上角，微微倾斜）
                if (spot.isNew)
                  Positioned(
                    top: -5.w,
                    left: -9.w,
                    child: Transform.rotate(
                      angle: -0.14,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.w,
                        ),
                        decoration: BoxDecoration(
                          color: _kCardDark,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                        child: Text(
                          'NEW',
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                // 爪印打卡角标（右下角，蓝湖设计稿导出）
                if (spot.paw)
                  Positioned(
                    right: -3.w,
                    bottom: -3.w,
                    child: SvgPicture.asset(
                      'assets/icons/paw_badge.svg',
                      width: 20.w,
                      height: 20.w,
                      errorBuilder: (_, _, _) => Container(
                        width: 22.w,
                        height: 22.w,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Constants.LIME,
                          border: Border.all(color: Colors.white, width: 1.5.w),
                        ),
                        child: CustomPaint(
                          painter: const _ColoredPawPainter(
                            color: Constants.INK,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listCtrl.addListener(_onListScroll);
    // 进入地图页申请定位权限，授权通过后获取当前位置
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // UI 自测钩子：--dart-define=UI_TEST=explore_detail 直接进钓点详情验证 tab 显隐
      if (kUiTest == 'exploreDetail' && mounted) {
        _openDetail(exploreSpots.first);
        return;
      }
      final ok = await ensureLocationPermission(context);
      if (ok && mounted) _fetchUserLocation();
    });
  }

  // 从系统设置页返回 App 时，自动刷新授权状态（开启定位后立即获取位置）
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      hasLocationPermission().then((ok) {
        if (ok && mounted && _userLatLng == null) {
          _fetchUserLocation();
        }
      });
    }
  }

  // 上拉加载：滚动到列表底部时追加 mock 数据
  void _onListScroll() {
    if (!_listCtrl.hasClients || _loadingMore || _loadMoreCount >= 5) return;
    final pos = _listCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 60) _loadMore();
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      exploreSpots.addAll(makeMoreSpots(exploreSpots.length, 4));
      _loadMoreCount++;
      _loadingMore = false;
    });
  }

  // 下拉刷新：重置 mock 数据
  Future<void> _refreshSpots() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      resetExploreSpots();
      _loadMoreCount = 0;
      _loadingMore = false;
    });
  }

  // 把手拖拽：跟手改变面板高度
  void _onHandleDragStart(DragStartDetails d) {
    _dragBase = _dragH ?? (_expanded ? _expandedH : _collapsedH);
  }

  void _onHandleDragUpdate(DragUpdateDetails d) {
    final double nh = (_dragBase - d.delta.dy).clamp(_collapsedH, _expandedH);
    setState(() => _dragH = nh);
  }

  void _onHandleDragEnd(DragEndDetails d) {
    final double v = d.primaryVelocity ?? 0;
    final double cur = _dragH ?? (_expanded ? _expandedH : _collapsedH);
    final bool expand;
    if (v < -300) {
      expand = true;
    } else if (v > 300) {
      expand = false;
    } else {
      expand = cur > (_collapsedH + _expandedH) / 2;
    }
    setState(() {
      _dragH = null;
      _expanded = expand;
    });
  }

  // 点选地图标点：弹出深色钓点卡（2.1.2 地图模式2）
  void _selectSpot(ExploreSpot spot) {
    setState(() {
      _selected = spot;
      _expanded = false;
      _dragH = null;
    });
  }

  // 进入钓点详情面板（2.1.3）：隐藏底部 tab，避免遮住打卡记录按钮
  void _openDetail(ExploreSpot spot) {
    setState(() {
      _selected = spot;
      _mode = _ExploreMode.detail;
      _expanded = false;
      _dragH = null;
      _pickedPoint = null;
    });
    _setTabHide(true);
  }

  // 退出钓点详情：返回地图模式并恢复底部 tab
  void _closeDetail() {
    setState(() {
      _mode = _ExploreMode.map;
      _selected = null;
      _expanded = false;
      _dragH = null;
    });
    _setTabHide(false);
  }

  // 点击地图空白处：关闭详情/选中卡，或选中该位置（绿色圆点标记）
  void _onMapTap(LatLng point) {
    if (_mode == _ExploreMode.detail) {
      _closeDetail();
      return;
    }
    if (_selected != null) {
      setState(() => _selected = null);
      return;
    }
    // 重复点击同一位置视为取消选中
    final same =
        _pickedPoint != null &&
        (point.latitude - _pickedPoint!.latitude).abs() < 1e-6 &&
        (point.longitude - _pickedPoint!.longitude).abs() < 1e-6;
    setState(() => _pickedPoint = same ? null : point);
  }

  void _openFishGuide() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const FishGuideListPage()));
  }

  // 地图缩放
  void _zoomBy(double delta) {
    final ctrl = _mapCtrl;
    if (ctrl == null) return;
    ctrl.move(ctrl.camera.center, (ctrl.camera.zoom + delta).clamp(3.0, 18.0));
  }

  // 获取当前位置（含定位蓝点展示）并移动相机
  Future<void> _fetchUserLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() {
        _userLatLng = LatLng(pos.latitude, pos.longitude);
        // 重新定位后绿点回到当前位置（清除点击选中位置）
        _pickedPoint = null;
      });
      final ctrl = _mapCtrl;
      if (ctrl != null) {
        ctrl.move(_userLatLng!, 15);
      }
    } catch (_) {
      if (mounted) {
        Fluttertoast.showToast(msg: '定位失败，请稍后重试');
      }
    }
  }

  // 定位按钮：申请权限 → 获取当前位置 → 移动相机
  Future<void> _locateUser() async {
    final ok = await ensureLocationPermission(context);
    if (!ok) return;
    await _fetchUserLocation();
  }

  bool get _controlsVisible =>
      _mode == _ExploreMode.map && !_expanded && _selected == null;

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: _kMapBg,
      body: LayoutBuilder(
        builder: (context, cons) {
          // 兜底：每帧同步 tab 显隐与详情模式（事件回调万一遗漏时自动纠正）
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _setTabHide(_mode == _ExploreMode.detail);
          });
          final double h = cons.maxHeight;
          final double collapsed = 190.w;
          final double expanded = h - 147.w;
          _collapsedH = collapsed;
          _expandedH = expanded;
          final double sheetH = _mode == _ExploreMode.detail
              ? h - 220.w
              : (_dragH ?? (_expanded ? expanded : collapsed));
          final bool isDetail = _mode == _ExploreMode.detail;
          return Stack(
            children: [
              // 天地图 + flutter_map（点击地图退出详情/选中）
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapCtrl ??= MapController(),
                  options: MapOptions(
                    initialCenter: _kMapCenter,
                    initialZoom: 15, // 街道级，拖动幅度与设计稿一致
                    minZoom: 3,
                    maxZoom: 18,
                    onTap: (_, point) => _onMapTap(point),
                  ),
                  children: [
                    ...tdtTileLayers(satellite: _satellite, context: context),
                    // 定位/选中合一的绿点：默认显示当前定位，点击地图后移动到点击位置
                    if ((_pickedPoint ?? _userLatLng) != null && !isDetail)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pickedPoint ?? _userLatLng!,
                            width: 18.w,
                            height: 18.w,
                            alignment: Alignment.center,
                            child: Container(
                              width: 18.w,
                              height: 18.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _kPinGreen,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.w,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 6.w,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    // 附近钓点标点
                    MarkerLayer(markers: _buildMarkers()),
                  ],
                ),
              ),
              // 左上角鱼种图鉴入口
              Positioned(
                left: 16.w,
                top: topPadding + 10.w,
                child: _FishGuideEntry(onTap: _openFishGuide),
              ),
              // 右侧缩放/定位控件：详情时在顶部右侧，地图时在底部右侧
              Positioned(
                right: 16.w,
                top: isDetail ? topPadding + 10.w : null,
                bottom: isDetail ? null : collapsed + 12.w,
                child: IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _controlsVisible ? 1 : 0,
                    child: Column(
                      children: [
                        _ZoomCard(
                          onZoomIn: () => _zoomBy(1),
                          onZoomOut: () => _zoomBy(-1),
                        ),
                        SizedBox(height: isDetail ? 12.w : 18.w),
                        _CircleIconButton(
                          size: 40.w,
                          icon: RemixIcons.focus_2_line,
                          onTap: _locateUser,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // 选中钓点的深色卡片（2.1.2 地图模式2，悬浮在统计栏上方）
              if (!isDetail && _selected != null && !_expanded)
                Positioned(
                  left: 16.w,
                  right: 16.w,
                  bottom: collapsed + 8.w,
                  child: _SpotPeekCard(
                    spot: _selected!,
                    onOpenDetail: () => _openDetail(_selected!),
                  ),
                ),
              // 底部面板（上滑可拖起展开成钓点列表）
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedContainer(
                  duration: _dragH != null
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  height: sheetH,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: isDetail ? Constants.INPUT_BG : Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20.r),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 20.w,
                        offset: Offset(0, -4.w),
                      ),
                    ],
                  ),
                  child: isDetail ? _buildDetailSheet() : _buildMapSheet(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===== 2.1.1/2.1.2 底部面板：把手 + 统计（上滑展开）+ 钓点列表 =====
  Widget _buildMapSheet() {
    return Column(
      children: [
        // 把手 + 统计：点按切换展开，上滑拖拽跟手
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _expanded = !_expanded),
          onVerticalDragStart: _onHandleDragStart,
          onVerticalDragUpdate: _onHandleDragUpdate,
          onVerticalDragEnd: _onHandleDragEnd,
          child: Column(
            children: [
              SizedBox(height: 10.w),
              const _DragHandle(),
              SizedBox(height: 10.w),
              _buildStatsRow(),
              SizedBox(height: 10.w),
            ],
          ),
        ),
        // 展开后显示钓点列表（下拉刷新 + 上拉加载更多）
        Expanded(
          child: (_expanded || _dragH != null)
              ? _buildSpotList()
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // 钓点列表：RefreshIndicator + 滚动到底追加 mock 数据
  Widget _buildSpotList() {
    return Column(
      children: [
        SizedBox(height: 6.w),
        Container(height: 0.5, color: Constants.BORDER),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshSpots,
            child: ListView.separated(
              controller: _listCtrl,
              padding: EdgeInsets.only(bottom: 24.w),
              itemCount: exploreSpots.length + 1,
              separatorBuilder: (_, _) =>
                  Container(height: 0.5, color: Constants.BORDER),
              itemBuilder: (context, index) {
                if (index == exploreSpots.length) {
                  return _loadingMore
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.w),
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : const SizedBox.shrink();
                }
                return _buildSpotRow(exploreSpots[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  // 统计行：184 附近水域 / 26 附近钓点 / 109 附近渔获 / 226 打卡次数
  Widget _buildStatsRow() {
    final items = [
      ('${exploreStats.waters}', '附近水域'),
      ('${exploreStats.spots}', '附近钓点'),
      ('${exploreStats.catches}', '附近渔获'),
      ('${exploreStats.checkins}', '打卡次数'),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Row(
        children: [
          for (final (value, label) in items)
            Expanded(
              child: Column(
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 27.sp,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 8.w),
                  Text(
                    label,
                    style: TextStyle(fontSize: 13.sp, color: Constants.GRAY),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // 钓点列表行（2.1.2 列表模式）
  Widget _buildSpotRow(ExploreSpot spot) {
    return InkWell(
      onTap: () => _openDetail(spot),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            NetImage(
              url: spot.thumb,
              width: 64.w,
              height: 64.w,
              borderRadius: 12,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spot.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 7.w),
                  Row(
                    children: [
                      _ParkingDot(hasParking: spot.parking),
                      SizedBox(width: 6.w),
                      Text(
                        spot.parking ? '有停车场' : '没有停车场',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: const Color(0xFF45494D),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        spot.areaLabel,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 9.w),
                  Row(
                    children: [
                      for (final tag in spot.tags)
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: _FishTag(text: tag),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(RemixIcons.arrow_right_s_line, size: 22.w, color: _iconMuted),
          ],
        ),
      ),
    );
  }

  // ===== 2.1.3 地图详情面板：内容滚动，打卡记录按钮固定底部 =====
  Widget _buildDetailSheet() {
    final spot = _selected ?? exploreSpots.first;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSpotHeaderCard(spot),
                SizedBox(height: 12.w),
                _buildCreatorCard(spot),
                SizedBox(height: 12.w),
                _buildFishCard(spot),
                SizedBox(height: 12.w),
                _buildCatchCards(spot),
              ],
            ),
          ),
        ),
        // 固定在底部的打卡记录按钮（不随内容滚动）：点击返回上一页（地图模式）
        SafeArea(
          top: false,
          minimum: EdgeInsets.fromLTRB(16.w, 4.w, 16.w, 12.w),
          child: InkButton(text: '打卡记录', height: 48, onPressed: _closeDetail),
        ),
      ],
    );
  }

  // 钓点信息卡：小地图缩略图 + 标题/徽章/打卡数 + 爪印/导航按钮
  Widget _buildSpotHeaderCard(ExploreSpot spot) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: _kMapBg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: const CustomPaint(
                painter: _MiniMapPainter(),
                child: SizedBox.expand(),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spot.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Constants.INK,
                  ),
                ),
                SizedBox(height: 6.w),
                Row(
                  children: [
                    if (spot.badge != null) ...[
                      Container(
                        height: 20.w,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Constants.LIME,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          spot.badge!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w900,
                            color: Constants.INK,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                    ],
                    Expanded(
                      child: Text(
                        spot.areaLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.w),
                Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 12.sp, color: Constants.GRAY),
                    children: [
                      const TextSpan(text: '已有 '),
                      TextSpan(
                        text: '${spot.checkinCount}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: Constants.INK,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const TextSpan(text: ' 位钓友打卡成功'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          // 爪印打卡 + 导航按钮（横排，对照设计稿）
          Row(
            children: [
              GestureDetector(
                onTap: () => Fluttertoast.showToast(msg: '点赞/喜欢/收藏'),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Constants.MAP_LIKE_BG,
                    borderRadius: BorderRadius.circular(99.r),
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/paw_badge.svg',
                    width: 16.w,
                    height: 16.w,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: () => Fluttertoast.showToast(msg: '正在打开导航…'),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Constants.LIME,
                    borderRadius: BorderRadius.circular(99.r),
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/send-2.svg',
                    width: 20.w,
                    height: 20.w,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 创建者卡片
  Widget _buildCreatorCard(ExploreSpot spot) {
    final record = spot.record;
    return GestureDetector(
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Row(
          children: [
            NetImage(
              url: record.avatar,
              width: 44.w,
              height: 44.w,
              borderRadius: 22,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        record.user,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Constants.INK,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        height: 20.w,
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Constants.LIME,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          '创建者',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: Constants.INK,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.w),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12.sp, color: Constants.GRAY),
                      children: [
                        TextSpan(text: record.date),
                        const TextSpan(text: '  标记地点'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Icon(RemixIcons.arrow_right_s_line, size: 20.w, color: _iconMuted),
          ],
        ),
      ),
    );
  }

  // 常见鱼种卡（横向滚动瓷片，第 4 个半露，对照设计稿）
  Widget _buildFishCard(ExploreSpot spot) {
    final names = spot.tags.take(4).toList();
    final images = spot.gallery.isEmpty
        ? List.filled(names.length, spot.thumb)
        : [
            for (var i = 0; i < names.length; i++)
              spot.gallery[i % spot.gallery.length],
          ];
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '常见鱼种',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Constants.INK,
            ),
          ),
          SizedBox(height: 12.w),
          SizedBox(
            height: 92.w,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: names.length,
              separatorBuilder: (_, _) => SizedBox(width: 10.w),
              itemBuilder: (context, i) => SizedBox(
                width: 84.w,
                child: Column(
                  children: [
                    Container(
                      width: 84.w,
                      height: 64.w,
                      decoration: BoxDecoration(
                        color: Constants.INPUT_BG,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: NetImage(
                        url: images[i],
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: 12,
                      ),
                    ),
                    SizedBox(height: 7.w),
                    Text(
                      names[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.sp, color: Constants.INK),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 打卡渔获双列卡片
  Widget _buildCatchCards(ExploreSpot spot) {
    final record = spot.record;
    final photos = [
      record.photo,
      spot.gallery.length > 1 ? spot.gallery[1] : spot.thumb,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < photos.length; i++) ...[
          if (i > 0) SizedBox(width: 12.w),
          Expanded(
            child: _CatchCard(record: record, photo: photos[i]),
          ),
        ],
      ],
    );
  }
}

// ===== 通用小部件 =====

/// 爪印绘制（RemixIcons 无 paw 图标，自绘）
class _ColoredPawPainter extends CustomPainter {
  final Color color;

  const _ColoredPawPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final double w = size.width;
    final double h = size.height;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.52,
        height: h * 0.4,
      ),
      paint,
    );
    final toes = [
      Offset(w * 0.18, h * 0.34),
      Offset(w * 0.40, h * 0.20),
      Offset(w * 0.62, h * 0.20),
      Offset(w * 0.84, h * 0.34),
    ];
    for (final c in toes) {
      canvas.drawCircle(c, w * 0.13, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ColoredPawPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 爪印圆钮（详情卡右侧打卡按钮）
class _PawButton extends StatelessWidget {
  final double size;
  final Color background;
  final Color iconColor;
  final VoidCallback? onTap;

  const _PawButton({
    required this.size,
    required this.background,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SvgPicture.asset(
        'assets/icons/paw_badge.svg',
        width: size,
        height: size,
        fit: BoxFit.contain,
        // 资源缺失时兜底：底色圆 + 自绘爪印
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: background),
          padding: EdgeInsets.all(size * 0.22),
          child: CustomPaint(painter: _ColoredPawPainter(color: iconColor)),
        ),
      ),
    );
  }
}

/// 停车状态圆点（绿=有停车场 / 红=没有停车场）
class _ParkingDot extends StatelessWidget {
  final bool hasParking;

  const _ParkingDot({required this.hasParking});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hasParking ? _kPinGreen : _kPinRed,
      ),
      child: Icon(RemixIcons.bus_2_fill, size: 12.w, color: Colors.white),
    );
  }
}

/// 拖拽把手
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 4.w,
      decoration: BoxDecoration(
        color: Constants.BORDER,
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }
}

/// 鱼种标签（列表）
class _FishTag extends StatelessWidget {
  final String text;

  const _FishTag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22.w,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE4EBE6),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF21582F),
        ),
      ),
    );
  }
}

/// 打卡渔获卡（竖版大图 + 底部内容叠加：鱼名/地点/CM·KG lime 数字/作者行，对照设计稿）
class _CatchCard extends StatelessWidget {
  final ExploreRecord record;
  final String photo;

  const _CatchCard({required this.record, required this.photo});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 265.w,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14.r)),
      child: Stack(
        children: [
          NetImage(url: photo, width: double.infinity, height: double.infinity),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 1],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 12.w,
            right: 12.w,
            bottom: 10.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.fishName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.w),
                Row(
                  children: [
                    Icon(
                      RemixIcons.map_pin_fill,
                      size: 11.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        record.place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.w),
                Row(
                  children: [
                    Image.asset(
                      'assets/icons/cm_white.png',
                      width: 13.w,
                      height: 13.w,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _numOnly(record.length),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: Constants.LIME,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Image.asset(
                      'assets/icons/kg_white.png',
                      width: 13.w,
                      height: 13.w,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _numOnly(record.weight),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: Constants.LIME,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.w),
                Container(
                  height: 0.5.w,
                  color: Colors.white.withValues(alpha: 0.22),
                ),
                SizedBox(height: 8.w),
                Row(
                  children: [
                    NetAvatar(url: record.avatar, size: 18),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        record.user,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, color: Colors.white),
                      ),
                    ),
                    Image.asset(
                      'assets/icons/like.png',
                      width: 13.w,
                      height: 13.w,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      '128',
                      style: TextStyle(fontSize: 11.sp, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _numOnly(String v) {
    final match = RegExp(r'[\d.]+').firstMatch(v);
    return match?.group(0) ?? v;
  }
}

/// 左上角鱼种图鉴入口卡片
class _FishGuideEntry extends StatelessWidget {
  final VoidCallback? onTap;

  const _FishGuideEntry({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 101.w,
        padding: EdgeInsets.fromLTRB(12.w, 12.w, 12.w, 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16.w,
              offset: Offset(0, 4.w),
            ),
          ],
        ),
        child: Column(
          children: [
            // 白底鱼图（对照设计稿）
            Container(
              width: double.infinity,
              height: 56.w,
              color: Colors.white,
              child: Image.asset(
                'assets/images/feed_fish_photo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            SizedBox(height: 8.w),
            Text(
              '鱼种图鉴',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Constants.INK,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 缩放控件（+ / −）
class _ZoomCard extends StatelessWidget {
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;

  const _ZoomCard({this.onZoomIn, this.onZoomOut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 80.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12.w,
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onZoomIn,
              child: Icon(
                RemixIcons.add_line,
                size: 20.w,
                color: Constants.INK,
              ),
            ),
          ),
          Container(width: 24.w, height: 0.5, color: Constants.BORDER),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onZoomOut,
              child: Icon(
                RemixIcons.subtract_line,
                size: 20.w,
                color: Constants.INK,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 圆形操作按钮（定位/导航）
class _CircleIconButton extends StatelessWidget {
  final double size;
  final IconData icon;
  final double iconSize;
  final Color background;
  final VoidCallback? onTap;

  const _CircleIconButton({
    required this.size,
    required this.icon,
    this.iconSize = 20,
    this.background = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12.w,
            ),
          ],
        ),
        child: Icon(icon, size: iconSize.w, color: Constants.INK),
      ),
    );
  }
}

/// 详情卡左上角小地图缩略图
class _MiniMapPainter extends CustomPainter {
  const _MiniMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = _kMapBg);

    // 水系斜带
    canvas.drawLine(
      Offset(-4, h * 0.75),
      Offset(w * 0.55, h * 1.05),
      Paint()
        ..color = const Color(0xFFACD4F4)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    // 道路
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.72, -4), Offset(w * 0.95, h + 4), road);
    canvas.drawLine(Offset(-4, h * 0.30), Offset(w * 0.5, h * 0.18), road);
    // 中心绿色圆环 pin
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.42),
      7.5,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.42),
      7.5,
      Paint()
        ..color = _kPinGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 选中钓点的深色速览卡（2.1.2 地图模式2）
class _SpotPeekCard extends StatelessWidget {
  final ExploreSpot spot;
  final VoidCallback onOpenDetail;

  const _SpotPeekCard({required this.spot, required this.onOpenDetail});

  @override
  Widget build(BuildContext context) {
    final gallery = spot.gallery.isNotEmpty
        ? spot.gallery
        : [spot.thumb, spot.record.photo];
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _kCardDark,
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24.w,
            offset: Offset(0, 8.w),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            spot.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10.w),
          Row(
            children: [
              Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: spot.parking ? _kPinGreen : _kPinRed,
                ),
                child: Icon(
                  RemixIcons.bus_2_fill,
                  size: 11.w,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                spot.parking ? '有停车场' : '没有停车场',
                style: TextStyle(fontSize: 13.sp, color: Colors.white),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  spot.areaLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: const Color(0xFF9AA0A6),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.w),
          Row(
            children: [
              for (final tag in spot.tags)
                Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: Container(
                    height: 24.w,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(fontSize: 12.sp, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.w),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF9AA0A6)),
              children: [
                const TextSpan(text: '已有 '),
                TextSpan(
                  text: '${spot.checkinCount}',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const TextSpan(text: ' 位钓友打卡成功'),
              ],
            ),
          ),
          SizedBox(height: 12.w),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) SizedBox(width: 8.w),
                Expanded(
                  child: NetImage(
                    url: gallery[i % gallery.length],
                    width: double.infinity,
                    height: 52.w,
                    borderRadius: 8,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 14.w),
          LimeButton(
            text: '到此钓鱼记录',
            height: 42,
            fontSize: 15,
            onPressed: onOpenDetail,
          ),
        ],
      ),
    );
  }
}
