# TclVet 1.0.0

[Download TclVet 1.0.0 for Windows or Linux](https://github.com/tnkmemo/TclVet/releases/tag/v1.0.0) · [Terms](TERMS.md)

[User guide](MANUAL.en.md) · [Changelog](CHANGELOG.md)

TclVet is an offline Tcl linter with SDC support. It checks Tcl delimiters and argument counts for common commands without executing your script. For SDC files it also checks clock references and conflicting timing constraints. Windows x64 and Linux x86-64. Static checks require no Python, Tcl or Go installation.

Use TclVet-1.0.0-windows-amd64.zip or TclVet-1.0.0-linux-amd64.tar.gz. The source archive contains documentation and examples only. Verify the matching entry in TclVet-1.0.0-SHA256SUMS.txt.

## Try Tcl first

Run `./tclvet review/args.tcl` on Linux or `.\tclvet.exe review/args.tcl` in PowerShell. Line 2 passes two values to `set` and triggers P103. Use `set message "Hello $name"` to pass a single value. Check `review/fixed.tcl` to see the corrected example.

Use `./tclvet --project review/main.tcl --json` to check a Tcl project. Literal top-level source paths are relative to the entry directory. In VS Code set tclvet.projectEntry to review/main.tcl. W301 flags unresolved variable reads, I301 identifies apparently unused assignments and P103 checks argument counts including simple user procedures with defaults and args. These checks are conservative around dynamic Tcl. Single-file checks do not follow source. An .sdc entry selects SDC analysis. Use --sdc --project to force SDC for a .tcl entry.

After extraction, run `.\tclvet.exe --demo` in PowerShell or `./tclvet --demo` on Linux. The demo starts with Tcl argument checking, then shows how the undefined SXS reference triggers W203 and how changing it to SYS clears the warning. No files are modified. Explanations are in Japanese.

- Run `./tclvet review/typo.sdc --json --ranges` to see the warning and its location. Exit 1 is expected. The corrected file review/fixed.sdc returns [] and exits 0. Invalid arguments return 2.
- Run `./tclvet --project downstream/main.sdc --impact-clock PLL --json` to follow project sources and inspect downstream clocks.
- Install the matching VSIX in VS Code. Leave tclvet.serverPath empty to use the bundled executable. Open review/typo.sdc in a trusted folder and use Ctrl+. on SXS to review the suggested fix.

See [supported commands](COMMANDS.md) and [distribution terms](TERMS.md). Support is partial. Validate constraints and timing in your design tools. Only use --run on trusted input because it executes Tcl through external tclsh 8.6. Use synthetic data for bug reports.

Use --tool-version to display the program version. The --version option takes an SDC version. W207 checks matched path limits and clock latency or transition limits. It also compares explicit input limits on the same previously defined clock, edges and target. It excludes additive entries and output delay bounds. For a CI example see USAGE.md.

## Provider and contact

Official website　<https://tanakatarou.tech/>

TclVet is provided by tnkmemo. For licensing questions or bug reports, email tnkmemo11@gmail.com. Include the version, operating system and a minimal synthetic example when reporting a bug. Do not send design files or confidential information.

## Custom and EDA commands

Use `./tclvet --check-commands review/eda.tcl --json` to report three unresolved commands (W302). Run `./tclvet --config review/tclvet.json review/eda.tcl --json` to load the example registry and get an empty array. W302 is off by default. Set `rules.W302` to `warning` to enable it in a config file. Under `tcl_commands`, use an empty object to register a name, or specify min_args and max_args to check the number of words after the command (P103). These declarations do not execute any commands. For VS Code open a copy of review as a folder, set tclvet.projectEntry to eda.tcl and enable tclvet.useConfig. Dynamic command names and argument expansion are skipped. SDC checks are unchanged.

## Tcl editing in VS Code

Open a copy of review as a folder and set tclvet.projectEntry to main.tcl. Try F12 on scale, then Shift+F12 on its definition. Ctrl+Space offers built-ins, procedures, configured commands, variables and selected options. Enable tclvet.useConfig to load the sample tclvet.json. Change scale to sclae and use Ctrl+. on W302 to review a correction. U102 also offers spelling fixes for selected Tcl options.

Leading option checks cover lsort, lsearch, regexp, regsub, switch and glob. Literal namespace eval blocks support basic procedure lookup. Dynamic namespace resolution and imports are outside this scope. Use --style or set rules.I302 to info to flag trailing spaces and tabs, including those in strings. No whitespace is removed automatically.

P110 flags missing operands, operators and mismatched parentheses in simple Tcl expressions and conditions. Try changing `expr {1 +}` to `expr {1 + 2}`. Expressions containing command substitutions or escapes may be skipped. TclVet infers some names from simple assignments and recognizes rename targets.
