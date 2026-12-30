#!/bin/bash
# 1. 修改固件默认后台管理 IP 为 192.168.6.1 (避免与光猫冲突)
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# 2. 自动扫描官方 feeds 中所有 luci-app-* 插件，全部设为 =m (只生成独立安装包，不编入固件)
find feeds/ -maxdepth 4 -name "Makefile" | grep "luci-app-" | while read makefile; do
  pkg_name=$(basename "$(dirname "$makefile")")
  echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
done

# 3. 自动扫描 package/ 目录下所有第三方自定义插件，全部设为 =m
find package/ -maxdepth 3 -name "Makefile" | while read makefile; do
  pkg_dir=$(dirname "$makefile")
  pkg_name=$(basename "$pkg_dir")
  # 排除系统核心目录，只勾选插件和依赖
  if [[ "$pkg_dir" == package/luci-app-* ]] || [[ "$pkg_dir" == package/kenzok8-* ]]; then
    echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
  fi
done

# 4. 自动刷新依赖树（会将上述所有插件所需的依赖库和 kmod 驱动一并设为 =m）
make defconfig

