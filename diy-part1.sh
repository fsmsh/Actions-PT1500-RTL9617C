#!/bin/bash
#
# 基于 P3TERX/Actions-OpenWrt 模板改造
# File name: diy-part1.sh
# Description: RTL9617C PT1500-H10 DIY script part 1（在 feeds update 之前运行，cwd = openwrt 根目录）
#
# 主线 crysister/rtl9617c-immortalwrt 的 feeds.conf.default 已内置：
#   rtl9617c      -> crysister/rtl9617c-packages (main)
#   rtl9617c_toys -> crysister/rtl9617c-toys (main)
#
# 本仓库只使用主线默认包 + 这两个软件源，不再拉取任何第三方 feed。
#

set -euo pipefail

echo "=========================================="
echo "校验 RTL9617C feeds (diy-part1.sh - PT1500-H10)"
echo "=========================================="

for feed in rtl9617c rtl9617c_toys; do
  if ! grep -qE "^[[:space:]]*src-(git|link)[[:space:]]+${feed}[[:space:]]" feeds.conf.default; then
    echo "::error::feeds.conf.default 缺少 ${feed} feed（主线源码可能已变更）"
    cat feeds.conf.default
    exit 1
  fi
done

echo "✅ 主线 feeds.conf.default 已包含 rtl9617c 与 rtl9617c_toys"
echo "=========================================="
echo "diy-part1.sh 完成"
echo "=========================================="
