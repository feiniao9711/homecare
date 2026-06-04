class ApiConfig {
  // 开发环境地址，真机测试时改为电脑的局域网 IP
  static const String baseUrl = 'https://192.168.2.199:3443/api';

  static const String auth = '$baseUrl/auth';
  static const String groups = '$baseUrl/groups';
  static const String locations = '$baseUrl/locations';

  // 编译目标：true=鸿蒙, false=Android。打包前手动修改
  // 编译目标：true=鸿蒙, false=Android。打包前手动修改或通过脚本替换
  static const bool isHarmonyOS = false;

  // 百度地图 AK：Android 用原生 AK，鸿蒙用浏览器 AK
  static const String baiduMapAK_Android = 'yOyrbqztQ5EdGdlVGCD1T0gR5YOPoOGz';
  static const String baiduMapAK_Browser = '85YcKpPlC5secU2kg2HM78FWAoDIpvwg';
  static String get baiduMapAK => isHarmonyOS ? baiduMapAK_Browser : baiduMapAK_Android;
}
