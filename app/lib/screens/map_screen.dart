import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  final String title;
  final double latitude;
  final double longitude;

  const MapScreen({
    super.key,
    required this.title,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _launched = false;

  @override
  void initState() {
    super.initState();
    _openBaiduMap();
  }

  Future<void> _openBaiduMap() async {
    if (_launched) return;
    _launched = true;
    final uri = Uri.parse(
      'baidumap://map/marker?location=${widget.latitude},${widget.longitude}'
      '&title=${Uri.encodeComponent(widget.title)}&src=homecare',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final lat = widget.latitude.toStringAsFixed(6);
    final lon = widget.longitude.toStringAsFixed(6);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('经度: $lon', style: const TextStyle(color: Colors.grey)),
              Text('纬度: $lat', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.map),
                label: const Text('打开百度地图查看'),
                onPressed: _openBaiduMap,
              ),
              const SizedBox(height: 8),
              const Text('如未安装百度地图App，请先下载',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
