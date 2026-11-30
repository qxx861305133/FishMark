import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/widgets/net_image.dart';

/// @desc 4.5.1 图文详情
/// 注意：滚动内容不要用 Positioned.fill 包裹（iOS 模拟器上会触发光栅化异常导致整页空白），
/// 浮动按钮以 Positioned(top:0) 叠加在滚动视图之上。
class ArticleDetailPage extends StatefulWidget {
  const ArticleDetailPage({super.key});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  // 头图 / 正文配图（沿用 mock 数据 picsum 图源风格）
  static const String _heroUrl =
      'https://picsum.photos/seed/luji-article-hero/750/660';
  static const String _inlineUrl =
      'https://picsum.photos/seed/luji-article-inline/750/300';

  static const String _title = '富春江岸的六小时：我的第一场路亚公开赛';
  static const String _meta = '2026年12月22日 18:36 发布 · 杭州';
  static const List<String> _paragraphs = [
    '凌晨五点半，建德梅城的天还浸在灰蓝色里。我把车停在姚坞码头停车场时，后备厢里的竿包还带着夜露的凉。这是我第一次正经参加省级路亚赛——2026年浙江省岸钓路亚大赛，报完名的那半个月，我几乎把富春江这一段的卫星图翻烂了，标点标了十七八个，真站在赛场边，手心还是出了汗。',
    '六点报到检录，塑料号码布别在冲锋衣胸口，裁判挨个验竿：竿长不超 2.4 米，单竿单饵，无倒刺钩，活饵、探鱼器一律禁带。规则讲得很清楚：一日两轮，每轮两小时，分 A、B 两个钓区，第一场结束互换钓位；有效鱼种鲈鱼 3 尾、翘嘴 2 尾，一共 5 尾计入成绩，用的是“称 6 选 5”的规则——可以称 6 次，最后挑最重的 5 尾算总重，倒积分制排名。我捏着手里的抽签条，A17 号钓位，在一片芦苇荡边缘，不算黄金位，但也不差。',
    '第一轮从六点半开始，我贴着芦苇荡边缘用 7 克 VIB 一路搜过去，十点半才迎来第一口——竿尖猛地一弯，一尾四十二公分的鲈鱼被拽出水面，入护那一刻手心全是汗。换到 B 区后照方抓药，第二场又在倒树回水湾里补上一尾翘嘴，最终 5 尾鱼总重 6.84 公斤。',
    '下午四点称鱼，裁判一条条过秤、报数，我的成绩停在第九名，离晋级区只差两个名次。收拾装备时天已经擦黑，梅城的风从江面上吹过来，还是带着那股熟悉的腥味。名次当然重要，但更让我高兴的是，这一路练出来的抛投和标点判断，第一次在正经比赛里被验证了。回程路上我就在盘算：下一场，把芦苇荡边缘那几个标点再摸细一点。',
  ];

  @override
  Widget build(BuildContext context) {
    // 状态栏位于深色头图上，使用浅色（白色）图标
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 顶部全宽大图（约 40% 屏高）
                  NetImage(
                    url: _heroUrl,
                    width: double.infinity,
                    height: 340.w,
                  ),
                  // 标题 + meta
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.w, 16.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title,
                          style: TextStyle(
                            fontSize: 22.sp,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: Constants.INK,
                          ),
                        ),
                        SizedBox(height: 12.w),
                        Text(
                          _meta,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Constants.GRAY,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 22.w),
                  // 圆角配图卡（左右边距 12）
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: NetImage(
                      url: _inlineUrl,
                      width: double.infinity,
                      height: 150.w,
                      borderRadius: 8,
                    ),
                  ),
                  // 正文多段
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.w, 16.w, 48.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < _paragraphs.length; i++) ...[
                          if (i > 0) SizedBox(height: 16.w),
                          Text(
                            _paragraphs[i],
                            style: TextStyle(
                              fontSize: 16.sp,
                              height: 1.7,
                              color: Constants.INK,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 顶部浮动按钮：返回（半透明白圆角方块）+ 分享（半透明白圆形）
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _topButton(
                        icon: RemixIcons.arrow_left_s_line,
                        iconSize: 22.w,
                        circle: false,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      _topButton(
                        icon: RemixIcons.share_2_line,
                        iconSize: 17.w,
                        circle: true,
                        onTap: () =>
                            Fluttertoast.showToast(msg: '分享功能即将上线'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 头图上的浮动按钮（半透明白底）
  Widget _topButton({
    required IconData icon,
    required double iconSize,
    required bool circle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.w,
        height: 32.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.28),
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}
