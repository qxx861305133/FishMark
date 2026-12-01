import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/models/catch_record.dart';
import 'package:FishMark/pages/explore/fish_species_detail.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 2.3.1 鱼种图鉴列表（深色头图 + 收集进度条 + 分类筛选 + 双列鱼种卡）
class FishGuideListPage extends StatefulWidget {
  const FishGuideListPage({super.key});

  @override
  State<FishGuideListPage> createState() => _FishGuideListPageState();
}

class _FishGuideListPageState extends State<FishGuideListPage> {
  static const _categories = ['全部', '淡水', '海水', '江河', '水库'];
  String _current = '全部';

  // mock 图鉴数据（收集 88/128）
  static const _fishes = [
    {
      'name': '贝加尔罗雅鱼',
      'cat': '淡水',
      'len': '17.31cm',
      'wt': '4.2kg',
      'photo': 'assets/images/feed_fish_photo.png',
    },
    {
      'name': '花鲈',
      'cat': '海水',
      'len': '34.6cm',
      'wt': '5.1kg',
      'photo': 'assets/images/water_bg.png',
    },
    {
      'name': '马口鱼',
      'cat': '江河',
      'len': '12.4cm',
      'wt': '0.3kg',
      'photo': 'assets/images/feed_fish_photo.png',
    },
    {
      'name': '麦穗鱼',
      'cat': '江河',
      'len': '8.6cm',
      'wt': '0.1kg',
      'photo': 'assets/images/water_bg.png',
    },
    {
      'name': '翘嘴鲌',
      'cat': '水库',
      'len': '41.2cm',
      'wt': '2.8kg',
      'photo': 'assets/images/feed_fish_photo.png',
    },
    {
      'name': '大口黑鲈',
      'cat': '水库',
      'len': '38.4cm',
      'wt': '3.6kg',
      'photo': 'assets/images/water_bg.png',
    },
    {
      'name': '虹鳟',
      'cat': '淡水',
      'len': '32.6cm',
      'wt': '3.2kg',
      'photo': 'assets/images/feed_fish_photo.png',
    },
    {
      'name': '真鲷',
      'cat': '海水',
      'len': '29.8cm',
      'wt': '2.4kg',
      'photo': 'assets/images/water_bg.png',
    },
    {
      'name': '鳜鱼',
      'cat': '淡水',
      'len': '28.5cm',
      'wt': '2.9kg',
      'photo': 'assets/images/feed_fish_photo.png',
    },
    {
      'name': '罗非鱼',
      'cat': '江河',
      'len': '24.1cm',
      'wt': '1.8kg',
      'photo': 'assets/images/water_bg.png',
    },
  ];

  List<Map<String, String>> get _list => _current == '全部'
      ? _fishes
      : _fishes.where((f) => f['cat'] == _current).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 顶部头图 + 向下渐隐到深色背景
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 300.w,
              child: ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Colors.white, Color(0xFF161616)],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  'assets/images/water_bg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(pagePadding),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99.r),
                      ),
                      child: Icon(
                        RemixIcons.arrow_left_s_line,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.w),
                _buildHeader(),
                SizedBox(height: 24.w),
                _buildCategories(),
                SizedBox(height: 14.w),
                Expanded(child: _buildGrid()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 标题 + 收集进度
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '鱼种图鉴',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6.w),
          Text(
            '路亚 x 钓鱼 x 全球鱼种科普',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: 16.w),
          // 收集进度行
          Row(
            children: [
              Text(
                '收集进度 ',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              Container(
                margin: EdgeInsets.only(bottom: 2.5.w),
                child: Text(
                  '88',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Constants.LIME,
                  ),
                ),
              ),

              Text(
                ' / 128',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              const Spacer(),
              Text(
                '68%',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.w),
          // lime 进度条
          ClipRRect(
            borderRadius: BorderRadius.circular(2.r),
            child: SizedBox(
              height: 4.w,
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.14)),
                  FractionallySizedBox(
                    widthFactor: 0.68,
                    child: Container(color: Constants.LIME),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 分类筛选 tabs（白底文字 tab + 选中荧光绿下划线 + 底部浅灰分割线）
  Widget _buildCategories() {
    return Container(
      padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
        border: const Border(
          bottom: BorderSide(color: Constants.LINE_COLOR, width: 1),
        ),
      ),
      child: SizedBox(
        height: 46.w,
        child: Row(
          children: [
            for (var i = 0; i < _categories.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _current = _categories[i]),
                child: Container(
                  margin: EdgeInsets.only(right: 28.w),
                  padding: EdgeInsets.only(top: 8.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _categories[i],
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: _categories[i] == _current
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: _categories[i] == _current
                              ? Constants.INK
                              : Constants.GRAY,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 10.w),
                        width: 24.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: _categories[i] == _current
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

  // 双列鱼种卡
  Widget _buildGrid() {
    final list = _list;
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 0.w, 16.w, 24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.w,
        crossAxisSpacing: 12.w,
        childAspectRatio: 172 / 150,
      ),
      itemCount: list.length,
      // 点击进入图鉴详情（复用 2.2.3 鱼种详情页）
      itemBuilder: (context, i) => _FishCard(
        item: list[i],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FishSpeciesDetailPage(
              species: FishSpecies(
                name: list[i]['name'],
                cover: list[i]['photo'],
                habitat: _habitatCode(list[i]['cat']!),
                record_length: list[i]['len'],
                record_weight: list[i]['wt'],
                unlocked: true,
                rarity: 'rare',
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 图鉴分类 → 栖息水域枚举
  String _habitatCode(String cat) {
    switch (cat) {
      case '海水':
        return 'sea';
      case '水库':
        return 'reservoir';
      case '江河':
        return 'river';
      default:
        return 'lake';
    }
  }
}

/// 鱼种卡：金色徽章角标 + 鱼图 + 鱼名 + 记录数据（点击进入图鉴详情）
class _FishCard extends StatelessWidget {
  final Map<String, String> item;
  final VoidCallback? onTap;

  const _FishCard({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(4.r)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 底图
            Image.asset(
              item['photo']!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: Colors.white.withValues(alpha: 0.06)),
            ),
            // 左上角金色徽章
            Positioned(
              left: 8.w,
              top: 8.w,
              child: Image.asset(
                'assets/images/badge_hex_gold.png',
                width: 30.w,
                height: 30.w,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            // 底部渐变遮罩 + 文字
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(10.w, 30.w, 10.w, 10.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item['name']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.w),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center, // 确保垂直居中对齐
                      children: [
                        // 1. 补全“记录”的样式，与截图一致（半透明白色）
                        Text(
                          '记录',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        SizedBox(width: 6.w), // 用 SizedBox 控制间距，不要用空格
                        // 2. 长度标签
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 1.w,
                          ), // 稍微增加一点垂直内边距，让圆角更好看
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(
                              3.r,
                            ), // 截图里的圆角稍大一点，3或4更合适
                          ),
                          child: Text(
                            item['len']!,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w), // 两个标签之间的间距
                        // 3. 重量标签
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 1.w,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                          child: Text(
                            item['wt']!,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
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
