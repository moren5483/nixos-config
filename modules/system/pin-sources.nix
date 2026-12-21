# 钉住闭源 / 厂商直链的源文件，防止上游删旧版本后同一个 flake.lock 无法重建
#
# 背景：cache.nixos.org 不缓存 unfree 包，这类包（Edge、NVIDIA 驱动、Steam 等）
#      每次构建都要从厂商服务器下载原始文件。厂商一删旧版本（Edge 尤其频繁），
#      过一段时间再用同一个 lock 重装就会 404。
#
# 做法（全自动，跟随 configuration.nix 的开关）：
#   1. 从已启用的系统包里挑出 unfree 且有 src 的包，加上 NVIDIA 驱动、Steam
#      引导包、Proton 兼容层，把它们的 src 收集起来；
#   2. system.extraDependencies：只要这一代系统还在，源文件就不会被 GC 回收；
#   3. 清单写到 /etc/pinned-sources，供 scripts/backup-sources.sh 导出成
#      离线二进制缓存（可拷到移动硬盘 / NAS，新机器装系统时当 substituter 用）。
{ config, lib, pkgs, ... }:

let
  isUnfree =
    p:
    let
      licenses = lib.toList (p.meta.license or [ ]);
    in
    licenses != [ ] && !(lib.all (l: l.free or true) licenses);

  fromSystemPackages = map (p: p.src) (
    lib.filter (p: p ? src && isUnfree p) config.environment.systemPackages
  );

  nvidia = lib.optional (lib.elem "nvidia" config.services.xserver.videoDrivers) config.hardware.nvidia.package.src;

  steam = lib.optionals config.programs.steam.enable (
    [ pkgs.steam-unwrapped.src ] ++ map (p: p.src) (lib.filter (p: p ? src) config.programs.steam.extraCompatPackages)
  );

  # 只保留真正的下载产物（fetchurl / fetchzip），排除本地路径等
  pinnedSources = lib.unique (
    lib.filter (s: lib.isDerivation s) (fromSystemPackages ++ nvidia ++ steam)
  );
in

{
  system.extraDependencies = pinnedSources;

  environment.etc."pinned-sources".text = lib.concatMapStrings (s: "${s}\n") pinnedSources;
}
