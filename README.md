# ImmortalWrt 每周自动编译（GitHub Actions）

公开仓库，仅存干净的构建输入（**不含任何订阅、节点、HomeProxy 凭证、证书私钥、密码、SSH key**）。

- `.config`：ImmortalWrt v25.12.2 分体配置（322 包，含 ucode-mod-nl80211/rtnl）
- `files/etc/uci-defaults/*`、`tools.conf`、`distfeeds.list`：旁路由默认设置与日志修复
- `feeds.conf`：ImmortalWrt + PassWall feeds 源
- `passwall-idempotent-start.patch`：HomeProxy start() 幂等补丁
- `scripts/build_smartdns.sh`：SmartDNS master all-in-one 编译脚本
- `.github/workflows/weekly-build.yml`：每周自动编译 + Release 发布

## 敏感信息与 Secrets
mkcert 证书/私钥不进仓库，通过 Actions Secrets 注入：
- `UHTTPD_CRT`：PEM 证书全文
- `UHTTPD_KEY`：PEM 私钥全文

订阅/节点/HomeProxy/配置备份全部只存本地 `D:\N5105\OpenWrt\恢复套件\baseline-config.tar.gz`。

## 定时
- 长期：北京时间周一 04:17（UTC 周日 20:17）
- 临时：北京时间周日 06:17（UTC 周六 22:17，首次验证后移除）
- 支持手动触发（workflow_dispatch）

## 产物
GitHub Release（保留最近 4 期）：`img.gz`（62MB）+ 7 个 apk（PassWall 2、SmartDNS 1、Vantage 4）+ manifest/config/version/sha256sums.txt。
本地使用：下载 `img.gz` 后用 `qemu-img convert -O vmdk -o subformat=monolithicFlat` 生成 vmdk；apk 放进 `D:\N5105\OpenWrt\恢复套件\staging\`，双击 `一键恢复测试机.bat` 自动同步恢复。
