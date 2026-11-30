import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:remixicon/remixicon.dart';

import 'package:FishMark/config/constants.dart';
import 'package:FishMark/pages/upload/spot_info_page.dart';
import 'package:FishMark/utils/location_permission_util.dart';
import 'package:FishMark/widgets/tdt_tile_layers.dart';
import 'package:FishMark/widgets/ui_kit.dart';

/// @desc 3.4.1 上传钓点（天地图选点 + 下方地点搜索结果列表 + 底部悬浮下一步）
const Color _kPinGreen = Color(0xFF32C43A); // 主色绿

class SpotMapPage extends StatefulWidget {
  const SpotMapPage({super.key});

  @override
  State<SpotMapPage> createState() => _SpotMapPageState();
}

class _SpotMapPageState extends State<SpotMapPage>
    with WidgetsBindingObserver {
  // 地点搜索结果列表（对照 3.4.1 设计稿：接入关键词搜索后替换为真实 POI 文案，暂用 mock）
  static const List<String> _results = [
    '浙江省杭州市淳安县千岛湖景区',
    '浙江省杭州市淳安县千岛湖景区',
    '浙江省杭州市淳安县千岛湖景区',
    '浙江省杭州市淳安县千岛湖景区',
    '浙江省杭州市淳安县千岛湖景区',
    '浙江省杭州市淳安县千岛湖景区',
  ];
  // 当前选中的结果下标
  int _selectedIndex = 0;

  // 地图中心兜底（定位失败/未授权时：杭州双浦镇一带）
  static const LatLng _kFallbackCenter = LatLng(30.1713, 120.0900);
  LatLng? _userLatLng; // 当前定位坐标
  MapController? _mapCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 进入选点页申请定位权限，授权通过后获取当前位置并把地图移到当前区域
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await ensureLocationPermission(context);
      if (ok && mounted) _fetchUserLocation();
    });
  }

  // 从系统设置页返回 App 时，自动刷新授权状态
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      hasLocationPermission().then((ok) {
        if (ok && mounted && _userLatLng == null) {
          _fetchUserLocation();
        }
      });
    }
  }

  // 获取当前位置（绿点展示）并移动相机，中心 pin 即为选点
  Future<void> _fetchUserLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      setState(() {
        _userLatLng = LatLng(pos.latitude, pos.longitude);
      });
      _mapCtrl?.move(_userLatLng!, 15);
    } catch (_) {
      // 定位失败不阻塞选点流程，地图保持兜底中心
    }
  }

  // 选中列表项
  void _selectItem(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(RemixIcons.arrow_left_line, size: 24.w, color: Constants.INK),
        ),
        title: Text(
          '上传钓点',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Constants.INK,
          ),
        ),
      ),
      body: Column(
        children: [
          // 天地图（约 45% 高，中心 pin 随地图拖动选点）
          Expanded(
            flex: 45,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlutterMap(
                  mapController: _mapCtrl ??= MapController(),
                  options: MapOptions(
                    initialCenter: _userLatLng ?? _kFallbackCenter,
                    initialZoom: 15,
                    minZoom: 3,
                    maxZoom: 18,
                  ),
                  children: [
                    ...tdtTileLayers(context: context),
                    // 当前定位（绿点）
                    if (_userLatLng != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _userLatLng!,
                            width: 14.w,
                            height: 14.w,
                            alignment: Alignment.center,
                            child: Container(
                              width: 14.w,
                              height: 14.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _kPinGreen,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Center(
                  child: IgnorePointer(
                    child: Icon(
                      RemixIcons.map_pin_2_fill,
                      size: 46.w,
                      color: const Color(0xFF2F9EFF),
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 下方：地点搜索结果列表（底部悬浮下一步按钮，轻压最后一条）
          Expanded(
            flex: 55,
            child: Stack(
              children: [
                _buildResultList(),
                Positioned(
                  left: 12.w,
                  right: 12.w,
                  bottom: 16.w,
                  child: InkButton(
                    text: '下一步',
                    height: 50,
                    onPressed: _goNext,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 搜索结果列表（浅灰圆角卡片，选中项右侧荧光绿圆圈白对勾）
  Widget _buildResultList() {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(12.w, 12.w, 12.w, 86.w),
      itemCount: _results.length,
      separatorBuilder: (_, _) => SizedBox(height: 10.w),
      itemBuilder: (_, i) {
        final selected = i == _selectedIndex;
        return GestureDetector(
          onTap: () => _selectItem(i),
          child: Container(
            height: 52.w,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Constants.INPUT_BG,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _results[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Constants.INK,
                    ),
                  ),
                ),
                if (selected) ...[
                  SizedBox(width: 10.w),
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: const BoxDecoration(
                      color: Constants.LIME,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      RemixIcons.check_line,
                      size: 14.w,
                      color: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // 下一步：带选中地点进入填写页（坐标取地图中心，列表项文案即地点/地址）
  void _goNext() {
    LatLng center;
    try {
      center = _mapCtrl?.camera.center ?? _userLatLng ?? _kFallbackCenter;
    } catch (_) {
      center = _userLatLng ?? _kFallbackCenter;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpotInfoPage(
          initialName: _results[_selectedIndex],
          initialAddress: _results[_selectedIndex],
          latLng: center,
        ),
      ),
    );
  }
}
