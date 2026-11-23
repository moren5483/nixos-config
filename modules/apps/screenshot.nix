# 截图工具：grim（命令行截图，主要给脚本用）
# niri 自带的截图（Mod+Shift+S / Print）不依赖它，这里装的是 CLI。
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    grim

    # 需要交互式框选区域时再开这行：
    # slurp
    # 典型用法：grim -g "$(slurp)" - | wl-copy
  ];
}
