import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:latlong2/latlong.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/models/spot.dart';
import 'package:FishMark/widgets/empty_widget.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/tdt_tile_layers.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 2.1.3 钓点详情页：地图预览 + 钓点信息卡 + 创建者 + 常见鱼种 + 钓友点评
class SpotDetailPage extends StatefulWidget {
  // 钓点ID
  final String? rid;

  const SpotDetailPage({super.key, this.rid});

  @override
  State<SpotDetailPage> createState() => _SpotDetailPageState();
}

class _SpotDetailPageState extends State<SpotDetailPage> {
  Spot? _spot;
  final List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;

  static const Color _iconMuted = Color(0xFFC6CFDA);

  @override
  void initState() {
    super.initState();
    _loadDetail();
    _loadReviews();
  }

  // 加载详情：GET /spots/{spot_id}
  Future<void> _loadDetail() async {
    try {
      final result = await Api().get(
        'spot_detail',
        queryParameters: {'spot_id': widget.rid},
      );
      if (!mounted) return;
      if (result['success'] == true && result['data'] != null) {
        final data = Map<String, dynamic>.from(result['data']);
        final item = data['spot'] ?? data;
        setState(() {
          _spot = Spot.fromApi(Map<String, dynamic>.from(item));
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      LogUtil.e('钓点详情加载失败: $e');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  // 加载打卡记录：GET /spots/{spot_id}/checkins
  Future<void> _loadReviews() async {
    try {
      final result = await Api().get(
        'spot_checkins',
        queryParameters: {
          'spot_id': widget.rid,
          'page': 1,
          'per_page': 20,
        },
      );
      if (!mounted) return;
      if (result['success'] == true && result['data'] is List) {
        setState(() {
          for (final item in result['data']) {
            _reviews.add(Map<String, dynamic>.from(item));
          }
        });
      }
    } catch (e) {
      LogUtil.e('钓点打卡记录加载失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.INPUT_BG,
      // 打卡记录按钮固定在底部，不随内容滚动
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(16.w, 6.w, 16.w, 6.w),
        child: InkButton(
          text: '打卡记录',
          height: 48,
          // 点击返回上一页
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _spot == null
              ? const EmptyWidget(text: '钓点不存在或已下架')
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    final spot = _spot!;
    final LatLng? center = (spot.lat != null && spot.lng != null)
        ? LatLng(spot.lat!, spot.lng!)
        : null;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ===== 顶部地图预览（静态，不可交互）+ 返回按钮 =====
        Stack(
          children: [
            SizedBox(
              height: 236.w,
              width: double.infinity,
              child: center == null
                  ? NetImage(
                      url: spot.cover,
                      width: double.infinity,
                      height: double.infinity,
                    )
                  : FlutterMap(
                      options: MapOptions(
                        initialCenter: center,
                        initialZoom: 15,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none,
                        ),
                      ),
                      children: tdtTileLayers(context: context),
                    ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 12.w,
                            ),
                          ],
                        ),
                        child: Icon(RemixIcons.arrow_left_s_line,
                            size: 22.w, color: Constants.INK),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // ===== 白色信息面板 =====
        Container(
          transform: Matrix4.translationValues(0, -16.w, 0),
          padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w),
          decoration: BoxDecoration(
            color: Constants.INPUT_BG,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 钓点信息卡
              _buildSpotHeaderCard(spot),
              SizedBox(height: 12.w),
              // 创建者卡片
              if (spot.uid != null) ...[
                _buildCreatorCard(spot),
                SizedBox(height: 12.w),
              ],
              // 常见鱼种
              if (spot.fish_names != null && spot.fish_names!.isNotEmpty) ...[
                _buildFishSection(spot),
                SizedBox(height: 12.w),
              ],
              // 收费/开放时间
              _buildInfoSection(spot),
              SizedBox(height: 12.w),
              // 点评
              _buildReviewSection(spot),
              SizedBox(height: 8.w),
            ],
          ),
        ),
      ],
    );
  }

  // 钓点信息卡：小地图缩略图 + 标题/类型/打卡数 + 爪印/导航按钮
  Widget _buildSpotHeaderCard(Spot spot) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: const Color(0xFFEAF2FB),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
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
                  spot.name ?? '',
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
                    Container(
                      height: 20.w,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Constants.LIME,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        _typeLabel(spot.type),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: Constants.INK,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        spot.address ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12.sp, color: Constants.GRAY),
                      ),
                    ),
                  ],
                ),
                if ((spot.reviews_count ?? 0) > 0) ...[
                  SizedBox(height: 6.w),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                          fontSize: 12.sp, color: Constants.GRAY),
                      children: [
                        const TextSpan(text: '已有 '),
                        TextSpan(
                          text: '${spot.reviews_count}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: Constants.INK,
                          ),
                        ),
                        const TextSpan(text: ' 位钓友打卡成功'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            children: [
              _PawButton(
                size: 34.w,
                background: const Color(0xFFE9A254),
                iconColor: Colors.white,
                onTap: () => Fluttertoast.showToast(msg: '打卡成功！'),
              ),
              SizedBox(height: 8.w),
              GestureDetector(
                onTap: () => Fluttertoast.showToast(msg: '正在打开导航…'),
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Constants.LIME,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12.w,
                      ),
                    ],
                  ),
                  child: Icon(RemixIcons.navigation_fill,
                      size: 16.w, color: Constants.INK),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 创建者卡片
  Widget _buildCreatorCard(Spot spot) {
    return GestureDetector(
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            NetImage(
              url: 'https://picsum.photos/seed/lj-user-${spot.uid}/120/120',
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
                        '用户昵称',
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
                  Text(
                    '${spot.created_at ?? ''}  标记地点',
                    style: TextStyle(
                        fontSize: 12.sp, color: Constants.GRAY),
                  ),
                ],
              ),
            ),
            Icon(RemixIcons.arrow_right_s_line,
                size: 20.w, color: _iconMuted),
          ],
        ),
      ),
    );
  }

  // 常见鱼种瓷片区
  Widget _buildFishSection(Spot spot) {
    final names = spot.fish_names!.take(4).toList();
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          Row(
            children: [
              for (final name in names)
                Expanded(child: _FishTile(name: name)),
            ],
          ),
        ],
      ),
    );
  }

  // 收费/开放时间/介绍
  Widget _buildInfoSection(Spot spot) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _buildInfoRow(RemixIcons.coin_line, '收费说明', spot.fee ?? '免费'),
          SizedBox(height: 12.w),
          _buildInfoRow(RemixIcons.time_line, '开放时间', spot.open_time ?? '全天'),
          if (spot.description != null &&
              spot.description!.isNotEmpty) ...[
            SizedBox(height: 12.w),
            _buildInfoRow(RemixIcons.information_line, '详细介绍',
                spot.description!),
          ],
        ],
      ),
    );
  }

  // 点评
  Widget _buildReviewSection(Spot spot) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '钓友点评 (${spot.reviews_count ?? _reviews.length})',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Constants.INK,
            ),
          ),
          SizedBox(height: 12.w),
          _reviews.isEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.w),
                  child: const EmptyWidget(text: '还没有点评，钓过就来评价吧'),
                )
              : Column(
                  children: _reviews.map(_buildReviewItem).toList(),
                ),
        ],
      ),
    );
  }

  // 信息行
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.w, color: Constants.INK),
        SizedBox(width: 8.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: Constants.TEXT_SECONDARY_COLOR,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              color: Constants.TEXT_DEFAULT_COLOR,
            ),
          ),
        ),
      ],
    );
  }

  // 点评项
  Widget _buildReviewItem(Map<String, dynamic> review) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Constants.INPUT_BG,
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NetImage(
                url: review['user']?['avatar'],
                width: 28.w,
                height: 28.w,
                borderRadius: 14.w,
              ),
              SizedBox(width: 8.w),
              Text(
                review['user']?['nickname'] ?? '钓友',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                review['created_at'] ?? '',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Constants.TEXT_LIGHT_COLOR,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.w),
          Text(
            review['content'] ?? '',
            style: TextStyle(
              fontSize: 13.sp,
              color: Constants.TEXT_DEFAULT_COLOR,
            ),
          ),
        ],
      ),
    );
  }

  // 钓点类型文案
  String _typeLabel(String? type) {
    const map = {
      'river': '江河',
      'lake': '湖泊',
      'reservoir': '水库',
      'sea': '海钓',
      'pond': '黑坑',
    };
    return map[type] ?? '钓点';
  }
}

// ===== 通用小部件 =====

/// 爪印圆钮（打卡按钮）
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
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: background),
          padding: EdgeInsets.all(size * 0.22),
          child: CustomPaint(
            painter: _ColoredPawPainter(color: iconColor),
          ),
        ),
      ),
    );
  }
}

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

/// 鱼种瓷片（常见鱼种）
class _FishTile extends StatelessWidget {
  final String name;

  const _FishTile({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 64.w,
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Constants.INPUT_BG,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: NetImage(
              url:
                  'https://picsum.photos/seed/lj-species-$name/240/200',
              width: double.infinity,
              height: double.infinity,
              borderRadius: 8,
            ),
          ),
          SizedBox(height: 7.w),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.sp, color: Constants.INK),
          ),
        ],
      ),
    );
  }
}

/// 详情卡左上角小地图缩略图（白色地图 + 蓝色定位 pin）
class _MiniMapPainter extends CustomPainter {
  const _MiniMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEDF3F8));

    // 水系斜带
    canvas.drawLine(
      Offset(-4, h * 0.72),
      Offset(w * 0.5, h * 1.05),
      Paint()
        ..color = const Color(0xFFACD4F4)
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
    // 道路
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.7, -4), Offset(w * 0.95, h + 4), road);
    canvas.drawLine(Offset(-4, h * 0.28), Offset(w * 0.55, h * 0.16), road);
    // 中心蓝色定位 pin
    final pin = Offset(w * 0.5, h * 0.42);
    canvas.drawShadow(
        ui.Path()
          ..addOval(Rect.fromCircle(center: pin, radius: 9)),
        Colors.black,
        4,
        true);
    canvas.drawCircle(pin, 9, Paint()..color = const Color(0xFF2B7BE4));
    canvas.drawCircle(pin, 3.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
