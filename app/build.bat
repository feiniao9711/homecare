@echo off
REM === HomeCare 双平台打包脚本 ===
REM 用法: build.bat android    → 打 Android 包
REM       build.bat harmonyos  → 打鸿蒙包

setlocal enabledelayedexpansion

set API_FILE=lib\config\api.dart

if "%1"=="android" (
    echo [Android] 设置 isHarmonyOS = false
    powershell -Command "(gc %API_FILE%) -replace 'static const bool isHarmonyOS = true', 'static const bool isHarmonyOS = false' | Out-File -Encoding UTF8 %API_FILE%"
    flutter build apk --debug
    copy /Y build\app\outputs\flutter-apk\app-debug.apk homecare-android-debug.apk
    echo [Android] 输出: homecare-android-debug.apk
) else if "%1"=="harmonyos" (
    echo [HarmonyOS] 设置 isHarmonyOS = true
    powershell -Command "(gc %API_FILE%) -replace 'static const bool isHarmonyOS = false', 'static const bool isHarmonyOS = true' | Out-File -Encoding UTF8 %API_FILE%"
    flutter build apk --debug
    copy /Y build\app\outputs\flutter-apk\app-debug.apk homecare-harmonyos-debug.apk
    echo [HarmonyOS] 输出: homecare-harmonyos-debug.apk
) else (
    echo 用法: build.bat [android^|harmonyos]
    echo   android   - 使用 Android AK + BMapGL 交互地图
    echo   harmonyos - 使用浏览器 AK + 静态地图
)
