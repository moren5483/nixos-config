# 本地 LLM 服务：Ollama + CUDA
#
# 用途：向 DSH 等客户端提供 OpenAI 兼容接口 http://127.0.0.1:11434/v1
# 安全：只监听回环地址，不开放防火墙
# 存储：模型在 /var/lib/ollama/models，由 systemd StateDirectory 管理
{ pkgs, ... }:

{
  services.ollama = {
    enable = true;

    # 26.05 已移除 `acceleration` 选项，改用 package 选择硬件后端。
    # 这里直接选 CUDA 变体，避免 nixpkgs.config.cudaSupport 造成全局重编译。
    package = pkgs.ollama-cuda;

    host = "127.0.0.1";
    port = 11434;

    # 模型手动安装：`ollama pull <model>`，不在 Nix 里声明

    environmentVariables = {
      # Ollama 在 <24GB 显存时默认只有 4k 上下文，16k 是 8GB 卡的上限
      OLLAMA_CONTEXT_LENGTH = "16384";
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_KEEP_ALIVE = "30m";
      # 8GB 显存只留一个模型常驻，避免切换时反复加载
      OLLAMA_MAX_LOADED_MODELS = "1";
    };
  };
}
