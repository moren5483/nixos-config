# 图形界面文本编辑器
# KWrite 自 KDE Gear 24.12 起并入 Kate 源码，nixpkgs 里没有独立的 kwrite 包；
# 装 kdePackages.kate 会同时构建出 kate 和 kwrite 两个命令。
{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.kdePackages.kate # 提供 kwrite（轻量编辑器）与 kate（完整编辑器）
  ];
}
