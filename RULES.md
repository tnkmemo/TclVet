# TclVet 1.0.0 — ルール一覧 / Diagnostic rules

[対応コマンド / Supported commands](COMMANDS.md) · [利用方法 / Usage](USAGE.md) · [README (日本語)](README.md) · [README (English)](README.en.md)

TclVet v1.0.0 の全41診断コードを掲載します。重要度は初期設定の値です。
This reference covers all 41 diagnostic codes in TclVet v1.0.0, with their default severities.

## CLI で確認 / Inspect rules using the CLI

Linux / WSL:

```sh
./tclvet --list-rules
./tclvet --list-rules --json --hints
./tclvet --explain W203
```

Windows (PowerShell):

```powershell
.\tclvet.exe --list-rules
.\tclvet.exe --list-rules --json --hints
.\tclvet.exe --explain W203
```

`--list-rules` はコード、重要度、ヒントを表示します。JSON にはコード、重要度、保護の有無が含まれ、`--hints` でヒントを追加できます。`--config` を併用すると設定適用後の重要度を確認できます。
The listing includes codes, severities and hints. JSON includes code, severity and protection status; add `--hints` for hints. Use `--config` to inspect effective severities.

## 重要度 / Severity

| 値 / Value | 件数 / Count | 意味 / Meaning |
| --- | ---: | --- |
| `error` | 24 | エラー・未対応・検査未完了 / Error, unsupported input or incomplete analysis |
| `warning` | 13 | 確認が必要 / Review needed |
| `info` | 2 | 参考情報 / Information |
| `off` | 2 | 既定では無効 / Disabled by default |

通常の終了コードは 0、`--fail-on` の閾値以上の診断がある場合は 1、実行条件や入力の問題は 2 です。既定の閾値は `warning` です。
Exit codes: 0 = no findings at or above the threshold, 1 = findings at or above the threshold, 2 = invocation/input error. Default threshold: `warning`.

## 診断一覧 / Diagnostic reference

Tcl は静的 Tcl 検査、SDC は SDC モード（通常の2段階検査）を表します。各例は独立した説明用の断片で、目的のコード以外が出ることもあります。セミコロンはコマンド区切りです。指摘への対応は設計意図を確認してから行ってください。
Tcl means static Tcl analysis; SDC means SDC analysis (normal two-phase checks). Examples are independent illustrative fragments; additional diagnostics may appear. Semicolons separate commands. Confirm design intent before applying changes.

### 構文・引数・オプション / Syntax, arguments and options

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| P101 | `error` | Tcl / SDC | 波括弧、引用符、コマンド置換の区切りの不整合。<br>Unbalanced or malformed delimiters. | `puts {hello` | `puts {hello}` のように区切りを閉じる。<br>Close the delimiter. |
| P102 | `error` | Tcl / SDC | 値が必要なオプションの値がない、または SDC の重複不可オプションが重複。<br>Missing option value or repeated non-repeatable SDC option. | `create_clock -period` | `create_clock -period 10 CLK` のように値を指定。重複は取り除く。<br>Supply the value and remove duplicates. |
| P103 | `error` | Tcl / SDC | 静的に判定可能な引数の不足・過剰、必須オプションの不足、関連オプションの不足。<br>Wrong argument count or missing required/dependent option. | `set message Hello Ada` | `set message "Hello Ada"` のように1つの値にまとめる。<br>Pass a single value. |
| P104 | `error` | SDC | 排他的なオプションが同時指定されている。<br>Mutually exclusive options. | `set_load -pin_load -wire_load 1 data` | 意図した負荷種別だけを指定する。<br>Choose one load type. |
| P105 | `error` | SDC | 数値の形式が不正、または整数が必要な箇所に非整数を指定。<br>Invalid numeric format or noninteger ratio/multiplier. | `set_load 2pF data` | 使用する単位を確認して `set_load 2 data` などの数値にする。<br>Use a number in the intended unit. |
| P106 | `error` | SDC | SDC 版の形式が不正、要求版と不一致、または要求版の宣言が不足。<br>Malformed, mismatched or missing required SDC version declaration. | `set sdc_version v2.1` | 例：`set sdc_version 2.1`。要求版は `--version` または設定に合わせる。<br>Declare the required major.minor version. |
| P107 | `error` | SDC | 波形のエッジ時刻が空、奇数個、または数値ではない。<br>Empty, unpaired or nonnumeric waveform edges. | `create_clock -period 10 -waveform {0 5 8} CLK` | 例：`-waveform {0 5}`。立上り・立下りを対にする。<br>Provide numeric edge pairs. |
| P108 | `error` | SDC | クロックグループの対象が空。<br>Empty clock group. | `set_clock_groups -asynchronous -group {}` | 空になった原因を確認し、意図したクロックを指定する。<br>Specify the intended nonempty clock group. |
| P109 | `error` | SDC | `set_case_analysis` の状態値が対応範囲外。<br>Unsupported case-analysis state. | `set_case_analysis X mode` | 仕様に合わせて `0`、`1`、`rise`、`fall`、`rising`、`falling` を使用。<br>Use one of the supported states. |
| P110 | `error` | Tcl | 式のオペランド・演算子・丸括弧・三項演算子などの構文不備。<br>Malformed expression syntax. | `expr {2 * (3 + )}` | 例：`expr {2 * (3 + 1)}`。<br>Supply the missing operand. |

### SDC 数値・クロック整合性 / SDC values and clock consistency

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| P201 | `error` | SDC | クロック周期または分周・逓倍率がゼロ以下。<br>Nonpositive clock period or ratio. | `create_clock -period 0 CLK` | 仕様で定めた正の周期（例：`-period 10`）を設定。<br>Use the intended positive period or ratio. |
| P202 | `error` | SDC | 生成クロックの親クロック参照が循環している。<br>Cycle in master-clock references. | `create_generated_clock -name DIV -source clk -master_clock DIV -divide_by 2 div` | 元クロックを先に定義し、`-master_clock` にその名前を指定する。<br>Define and reference the actual parent clock. |
| P203 | `error` | SDC | `set_clock_transition` の遷移時間が負。<br>Negative clock transition. | `set_clock_transition -1 CLK` | クロックを定義し、仕様に合う非負の遷移時間を指定する。<br>Use a valid nonnegative transition on a defined clock. |
| P204 | `error` | SDC | 波形のエッジ時刻が厳密な昇順になっていない。<br>Waveform edges are not strictly increasing. | `create_clock -period 10 -waveform {5 2} CLK` | 仕様を確認し、例として `-waveform {2 5}` のように昇順にする。<br>Use increasing edge times. |
| P205 | `error` | SDC | 波形の先頭と末尾のエッジの時間差が周期以上。<br>Waveform span is at least one period. | `create_clock -period 10 -waveform {0 10} CLK` | 例：`-waveform {0 5}`。時間差を周期未満にする。<br>Keep the span shorter than the period. |
| P206 | `error` | SDC | 非負値を要求する電気条件に負の値を指定。<br>Negative value for an electrical condition requiring a nonnegative value. | `set_load -1 data` | 負荷、ドライブ、遷移などの符号と単位を確認し、非負値を指定。<br>Check sign and units; use a nonnegative value. |

### 未対応・検査未完了 / Unsupported or incomplete analysis

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| U101 | `error` | SDC | 対応範囲に存在しないコマンド。<br>Unsupported command in SDC mode. | `creat_clock -period 10 CLK` | 綴りを確認する。例：`create_clock -period 10 CLK`。未対応の正当な構文は設計ツールで確認。<br>Check spelling and supported coverage. |
| U102 | `error` | Tcl / SDC | 不明・未対応のオプション、または Tcl の曖昧な短縮オプション。<br>Unknown, unsupported or ambiguous option. | `lsort -integre {10 2}` | `lsort -integer {10 2}` に直す。<br>Use the supported spelling. |
| U103 | `error` | Tcl / SDC | 式、変数展開、対象名、動的な読み込み等を解析できない。<br>Unsupported expression, object or expansion; unresolved dynamic source. | `set path lib.tcl; source $path`（Tcl project） | 固定パスが意図なら `source lib.tcl`。対象・式や変数の定義も確認。<br>Use a literal source path where appropriate, or check the expression. |
| U104 | `error` (protected) | Tcl / SDC | 入力サイズ、引数数、入れ子、読み込み数等の上限に達した、または検査が未完了。<br>Analysis incomplete or a processing limit reached. | 静的検査に 8 MiB 超の起点ファイルを指定。<br>Static entry file larger than 8 MiB. | 診断メッセージで上限・原因を特定し、入力や処理を分割する。<br>Identify the limit and split or simplify the input. |
| U105 | `error` | SDC | 経路例外・制約に対応する対象指定がない。<br>Path constraint has no supported selector. | `set_false_path` | 対象の設計意図を確認し、`-from`、`-through`、`-to` 等を指定。<br>Scope the path to the intended endpoints. |
| U106 | `error` (protected) | Tcl / SDC | 許可ルート外、非対応拡張子、安全に開けない source パス等。<br>Source path outside the permitted root or otherwise disallowed. | `source ../outside.tcl`（project root が起点ディレクトリの場合） | 許可ルートと実際のファイル配置を確認し、ルート内の対応ファイルを相対パスで参照。<br>Use an allowed relative path within the project root. |
| U107 | `error` (protected) | Tcl / SDC | `source` の読み込み関係が循環。<br>Cyclic source chain. | `main.tcl` に `source main.tcl`（Tcl project） | 自分自身や読み込み中の祖先への参照を解消する。<br>Break the recursive source chain. |
| U108 | `error` (protected) | Tcl / SDC | 参照先が見つからない、または UTF-8 として読み込めない。<br>Missing source file or invalid UTF-8. | `source missing.tcl`（Tcl project、ファイルなし） | ファイルの存在・パス・文字コードを確認。<br>Check the file, path and encoding. |

### SDC 制約・クロック参照 / SDC constraints and clock references

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| W201 | `warning` | SDC | 同じ名前でクロックが再定義された。<br>Clock name redefined. | `create_clock -period 10 CLK; create_clock -period 8 CLK` | 周期・対象・親クロック等を確認し、不要な定義を削除するか、意図した別名にする。<br>Review the definitions; remove unintended duplicates or use distinct names. |
| W202 | `warning` | SDC | 同じ制約が再度指定された（比較対象となる場合）。<br>Repeated constraint within the comparison scope. | `set_load 1 data; set_load 1 data` | 不要な再指定や重複した source を取り除く。<br>Remove unintended repetition. |
| W203 | `warning` | SDC | 検査範囲内に参照するクロックの定義が見つからない（無効な定義が原因の場合は重複診断を抑えることがある）。<br>Referenced clock definition not found in the analyzed scope; redundant findings for invalid definitions may be suppressed. | `create_clock -period 10 SYS; set_clock_latency 1 SXS` | 例えば `SXS` を `SYS` に修正。別ファイルに定義がある場合は project の起点も確認。<br>Check the name and analyzed project. |
| W204 | `warning` | SDC | クロックを定義される前に参照。<br>Reference before clock definition. | `set_clock_latency 1 CLK; create_clock -period 10 CLK` | クロックの定義を参照より前に移す。<br>Move the definition before the reference. |
| W205 | `warning` | SDC | マルチサイクル倍率が負、または `-hold` のない指定でゼロ。<br>Negative multiplier or zero without -hold. | `set_multicycle_path 0 -setup -to data` | 実際の捕捉エッジに合わせて倍率を見直す。<br>Choose the intended setup/hold multiplier. |
| W206 | `warning` | SDC | 同じクロックが複数のグループに所属。<br>Clock appears in multiple groups. | `create_clock -period 10 A; set_clock_groups -asynchronous -group A -group A` | 各グループのクロックを確認し、意図しない重複を解消。<br>Review and remove unintended group overlap. |
| W207 | `warning` | SDC | 比較可能な条件で最小値が最大値を超える。<br>Minimum exceeds maximum under comparable conditions. | `set_max_delay 2 -to data; set_min_delay 3 -to data` | 単位、経路、クロック条件を照合し、意図した大小関係に修正。<br>Check units and matching path/clock conditions. |
| W208 | `warning` | SDC | 比較可能な経路でマルチサイクルと false path が重なる。<br>Multicycle and false-path constraints overlap. | `set_multicycle_path 2 -setup -to data; set_false_path -to data` | 対象経路を解析から除外するか、マルチサイクルで解析するかを確認。<br>Choose the intended treatment or adjust selectors. |
| W209 | `warning` | SDC | 比較可能な経路で最大・最小遅延指定と false path が重なる。<br>Delay constraint and false path overlap. | `set_max_delay 4 -to data; set_false_path -to data` | 遅延チェックを行う経路か、除外する経路かを確認。<br>Review which constraint should apply. |
| W210 | `warning` | SDC | 別々のクロックグループ間に明示的なクロック間経路制約がある。<br>Path constraint crosses separate clock groups. | `create_clock -period 10 A; create_clock -period 8 B; set_clock_groups -asynchronous -group A -group B; set_max_delay 3 -from [get_clocks A] -to [get_clocks B]` | グループ関係、経路の解析要否、設計ツールでの例外優先順位を確認。<br>Review group relationship and constraint precedence. |
| W211 | `warning` | SDC | 一致する経路・エッジ条件で setup と hold の倍率が setup − 1 の関係になっていない。<br>Hold multiplier differs from setup minus one for matching conditions. | `set_multicycle_path 3 -setup -to data; set_multicycle_path 1 -hold -to data` | 同一周期の典型例では hold が 2 かを検討。実際の捕捉エッジに従う。<br>Review the capture edges; do not blindly apply the heuristic. |
| W212 | `warning` | SDC | 比較可能な同一制約条件で値が変更された。<br>Constraint value changed for matching conditions. | `set_load 1 data; set_load 2 data` | 上書きの意図、対象・条件指定の漏れを確認。<br>Review whether the override is intentional. |

### Tcl 変数・コマンド / Tcl variables and commands

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| W301 | `warning` | Tcl | 参照変数の定義が見える範囲で確認できない。<br>Variable definition not found in the analyzed scope. | `set name Ada; puts $nme` | `puts $name` に修正。別ファイルや実行時に定義される変数にも注意。<br>Correct the name or check the definition scope. |
| W302 | `off` | Tcl | 定義・標準・登録済みのいずれにも該当しない静的コマンド呼び出し。<br>Unresolved command name; opt-in. | `puuts hello`（`--check-commands`） | `puts hello` に修正。正当な独自・EDA コマンドは `tcl_commands` に登録。<br>Correct the name or register an external command. |

### 参考情報・スタイル / Information and style

| Code | Severity | 対象 / Mode | 検出条件 / Trigger | 指摘例 / Example | 対応例 / Resolution |
| --- | --- | --- | --- | --- | --- |
| I201 | `info` | SDC | 検査範囲に明示的なクロック参照が見つからない。<br>No explicit clock reference in the analyzed scope. | `create_clock -period 10 CLK` | 暗黙の利用や他ファイルの参照を確認する。未使用と断定しない。<br>Check implicit and external uses before removing it. |
| I301 | `info` | Tcl | 単純な代入に対し、参照が確認できない。<br>Assignment with no detected read. | `set scratch 1` | 不要な代入なら取り除く。使用予定や動的参照があれば意図を確認。<br>Remove only if genuinely unused. |
| I302 | `off` | Tcl | 行末にスペースまたはタブがある。<br>Trailing whitespace; opt-in. | `puts hello␠`（`--style`、␠ は空白1文字） | 意味が変わらないことを確認して行末空白を削除。<br>Remove if doing so preserves semantics. |

## オプトインと設定 / Opt-in and configuration

- W302 は `--check-commands` で有効になります（既定は off → warning）。外部パッケージや EDA コマンドは `tcl_commands` に登録できます。 / Enable W302 with `--check-commands`; register external commands in `tcl_commands`.
- I302 は `--style` で有効になります（既定は off → info）。 / Enable I302 with `--style`.
- いずれも静的 Tcl 検査用です。 / Both switches are for static Tcl analysis.

設定ファイル `tclvet.json` の例 / Example configuration:

```json
{
  "rules": {
    "W302": "warning",
    "I302": "info"
  },
  "tcl_commands": {
    "my_report": {}
  }
}
```

```sh
./tclvet --config tclvet.json --list-rules --json --hints
./tclvet --config tclvet.json script.tcl
```

VS Code では信頼済みのワークスペースで `tclvet.useConfig` を有効にします。変更可能なルールには `error`、`warning`、`info`、`off` を指定できます。
In VS Code, enable `tclvet.useConfig` in a trusted workspace. Configurable rules accept `error`, `warning`, `info` or `off`.

**保護された4コード / Protected diagnostics:** U104, U106, U107, U108. 重要度変更・無効化・waiver による抑制はできません。差分検査でも既存診断として除外されません。 / These cannot be reclassified, disabled or waived, and are not excluded as baseline findings. An incomplete check must not be treated as a clean result.

## 検査の限界 / Limitations

- 単体検査では別ファイルを追跡しません。U106〜U108 の読み込み例は `./tclvet --project main.tcl` または SDC の起点で確認してください。 / Single-file checks do not follow source; use project mode for source examples.
- W207 は明示された同条件のクロック latency/transition の min/max、同一の適切な経路条件での min/max delay、または条件が一致する入力遅延を比較します。入力遅延は一意に定義済みの基準クロック、明示 min/max、同じ対象・エッジ条件が必要です。出力遅延を単純比較せず、`-add_delay` は比較対象外です。 / W207 compares matching explicit clock latency/transition bounds, eligible min/max path delays, and explicit input-delay bounds with one previously defined clock and matching targets/edges. No simple output-delay comparison or additive-delay comparison.
- W208〜W212 は静的に照合できる対象と条件を比較します。任意の集合展開、部分的な重なり、全組み合わせ、モード・コーナー、実ネットリストの意味までは判断しません。 / These checks compare statically recognizable selectors/conditions, not arbitrary collections, partial overlaps, all combinations, modes/corners or netlist semantics.
- Tcl の動的コード、名前解決、式の意味、ベンダー固有 SDC 構文の完全な検証は行いません。必要に応じて実行環境や設計ツールで確認してください。 / Dynamic Tcl, name resolution, expression semantics and vendor-specific SDC are not fully verified. Confirm actual behavior with the relevant tools.
- `--run` は外部 Tcl を利用する別機能で、信頼できる入力に限ります。ここで説明した静的 Tcl 専用のルールとは検査範囲が異なります。 / `--run` uses external Tcl for trusted input only and differs from static Tcl analysis.
