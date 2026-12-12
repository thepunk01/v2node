# v2node

A v2board backend base on moddified xray-core.  
一个基于修改版xray内核的V2board节点服务端。

**注意：本项目需要搭配[修改版V2board](https://github.com/wyx2685/v2board)**

## 软件安装

### 一键安装

首次安装（以 root 用户执行）：

```bash
wget -N https://raw.githubusercontent.com/thepunk01/v2node/main/script/install.sh
bash install.sh
```

也可以使用原项目安装脚本地址：

```bash
wget -N https://raw.githubusercontent.com/wyx2685/v2node/master/script/install.sh
bash install.sh
```

## 一键更新

已安装并且管理命令可用时，使用以下命令更新到 GitHub Releases 最新版本：

```bash
v2node update
```

更新到指定版本：

```bash
v2node update 版本号
```

例如（请将版本号替换为实际存在的 Release tag）：

```bash
v2node update v1.2.3
```

如果只需要更新本机的管理脚本，而不更新 V2Node 核心：

```bash
v2node update_shell
```

更新后检查版本、服务状态和日志：

```bash
v2node version
systemctl status v2node --no-pager
v2node log
```

> **重要：更新前请先备份。** 当前安装脚本会替换 `/usr/local/v2node/` 下的程序文件；`/etc/v2node/config.json` 位于独立配置目录，正常更新流程会保留它，但更新脚本本身不提供自动二进制回滚，也不应视为事务式升级。请先确认有可用的服务器快照或带外控制台。

### 更新前备份（Debian / Ubuntu / systemd）

```bash
backup="/root/v2node-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
tar -czf "$backup/v2node-backup.tar.gz" \
  /usr/local/v2node \
  /etc/v2node \
  /etc/systemd/system/v2node.service \
  /usr/bin/v2node
echo "备份位置：$backup/v2node-backup.tar.gz"
```

### 手动回滚（Debian / Ubuntu / systemd）

仅在更新前已按上面步骤完成备份时使用。将下面的备份文件路径替换为实际路径：

```bash
systemctl stop v2node
tar -xzf /root/v2node-backup-YYYYMMDD-HHMMSS/v2node-backup.tar.gz -C /
systemctl daemon-reload
systemctl restart v2node
systemctl status v2node --no-pager
```

如果服务未能恢复，请查看：

```bash
journalctl -u v2node -n 100 --no-pager
```

Alpine/OpenRC 系统的服务管理命令不同，请勿直接照搬上面的 systemd 备份与回滚命令。

## 管理命令

```bash
v2node              # 打开管理菜单
v2node start        # 启动服务
v2node stop         # 停止服务
v2node restart      # 重启服务
v2node status       # 查看服务状态
v2node log          # 查看运行日志
v2node version      # 查看核心版本
v2node update       # 更新到最新 Release
v2node update x.x.x # 更新到指定 Release 版本
v2node update_shell # 更新管理脚本
```

## 构建

```bash
GOEXPERIMENT=jsonv2 go build -v -o build_assets/v2node -trimpath -ldflags "-X 'github.com/wyx2685/v2node/cmd.version=$version' -s -w -buildid="
```

## Stars 增长记录

[![Stargazers over time](https://starchart.cc/wyx2685/v2node.svg?variant=adaptive)](https://starchart.cc/wyx2685/v2node)
