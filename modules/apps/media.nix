# 媒体：mpv 播放器 + Loupe 看图（可裁剪/旋转/翻转）+ ffmpeg 转码工具
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    mpv
    loupe
    ffmpeg # 转码/剪辑/抽帧；要全编解码器（体积大得多）换成 ffmpeg-full
  ];

  xdg.mime.defaultApplications = {
    "image/png" = "org.gnome.Loupe.desktop";
    "image/jpeg" = "org.gnome.Loupe.desktop";
    "image/gif" = "org.gnome.Loupe.desktop";
    "image/webp" = "org.gnome.Loupe.desktop";
    "image/bmp" = "org.gnome.Loupe.desktop";
    "image/tiff" = "org.gnome.Loupe.desktop";
    "image/svg+xml" = "org.gnome.Loupe.desktop";
  };
}
