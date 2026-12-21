<div align="center">

<img src="assets/icon.png" width="128" alt="Veloce logo" />

# Veloce

**练得有节奏，跑得有记录。**

免费 · 开源 · 无广告 · 无会员 · 数据只存手机本地

[![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android)](https://www.android.com)

简体中文 | [English](README_EN.md)

</div>

---

## Veloce 是什么

**Veloce**（意大利语「快」）是一个为 Android 打造的开源健身 App：**力量训练 + 有氧跑步 + 饮食记录**，一条龙。

- 计划写好，今天该练什么直接显示
- 每一组做完自动进入休息倒计时，不掏手机掐表
- 跑步时记录 GPS 轨迹、距离和配速
- 全部数据只存在本机 SQLite，不用注册、不联网、不收集任何信息

> Veloce 基于 [Kaiji-Z/workout-timer](https://github.com/Kaiji-Z/workout-timer)（MIT License）二次开发，在原版的组间休息计时与训练记录基础上，重做了界面并加入计划、动作库、有氧、饮食、提醒等完整功能。

## 功能

### 🏋️ 训练

- **训练计时**：点「开始运动」正计时 → 点结束自动进入休息倒计时
- **每个动作单独设置休息时长**（没单独设的用计划默认值）
- **每组次数写进计划**：训练时按计划一组一组带，不再休息完弹窗问次数
- **每周循环计划**：输入一次，一周的每一天自动循环安排；今天该练什么直接显示
- **每日签到**：可以手动点，点「开始运动」也会自动签到
- **记录训练历史**：每组重量 × 次数、训练量、估算 1RM、肌群分布、恢复情况、习惯热力图
- **动作间过渡休息**：每个动作衔接可单独设置时长，没设的沿用计划默认；同动作组间休息照旧
- **热量估算**：每个动作显示约消耗热量；饮食页按 Mifflin-St Jeor 估算基础代谢并显示今日摄入 / 消耗 / 缺口（仅供参考）

### 📚 动作库（150 个精选动作 · 8 大类）

胸 · 背 · 肩 · 手臂 · 腿臀 · 核心 · 有氧 · 其他

- 难度（入门 / 进阶 / 高级）、器械（徒手 / 哑铃 / 杠铃 / 器械 / 绳索）、动作模式（推 / 拉 / 蹲 / 髋铰链 / 核心）三组筛选
- 入门优先排序，每个大类有「新手推荐」
- 中文动作名 + 中文训练指导

### 🏃 有氧 · 跑步

- **跑步模式**：GPS 轨迹、距离、配速、地图（OpenStreetMap，免费开源）
- **有氧模式跟着动作走**：跑步 → 跑步模式、快走 → 快走模式、游泳 → 游泳模式（手动填距离）
- **今日计划是有氧时，直接点「开始运动」→ 自动进入对应的有氧模式**
- 支持目标时长 / 目标距离

### 🍽 饮食计划

- 手动录入（每餐 / 热量 / 蛋白质等）
- 文字 AI 导入：把一段文字直接粘进来，自动解析成结构化记录

### ⏰ 提醒

- 健身提醒：设定时间后本地通知（每日 / 指定日期）
- 自定义提醒消息；Android 12+ 可授权精确闹钟让提醒准点触发；开机自动重排
- 「关于 Veloce」可手动检查 GitHub 最新版本并前往下载

### 🧭 设置

- 六大分组：我的资料（个人资料 + AI 训练偏好）、训练、提醒与通知、外观、数据与后台、关于

### 🎯 初次使用

- 首次进入会问你的目标、经验、器械等（可以跳过，之后在设置里补填）

## 下载安装

到 **[Releases](../../releases)** 下载最新 APK（Android 7.0+）。

- 当前公开版本使用正式发布密钥签名；升级安装请保留同一签名的版本
- 安装时若提示「未知来源」，允许当前文件管理器 / 浏览器安装即可

## 从源码构建

需要 Flutter 3.47.1（Dart 3.13.1）+ Android SDK 36 + JDK 21。

```bash
flutter pub get
flutter build apk --release
```

APK 输出在 `build/app/outputs/flutter-apk/app-release.apk`。

## 技术栈

- Flutter / Dart（Material 3）
- sqflite（本地 SQLite，无后端）
- geolocator（GPS）+ flutter_local_notifications（本地通知）+ flutter_map（OpenStreetMap）
- provider（状态管理）

## 许可证与致谢

Veloce 以 [MIT License](LICENSE) 开源。

- 原项目：[Kaiji-Z/workout-timer](https://github.com/Kaiji-Z/workout-timer) — Copyright (c) 2026 Kai Zhang, MIT License
- 动作数据：[yuhonas/free-exercise-db](https://github.com/yuhonas/free-exercise-db)（Public Domain）
- 字体：Rajdhani（SIL Open Font License）
- 地图：© OpenStreetMap contributors

## 免责声明

Veloce 仅用于个人健身记录，不提供医疗建议。运动前请评估身体状况，有伤病请咨询专业人士。
