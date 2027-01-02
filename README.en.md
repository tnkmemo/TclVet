# TclVet — Tcl Linter with SDC Support

[![VS Code Marketplace](https://img.shields.io/badge/VS_Code_Marketplace-TclVet-007ACC)](https://marketplace.visualstudio.com/items?itemName=tnkmemo.tclvet)
[![Release 1.0.0](https://img.shields.io/badge/release-v1.0.0-166534)](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)
[![Windows x64 · Linux x86-64](https://img.shields.io/badge/Windows_x64-Linux_x86--64-2563eb)](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)
[![GitHub release asset downloads](https://img.shields.io/github/downloads/tnkmemo/TclVet/total?label=asset%20downloads)](https://github.com/tnkmemo/TclVet/releases)

TclVet checks Tcl scripts for misspelled variables, argument errors and simple expression errors without executing your code. It also checks SDC clock references and timing constraints.

[日本語](README.md) · [User guide](MANUAL.en.md) · [Coverage](COMMANDS.md) · [Diagnostic rules](RULES.md) · [Tests](TESTS.md) · [Changelog](CHANGELOG.md)

## Install in VS Code

[Open TclVet in the Marketplace](https://marketplace.visualstudio.com/items?itemName=tnkmemo.tclvet) or press `Ctrl+P` in VS Code, paste the following command and press Enter.

```text
ext install tnkmemo.tclvet
```

The extension includes the analyzer and supports VS Code 1.85 or later on Windows x64 and Linux x64. Open a trusted folder to start checking Tcl and SDC files.

## CLI, Vim and offline downloads

<a id="download"></a>

Individuals and companies can use TclVet free of charge, including at work. Review [TclVet's terms](TERMS.md) for restrictions on modification and redistribution.

[Windows x64 (.zip)](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-windows-amd64.zip) · [Linux / WSL x86-64 (.tar.gz)](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-linux-amd64.tar.gz) · [SHA-256](https://github.com/tnkmemo/TclVet/releases/download/v1.0.0/TclVet-1.0.0-SHA256SUMS.txt) · [Release notes](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0)

Each archive includes the CLI, VS Code extension, Vim plugin and examples. GitHub's source archives contain documentation and examples only.

## Quick start

Open the extracted `windows` or `linux` directory. Static checks run offline without a Tcl or Go installation.

**Windows · PowerShell**

~~~powershell
.\tclvet.exe --demo
~~~

**Linux / WSL**

~~~sh
./tclvet --demo
~~~

The demo shows how to fix a Tcl argument error (P103) and an SDC clock reference (W203). It leaves your files untouched. Demo explanations are in Japanese.

## Try Tcl first

Run `./tclvet review/args.tcl` on Linux or `.\tclvet.exe review/args.tcl` in PowerShell. Line 2 passes two values to `set` and triggers P103. Use `set message "Hello $name"` to pass a single value. Check `review/fixed.tcl` to see the corrected example.

Use `./tclvet --project review/main.tcl --json` to check a Tcl project. Literal top-level source paths are relative to the entry directory. In VS Code set tclvet.projectEntry to review/main.tcl. W301 flags unresolved variable reads, I301 identifies apparently unused assignments and P103 checks argument counts including simple user procedures with defaults and args. These checks are conservative around dynamic Tcl. Single-file checks do not follow source. An .sdc entry selects SDC analysis. Use --sdc --project to force SDC for a .tcl entry.

## VS Code

Try `lsort -integre {42 7 18 3}` in a Tcl file. Place the cursor on `-integre`, press `Ctrl+.` and select `-integer` to clear U102.

![TclVet suggests correcting the lsort option to -integer in OpenVSCode Server](docs/images/tcl-quick-fix.png)

*Captured in OpenVSCode Server with TclVet 1.0.0.*

If no diagnostics appear when you open a Tcl file, run `TclVet: 解析サーバーを再起動` (restart the analysis server) from the Command Palette.

Install the bundled VSIX. Open a trusted copy of the `review` folder and fix line 2 of `args.tcl` as shown above. P103 should disappear.

Open a copy of review as a folder and set tclvet.projectEntry to main.tcl. Try F12 on scale, then Shift+F12 on its definition. Ctrl+Space offers built-ins, procedures, configured commands, variables and selected options. Enable tclvet.useConfig to load the sample tclvet.json. Change scale to sclae and use Ctrl+. on W302 to review a correction. U102 also offers spelling fixes for selected Tcl options.

Leading option checks cover lsort, lsearch, regexp, regsub, switch and glob. Literal namespace eval blocks support basic procedure lookup. Dynamic namespace resolution and imports are outside this scope. Use --style or set rules.I302 to info to flag trailing spaces and tabs, including those in strings. No whitespace is removed automatically.

P110 flags missing operands, operators and mismatched parentheses in simple Tcl expressions and conditions. Try changing `expr {1 +}` to `expr {1 + 2}`. Expressions containing command substitutions or escapes may be skipped. TclVet infers some names from simple assignments and recognizes rename targets.

## SDC and CLI

- Run `./tclvet review/typo.sdc --json --ranges` to see the warning and its location. Exit 1 is expected. The corrected file review/fixed.sdc returns [] and exits 0. Invalid arguments return 2.
- Run `./tclvet --project downstream/main.sdc --impact-clock PLL --json` to follow project sources and inspect downstream clocks.
- For offline installation, use the matching VSIX in VS Code. Leave tclvet.serverPath empty to use the bundled executable. Open review/typo.sdc in a trusted folder and use Ctrl+. on SXS to review the suggested fix.

See [supported commands](COMMANDS.md) and [distribution terms](TERMS.md). Support is partial. Validate constraints and timing in your design tools. Only use --run on trusted input because it executes Tcl through external tclsh 8.6. Use synthetic data for bug reports.

Use --tool-version to display the program version. The --version option takes an SDC version. W207 checks matched path limits and clock latency or transition limits. It also compares explicit input limits on the same previously defined clock, edges and target. It excludes additive entries and output delay bounds. For a CI example see USAGE.md.

## Custom and EDA commands

Use `./tclvet --check-commands review/eda.tcl --json` to report three unresolved commands (W302). Run `./tclvet --config review/tclvet.json review/eda.tcl --json` to load the example registry and get an empty array. W302 is off by default. Set `rules.W302` to `warning` to enable it in a config file. Under `tcl_commands`, use an empty object to register a name, or specify min_args and max_args to check the number of words after the command (P103). These declarations do not execute any commands. For VS Code open a copy of review as a folder, set tclvet.projectEntry to eda.tcl and enable tclvet.useConfig. Dynamic command names and argument expansion are skipped. SDC checks are unchanged.

## Provider and contact

Official website　<https://tanakatarou.tech/>

TclVet is provided by tnkmemo. For licensing questions or bug reports, email tnkmemo11@gmail.com. Include the version, operating system and a minimal synthetic example when reporting a bug. Do not send design files or confidential information.

[Report a bug](https://github.com/tnkmemo/TclVet/issues/new/choose) · [CLI and CI](USAGE.md) · [Third-party notices](LICENSE.md)

The BSD-3-Clause notice covers Go. [TclVet's own terms](TERMS.md) apply to TclVet.
