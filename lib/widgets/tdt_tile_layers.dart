
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:FishMark/config/tdt_keys.dart';

/// 天地图瓦片图层
/// 普通地图：vec_w + cva_w
/// 卫星地图：img_w + cia_w
///
/// 优化原则：
/// 1. 底图不启用 Retina，控制请求量
/// 2. 注记层仅高 DPI 设备启用 Retina
/// 3. Retina 注记层 maxZoom 补偿 1 级
/// 4. 保留天地图原生最高级别 18
/// 5. 保留 DataServer 多节点分流

const bool _kRetinaLabelEnabled = true;

const List<String> _tdtSubdomains = [
  '0', '1', '2', '3', '4', '5', '6', '7',
];

List<Widget> tdtTileLayers({
  bool satellite = false,
  BuildContext? context,
}) {
  final bool retinaLabel =
      _kRetinaLabelEnabled &&
      context != null &&
      RetinaMode.isHighDensity(context);

  final String base = satellite ? 'img_w' : 'vec_w';
  final String label = satellite ? 'cia_w' : 'cva_w';

  String tileUrl(String layer) {
    return 'https://t{s}.tianditu.gov.cn/DataServer?'
        'T=$layer&'
        'x={x}&'
        'y={y}&'
        'l={z}&'
        'tk=$tdtApiKey';
  }

  return [
    // 底图：保持普通 256 瓦片
    TileLayer(
      urlTemplate: tileUrl(base),
      subdomains: _tdtSubdomains,
      tileDimension: 256,
      maxNativeZoom: 18,
      maxZoom: 18,
      retinaMode: false,
      keepBuffer: 3,
      panBuffer: 1,
      userAgentPackageName: 'com.luji.lujiApp',
    ),

    // 注记：高 DPI 设备才开启模拟 Retina
    TileLayer(
      urlTemplate: tileUrl(label),
      subdomains: _tdtSubdomains,
      tileDimension: 256,

      // 关键：补偿 Retina 内部 maxZoom - 1
      maxNativeZoom: 18,
      maxZoom: retinaLabel ? 19 : 18,
      retinaMode: retinaLabel,

      keepBuffer: 3,
      panBuffer: 1,
      userAgentPackageName: 'com.luji.lujiApp',
    ),
  ];
}
