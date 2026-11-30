import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/gear_data.dart';
import 'package:FishMark/pages/gear/gear_detail_page.dart';
import 'package:FishMark/pages/gear/gear_widgets.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 4.4.1 添加装备组合
class GearComboAddPage extends StatefulWidget {
  /// 从装备详情「加入组合」进入时预填的装备（自动勾选并排在最前）
  final List<MockGear>? initialGears;

  const GearComboAddPage({super.key, this.initialGears});

  @override
  State<GearComboAddPage> createState() => _GearComboAddPageState();
}

class _GearComboAddPageState extends State<GearComboAddPage> {
  late final List<int> _selected;
  bool _isPublic = false;
  // 可选装备（编辑详情返回后可更新）
  late final List<MockGear> _candidates;

  @override
  void initState() {
    super.initState();
    final prefill = widget.initialGears ?? const <MockGear>[];
    _candidates = [
      ...prefill,
      ...GearData.comboCandidates.where(
        (g) => !prefill.any((p) => p.name == g.name),
      ),
    ];
    _selected = [for (var i = 0; i < prefill.length; i++) i];
  }

  /// 点击装备列表项 → 进入该装备详情页；详情内编辑保存后回填更新
  Future<void> _openDetail(int index) async {
    final updated = await Navigator.of(context).push<MockGear>(
      MaterialPageRoute(builder: (_) => GearDetailPage(gear: _candidates[index])),
    );
    if (updated != null && mounted) {
      setState(() => _candidates[index] = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.INPUT_BG,
      appBar: AppBar(
        backgroundColor: Constants.INPUT_BG,
        surfaceTintColor: Constants.INPUT_BG,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(RemixIcons.arrow_left_s_line,
              size: 26.w, color: Constants.INK),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          '新建组合',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: Constants.INK,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 封面 + 更换封面
                  _cover(),
                  SizedBox(height: 16.w),
                  // 组合名称
                  _nameRow(),
                  Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: Constants.BORDER),
                  // 组合描述
                  _descBlock(),
                  Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: Constants.BORDER),
                  // 是否公开
                  _publicRow(),
                  Divider(
                      height: 0.5,
                      thickness: 0.5,
                      color: Constants.BORDER),
                  SizedBox(height: 20.w),
                  // 选择组合装备
                  Text(
                    '选择组合装备',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 12.w),
                  for (int i = 0; i < _candidates.length; i++) ...[
                    _checkRow(i, _candidates[i]),
                    if (i < _candidates.length - 1)
                      Divider(
                          height: 0.5,
                          thickness: 0.5,
                          color: Constants.BORDER),
                  ],
                ],
              ),
            ),
          ),
          // 底部保存
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 16.w),
              child: InkButton(
                text: '保存组合',
                height: 48,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 封面图（右下角更换封面）
  Widget _cover() {
    return SizedBox(
      width: double.infinity,
      height: 128.w,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(
            url: 'https://picsum.photos/seed/combo-lake-1/750/420',
            borderRadius: 12,
          ),
          Positioned(
            right: 12.w,
            bottom: 12.w,
            child: GestureDetector(
              onTap: () => Fluttertoast.showToast(msg: '演示环境暂不支持'),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.w),
                decoration: BoxDecoration(
                  color: Constants.INK.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  '更换封面',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 组合名称行
  Widget _nameRow() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 14.w),
      child: Row(
        children: [
          Text('组合名称',
              style: TextStyle(fontSize: 14.sp, color: Constants.INK)),
          SizedBox(width: 2.w),
          Text(
            '*',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: kGearAsterisk,
            ),
          ),
          const Spacer(),
          Text(
            '溪流轻量组合',
            style: TextStyle(fontSize: 15.sp, color: Constants.INK),
          ),
        ],
      ),
    );
  }

  /// 组合描述块
  Widget _descBlock() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('组合描述',
              style: TextStyle(fontSize: 13.sp, color: Constants.GRAY)),
          SizedBox(height: 10.w),
          Text(
            '溪流小型鱼种，轻量灵敏，适合马口白条等。',
            style: TextStyle(
              fontSize: 15.sp,
              height: 1.5,
              color: Constants.INK,
            ),
          ),
        ],
      ),
    );
  }

  /// 是否公开行：右侧开关（关闭态浅灰紫轨道 + 白色圆钮，对照设计稿）
  Widget _publicRow() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.w),
      child: Row(
        children: [
          Text('是否公开',
              style: TextStyle(fontSize: 14.sp, color: Constants.INK)),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _isPublic = !_isPublic),
            child: Container(
              width: 46.w,
              height: 26.w,
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: _isPublic
                    ? Constants.LIME
                    : const Color(0xFFE1E1EE),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                alignment:
                    _isPublic ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 可勾选装备行：点击列表项进详情，勾选框/图标区域切换选中
  Widget _checkRow(int index, MockGear gear) {
    final checked = _selected.contains(index);
    void toggle() {
      setState(() {
        checked ? _selected.remove(index) : _selected.add(index);
      });
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(index),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.w),
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: toggle,
              child: _checkBox(checked),
            ),
            SizedBox(width: 14.w),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: toggle,
              child: NetImage(
                url: gear.image,
                width: 64.w,
                height: 64.w,
                borderRadius: 10,
              ),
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
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Constants.INK,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.w),
                  Text(
                    gear.specLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.sp, color: Constants.GRAY),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(RemixIcons.arrow_right_s_line,
                size: 20.w, color: kGearChevron),
          ],
        ),
      ),
    );
  }

  /// 圆形勾选框
  Widget _checkBox(bool checked) {
    return Container(
      width: 22.w,
      height: 22.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? Constants.LIME : Colors.white,
        border: checked
            ? null
            : Border.all(color: const Color(0xFFD9D9D9), width: 1.5),
      ),
      child: checked
          ? Icon(RemixIcons.check_line, size: 14.w, color: Constants.INK)
          : null,
    );
  }
}
