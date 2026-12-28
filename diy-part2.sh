#!/bin/bash
# DIY脚本
# https://github.com/P3TERX/Actions-OpenWrt
# 文件名: diy-part2.sh
# 功能说明: OpenWrt DIY脚本第2部分（更新feeds之后）
# 版权: (c) 2019-2024 P3TERX <https://p3terx.com>
# 基于 MIT 开源协议，详见 /LICENSE

# 修改默认IP地址
#sed -i 's/192.168.1.1/192.168.100.1/g' package/base-files/files/bin/config_generate


# 修改默认主题为 argon（路径不存在时跳过，不中断编译）
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile 2>/dev/null || true

# 补齐 libffi：immortalwrt/packages 已将 libffi 移至核心仓库，而锁定的上游核心不含该包，
# 导致 glib2-gobject 打包时报 "missing dependencies for the following libraries: libffi.so.8"
if [ ! -f package/libs/libffi/Makefile ]; then
  mkdir -p package/libs/libffi
  cp "$GITHUB_WORKSPACE/package/libffi/Makefile" package/libs/libffi/Makefile
fi

# 直接生成 raw ext4 的 system.img（去掉 sparse-img），便于 fastboot / EDL 直接刷入
sed -i 's/IMAGE\/system\.img := append-rootfs | sparse-img | append-metadata/IMAGE\/system.img := append-rootfs | append-metadata/' target/linux/msm89xx/image/Makefile

# 防止 00_rootfs_resizer 无条件 reboot 导致无限重启：
# 该脚本末尾的 apk del rootfs-resizer 在本镜像无 apk 时失败，随后仍执行 reboot，
# 导致 uci-defaults 来不及清理脚本，每次开机都重跑，/etc/config/wireless 永远无法生成。
RESIZER="feeds/openstick/utils/rootfs-resizer/files/00_rootfs_resizer"
if [ -f "$RESIZER" ]; then
  sed -i '/^apk del rootfs-resizer$/d; /^reboot$/d' "$RESIZER"
fi

# 启用 IPv4 策略路由（直接写入内核 platform config，绕过 make defconfig 的依赖检查）
# CONFIG_KERNEL_IP_ADVANCED_ROUTER 在 OpenWrt Config.in 中无对应 wrapper，必须用此方式
#for cfg in target/linux/msm89xx/config-*; do
#  grep -q 'CONFIG_IP_ADVANCED_ROUTER' "$cfg" || echo 'CONFIG_IP_ADVANCED_ROUTER=y' >> "$cfg"
#  grep -q 'CONFIG_IP_MULTIPLE_TABLES' "$cfg" || echo 'CONFIG_IP_MULTIPLE_TABLES=y' >> "$cfg"
#done


# 临时添加的插件
# git clone https://github.com/lkiuyu/luci-app-cpu-perf package/luci-app-cpu-perf
# git clone https://github.com/lkiuyu/luci-app-cpu-status package/luci-app-cpu-status
# git clone https://github.com/gSpotx2f/luci-app-cpu-status-mini package/luci-app-cpu-status-mini
# git clone https://github.com/lkiuyu/luci-app-temp-status package/luci-app-temp-status
# git clone https://github.com/lkiuyu/DbusSmsForwardCPlus package/DbusSmsForwardCPlus
