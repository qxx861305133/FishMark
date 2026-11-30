import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/mock/report_data.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 3.3.4 渔获详情（设计稿 mock 数据：马口鱼）
class CatchDetailPage extends StatelessWidget {
  const CatchDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(context),
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 20.w, 24.w, 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 鱼种描述
                        Text(
                          '马口鱼，鲤形目鲤科马口鱼属。体型修长，性格活跃，攻击性强，'
                          '是广受路亚爱好者喜爱的目标鱼种。',
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: Constants.INK,
                            height: 1.7,
                          ),
                        ),
                        SizedBox(height: 8.w),
                        _infoRow('渔获数量', value: '26条'),
                        _infoRow('钓获时间', value: '10月11日 15:30'),
                        // 钓点行（带定位图标 + 箭头）
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: Container(
                            height: 52.w,
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Constants.BORDER),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(RemixIcons.map_pin_fill,
                                    size: 16.w, color: Constants.INK),
                                SizedBox(width: 8.w),
                                Text(
                                  '青龙湖水库',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    color: Constants.INK,
                                  ),
                                ),
                                const Spacer(),
                                Icon(RemixIcons.arrow_right_s_line,
                                    size: 18.w, color: Constants.GRAY_LIGHT),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20.w),
                        // 成就勋章横幅
                        _medalBanner(),
                        SizedBox(height: 20.w),
                        // 使用装备
                        Text(
                          '使用装备',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: Constants.INK,
                          ),
                        ),
                        SizedBox(height: 12.w),
                        _comboCard(),
                        SizedBox(height: 8.w),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 底部操作：查看组合 / 查看装备
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 8.w, 24.w, 12.w),
              child: Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      text: '查看组合',
                      height: 48,
                      onPressed: () =>
                          Fluttertoast.showToast(msg: '组合详情开发中'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: InkButton(
                      text: '查看装备',
                      height: 48,
                      onPressed: () =>
                          Fluttertoast.showToast(msg: '装备详情开发中'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 头图：鱼种名 / 学名 / 重量长度 / 标签浮层
  Widget _hero(BuildContext context) {
    return Stack(
      children: [
        NetImage(
          url: ReportData.catchRecord.photo,
          width: double.infinity,
          height: 300.w,
          fit: BoxFit.cover,
        ),
        // 底部压暗渐变，保证文字可读
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 140.w,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
          ),
        ),
        // 返回按钮
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.w),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    RemixIcons.arrow_left_s_line,
                    size: 22.w,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        // 信息浮层
        Positioned(
          left: 24.w,
          right: 24.w,
          bottom: 16.w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '马口鱼',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4.w),
                        Text(
                          'Opsariichthys bidens',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontStyle: FontStyle.italic,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '6.25kg',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: Constants.LIME,
                        ),
                      ),
                      SizedBox(height: 2.w),
                      Text(
                        '16.34cm',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 10.w),
              Row(
                children: [
                  for (final tag in const ['溪流', '路亚热门', '活跃']) ...[
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(fontSize: 11.sp, color: Colors.white),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 成就勋章横幅
  Widget _medalBanner() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          const HexMedal(style: MedalStyle.gold, size: 44),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '钓鱼大师',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.w),
                Text(
                  '钓到超过 5kg 的马口鱼获得成就',
                  style: TextStyle(fontSize: 12.sp, color: Colors.white54),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () => Fluttertoast.showToast(msg: '前往徽章墙领取'),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.w),
              decoration: BoxDecoration(
                color: Constants.LIME,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '领取徽章',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Constants.INK,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 使用装备组合卡
  Widget _comboCard() {
    final combo = ReportData.combos.first;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '组合详情开发中'),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Constants.INPUT_BG,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: NetImage(
                url: combo.image,
                width: 56.w,
                height: 56.w,
                fit: BoxFit.cover,
                borderRadius: 8.r,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    combo.name,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    combo.desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Constants.GRAY_LIGHT,
                    ),
                  ),
                ],
              ),
            ),
            Icon(RemixIcons.arrow_right_s_line,
                size: 18.w, color: Constants.GRAY_LIGHT),
          ],
        ),
      ),
    );
  }

  // 信息行
  Widget _infoRow(String label, {required String value}) {
    return Container(
      height: 52.w,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Constants.BORDER)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 15.sp, color: Constants.GRAY),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Constants.INK,
            ),
          ),
        ],
      ),
    );
  }
}
