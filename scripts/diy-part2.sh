#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# 说明：
# 除了第一行的#!/bin/bash不要动，其他的设置，前面带#表示不起作用，不带的表示起作用了（根据你自己需要打开或者关闭）
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# FIX: GitHub 已于 2024-01-08 停用 SVN 协议，用 sparse git clone 替代 svn co
gh_get_dir() {
  local repo="$1" subdir="$2" dest="$3" tmp
  tmp="$(mktemp -d)"
  git clone --depth=1 --filter=blob:none --sparse "$repo" "$tmp" || { rm -rf "$tmp"; return 1; }
  git -C "$tmp" sparse-checkout set "$subdir" || { rm -rf "$tmp"; return 1; }
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -r "$tmp/$subdir" "$dest"
  rm -rf "$tmp"
}

# 修改openwrt登陆地址,把下面的192.168.123.1修改成你想要的就可以了
sed -i 's/192.168.1.1/192.168.123.1/g' package/base-files/files/bin/config_generate

# 修改主机名字，把OpenWrt-123修改你喜欢的就行（不能纯数字或者使用中文）
sed -i 's/OpenWrt/E8820S/g' package/base-files/files/bin/config_generate

# 修改开源驱动wifi名称
sed -i 's/OpenWrt/ZTE-E8820S-%s/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

# 修改闭源驱动2G wifi名称
sed -i 's/OpenWrt_2G/ZTE-E8820/g' package/lean/mt/drivers/mt_wifi/files/mt7603.dat

# 修改闭源驱动5G wifi名称
sed -i 's/OpenWrt_5G/ZTE-E8820-5G/g' package/lean/mt/drivers/mt_wifi/files/mt7612.dat

# 设置密码为空（安装固件时无需密码登陆，然后自己修改想要的密码）
sed -i 's@.*CYXluq4wUazHjmCDBCqXF*@#&@g' ./package/lean/default-settings/files/zzz-default-settings

# 修改banne文件（banne文件在根目录）（不要修改此行代码,怕弄的diy-lede.sh文件全失效,不需要的话前面加#，或者全行代码删除了）
#rm -rf ./package/base-files/files/etc/banne && cd .. && cp -f ./banner openwrt/package/base-files/files/etc/ && cd openwrt

# 更改时区
sed -i "s/'UTC'/'CST-8'\n        set system.@system[-1].zonename='Asia\/Shanghai'/g" package/base-files/files/bin/config_generate

# 添加额外软件包 add passwall
# add kengzo 源
git clone https://github.com/kenzok8/openwrt-packages package/new/kengzo
git clone https://github.com/kenzok8/small package/new/small

# Clone community packages to package/community
mkdir package/community
pushd package/community

# Add Lienol's Packages
git clone --depth=1 https://github.com/Lienol/openwrt-package

# Add dnsfilter
git clone --depth=1 https://github.com/garypang13/luci-app-dnsfilter

# Add luci-app-passwall: 旧源 xiaorouji/openwrt-passwall 已 404，已移除；
# 代理插件改由 diy-part1.sh 中的 fw876/helloworld feed 提供

# Add luci-app-vssr <M>
git clone --depth=1 https://github.com/jerrykuku/lua-maxminddb.git
git clone --depth=1 https://github.com/jerrykuku/luci-app-vssr

# Add mentohust & luci-app-mentohust
git clone --depth=1 https://github.com/BoringCat/luci-app-mentohust
git clone --depth=1 https://github.com/KyleRicardo/MentoHUST-OpenWrt-ipk

# Add minieap & luci-proto-minieap
git clone --depth=1 https://github.com/ysc3839/luci-proto-minieap
gh_get_dir https://github.com/project-openwrt/openwrt.git package/ntlf9t/minieap minieap

# Add ServerChan
git clone --depth=1 https://github.com/tty228/luci-app-serverchan

# Add OpenClash
git clone --depth=1 -b master https://github.com/vernesong/OpenClash

# Add luci-app-onliner (need luci-app-nlbwmon)
git clone --depth=1 https://github.com/rufengsuixing/luci-app-onliner

# Add luci-app-adguardhome
git clone --depth=1 https://github.com/SuLingGG/luci-app-adguardhome

# Add luci-app-diskman
git clone --depth=1 https://github.com/SuLingGG/luci-app-diskman
mkdir parted
cp luci-app-diskman/Parted.Makefile parted/Makefile

# Add luci-app-dockerman
rm -rf ../lean/luci-app-docker
git clone --depth=1 https://github.com/KFERMercer/luci-app-dockerman
git clone --depth=1 https://github.com/lisaac/luci-lib-docker

# Add luci-app-gowebdav
git clone --depth=1 https://github.com/project-openwrt/openwrt-gowebdav

# Add luci-theme-argon
git clone --depth=1 -b 18.06 https://github.com/jerrykuku/luci-theme-argon
git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config
rm -rf ../lean/luci-theme-argon

# Add luci-theme-rosy
git clone --depth=1 -b openwrt-18.06 https://github.com/shiyu1314/luci-theme-rosy
rm -rf ../lean/luci-theme-rosy

# Use immortalwrt's luci-app-netdata
#rm -rf ../lean/luci-app-netdata
#svn co https://github.com/immortalwrt/immortalwrt/trunk/package/ntlf9t/luci-app-netdata

# Add tmate
git clone --depth=1 https://github.com/project-openwrt/openwrt-tmate

# Add subconverter
git clone --depth=1 https://github.com/tindy2013/openwrt-subconverter

# Add gotop
gh_get_dir https://github.com/project-openwrt/openwrt.git package/ctcgfw/gotop gotop

# Add smartdns
gh_get_dir https://github.com/pymumu/smartdns.git package/openwrt ../smartdns
gh_get_dir https://github.com/project-openwrt/openwrt.git package/ntlf9t/luci-app-smartdns ../luci-app-smartdns

# Add luci-udptools
git clone --depth=1 https://github.com/zcy85611/openwrt-luci-kcp-udp

# Add OpenAppFilter
git clone --depth=1 https://github.com/destan19/OpenAppFilter

# Add luci-app-oled (R2S Only)
#git clone --depth=1 https://github.com/NateLol/luci-app-oled

# Add driver for rtl8821cu & rtl8812au-ac
#gh_get_dir https://github.com/project-openwrt/openwrt.git package/ctcgfw/rtl8812au-ac rtl8812au-ac
#gh_get_dir https://github.com/project-openwrt/openwrt.git package/ctcgfw/rtl8821cu rtl8821cu
#popd

# Add netdata
#pushd feeds/packages/admin
#rm -rf netdata
#svn co https://github.com/immortalwrt/packages/trunk/admin/netdata
#popd

# Mod zzz-default-settings
pushd package/lean/default-settings/files
sed -i '/http/d' zzz-default-settings
export orig_version="$(cat "zzz-default-settings" | grep DISTRIB_REVISION= | awk -F "'" '{print $2}')"
sed -i "s/${orig_version}/${orig_version} ($(date +"%Y-%m-%d"))/g" zzz-default-settings
popd

# Fix libssh
#pushd feeds/packages/libs
#rm -rf libssh
#gh_get_dir https://github.com/openwrt/packages.git libs/libssh libssh
#popd

# Use Lienol's https-dns-proxy package
pushd feeds/packages/net
rm -rf https-dns-proxy
gh_get_dir https://github.com/Lienol/openwrt-packages.git net/https-dns-proxy https-dns-proxy
popd

# Use snapshots syncthing package
pushd feeds/packages/utils
rm -rf syncthing
gh_get_dir https://github.com/openwrt/packages.git utils/syncthing syncthing
popd

# Fix mt76 wireless driver
#pushd package/kernel/mt76
#sed -i '/mt7662u_rom_patch.bin/a\\techo mt76-usb disable_usb_sg=1 > $\(1\)\/etc\/modules.d\/mt76-usb' Makefile
#popd

# Add po2lmo
git clone https://github.com/openwrt-dev/po2lmo.git
pushd po2lmo
make && sudo make install
popd

# Change default shell to zsh
#sed -i 's/\/bin\/ash/\/usr\/bin\/zsh/g' package/base-files/files/etc/passwd


#设置FAT为utf8编码
find target/linux -path "target/linux/*/config-*" | xargs -i sed -i '$a CONFIG_ACPI=y\nCONFIG_X86_ACPI_CPUFREQ=y\n \
CONFIG_NR_CPUS=128\nCONFIG_FAT_DEFAULT_IOCHARSET="utf8"' {}

# FIX: ffmpeg 9.0.1 在 OpenWrt 未启用 CONFIG_BUILD_PATENTED 时会
# --disable-decoder="hevc" --disable-parser="hevc"，但 hevcparse 未选中 hevc_sei，
# 默认启用的 dovi_split 滤镜导致链接 libavcodec.so 报：
#   undefined reference to `ff_hevc_decode_nal_sei'
# 同步上游 openwrt/packages 的官方补丁（coolsnowwolf/packages 尚未合入）。
# 本脚本在 feeds install 之后执行，此处补入 patch 即可在 make prepare 阶段生效。
FFMPEG_PATCH_DIR="feeds/packages/multimedia/ffmpeg/patches"
FFMPEG_PATCH_FILE="$FFMPEG_PATCH_DIR/190-configure-hevcparse-select-hevc_sei.patch"
if [ -d "$FFMPEG_PATCH_DIR" ]; then
    cat > "$FFMPEG_PATCH_FILE" <<'EOF'
--- a/configure
+++ b/configure
@@ -3093,7 +3093,7 @@
 h264dsp_select="startcode"
 h264parse_select="golomb"
 h264_sei_select="golomb itut_t35"
-hevcparse_select="golomb"
+hevcparse_select="golomb hevc_sei"
 hevc_sei_select="golomb itut_t35"
 iso_writer_select="golomb"
 frame_thread_encoder_deps="encoders threads"
EOF
fi

# FIX: coolsnowwolf/luci 的 luci-app-airplay2 依赖 +shairport-sync-openssl，
# 却同时打包 etc/config/shairport-sync 与 etc/init.d/shairport-sync，
# 与 feeds/packages/sound/shairport-sync 冲突，apk 安装阶段报：
#   ERROR: luci-app-airplay2: trying to overwrite etc/config/shairport-sync owned by shairport-sync-openssl
# 移除 luci-app-airplay2 中的重复文件，由 shairport-sync-openssl 统一提供后端与配置。
rm -f feeds/luci/applications/luci-app-airplay2/root/etc/config/shairport-sync \
      feeds/luci/applications/luci-app-airplay2/root/etc/init.d/shairport-sync
rm -f build_dir/target-*/luci-app-airplay2/root/etc/config/shairport-sync \
      build_dir/target-*/luci-app-airplay2/root/etc/init.d/shairport-sync
