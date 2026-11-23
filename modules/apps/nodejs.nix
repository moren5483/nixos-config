# Node.js 工具链：node（nixpkgs 当前默认 24）+ pnpm
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    nodejs_24 # 也可以写 nodejs，当前默认就指向 24；要别的版本用 nodejs_22 / nodejs_26
    pnpm # 当前是 pnpm 12；要固定大版本可写 pnpm_11 等

    # 项目里用 packageManager 字段锁 pnpm/yarn 版本时需要，按需打开
    # corepack_24
  ];
}
