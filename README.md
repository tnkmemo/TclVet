# TclVet 1.0.0 — Tcl Linter with SDC Support

[TclVet 1.0.0 をダウンロード（Windows・Linux）](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0) · [不具合を報告](https://github.com/tnkmemo/TclVet/issues/new/choose)

[利用ガイド](MANUAL.md) · [Changelog](CHANGELOG.md)

TclVet は、Tcl スクリプトを実行せずに、区切り記号の閉じ忘れや基本コマンドの引数の誤りを見つける Linter です。半導体設計で使う SDC にも対応し、クロックの参照ミスや制約の矛盾を検査できます。

Windows x64 と Linux x86-64 で利用できます。静的検査はオフラインで動作し、Tcl や Go のインストールは不要です。

[English](README.en.md) · [無料版の範囲と利用条件](TERMS.md) · [検証結果](TESTS.md)

## Tcl の例

~~~tcl
proc greet {name} {
    set message Hello $name
    puts $message
}
greet Ada
~~~

2行目で P103 が出ます。Tcl では空白で引数が分かれるため、`set` は変数名の後に値を2つ受け取ります。`set message "Hello $name"` と書くと、値が1つになり警告が消えます。

~~~sh
./tclvet review/args.tcl --json --ranges
./tclvet review/fixed.tcl --json
~~~

Windows の PowerShell では `./tclvet` を `.\tclvet.exe` に置き換えてください。最初の例は終了コード1、修正後は空の配列と終了コード0になります。

## Tcl の式と引数を確認する

`expr {2 * (3 + )}` では、足す値が抜けているため P110 が出ます。`expr {2 * (3 + 1)}` に直すと消えます。`if`、`elseif`、`while`、`for` の条件式も対象です。値の計算や型の判定は行いません。コマンド置換やバックスラッシュを含む式などは検査を省くことがあります。

`string range abc 1` には終端の位置が必要です。`string range abc 1 end` と書くと P103 が消えます。`string`、`dict`、`array`、`file`、`info` の一部のサブコマンドで引数の数を確認します。

`set cmd say` の後に `proc $cmd {} {puts ok}` と書いた場合は、`say` を定義済みとして扱います。`rename say welcome` 後の `welcome` も認識します。動的な名前は単純な代入を手がかりに推定します。分岐や再定義によって実行時の名前と異なる場合があります。

## 検査対象の選び方

- 単独の `.tcl` は Tcl として検査します。未知のコマンドはユーザー定義や拡張コマンドの可能性があるため、名前だけでエラーにしません。
- `.tcl` の起点を指定すると、トップレベルの `source lib.tcl` のような固定の相対パスを起点ファイルのディレクトリ基準で追跡します。例は `./tclvet --project review/main.tcl --json` です。VS Code では `tclvet.projectEntry` に `review/main.tcl` を指定します。
- `.sdc` を起点にすると、読み込まれた Tcl ファイルも SDC の解析対象になります。以前のように `.tcl` を SDC の起点として扱う場合は CLI で `--sdc --project` を使います。
- 単体検査では別ファイルを読み込みません。`--run` は外部の Tcl で実行する別機能です。信頼できる入力だけに使ってください。

## VS Code で Tcl を編集する

1. 同梱の `review` をコピーし、そのフォルダーを VS Code で開きます。設定の `tclvet.projectEntry` に `main.tcl` を指定します。
2. main.tcl の `scale` にカーソルを置き、F12 で lib.tcl の proc 定義に移動します。Shift+F12 で呼び出し元を検索できます。変数名でも同じ操作が使えます。
3. `scale` を入力する途中や `$input` の直後で Ctrl+Space を押すと、候補を確認できます。標準コマンド、検出した proc、設定に登録した独自コマンド、変数が対象です。
4. `tclvet.useConfig` を有効にし、同梱の tclvet.json を読み込みます。`scale` を `sclae` に変更してみてください。W302 の箇所で Ctrl+. を押し、候補から `scale` を選びます。

### オプションの確認

`lsort -integre {10 2}` は U102 になります。Ctrl+. で `-integer` を選ぶか、`lsort -int` の位置で補完候補を確認します。`lsort`、`lsearch`、`regexp`、`regsub`、`switch`、`glob` の先頭オプションを対象に、不明・曖昧な綴りや一部の値の欠落を検査します。すべての値や組み合わせを検証するものではありません。

### 名前空間と行末の空白

固定名と波括弧で書かれた `namespace eval calc {proc twice {x} {expr {$x * 2}}}` の場合、`calc::twice` の定義と引数を照合します。動的な名前空間、import、別名や複雑な変数の解決には制限があります。

行末のスペースとタブは `./tclvet --style review/main.tcl` または設定の `"rules": {"I302": "info"}` で確認できます。既定では無効です。文字列中も対象となるため、修正は自動で行いません。

## 独自コマンドと EDA ツールのコマンド

`--check-commands` を指定すると、Tcl の標準コマンド、検査範囲の proc、登録したコマンドのどれにも該当しない呼び出しを W302 として警告します。外部パッケージや設計ツールが実行時に追加するコマンドを考慮し、初期設定はオフです。

~~~sh
./tclvet --check-commands review/eda.tcl --json
./tclvet --config review/tclvet.json review/eda.tcl --json
~~~

1行目は未登録の3件を警告し、終了コードは1です。2行目は下記の設定を使用するため、結果は空配列、終了コードは0です。Windows では `./tclvet` を `.\tclvet.exe` に置き換えます。

~~~json
{
  "rules": {"W302": "warning"},
  "tcl_commands": {
    "read_verilog": {"min_args": 1},
    "team::check_top": {"min_args": 1, "max_args": 1},
    "report_timing": {}
  }
}
~~~

`report_timing` は名前だけ、`read_verilog` は1引数以上、`team::check_top` はちょうど1引数の例です。コマンド名を除く単語数が範囲外なら P103 になります。オプションとその値は別々に数えます。これらは登録方法の例で、特定の製品の仕様を保証するものではありません。

VS Code では `review` のコピーを単一フォルダーとして開き、`tclvet.projectEntry` を `eda.tcl` に設定し、`tclvet.useConfig` を有効にします。`read_verilog` を `read_verlog` に変更すると、その箇所だけに W302 が表示されます。

## 変数と手続きの診断

| コード | 例 | 確認すること |
|---|---|---|
| W301 警告 | `puts $mesage` | 見える範囲で定義を確認できない変数です。綴りや代入順を確認します。 |
| I301 情報 | `set scratch 1` | 参照が見つからない代入です。標準設定でこれだけなら終了コードは0です。 |
| P103 エラー | `scale 10 2 3` | 同梱例の `scale` は必須の値と省略可能な倍率の最大2引数です。 |

`review/main.tcl` では `lib.tcl` 内の変数と proc を使います。正常時は空配列です。コピーした main.tcl で `$inputValue` を `$inputVale` に変えると W301 を確認できます。

## SDC の例

~~~tcl
create_clock -period 10 SYS
set_clock_latency 0.2 SYS
set_input_delay -clock [get_clocks SXS] 2 [get_ports data]
~~~

上の例では、3行目が未定義の SXS を参照しているため W203 が出ます。分割した設計では、別ファイルに定義がないか確認してから修正してください。

## 入手するファイル

| 環境 | ファイル名 |
|---|---|
| Windows x64 | TclVet-1.0.0-windows-amd64.zip |
| Linux x86-64・WSL x86-64 | TclVet-1.0.0-linux-amd64.tar.gz |
| 両キットの照合用 | TclVet-1.0.0-SHA256SUMS.txt |

各キットには CLI、OS 別の VSIX 1.0.0、Vim プラグイン 1.0.0、Tcl と SDC のサンプル を収録しています。GitHub のソース一式には実行ファイルが含まれません。

## 最初の1分
 
本体のバージョン確認には --tool-version を使います。--version 2.1 は検査する SDC の版を指定するオプションです。

展開した windows または linux フォルダーを開き、次のどちらかを実行します。ファイルを用意する必要はありません。

~~~powershell
.\tclvet.exe --demo
~~~

~~~sh
./tclvet --demo
~~~

デモでは Tcl の引数と SDC のクロック参照を順に検査します。修正後の診断は0件です。手元のファイルは変更しません。

## 自分のファイルを調べる

以下は Linux の例です。Windows の PowerShell では ./tclvet を .\tclvet.exe に読み替えてください。

~~~sh
./tclvet review/typo.sdc --hints
./tclvet --explain W203
./tclvet review/fixed.sdc --json
./tclvet --project downstream/main.sdc --impact-clock PLL --json
~~~

1つ目は意図的な警告で終了コード1を返します。2つ目は定義の確認方法を表示します。3つ目は空の配列、4つ目は PLL から AUX、PIX への影響を確認できます。自分の設計で複数のファイルを source している場合は、起点を --project に渡します。ファイル単体の検査では別ファイルのクロック定義を見落とすことがあります。

通常の終了コードは0、指定した重大度以上の診断があれば1、引数やファイルのエラーは2です。--list-rules で全41コードを確認できます。

## VS Code

同梱の OS 別 VSIX を「VSIX からインストール」で選びます。信頼済みフォルダーで review/typo.sdc を開き、3行目の SXS で Ctrl+. を押します。意図した名前を確認して「SXS → SYS」を選ぶと警告が消えます。元のサンプルを残すには保存せず閉じます。

tclvet.serverPath が空なら同梱版を使います。以前のパスが残っていればその本体が優先されるため、同梱版に切り替える際は設定をクリアします。Vim とプロジェクト設定は [詳細手順](USAGE.md) を参照してください。

## 制限と報告

SDC の22コマンドの一覧は [対応範囲](COMMANDS.md) にあります。未対応の Tcl やベンダー固有の記法があります。診断0件でも、実際のネットリストに対する対象の存在やタイミング成立は設計ツールで確認してください。--run は外部の tclsh 8.6 で Tcl を実行するため、信頼できる入力に限ります。

報告にはバージョン、OS、実行手順、期待結果と実際の診断を記載してください。実設計や社内パスを含まない合成例を使ってください。

## 最小値と最大値の検査範囲

W207 は同じ経路の set_min_delay と set_max_delay、同じ条件で指定した set_clock_latency と set_clock_transition の各 -min / -max を比較します。set_input_delay では定義済みの同一クロック・エッジ・対象で明示した -min と -max も比較します。-add_delay 付きの行と set_output_delay の大小比較は対象外です。詳細手順の「差分検査」で CI 向けの実行例を確認できます。

## 提供者とお問い合わせ

公式サイト　<https://tanakatarou.tech/>

TclVet の提供者は tnkmemo です。利用条件や不具合については tnkmemo11@gmail.com までご連絡ください。実際の設計データや機密情報は送らず、不具合の報告にはバージョン、OS、再現用の小さな架空の例を添えてください。
