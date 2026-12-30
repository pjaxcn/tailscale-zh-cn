# Tailscale 1.106.6 Windows 简体中文汉化

Tailscale Windows 客户端 **1.106.6** 的简体中文汉化产物与翻译源文件（非官方）。覆盖两套界面：

| 界面 | 载体 | 汉化方式 |
| --- | --- | --- |
| 新版 WinUI 3 窗口界面（设备 / 出口节点 / 设置 / 故障排除等） | `resources.pri` | 在原 PRI 中加入 `Language-ZH-CN` 资源（170 条字符串），系统显示语言为中文时自动生效 |
| 经典 Go 托盘菜单、托盘提示与对话框（关于、注销、无人值守等） | `tailscale-ipn.exe` | 偏移修补硬编码字符串（121 条保长替换 + 19 条扩容），保持原文件大小不变 |

> 基于官方 Tailscale 1.106.6（版本串 `1.106.6 (1-t30c547a20-g232ccd588)`）修改，仅适用于该版本。

## 文件说明

| 文件 | 说明 | SHA-256 |
| --- | --- | --- |
| `dist/tailscale-ipn.exe` | 汉化版主程序（托盘菜单 + 对话框），29,770,232 字节 | `69ce9a52788af99677fa6d2e3d8ea4a3ca4e2ef0d93cc36457c755daa2a26326` |
| `dist/resources.pri` | 汉化版资源包（WinUI 3 窗口界面），1,864,016 字节 | `8b5ab8b71190c8c1c18d38efd92c88196384bff4592e739ca20ffbd97fbf2575` |
| `dist/SHA256SUMS.txt` | 上述两个文件的校验和 | — |
| `tray/zh_win_ext2.tsv` | 托盘/对话框翻译对照表（每行 `英文<TAB>中文`，`#` 开头为注释，支持 `\r \n \t \\ \xHH` 转义） | — |
| `window/strings_en.json` | WinUI 窗口界面 170 条英文原文（键为 `ms-resource://tsgui/...` 对应的资源名） | — |
| `window/strings_zh.json` | WinUI 窗口界面 170 条简体中文翻译 | — |
| `window/resw/ZH-CN/Resources.resw` | 由 `window/build_resw.ps1` 从 `strings_zh.json` 生成的 RESW 资源 | — |
| `window/build_resw.ps1` | JSON → RESW 生成脚本（PowerShell） | — |
| `window/config.xml` | 重建 `resources.pri` 时使用的 makepri 配置（合并双语、内嵌文件、不拆分语言包） | — |
| `LICENSE` | Tailscale 上游 BSD-3-Clause 许可证（二进制再分发要求保留） | — |

## 安装方法

默认安装目录为 `C:\Program Files\Tailscale`（本机为 `D:\Tailscale`，请按实际安装路径替换）。

1. 退出正在运行的托盘程序（右键托盘图标 → 退出，或执行）：

   ```powershell
   Stop-Process -Name tailscale-ipn -Force
   ```

   `tailscaled` 系统服务无需停止，连接不受影响。

2. 备份安装目录中的 `tailscale-ipn.exe` 与 `resources.pri`。

3. 将本仓库的 `dist/tailscale-ipn.exe` 与 `dist/resources.pri` 复制到安装目录覆盖同名文件。

4. 重新启动 `tailscale-ipn.exe`（或重新登录 Windows）。

### 恢复官方版

结束 `tailscale-ipn` 进程后，把备份的两个文件复制回安装目录；或重新运行官方 Tailscale 安装包覆盖安装。

## 汉化范围

- **窗口界面（WinUI 3）**：设备列表与详情、出口节点、设置页各分组（含展开的高级项）、故障排除、对话框按钮、提示消息等 170 条，全部来自 `resources.pri` 的资源键。
- **托盘与经典对话框**：
  - 托盘悬停提示：`Tailscale: 已连接，点击查看` / `未连接，点击连接` / `启动中` 等
  - 主菜单：`已连接`、`本机: %s (%s)`、`网络设备`、`出口`、`设置`、`打开 Tailscale`、`关于`、`退出(X)`
  - 账户子菜单：`添加其他账号...`、`管理控制台`、`注销`
  - 网络设备子菜单：`设备`（下级为设备名）
  - 出口子菜单：`无可用出口节点`、`位置`、`允许本地网络访问`、`运行出口节点...`（`Mullvad VPN` 为品牌名保留）
  - 关于对话框：`版本 1.106.6 (1-t30c547a20-g232ccd588)`、`已是最新版本。`、`确定`
  - 以及注销确认、无人值守模式、更新提示、错误提示等对话框文案（见 `tray/zh_win_ext2.tsv`）

### 保留英文 / 未汉化项

- 品牌与专有名词：`Tailscale`、`Mullvad VPN`；账号、设备名、版本号原样显示。
- 窗口左侧导航的 `Troubleshoot`：为 `tsgui.dll` 内 XAML 硬编码文本，不是 MRT 资源键，无法通过 `resources.pri` 汉化。
- `Connection State`：在 1.106.6 的 `tailscale-ipn.exe` 中已无静态引用，补丁器自动跳过（界面中未出现）。
- 部分英文短词（如 `Open`、`Preferences`、`Exit`）因与更长字面量共享内存被补丁器保守拒绝，不影响托盘菜单实际显示。

## 构建 / 复现

### 1. 托盘菜单（`tailscale-ipn.exe`）

使用社区项目 [guoxpeng/tailscale-zh](https://github.com/guoxpeng/tailscale-zh) 的偏移修补器（`windows/tools/patch_zh.py`，v8）：

```bash
pip install capstone
python patch_zh.py <官方1.106.6的tailscale-ipn.exe> tailscale-ipn.zh.exe tray/zh_win_ext2.tsv report.txt
python verify.py <官方1.106.6的tailscale-ipn.exe> tailscale-ipn.zh.exe tray/zh_win_ext2.tsv
```

- 原理：反汇编 `.text`，按对照表在 `.rdata` 中定位字符串及 RIP 相对 LEA 引用与长度立即数；中文 UTF-8 字节数不超过原文时原地保长替换，更长时写入 `.rsrc` 尾部零填充扩容区并改写 LEA 位移与长度立即数。
- 本版本结果：`保长替换 121 条 / 扩容 19 条 / 未处理 1 条（Connection State）`，`verify.py` 校验全部通过。
- 在社区 `zh_win.tsv` 基础上本仓库追加了两条：`Locations` → `位置`、`Version %v (%v)\r\n\r\n` → `版本 %v (%v)\r\n\r\n`（关于对话框版本行）。

### 2. 窗口界面（`resources.pri`）

前提：使用 [PriTools](https://github.com/chausner/PriTools) 解析官方 `resources.pri`，用 Windows SDK BuildTools 中的 `makepri.exe` 重建。

1. 从官方 `resources.pri` 提取基础文件（`tsgui` 下的 XBF/图标等内嵌数据、`tsgui/Assets/Twemoji.ttf`、英文 `Resources.resw`），按以下目录布局准备重建源：

   ```
   proj/
     tsgui/...（提取出的 XBF、图标等内嵌文件）
     tsgui/Assets/Twemoji.ttf
     resw/EN-US/Resources.resw（英文原文）
     resw/ZH-CN/Resources.resw（由 window/build_resw.ps1 生成）
   ```

2. 生成中文 RESW：

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File window\build_resw.ps1 `
     -MapJson window\strings_zh.json -OutResw proj\resw\ZH-CN\Resources.resw
   ```

3. 用 `window/config.xml` 作为配置执行 `makepri new`，输出 `resources.pri`（配置中不含 `<packaging>` 的 `autoResourcePackage qualifier="Language"`，否则中文会被拆到单独的 `.language-zh-hans.pri` 而不合并；同时保留 `embedfiles` 索引器以嵌入 XBF 等文件）。

4. 将产物安装为安装目录的 `resources.pri` 即可。

## 注意事项

- `dist/tailscale-ipn.exe` 修改后**不再带有 Tailscale 官方数字签名**，Windows 可能提示未知发布者。
- Tailscale 自动更新或重新安装会覆盖 `tailscale-ipn.exe` 与 `resources.pri`，汉化随之失效，升级后需重新适配。
- 汉化仅影响界面显示，不修改任何网络行为或服务端交互。

## 致谢与许可

- 托盘补丁思路与修补器来自 [guoxpeng/tailscale-zh](https://github.com/guoxpeng/tailscale-zh)（BSD-3-Clause）。
- 原始软件版权归 Tailscale Inc. 及贡献者所有，许可证见 `LICENSE`。本仓库为第三方非官方汉化，与 Tailscale Inc. 无关。
