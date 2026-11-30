import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/mock/report_data.dart';
import 'package:FishMark/utils/media_picker_util.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 3.5.1 添加装备（记录流程内：照片真实上传，提交走 gear_submit）
class GearAddPage extends StatefulWidget {
  const GearAddPage({super.key});

  @override
  State<GearAddPage> createState() => _GearAddPageState();
}

class _GearAddPageState extends State<GearAddPage> {
  // 本地选取的装备照片（真实选图，提交时上传）
  final List<XFile> _pickedPhotos = [];
  // 表单行输入（label → controller）
  late final Map<String, TextEditingController> _rowControllers = {
    for (final row in ReportData.gearForm.rows)
      row[0]: TextEditingController(text: row[1]),
  };
  late final TextEditingController _remarkController =
      TextEditingController(text: ReportData.gearForm.remark);
  // 品牌联想
  final FocusNode _brandFocus = FocusNode();
  static const List<String> _brandSuggestions = [
    'Shimano',
    'Daiwa',
    'Megabass',
    'Abu Garcia',
    'Major Craft',
  ];
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _brandFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    for (final c in _rowControllers.values) {
      c.dispose();
    }
    _remarkController.dispose();
    _brandFocus.dispose();
    super.dispose();
  }

  // 当前品牌联想词（聚焦时按输入过滤）
  List<String> get _filteredBrands {
    if (!_brandFocus.hasFocus) return const [];
    final query = (_rowControllers['品牌']?.text ?? '').trim().toLowerCase();
    return _brandSuggestions
        .where((b) => b.toLowerCase().contains(query))
        .toList();
  }

  // 从相册选图（含权限处理）
  Future<void> _pickPhotos() async {
    final remain = Constants.SELECTED_MAX_COUNT - _pickedPhotos.length;
    if (remain <= 0) {
      Fluttertoast.showToast(msg: '最多上传${Constants.SELECTED_MAX_COUNT}张照片');
      return;
    }
    final files = await MediaPickerUtil.pickImages(context, maxCount: remain);
    if (!mounted || files.isEmpty) return;
    setState(() => _pickedPhotos.addAll(files));
  }

  // 选择品牌联想项
  void _selectBrand(String brand) {
    _rowControllers['品牌']?.text = brand;
    _brandFocus.unfocus();
    setState(() {});
  }

  // 保存：提交装备信息（照片上传端点待服务端上线后接入）
  Future<void> _save() async {
    final brand = _rowControllers['品牌']?.text.trim() ?? '';
    final model = _rowControllers['型号']?.text.trim() ?? '';
    if (brand.isEmpty) {
      Fluttertoast.showToast(msg: '请填写品牌');
      return;
    }
    if (model.isEmpty) {
      Fluttertoast.showToast(msg: '请填写型号');
      return;
    }
    _brandFocus.unfocus();
    setState(() => _submitting = true);
    try {
      // TODO: 照片上传端点待服务端上线后接入，届时上传照片换取 asset_ids
      final result = await Api().post('gears', data: {
        'name': '$brand $model',
        'category': 'rod',
        'specifications': {
          for (final entry in _rowControllers.entries)
            if (entry.key != '品牌' && entry.key != '型号')
              entry.key: entry.value.text.trim(),
        },
        'description': _remarkController.text.trim(),
        'asset_ids': <int>[],
      });
      if (!mounted) return;
      if (result['success'] == true) {
        Fluttertoast.showToast(msg: '装备已入库');
        Navigator.of(context).pop();
      } else {
        setState(() => _submitting = false);
        final error = result['error'];
        Fluttertoast.showToast(
            msg: error is Map ? error['message'] ?? '保存失败' : '保存失败');
      }
    } catch (e) {
      LogUtil.e('装备提交失败: $e');
      if (!mounted) return;
      setState(() => _submitting = false);
      Fluttertoast.showToast(msg: '$e'.replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final gear = ReportData.gearForm;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(RemixIcons.arrow_left_line, size: 24.w, color: Constants.INK),
        ),
        title: Text(
          '添加装备',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Constants.INK,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24.w, 8.w, 24.w, 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // 照片 + 上传卡片（mock 示例图 + 本地真实选图）
          Wrap(
            spacing: 12.w,
            runSpacing: 12.w,
            children: [
              for (final url in gear.photos)
                NetImage(
                  url: url,
                  width: 104.w,
                  height: 104.w,
                  fit: BoxFit.cover,
                  borderRadius: 12.r,
                ),
              for (var i = 0; i < _pickedPhotos.length; i++)
                _localPhoto(_pickedPhotos[i], i),
              _uploadCard(),
            ],
          ),
          SizedBox(height: 8.w),
          // 表单行
          for (final row in ReportData.gearForm.rows) ...[
            if (row[0] == '品牌') _brandRow() else _formRow(row),
            Container(height: 1, color: Constants.BORDER),
          ],
          // 备注
          SizedBox(height: 16.w),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2.w),
                child: Text(
                  '备注',
                  style: TextStyle(fontSize: 15.sp, color: Constants.INK),
                ),
              ),
              SizedBox(width: 36.w),
              Expanded(
                child: TextFormField(
                  controller: _remarkController,
                  minLines: 2,
                  maxLines: 4,
                  style: TextStyle(fontSize: 14.sp, color: Constants.INK, height: 1.7),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
          Container(height: 1, color: Constants.BORDER),
          SizedBox(height: 4.w),
        ],
        ),
      ),
      // 保存：固定底部
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 8.w, 24.w, 12.w),
          child: InkButton(
            text: _submitting ? '保存中…' : '保 存',
            height: 48,
            onPressed: _submitting ? null : _save,
          ),
        ),
      ),
    );
  }

  // 本地照片缩略图（可删除）
  Widget _localPhoto(XFile file, int index) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Image.file(
            File(file.path),
            width: 104.w,
            height: 104.w,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -6.w,
          right: -6.w,
          child: GestureDetector(
            onTap: () => setState(() => _pickedPhotos.removeAt(index)),
            child: Container(
              width: 18.w,
              height: 18.w,
              decoration: const BoxDecoration(
                color: Constants.INK,
                shape: BoxShape.circle,
              ),
              child: Icon(RemixIcons.close_fill, size: 10.w, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  // 上传照片卡片
  Widget _uploadCard() {
    return GestureDetector(
      onTap: _pickPhotos,
      child: Container(
        height: 104.w,
        width: 104.w,
        decoration: BoxDecoration(
          color: Constants.INPUT_BG,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(RemixIcons.add_circle_fill,
                size: 22.w, color: const Color(0xFF64748B)),
            SizedBox(height: 6.w),
            Text(
              '上传照片',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Constants.INK,
              ),
            ),
            SizedBox(height: 2.w),
            Text(
              '（支持多张）',
              style: TextStyle(fontSize: 10.sp, color: Constants.GRAY_LIGHT),
            ),
          ],
        ),
      ),
    );
  }

  // 常规表单行：label 左 + 输入右
  Widget _formRow(List<String> row) {
    return SizedBox(
      height: 52.w,
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row[0],
                style: TextStyle(fontSize: 15.sp, color: Constants.INK),
              ),
              if (row[0] == '型号') ...[
                SizedBox(width: 2.w),
                Text(
                  '*',
                  style: TextStyle(
                      fontSize: 15.sp, color: Constants.ERROR_COLOR),
                ),
              ],
            ],
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: TextFormField(
              controller: _rowControllers[row[0]],
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: Constants.INK,
              ),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 品牌行（聚焦时下方浮出品牌联想列表，覆盖后续表单行）
  Widget _brandRow() {
    final suggestions = _filteredBrands;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: 52.w,
          child: Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '品牌',
                    style: TextStyle(fontSize: 15.sp, color: Constants.INK),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    '*',
                    style: TextStyle(
                        fontSize: 15.sp, color: Constants.ERROR_COLOR),
                  ),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: TextFormField(
                  controller: _rowControllers['品牌'],
                  focusNode: _brandFocus,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: Constants.INK,
                  ),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
        if (suggestions.isNotEmpty)
          Positioned(
            top: 52.w,
            left: 0,
            right: 0,
            child: Material(
              color: Colors.white,
              elevation: 6,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(12.r),
              child: Column(
                children: [
                  for (var i = 0; i < suggestions.length; i++) ...[
                    InkWell(
                      onTap: () => _selectBrand(suggestions[i]),
                      child: Container(
                        height: 52.w,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Row(
                          children: [
                            _brandLogo(suggestions[i]),
                            SizedBox(width: 12.w),
                            Text(
                              suggestions[i],
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: Constants.INK,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i < suggestions.length - 1)
                      Container(height: 1, color: Constants.BORDER),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  // 品牌联想 LOGO 占位（白底描边 + 品牌名大写）
  Widget _brandLogo(String brand) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: const Color(0xFF1B4F9C), width: 1.5.w),
      ),
      child: Text(
        brand.toUpperCase(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: const Color(0xFF1B4F9C),
        ),
      ),
    );
  }
}
