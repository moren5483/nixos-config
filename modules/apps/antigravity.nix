# Google Antigravity：agentic IDE（VS Code 分支）
# 包名在不同 nixpkgs 版本里可能是 antigravity-ide 或 antigravity，这里两个都兼容。
# 注意：license 是 unfree，依赖 nixpkgs.config.allowUnfree = true（本项目已开）。
{ pkgs, ... }:

let
  antigravity = pkgs.antigravity-ide or pkgs.antigravity;
in

{
  environment.systemPackages = [ antigravity ];
}
