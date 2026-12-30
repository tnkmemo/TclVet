# TclVet user guide

## Try Tcl first

Run `./tclvet review/args.tcl` on Linux or `.\tclvet.exe review/args.tcl` in PowerShell. Line 2 passes two values to `set` and triggers P103. Use `set message "Hello $name"` to pass a single value. Check `review/fixed.tcl` to see the corrected example.

Use `./tclvet --project review/main.tcl --json` to check a Tcl project. Literal top-level source paths are relative to the entry directory. In VS Code set tclvet.projectEntry to review/main.tcl. W301 flags unresolved variable reads, I301 identifies apparently unused assignments and P103 checks argument counts including simple user procedures with defaults and args. These checks are conservative around dynamic Tcl. Single-file checks do not follow source. An .sdc entry selects SDC analysis. Use --sdc --project to force SDC for a .tcl entry.


[Japanese](MANUAL.md) · [Commands](COMMANDS.md) · [Changes](CHANGELOG.md)

The repository contains documentation and synthetic examples. Use a separate OS kit for the executable. Compare the SHA-256 of the archive with the matching entry in the supplied checksum file. Extract into a fresh folder. Run the version check and demo before changing PATH. Keep the previous kit and matching VSIX for rollback.

From the extracted linux folder run the following. On Windows use .\tclvet.exe from the windows folder.

~~~sh
./tclvet --tool-version
./tclvet --demo
./tclvet --project downstream/main.sdc --impact-clock PLL --json
./tclvet review/typo.sdc --json --ranges --fail-on error
./tclvet review/typo.sdc --json --ranges --fail-on warning
~~~

Expect version 1.0.0 and the downstream sequence PLL, AUX, PIX. The last two commands report W203 with exit codes 0 and 1 respectively. Exit 2 indicates an invocation or input problem. The line field is one-based. Range positions are zero-based with UTF-16 columns. U104 means the check was incomplete.

For W203, check spelling and source order. Select a project entry that loads the definitions. VS Code requires a trusted folder. Clear tclvet.serverPath to use the bundled server and set tclvet.projectEntry to the relative entry path in a single-folder workspace. Vim uses tclvet from PATH or g:tclvet_server for an explicit path. Use :TclVetHere and :TclVetList.

Use only trusted input with --run. Reports can contain names and paths. Reproduce issues with synthetic data before sharing.

## Custom and EDA commands

Use `./tclvet --check-commands review/eda.tcl --json` to report three unresolved commands (W302). Run `./tclvet --config review/tclvet.json review/eda.tcl --json` to load the example registry and get an empty array. W302 is off by default. Set `rules.W302` to `warning` to enable it in a config file. Under `tcl_commands`, use an empty object to register a name, or specify min_args and max_args to check the number of words after the command (P103). These declarations do not execute any commands. For VS Code open a copy of review as a folder, set tclvet.projectEntry to eda.tcl and enable tclvet.useConfig. Dynamic command names and argument expansion are skipped. SDC checks are unchanged.

## Tcl editing in VS Code

Open a copy of review as a folder and set tclvet.projectEntry to main.tcl. Try F12 on scale, then Shift+F12 on its definition. Ctrl+Space offers built-ins, procedures, configured commands, variables and selected options. Enable tclvet.useConfig to load the sample tclvet.json. Change scale to sclae and use Ctrl+. on W302 to review a correction. U102 also offers spelling fixes for selected Tcl options.

Leading option checks cover lsort, lsearch, regexp, regsub, switch and glob. Literal namespace eval blocks support basic procedure lookup. Dynamic namespace resolution and imports are outside this scope. Use --style or set rules.I302 to info to flag trailing spaces and tabs, including those in strings. No whitespace is removed automatically.
