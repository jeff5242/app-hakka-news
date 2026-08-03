import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// hakkanews.tw 的 GCS 圖床有防盜鏈：不帶站台 Referer 會回 403。
const Map<String, String> hakkaImageHeaders = {
  'Referer': 'https://hakkanews.tw/',
};

/// 客新聞圖片專用的 [CachedNetworkImage] 包裝，自動附上防盜鏈所需的 Referer。
class HakkaNetworkImage extends StatelessWidget {
  const HakkaNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      httpHeaders: hakkaImageHeaders,
      width: width,
      height: height,
      fit: fit,
      placeholder:
          placeholder != null ? (context, url) => placeholder! : null,
      errorWidget:
          errorWidget != null ? (context, url, error) => errorWidget! : null,
    );
  }
}
