import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:homecare/models/location.dart';
import 'package:homecare/config/api.dart';

// 使用百度地图 JS API 在 WebView 中显示地图
class MapScreen extends StatefulWidget {
  final String title;
  final double latitude;
  final double longitude;
  final List<LocationPoint>? trackPoints;

  const MapScreen({
    super.key,
    required this.title,
    required this.latitude,
    required this.longitude,
    this.trackPoints,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.dataFromString(_buildHtml(), mimeType: 'text/html', encoding: utf8));
  }

  String _buildHtml() {
    final ak = ApiConfig.baiduMapAK;
    final tracks = widget.trackPoints ?? [];

    String markersJs = '';
    if (tracks.isEmpty) {
      markersJs = '''
        var point = new BMap.Point(${widget.longitude}, ${widget.latitude});
        map.centerAndZoom(point, 15);
        var marker = new BMap.Marker(point);
        map.addOverlay(marker);
      ''';
    } else {
      markersJs = '''
        var points = [${tracks.map((p) => 'new BMap.Point(${p.longitude}, ${p.latitude})').join(',')}];
        map.centerAndZoom(points[0], 14);
        for (var i = 0; i < points.length; i++) {
          var marker = new BMap.Marker(points[i]);
          map.addOverlay(marker);
          if (i > 0) {
            var polyline = new BMap.Polyline([points[i-1], points[i]], {strokeColor:"blue", strokeWeight:3, strokeOpacity:0.5});
            map.addOverlay(polyline);
          }
        }
      ''';
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>body{margin:0;padding:0;} #map{width:100vw;height:100vh;}</style>
</head>
<body>
  <div id="map"></div>
  <script src="https://api.map.baidu.com/api?v=3.0&ak=$ak&type=webgl"></script>
  <script>
    var map = new BMap.Map('map');
    map.enableScrollWheelZoom(true);
    map.addControl(new BMap.NavigationControl());
    $markersJs
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _controller != null
          ? WebViewWidget(controller: _controller!)
          : const Center(child: Text('地图加载中')),
    );
  }
}
