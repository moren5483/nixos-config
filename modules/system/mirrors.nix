# 语言包管理器的国内镜像（pip / uv / npm / pnpm / corepack）
#
# Nix 自身的二进制缓存镜像在 nix.nix，Flatpak 在 features/flatpak.nix，
# Docker 在 features/docker.nix。这里只管 Nix 之外、开发时现场下载的包。
#
# 用 sessionVariables（写进 PAM 环境），这样从 niri 启动的 IDE / 编辑器
# 里调用的 pip、npm 也能拿到，不只是终端。
# 某个项目要临时用官方源：PIP_INDEX_URL=https://pypi.org/simple pip install ...
{ ... }:

let
  pypi = "https://mirrors.ustc.edu.cn/pypi/simple";
  npm = "https://registry.npmmirror.com";
in

{
  # pip：系统级配置文件 /etc/pip.conf（用户 ~/.config/pip/pip.conf 可覆盖）
  environment.etc."pip.conf".text = ''
    [global]
    index-url = ${pypi}
    # 不加 extra-index-url = pypi.org：pip 会对每个包同时查两个源，
    # 官方源一卡住所有安装都跟着卡。刚发布、镜像还没同步的版本临时用
    # PIP_INDEX_URL=https://pypi.org/simple 即可。
  '';

  environment.sessionVariables = {
    # uv 不读 pip.conf，单独设
    UV_DEFAULT_INDEX = pypi;

    # npm 认 npm_config_registry；pnpm 12+ 只认 pnpm_config_registry，两个都设
    npm_config_registry = npm;
    pnpm_config_registry = npm;
    # corepack 下载 pnpm / yarn 本体时用
    COREPACK_NPM_REGISTRY = npm;
  };
}
