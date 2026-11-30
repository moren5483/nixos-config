# opencode：AI 编码助手
# 桌面版由 nixpkgs 用官方源码构建（Electron 前端，自动更新已禁用），
# 会识别 NIXOS_OZONE_WL，走 Wayland 原生 + fcitx5 输入法。
{ pkgs, ... }:

let
  # 当前 nixpkgs（26.05 稳定分支）里 opencode-desktop 还钉在 electron 41，
  # 而 nixpkgs 把低于"当前稳定线"的 electron 全标成 EOL/insecure，会直接拒绝求值。
  # 覆盖成 nixpkgs 的默认 electron（= 当前稳定版），它会跟着 EOL 线走。
  # 等 nixpkgs 自己升级后可以删掉这段，直接写 pkgs.opencode-desktop。
  opencode-desktop = pkgs.opencode-desktop.override {
    electron_41 = pkgs.electron;
  };
in

{
  environment.systemPackages = [
    opencode-desktop # GUI：启动器里叫 OpenCode
    pkgs.opencode # 终端 TUI 版；不需要就注释这行
  ];
}
