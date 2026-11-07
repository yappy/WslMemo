# Termux

Android や ChromeOS がただの Linux になる。
いやどっちも元々カーネルが Linux の改造版なんだけど。

いわゆる root 化のようなものは不要。
その代わりパッケージのインストールだけはできる一般ユーザのような動きになる。

> Python、Node.js、Ruby、Git、Vim、OpenSSHなど、
> 通常のLinuxと同じ開発ツールや言語を簡単にインストール可能です。

~~本当にスマホでこれらをやるべきかは不明。~~

~~幼少からの英才教育とか…？~~

## pkg

bash がデフォルトだが、パッケージマネージャは `pkg` が推奨。
`apt` も存在はするが非推奨。
`pkg` は `apt` のラッパーになっているようだ(そうだっけ？)。

```sh
$ pkg help
Usage: pkg command [arguments]

A tool for managing apt packages.

Commands:

  autoclean            - Remove all outdated packages from apt cache.

  clean                - Remove all packages from apt cache.
                         Using 7.0K now.

  files <packages>     - Show all files installed by packages.

  install <packages>   - Install specified packages.

  list-all             - List all packages available in repositories.

  list-installed       - List installed packages.

  reinstall <packages> - Reinstall specified installed packages at the
                         latest version.

  search <query>       - Search package by query, for example by name or
                         description part.

  show <packages>      - Show basic metadata, such as dependencies.

  uninstall <packages> - Uninstall specified packages. Configuration files
                         will be left intact.

  upgrade              - Upgrade all installed packages to the latest
                         version.

  update               - Update apt databases from configured
                         repositories.
```

## 特有の差異

### ポート

well-known port (0-1023) は使えず、+8000 される。
例えば ssh (22) は 8022 になる。

### ディレクトリやパーミッション

ルート `/` 等はパーミッションにより見えない。
アプリのローカルストレージのようなパスにホームディレクトリがある。

```sh
$ pwd
/data/data/cin.termux/files/home
```

### 共有ストレージ

`termux-setup-storage` コマンドで Android システム側から共有ストレージアクセスが
要求される。許可すると各共有ディレクトリへのシンボリックリンクが含まれる
ディレクトリがホームに作られる。
~~コマンドを誤るとデータを破壊できてしまい危険なので
使わない方法を考えたほうが良いかも。~~

```sh
$ termux-setup-storage
# Approve permission
```

### その他固有コマンド

`termux-` で補完すると興味深いものがいろいろ出てくる。

```sh
termux-info
```

## SSH Server

```sh
pkg install openssh
```

おそらくサービスとして起動する必要はないので、
以下でとりあえず SSH サーバーを起動できる。

```sh
sshd
# to exit
pkill sshd
```

ユーザ名と IP アドレスは以下で取得する。

```sh
id
ifconfig
```

鍵の受け渡しも面倒なので、そのためにもとりあえずパスワード認証でログインするには
パスワードを設定する。

```sh
passwd
```

PC 等の整った環境から SSH 接続する。
前述のようにポートは 22 が使えず自動的に 8022 になっているので注意。

```sh
# on PC
ssh -p 8022 USER@IPADDR
```
