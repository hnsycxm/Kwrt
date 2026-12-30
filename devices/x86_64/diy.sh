#!/bin/bash

SHELL_FOLDER=$(dirname $(readlink -f "$0"))

#bash $SHELL_FOLDER/../common/kernel_6.6.sh

git_clone_path master https://github.com/coolsnowwolf/lede target/linux/x86/files target/linux/x86/patches-6.12

wget -N https://raw.githubusercontent.com/coolsnowwolf/lede/master/target/linux/x86/base-files/etc/board.d/02_network -P target/linux/x86/base-files/etc/board.d/

sed -i 's/256/1024/g' target/linux/x86/image/Makefile
# 按 packages.txt 应用定制软件包与排除项
PACKAGES_FILE="$SHELL_FOLDER/packages.txt"
if [ -f "$PACKAGES_FILE" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%%#*}"
        for token in $line; do
            case "$token" in
                -*)
                    echo "# CONFIG_PACKAGE_${token#-} is not set" >> .config
                    ;;
                *)
                    echo "CONFIG_PACKAGE_${token}=y" >> .config
                    ;;
            esac
        done
    done < "$PACKAGES_FILE"
fi

# 首次开机初始化：旁路由网络、关闭 IPv6/DHCP、默认 Argon 主题
mkdir -p package/base-files/files/etc/uci-defaults
cat > package/base-files/files/etc/uci-defaults/99-x86_64-custom <<'EOF'
#!/bin/sh
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.1.252'
uci set network.lan.netmask='255.255.255.0'
uci set network.lan.gateway='192.168.1.253'
uci set network.lan.dns='192.168.1.253'
uci set network.lan.delegate='0'
uci -q delete network.lan.ip6assign
uci -q delete network.lan.ip6addr
uci -q delete network.lan.ip6gw
uci set dhcp.lan.ignore='1'
uci set dhcp.lan.dhcpv4='disabled'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='disabled'
uci -q delete dhcp.lan.ra_slaac
uci -q delete dhcp.lan.ra_flags
uci set firewall.@defaults[0].forward='ACCEPT'
uci set luci.main.mediaurlbase='/luci-static/argon'
uci commit network
uci commit dhcp
uci commit firewall
uci commit luci
exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-x86_64-custom
