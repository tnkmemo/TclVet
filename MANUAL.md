# TclVet 利用ガイド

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


[English](MANUAL.en.md) · [対象コマンド](COMMANDS.md) · [変更履歴](CHANGELOG.md)

## 導入と更新

このリポジトリは説明と合成例を収録しています。実行には別途 OS 別キットを使います。展開前に配布元から入手した TclVet-1.0.0-SHA256SUMS.txt の該当行と照合します。

~~~powershell
Get-FileHash .\TclVet-1.0.0-windows-amd64.zip -Algorithm SHA256
~~~

~~~sh
sha256sum TclVet-1.0.0-linux-amd64.tar.gz
~~~

更新時は旧版と別の場所に展開し、実行ファイルの --tool-version で 1.0.0 を確認します。Windows は展開した windows 内で .\smoke.ps1 を実行できます。Linux は linux 内で sha256sum -c SHA256SUMS と ./tclvet --demo を実行します。旧版に戻す際は PATH と拡張のバージョン、手動設定した本体パスを一緒に戻します。

## 分割した制約を確認する

キットの展開先で実行します。Windows では ./tclvet を .\tclvet.exe に置き換えます。

~~~sh
./tclvet --project downstream/main.sdc --impact-clock PLL --json
./tclvet --project downstream/main.sdc --impact-clock PLL --html --time-unit ns > review.html
~~~

main.sdc は4ファイルを読み込みます。PLL、AUX、PIX の順で影響先を確認します。独立したファイルを一つずつ検査すると参照先の定義が見えない場合があります。W203 が出たら --explain W203 を読み、起点ファイル、読み込み順、クロック名を確認します。

## 自動検査と切り分け

~~~sh
./tclvet review/typo.sdc --json --ranges --fail-on error
./tclvet review/typo.sdc --json --ranges --fail-on warning
~~~

同じ W203 でも、上は終了コード0、下は1です。終了コード2は実行条件や読み込みの問題です。line は1始まり、range の行と文字位置は0始まり、文字位置は UTF-16 単位です。U104 は未完了を示します。診断が0件の正常完了とは区別します。

## エディタで表示されない場合

VS Code では信頼済みフォルダー、SDC 言語モード、OS に合う VSIX、古い tclvet.serverPath 設定の順に確認します。複数ファイルは単一フォルダーを開き、tclvet.projectEntry に downstream/main.sdc のような相対パスを指定します。Vim では :echo executable('tclvet') が 1 かを確認し、必要なら g:tclvet_server に絶対パスを設定して :TclVetStart を実行します。:TclVetHere は現在行、:TclVetList は一覧を表示します。

## 共有前の注意

HTML・JSON・SARIF にパスや信号名が含まれる場合があります。報告には架空の名前に置き換えた最小の例を使用します。動的検査は信頼済みの Tcl だけに限ります。
