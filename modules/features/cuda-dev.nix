# CUDA / C++ 开发工具链：用于编译 PyTorch 的 CUDA 扩展
# （causal-conv1d、flash-attn、deepspeed 这类只有 sdist、要现场 nvcc 编译的包）
#
# 注意：PyTorch 的 pip wheel 自带 CUDA 运行时（cu128），这里提供的是编译器
# 和头文件；两者小版本不一致一般没问题，真报错时见 README 里的 pip-nvcc 方案。
{ pkgs, ... }:

let
  # nvcc / cudart / cccl / cublas 分散在不同输出里，
  # 拼成一个 CUDA_HOME 结构（bin/nvcc + include + lib64）供 setuptools 使用
  cuda = pkgs.symlinkJoin {
    name = "cuda-toolkit";
    paths = with pkgs.cudaPackages; [
      cuda_nvcc
      cuda_cudart
      cuda_cccl
      libcublas
    ];
  };
in

{
  environment.systemPackages = with pkgs; [
    # C/C++ 工具链
    gcc
    gnumake
    cmake
    ninja
    pkg-config

    # Python 构建环境
    python3
    python3Packages.pip
    python3Packages.virtualenv
    python3Packages.wheel

    cuda
  ];

  environment.sessionVariables = {
    CUDA_HOME = "${cuda}";
    # RTX 5060 = Blackwell = compute capability 12.0
    TORCH_CUDA_ARCH_LIST = "12.0";
  };
}
