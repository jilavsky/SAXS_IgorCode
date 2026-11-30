# Plan — Driving Indra / Irena / Nika from AI agents via the Igor Pro MCP Server

Status: on branch `AgentMode` (2026-11-30): L1 infrastructure and the scripted conversion of all
Aborts/DoAlerts are done, compiled and tested in Igor (also copied to SVN trunk, not committed
there). Per-site work (DoPrompt, PauseForUser, file guards, safe yes/no answers) pending. Low urgency. Policy: **pyIrena / Matilda are the primary agent-facing tools**
(cross-platform, own MCP). The Igor path is a *last option* for users who live in Igor experiments
or need an Igor-only tool.

## 1. Context

- Igor Pro 10.05+ ships an MCP server (`igor-mcp-server.exe`). Tools: `execute_command`,
  `call_function`, `compile_procedures`, `get_compile_status`, `open_procedure`,
  `close_procedure`, `list_windows`, `capture_window`, `get_igor_state`, `abort_igor`,
  `get_help`, `get_experiment_info`, `get_system_information`, `launch_igor`, `quit_igor`.
- **Windows only.** Works under CrossOver on macOS:
  `wine --bottle IgorPro10 --cx-app C:\users\crossover\AppData\Local\Programs\WaveMetrics\Igor Pro MCP Server\igor-mcp-server.exe`.
  Claude Desktop has it configured. Claude Code can reach it through a small stdio JSON-RPC
  client (used on 2026-11-30), or by adding the same command with `claude mcp add`.
- The CrossOver bottle maps `Y:` → `~` and `Z:` → `/`, so `open_procedure` can load a file
  straight from the git working copy (`Y:\GitHub\SAXS_IgorCode\...`) for testing without
  touching SVN.
- `get_igor_state` reports exactly what is blocking (dialog title, message, buttons, debugger,
  PauseForUser). The server **cannot dismiss dialogs**; only a human can.
- Igor's `/UNATTENDED` start flag (Igor 9+, WaveMetrics tip) suppresses some *Igor* interactions
  such as the About Autosave dialog at launch. It does not affect DoAlert/Abort/DoPrompt in our
  code, and Igor code cannot detect it. Recommend it when an agent launches Igor
  (`launch_igor`); do not rely on it.
- Generic Igor skill: `IgorPro-skills/mcp skills/igor-pro`. Package skill (L0):
  `IgorPro-skills/irena-mcp-skills/irena-igor/`.
- Igor here loads code from the **SVN working copy** (`~/Igor Pro SVN/trunk`, via the
  `User Procedures svn` link), not from this repo. Git and SVN were identical on 2026-11-30.

## 2. Why agents fail today

| Problem | Evidence | Effect on an agent |
|---|---|---|
| Modal dialogs | ~360 `DoAlert`, ~125 `DoPrompt`, 11 `PauseForUser` | Call blocks until a human clicks |
| **`Abort "message"`** | **745** Aborts with a message (391 plain) | **Shows a blocking alert** (verified 2026-11-30, section 5). 3 of the 4 blockers in the 2026-11-26 tests were Aborts |
| File dialogs | HDF5OpenFile/LoadWave/ImageLoad/Open with a missing file (even with /Z) | Open File dialog blocks |
| Debugger | Debug-on-error / NVAR checking enabled in a user's Igor | Debugger window blocks |
| No discoverable entry points | Menu text built at runtime (`IndraMacrosMenuItem()` → `LoadUSAXS()`) | Agent cannot find functions |
| Q range from graph cursors | ~330 `pcsr`/`csrInfo` uses in Irena | Agent must place cursors (skill) |
| Inputs are panel globals | `root:Packages:<tool>:*`, control procs take STRUCTs | Agent must set globals (skill) |
| `Execute/P` loading | `LoadUSAXS()` queues INSERTINCLUDE + COMPILE | Agent must poll `exists()` (skill) |

Existing assets: IN4 reduction is nearly dialog-free; Scripting-tool button variants
(`DrawGraphsSkipDialogs`, `DoFittingSkipReset`, `SaveDataNoQuestions`, …); a few
`GetRTStackInfo` checks that skip alerts when called from the scripting tool.

## 3. Design — agent mode (L1)

Implemented in **`User Procedures/Indra 2/IN2_AgentSupport.ipf`** (`#pragma ModuleName=IN2AgentSupport`,
rtGlobals=3), `#include`d by `IN2_GeneralProcedures.ipf` (2.38), so Irena, Nika, Indra and
AnisoSAS all get it with no loader changes. Added to the Indra/Irena/Nika installer manifests.

Igor cannot tell that a call came from MCP, so the agent switches agent mode on explicitly.
State lives in `root:Packages:AgentMode:` (`Enabled`, `Messages` text wave, presets, saved
debugger settings).

| Function | Normal mode | Agent mode |
|---|---|---|
| `IN2G_SetAgentMode(on)` | — | Switches on/off, returns previous state. On: saves and disables debugger. Off: restores it |
| `IN2G_AgentMode()` | 0 | 1 (cheap, creates nothing) |
| `IN2G_Alert(type, msg [, title, agentAnswer])` | `DoAlert[/T]`, returns V_flag | No dialog. Type 0 → log, return 1. Type 1/2 → preset answer, else `agentAnswer`, else **abort with instructions** (never guesses) |
| `IN2G_Abort(msg)` | `Abort msg` (same alert as before) | Log `AGENT_ABORT msg`, then silent `Abort` |
| `IN2G_AgentSkipDialog(kind, title, note)` | 0 | Log `AGENT_SKIPPED_<KIND>`, return 1. Guard for DoPrompt / PauseForUser |
| `IN2G_AgentRequireFile(path, file [, what])` | 1 (human still gets the dialog) | Abort with a clear message if path/file missing |
| `IN2G_AgentRequirePath(path [, what])` | 1 if path exists, else 0 | Abort "create it with NewPath/O …" |
| `IN2G_AgentPresetAnswer(match, answer)` | — | Wildcard on `"title: message"` → 1/2/3; 0 removes |
| `IN2G_AgentMessages([clear])`, `IN2G_AgentClearMessages()`, `IN2G_AgentStatus()`, `IN2G_AgentHelp()` | — | Feedback channel and discovery |

Every log line is printed to history (MCP returns history with each call) and stored with a
timestamp, e.g.
`AGENT_ABORT Level 2 B limits set incorrectly, fix the limits before fitting  {IR1A_…, IR1_UnifiedFitFncts.ipf:6091}`.
The location comes from `GetRTStackInfo(3)`.

Safety (all verified, section 5):
- **Never saved in an experiment.** `BeforeExperimentSaveHook` (static, in the module) clears
  `Enabled` before any save (including autosave) and restores it with `Execute/P` right after.
  An experiment saved by an agent opens with normal dialogs for a human.
- Debugger restored on `IN2G_SetAgentMode(0)`, in `IgorBeforeNewHook` and in `IgorBeforeQuitHook`.
- `AfterFileOpenHook` was rejected: Igor does not call it when an experiment is opened from a menu.
- Static fixed-name hooks in a module are all called by Igor; they return 0 and do not block
  other packages' hooks.

Agent protocol (goes into the L0 skill):
1. `IN2G_SetAgentMode(1)` first.
2. After every call, scan the returned history for `AGENT_`. **A silent Abort returns `NaN` from
   `call_function` with no error flag**: `AGENT_ABORT` in the history is the only signal.
3. To answer a question differently: `IN2G_AgentPresetAnswer("*overwrite*", 1)`, call again.
4. `IN2G_SetAgentMode(0)` at the end.

## 4. Call-site conversion rules

Census (comments excluded, 2026-11-30): Irena 249 DoAlert / 56 DoPrompt / 7 PauseForUser /
687 Abort; Nika 62/26/1/266; Indra 2 44/43/3/170; CanSAS 4/0/0/24.
No DoAlert/DoPrompt/message-Abort sits in a ThreadSafe function. No Abort or DoAlert is inside
a one-line `if` or after `;`, so line-based rewriting is safe.

| Construct | Count | Rewrite | Kind |
|---|---|---|---|
| `Abort <expr>` | 745 | `IN2G_Abort(<expr>)` | Scripted |
| `Abort` (plain) | 391 | unchanged (already silent) | — |
| `DoAlert[/T=t] 0, msg` | ~214 | `IN2G_Alert(0, msg[, title=t])` | Scripted |
| `DoAlert[/T=t] 1|2, msg` | ~146 | `V_flag = IN2G_Alert(n, msg[, title=t])` | Scripted first (safe: aborts with instructions in agent mode); then per site add `agentAnswer=<safe>` where a safe default exists |
| `DoPrompt` | ~125 | `if(!IN2G_AgentSkipDialog("PROMPT", title, note)) … endif` or abort "set <global> first" | Per site |
| `PauseForUser` | 11 | Skip in agent mode (do not build the panel either); equivalent to e.g. `SkipFitControlDialog=1` | Per site |
| `NewPath` without folder, `Open/D` | few | `IN2G_AgentRequirePath` before | Per site |
| File opens from user input | ~114 candidates | `IN2G_AgentRequireFile` before | Per site, priority paths only |
| `GetRTStackInfo` skip checks | 3 | add `|| IN2G_AgentMode()` | Per site |

Compile facts (tested in Igor 10, 2026-11-30):
- `V_flag = IN2G_Alert(…)` compiles only if another operation in the function creates V_flag
  (the remaining DoAlerts usually do). Otherwise compile error 391 → add one `Variable V_flag`
  at the top of that function.
- Declaring `Variable V_flag` twice in one function is compile error 25. Once is fine, even with
  other V_flag-creating operations present.

Script rules:
- Work on bytes: 3 files are not UTF-8 (`DWS_GeneralGraph*.ipf`, `mar345.ipf`); keep CRLF.
- Keep trailing `//` comments; do not touch commented-out lines.
- Skip `IN2_AgentSupport.ipf` itself.
- Verify by `compile_procedures` through MCP after loading all packages (`LoadUSAXS()` +
  Irena + Nika loaders); compile errors give file and zero-based line, so fixes can be looped.
- Normal-mode behavior must stay identical: same text, same title, same V_flag.

## 5. Tests and results

### 2026-11-30 (Claude Code via stdio MCP client, CrossOver Igor 10)
| Test | Result |
|---|---|
| `Abort "msg"` in a function via `call_function` | **Blocking alert** "Igor Pro wants you to know…" |
| Same inside `try/catch` in the caller | **Still blocks**: the alert is shown at the Abort line |
| Plain `Abort` | Silent; `call_function` returns `NaN`, `isError` not set |
| Runtime error (null wave) | Clean MCP error (error 330) with history |
| `IN2_AgentSupport.ipf` compile | OK |
| Wrappers in agent mode (info, yes/no default, yes/no/cancel, unanswered → abort, preset → Yes, Abort, missing file, missing path, skipped prompt) | All PASS, no dialogs, correct caller file:line |
| Debugger saved/disabled on, restored on off | PASS |
| `SaveExperiment/C`: flag 0 during save, 1 on the next call, saved copy has `Enabled=0` | PASS |
| Phase B: all packages loaded with `LoadUSAXS()` (74 of the 81 converted files), `compile_procedures` | PASS after 2 fixes (`;abort` on the DoAlert line; one V_flag already created by `FStatus`) |
| 7 converted files not loaded by any loader (`IN2_SpecInput`, `IN2_NotebookLogging`, `IonChamber3.1`, `DWS_GeneralGraph*`, `NI1_mar345`, `mar345`) | `NI1_mar345`, `IN2_NotebookLogging` compile; the others fail on old problems unrelated to the conversion (duplicate names with newer files, missing `ccp4unpack` XOP, missing `IR1_ListOfWavesOfType`) |
| T4 ASCII import with `FoundNWaves=0`, agent mode | `AGENT_ABORT Import waves problem… {IR3I_ProcessImpWaves, IR3_ImportData.ipf:1019}`, no dialog. With `FoundNWaves=3`: imports |
| T5a Unified, B start outside limits | `AGENT_ABORT Level 1 B limits set incorrectly… {…:5977}`, no dialog |
| T5b Unified, Rg high limit too tight | Fit runs, `AGENT_ALERT [Warning about possible fitting limits violation]…`, history lists `Level1Rg;Level1G;` |
| Unified with wide limits | Fit converges, no messages |

Notes for the skill: `FitFailed` is opt-in: Unified sets `root:Packages:Irena_UnifFit:FitFailed=1`
on a failed fit only if the caller created it (`Variable/G`), as the recipe does. Sizes never
sets it (only the Scripting tool reads it), so the Sizes recipe must not rely on it.
`LoadUSAXS()` compiles through `Execute/P`; a compile error there shows a blocking "Function
Compilation Error" dialog, unlike `compile_procedures`.

### 2026-11-26 (Claude Desktop, CrossOver)
- **T1 Load: PASS.** `LoadUSAXS()` → everything compiled by the next call.
- **T2 USAXS: PARTIAL.** Import mode (`RecalcNexusData=0`) works. Recalculation from raw fails on
  FX4 data (the IN4 Igor reader knows only DDPCA300/mca 12-ID-E layout); FX4 port pending.
- **T3 Errors: MIXED.** Runtime errors fine. Missing blank file opened "Open HDF5 File" → blocked.
- **T4 Import: PASS** with `DataPathName` and `FoundNWaves` set. Without `FoundNWaves`: "Import
  waves problem" blocked (it is an `Abort`, `IR3_ImportData.ipf:1019/2519`).
- **T5 Unified: RUNS, NOT AGENT-SAFE.** Two "limits reached" DoAlerts
  (`IR1_UnifiedFitFncts.ipf:6630`) and one "B limits set incorrectly" (an `Abort`, line 6091).
- **T6 Sizes: not run.**
- MCP transport: two calls timed out without reaching Igor. Never send dependent calls in parallel.

### Regression checklist (run after each phase, agent mode on)
- T0 `IN2G_AgentStatus()` responds; `IN2G_SetAgentMode(1)`.
- T1 Load: `LoadUSAXS()` → poll `exists("IN4_Main")==6`; `compile_procedures` clean.
- T2 USAXS reduction, one sample + blank (IN4 globals + `IN4_ProcessSelectedData`).
- T3 Error paths: missing blank file, missing path → `AGENT_ABORT`, no dialog.
- T4 Import: NXcanSAS + ASCII; ASCII without `FoundNWaves` → `AGENT_ABORT`.
- T5 Unified 1-level fit; limits-reached → `AGENT_ALERT`, bad B limits → `AGENT_ABORT`.
- T6 Size distribution → `SizesVolumeDistribution_N`.
- After each: `get_igor_state` must report idle.

## 6. Phases

- [x] Code survey, plan, L0 skill draft, 2026-11-26 tests.
- [x] Bug fix in `Boot Indra2.ipf` (`LoadUSAXSMacros` → `LoadUSAXS`); in SVN and GitHub.
- [x] **Phase A — infrastructure** (`IN2_AgentSupport.ipf`, include, manifests), tested.
- [x] **Phase B — scripted conversion, all four packages** (2026-11-30): 753 message Aborts,
      356 DoAlerts (145 yes/no, no agentAnswer yet; they abort with instructions in agent mode),
      51 `Variable V_flag` declarations, 81 files. Script and tools: `Planning/agent_tools/`
      (`convert_agent_sites.py`, `igormcp.py` stdio MCP client, `compile_loop.py`,
      `AgentSupportTests.ipf`). 3 DoAlerts inside Macro/Proc left as is
      (`DWS_GeneralGraph.ipf:891`, `IR1_PlottingToolI.ipf:2820`, `IR2_PlotingToolII.ipf:1177`).
      Decision (Jan): keep `V_flag = IN2G_Alert(…)` so the existing `if(V_flag…)` logic is untouched.
- [x] **Phase C — priority paths, per site** (2026-11-30, `IN2_AgentSupport` 1.01 adds
      `IN2G_AgentNote`):
      - All 42 panel-version "Restart now?" questions: `agentAnswer=1` (rebuilds the panel).
        Both "multiple files selected, open first?" questions: `agentAnswer=1`.
      - IN4: `IN4_SetupPathAndGetListOfFiles` uses an existing `Indra4DataPath` (abort if
        missing); missing USAXS/blank file in `IN4_ImportRawUSAXS` aborts instead of opening the
        Open File dialog (the empty name from `IN4_FixDataFileName` was the cause); skipped
        USAXS/SAXS/WAXS samples and unsupported raw files (FX4) are reported with AGENT_NOTE.
      - IR3 import: slit-length DoPrompt aborts with "set SlitLength"; overwrite question
        `agentAnswer=2`; `IR3I_SelectDataPath` uses an existing `ImportDataPath`; file guards
        before `Open/R`; slit-smear confirmation `agentAnswer=1`.
      - Unified: fit-control PauseForUser skipped; comment and model-folder prompts use the
        defaults; "recover previous solution" starts fresh (log lists the solutions); text
        export, XLS export and move/swap levels abort in agent mode.
      - Sizes: comment prompt skipped; "recover previous solution" starts fresh.
      - NXcanSAS export: `GetFileFolderInfo/Q/Z=1` on the export folder (no folder dialog).
      - Tested in agent mode (no dialogs): T2 IN4 import mode + missing sample → AGENT_NOTE;
        T3 missing blank (recalc mode) → AGENT_ABORT; `IN4_SetupPathAndGetListOfFiles` with and
        without the path; T6 Sizes MaxEnt fit, save with comment prompt, reload with recover
        prompt → both AGENT_SKIPPED_PROMPT, `SizesVolumeDistribution_0` saved.
      - The confidence-evaluation overwrite question (`IR1_UnifiedFitFncts.ipf` ~5169) stays
        unanswered: it aborts with instructions; set `ConfEvAutoOverwrite=1` or preset an answer.
- [x] **Phase D — all remaining DoPrompts / PauseForUser / pickers** (2026-11-30, scripted with
      `convert_agent_sites.py --prompts` and `--pickers`, plus 3 hand edits):
      - 12 comment prompts: skipped, defaults kept (`if(!IN2G_AgentSkipDialog(...)) DoPrompt
        else V_Flag = 0`; DoPrompt must come first in the text so it creates V_Flag).
      - 8 "Previous solutions found, select one to recover": start fresh / start from current state.
      - Fit-control PauseForUser in Modeling, Small-angle diffraction (GenOpt) and Reflectivity
        (GenOpt): skipped like Unified (SAD also resets `UserCanceled`).
      - 102 other DoPrompts, 7 other PauseForUser, 40 folder/file pickers (`NewPath` without
        folder, `Open/D`, `GetFileFolderInfo/D`): `IN2G_AgentNoDialog(title)` before them, which
        aborts in agent mode and names the dialog (and the symbolic path to create).
      - Compiles in Igor 10; guard tested live (`IN2G_CreateSubwindowAtMarqee` → `AGENT_ABORT
        [pick a window]`, no dialog).
      - Left as is: about 60 yes/no questions without `agentAnswer` (they abort with preset
        instructions, never guess), dialogs in Macro/Proc bodies, and the dead files.
- [x] L0 skill updated with the agent protocol and tested recipes (IgorPro-skills branch `AgentMode`).
- [ ] Detailed tests by Jan (Igor 9.04 compile verified by Jan after phase B).
- [ ] Decide on the pre-existing bugs listed in section 8.
- [ ] Sync to SVN; installer.

Each phase is useful on its own and harmless when agent mode is off.

## 7. Later layers

### L2 — Thin agent API (`IRA_AgentAPI.ipf`), optional · ~0.5–1 day per wrapper
Functions with explicit parameters returning a status string. Discovery like the pyIrena MCP:
`IRA_ListTools()`, `IRA_DescribeTool(name)`. Candidates: `IRA_ReduceUSAXS`,
`IRA_ImportNXcanSAS` / `IRA_ImportASCII`, `IRA_DescribeData`, `IRA_UnifiedFit`,
`IRA_SizeDistribution`, `IRA_PlotData`. With L1 in place the skill recipes may be enough.

### L3 — Docs and regression · ~1–2 days
"Using Igor packages from AI agents" page in the RTD manuals (pointing to pyIrena first) and a
small test experiment for the checklist above.

## 8. Other findings (not fixed)

- `IR1_UnifiedFitPanel.ipf` ~line 209–210: `ListOfStrings = "DataFolderName;…"` is immediately
  overwritten by `ListOfStrings = "ConfEv…"` (should be `+=`). Probably harmless, but a bug.
- `IN4_ProcessSelectedData` needs `root:Packages:Indra4:DataSelListBoxExtString`, created by the
  panel. Headless use without `IN4_Main()` may fail; recipe: open the panel first.
- Cosmetic: IN4 `USAXS_DSM_data` legend colors do not match the traces.
- Git tracks `Irena/IR2_dataMiner.ipf`, the file on disk is `IR2_DataMiner.ipf` (case only;
  invisible on macOS, would matter on a case-sensitive file system).
- `IR1_UnifiedFitFncts.ipf` ~5169 (confidence evaluation): `if(!V_Flag) abort` after a Yes/No
  question never aborts (No = 2), so "No" overwrites as well. Should be `if(V_Flag != 1)`.
- `IR3_ImportData.ipf` ~2662 and `IRNI_NexusSupport.ipf` ~569: "open first / all / cancel"
  tests `V_Flag == 0` for Cancel, but Cancel returns 3, so Cancel opens the first file.
- IN4 import mode creates an empty `root:USAXS:<sample>` folder for a sample whose file is
  missing.
- Note for agents: a silent Abort comes back from `call_function` sometimes as `NaN` without
  an error, sometimes with `isError=true` (seen for `IN4_ProcessSelectedData`). Always check the
  history for `AGENT_ABORT`.
- Dead files that no longer compile on their own: `IN2_SpecInput.ipf`, `IonChamber3.1.ipf`,
  `DWS_GeneralGraph*.ipf`, `mar345.ipf` (see section 5). Candidates for removal.

## 9. Open decisions

- ~~Flag name/location~~ → `root:Packages:AgentMode:Enabled` (folder, not a variable named
  AgentMode, so the message log can live next to it).
- ~~Do Aborts need wrapping?~~ → Yes (verified). Phase B.
- ~~Default answer for yes/no without agentAnswer~~ → abort with instructions; never guess.
- Whether L2 returns JSON or keyword=value lists. `IN2G_AgentStatus()` uses keyword lists.
- Distribute the skill with the Igor installer once proven? (Later.)
- FX4 raw-data reduction in IN4: pending port, high priority issue (affects all users).
