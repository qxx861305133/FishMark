import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/gear_data.dart';
import 'package:FishMark/pages/gear/gear_add_page.dart';
import 'package:FishMark/pages/gear/gear_combo_add_page.dart';
import 'package:FishMark/pages/gear/gear_detail_page.dart';
import 'package:FishMark/pages/gear/gear_widgets.dart';
import 'package:FishMark/widgets/net_image.dart';

/// @desc 4.1.1 装备 - 我的装备 / 4.1.2 装备 - 装备组合
class GearPage extends StatefulWidget {
  const GearPage({super.key});

  @override
  State<GearPage> createState() => _GearPageState();
}

class _GearPageState extends State<GearPage> {
  int _subIndex = 0; // 0 我的装备 1 装备组合
  int _catIndex = 0;
  // 我的装备列表（详情编辑保存后可更新）
  final List<MockGear> _gears = List.of(GearData.gears);

  bool get _isCombo => _subIndex == 1;

  /// 右上角入口：添加装备 / 新建组合
  void _openAdd() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            _isCombo ? const GearComboAddPage() : const GearAddPage(),
      ),
    );
  }

  /// 装备详情：编辑保存后返回更新列表
  Future<void> _openDetail(MockGear gear) async {
    final updated = await Navigator.of(context).push<MockGear>(
      MaterialPageRoute(builder: (_) => GearDetailPage(gear: gear)),
    );
    if (updated == null || !mounted) return;
    setState(() {
      final i = _gears.indexWhere((g) => identical(g, gear));
      if (i >= 0) _gears[i] = updated;
    });
  }

  /// 4.1.1 顶部统计条数据（装备总数 / 鱼竿 / 渔轮 / 路亚饵 / 其他）
  List<({String label, String value, bool lime})> get _stats {
    int count(String cat) => _gears.where((g) => g.category == cat).length;
    return [
      (label: '装备总数', value: '${_gears.length}', lime: true),
      (label: '鱼竿', value: '${count('鱼竿')}', lime: false),
      (label: '渔轮', value: '${count('鱼轮')}', lime: false),
      (label: '路亚饵', value: '${count('路亚饵')}', lime: false),
      (label: '其他', value: '${count('其他')}', lime: false),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.w),
            // 顶部：返回 + 分段切换（居中）+ 添加入口
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: SizedBox(
                height: 36.w,
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Icon(
                        RemixIcons.arrow_left_s_line,
                        size: 26.w,
                        color: Constants.INK,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: GearSegmented(
                          index: _subIndex,
                          onChanged: (i) => setState(() => _subIndex = i),
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _openAdd,
                      child: Icon(
                        RemixIcons.add_line,
                        size: 24.w,
                        color: Constants.INK,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 统计条 + 分类筛选（仅我的装备）
            if (!_isCombo) ...[
              SizedBox(height: 16.w),
              _statsBar(),
              SizedBox(height: 16.w),
              _categoryBar(),
              SizedBox(height: 4.w),
            ] else ...[
              SizedBox(height: 16.w),
            ],
            Expanded(child: _isCombo ? _comboList() : _gearList()),
          ],
        ),
      ),
    );
  }

  /// 4.1.1 深色统计条：224 装备总数 / 3 鱼竿 / 12 渔轮 / 89 路亚饵 / 9 其他
  Widget _statsBar() {
    final stats = _stats;
    return Container(
      height: 76.w,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3D3D3D), Color(0xFF0C0C0C)],
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          for (int i = 0; i < stats.length; i++) ...[
            if (i > 0)
              Container(
                width: 0.5.w,
                height: 36.w,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    stats[i].value,
                    style: TextStyle(
                      fontSize: 20.sp,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: stats[i].lime ? Constants.LIME : Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    stats[i].label,
                    style: TextStyle(fontSize: 11.sp, color: kGearStatLabel),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 4.1.1 分类筛选行
  Widget _categoryBar() {
    return SizedBox(
      height: 32.w,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: GearData.categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          return GearCategoryChip(
            text: GearData.categories[index],
            active: index == _catIndex,
            onTap: () => setState(() => _catIndex = index),
          );
        },
      ),
    );
  }

  /// 4.1.1 我的装备列表
  Widget _gearList() {
    final cat = GearData.categories[_catIndex];
    final items = cat == '全部'
        ? _gears
        : _gears.where((g) => g.category == cat).toList();

    if (items.isEmpty) {
      return Center(
        child: Text(
          '暂无该分类装备',
          style: TextStyle(fontSize: 14.sp, color: Constants.GRAY_LIGHT),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.only(bottom: 24.w),
      itemCount: items.length,
      separatorBuilder: (_, _) => Divider(
        height: 0.5,
        thickness: 0.5,
        color: Constants.BORDER,
        indent: 16.w,
      ),
      itemBuilder: (context, index) {
        final gear = items[index];
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openDetail(gear),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                NetImage(
                  url: gear.image,
                  width: 88.w,
                  height: 88.w,
                  borderRadius: 8,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (gear.tag.isNotEmpty) ...[
                            GearTag(text: gear.tag, lime: gear.limeTag),
                            SizedBox(width: 8.w),
                          ],
                          Expanded(
                            child: Text(
                              gear.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: Constants.INK,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.w),
                      Text(
                        '${gear.brand} · ${gear.model}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                      SizedBox(height: 4.w),
                      Text(
                        gear.specLine,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  RemixIcons.arrow_right_s_line,
                  size: 22.w,
                  color: kGearChevron,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 4.1.2 装备组合列表
  Widget _comboList() {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 4.w, 16.w, 24.w),
      itemCount: GearData.combos.length,
      separatorBuilder: (_, _) => SizedBox(height: 14.w),
      itemBuilder: (context, index) {
        final combo = GearData.combos[index];
        return _comboCard(combo);
      },
    );
  }

  Widget _comboCard(MockGearCombo combo) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Constants.BORDER, width: 0.5.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 封面（卡片通栏）
            NetImage(url: combo.cover, height: 120.w, width: double.infinity),
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题 + 标签
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          combo.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Constants.INK,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      GearTag(text: combo.tag),
                    ],
                  ),
                  SizedBox(height: 8.w),
                  // 描述
                  Text(
                    combo.desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.sp, color: Constants.GRAY),
                  ),
                  SizedBox(height: 12.w),
                  // 组合装备缩略图
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8.w, // ✅ 直接设置每块间距为 8
                      children: [
                        for (final gear in combo.items)
                          SizedBox(
                            width: 60.w,
                            child: Column(
                              children: [
                                NetImage(
                                  url: gear.image,
                                  width: 60.w,
                                  height: 60.w,
                                  borderRadius: 8,
                                ),
                                SizedBox(height: 6.w),
                                Text(
                                  gear.shortName ?? gear.model,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    height: 1.2,
                                    color: Constants.GRAY,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.w),
                  Divider(height: 0.5, thickness: 0.5, color: Constants.BORDER),
                  SizedBox(height: 12.w),
                  // 底部统计：最近使用 / 关联鱼获
                  Row(
                    children: [
                      Text(
                        '最近使用 ',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                      Text(
                        combo.lastUsed,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Constants.TAB_TEXT_COLOR,
                        ),
                      ),
                      SizedBox(width: 24.w),
                      Text(
                        '关联鱼获 ',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Constants.GRAY,
                        ),
                      ),
                      Text(
                        '${combo.fishCount}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Constants.TAB_TEXT_COLOR,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
