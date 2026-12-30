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
