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



# FIX: coolsnowwolf/lede 25.12 已移除 zte_e8820s 设备定义，导致旧 .config 中的
# CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s 在 make defconfig 时被回退为默认
# 设备 adslr_g7（16MB NOR，与 E8820S 的 128MB NAND 不兼容，且只产出 initramfs）。
# 此处补回 ZTE E8820S 设备定义（MTK SDK 分区，兼容 DSA / 内核 6.18），并强制
# 选中该设备，确保生成 zte_e8820s-squashfs-{sysupgrade,factory}.bin。
sed -i 's/^CONFIG_TARGET_ramips_mt7621_DEVICE_.*=y$/CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y/' .config
grep -q '^CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y' .config || \
    echo 'CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y' >> .config

cat > target/linux/ramips/dts/mt7621_zte_e8820s.dts <<'E8820S_DTS_EOF'
// SPDX-License-Identifier: GPL-2.0-or-later OR MIT
#include "mt7621.dtsi"

#include <dt-bindings/gpio/gpio.h>
#include <dt-bindings/input/input.h>
#include <dt-bindings/leds/common.h>

/ {
	compatible = "zte,e8820s", "mediatek,mt7621-soc";
	model = "ZTE E8820S";

	aliases {
		led-boot = &led_power;
		led-failsafe = &led_power;
		led-running = &led_power;
		led-upgrade = &led_power;
		label-mac-device = &gmac0;
	};

	chosen {
		bootargs = "console=ttyS0,115200";
	};

	gpio-leds {
		compatible = "gpio-leds";

		led_power: led-power {
			function = LED_FUNCTION_POWER;
			color = <LED_COLOR_ID_WHITE>;
			gpios = <&gpio 16 GPIO_ACTIVE_LOW>;
		};

		led_sys: led-system {
			function = LED_FUNCTION_STATUS;
			color = <LED_COLOR_ID_WHITE>;
			gpios = <&gpio 3 GPIO_ACTIVE_LOW>;
		};
	};

	gpio-keys {
		compatible = "gpio-keys";

		button-reset {
			label = "reset";
			gpios = <&gpio 18 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_RESTART>;
		};

		button-wifi {
			label = "wifi";
			gpios = <&gpio 10 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_RFKILL>;
		};

		button-wps {
			label = "wps";
			gpios = <&gpio 8 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_WPS_BUTTON>;
		};
	};
};

&ethphy4 {
	/delete-property/ interrupts;
};

&gmac0 {
	nvmem-cells = <&macaddr_factory_e000 0>;
	nvmem-cell-names = "mac-address";
};

&gmac1 {
	status = "okay";
	label = "wan";
	phy-handle = <&ethphy4>;
	nvmem-cells = <&macaddr_factory_e000 1>;
	nvmem-cell-names = "mac-address";
};

&nand {
	status = "okay";

	partitions {
		compatible = "fixed-partitions";
		#address-cells = <1>;
		#size-cells = <1>;

		partition@0 {
			label = "u-boot";
			reg = <0x0 0x80000>;
			read-only;
		};

		partition@80000 {
			label = "u-boot-env";
			reg = <0x80000 0x80000>;
			read-only;
		};

		factory: partition@100000 {
			label = "factory";
			reg = <0x100000 0x40000>;
			read-only;

			nvmem-layout {
				compatible = "fixed-layout";
				#address-cells = <1>;
				#size-cells = <1>;

				eeprom_factory_0: eeprom@0 {
					reg = <0x0 0x400>;
				};

				eeprom_factory_8000: eeprom@8000 {
					reg = <0x8000 0x200>;
				};

				macaddr_factory_e000: macaddr@e000 {
					compatible = "mac-base";
					reg = <0xe000 0x6>;
					#nvmem-cell-cells = <1>;
				};
			};
		};

		partition@140000 {
			label = "kernel";
			reg = <0x140000 0x400000>;
		};

		partition@540000 {
			label = "ubi";
			reg = <0x540000 0x7a40000>;
		};
	};
};

&pcie {
	reset-gpios = <&gpio 19 GPIO_ACTIVE_LOW>,
		      <&gpio 4 GPIO_ACTIVE_LOW>;
	status = "okay";
};

&pcie0 {
	wifi@0,0 {
		compatible = "mediatek,mt76";
		reg = <0x0000 0 0 0 0>;
		nvmem-cells = <&eeprom_factory_0>, <&macaddr_factory_e000 0>;
		nvmem-cell-names = "eeprom", "mac-address";
		ieee80211-freq-limit = <2400000 2500000>;

		led {
			led-active-low;
		};
	};
};

&pcie1 {
	wifi@0,0 {
		compatible = "mediatek,mt76";
		reg = <0x0000 0 0 0 0>;
		nvmem-cells = <&eeprom_factory_8000>, <&macaddr_factory_e000 1>;
		nvmem-cell-names = "eeprom", "mac-address";
		ieee80211-freq-limit = <5000000 6000000>;

		led {
			led-active-low;
			led-sources = <2>;
		};
	};
};

&gsw {
	port@0 {
		compatible = "mediatek,mt753x-port";
		status = "okay";
		label = "lan1";
	};

	port@1 {
		compatible = "mediatek,mt753x-port";
		status = "okay";
		label = "lan2";
	};

	port@2 {
		compatible = "mediatek,mt753x-port";
		status = "okay";
		label = "lan3";
	};

	port@3 {
		compatible = "mediatek,mt753x-port";
		status = "okay";
		label = "lan4";
	};
};

&state_default {
	gpio {
		groups = "jtag", "uart2", "uart3", "wdt";
		function = "gpio";
	};
};
E8820S_DTS_EOF

if ! grep -q '^define Device/zte_e8820s' target/linux/ramips/image/mt7621.mk; then
    cat >> target/linux/ramips/image/mt7621.mk <<'E8820S_MK_EOF'

define Device/zte_e8820s
  $(Device/dsa-migration)
  $(Device/uimage-lzma-loader)
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL_SIZE := 4096k
  UBINIZE_OPTS := -E 5
  IMAGE_SIZE := 129280k
  IMAGES += factory.bin
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
  IMAGE/factory.bin := append-kernel | pad-to $$(KERNEL_SIZE) | append-ubi | \
	check-size
  DEVICE_VENDOR := ZTE
  DEVICE_MODEL := E8820S
  DEVICE_PACKAGES := kmod-mt7603 kmod-mt76x2 kmod-usb3 uboot-envtools
endef
TARGET_DEVICES += zte_e8820s
E8820S_MK_EOF
fi

# sysupgrade 使用 nand_do_upgrade（kernel + ubi 的 NAND 布局）
UPGRADE_SH="target/linux/ramips/mt7621/base-files/lib/upgrade/platform.sh"
if ! grep -q 'zte,e8820s)' "$UPGRADE_SH"; then
    sed -i '/^\tampedwireless,ally-00x19k|\\$/i\	zte,e8820s|' "$UPGRADE_SH"
fi
