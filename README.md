# 1Panel v1 AMD GPU 监控兼容层

让 **1Panel v1** 的「GPU 监控」页面在 **AMD 显卡**（`amdgpu` 驱动）上显示真实数据。

## 背景

1Panel v1（含 v1.10 LTS）的 GPU 监控只识别两条命令：

- `nvidia-smi`（NVIDIA）
- `xpu-smi`（Intel Xe）

它没有 AMD 后端，因此 AMD 显卡会报：

> 当前系统未检测到 NVIDIA-SMI 或者 XPU-SMI 指令，请检查后重试！

1Panel v2 已原生支持 AMD GPU；本仓库适用于暂时不想升级到 v2 的场景。

## 原理

提供一个 `nvidia-smi` 兼容脚本：

- **只**实现 `nvidia-smi -q -x`（1Panel v1 实际调用并解析的命令），输出其可解析的 v11 XML；
- 数据全部来自真实的 `amdgpu` sysfs：GPU 利用率、温度、功耗、显存占用、PCIe 地址；
- 其他所有参数一律报错退出，避免 Ollama / PyTorch / CUDA 程序误判本机有 NVIDIA GPU；
- 通过 systemd drop-in，**只把该脚本加入 `1panel.service` 的 PATH**，不污染全局环境。

## 安装

需要 root 权限：

```bash
git clone https://github.com/gausszhou/1panel-v1-amd-gpu-shim.git
cd 1panel-v1-amd-gpu-shim
sudo bash install.sh
```

安装脚本会：

1. 将脚本安装到 `/opt/amd-gpu-shim/bin/nvidia-smi`
2. 写入 `/etc/systemd/system/1panel.service.d/10-amd-gpu-shim.conf`
3. `systemctl daemon-reload && systemctl restart 1panel`

随后刷新 1Panel 的「GPU 监控」页面即可。

## 验证

```bash
sudo systemctl show 1panel -p Environment
# PATH 应以 /opt/amd-gpu-shim/bin 开头

sudo /opt/amd-gpu-shim/bin/nvidia-smi -q -x | head
```

预期输出片段：

```xml
<!DOCTYPE nvidia_smi_log SYSTEM "nvsmi_device_v11.dtd">
<nvidia_smi_log>
<driver_version>6.8.0-138-generic</driver_version>
<attached_gpus>1</attached_gpus>
<gpu id="0000:03:00.0">
<product_name>AMD Radeon Vega 8 Graphics (Renoir)</product_name>
<temperature><gpu_temp>30 C</gpu_temp></temperature>
<fb_memory_usage><total>2048 MB</total><used>35 MB</used></fb_memory_usage>
<utilization><gpu_util>0 %</gpu_util></utilization>
</gpu>
</nvidia_smi_log>
```

## 卸载

```bash
cd 1panel-v1-amd-gpu-shim
sudo bash uninstall.sh
```

## 说明与限制

- 这是兼容层而非真正的 NVIDIA 驱动：面板显示的是 AMD 显卡信息，CUDA 版本显示 `N/A`。
- 核显显存为共享系统内存，容量取自 `mem_info_vram_total`。
- 若以后升级到 1Panel v2（原生 AMD 支持），请先卸载本兼容层，避免 PATH 中的假 `nvidia-smi` 干扰。
- 脚本会寻找 `/sys/class/drm/card*/device/gpu_busy_percent` 存在的第一个设备作为 AMD GPU；多显卡机器可能只显示第一块。

## License

Apache-2.0
