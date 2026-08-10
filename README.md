# Baidunetdisk Nix Flake

百度网盘 Linux 客户端的 Nix flake 封装。

Version: **8.7.0**

## 构建方式

### 本地构建 (deb 文件在本地)

将 `baidunetdisk_8.7.0_amd64.deb` 放在仓库根目录，然后：

```bash
nix build .
```

### 从 URL 构建 (推荐用于 CI / GitHub Actions)

将 deb 上传到 GitHub Releases 或其他 HTTP 服务器，然后构建时传入 URL 和 hash：

```bash
DEB_URL="https://github.com/YOU/baidunetdisk-nix/releases/download/v8.7.0/baidunetdisk_8.7.0_amd64.deb"
DEB_HASH=$(nix hash file baidunetdisk_8.7.0_amd64.deb)

nix build . --override-input debUrl "$DEB_URL" --override-input debHash "$DEB_HASH"
```

### 运行

```bash
nix run .
# 或
nix run github:YOU/baidunetdisk-nix
```

## 集成到 NixOS / home-manager

在你的 `flake.nix` 中添加：

```nix
inputs.baidunetdisk.url = "github:YOU/baidunetdisk-nix";
```

然后在 home-manager 或 systemPackages 中引用：

```nix
inputs.baidunetdisk.packages.${system}.default
```

## 下载 deb 包

官方下载地址：
http://wppkg.baidupcs.com/issue/netdisk/Linuxguanjia/8.7.0/baidunetdisk_8.7.0_amd64.deb
