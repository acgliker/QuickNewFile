#!/bin/bash
# 卸载访达右键扩展「新建文件」
APP="$HOME/Applications/快速新建右键.app"
pluginkit -e ignore -i local.quicknewfile.host.findersync 2>/dev/null
pluginkit -r "$APP/Contents/PlugIns/QuickNewFileExt.appex" 2>/dev/null
rm -rf "$APP"
echo "已卸载右键「新建文件」。"
