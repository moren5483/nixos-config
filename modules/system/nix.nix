# Nix 自身设置：flakes、缓存镜像、信任用户、允许非自由软件
{ ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # 国内镜像优先，避免 cache.nixos.org 拉取慢
  # （NixOS 会自动在末尾追加 cache.nixos.org 兜底）
  # 实际查询顺序按各源 nix-cache-info 里的 Priority：国内镜像 = 40，
  # cachix = 41，所以 nixpkgs 里的包总是先走国内镜像，cachix 只兜第三方包。
  nix.settings.substituters = [
    "https://deepseek-harness-nix.cachix.org"
    # noctalia 的 cachix 分支对应的预编译包，没有它就要本地编译整个 shell
    "https://noctalia.cachix.org"
    # NixOS CUDA 团队的官方缓存：ollama-cuda / CUDA 版 llama-cpp / cudaPackages
    # 都能命中（cache.nixos.org 不收 unfree，否则这些要本地编译几个小时）
    "https://cache.nixos-cuda.org"
    "https://mirrors.ustc.edu.cn/nix-channels/store"
    "https://mirror.sjtu.edu.cn/nix-channels/store"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
  ];

  nix.settings.trusted-public-keys = [
    "deepseek-harness-nix.cachix.org-1:5NrkwLN9veNMhiINtU5ZeV4isXFhFsOwn6Ms7J1M+TA="
    "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
  ];

  # jin 是 trusted-user，才能直接 nix build 往 store 里写
  nix.settings.trusted-users = [
    "root"
    "jin"
  ];

  nixpkgs.config.allowUnfree = true;
}
