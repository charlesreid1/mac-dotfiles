# herdr

Terminal multiplexer for coding agents: tmux panes and tabs plus a sidebar
flagging agents that are blocked or done. Set up here with tmux keys (prefix
`ctrl+t`) and `scripts/hc`, a wrapper for one agent per work item reporting to
a lead agent.

## Setup

* `herdr_install.sh` runs the herdr.dev install script into
  `~/.local/bin/herdr`; update with `herdr update`. Don't `brew install herdr`.
* `.config/herdr/config.toml` is copied by `bootstrap.sh`. `Ctrl+T R` reloads;
  `herdr --default-config` shows defaults.
* `scripts/hc` needs `jq`.
* `herdr` opens or reattaches the session; sessions survive closing the
  terminal.

## Model

* **Workspace:** one per repo, named after the main checkout (worktrees land
  in the same one).
* **Tab:** one per ticket, labeled with the ticket name.
* **Pane:** a split; IDs look like `w1:p3`.
* **Agent states:** `blocked`, `working`, `done` (unseen), `idle` (seen),
  `unknown`, read from the screen. Blocked and done roll up to tab and
  workspace.

## Keys

Prefix `ctrl+t`; `X` means shift+x. `?` lists everything.

* **Tabs:** `c` new, `n`/`p` or `space`/`backspace` next/prev, `1`..`9`, `,`
  rename, `X`/`&` close.
* **Panes:** `v` `|` `%` split right, `s` `_` `-` split down, `hjkl` move,
  `tab` cycle, `x` close, `z` zoom, `r` resize, `[` copy mode (vi; copy-on-select,
  paste with Cmd+V).
* **Workspaces:** `(`/`)` prev/next, `w` picker, `N` new, `$` rename, `D` close.
* **Agents:** `g` goto (`b` blocked only, `d` done only), `o` latest
  notification, `a`/`A` next/prev agent (blocked and done sort first).
* **Other:** `d`/`q` detach, `b` sidebar, `S` settings, `e` scrollback in
  `$EDITOR`.

Differences from `~/.tmux.conf`: `k` moves up (tmux's later `bind k
kill-window` wins there), `s` splits (tmux loads `~/.tmux.session1`); no `:`
prompt, `]` paste, or layout keys. A literal `ctrl+t` can't reach the program,
so Claude Code's task list and bash transpose are unreachable. Don't nest herdr
in tmux.

## hc

```bash
hc swarm JIRA-101 JIRA-102                       # claude -w T -n T "Work on ticket T."
hc swarm -p 'Fix {t} per the Jira spec.' JIRA-104
hc swarm -c 'claude ... "/jira-team:ticket-mr {t}"' JIRA-101 JIRA-102
hc run [--fg] --name lint -- npm run lint --watch
hc send JIRA-102 "also add a test"               # tab label, agent name, or pane ID
hc report "JIRA-101: done, MR !12"               # from a helper to its lead
hc ls                                            # every agent's state, ticket, pane
hc mop                                           # git worktree prune, list leftovers
hc space [DIR]                                   # workspace id for DIR's repo
```

* New tabs open in the repo's workspace without taking focus (`--fg` to
  follow). Commands are typed into a login shell, so `aliases.sh` applies.
* `-w` gives each ticket a Claude worktree under `.claude/worktrees/`.
* Item names: letters, digits, `.`, `_`, `-` (they become labels, worktree
  names, and command-line text).
* Run from inside a herdr pane, `run` and `swarm` set `HC_LEAD` to that pane.
  Plain `swarm` appends `When finished, run: hc report "T: <summary>"` to the
  prompt; with `-c` the recipe says what to report.
* `hc report` types `[report from T] ...` into the lead's prompt and presses
  Enter. Multi-line reports go to `$TMPDIR/hc-reports/`; the lead gets the first
  line and the path.
* Allow `Bash(hc report:*)` in dot-claude settings, or every report shows as
  blocked on a permission prompt.

## Workflows

Plugins in dot-claude's `session-plugins/` (`~/.claude/session-plugins/`),
loaded per session with `--plugin-dir`, never installed globally. Each
workflow defines:

* **Unit:** what gets a tab.
* **Recipe:** a skill each agent runs.
* **Isolation:** a worktree each, or a separate output file each.
* **Reply:** a one-line `hc report` in a fixed format; content lives in files.
* **Lead:** collect once, or run rounds.

Plugin layout: `.claude-plugin/plugin.json`, `skills/<name>/SKILL.md`,
`agents/<role>.md`. Check with `claude plugin validate DIR`.

* **Recipes** are invoked as `/plugin:skill args` at the start of the prompt,
  at launch or via `hc send`.
* **Roles** (`--agent plugin:role`) replace Claude Code's system prompt, so use
  them only for narrow jobs like a read-only reviewer. A role's `skills:` list
  does nothing when the role is the whole session (tested on Claude Code
  2.1.318); name the recipe in the prompt.

### jira-team: tickets to MRs

One ticket per tab, `-w` worktrees. `ticket-mr` (a skeleton to fill in) reads,
implements, tests, pushes, opens the MR, and reports the link or a question.
From a plain `claude` lead in the repo:

> Run `hc swarm -c 'claude --plugin-dir ~/.claude/session-plugins/jira-team -w {t} -n {t} "/jira-team:ticket-mr {t}"' JIRA-101 JIRA-102`.
> Answer questions the tickets settle, else ask me. When all have reported,
> list the MRs with a one-line summary each.

### docs-team: corpus to reviewed docs

Repo layout: `plan.md` (one `## <name>` section per doc: reader, purpose,
outline), `corpus/` (the only source of facts), `drafts/<name>.md`,
`reviews/<name>-r<N>.md` plus `-response.md`, `status.md` (lead's record).
Agents write only their own files; only the lead commits.

```bash
claude --plugin-dir ~/.claude/session-plugins/docs-team -n lead "/docs-team:run-rounds 2"
```

The lead swarms one long-lived drafter per doc (`draft-doc`), starts a fresh
`reviewer`-role tab per round (`intro-r1`, `review-doc`), sends blocking
reviews back with `hc send intro "/docs-team:revise-doc intro 1"`, and commits
each round. A doc is done at a clean review or the round limit (default 2),
with open issues listed.

### New workflow

Copy `jira-team` (one pass) or `docs-team` (rounds), rename it in
`plugin.json`. Each recipe names its inputs, the one file or branch it may
change, and ends in exactly one `hc report` in a fixed format. The lead's
recipe covers launching, what each report triggers, stopping, committing, and
the final summary. Try two items before twenty.

Claude Code's built-in agent teams are skipped: experimental, ignore
`skills:`, and teammates don't show in herdr's sidebar.

## Teardown

Prefix `X` per tab or `D` per workspace. Claude removes an unchanged worktree
on exit and asks otherwise; remove leftovers with `git worktree remove
.claude/worktrees/T`. `hc mop` prunes git's records of deleted worktrees and
never deletes directories.

## Raw herdr

All commands print JSON.

* **Create:** `herdr workspace create --cwd DIR --label L --no-focus`,
  `herdr tab create --workspace w1 --label L --env K=V --no-focus`,
  `herdr pane split --direction right --no-focus`.
* **Input:** `herdr pane run w1:p3 "make test"` (with Enter), `pane send-text`
  (without), `pane send-keys w1:p3 esc`, `herdr agent prompt w1:p3 "text"
  [--wait]` (fails if no agent).
* **Read and wait:** `herdr pane read w1:p3 --lines 40`, `herdr agent wait
  w1:p3 --until blocked --timeout 600000`, `herdr pane wait-output w1:p3
  --regex 'passed|failed'`.
* **Env in a pane:** `HERDR_PANE_ID`, `HERDR_TAB_ID`, `HERDR_WORKSPACE_ID`.
* **`herdr worktree create`** makes a separate workspace per worktree; `hc`
  uses tabs so the repo workspace rolls everything up.
* **`herdr integration install claude`** reports state via hooks instead of
  screen reading, but edits Claude settings; do it in dot-claude on purpose.
