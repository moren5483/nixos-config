# SearXNG：本地元搜索引擎，只监听 127.0.0.1:8888
{ ... }:

{
  services.searx = {
    enable = true;

    settings = {
      use_default_settings = true;

      general.instance_name = "SearXNG";

      server = {
        bind_address = "127.0.0.1";
        port = 8888;

        # 会话 / CSRF 签名用。settings 会被渲染进 nix store（全局可读），
        # 只是本机单人实例，泄露也无实际危害；介意的话改用 environmentFile + $SEARX_SECRET
        secret_key = "bd407e9a417f55f7b1983a869080673f3dac0ba4ec5a2b68751d709eb704ad0d";

        # 单人本机使用不需要限流（开了还得额外起 redis）
        limiter = false;

        # 图片经实例代理，避免被上游站点追踪
        image_proxy = true;
      };

      search = {
        safe_search = 1;
        default_lang = "zh-CN";
        autocomplete = "";
        # 同时允许 JSON 输出，方便脚本 / AI 调用：/search?q=xxx&format=json
        formats = [ "html" "json" ];
      };

      ui.default_locale = "zh-Hans-CN";

      outgoing = {
        request_timeout = 3.0;
        max_request_timeout = 10.0;
      };

      # 国内直连更稳的引擎（默认配置里 baidu 是 disabled，这里只改这个字段，
      # 其余字段由 use_default_settings 合并进来）
      engines = [
        {
          name = "baidu";
          disabled = false;
        }
      ];
    };
  };
}
