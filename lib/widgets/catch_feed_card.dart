import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/widgets/net_image.dart';

/// 统一渔获双列卡（对照首页方案4：内容直接叠加在照片/黑底上，圆角 4）
/// dark=true 为黑卡：深灰渐变 + 中央鱼形剪影，仅作者行
/// image 为空时回退干净水面底图；点赞状态组件内部维护
class CatchFeedCard extends StatefulWidget {
  // 背景图（网络或本地 assets 路径），空则用水面底图
  final String? image;
  final String fishName;
  final String location;
  // 量纲：可直接带单位（自动抽取数字）
  final String length;
  final String weight;
  final String avatar;
  final String userName;
  final int likes;
  final bool liked;
  final double height;
  final bool dark;
  final VoidCallback? onTap;

  const CatchFeedCard({
    super.key,
    this.image,
    required this.fishName,
    required this.location,
    required this.length,
    required this.weight,
    required this.avatar,
    required this.userName,
    this.likes = 0,
    this.liked = false,
    this.height = 242,
    this.dark = false,
    this.onTap,
  });

  @override
  State<CatchFeedCard> createState() => _CatchFeedCardState();
}

class _CatchFeedCardState extends State<CatchFeedCard> {
  late int _likes = widget.likes;
  late bool _liked = widget.liked;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap ??
          () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Container(
          height: widget.height.w,
          color: const Color(0xFF343434),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 背景：渔获照片（无则干净水面底图）/ 黑卡深灰渐变
              if (!widget.dark)
                if (widget.image != null && widget.image!.isNotEmpty)
                  NetImage(
                    url: widget.image!,
                    fit: BoxFit.cover,
                  )
                else
                  Image.asset(
                    'assets/images/water_bg.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  )
              else ...[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF454545), Color(0xFF2E2E2E)],
                    ),
                  ),
                ),
                // 中央鱼形剪影 logo（蓝湖导出）
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 60.w),
                    child: Image.asset(
                      'assets/images/list_fish_logo.png',
                      width: 82.w,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox(),
                    ),
                  ),
                ),
              ],
              // 底部压暗渐变，承托内容
              if (!widget.dark)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: widget.height.w * 0.58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.55, 1],
                        colors: [
                          Colors.black.withValues(alpha: 0),
                          Colors.black.withValues(alpha: 0.72),
                          Colors.black.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                ),
              // 内容层
              if (!widget.dark)
                Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Spacer(),
                      Text(
                        widget.fishName,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 5.w),
                      Row(
                        children: [
                          Icon(RemixIcons.map_pin_2_fill,
                              size: 10.w, color: Colors.white70),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              widget.location,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.w),
                      Row(
                        children: [
                          _unitChip('assets/icons/cm_white.png'),
                          SizedBox(width: 5.w),
                          Text(
                            _numOnly(widget.length),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Constants.LIME,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          _unitChip('assets/icons/kg_white.png'),
                          SizedBox(width: 6.w),
                          Text(
                            _numOnly(widget.weight),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Constants.LIME,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 9.w),
                      _authorRow(),
                    ],
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Column(
                    children: [
                      const Spacer(),
                      SizedBox(height: 9.w),
                      _authorRow(),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 作者行：头像 + 昵称 + 爪印点赞
  Widget _authorRow() {
    return Row(
      children: [
        NetAvatar(url: widget.avatar, size: 20),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            widget.userName,
            style: TextStyle(fontSize: 11.sp, color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: () => setState(() {
            _liked = !_liked;
            _likes += _liked ? 1 : -1;
          }),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              // 爪印点赞：未点赞白爪印 / 已点赞橙爪印（设计稿导出）
              Image.asset(
                _liked ? 'assets/icons/like.png' : 'assets/icons/no-like.png',
                width: 14.w,
                height: 14.w,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  RemixIcons.footprint_fill,
                  size: 13.w,
                  color: _liked ? const Color(0xFFFF5E59) : Colors.white54,
                ),
              ),
              if (!widget.dark) ...[
                SizedBox(width: 4.w),
                Text(
                  _likes.toString(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // 白色 CM / KG 图标（设计稿导出）
  Widget _unitChip(String asset) {
    return Image.asset(
      asset,
      width: 15.w,
      height: 15.w,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox(),
    );
  }

  String _numOnly(String v) {
    final match = RegExp(r'[\d.]+').firstMatch(v);
    return match?.group(0) ?? v;
  }
}
