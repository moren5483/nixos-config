#!/usr/bin/env bash
# 把 /etc/pinned-sources 里列出的厂商源文件导出成一个离线二进制缓存目录。
#
# 用法：
#   scripts/backup-sources.sh [目标目录]      # 默认 ~/nix-source-backup
#
# 建议把目标目录放到移动硬盘 / NAS。目录是增量的，重复运行只会补新文件。
#
# 新机器恢复（上游已删旧版本时）：
#   sudo nixos-rebuild switch --flake .#nixos \
#     --option extra-substituters file:///path/to/nix-source-backup
# 这些都是定长哈希（fixed-output）的源文件，Nix 按内容校验，不需要签名。
set -euo pipefail

dest="${1:-$HOME/nix-source-backup}"
list=/run/current-system/etc/pinned-sources

if [ ! -s "$list" ]; then
  echo "找不到 $list：先 nixos-rebuild switch 一次（需要启用 modules/system/pin-sources.nix）" >&2
  exit 1
fi

mkdir -p "$dest"
mapfile -t paths < "$list"

echo "导出 ${#paths[@]} 个源文件到 $dest ..."
nix copy --to "file://$dest?compression=none" "${paths[@]}"

echo "完成："
for p in "${paths[@]}"; do
  printf '  %s\n' "$(basename "$p")"
done
du -sh "$dest"
