#!/bin/bash
# 快速新建 —— 卸载
rm -rf "$HOME/Applications/快速新建.app" \
       "$HOME/Library/Services/快速新建文件.workflow" \
       "$HOME/Library/Application Support/QuickNewFile"
/System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
echo "已卸载「快速新建」。"
