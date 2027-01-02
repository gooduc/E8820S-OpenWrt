#!/bin/bash
# ImmortalWrt 25.12 + ZTE E8820S 插件源配置
# 官方 feeds (packages/luci/routing/telephony/video) 已内置 Passwall/OpenClash/AdGuardHome 等；
# 这里追加仍活跃的第三方 feeds 补齐 lean 专属插件，官方源在前优先，避免同名覆盖。
cat >> feeds.conf.default <<'FEEDS_EOF'
src-git kenzo https://github.com/kenzok8/openwrt-packages
src-git small https://github.com/kenzok8/small
src-git lienol https://github.com/Lienol/openwrt-package
src-git dnsfilter https://github.com/garypang13/luci-app-dnsfilter
FEEDS_EOF
cat feeds.conf.default
