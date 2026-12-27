# 交接文档 — NixOS 配置仓库

> 给接手的 AI agent / 人类：先读完这一页再动手。仓库是**公开**的，任何密钥都不能写进来。

## 0. 30 秒速览

```bash
cd /home/jin/nixos-config

# 改完（新增文件一定要 add，见 §6.1）
git add -A
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath   # 先验证求值
sudo nixos-rebuild switch --flake /home/jin/nixos-config#nixos
```

- 仓库：`github.com/moren5483/nixos-config`（公开）
- 分支：`main`；系统：**NixOS 26.05**（当前 running `26.05.20261105.c56a87d`）
- 开关方式：**`configuration.nix` 里注释/取消注释一行 import**

## 1. 硬件与系统基线

| 项 | 值 |
|---|---|
| CPU | Intel i7-14650HX（24 线程） |
| 内存 | 15 GiB + zram |
| 核显 | Intel Raptor Lake-P（`0000:00:02.0`，驱动 `eDP-1`） |
| 独显 | **RTX 5060 Laptop 8GB（Blackwell，sm_120）**（`0000:01:00.0`，驱动 `eDP-2`） |
| 显卡模式 | **PRIME sync 独显直连**（`modules/features/nvidia.nix`），不是 offload |
| 驱动 | nvidia 595 开源模块，`hardware.nvidia.open = true` |
| 磁盘 | `/` xfs on NVMe，`/boot` vfat，systemd-boot |
| 会话 | `ly` 显示管理器 → **niri**（无其他会话） |
| Shell | kitty + fish；Noctalia 作为状态栏/面板；fcitx5 + rime 输入法 |

## 2. 仓库结构与开关机制

```
configuration.nix        # ★ 唯一系统开关面板（imports 列表）
flake.nix / flake.lock   # 输入固定
hardware-configuration.nix  # 生成的，别手改
modules/
  system/     基础层：boot/locale/network/nix/users/env/packages/nix-ld/mirrors/pin-sources   ← 一般不动
  features/   功能开关：audio/bluetooth/printing/fonts/nvidia/ollama/
              gaming/virtualisation/flatpak/docker/searx/cuda-dev        ← 注释=关闭
  desktop/    桌面：niri/fcitx5/qt                                       ← niri 必需
  apps/       应用组：browser/files/media/monitor/screenshot/editor/
              archive/proxy/dsh/nodejs/opencode/llamacpp                 ← 注释=卸载
home/         用户层（Home Manager）：home.nix 同样是一行一个开关
  kitty / fish / gtk / qt / thunar / vim / niri(config/*.kdl) / fcitx5 / noctalia
```

**规则**

1. 一个模块只做一件事，**自包含**：不要在模块里定义被别人引用的自定义 option（否则注释 import 后求值会报 `option does not exist`）。
   - 例外：`inputs.antigravity-nix.nixosModules.default` 是 flake 模块，必须同时出现在 `flake.nix` 的 `modules` 列表和 `configuration.nix` 的 imports 里。
2. MIME/默认应用**跟着应用走**：压缩包关联在 `apps/archive.nix`，图片在 `apps/media.nix`，目录在 `apps/files.nix`，浏览器在 `apps/browser.nix`。
3. 不要注释 `system/packages.nix`：`xwayland-satellite` 是 niri 跑 X11 应用的前提。

## 3. flake 输入（改之前必读）

| 输入 | 来源 | follows | 说明 |
|---|---|---|---|
| `nixpkgs` | 清华镜像 `nixos-26.05`（`?ref=...&shallow=1`） | — | 系统唯一 nixpkgs |
| `noctalia` | `git+https://github.com/noctalia-dev/noctalia?ref=cachix` | 否（为命中 noctalia.cachix.org） | shell/面板 |
| `home-manager` | `release-26.05` | nixpkgs | 用户层 |
| `deepseek-harness` | `moraxyc/deepseek-harness.nix` | 否 | `programs.dsh.desktop` |
| `antigravity-nix` | **`path:/home/jin/Project/antigravity-nix`** | nixpkgs | 本地路径输入！换机器/移动目录必须改这里 |

**硬规则**

- 一律用 `git+https://`，**不要用 `github:` 简写** —— 后者走 `api.github.com`，未认证 60 次/小时/IP，本机出口 IP 经常被限流（已踩过两次，`HTTP 403`）。
- 除上表标注的以外**不要随便加 `follows`**：某些 flake 的缓存键依赖它自己的 nixpkgs（例如 Denial 的 Flutter 引擎，follows 会导致从源码编译引擎，几小时）。
- 升级优先**单输入**更新：`nix flake update <name>`，不要动不动全量 `nix flake update`。
- `path:` 输入意味着**本地目录必须存在**，否则整个 flake 求值失败。

## 4. 各模块速查

| 模块 | 内容 | 关键点 |
|---|---|---|
| `features/audio.nix` | PipeWire + rtkit | 注释掉就没声音 |
| `features/bluetooth.nix` | `hardware.bluetooth` | `powerOnBoot=true`；用 `bluetoothctl` |
| `features/printing.nix` | CUPS | — |
| `features/fonts.nix` | `adwaita-fonts` | kitty 用的 Adwaita Mono |
| `features/nvidia.nix` | nvidia + PRIME **sync** | 与 `finegrained` 互斥，必须保持关闭 |
| `features/ollama.nix` | `services.ollama` + `pkgs.ollama-cuda` | 只监听 127.0.0.1:11434；模型手动 `ollama pull` |
| `features/gaming.nix` | Steam + proton-ge + protonplus | 32 位图形栈 |
| `features/virtualisation.nix` | libvirtd + virt-manager | 含 virtiofsd 与翻译补丁 |
| `features/flatpak.nix` | flatpak + 交大镜像 + QQ/微信 timer | 用 timer 异步装，避免 activation 卡住 |
| `features/docker.nix` | docker + 国内 Hub 镜像 + 每周 prune | 与 Clash TUN 路由冲突（见 §6） |
| `features/searx.nix` | SearXNG :8888 | `secret_key` 由 searx-secret 服务生成到 /var/lib/searx-secret/env |
| `features/cuda-dev.nix` | gcc/cmake/ninja + CUDA_HOME | 供 pip 编译 CUDA 扩展 |
| `desktop/niri.nix` | niri（nixpkgs 模块，已去掉 niri-flake）+ polkit-kde-agent + ly + portal + gvfs/udisks2 | niri 必需 |
| `desktop/fcitx5.nix` | 输入法 | — |
| `desktop/qt.nix` | qt6ct 跟随壁纸配色 | — |
| `apps/browser.nix` | microsoft-edge + **默认浏览器** | 见 §6.9 |
| `apps/files.nix` | thunar 全家桶 + wl-clipboard + python3 | — |
| `apps/media.nix` | mpv + loupe + ffmpeg | — |
| `apps/monitor.nix` | mission-center | — |
| `apps/screenshot.nix` | grim（slurp 注释着） | niri 自带截图另有一套 |
| `apps/editor.nix` | `kdePackages.kate` | 同时提供 `kate` 与 `kwrite` |
| `apps/archive.nix` | Ark + unzip/zip/p7zip/unrar | 注意 `pkgs.ark` 是 R 内核，Ark 在 `kdePackages` |
| `apps/proxy.nix` | clash-verge（TUN） | — |
| `apps/dsh.nix` | `programs.dsh.desktop.enable` | — |
| `apps/nodejs.nix` | nodejs_24 + pnpm | — |
| `apps/opencode.nix` | opencode-desktop + CLI | **electron override**，见 §6.2 |
| `apps/llamacpp.nix` | `llama-cpp`（CUDA） | 要 `-ngl 99` 才会用 GPU |
| `antigravity-nix`（flake） | Antigravity **App** | 配置在外部 `path:` 仓库 |

## 5. 常见任务

### 加一个软件（单个）
放进对应 `apps/*.nix` 的 `environment.systemPackages`，或新建 `modules/apps/xxx.nix` + 在 `configuration.nix` 应用组加一行 import。

### 加一个功能（多选项）
新建 `modules/features/xxx.nix`，只写该功能选项，然后在功能开关段加 import。

### 升级
```bash
nix flake update nixpkgs                       # 大头，先单独来
sudo nixos-rebuild switch --flake .#nixos
# 其他输入逐个：
nix flake update home-manager noctalia deepseek-harness antigravity-nix
```
GitHub 拉不动时（超时）：`export https_proxy=http://127.0.0.1:7897 http_proxy=... all_proxy=...`（Clash Verge mixed-port 7897）。

### 回滚
```bash
# 依赖回退
git checkout flake.lock && sudo nixos-rebuild switch --flake .#nixos
# 系统代回退
sudo nixos-rebuild switch --rollback
# 单功能回退
# configuration.nix 里注释对应 import 即可
```

### 排查求值问题（不用等下载）
```bash
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
```

## 6. 已知坑（都真实踩过）

1. **flake 只看到被 git 跟踪的文件**。新增文件若不 `git add`，rebuild 会报 `path '...' does not exist`。改完永远先 `git add -A`。
2. **electron EOL 拦截**：26.05 里 `opencode-desktop` 钉着 electron 41，而 nixpkgs 把低于当前稳定线的 electron 标成 insecure，求值直接拒。已在 `apps/opencode.nix` 用 `.override { electron_41 = pkgs.electron; }` 解决。**若 nixpkgs 更新后参数名变了**（`electron_44` 等），改这里的参数名；报错形如 `unexpected argument 'electron_41'`。
3. **nvidia PRIME sync 与 `powerManagement.finegrained` 互斥**，开 finegrained 会黑屏/唤醒异常。当前用 sync，finegrained 必须保持关闭。
4. **docker + Clash TUN**：TUN 接管路由后容器可能没网。需要时把 `172.17.0.0/16`、`172.18.0.0/16` 加进 clash 直连规则，或临时关 TUN。
5. **ollama**：`services.ollama.acceleration` 在新 nixpkgs 已移除，必须用 `package = pkgs.ollama-cuda;`。
6. **llama.cpp 默认 `-ngl 0`**（纯 CPU），要在命令行加 `-ngl 99`。
7. **pip / manylinux 二进制**：必须开 `programs.nix-ld.enable`（已在 `system/nix-ld.nix`），否则 `No such file or directory`。CUDA 扩展编译用 `features/cuda-dev.nix` 提供的 `CUDA_HOME`，`TORCH_CUDA_ARCH_LIST=12.0`。
8. **Noctalia 配色抢占**：`home/niri/niri.nix` 里有个 activation 先写一份 `~/.local/share/niri/colors.kdl` 占位，否则 niri 因为 include 不存在的文件而拒绝启动。**不要删这段**。
9. **默认浏览器**：ChatGPT 类 Electron 应用会在 `.desktop` 里声明 `x-scheme-handler/http(s)`，无显式默认时可能抢占。已在 `apps/browser.nix` 的 `xdg.mime.defaultApplications` 显式钉死为 Edge。
10. **kitty / fish**：`programs.kitty` 与手写 `xdg.configFile."kitty/kitty.conf"` 不能混用；fish 用 `programs.fish` 管理，别手改 `~/.config/fish`。
11. **全局 Wayland 变量**：`env.nix` 里设了 `NIXOS_OZONE_WL=1`，Edge/Electron/Antigravity 依赖它走 Wayland。
12. **NixOS 没有 `/usr/bin`**：绑定里写绝对路径要写 `/run/current-system/sw/bin/...` 或依赖 PATH。
13. **厂商直链源文件会消失**：Edge（packages.microsoft.com）、Steam 引导包、NVIDIA `.run` 都是 unfree，cache.nixos.org 不缓存，只能从厂商下载；厂商删旧版后同一个 lock 无法重建。对策：启用 `system/pin-sources.nix`（GC 保护 + 清单 `/etc/pinned-sources`），再跑 `scripts/backup-sources.sh <移动硬盘路径>` 导出离线缓存；新机器 rebuild 时加 `--option extra-substituters file:///…`。
14. **CUDA 包别本地编译**：`cache.nixos-cuda.org` 已配置，ollama-cuda / CUDA 版 llama-cpp / cudaPackages 都能命中；nix-community.cachix 命中率低，没加。

## 7. 密钥与隐私

- 仓库公开：**任何 API key、密码、token 都不能写进 `.nix`**。
- opencode 的用户配置在 `~/.config/opencode/opencode.jsonc`（仓库外），推荐用 `opencode auth login` 或 `{env:VAR}` 占位。
- SearXNG 的 `secret_key` 不在仓库里：`searx-secret` 服务首次启动时随机生成 `/var/lib/searx-secret/env`（root 0600），经 `environmentFile` + envsubst 注入。
- 历史上曾把第三方端点（yundu.lol）的 key 写进 opencode 配置并出现在对话里，**该 key 应视为已泄露**，若仍在用请吊销。

## 8. 改完的自检清单

```bash
git status --short                 # 预期：只剩你这次的改动
git add -A
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
sudo nixos-rebuild switch --flake .#nixos
systemctl --failed --no-pager
```

涉及以下内容时**必须重启**（不是 switch 就生效）：
- `features/nvidia.nix`（内核模块）
- `features/gaming.nix` 的 `hardware.graphics`
- 内核 / initrd 相关（`system/boot.nix`）

## 9. 给 AI agent 的硬性规则

1. 不要把 `github:` 简写写进 inputs（§3）。
2. 不要全量 `nix flake update` 后直接 rebuild；先 `nix eval ...drvPath` 看是否被 EOL/断言拦住。
3. 不要改 `hardware-configuration.nix`。
4. 不要往仓库写密钥；不要顺手 `git push` 别人的密钥历史。
5. 新增文件后必须 `git add`，否则 flake 看不到。
6. 删除功能时同时清理：import 行、模块文件、flake 输入（若有）、lock 条目（`nix flake lock` 会自动清）。
7. 改动 `modules/features/nvidia.nix`、`system/boot.nix` 后要提醒用户重启。
8. Antigravity 是本地 `path:` 输入，别把它改成 GitHub URL（会被上游远程构建覆盖，这是用户的明确意图）。

## 10. 近期决策时间线

| 时间 | 决策 |
|---|---|
| 2026-10 | 重构为 `modules/{system,features,desktop,apps}` + 开关式 imports，新增 README |
| 2026-10 | Ark / ffmpeg / kitty 主题 / fish / 默认浏览器等常规配置 |
| 2026-11 | opencode 装上→卸载→重装（electron override） |
| 2026-11 | ChatGPT 桌面端（含 Codex）装上后卸载；Codex CLI 装上后卸载 |
| 2026-11 | Antigravity **IDE** 卸载，改为 **App**（本地 flake `path:` 输入 + 中文注入） |
| 2026-11 | Denial（Flutter Wayland 合成器）试装后**完整回滚**，只保留 niri |
| 2026-12 | 启用蓝牙；CUDA/GCC 工具链（causal-conv1d / flash-linear-attention 用） |
| 2026-12 | 本文件（交接文档） |

## 11. 日常维护日历

### 每周（10 分钟）

```bash
# 1. 只更新 nixpkgs，先验证再重建
nix flake update nixpkgs
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
sudo nixos-rebuild switch --flake .#nixos

# 2. 健康检查
systemctl --failed --no-pager
nixos-rebuild list-generations | head -5

# 3. 非 Nix 管理的部分
flatpak update -y
docker system prune -f          # autoPrune 每周也会跑，手动只是兜底
```

### 每月

```bash
# 其他 flake 输入逐个更新（别一次全上）
nix flake update home-manager noctalia deepseek-harness antigravity-nix
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
sudo nixos-rebuild switch --flake .#nixos

# 回收空间（保留 14 天回滚窗口）
sudo nix-collect-garbage --delete-older-than 14d
sudo nix store optimise

# 模型跟新
ollama pull qwen3:8b
```

### 每季度 / 大版本升级前

1. `git tag backup-$(date +%F)` —— 给当前可用状态打标签，方便整体回退。
2. `cp flake.lock /tmp/flake.lock.bak`。
3. 全量更新分两步：先只升 `nixpkgs` 并 rebuild 验证，再升其他输入。
4. 升级后逐项过：`nvcc --version`、`nvidia-smi`、`ollama ps`、`systemctl status docker searx bluetooth`。
5. 遇到 electron EOL 报错看 §6.2。

### 需要人工确认的信号

| 现象 | 处理 |
|---|---|
| rebuild 报 `marked as insecure` | 多半是 electron EOL（§6.2）；其他包查 `nixpkgs.config.permittedInsecurePackages` |
| rebuild 报 `option ... does not exist` | 模块没 import，或 flake 模块没加进 `flake.nix` 的 modules 列表 |
| rebuild 报 `path ... does not exist` | 新增文件没 `git add`（§6.1） |
| `nix flake update` 卡住 / 403 | 配代理（§5）或改成单输入更新 |
| 登录后黑屏 / niri 不启动 | TTY 里 `sudo nixos-rebuild switch --rollback`，再看 `journalctl -b -u niri` |
| 改了 nvidia / boot 后异常 | 必须重启，switch 不生效（§8） |

### 不需要定期做的事

- **不要**每周全量 `nix flake update` —— 单输入更新足够，也更好定位问题。
- **不要**手动删 `/nix/store` 里的路径，用 `nix-collect-garbage`。
- **不要**手改 `~/.config/niri`、`~/.config/kitty`、`~/.config/fish` 里的 symlink 目标 —— 改仓库再 rebuild。
