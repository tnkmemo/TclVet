# TclVet 1.0.0 ｜ 使い方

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


静的検査と LSP に Python、Tcl、Go のインストールは不要。同梱の合成 SDC で動作を確認できる。

## Linux x86-64

展開した linux ディレクトリ内で実行する。

~~~sh
sha256sum -c SHA256SUMS
./tclvet --tool-version
./tclvet --project downstream/main.sdc --impact-clock PLL --json
./tclvet --project downstream/main.sdc --impact-clock PLL --html --time-unit ns > review.html
./tclvet negative.sdc --json --ranges
~~~

## Windows x64

ZIP を展開し windows フォルダーで PowerShell を開く。smoke.ps1 はチェックサムと以下の動作を検査する。スクリプトの実行が制限されている場合は個別のコマンドで確認する。

~~~powershell
.\tclvet.exe --tool-version
.\tclvet.exe --project downstream/main.sdc --impact-clock PLL --json
.\tclvet.exe negative.sdc --json --ranges
~~~

影響クロックは PLL、AUX、PIX の順。negative.sdc は意図的な負荷値エラーで、P206、開始位置は行 0・文字 9、終了コードは 1。通常の終了コードは 0、閾値以上の診断は 1、引数やファイルの問題は 2。

## 編集支援

- VS Code 1.85 以降の新規プロファイルに「VSIX からインストール」で同梱拡張を入れる。以前の試作版と同一 ID。tclvet.serverPath が空なら同梱版を使う。別の本体を指定する場合のみ絶対パスを設定する。信頼済みフォルダーで negative.sdc を開き、負号を削除して診断が消えることを確認する。
- Vim 8.2 / 9.1 では同梱 plugin/tclvet.vim を Vim のパッケージディレクトリの plugin 配下に置く。PATH に tclvet があれば自動で使う。手動指定する場合は vimrc に let g:tclvet_server = '/absolute/path/to/tclvet' を設定する。Windows は実際の exe パスを指定する。:TclVetList で診断を確認できる。
- 複数ファイルの検査は CLI の --project または VS Code の tclvet.projectEntry で指定する。設定を明示的に有効にする場合だけ tclvet.useConfig を使う。
- 動的検査は信頼できる入力に限り --run を明示して行う。外部の tclsh 8.6 が必要。エディタは動的検査を呼び出さない。診断やレポートに実設計の情報が含まれ得るため、共有範囲に注意する。

## 連続編集の確認

VS Code では negative.sdc の負荷値を -1 から 1 に直すと P206 が消える。短い間隔で編集すると、途中の版の診断を省くことがある。別の文書を開き、元のファイルに戻っても現在の内容に一致するか確認できる。LSP の変更通知は全文同期に対応。部分更新に対して U104 が表示された場合は文書を開き直し、全文同期の設定を確認する。

## 修正候補を試す

1. VS Code で review/typo.sdc を開く。3行目で SXS が未定義という W203 が出る。
2. [get_clocks SXS] の左端にカーソルを置き、ホバーで理由を確認する。Ctrl+. で「SXS → SYS」を選ぶ。
3. クロック名だけが変わり、警告が消える。修正後の見本は review/fixed.sdc。Linux では ./tclvet review/fixed.sdc --json、Windows では .\tclvet.exe review/fixed.sdc --json で空の配列を確認できる。

候補は名前の近さで選ぶ。実際に意図したクロックかを確認してから適用する。

## 差分検査 / CI

展開した Linux キットで、まず変更前の診断を保存する。終了コード1は診断あり、2は実行エラー。ファイル名とルートを変えず、変更後も --track-lines を指定する。CI ではレビュー済みの基準を別途保管し、変更ごとに上書きしない。

~~~sh
./tclvet --project downstream/main.sdc --json --track-lines > base.json || { rc=$?; [ "$rc" = 1 ] || exit "$rc"; }
# Edit the SDC here. Keep base.json unchanged.
./tclvet --project downstream/main.sdc --json --track-lines --baseline base.json --new-only
~~~

コメント挿入による行番号の変化だけなら既存の診断として除外する。比較元の値が変わると同じ行の警告でも新規扱いになる。U104、U106、U107、U108 は検査未完了や読み込みの問題を示すため、既存でも除外しない。基準側と検査側で本体、設定、起点、オプションを揃える。rc.1 の括弧付きファイルの基準は、変更前の内容から rc.2 で作り直す。

Use the same entry point, version, settings and --track-lines on both runs. Store a reviewed baseline. Exit 1 means findings, exit 2 indicates an invocation or input error. Protected diagnostics remain visible. Regenerate rc.1 baselines with rc.2 from the original revision when filenames contain parentheses.
