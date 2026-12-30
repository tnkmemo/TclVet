# TclVet 1.0.0

初回公開版。TclVet は、Tcl スクリプトを実行せずに、区切り記号の閉じ忘れや基本コマンドの引数の誤りを見つける Linter です。半導体設計で使う SDC にも対応し、クロックの参照ミスや制約の矛盾を検査できます。

SDC の変更を設計ツールに渡す前に、端末、エディタ、CI で確認できるバージョンです。今回が初回公開です。

## 主な機能

- Tcl の基本コマンド82種類で静的に判断できる引数の数を確認します。単純な式や条件式の構文エラーは P110 で報告します。
- Tcl の変数参照、未使用の代入、proc の引数と source の追跡に対応。

- SDC は22コマンドに対応。未定義クロック、遅延の逆転、例外の重複などを検査します。
- 複数ファイルを source の起点から解析し、指定したクロックの影響先を JSON または HTML で確認できます。
- CI では --baseline と --new-only を使用できます。--track-lines は括弧や日本語を含むファイル名に対応します。
- Go 本体と同じ解析を VS Code 拡張 1.0.0と Vim 1.0.0 プラグインから利用できます。静的検査と LSP には Python や Tcl のインストールは不要です。

## 導入と更新

Windows x64 または Linux x86-64 向けの配布物を選び、チェックサムを照合して別フォルダーに展開してください。--tool-version は 1.0.0 を返します。旧版を使っていた場合、VS Code の tclvet.serverPath を空にすると拡張同梱版を使用できます。Vim の既定の実行名は tclvet です。CI の比較基準は同じバージョンで作成してください。

## 制限と報告

出力遅延の最小値・最大値の大小比較、ネットリスト上の対象の実在、タイミング成立は判定しません。[対応表](COMMANDS.md) と [検証記録](TESTS.md) を参照してください。報告には実設計を含まない簡潔な再現例をご用意ください。

## English

TclVet 1.0.0 is the first public release. The offline kits include the CLI, VS Code extension 1.0.0 and Vim plugin 1.0.0. Check the OS archive hash, extract to a new folder and run --demo. See [the guide](MANUAL.en.md) for setup and limitations.

Tcl の未定義コマンド検査は `--check-commands` で有効にできます。独自コマンドを登録する例は `review/tclvet.json` と `review/eda.tcl` を参照してください。

VS Code から Tcl の変数・proc の移動と補完、コマンド名やオプションの修正候補を利用できます。固定名の namespace eval と6コマンドのオプションに対応し、行末の空白は --style で確認できます。
