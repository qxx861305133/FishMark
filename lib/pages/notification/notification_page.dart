import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/mock/design_data.dart';
import 'package:FishMark/widgets/net_image.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 1.3.1 / 1.3.2 / 1.3.3 消息通知（官方消息 / 点赞 / 评论回复 三个圆形图标 Tab）
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int _tab = 0;

  late List<MockOfficialMessage> _officialMessages;
  late List<MockLikeMessage> _likeMessages;
  late List<MockReplyMessage> _replyMessages;
  bool _officialLoadingMore = false;
  bool _likeLoadingMore = false;
  bool _replyLoadingMore = false;

  static const _tabs = ['官方消息', '点赞', '评论回复'];

  /// Tab 圆形图标底色 / 图标色（对照设计稿：蓝铃铛 / 红爪印 / 绿评论）
  static const _tabBgColors = [
    Color(0xFFEAF2FF),
    Color(0xFFFEECEB),
    Color(0xFFE4F2EA),
  ];
  static const _tabIconColors = [
    Color(0xFF3B82F6),
    Color(0xFFFF5E59),
    Color(0xFF1F8A5B),
  ];

  @override
  void initState() {
    super.initState();
    _officialMessages = List.of(DesignData.officialMessages);
    _likeMessages = List.of(DesignData.likeMessages);
    _replyMessages = List.of(DesignData.replyMessages);
  }

  /// 未读官方消息数（官方 Tab 角标）
  int get _officialBadge =>
      _officialMessages.where((m) => m.unread).length;

  /// 下拉刷新官方消息
  Future<void> _refreshOfficial() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _officialMessages = List.of(DesignData.officialMessages));
  }

  /// 上拉加载更多官方消息
  Future<void> _loadMoreOfficial() async {
    if (_officialLoadingMore) return;
    setState(() => _officialLoadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _officialMessages.addAll(DesignData.officialMessages);
      _officialLoadingMore = false;
    });
  }

  /// 下拉刷新点赞列表
  Future<void> _refreshLikes() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _likeMessages = List.of(DesignData.likeMessages));
  }

  /// 上拉加载更多点赞
  Future<void> _loadMoreLikes() async {
    if (_likeLoadingMore) return;
    setState(() => _likeLoadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _likeMessages.addAll(DesignData.likeMessages);
      _likeLoadingMore = false;
    });
  }

  /// 下拉刷新评论回复
  Future<void> _refreshReplies() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _replyMessages = List.of(DesignData.replyMessages));
  }

  /// 上拉加载更多评论回复
  Future<void> _loadMoreReplies() async {
    if (_replyLoadingMore) return;
    setState(() => _replyLoadingMore = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _replyMessages.addAll(DesignData.replyMessages);
      _replyLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(RemixIcons.arrow_left_s_line, size: 26.w, color: Constants.INK),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          '消息通知',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: Constants.INK,
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 12.w),
          _buildTabs(),
          SizedBox(height: 16.w),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  /// 圆形图标 Tab：图标圆 + 红色数字角标 + 底部标签
  Widget _buildTabs() {
    final icons = [
      RemixIcons.notification_2_fill,
      RemixIcons.footprint_fill,
      RemixIcons.chat_3_fill,
    ];
    final badges = [_officialBadge, _likeMessages.length, 0];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < _tabs.length; i++)
            GestureDetector(
              onTap: () => setState(() => _tab = i),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 76.w,
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _tab == i
                                ? _tabIconColors[i]
                                : _tabBgColors[i],
                          ),
                          child: Icon(
                            icons[i],
                            size: 24.w,
                            color: _tab == i ? Colors.white : _tabIconColors[i],
                          ),
                        ),
                        if (badges[i] > 0)
                          Positioned(
                            top: -4.w,
                            right: -6.w,
                            child: Container(
                              height: 18.w,
                              constraints: BoxConstraints(minWidth: 18.w),
                              padding:
                                  EdgeInsets.symmetric(horizontal: 5.w),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF5E59),
                                borderRadius: BorderRadius.circular(9.r),
                                border: Border.all(
                                    color: Colors.white, width: 1.2.w),
                              ),
                              child: Text(
                                badges[i] > 99 ? '99+' : '${badges[i]}',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.w),
                    Text(
                      _tabs[i],
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Constants.INK,
                        fontWeight:
                            _tab == i ? FontWeight.w600 : FontWeight.w400,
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

  Widget _buildBody() {
    if (_tab == 0) return _officialList();
    if (_tab == 1) {
      return _interactionList(
        items: _likeMessages
            .map((m) => _InteractionRow(
                  userName: m.userName,
                  avatar: m.avatar,
                  action: m.action,
                  content: null,
                  date: m.date,
                  image: m.image,
                ))
            .toList(),
        onRefresh: _refreshLikes,
        loadMore: _loadMoreLikes,
        loadingMore: _likeLoadingMore,
      );
    }
    return _interactionList(
      items: _replyMessages
          .map((m) => _InteractionRow(
                userName: m.userName,
                avatar: m.avatar,
                action: m.action,
                content: m.content,
                date: m.date,
                image: m.image,
              ))
          .toList(),
      onRefresh: _refreshReplies,
      loadMore: _loadMoreReplies,
      loadingMore: _replyLoadingMore,
    );
  }

  /// 官方消息列表：扁平行 + 分隔线 + 未读红点（对照 1.3.1）
  Widget _officialList() {
    return RefreshIndicator(
      color: Constants.INK,
      onRefresh: _refreshOfficial,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200 &&
              n.metrics.axis == Axis.vertical) {
            _loadMoreOfficial();
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pagePadding, 0, pagePadding, 24.w),
          itemCount: _officialMessages.length + (_officialLoadingMore ? 1 : 0),
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Constants.BORDER),
          itemBuilder: (context, index) {
            if (index == _officialMessages.length) {
              return _buildListFooter();
            }
            final msg = _officialMessages[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.title,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Constants.INK,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 8.w),
                          Text(
                            msg.content,
                            style: TextStyle(
                              fontSize: 13.sp,
                              height: 1.5,
                              color: Constants.GRAY,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    if (msg.unread)
                      Padding(
                        padding: EdgeInsets.only(top: 5.w),
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF5E59),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// 点赞 / 评论回复列表：头像 + 动作 + 留言 + 照片堆叠缩略图（对照 1.3.2 / 1.3.3）
  Widget _interactionList({
    required List<Widget> items,
    required Future<void> Function() onRefresh,
    required VoidCallback loadMore,
    required bool loadingMore,
  }) {
    return RefreshIndicator(
      color: Constants.INK,
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200 &&
              n.metrics.axis == Axis.vertical) {
            loadMore();
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pagePadding, 0, pagePadding, 24.w),
          itemCount: items.length + (loadingMore ? 1 : 0),
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Constants.BORDER),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return _buildListFooter();
            }
            return items[index];
          },
        ),
      ),
    );
  }

  /// 列表底部加载中指示
  Widget _buildListFooter() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.w),
      child: Center(
        child: SizedBox(
          width: 22.w,
          height: 22.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Constants.GRAY,
          ),
        ),
      ),
    );
  }
}

/// 点赞 / 评论回复行
class _InteractionRow extends StatelessWidget {
  final String userName;
  final String avatar;
  final String action;
  final String? content;
  final String date;
  final String image;

  const _InteractionRow({
    required this.userName,
    required this.avatar,
    required this.action,
    required this.content,
    required this.date,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Fluttertoast.showToast(msg: '演示数据，敬请期待'),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetAvatar(url: avatar, size: 44),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Constants.INK,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5.w),
                  // 动作行：红色爪印 + 动作文案 + 日期
                  Row(
                    children: [
                      Icon(
                        RemixIcons.footprint_fill,
                        size: 14.w,
                        color: const Color(0xFFFF5E59),
                      ),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          action,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Constants.GRAY,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Constants.GRAY_LIGHT,
                        ),
                      ),
                    ],
                  ),
                  if (content != null) ...[
                    SizedBox(height: 5.w),
                    Text(
                      content!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Constants.INK,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 12.w),
            _StackThumb(url: image),
          ],
        ),
      ),
    );
  }
}

/// 照片堆叠缩略图（两张白色描边照片扇形叠放）
class _StackThumb extends StatelessWidget {
  final String url;

  const _StackThumb({required this.url});

  @override
  Widget build(BuildContext context) {
    final size = 50.w;
    return SizedBox(
      width: size + 10.w,
      height: size + 8.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -12 * math.pi / 180,
            child: _frame(size),
          ),
          Transform.rotate(
            angle: 0 * math.pi / 180,
            child: _frame(size - 2.w),
          ),
        ],
      ),
    );
  }

  Widget _frame(double size) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Constants.BORDER),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 4.w,
            offset: Offset(0, 2.w),
          ),
        ],
      ),
      child: NetImage(url: url, borderRadius: 6),
    );
  }
}
