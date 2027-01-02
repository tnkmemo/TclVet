# 対応範囲 / Supported commands

[全41診断のルール一覧 / All 41 diagnostic rules](RULES.md)

## Tcl

P101 は波括弧・二重引用符・コマンド置換の区切り、P103 は次の基本コマンドで静的に判断できる引数の個数を検査します。

`unset lassign linsert lreplace lset lsort concat list format string open close gets read eof flush tell seek pwd cd exit source info file set incr puts proc foreach lmap if while for catch expr llength lindex lrange lappend append split join rename break continue error lrepeat lreverse lsearch regexp regsub glob after pid time throw array dict package namespace interp encoding chan binary zlib clock fconfigure fcopy fblocked fileevent scan eval subst uplevel upvar vwait update apply yield coroutine load unload`

proc、if、while、for、foreach、lmap、catch の波括弧で囲んだスクリプトや、コマンド置換の内部も検査します。引数展開を含むコマンドの個数判定、動的に組み立てたスクリプト、コマンドの再定義、式の意味、配列添字の複雑な置換には対応していません。Tcl 処理系の完全な構文検証ではありません。

- `.tcl` の起点を指定すると、トップレベルの `source lib.tcl` のような固定の相対パスを起点ファイルのディレクトリ基準で追跡します。例は `./tclvet --project review/main.tcl --json` です。VS Code では `tclvet.projectEntry` に `review/main.tcl` を指定します。
- `.sdc` を起点にすると、読み込まれた Tcl ファイルも SDC の解析対象になります。以前のように `.tcl` を SDC の起点として扱う場合は CLI で `--sdc --project` を使います。
- 単体検査では別ファイルを読み込みません。`--run` は外部の Tcl で実行する別機能です。信頼できる入力だけに使ってください。

## Tcl の式と引数を確認する

`expr {2 * (3 + )}` では、足す値が抜けているため P110 が出ます。`expr {2 * (3 + 1)}` に直すと消えます。`if`、`elseif`、`while`、`for` の条件式も対象です。値の計算や型の判定は行いません。コマンド置換やバックスラッシュを含む式などは検査を省くことがあります。

`string range abc 1` には終端の位置が必要です。`string range abc 1 end` と書くと P103 が消えます。`string`、`dict`、`array`、`file`、`info` の一部のサブコマンドで引数の数を確認します。

`set cmd say` の後に `proc $cmd {} {puts ok}` と書いた場合は、`say` を定義済みとして扱います。`rename say welcome` 後の `welcome` も認識します。動的な名前は単純な代入を手がかりに推定します。分岐や再定義によって実行時の名前と異なる場合があります。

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

### 登録の制限

- 静的 Tcl 検査だけに適用します。SDC および --run の検査内容は変更しません。設定ファイルは CLI の --config で明示します。
- 名前は英字か _ で始め、続けて英数字、_、- を使用できます。名前空間の区切りは :: です。登録時は先頭の :: を除き、最長256文字です。Tcl 標準名は登録できません。同名の proc 定義がある場合は proc を優先します。
- min_args と max_args は0〜2047の整数です。省略した側には追加の制限を課しません。登録した引数検査は W302 がオフでも有効です。--check-commands は off を warning に切り替えます。指定済みの info や error は維持します。
- 動的なコマンド名、引数展開は対象外です。namespace import やパッケージを自動解決しません。W302 は定義が見つからないことを示し、実行時のエラーを断定しません。

### 検査の限界

単純な英数字とアンダースコアの変数名・proc 名を対象とし、proc の仮引数、単純な既定値、末尾の args を扱います。proc 呼び出しは定義の順序にかかわらず照合し、再定義や引数展開がある場合は個数を断定しません。I301 は単純な set に対する名前単位の検査で、先頭が _ の変数は除外します。分岐やループの実行可否、配列、名前空間、動的な変数名は完全には追跡しません。eval や upvar などを含む場合、推測による誤警告を抑えるため一部の検査を省きます。source は起点のディレクトリを作業ディレクトリと仮定します。動的パスや制御構造内の source は追跡対象外です。サブコマンドやオプションの全組み合わせは検証しません。

## SDC


静的検査の対象です。記載したオプションにも引数の種類や組み合わせに制限があります。位置引数は表に含みません。

| Command | 値付き / Options | フラグ / Flags |
|---|---|---|
| create_clock | -name -period -waveform | — |
| create_generated_clock | -name -source -master_clock -divide_by -multiply_by | -invert |
| set_case_analysis | — | — |
| set_clock_groups | -name -group | -asynchronous -logically_exclusive -physically_exclusive |
| set_clock_latency | — | -source -early -late -rise -fall -min -max |
| set_clock_transition | — | -rise -fall -min -max |
| set_clock_uncertainty | — | -setup -hold |
| set_disable_timing | -from -to | — |
| set_drive | — | -rise -fall -min -max |
| set_driving_cell | -lib_cell -library -pin -from_pin -input_transition_rise -input_transition_fall | -rise -fall -min -max -no_design_rule -dont_scale |
| set_false_path | -from -rise_from -fall_from -through -rise_through -fall_through -to -rise_to -fall_to | -setup -hold -rise -fall |
| set_input_delay | -clock | -min -max -rise -fall -add_delay -clock_fall |
| set_input_transition | -clock | -rise -fall -min -max -clock_fall |
| set_load | — | -min -max -pin_load -wire_load -subtract_pin_load |
| set_max_capacitance | — | — |
| set_max_delay | -from -rise_from -fall_from -through -rise_through -fall_through -to -rise_to -fall_to | -rise -fall -datapath_only |
| set_max_fanout | — | — |
| set_max_transition | — | -rise -fall -clock_path -data_path |
| set_min_delay | -from -rise_from -fall_from -through -rise_through -fall_through -to -rise_to -fall_to | -rise -fall |
| set_multicycle_path | -from -rise_from -fall_from -through -rise_through -fall_through -to -rise_to -fall_to | -setup -hold -start -end -rise -fall |
| set_output_delay | -clock | -min -max -rise -fall -add_delay -clock_fall |
| set_propagated_clock | — | — |

## 1.0.0 初回公開の対象

1.0.0 では上表の22コマンドと、コマンド別に数えた125オプションを初回公開の対象とする。Tcl と SDC を合わせて41種類の診断を提供する。各オプションを含む正常例を少なくとも1回実行し、未対応オプションを各コマンドで1回検査した。全組み合わせ、各社の仕様への完全な準拠、実際のネットリスト上の信号の存在は検証していない。

## 入出力遅延と DDR

set_input_delay と set_output_delay では -clock_fall を使える。TclVet では -clock の指定が必要。-clock_fall は基準クロックの立下り、-fall はデータの立下りを表す。次の例は基準エッジが異なるため、2行の値を比較しない。

~~~tcl
create_clock -name RX -period 8 [get_ports rx_clk]
set_input_delay -clock RX -max 1.2 [get_ports data]
set_input_delay -clock RX -clock_fall -min 1.6 [get_ports data] -add_delay
~~~

## W207 の再現例

次の3行を別ファイルに保存して検査すると、3行目に W207 が出る。最小値 1.6 が最大値 1.2 を超えるため、仕様と単位を確認する。最小値を 0.4 に直すと警告が消える。

~~~tcl
create_clock -name RX -period 8 [get_ports rx_clk]
set_input_delay -clock RX -max 1.2 [get_ports data]
set_input_delay -clock [get_clocks RX] -min 1.6 [get_ports data]
~~~

- 入力遅延の比較は通常の2段階検査で実施する。後の指定を読む時点で基準クロックの定義が1件あり、明示した -min と -max の他の条件が一致する場合に限る。数値が等しい場合や負値だけを理由に警告しない。
- -clock RX と -clock [get_clocks RX] は同一視する。同じ取得コマンドの対象名リストは順序を無視する。部分的な重なり、別の取得方法、エッジ省略時の展開、クロック省略時の推定は扱わない。
- -add_delay の行は比較に参加しない。追加された遅延の合成や、複数のモード・コーナーを考慮した有効値の算出は行わない。
- 出力の -max と -min はセットアップとホールドの条件を表す場合がある。単純な大小比較を行わず、出力の負値も許容する。
- 未対応指定の例は create_generated_clock の -edges、set_input_delay の -reference_pin、set_clock_uncertainty の -from と -to。ベンダー固有構文や任意の Tcl 展開を含む場合は実際の設計ツールで確認する。

## Scope in English

The first release targets the 22 commands above. The 125 command-option pairs each have a positive example, not exhaustive combination coverage. Both I/O delays accept -clock_fall with -clock. W207 compares explicit input bounds on one previously defined clock with matching targets and edges. Equal bounds are accepted. Additive entries and output delay comparisons are excluded. The two standalone examples above demonstrate a DDR case with no warning and an inverted input pair with W207.
