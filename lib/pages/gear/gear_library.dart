import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/mock/gear_data.dart';
import 'package:FishMark/models/gear.dart';
import 'package:FishMark/pages/gear/gear_page.dart';
import 'package:FishMark/widgets/empty_widget.dart';
import 'package:FishMark/widgets/net_image.dart';

/// @desc 4.1.1 装备大厅：顶部大图 + 官方推荐装备 + 推荐组合
class GearLibraryPage extends StatefulWidget {
  const GearLibraryPage({super.key});

  @override
  State<GearLibraryPage> createState() => _GearLibraryPageState();
}

class _GearLibraryPageState extends State<GearLibraryPage> {
  final List<Gear> _gears = [];
  final List<Map<String, dynamic>> _combos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGears();
    _loadCombos();
  }

  Future<void> _loadGears() async {
    try {
      // GET /gears：当前用户装备列表
      final result = await Api().get(
        'gears',
        queryParameters: {'page': 1, 'per_page': 100},
      );
      if (!mounted) return;
      if (result['success'] == true && result['data'] is List) {
        setState(() {
          _loading = false;
          _gears.clear();
          for (final item in result['data']) {
            _gears.add(Gear.fromApi(Map<String, dynamic>.from(item)));
          }
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      LogUtil.e('装备列表加载失败: $e');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _loadCombos() async {
    try {
      // GET /gear-combos：当前用户装备组合列表
      final result = await Api().get(
        'gear_combos',
        queryParameters: {'page': 1, 'per_page': 100},
      );
      if (!mounted) return;
      if (result['success'] == true && result['data'] is List) {
        setState(() {
          for (final item in result['data']) {
            _combos.add(Map<String, dynamic>.from(item));
          }
        });
      }
    } catch (e) {
      LogUtil.e('装备组合加载失败: $e');
    }
  }

  /// 官方推荐装备：接口数据优先，空则回退 Mock
  List<({String name, String image})> get _recommends {
    if (_gears.isNotEmpty) {
      return _gears.take(3).map((g) {
        final name = '${g.brand ?? ''} ${g.model ?? ''}'.trim();
        return (
          name: name.isEmpty ? '装备' : name,
          image: (g.images != null && g.images!.isNotEmpty)
              ? g.images!.first
              : '',
        );
      }).toList();
    }
    return GearData.comboCandidates
        .take(3)
        .map((g) => (name: g.name, image: g.image))
        .toList();
  }

  /// 推荐组合：接口数据优先，空则回退 Mock
  List<({String name, String desc, String cover, int users})> get _hallCombos {
    if (_combos.isNotEmpty) {
      return _combos.map((c) {
        final cover = (c['cover'] ?? c['image'] ?? '') as String;
        final users = c['user_count'] is int ? c['user_count'] as int : 0;
        return (
          name: (c['name'] ?? '未命名组合') as String,
          desc: (c['description'] ?? '') as String,
          cover: cover,
          users: users,
        );
      }).toList();
    }
    return GearData.combos
        .map(
          (c) => (name: c.name, desc: c.desc, cover: c.cover, users: c.users),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _body(),
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 120.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _hero(),
          // 官方推荐三卡：上移覆盖照片底部 24，随页面滚动（对照设计稿）
          Transform.translate(
            offset: Offset(0, -48.w),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (int i = 0; i < _recommends.length; i++) ...[
                    if (i > 0) SizedBox(width: 10.w),
                    Expanded(child: _recommendCard(_recommends[i])),
                  ],
                ],
              ),
            ),
          ),
          // 推荐组合（两列网格）
          Transform.translate(
            offset: Offset(0, -34.w),
            child: Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w),
              child: _hallCombos.isEmpty
                  ? const EmptyWidget(
                      text: '暂无推荐组合',
                      icon: Icons.category_outlined,
                    )
                  : _comboGrid(),
            ),
          ),
        ],
      ),
    );
  }

  /// 顶部大图 + 「我的装备」入口
  Widget _hero() {
    return SizedBox(
      width: double.infinity,
      height: 240.w,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(url: GearData.hallHero, fit: BoxFit.cover),
          // 状态栏下方右上角「我的装备」荧光绿胶囊
          Positioned(
            top: MediaQuery.of(context).padding.top + 10.w,
            right: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const GearPage())),
              child: Container(
                height: 34.w,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Constants.LIME,
                  borderRadius: BorderRadius.circular(17.r),
                  boxShadow: [
                    BoxShadow(
                      color: Constants.INK.withValues(alpha: 0.25),
                      blurRadius: 8.w,
                      offset: Offset(0, 2.w),
                    ),
                  ],
                ),
                child: Text(
                  '我的装备',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Constants.INK,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 渐变黑60%→黑100%（stops 0/0.5）+ 毛玻璃 + 阴影黑12% offset(0,1.3) blur4）
  Widget _recommendCard(({String name, String image}) item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: SizedBox(
        height: 150.w,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 渐变毛玻璃卡
            Positioned.fill(
              child: Container(
                margin: EdgeInsets.only(top: 16.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 4.w,
                      offset: const Offset(0, 1.3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(8.w, 66.w, 8.w, 10.w),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x99000000), Color(0xFF000000)],
                          stops: [0, 0.5],
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            height: 0.5.w,
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                          SizedBox(height: 4.w),
                          Text(
                            '官方推荐',
                            style: TextStyle(
                              fontSize: 13.sp,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFEDBB4E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // 白圈装备图：突出卡顶 8
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 62.w,
                  height: 62.w,
                  padding: EdgeInsets.all(3.w),
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: NetImage(url: item.image, borderRadius: 99),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 推荐组合两列网格（固定卡高 320，避免内容参差）
  Widget _comboGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.w,
        crossAxisSpacing: 12.w,
        mainAxisExtent: 290.w,
      ),
      itemCount: _hallCombos.length,
      itemBuilder: (context, i) => _hallComboCard(_hallCombos[i]),
    );
  }

  /// 组合卡片（封面通栏 + 标题/常用badge + 描述 + 装备缩略图 + 使用人数）
  Widget _hallComboCard(
    ({String name, String desc, String cover, int users}) combo,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4.r),
          border: Border.all(color: Constants.BORDER, width: 0.5.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetImage(url: combo.cover, height: 118.w, width: double.infinity),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 标题 + 「常用」badge（浅黄绿底，对照设计稿）
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            combo.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Constants.INK,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Container(
                          height: 20.w,
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(33, 88, 47, 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            '常用',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w800,
                              color: Color.fromRGBO(33, 88, 47, 1),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.w),
                    Text(
                      combo.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.4,
                        color: Constants.GRAY,
                      ),
                    ),
                    SizedBox(height: 10.w),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final gear in GearData.comboCandidates.take(3))
                          NetImage(
                            url: gear.image,
                            width: 44.w,
                            height: 44.w,
                            borderRadius: 8,
                          ),
                      ],
                    ),
                    const Spacer(),
                    Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: Constants.BORDER,
                    ),
                    SizedBox(height: 8.w),
                    Center(
                      child: Text(
                        '${combo.users}位钓友正在使用',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          // 灰绿色（对照设计稿）
                          color: Color.fromRGBO(33, 88, 47, 1),
                        ),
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
}
