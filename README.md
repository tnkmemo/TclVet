# TclVet — Tcl Linter with SDC Support

[![VS Code Marketplace](https://img.shields.io/badge/VS_Code_Marketplace-TclVet-007ACC)](https://marketplace.visualstudio.com/items?itemName=tnkmemo.tclvet)
[![Release 1.0.0](https://img.shields.io/badge/release-v1.0.0-166534)](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)
[![Windows x64 · Linux x86-64](https://img.shields.io/badge/Windows_x64-Linux_x86--64-2563eb)](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)
[![GitHub release asset downloads](https://img.shields.io/github/downloads/tnkmemo/TclVet/total?label=asset%20downloads)](https://github.com/tnkmemo/TclVet/releases)

TclVet は Tcl スクリプトを実行せずに、変数名の誤りや引数の過不足を見つける Linter です。半導体設計で使う SDC のクロック参照や制約の矛盾もチェックできます。

[English](README.en.md) · [利用ガイド](MANUAL.md) · [対応範囲](COMMANDS.md) · [ルール一覧](RULES.md) · [検証結果](TESTS.md) · [更新履歴](CHANGELOG.md)

## VS Code にインストール

[Marketplace で TclVet を開く](https://marketplace.visualstudio.com/items?itemName=tnkmemo.tclvet)か、VS Code で `Ctrl+P` を押し、次のコマンドを入力して Enter を押します。

```text
ext install tnkmemo.tclvet
```

Windows x64・Linux x64 の VS Code 1.85 以降に対応しています。解析エンジンは拡張機能に含まれています。信頼済みのフォルダーで [Tcl の修正候補を試す](#vs-code-で試す)ことができます。

## CLI・Vim・オフライン用のダウンロード

<a id="ダウンロード"></a>

個人・法人ともに業務を含め無償で利用できます。改変・再配布には条件があります。[TclVet の使用許諾条件](TERMS.md)をご確認ください。

[Windows x64 (.zip)](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-windows-amd64.zip) · [Linux / WSL x86-64 (.tar.gz)](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-linux-amd64.tar.gz) · [SHA-256](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-SHA256SUMS.txt) · [Release notes](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)

各アーカイブに CLI、VS Code 拡張、Vim プラグイン、サンプルを同梱しています。GitHub の「Source code」には実行ファイルが含まれません。

## 最初の1分

展開先の `windows` または `linux` フォルダーで実行します。静的検査はオフラインで動作し、Tcl や Go のインストールは不要です。

**Windows · PowerShell**

~~~powershell
.\tclvet.exe --demo
~~~

**Linux / WSL**

~~~sh
./tclvet --demo
~~~

デモでは Tcl の引数エラー P103 と SDC のクロック参照警告 W203 が修正後に消える様子を確認できます。手元のファイルは変更しません。

## Tcl のエラーを直す

[review/args.tcl](review/args.tcl) の2行目では、空白で区切られた `Hello` と `$name` を別々の引数として渡しています。

~~~tcl
proc greet {name} {
    set message Hello $name
    puts $message
}
greet Ada
~~~

~~~sh
./tclvet review/args.tcl --json
~~~

~~~json
[{"file":"args.tcl","line":2,"code":"P103","message":"expected set varName ?value?"}]
~~~

`set message "Hello $name"` と書くと値を1つにまとめられます。修正例の `./tclvet review/fixed.tcl --json` は `[]` を返します。PowerShell では `./tclvet` を `.\tclvet.exe` に置き換えてください。

## 自分の Tcl を調べる

| 目的 | コマンド例 |
|---|---|
| 単一ファイルの変数・引数・式を検査 | `./tclvet review/main.tcl` |
| 起点から固定パスの source を追跡 | `./tclvet --project review/main.tcl --json` |
| 未定義コマンドの警告 W302 を有効化 | `./tclvet --check-commands review/eda.tcl` |
| 独自コマンドの引数を設定に従って検査 | `./tclvet --config review/tclvet.json review/eda.tcl` |

単体検査では別ファイルを読み込みません。動的な名前や複雑な式には制限があります。[診断例と設定方法](COMMANDS.md)をご覧ください。

## VS Code で試す

Tcl ファイルに `lsort -integre {42 7 18 3}` と書くと、TclVet が U102 を表示します。`-integre` にカーソルを置き、`Ctrl+.` で `-integer` を選ぶと診断が消えます。

![OpenVSCode Server で TclVet が lsort のオプションを -integer に修正する候補を表示](docs/images/tcl-quick-fix.png)

*撮影環境は OpenVSCode Server と TclVet 1.0.0 です。*

Tcl ファイルを開いても診断が出ない場合は、コマンドパレットで「TclVet: 解析サーバーを再起動」を実行してください。

1. オフラインで導入する場合は「VSIX からインストール」でOSに合う VSIX を選びます。`tclvet.serverPath` が空なら同梱版を使います。
2. `review` のコピーを信頼済みフォルダーとして開き、`args.tcl` の2行目を上記のように直して P103 が消えることを確認します。
3. `tclvet.projectEntry` を `main.tcl` に設定し、`main.tcl` の `scale` で F12 を押すと `lib.tcl` の定義に移動します。

## SDC の例

~~~tcl
create_clock -period 10 SYS
set_clock_latency 0.2 SYS
set_input_delay -clock [get_clocks SXS] 2 [get_ports data]
~~~

上の例では、3行目が未定義の SXS を参照しているため W203 が出ます。分割した設計では、別ファイルに定義がないか確認してから修正してください。

~~~sh
./tclvet review/typo.sdc --hints
./tclvet review/fixed.sdc --json
~~~

`.sdc` を起点にすると SDC として検査します。`.tcl` を SDC の起点にするには `--sdc --project` を使います。実際のタイミング成立は設計ツールで確認してください。

## 詳細とサポート

- [Vim と VS Code の設定](MANUAL.md) · [CLI と CI の使い方](USAGE.md) · [不具合を報告](https://github.com/tnkmemo/TclVet/issues/new/choose)
- 本体のバージョンは `--tool-version` で確認します。`--version` は SDC の版を指定します。
- `--run` は外部の tclsh 8.6 でコードを実行します。信頼できる入力だけに使用してください。
- TclVet は[独自の使用許諾条件](TERMS.md)で提供しています。BSD-3-Clause 表記は [Go に関するもの](LICENSE.md)です。

提供者は [tnkmemo](https://tanakatarou.tech/) です。お問い合わせは tnkmemo11@gmail.com へ。報告には OS、バージョン、架空の再現例を添え、機密情報や実設計は含めないでください。
