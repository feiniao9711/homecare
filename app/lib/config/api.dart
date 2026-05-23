class ApiConfig {
  // 开发环境地址，真机测试时改为电脑的局域网 IP
  static const String baseUrl = 'https://192.168.1.100:3443/api';

  static const String auth = '$baseUrl/auth';
  static const String groups = '$baseUrl/groups';
  static const String locations = '$baseUrl/locations';

  // 百度地图 AK（需要自行申请）
  static const String baiduMapAK = 'YOUR_BAIDU_MAP_AK';
}
