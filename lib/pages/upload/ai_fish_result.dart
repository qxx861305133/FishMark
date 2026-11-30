import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/mock/report_data.dart';
import 'package:FishMark/pages/upload/catch_upload.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 3.2.3 AI识鱼 - 识别结果（深色版式：实拍图 + 鱼种资料卡）
/// @desc 3.2.3 AI识鱼 - 识别结果（深色版式：实拍图 + 鱼种资料卡）
class AiFishResultPage extends StatefulWidget {
  // 识别结果（recognition：fish_species / scientific_name / confidence / description / suggestions）
  final Map<String, dynamic> recognition;
  // 用户拍摄/选择的图片本地路径（可空：回退 mock 示例图）
  final String? imagePath;

  const AiFishResultPage({
    super.key,
    required this.recognition,
    this.imagePath,
  });

  @override
  State<AiFishResultPage> createState() => _AiFishResultPageState();
}

class _AiFishResultPageState extends State<AiFishResultPage> {
  // 深色底（近黑的墨绿）
  static const Color _kDarkBg = Color(0xFF0D1613);
  // 资料卡描边
  static Color get _cardBorder => Colors.white.withValues(alpha: 0.22);

  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // 服务端无 fish_species 视为识别失败
    final species = widget.recognition['fish_species'];
    if (species == null || species.toString().isEmpty) {
      _failed = true;
    }
  }

  // 去记录鱼获（携带识别的鱼种名）
  void _goCatchUpload() {
    final fishName = widget.recognition['fish_species']?.toString() ?? '';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CatchUploadPage(initialFishName: fishName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _kDarkBg,
        body: _failed ? _buildFailed() : _buildResult(),
        bottomNavigationBar: _failed ? _buildFailedBar() : _buildBottomBar(),
      ),
    );
  }

  // 识别失败
  Widget _buildFailed() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(RemixIcons.image_line, size: 64.w, color: Colors.white24),
          SizedBox(height: 24.w),
          Text(
            '未能识别出鱼种，换个角度试试',
            style: TextStyle(fontSize: 15.sp, color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildFailedBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 8.w, 24.w, 12.w),
        child: LimeButton(
          text: '重新识别',
          height: 48,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  // 识别结果
  Widget _buildResult() {
    final recognition = widget.recognition;
    final species = recognition['fish_species'] ?? '未知鱼种';
    final scientificName = recognition['scientific_name'];
    final description = recognition['description'];
    final suggestions = recognition['suggestions'];
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 识别照片（用户实拍优先，回退 mock 示例图）
            SizedBox(
              height: 300.w,
              width: double.infinity,
              child: widget.imagePath != null
                  ? Image.file(
                      File(widget.imagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const NetImagePlaceholder(),
                    )
                  : NetImage(
                      url: ReportData.aiFishResult.image,
                      width: double.infinity,
                      height: 300.w,
                    ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(24.w),
                children: [
                  // 鱼种名卡
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: _cardBorder, width: 1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          species.toString(),
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (scientificName != null &&
                            scientificName.toString().isNotEmpty) ...[
                          SizedBox(height: 6.w),
                          Text(
                            scientificName.toString(),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontStyle: FontStyle.italic,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 16.w),
                  // 说明卡
                  Container(
                    constraints: BoxConstraints(minHeight: 360.w),
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: _cardBorder, width: 1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (description != null &&
                            description.toString().isNotEmpty)
                          Text(
                            description.toString(),
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.white,
                              height: 1.7,
                            ),
                          ),
                        if (suggestions is List && suggestions.isNotEmpty) ...[
                          SizedBox(height: 16.w),
                          Text(
                            suggestions.map((s) => '· $s').join('\n'),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white60,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // 左上角关闭
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.w),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Icon(
                  RemixIcons.close_line,
                  size: 24.w,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 底部：保存鱼获（荧光绿胶囊）
  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 8.w, 24.w, 12.w),
        child: LimeButton(
          text: '保存鱼获',
          height: 48,
          onPressed: _goCatchUpload,
        ),
      ),
    );
  }
}
