import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/config/global.dart';
import 'package:FishMark/mock/mine_data.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 5.3.6 帮助与反馈（照片头 + 菜单卡片；常见问题保留下拉刷新/上拉加载演示）
class HelpFeedbackPage extends StatelessWidget {
  const HelpFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          // 强制撑满：Stack 内唯一非定位子（导航行）不撑宽，否则整个 Stack 塌缩
          fit: StackFit.expand,
          children: [
            // 顶部照片（本地水面图，与设计稿一致；固定高度避免约束塌缩）
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 200.w,
              child: Image.asset(
                'assets/images/water_bg.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Container(color: const Color(0xFF2B3A4A)),
              ),
            ),
            // 浅色面板（上移盖住照片底部，大圆角衔接）
            Positioned.fill(
              top: 180.w,
              child: Container(
                decoration: BoxDecoration(
                  color: Constants.INPUT_BG,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12.r),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(16.w, 24.w, 16.w, 24.w),
                child: _buildMenuCard(context),
              ),
            ),
            // 照片垂直中部：毛玻璃返回 + 白色标题（对照设计稿）
            // 用 Positioned 固定在顶部，避免 StackFit.expand 把导航行撑满全屏后居中
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.only(top: 2.w),
                  child: SizedBox(
                    height: 44.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          Global.t('帮助与反馈', 'Help & Feedback'),
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          left: 16.w,
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).maybePop(),
                            child: Container(
                              width: 38.w,
                              height: 38.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withValues(alpha: 0.25),
                              ),
                              child: Icon(RemixIcons.arrow_left_s_line,
                                  size: 24.w, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 菜单卡片
  Widget _buildMenuCard(BuildContext context) {
    final rows = <(IconData, String, VoidCallback)>[
      (
        RemixIcons.question_line,
        Global.t('常见问题', 'FAQ'),
        () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const _FaqListPage())),
      ),
      (
        RemixIcons.book_open_line,
        Global.t('使用指南', 'Guide'),
        () => Fluttertoast.showToast(msg: Global.t('使用指南（演示）', 'Guide (demo)')),
      ),
      (
        RemixIcons.edit_box_line,
        Global.t('问题反馈', 'Report Issue'),
        () => _showFeedbackSheet(context),
      ),
      (
        RemixIcons.message_2_line,
        Global.t('意见建议', 'Suggestions'),
        () => _showFeedbackSheet(context),
      ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Column(
        children: List.generate(rows.length, (index) {
          return Column(
            children: [
              _buildRow(rows[index].$1, rows[index].$2, rows[index].$3),
              if (index != rows.length - 1)
                Container(
                  margin: EdgeInsets.only(left: 54.w, right: 16.w),
                  height: 0.5.w,
                  color: const Color(0xFFEFEFEF),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 64.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Icon(icon, size: 22.w, color: Constants.INK),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w500,
                  color: Constants.INK,
                ),
              ),
            ),
            Icon(
              RemixIcons.arrow_right_s_line,
              size: 20.w,
              color: const Color(0xFFB8BCC4),
            ),
          ],
        ),
      ),
    );
  }

  // ===== 反馈弹层（问题反馈 / 意见建议共用）=====
  void _showFeedbackSheet(BuildContext context) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.w,
            20.w,
            20.w + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Global.t('欢迎反馈', 'Feedback'),
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: Constants.INK,
                ),
              ),
              SizedBox(height: 14.w),
              TextField(
                controller: controller,
                maxLines: 4,
                maxLength: 200,
                style: TextStyle(fontSize: 14.sp, color: Constants.INK),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Constants.INPUT_BG,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  counterText: '',
                  hintText: Global.t(
                    '请描述您遇到的问题或建议…',
                    'Describe your issue or suggestion…',
                  ),
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: Constants.GRAY_LIGHT,
                  ),
                ),
              ),
              SizedBox(height: 14.w),
              LimeButton(
                text: Global.t('提交', 'Submit'),
                height: 44,
                onPressed: () {
                  if (controller.text.trim().isEmpty) {
                    Fluttertoast.showToast(
                      msg: Global.t('请先填写反馈内容', 'Please write something first'),
                    );
                    return;
                  }
                  Navigator.of(sheetContext).pop();
                  Fluttertoast.showToast(
                    msg: Global.t(
                      '感谢您的反馈（演示）',
                      'Thanks for your feedback (demo)',
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// @desc 常见问题列表（保留下拉刷新 + 上拉加载更多演示）
class _FaqListPage extends StatefulWidget {
  const _FaqListPage();

  @override
  State<_FaqListPage> createState() => _FaqListPageState();
}

class _FaqListPageState extends State<_FaqListPage> {
  final ScrollController _scrollController = ScrollController();

  late List<Map<String, String>> _faqs;
  int _page = 0; // 已加载的追加页数
  bool _loadingMore = false;
  bool _hasMore = true; // mock：到第 3 页停止

  @override
  void initState() {
    super.initState();
    _faqs = List.of(MineData.faqs);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 上拉加载：接近底部时追加一页 mock 数据
  void _onScroll() {
    if (!_hasMore || _loadingMore) return;
    if (_scrollController.position.extentAfter < 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(seconds: 1)); // 模拟网络请求
    if (!mounted) return;
    setState(() {
      _page += 1;
      _faqs.addAll(MineData.moreFaqs(_page - 1));
      _loadingMore = false;
      if (_page >= 3) _hasMore = false;
    });
  }

  // 下拉刷新：重置列表
  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1)); // 模拟网络请求
    if (!mounted) return;
    setState(() {
      _page = 0;
      _hasMore = true;
      _faqs = List.of(MineData.faqs);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Constants.INPUT_BG,
        appBar: _buildAppBar(context),
        body: RefreshIndicator(
          color: Constants.INK,
          backgroundColor: Colors.white,
          onRefresh: _onRefresh,
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 17.w, 16.w, 40.w),
            children: [
              _buildFaqList(),
              // 加载更多状态
              if (_loadingMore)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.w),
                  child: Center(
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (!_hasMore)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.w),
                  child: Center(
                    child: Text(
                      Global.t('没有更多了', 'No more'),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: Constants.GRAY_LIGHT,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 顶部导航
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final double statusBar = MediaQuery.of(context).padding.top;
    return PreferredSize(
      preferredSize: Size.fromHeight(statusBar + 44.w),
      child: Container(
        color: Constants.INPUT_BG,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 44.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  Global.t('常见问题', 'FAQ'),
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: Constants.INK,
                  ),
                ),
                Positioned(
                  left: 10.w,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      RemixIcons.arrow_left_s_line,
                      size: 26.w,
                      color: Constants.INK,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // FAQ 列表（静态展开样式）
  Widget _buildFaqList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Column(
        children: List.generate(_faqs.length, (index) {
          final faq = _faqs[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 12.w, 14.w, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        faq['q']!,
                        style: TextStyle(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w600,
                          color: Constants.INK,
                        ),
                      ),
                    ),
                    Icon(
                      RemixIcons.question_answer_line,
                      size: 16.w,
                      color: const Color(0xFFB8BCC4),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(14.w, 6.w, 14.w, 12.w),
                child: Text(
                  faq['a']!,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.5,
                    color: Constants.GRAY,
                  ),
                ),
              ),
              if (index != _faqs.length - 1)
                Container(
                  margin: EdgeInsets.only(left: 14.w),
                  height: 0.5.w,
                  color: const Color(0xFFEFEFEF),
                ),
            ],
          );
        }),
      ),
    );
  }
}
