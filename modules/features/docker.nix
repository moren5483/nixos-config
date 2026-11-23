# Docker：容器运行时 + 定期清理
{ ... }:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;

    # 重启 docker 服务（比如升级）时不杀掉正在跑的容器
    daemon.settings.live-restore = true;

    # 每周清一次悬空镜像 / 已停止容器（不碰具名数据卷）
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # 让 jin 直接用 docker，不必每条命令都 sudo
  # 注意：docker 组等价于 root 权限，只给自己加
  users.users.jin.extraGroups = [ "docker" ];

  # 想在容器里用独显（ollama、CUDA 镜像等）时打开下面这行：
  # virtualisation.docker.enableNvidia = true;
}
