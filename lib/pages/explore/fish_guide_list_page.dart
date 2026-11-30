import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:FishMark/config/constants.dart';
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
    {'name': '贝加尔罗雅鱼', 'cat': '淡水', 'len': '17.31cm', 'wt': '4.2kg', 'photo': 'assets/images/feed_fish_photo.png'},
    {'name': '花鲈', 'cat': '海水', 'len': '34.6cm', 'wt': '5.1kg', 'photo': 'assets/images/water_bg.png'},
    {'name': '马口鱼', 'cat': '江河', 'len': '12.4cm', 'wt': '0.3kg', 'photo': 'assets/images/feed_fish_photo.png'},
    {'name': '麦穗鱼', 'cat': '江河', 'len': '8.6cm', 'wt': '0.1kg', 'photo': 'assets/images/water_bg.png'},
    {'name': '翘嘴鲌', 'cat': '水库', 'len': '41.2cm', 'wt': '2.8kg', 'photo': 'assets/images/feed_fish_photo.png'},
    {'name': '大口黑鲈', 'cat': '水库', 'len': '38.4cm', 'wt': '3.6kg', 'photo': 'assets/images/water_bg.png'},
    {'name': '虹鳟', 'cat': '淡水', 'len': '32.6cm', 'wt': '3.2kg', 'photo': 'assets/images/feed_fish_photo.png'},
    {'name': '真鲷', 'cat': '海水', 'len': '29.8cm', 'wt': '2.4kg', 'photo': 'assets/images/water_bg.png'},
    {'name': '鳜鱼', 'cat': '淡水', 'len': '28.5cm', 'wt': '2.9kg', 'photo': 'assets/images/feed_fish_photo.png'},
    {'name': '罗非鱼', 'cat': '江河', 'len': '24.1cm', 'wt': '1.8kg', 'photo': 'assets/images/water_bg.png'},
  ];

  List<Map<String, String>> get _list => _current == '全部'
      ? _fishes
      : _fishes.where((f) => f['cat'] == _current).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161616),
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
                  padding: EdgeInsets.fromLTRB(24.w, 12.w, 24.w, 0),
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: CircleBackButton(),
                  ),
                ),
                SizedBox(height: 20.w),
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
              Text(
                '88',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Constants.LIME,
                ),
              ),
              Text(
                ' /128',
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
                  Container(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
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

  // 分类筛选 chips
  Widget _buildCategories() {
    return SizedBox(
      height: 32.w,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 10.w),
        itemBuilder: (context, i) {
          final selected = _categories[i] == _current;
          return GestureDetector(
            onTap: () => setState(() => _current = _categories[i]),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                _categories[i],
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? Colors.black : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 双列鱼种卡
  Widget _buildGrid() {
    final list = _list;
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 4.w, 16.w, 24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.w,
        crossAxisSpacing: 12.w,
        childAspectRatio: 172 / 150,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) => _FishCard(item: list[i]),
    );
  }
}

/// 鱼种卡：金色徽章角标 + 鱼图 + 鱼名 + 记录数据
class _FishCard extends StatelessWidget {
  final Map<String, String> item;

  const _FishCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF232323),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  item['photo']!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                // 金色徽章角标（左上）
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
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10.w, 8.w, 10.w, 10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    children: [
                      const TextSpan(text: '记录  '),
                      TextSpan(
                        text: item['len']!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const TextSpan(text: '  '),
                      TextSpan(
                        text: item['wt']!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
