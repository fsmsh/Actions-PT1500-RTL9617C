# Actions-OpenWrt-RTL9617C

用 GitHub Actions 编译 **友华 Youhua PT1500-H10 (2.5G)** 的 RTL9617C（Taurus）固件（Linux 6.18 / ImmortalWrt 主线）。

本仓库**固定只编译一款机型** `youhua_pt1500_h10_2p5g`，源码固定为
[`crysister/rtl9617c-immortalwrt`](https://github.com/crysister/rtl9617c-immortalwrt) 的 `master` 分支。
软件包只使用：

- 主线默认包（`include/target.mk` + `target/linux/taurus/Makefile` + 机型 `DEVICE_PACKAGES`）
- [`crysister/rtl9617c-packages`](https://github.com/crysister/rtl9617c-packages)（`main`）
- 主线 `feeds.conf.default` 已内置的 [`crysister/rtl9617c-toys`](https://github.com/crysister/rtl9617c-toys)（`main`，用于状态页温度挂件）

不引入任何第三方 feed 或第三方插件。

---

## 包含的软件包

### 1. 主线默认（由源码自动带入，config 不覆盖）

- 基础系统 14 个：`base-files`、`ca-bundle`、`dropbear`、`fstools`、`libc`、`libgcc`、`libustream-openssl`、`logd`、`mtd`、`netifd`、`uci`、`uclient-fetch`、`urandom-seed`、`urngd`
- 路由默认 8 个：`dnsmasq-full`、`firewall4`、`nftables`、`kmod-nft-offload`、`odhcp6c`、`odhcpd-ipv6only`、`ppp`、`ppp-mod-pppoe`
- 其他：`procd-ujail`、`ubi-utils`、`nand-utils`、`ucode-mod-uci`、`kmod-gpio-button-hotplug`、`fitblk`
- PT1500-H10 机型包：`omcproxy`、`rtl9617c-pon-control`、`rtl9617c-pe-offload`、`audio-support`、`kmod-rtl9617c-fxs`、`rtl9617c-fxs-tools`

### 2. RTL9617C 包源中为本机启用的包

- PON / PE / QoS-v2：`luci-app-rtl9617c-pon`（含中文包）、`luci-app-rtl9617c-pe`（含中文包）、`luci-app-rtl9617c-qos-v2`（含中文包，DPI 模块默认随包带入）
- 电话口：`luci-app-rtl9617c-fxs`（含中文包）、`rtl9617c-fxs-h248`、`kmod-rtl9617c-fxs`、`rtl9617c-fxs-tools`
- IPTV：`luci-app-rtl9617c-iptv-v2`（含中文包），自动依赖 `rtl9617c-iptv-m2u-joiner`、`rtl9617c-iptv-msd`、`rtp2httpd`、`msd_lite`、`udpxy`、`omcproxy`
- 状态页增强：`luci-app-rtl9617c-status-temp`（温度行，来自 `rtl9617c_toys` feed）
- LuCI 基础：`luci`、`uhttpd`、`uhttpd-mod-ubus`、`luci-mod-system`、`luci-theme-argon` 及 base / firewall / package-manager 中文语言包
- SFTP：`openssh-sftp-server`（主线 ImmortalWrt packages feed，配合默认 Dropbear 提供 SFTP 文件传输）

### 3. 明确不启用

- 第三方插件：`frpc`、`zerotier`、`homeproxy` / `sing-box`、`gecoosac`、`luci-app-upnp`、`luci-app-filebrowser`、`luci-app-squishybird`、IPK/APK 安装器
- 与 PT1500-H10 无关：`kmod-rtl9617c-wfo` / `rtl9617c-wfo-firmware`（无 Wi-Fi）、`openwrt-fttr` / `luci-app-fttr` / `kmod-tyfza1-cane-fpga`（无 FTTR）、`luci-app-rtl9617c-multiwan` / `rtl9617c-mwan-tcn`
- 旧版/互斥：`luci-app-rtl9617c-qos`（v1）、`rtl9617c-fxs-v90d`（复古 56k 拨号）

完整校验清单见 [.github/required-packages.txt](.github/required-packages.txt)。

---

## Workflows

| Workflow | 作用 |
|---|---|
| **Toolchain Builder** | 只编工具链并存缓存，固件构建会自动复用 |
| **RTL9617C OpenWrt Builder** | 编译 PT1500-H10 固件并发布 Release（tag 前缀 `rtl9617c-`） |
| **Update Checker** | 每 6 小时检查 `crysister/rtl9617c-immortalwrt@master` 新提交，只发提醒 |

### 平时编固件

1. 打开 Actions → **RTL9617C OpenWrt Builder** → **Run workflow**
2. 只有两个参数：
   - `upload_release`：`true` 发布到 Release，`false` 只上传 Actions Artifacts
   - `reuse_toolchain`：`true` 命中工具链缓存时跳过工具链编译；`false` 强制重编
3. 跑完后在 Releases 下载 `sysupgrade.itb` / `-recovery.itb`，或在本轮 Actions 页面底部下载 Artifacts。

### 单独编工具链

Actions → **Toolchain Builder** → **Run workflow**，只可选 `force_rebuild`（默认 `false`）。

---

## 目录说明

| 路径 | 作用 |
|---|---|
| `.github/workflows/openwrt-builder.yml` | 固件构建（固定 `taurus` / `youhua_pt1500_h10_2p5g`） |
| `.github/workflows/toolchain-builder.yml` | 工具链构建与缓存 |
| `.github/workflows/update-checker.yml` | 上游提交巡检 |
| `.github/actions/build-env/action.yml` | 宿主机编译环境（含 clang/lld/llvm、Rust musl target） |
| `.github/scripts/toolchain-fingerprint.sh` | 两个构建 workflow 共用的工具链指纹 |
| `.github/required-packages.txt` | defconfig 后的必选包与禁装包校验清单 |
| `configs/youhua_pt1500_h10_2p5g.config` | PT1500-H10 专用配置（本仓库唯一机型配置） |
| `diy-part1.sh` | 校验主线 feeds.conf.default 里存在 `rtl9617c` / `rtl9617c_toys` |
| `diy-part2.sh` | 默认时区 `Asia/Shanghai`，校验 `/www/iptv.m3u8` 随 `files/` 带入 |
| `files/www/iptv.m3u8` | 自定义 IPTV 直播列表（固件内 `/www/iptv.m3u8`） |

> 按机型拆分配置：每个机型使用 `configs/<profile>.config`。以后若要增加机型，
> 在 `configs/` 下新增同名配置，并同步修改两个构建 workflow 的 `PROFILE` 常量即可。

---

## 构建注意点

- **Rust**：`rtl9617c-pon-control` 需要 `cargo` 与 `aarch64-unknown-linux-musl` target；
- **clang / lld / llvm**：`rtl9617c-wfo` 虽然未启用，但 PE / PON 相关裸机固件与主机构建仍由 `build-env` 统一准备；
- **工具链缓存**：`toolchain-v3-<fingerprint>`，命中后跳过 tools 与工具链编译；
- **下载缓存**：`dl-<hash>`，仅对 `.config` 中生效行排序后取哈希，避免 feeds 增删导致缓存失效；
- **软件源版本**：主线 [`feeds.conf.default`](https://github.com/crysister/rtl9617c-immortalwrt/blob/master/feeds.conf.default) 当前让 `rtl9617c` 与 `rtl9617c_toys` 跟随 `main`，如果某次上游 `rtl9617c-packages` 更新导致构建失败，请先检查上游最近提交，必要时在 `diy-part1.sh` 或 `FEEDS_CONF` 中固定 feed 的 commit。

## License

[MIT](./LICENSE)
