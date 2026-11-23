# Google Antigravity App（2.x agent 平台，和 IDE 是两个产品）
# 官方只发 Electron tarball，这里用 FHS 包装运行；中文由 antigravity_chinese_v2 注入。
{ pkgs, ... }:

let
  version = "2.34.0";
  src = pkgs.fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-hub/${version}-5887025308631040/linux-x64/Antigravity.tar.gz";
    hash = "sha256-R4xo+Gye9hpQIYWjnpzuxmsSdqalOxkaGbDZzoaYNts=";
  };

  app = pkgs.stdenvNoCC.mkDerivation {
    pname = "antigravity-app-unwrapped";
    inherit version src;
    unpackPhase = "tar -xzf $src";
    installPhase = ''
      mkdir -p $out/opt
      cp -a Antigravity-x64 $out/opt/antigravity
    '';
  };

  launcher = pkgs.writeShellScript "antigravity-app" ''
    # 某些桌面环境会带 ELECTRON_RUN_AS_NODE，Electron 会退化成 Node 而不是 GUI
    unset ELECTRON_RUN_AS_NODE NODE_OPTIONS
    exec ${app}/opt/antigravity/antigravity "$@"
  '';

  wrapped = pkgs.buildFHSEnv {
    name = "antigravity-app";
    targetPkgs =
      p: with p;
      [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libdrm
        libGL
        libgbm
        libnotify
        libpulseaudio
        libxkbcommon
        libsecret
        nspr
        nss
        pango
        systemd
        udev
        xorg.libX11
        xorg.libXcomposite
        xorg.libXdamage
        xorg.libXext
        xorg.libXfixes
        xorg.libXrandr
        xorg.libXrender
        xorg.libXi
        xorg.libXcursor
        xorg.libXScrnSaver
        xorg.libxcb
        xorg.libxshmfence
      ];
    runScript = launcher;
  };

  desktop = pkgs.makeDesktopItem {
    name = "antigravity-app";
    exec = "antigravity-app %U";
    desktopName = "Antigravity App";
    comment = "Google Antigravity agent platform";
    categories = [ "Development" ];
    mimeTypes = [ "x-scheme-handler/antigravity" ];
  };
in
{
  environment.systemPackages = [ wrapped desktop ];

  # 浏览器 OAuth 回调 antigravity:// 交给 App
  xdg.mime.defaultApplications."x-scheme-handler/antigravity" = "antigravity-app.desktop";
}
