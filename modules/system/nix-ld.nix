# nix-ld：让未经 Nix 修补的预编译 ELF 也能运行
# 背景：NixOS 没有 /lib64/ld-linux-x86-64.so.2，pip 装的 manylinux 二进制
#      （uv、ruff 之类的独立可执行文件）会报 "No such file or directory"。
#      开启后 nix-ld 提供一个兼容的动态链接器，把它们接到 /nix/store 的库上。
#
# 开启后模块自带一组默认库（zlib / zstd / libstdc++ / curl / openssl /
# libxml2 / systemd 等），大部分轮子够用；真缺库时再追加：
#   programs.nix-ld.libraries = with pkgs; [ libGL glib fontconfig freetype ];
{ ... }:

{
  programs.nix-ld.enable = true;
}
