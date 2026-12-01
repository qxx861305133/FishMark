import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui'; // ImageFilter

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/log_util.dart';
import 'package:FishMark/http/api.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/models/catch_record.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 2.2.3 鱼种图鉴 - 图鉴详情：水下大图 + 属性标签 + 图鉴信息 + 成就 + 使用装备
class FishSpeciesDetailPage extends StatefulWidget {
  // 鱼种对象（列表传入，详情补充）
  final FishSpecies species;

  const FishSpeciesDetailPage({super.key, required this.species});

  @override
  State<FishSpeciesDetailPage> createState() => _FishSpeciesDetailPageState();
}

class _FishSpeciesDetailPageState extends State<FishSpeciesDetailPage> {
  late FishSpecies _species;

  // 图鉴详情演示内容（服务端暂未提供成就/装备关联数据）
  static const String _kAchievement = '钓鱼大师';
  static const String _kAchievementDesc = '钓到超过 5kg 的马口鱼获得成就';
  static const String _kGearName = '溪流轻量组合';
  static const String _kGearDesc = '溪流小型鱼种，轻量灵敏，适合马口...';

  @override
  void initState() {
    super.initState();
    _species = widget.species;
    _loadDetail();
  }

  // 加载详情补充：GET /fish-species/{species_id}
  Future<void> _loadDetail() async {
    if (_species.rid == null) return;
    try {
      final result = await Api().get(
        'fish_species_detail',
        queryParameters: {'species_id': _species.rid},
      );
      if (!mounted) return;
      if (result['success'] == true && result['data'] != null) {
        final data = Map<String, dynamic>.from(result['data']);
        final item = data['species'] ?? data;
        setState(() {
          _species = FishSpecies.fromApi(Map<String, dynamic>.from(item));
        });
      }
    } catch (e) {
      LogUtil.e('鱼种详情加载失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final species = _species;
    final unlocked = species.unlocked == true;
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(16.w, 6.w, 16.w, 6.w),
        child: Row(
          children: [
            Expanded(
              child: GhostButton(
                text: '查看组合',
                height: 46,
                onPressed: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: InkButton(
                text: '查看装备',
                height: 46,
                onPressed: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ===== 封面大图 =====
          Stack(
            children: [
              NetImage(
                url: unlocked ? species.cover : null,
                height: 336.w,
                width: double.infinity,
              ),
              // 底部压暗
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.45, 1],
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
              // 返回按钮
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.w, 0.w, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36.w,
                          height: 36.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.35),
                          ),
                          child: Icon(
                            RemixIcons.arrow_left_s_line,
                            size: 22.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // 稀有鱼种金色角标
                      if (unlocked)
                        Image.asset(
                          'assets/icons/tag.png',
                          width: 120.w,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Container(
                            width: 100.w,
                            height: 67.w,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // 鱼名 + 拉丁名 + 个人记录
              Positioned(
                left: 16.w,
                right: 16.w,
                bottom: 32.w,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 左侧：名称 / 别名 / 标签
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unlocked ? (species.name ?? '未知鱼种') : '？？？',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          if (unlocked && (species.alias ?? '').isNotEmpty) ...[
                            SizedBox(height: 4.w),
                            Text(
                              species.alias!,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontStyle: FontStyle.italic,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                          SizedBox(height: 8.w),
                          // 标签改用 Wrap，避免横向溢出
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final label in _traitLabels(species))
                                  Padding(
                                    padding: EdgeInsets.only(right: 8.w),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6.r),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 8,
                                          sigmaY: 8,
                                        ),
                                        child: Container(
                                          height: 24.w,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10.w,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                          ),
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 右侧：记录重量 / 长度
                    if (species.record_weight != null) ...[
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            species.record_weight!,
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w800,
                              color: Constants.LIME,
                            ),
                          ),
                          if (species.record_length != null)
                            Text(
                              species.record_length!,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // ===== 图鉴信息面板 =====
          Container(
            transform: Matrix4.translationValues(0, -16.w, 0),
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unlocked
                      ? (species.description ?? '暂无介绍')
                      : '钓获该鱼种后即可解锁完整图鉴信息',
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.7,
                    color: Constants.INK,
                  ),
                ),
                SizedBox(height: 8.w),
                _hairline(),
                // 渔获数量
                if (species.catch_count != null) ...[
                  _infoRow('渔获数量', '${species.catch_count} 条'),
                  _hairline(),
                ],
                // 钓获时间
                if (unlocked && (species.unlocked_at ?? '').isNotEmpty) ...[
                  _infoRow('钓获时间', species.unlocked_at!),
                  _hairline(),
                ],
                // 推荐拟饵 / 最佳季节
                if (unlocked && (species.bait ?? '').isNotEmpty) ...[
                  _infoRow('推荐拟饵', species.bait!),
                  _hairline(),
                ],
                if (unlocked && (species.season ?? '').isNotEmpty) ...[
                  _infoRow('最佳季节', species.season!),
                  _hairline(),
                ],
                // 钓获水域（有栖息地信息时展示）
                if (unlocked && (species.habitat ?? '').isNotEmpty) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 14.w),
                      child: Row(
                        children: [
                          Icon(
                            RemixIcons.map_pin_fill,
                            size: 15.w,
                            color: Constants.INK,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _habitatLabel(species.habitat),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Constants.INK,
                              ),
                            ),
                          ),
                          Icon(
                            RemixIcons.arrow_right_s_line,
                            size: 18.w,
                            color: Constants.GRAY_LIGHT,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _hairline(),
                ],
                // 成就横幅（金色描边）
                if (unlocked) ...[
                  SizedBox(height: 16.w),
                  _achievementBanner(),
                  SizedBox(height: 16.w),
                ],
                // 使用装备
                if (unlocked) ...[
                  Text(
                    '使用装备',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 10.w),
                  _gearCard(),
                ],
                SizedBox(height: 16.w),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 属性标签（栖息地 / 难度 / 活跃）
  List<String> _traitLabels(FishSpecies species) {
    final labels = <String>[];
    if ((species.habitat ?? '').isNotEmpty) {
      labels.add(_habitatLabel(species.habitat));
    }
    if (species.difficulty != null) {
      labels.add(_difficultyLabel(species.difficulty));
    }
    labels.add('活跃');
    return labels;
  }

  Widget _hairline() {
    return Container(height: 0.5, color: Constants.BORDER);
  }

  // 键值信息行
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.w),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: Constants.GRAY),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Constants.INK,
            ),
          ),
        ],
      ),
    );
  }

  // 成就横幅：金色描边 + 六边形勋章 + 领取徽章按钮
  Widget _achievementBanner() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF9C7226), Color(0xFFF3D27A), Color(0xFF9C7226)],
        ),
      ),
      padding: EdgeInsets.all(1.2.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.w),
        decoration: BoxDecoration(
          color: Constants.INK,
          borderRadius: BorderRadius.circular(11.r),
        ),
        child: Row(
          children: [
            HexMedal(style: MedalStyle.gold, size: 42),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GoldText(text: _kAchievement, fontSize: 15),
                  SizedBox(height: 4.w),
                  Text(
                    _kAchievementDesc,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF9AA0A6),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
              child: Container(
                height: 30.w,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 249, 226, 185),
                      Color(0xFFF3D27A),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: Text(
                  '领取徽章',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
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

  // 使用装备卡片
  Widget _gearCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Constants.INPUT_BG,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            NetImage(
              url: 'https://picsum.photos/seed/lj-gear-stream/200/200',
              width: 56.w,
              height: 56.w,
              borderRadius: 10,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _kGearName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    _kGearDesc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.sp, color: Constants.GRAY),
                  ),
                ],
              ),
            ),
            Icon(
              RemixIcons.arrow_right_s_line,
              size: 18.w,
              color: Constants.GRAY_LIGHT,
            ),
          ],
        ),
      ),
    );
  }

  // 栖息地文案
  String _habitatLabel(String? habitat) {
    const map = {
      'river': '江河',
      'lake': '湖泊',
      'reservoir': '水库',
      'stream': '溪流',
      'sea': '海钓',
    };
    return map[habitat] ?? (habitat ?? '淡水');
  }

  // 难度文案
  String _difficultyLabel(String? difficulty) {
    const map = {'easy': '易钓', 'medium': '进阶', 'hard': '挑战'};
    return map[difficulty] ?? '活跃';
  }
}

/// 金色渐变文字
class _GoldText extends StatelessWidget {
  final String text;
  final double fontSize;

  const _GoldText({required this.text, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE49B), Color(0xFFF3BC3F)],
      ).createShader(bounds),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize.sp,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1.1,
        ),
      ),
    );
  }
}

/// 「稀有鱼种」金色角标
class _RareBadge extends StatelessWidget {
  const _RareBadge();

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/tag.svg',
      width: 100.w,
      height: 67.w,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Container(),
    );
  }
}
