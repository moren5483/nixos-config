# NixOS 配置（nixos-config）

niri + Home Manager 的 NixOS 个人配置。

> **接手维护（人类或 AI）请先读 [HANDOFF.md](HANDOFF.md)** —— 硬件基线、flake 输入约束、
> 已知坑清单、必须遵守的规则都在那里。

## 结构

```
nixos-config/
├── configuration.nix             # ★ 唯一系统开关面板（一行一个功能/应用组）
├── flake.nix                     # 输入：nixpkgs / noctalia / home-manager / dsh / antigravity-nix
├── flake.lock                    # 锁定所有输入版本（必须提交）
├── hardware-configuration.nix    # nixos-generate-config 生成，别手改
├── scripts/backup-sources.sh     # 把钉住的厂商源文件导出为离线缓存（移动硬盘/NAS）
├── README.md                     # 本文件（结构说明）
├── HANDOFF.md                    # 交接文档（维护手册 + 已知坑）
│
├── modules/                      # ───── 系统层（NixOS 模块）─────
│   ├── system/                   # 基础层，一般不动
│   │   ├── boot.nix              # systemd-boot、内核、zram
│   │   ├── locale.nix            # 时区、zh_CN locale
│   │   ├── network.nix           # NetworkManager + nm-applet
│   │   ├── nix.nix               # 镜像源、cachix（dsh/noctalia/CUDA）、trusted-users、allowUnfree
│   │   ├── users.nix             # 用户 jin 与附加组
│   │   ├── env.nix               # 会话变量（输入法、NIXOS_OZONE_WL）
│   │   ├── packages.nix          # ⚠ 基础工具：vim/git/wget/fastfetch/kitty/xwayland-satellite
│   │   ├── nix-ld.nix            # 预编译 ELF 支持（pip 的 manylinux 二进制）
│   │   ├── mirrors.nix           # pip / uv / npm / pnpm / corepack 国内镜像
│   │   └── pin-sources.nix       # 钉住 Edge/NVIDIA/Steam 等厂商源文件（默认未启用，见文件注释）
│   │
│   ├── features/                 # ★ 功能开关：注释掉整行 = 整个功能关闭
│   │   ├── audio.nix             # PipeWire + rtkit（关掉就没声音）
│   │   ├── bluetooth.nix         # BlueZ + 开机自动上电
│   │   ├── printing.nix          # CUPS
│   │   ├── fonts.nix             # Adwaita Mono 等字体
│   │   ├── nvidia.nix            # NVIDIA + PRIME sync 独显直连（改后需重启）
│   │   ├── ollama.nix            # 本地 LLM 服务（CUDA，127.0.0.1:11434）
│   │   ├── gaming.nix            # Steam + proton-ge + protonplus + 32 位图形栈
│   │   ├── virtualisation.nix    # libvirtd + virt-manager + QEMU/KVM
│   │   ├── flatpak.nix           # flatpak 服务 + 交大镜像 + QQ/微信
│   │   ├── docker.nix            # docker + 国内 Hub 镜像 + 每周自动 prune
│   │   ├── searx.nix             # SearXNG（127.0.0.1:8888，密钥运行时生成）
│   │   └── cuda-dev.nix          # gcc/cmake/ninja + CUDA_HOME（编译 PyTorch 扩展）
│   │
│   ├── desktop/                  # 桌面会话（niri 是基础，别注释）
│   │   ├── niri.nix              # niri（nixpkgs 模块）+ polkit 代理 + ly + portal + gvfs/udisks2 + terminal-exec
│   │   ├── fcitx5.nix            # 输入法
│   │   └── qt.nix                # qt6ct 主题跟随壁纸
│   │
│   └── apps/                     # ★ 应用组：注释 = 卸载这一组
│       ├── browser.nix           # microsoft-edge + 默认浏览器关联
│       ├── files.nix             # thunar + tumbler + thunar-volman + wl-clipboard + python3
│       ├── media.nix             # mpv + loupe + ffmpeg
│       ├── monitor.nix           # mission-center 系统监视器
│       ├── screenshot.nix        # grim（slurp 默认注释）
│       ├── editor.nix            # KDE Kate（同时提供 kwrite）
│       ├── archive.nix           # KDE Ark + unzip/zip/p7zip/unrar
│       ├── proxy.nix             # clash-verge（TUN 模式）
│       ├── dsh.nix               # DeepSeek Harness 桌面端
│       ├── nodejs.nix            # nodejs_24 + pnpm
│       ├── opencode.nix          # opencode 桌面端 + CLI（electron 覆盖）
│       └── llamacpp.nix          # llama.cpp（CUDA 构建）
│
└── home/                         # ───── 用户层（Home Manager）─────
    ├── home.nix                  # ★ 用户层开关面板：同样一行一个
    ├── kitty.nix                 # 主题 + 字体 + 透明度
    ├── fish.nix                  # 交互式 fish 配置
    ├── gtk.nix                   # GTK 主题 / 图标
    ├── qt.nix                    # qt6ct 用户侧
    ├── thunar.nix                # ╭ 与下面的目录成对
    ├── thunar/                   # ╰ thunar.xml / uca.xml / helpers.rc / volman.xml
    ├── vim/
    │   ├── vim.nix
    │   └── vimrc
    ├── niri/
    │   ├── niri.nix              # 整个 config/ 目录装到 ~/.config/niri
    │   └── config/
    │       ├── config.kdl        # 主文件：environment / input / include
    │       ├── binds.kdl         # 键位
    │       ├── layout.kdl        # 布局、间隙、焦点环
    │       ├── windowrules.kdl
    │       ├── animations.kdl
    │       ├── blur.kdl
    │       ├── cursor.kdl
    │       ├── outputs.kdl
    │       ├── supertab.kdl
    │       └── noctalia.kdl      # Noctalia 生成的配色
    ├── fcitx5/
    │   ├── fcitx5.nix
    │   └── rime/default.custom.yaml
    └── noctalia/
        ├── noctalia.nix
        ├── templates.toml
        └── templates/            # 把壁纸配色渲染进 kitty/fcitx5/gtk/niri
```

> 仓库外的部分：Antigravity App 由本地 flake `path:/home/jin/Project/antigravity-nix` 提供，
> 不在本目录内；opencode 的用户配置在 `~/.config/opencode/`。

## 怎么开关

功能与软件都在 `configuration.nix` 的 `imports` 里，一行对应一个：

```nix
imports = [
  # ...
  ./modules/features/gaming.nix     # ← 注释掉这行就等于关掉 Steam 全套
  ./modules/apps/archive.nix        # ← 注释掉这行就等于卸载 Ark 和解压后端
];
```

用户层同理，在 `home/home.nix` 的 `imports` 里注释：

```nix
imports = [
  ./kitty.nix      # ← 注释掉就回到默认终端配置
  ./thunar.nix     # ← 注释掉就不再部署 Thunar 的配置和右键菜单
];
```

## 注意

1. **模块必须自包含**：每个模块只设置自己关心的选项，不定义被别人引用的自定义 option。
   这样注释掉 import 不会让求值报 `option does not exist`。
2. **MIME 关联跟着应用走**：压缩包关联在 `apps/archive.nix`，图片在 `apps/media.nix`，
   文件夹在 `apps/files.nix`，浏览器在 `apps/browser.nix`。注释掉应用组，关联一起消失。
3. **不要注释 `system/packages.nix`**：`xwayland-satellite` 是 niri 跑 X11 应用的前提，
   `git`/`vim` 之类也在这里。
4. **`features/audio.nix` 注释掉就没声音**；**`features/nvidia.nix` 是 PRIME sync（独显直连），
   改完必须重启**；且它和 `powerManagement.finegrained` 互斥。
5. **flake 模块**（如 `inputs.antigravity-nix.nixosModules.default`）要同时出现在
   `flake.nix` 的 `modules` 列表和 `configuration.nix` 的 imports 里，否则报 `option does not exist`。
6. **新增文件必须先 `git add`**，flake 只认被 git 跟踪的文件。

## 常用命令

```bash
# 应用配置
sudo nixos-rebuild switch --flake /home/jin/nixos-config#nixos

# 只验证求值（不下载、不切换）
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath

# 更新单个输入（推荐；不要动不动全量 update）
nix flake update nixpkgs
nix flake update home-manager noctalia deepseek-harness antigravity-nix

# 回滚到上一个能用的系统代
sudo nixos-rebuild switch --rollback

# 清理旧代（14 天前）并去重
sudo nix-collect-garbage --delete-older-than 14d
sudo nix store optimise
```
