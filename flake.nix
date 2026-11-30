{
  description = "NixOS configuration";

  # 全部输入都用 git+https 而不是 github: 简写。
  # 原因：github: 走 api.github.com 解析 HEAD，未认证时 60 次/小时/IP，
  # 共享出口 IP 很容易 403；git+https 只走 git 协议，不碰 API。
  inputs = {
    nixpkgs.url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixos-26.05&shallow=1";

    niri.url = "git+https://github.com/sodiboo/niri-flake";
    niri.inputs.nixpkgs.follows = "nixpkgs";

    noctalia.url = "git+https://github.com/noctalia-dev/noctalia?ref=cachix";

    home-manager.url = "git+https://github.com/nix-community/home-manager?ref=release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # 新增 DeepSeek Harness 的 Flake 输入
    deepseek-harness.url = "git+https://github.com/moraxyc/deepseek-harness.nix";

    # Google Antigravity App（官方 Linux tarball + FHS + 汉化与猫娘观察窗 HUD 注入）
    # 指向本地 Project 仓库，避免被上游远程构建覆盖
    antigravity-nix = {
      url = "path:/home/jin/Project/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, niri, noctalia, home-manager, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        niri.nixosModules.niri
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.jin = import ./home/home.nix;
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
