# 浏览器：Microsoft Edge
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.microsoft-edge ];

  # 明确默认浏览器。
  # 起因：ChatGPT 桌面端的 desktop 文件也声明了 x-scheme-handler/http(s)，
  # 在没有任何显式默认值时，它会和 Edge 一起竞争这个 MIME，结果被它抢走。
  xdg.mime.defaultApplications = {
    "text/html" = "microsoft-edge.desktop";
    "application/xhtml+xml" = "microsoft-edge.desktop";
    "x-scheme-handler/http" = "microsoft-edge.desktop";
    "x-scheme-handler/https" = "microsoft-edge.desktop";
    "x-scheme-handler/about" = "microsoft-edge.desktop";
    "x-scheme-handler/unknown" = "microsoft-edge.desktop";
  };
}
