#!/bin/bash
# ImmortalWrt 25.12 + ZTE E8820S 适配脚本
# 1. 用 SDK 公版分区 DTS 覆盖主线新分区 DTS（兼容现有 Breed「SDK 公版」，无需另刷 U-Boot）
# 2. 按 profile 按需启用已存在的插件包，不存在的包只告警不中断
# 3. 基础定制（管理地址、主机名、时区、空密码）

# === 覆盖 E8820S DTS：保持 ImmortalWrt 原生 &switch0 DSA 写法，仅分区为 SDK 公版 ===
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
		led-boot = &power_led;
		led-failsafe = &system_led;
		led-running = &system_led;
		led-upgrade = &system_led;
		label-mac-device = &gmac0;
	};

	chosen {
		bootargs = "console=ttyS0,115200";
	};

	gpio-leds {
		compatible = "gpio-leds";

		power_led: led-power {
			function = LED_FUNCTION_POWER;
			color = <LED_COLOR_ID_WHITE>;
			gpios = <&gpio 16 GPIO_ACTIVE_LOW>;
		};

		system_led: led-system {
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

	nvmem-cells = <&macaddr_factory_e000 0>;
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

&switch0 {
	ports {
		port@0 {
			status = "okay";
			label = "lan1";
		};

		port@1 {
			status = "okay";
			label = "lan2";
		};

		port@2 {
			status = "okay";
			label = "lan3";
		};

		port@3 {
			status = "okay";
			label = "lan4";
		};
	};
};

&state_default {
	gpio {
		groups = "jtag", "uart2", "uart3", "wdt";
		function = "gpio";
	};
};
E8820S_DTS_EOF

# 调整 Device/zte_e8820s：移除主线"分区已变更需新 U-Boot"兼容标记，修正 IMAGE_SIZE
MK="target/linux/ramips/image/mt7621.mk"
if grep -q 'DEVICE_COMPAT_MESSAGE.*fit the new U-Boot' "$MK"; then
  sed -i '/DEVICE_COMPAT_VERSION := 2.0/d; /DEVICE_COMPAT_MESSAGE.*fit the new U-Boot/d' "$MK"
  sed -i '/^define Device\/zte_e8820s$/,/^endef$/ s/IMAGE_SIZE := .*/IMAGE_SIZE := 126064k/' "$MK"
fi

# === 基础定制 ===
[ -f package/base-files/files/bin/config_generate ] && \
  sed -i 's/192.168.1.1/192.168.123.1/g' package/base-files/files/bin/config_generate
[ -f package/base-files/files/bin/config_generate ] && \
  sed -i "s/\.hostname='[^']*'/.hostname='E8820S'/" package/base-files/files/bin/config_generate
[ -f ./package/lean/default-settings/files/zzz-default-settings ] && \
  sed -i 's@.*CYXluq4wUazHjmCDBCqXF*@#&@g' ./package/lean/default-settings/files/zzz-default-settings

# === 按 profile 启用插件（仅启用 feeds 中实际存在的包） ===
ensure_pkg() {
  local p="$1"
  if find package/feeds -maxdepth 4 -path "*/$p/Makefile" 2>/dev/null | grep -q .; then
    grep -q "^CONFIG_PACKAGE_${p}=y$" .config || echo "CONFIG_PACKAGE_${p}=y" >> .config
  else
    echo "WARN: package not found, skipped: $p"
  fi
}

profile=$(grep -m1 '^# PLUGIN_PROFILE:' .config | awk '{print $3}')
case "$profile" in
  kaiyuan)
    for p in luci luci-zh-cn luci-compat luci-app-firewall luci-app-upnp luci-app-ttyd \
  luci-app-diskman luci-app-hd-idle luci-app-arpbind luci-app-wol \
  luci-app-wifischedule luci-app-watchcat curl wget-ssl ca-certificates zoneinfo-asia luci-app-passwall luci-app-openclash luci-app-adguardhome luci-app-airplay2 \
  luci-app-ddns luci-app-frpc luci-app-minidlna luci-app-mwan3 luci-app-netdata \
  luci-app-samba4 luci-app-transmission luci-app-zerotier luci-app-unblockneteasemusic \
  luci-app-ssr-plus luci-app-adbyby-plus luci-app-dnsfilter luci-app-filetransfer \
  luci-app-webadmin luci-app-wrtbwmon luci-theme-argon; do ensure_pkg "$p"; done ;;
  biyuan)
    for p in luci luci-zh-cn luci-compat luci-app-firewall luci-app-upnp luci-app-ttyd \
  luci-app-diskman luci-app-hd-idle luci-app-arpbind luci-app-wol \
  luci-app-wifischedule luci-app-watchcat curl wget-ssl ca-certificates zoneinfo-asia luci-app-passwall luci-app-openclash luci-app-adguardhome luci-app-airplay2 \
  luci-app-ddns luci-app-frpc luci-app-minidlna luci-app-mwan3 luci-app-netdata \
  luci-app-samba4 luci-app-transmission luci-app-zerotier luci-app-unblockneteasemusic \
  luci-app-ssr-plus luci-app-adbyby-plus luci-app-dnsfilter luci-app-filetransfer \
  luci-app-webadmin luci-app-wrtbwmon luci-theme-argon; do ensure_pkg "$p"; done ;;
  xiao)
    for p in luci luci-zh-cn luci-compat luci-app-firewall luci-app-upnp luci-app-ttyd \
  luci-app-diskman luci-app-hd-idle luci-app-arpbind luci-app-wol \
  luci-app-wifischedule luci-app-watchcat curl wget-ssl ca-certificates zoneinfo-asia luci-app-passwall luci-app-openclash luci-app-airplay2 luci-app-ddns \
  luci-app-frpc luci-app-transmission luci-app-zerotier luci-app-wrtbwmon; do ensure_pkg "$p"; done ;;
  *)
    for p in luci luci-zh-cn luci-compat luci-app-firewall luci-app-upnp luci-app-ttyd \
  luci-app-diskman luci-app-hd-idle luci-app-arpbind luci-app-wol \
  luci-app-wifischedule luci-app-watchcat curl wget-ssl ca-certificates zoneinfo-asia luci-app-passwall luci-app-dnsfilter luci-app-diskman luci-app-hd-idle; do ensure_pkg "$p"; done ;;
esac

# 强制目标设备，防止 defconfig 回退到默认板
sed -i 's/^CONFIG_TARGET_ramips_mt7621_DEVICE_.*=y$/CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y/' .config
grep -q '^CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y' .config || \
  echo 'CONFIG_TARGET_ramips_mt7621_DEVICE_zte_e8820s=y' >> .config
