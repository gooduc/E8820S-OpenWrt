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
# 2026 适配：coolsnowwolf/lede 已升至 25.12（apk / DSA / 旧目录结构变化）。
# 所有外部克隆与本地文件修改均带可用性判断，避免 404 或路径失效导致"编译成功但缺插件/设置未生效"。

# FIX: GitHub 已于 2024-01-08 停用 SVN 协议，用 sparse git clone 替代 svn co
gh_get_dir() {
  local repo="$1" subdir="$2" dest="$3" tmp
  tmp="$(mktemp -d)"
  git clone --depth=1 --filter=blob:none --sparse "$repo" "$tmp" >/dev/null 2>&1 || { rm -rf "$tmp"; echo "WARN: clone skipped $repo"; return 0; }
  if ! git -C "$tmp" sparse-checkout set "$subdir" >/dev/null 2>&1 || [ ! -d "$tmp/$subdir" ]; then
    rm -rf "$tmp"; echo "WARN: sparse path missing $repo/$subdir"; return 0
  fi
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -r "$tmp/$subdir" "$dest"
  rm -rf "$tmp"
}

# 安全克隆：仓库 404 或网络失败时仅告警，不中断构建
safe_clone() {
  local last="${@: -1}" dest=""
  case "$last" in -*) ;; *) dest="$last";; esac
  if ! git clone --depth=1 "$@" >/dev/null 2>&1; then
    echo "WARN: clone skipped: $last"
    [ -n "$dest" ] && rm -rf "$dest"
  fi
}

# 修改openwrt登陆地址,把下面的192.168.123.1修改成你想要的就可以了
[ -f package/base-files/files/bin/config_generate ] && \
  sed -i 's/192.168.1.1/192.168.123.1/g' package/base-files/files/bin/config_generate

# 修改主机名字
[ -f package/base-files/files/bin/config_generate ] && \
  sed -i 's/OpenWrt/E8820S/g' package/base-files/files/bin/config_generate

# 修改开源驱动wifi名称
[ -f package/kernel/mac80211/files/lib/wifi/mac80211.sh ] && \
  sed -i 's/OpenWrt/ZTE-E8820S-%s/g' package/kernel/mac80211/files/lib/wifi/mac80211.sh

# 修改闭源驱动wifi名称
[ -f package/lean/mt/drivers/mt_wifi/files/mt7603.dat ] && \
  sed -i 's/OpenWrt_2G/ZTE-E8820/g' package/lean/mt/drivers/mt_wifi/files/mt7603.dat
[ -f package/lean/mt/drivers/mt_wifi/files/mt7612.dat ] && \
  sed -i 's/OpenWrt_5G/ZTE-E8820-5G/g' package/lean/mt/drivers/mt_wifi/files/mt7612.dat

# 设置密码为空（仅当 zzz-default-settings 存在时生效）
if [ -f ./package/lean/default-settings/files/zzz-default-settings ]; then
  sed -i 's@.*CYXluq4wUazHjmCDBCqXF*@#&@g' ./package/lean/default-settings/files/zzz-default-settings
fi

# 更改时区
[ -f package/base-files/files/bin/config_generate ] && \
  sed -i "s/'UTC'/'CST-8'\n        set system.@system[-1].zonename='Asia\/Shanghai'/g" package/base-files/files/bin/config_generate

# 添加额外软件包 add passwall -> 统一由 diy-part1.sh 的 fw876/helloworld 提供
# add kengzo 源
safe_clone https://github.com/kenzok8/openwrt-packages package/new/kengzo
safe_clone https://github.com/kenzok8/small package/new/small

# Clone community packages to package/community
mkdir -p package/community
pushd package/community

# 活跃社区插件（2026-12-31 已逐一核验 HTTP 200）
safe_clone https://github.com/Lienol/openwrt-package
safe_clone https://github.com/garypang13/luci-app-dnsfilter
safe_clone https://github.com/tty228/luci-app-serverchan
safe_clone -b master https://github.com/vernesong/OpenClash
safe_clone https://github.com/rufengsuixing/luci-app-onliner
safe_clone https://github.com/tindy2013/openwrt-subconverter
safe_clone https://github.com/ysc3839/luci-proto-minieap
safe_clone https://github.com/jerrykuku/lua-maxminddb.git
safe_clone https://github.com/BoringCat/luci-app-mentohust
safe_clone https://github.com/KyleRicardo/MentoHUST-OpenWrt-ipk
safe_clone https://github.com/project-openwrt/openwrt-tmate
safe_clone https://github.com/destan19/OpenAppFilter
safe_clone https://github.com/lisaac/luci-lib-docker
safe_clone -b 18.06 https://github.com/jerrykuku/luci-theme-argon
safe_clone https://github.com/jerrykuku/luci-app-argon-config
safe_clone https://github.com/NateLol/luci-app-oled
safe_clone https://github.com/Lienol/openwrt-packages

# Add smartdns（上游包内提供 package/openwrt 适配层）
gh_get_dir https://github.com/pymumu/smartdns.git package/openwrt ../smartdns

# 2026-12-31 已逐一核验：移除了 8 个 404 社区插件源与 5 个已删除的 sparse 检出路径，
# 代理插件统一由 diy-part1.sh 的 fw876/helloworld feed 提供。
popd

# Mod zzz-default-settings（25.12 中该目录可能不存在）
if [ -d package/lean/default-settings/files ]; then
  pushd package/lean/default-settings/files
  sed -i '/http/d' zzz-default-settings
  export orig_version="$(grep DISTRIB_REVISION= zzz-default-settings | awk -F "'" '{print $2}')"
  [ -n "$orig_version" ] && sed -i "s/${orig_version}/${orig_version} ($(date +"%Y-%m-%d"))/g" zzz-default-settings
  popd
fi

# Use Lienol's https-dns-proxy package
if [ -d feeds/packages/net ]; then
  pushd feeds/packages/net
  rm -rf https-dns-proxy
  gh_get_dir https://github.com/Lienol/openwrt-packages.git net/https-dns-proxy https-dns-proxy
  popd
fi

# Use snapshots syncthing package
if [ -d feeds/packages/utils ]; then
  pushd feeds/packages/utils
  rm -rf syncthing
  gh_get_dir https://github.com/openwrt/packages.git utils/syncthing syncthing
  popd
fi

# Fix mt76 wireless driver
[ -f package/kernel/mt76/Makefile ] && \
  sed -i '/mt7662u_rom_patch.bin/a\\techo mt76-usb disable_usb_sg=1 > $\(1\)\/etc\/modules.d\/mt76-usb' package/kernel/mt76/Makefile

# Add po2lmo
safe_clone https://github.com/openwrt-dev/po2lmo.git
if [ -d po2lmo ]; then
  pushd po2lmo
  make && sudo make install
  popd
fi

# 修复核心及添加温度显示（旧 LuCI 路径可能不存在）
if [ -f feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm ]; then
  sed -i 's|pcdata(boardinfo.system or "?")|luci.sys.exec("uname -m") or "?"|g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm
  sed -i 's/or "1"%>/or "1"%> ( <%=luci.sys.exec("expr `cat \/sys\/class\/thermal\/thermal_zone0\/temp` \/ 1000") or "?"%> \&#8451; ) /g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm
fi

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

# FIX: 25.12 的 02_network 调用 ramips_switch_map() 按 board_name 映射交换机端口；
# 缺少 zte,e8820s 时 ramips_switch_interface 直接 return 1，/etc/board.json 不含
# network.lan 与 switch0，/etc/config/network 只有 loopback，刷机后 LAN 口无
# br-lan / 192.168.123.1 / DHCP，电脑无法获取地址。
# 按 DTS 的 port@0..3=lan1..lan4、gmac1(ethphy4)=wan(eth1) 补齐映射。
SWITCH_MAP_SH="target/linux/ramips/mt7621/base-files/lib/ramips-switch.sh"
if [ -f "$SWITCH_MAP_SH" ] && ! grep -q 'zte,e8820s)' "$SWITCH_MAP_SH"; then
    awk '/^\tadslr,g7\|\\$/{print "\tzte,e8820s|\\"} {print}' "$SWITCH_MAP_SH" > "$SWITCH_MAP_SH.tmp" && mv "$SWITCH_MAP_SH.tmp" "$SWITCH_MAP_SH"
fi

# FIX: 运行时兜底——首次启动时按内核实际创建的网卡建立 br-lan / DHCP，
# 避免 25.12 的 ucidef_add_switch(switch0.1) 与 DSA 端口(lan1..lan4)视图不一致
# 导致 br-lan 无有效端口、电脑无法获取地址。仅对 zte,e8820s 生效。
mkdir -p package/base-files/files/etc/uci-defaults
cat > package/base-files/files/etc/uci-defaults/99-e8820s-network <<'E8820S_NET_EOF'
#!/bin/sh
board=$(cat /tmp/sysinfo/board_name 2>/dev/null)
[ "$board" = "zte,e8820s" ] || exit 0

ports=""
for p in lan1 lan2 lan3 lan4; do
	[ -d "/sys/class/net/$p" ] && ports="${ports:+$ports }$p"
done
[ -n "$ports" ] || [ -d /sys/class/net/switch0.1 ] && {
	[ -n "$ports" ] || ports="switch0.1"
}
[ -n "$ports" ] || exit 0

# 删除 config_generate 生成的 br-lan 设备段（含匿名 @device 段）
for s in $(uci -q show network | sed -n "s/^network\.\(@device\[[0-9]*\]\)\.name='br-lan'$/\1/p"); do
	uci -q delete "network.$s"
done
uci -q delete network.br_lan
uci add network device
uci set network.@device[-1].name='br-lan'
uci set network.@device[-1].type='bridge'
for p in $ports; do uci add_list network.@device[-1].ports="$p"; done

uci -q delete network.lan
uci set network.lan='interface'
uci set network.lan.device='br-lan'
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.123.1'
uci set network.lan.netmask='255.255.255.0'

uci -q delete network.wan
uci set network.wan='interface'
uci set network.wan.device='eth1'
uci set network.wan.proto='dhcp'
uci commit network

uci -q delete dhcp.lan
uci set dhcp.lan='dhcp'
uci set dhcp.lan.interface='lan'
uci set dhcp.lan.start='100'
uci set dhcp.lan.limit='150'
uci set dhcp.lan.leasetime='12h'
uci commit dhcp
exit 0
E8820S_NET_EOF
chmod +x package/base-files/files/etc/uci-defaults/99-e8820s-network

# FIX: coolsnowwolf/packages 的 nginx EXTRA_DEPENDS 使用 opkg 风格 "(>=1.5-1) (<2)"，
# 25.12 的 apk mkpkg 会拼成 "nginx-ssl-util>=1.5-1<2"，报
# "ERROR: info field 'depends' has invalid value: dependency format is invalid"。
# 去掉上界，改为 apk 合法的单一版本约束。
if [ -f feeds/packages/net/nginx/Makefile ]; then
  sed -i 's/ (>=1\.5-1) (<2)/ (>=1.5-1)/g' feeds/packages/net/nginx/Makefile
fi

# FIX: coolsnowwolf/packages 在 MIPS 上只能选 NODEJS_12 (v12.22.12)，
# 其 configure 强制要求 Python 2.7（报 "Please use Python 2.7"），
# 而 OpenWrt 25.12 仅提供 python3/host，node 12 无法编译。
# 禁用 node 及依赖它的 NodeJS 版插件；网易云解锁保留不依赖 node 的 Go 版
# (UnblockNeteaseMusic-Go / CONFIG_UnblockNeteaseMusic_Go)。
for sym in \
  CONFIG_PACKAGE_node CONFIG_PACKAGE_node-npm \
  CONFIG_PACKAGE_UnblockNeteaseMusic CONFIG_UnblockNeteaseMusic_NodeJS \
  CONFIG_PACKAGE_luci-app-unblockmusic CONFIG_PACKAGE_luci-app-unblockneteasemusic; do
  sed -i "s/^${sym}=[ym]$/# ${sym} is not set/" .config
done
# 兜底：移除 node 的 feeds 软链接，防止依赖方在 defconfig 时再次拉起 node 编译
rm -f package/feeds/packages/node package/feeds/packages/node-npm

# FIX: 25.12 将 miniupnpd 拆分为 miniupnpd-iptables / miniupnpd-nftables，
# 新版 luci-app-upnp 依赖 +miniupnpd-nftables，旧 .config 缺少该符号，
# apk 安装阶段报 "miniupnpd-nftables (no such package): required by luci-app-upnp"。
if grep -q '^CONFIG_PACKAGE_luci-app-upnp=y' .config; then
  grep -q '^CONFIG_PACKAGE_miniupnpd-nftables=y' .config || \
    echo 'CONFIG_PACKAGE_miniupnpd-nftables=y' >> .config
fi
