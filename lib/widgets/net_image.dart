import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';

/// @desc 统一网络图片占位图（加载中 / 加载失败共用；后续替换占位实现只需改这里）
class NetImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;

  const NetImagePlaceholder({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE5E7EB),
      alignment: Alignment.center,
      child: Icon(
        RemixIcons.image_line,
        size: 32.w,
        color: const Color(0xFFBBBBBB),
      ),
    );
  }
}

/// @desc 网络图片（带占位与错误兜底）
class NetImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  const NetImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    // 本地资源直接用 Image.asset（mock 数据可在无网环境稳定展示）
    final u = url ?? '';
    if (u.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius.w),
        child: Image.asset(
          u,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) =>
              NetImagePlaceholder(width: width, height: height),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius.w),
      child: CachedNetworkImage(
        imageUrl: url ?? Constants.DEFAULT_PLACEHOLDER,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) =>
            NetImagePlaceholder(width: width, height: height),
        errorWidget: (_, _, _) =>
            NetImagePlaceholder(width: width, height: height),
      ),
    );
  }
}

/// @desc 网络头像（加载中/失败时回退为默认头像占位：白底 + 蓝紫用户剪影，对照「默认头像」设计稿）
class NetAvatar extends StatelessWidget {
  final String? url;
  final double size;

  const NetAvatar({super.key, this.url, required this.size});

  static Widget _fallback(double size) => Container(
    width: size.w,
    height: size.w,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.white, width: 1.w),
    ),
    child: Icon(
      RemixIcons.user_3_fill,
      size: size.w * 0.56,
      color: const Color(0xFFA9BFE8),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url ?? Constants.DEFAULT_PLACEHOLDER,
        width: size.w,
        height: size.w,
        fit: BoxFit.cover,
        placeholder: (_, _) => _fallback(size),
        errorWidget: (_, _, _) => _fallback(size),
      ),
    );
  }
}
