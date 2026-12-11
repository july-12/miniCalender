<p align="center">
  <img src="docs/icon.png" width="128" alt="MiniCalendar Icon" />
</p>

<h1 align="center">MiniCalendar</h1>

<p align="center">
  轻量、纯粹的 macOS 原生菜单栏日历小工具（公历 · 农历 · 二十四节气 · 法定节假日调休）
</p>

<p align="center">
  <a href="https://github.com/july-12/miniCalender/releases/latest">
    <img src="https://img.shields.io/github/v/release/july-12/miniCalender?label=%E4%B8%8B%E8%BD%BD%E6%9C%80%E6%96%B0%20DMG&color=F04C3D" alt="Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/macOS-13.0%2B-31363C" alt="macOS 13.0+" />
  <img src="https://img.shields.io/badge/Arch-Apple%20Silicon%20%7C%20Intel-5E94BA" alt="Universal Binary" />
</p>

<p align="center">
  <img src="docs/preview.png" width="380" alt="MiniCalendar Preview" />
</p>

---

## 📥 下载与安装

1. 前往 **[GitHub Releases 页面](https://github.com/july-12/miniCalender/releases/latest)** 下载最新的 **`MiniCalendar-x.x.x.dmg`**（安装包仅约 2 MB，同时支持 Apple Silicon `M1~M4` 与 Intel 芯片）。
2. 双击打开 `.dmg`，将 **`MiniCalendar`** 拖入右侧 **`Applications`** 文件夹。
3. **首次运行安全放行说明**（重要）：
   > 由于本项目为免费开源分发，未购买 Apple 付费证书公证，首次从浏览器下载打开若提示 **“无法验证开发者”** 或 **“已损坏，无法打开”**，任选以下一种方式即可正常启动（仅首次需要）：
   - **方式 A（终端一键放行，推荐）**：打开系统「终端（Terminal）」，复制粘贴执行：
     ```bash
     sudo xattr -rd com.apple.quarantine /Applications/MiniCalendar.app
     ```
   - **方式 B（系统设置放行）**：打开 **系统设置 → 隐私与安全性**，滑到最底部点击 **「仍要打开」**。

---

## ✨ 功能特性

- **原生极致轻量**：纯 Swift + SwiftUI + AppKit `NSPopover` 构建，安装包仅 ~2 MB，常驻后台几乎零耗电，不占用 Dock 栏图标。
- **菜单栏自由展示**：支持 `图标 + 日期星期`（如 `📅 12月11日 周五`）、`图标 + 日期`、`仅显示图标` 三种状态栏格式，跨天与休眠唤醒自动刷新。
- **农历与节气节日**：内置完整农历月日、二十四节气、传统与常用节日浅蓝高亮。
- **法定节假日“休 / 班”角标**：内置国务院法定节假日及调休标记（可在左下角偏好设置中随时开关）。
- **周数与快捷回今**：底部展示选中日期的全年周数与农历信息，点击顶部年月或底部 `今` 按钮一键回到今天。

---

## 🛠 本地编译与开发

环境要求：macOS 13.0+，Xcode 15+（或 Swift 5.9+ 工具链）。

```bash
# 直接编译运行
swift run

# 运行单元测试
swift test

# 打包本地 .app 应用
./scripts/build_app.sh

# 打包 Universal 通用架构 DMG 安装包（dist/MiniCalendar-1.0.0.dmg）
./scripts/build_dmg.sh
```

### 发布新版本（GitHub Actions 自动构建 DMG）
仓库已配置 `.github/workflows/release.yml`，推送 `v*` 标签即可在云端自动编译 Universal DMG 并创建 GitHub Release：

```bash
git tag v1.0.1
git push origin v1.0.1
```

## 📄 开源协议

[MIT License](LICENSE)
