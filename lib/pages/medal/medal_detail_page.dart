import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/pages/medal/medal_achieved_sheet.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 1.2.2 徽章详情 / 挑战详情（暗色顶部 + 白色面板上移遮盖 + 徽章骑缝悬浮）
class MedalDetailPage extends StatelessWidget {
  final MockChallenge challenge;

  const MedalDetailPage({super.key, required this.challenge});

  /// 暗色区高度
  static const double _kDarkH = 320;

  @override
  Widget build(BuildContext context) {
    final claimable = challenge.status == ChallengeStatus.claimable;
    final goalNum = RegExp(r'^\d+').firstMatch(challenge.goal)?.group(0) ?? '125';
    final goalText = challenge.goal.replaceFirst(RegExp(r'^\d+\s*'), '');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // 滚动内容：暗色头区 + 白色圆角面板（min-height 撑满视口）
            LayoutBuilder(builder: (context, viewport) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: viewport.maxHeight),
                  child: IntrinsicHeight(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 顶部暗色区（暖黑渐变）
                            Container(
                              height: _kDarkH.w,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF26211C),
                                    Color(0xFF121110)
                                  ],
                                ),
                              ),
                            ),
                            // 白色圆角面板：上移 56 遮住暗色区底部（与首页遮盖约定一致）
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(16.r)),
                                ),
                                transform: Matrix4.translationValues(
                                    0, -56.w, 0),
                                padding: EdgeInsets.only(
                                    top: 64.w + 56.w, bottom: 140.w),
                                child: Column(
                                  children: [
                                    Text(
                                      challenge.title,
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Constants.INK,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 12.w),
                                    Text.rich(
                                      TextSpan(
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Constants.GRAY_LIGHT,
                                        ),
                                        children: [
                                          const TextSpan(text: '解锁条件 '),
                                          TextSpan(
                                            text: goalNum,
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.w800,
                                              color: Constants.INK,
                                            ),
                                          ),
                                          TextSpan(text: ' $goalText'),
                                        ],
                                      ),
                                    ),
                                    if (challenge.grantedDate != null) ...[
                                      SizedBox(height: 16.w),
                                      Text(
                                        challenge.grantedDate!,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Constants.GRAY_LIGHT,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        // 勋章：骑缝悬浮在暗区与白面板交界
                        Positioned(
                          top: (_kDarkH - 56 - 55).w,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF7D774)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 36.w,
                                    spreadRadius: 4.w,
                                  ),
                                ],
                              ),
                              child: HexMedal(
                                  style: challenge.style, size: 110),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            // 顶部导航：返回 + 标题
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                    16.w, MediaQuery.of(context).padding.top + 8.w, 16.w, 8.w),
                child: SizedBox(
                  height: 40.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 0,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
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
                      Text(
                        '挑战详情',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 底部操作：置顶徽章 + 领取徽章
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: MediaQuery.of(context).padding.bottom + 20.w,
              child: Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      text: '置顶徽章',
                      height: 46,
                      onPressed: () => Fluttertoast.showToast(msg: '已置顶该徽章（演示）'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: LimeButton(
                      text: '领取徽章',
                      height: 46,
                      background:
                          claimable ? null : Constants.INPUT_BG,
                      textColor: claimable ? null : Constants.GRAY_LIGHT,
                      onPressed: claimable
                          ? () => MedalAchievedSheet.show(context)
                          : () => Fluttertoast.showToast(msg: '该徽章暂不可领取'),
                    ),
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
