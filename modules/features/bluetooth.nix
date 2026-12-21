# 蓝牙：BlueZ 服务 + 开机自动上电
# powerOnBoot 默认就是 true，这里显式写出来；关掉它则需要每次手动
# `bluetoothctl power on`。注释掉整个 import 即彻底关闭蓝牙。
{ ... }:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
}
