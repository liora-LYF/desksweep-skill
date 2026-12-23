---
name: desksweep
description: Install, launch, update, or uninstall DeskSweep (桌面扫地机器人), a macOS desktop cleaning robot app forked from RoboDust with four built-in themes (MINIMAL, SPACE, ROVER, ASTRO BOT). Use when the user asks to install or open DeskSweep / 桌面扫地机器人 / RoboDust on a Mac, or wants help cleaning and organizing desktop files while keeping Finder icons in place.
---

# DeskSweep 桌面扫地机器人（GitHub 预编译版）

DeskSweep 是一款 macOS 桌面清扫机器人应用：机器人/清洁车在真实桌面上沿路线巡航，把用户勾选的普通文件归档到指定目录，未勾选的图标只会被推开或撞开并弹回原位，Finder 图标排列和壁纸保持原样。内置四个主题：

- MINIMAL 极简科技：贴地巡航、雷达扫描与双边刷
- SPACE 复古太空猫：悬浮巡航、宝石蓝牵引光束
- ROVER 荒野探索者：越野清洁车，支持「写实原图」和「3D V3」两种车身
- ASTRO BOT 星际清洁管家：全息雷达、像素表情、能量牵引

本目录是 skill 根目录，已内置打包好的应用 `assets/DeskSweep.app.zip`，用户无需安装 Xcode 或编译。

## 运行要求

- macOS 14 或更新版本，Apple Silicon（arm64），支持 Metal
- 约 30 MB 磁盘空间
- 应用使用本机临时签名（未公证）。安装脚本会自动解除下载隔离属性（quarantine），并在安装前校验签名

## 安装并打开

在 skill 根目录执行（Claude 应通过 Bash 工具运行）：

```sh
bash scripts/install.sh
```

脚本会依次完成：

1. 解压 `assets/DeskSweep.app.zip` 并校验代码签名
2. 复制到 `/Applications`（不可写时自动退回 `~/Applications`），已装旧版本会先退出再更新
3. 解除 quarantine 隔离属性并再次校验签名
4. 启动 DeskSweep

可选参数与环境变量：

- `--no-open`：只安装/更新，不启动
- `DESKSWEEP_DEST=/path`：指定安装目录（例如 `DESKSWEEP_DEST="$HOME/Applications"`）
- 已安装相同二进制且签名有效时会跳过复制，直接启动

## 首次使用与权限

启动后应用只出现在菜单栏（圆形图标），不会自动扫描或移动任何文件。第一次在「真实桌面」模式下点击「开始清扫 · 先预览」时，macOS 会请求权限，需要用户在 **系统设置 → 隐私与安全性** 中允许：

- **文件与文件夹**：允许 DeskSweep 访问「桌面」文件夹
- **自动化**：允许 DeskSweep 控制 Finder

如果权限被拒绝，应用会提示「请在系统设置的隐私与安全性 → 自动化中允许 DeskSweep 访问 Finder」，按提示引导用户开启即可。

## 使用要点（回复用户时说明）

- 第一次使用建议先点「模拟桌面体验」：这是不触碰真实文件的安全演示
- 「真实桌面」流程：开始清扫 · 先预览 → 核对并勾选要归档的普通文件 → 确认。只有勾选的普通文件会被移动；文件夹、应用、磁盘卷、符号链接、锁定文件、最近 10 分钟修改的文件等一律跳过
- 支持「自由清扫」「指定清扫」（如“整理所有 PDF”）「智能分类」；归档根目录默认是 `~/DeskSweep 归档`，可在设置中修改
- 主题在「设置 → 外观与主题」中切换；ROVER 可切换「写实原图 / 3D V3」，可调整收集舱容量
- 支持区域清扫、红色禁区、文件保护、撤销/恢复。撤销前会自动预检，遇冲突会保留文件并记录
- 清扫记录在应用内「清扫记录」查看；历史文件位于 `~/Library/Application Support/DeskSweep/History`，设置保存在 `local.lyf.desksweep` 的 UserDefaults
- 真实桌面归档属于文件移动操作：不要在用户未明确确认前替用户勾选文件或开始真实清扫

## 卸载

```sh
bash scripts/uninstall.sh          # 仅移除应用（保留历史记录与设置）
bash scripts/uninstall.sh --purge  # 同时删除历史记录与设置
```

## 常见问题

- **提示“已损坏”或“无法验证开发者”**：确认是通过 `scripts/install.sh` 安装的（脚本已解除隔离属性）；也可在「系统设置 → 隐私与安全性」中点击“仍要打开”
- **提示“显示器布局改变，已停止”**：分辨率、缩放或屏幕排列发生变化时任务会停止，需要重新扫描并开始
- **提示“这块屏幕上没有符合条件的普通文件”**：真实桌面只处理普通文件，文件夹和受保护项会被跳过
- **没有图标出现在桌面上**：DeskSweep 是菜单栏应用，可点击菜单栏圆形按钮打开控制面板
- **系统版本低于 macOS 14**：不支持预编译版，请使用 Red Skill 源码构建版并升级系统
