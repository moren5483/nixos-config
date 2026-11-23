# llama.cpp：GGUF 推理工具（llama-cli / llama-server / llama-bench）
# 这里用 CUDA 构建，直接吃 RTX 5060；只用 CPU 的话把 cudaSupport 改成 false
# （体积小很多、构建也快，8B 模型在 24 线程上大约 5 tok/s）。
{ pkgs, ... }:

let
  llama-cpp = pkgs.llama-cpp.override {
    cudaSupport = true;
  };
in

{
  environment.systemPackages = [ llama-cpp ];
}
