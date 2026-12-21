# SearXNG：本地元搜索引擎，只监听 127.0.0.1:8888
{ pkgs, ... }:

let
  secretDir = "/var/lib/searx-secret";
in

{
  # 幂等生成密钥：文件已存在就什么都不做；换机器/重装时自动生成新的
  # （只会让旧会话失效，对单人本机实例无影响）
  systemd.services.searx-secret = {
    description = "Generate SearXNG secret key";
    before = [ "searx-init.service" ];
    requiredBy = [ "searx-init.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      StateDirectory = "searx-secret";
      StateDirectoryMode = "0700";
      UMask = "0077";
    };
    script = ''
      f=${secretDir}/env
      if [ ! -s "$f" ]; then
        echo "SEARX_SECRET_KEY=$(${pkgs.openssl}/bin/openssl rand -hex 32)" > "$f"
      fi
    '';
  };

  services.searx = {
    enable = true;
    environmentFile = "${secretDir}/env";

    settings = {
      use_default_settings = true;

      general.instance_name = "SearXNG";

      server = {
        bind_address = "127.0.0.1";
        port = 8888;

        # 会话 / CSRF 签名用。不写进仓库/nix store：由下面的 searx-secret 服务
        # 首次启动时随机生成到 /var/lib/searx-secret/env（root 0600），
        # searx-init 渲染 settings.yml 时用 envsubst 替换进去。
        secret_key = "$SEARX_SECRET_KEY";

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
