#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# 1. 修改固件默认后台管理 IP 为 192.168.6.1（避免与光猫冲突）
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# 2. 自动扫描官方 feeds 中所有 luci-app-* 插件，全部设为 =m（只生成独立安装包，不填入固件）
find feeds/ package/feeds/ -maxdepth 4 -name "Makefile" | grep "luci-app-" | while read makefile; do
  pkg_name=$(basename "$(dirname "$makefile")")
  echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
done

# 3. 自动扫描 package/ 目录下所有第三方自定义插件，全部设为 =m
find package/ -maxdepth 3 -name "Makefile" | while read makefile; do
  pkg_dir=$(dirname "$makefile")
  pkg_name=$(basename "$pkg_dir")
  # 排除系统核心目录，只勾选插件和依赖
  if [[ "$pkg_dir" == package/luci-app-* ]] || [[ "$pkg_dir" == package/feeds/kenzo/* ]] || [[ "$pkg_dir" == package/feeds/small/* ]]; then
    echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
  fi
done

# 4. 自动刷新依赖树（会将上述所有插件所需的依赖库和 kmod 驱动一并设为 =m）
# 注意：make defconfig 由工作流统一执行，这里不再重复调用

