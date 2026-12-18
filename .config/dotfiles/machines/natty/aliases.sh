# skill aliases
alias pony='echo   "channel ponytail: @/Users/creid/charlesreid1/ponytail/skills/ponytail/SKILL.md"'
alias deslop='echo "use deslop: @/Users/creid/charlesreid1/deslop/SKILL.md"'
alias qedit='echo  "use deslop: @/Users/creid/charlesreid1/deslop/qedit/SKILL.md"'

# --settings for every natty launcher: one file per memory store holding the natera context, the project's
# own autoMemoryDirectory (main checkout root, then $PWD), and the spinner verbs from `claude-config verbs`.
_claude_settings() {
    local ctx=~/.claude/contexts/natera/settings.json root dir= f out
    root=$(command git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && root=${root%/.git}
    for f in ${root:+"$root/.claude/settings.local.json"} "$PWD/.claude/settings.local.json"; do
        dir=$(command jq -r '.autoMemoryDirectory // empty' "$f" 2>/dev/null) && [ -n "$dir" ] && break
    done
    out=~/.claude/cache/launch-settings/settings${dir//[^a-zA-Z0-9]/-}.json
    command mkdir -p "${out%/*}"
    ~/.claude/bin/claude-config verbs | command jq -c --arg d "$dir" --slurpfile v /dev/stdin '
        . + (if $d == "" then {} else {autoMemoryDirectory: $d} end)
          + (if $v[0] then {spinnerVerbs: $v[0]} else {} end)' "$ctx" > "$out.$$" &&
        command mv "$out.$$" "$out" && printf '%s\n' "$out"
}

# Corporate AI tools (formerly on natera).
alias aws-claude="echo 'use claude-aws' && ANTHROPIC_MODEL='us.anthropic.claude-opus-5-5[1m]' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""

# New sessions use Opus 5.5; --resume/--continue reuse the transcript's model.
unalias claude 2>/dev/null
_claude_session_model() {
    local f m
    if [ -n "$1" ]; then
        for f in ~/.claude/projects/*/"$1".jsonl; do break; done
    else
        f=$(command ls -t ~/.claude/projects/"$(printf '%s' "$PWD" | sed 's/[^a-zA-Z0-9]/-/g')"/*.jsonl 2>/dev/null | head -1)
    fi
    [ -f "$f" ] || return 1
    m=$(jq -r 'select(.type=="assistant") | .message.model // empty' "$f" 2>/dev/null | command grep -v '^<' | tail -1)
    case "$m" in
        us.*|global.*|eu.*|apac.*|arn:*) ;;
        claude-opus-5-5)   m="us.anthropic.claude-opus-5-5[1m]" ;;
        claude-fable-5-1)  m="global.anthropic.claude-fable-5-1" ;;
        claude-fable-5-2)  m="global.anthropic.claude-fable-5-2" ;;
        claude-sonnet-4-6) m="global.anthropic.claude-sonnet-4-6" ;;
        claude-*)          m="us.anthropic.$m" ;;
        *) return 1 ;;
    esac
    printf '%s\n' "$m"
}
# Natera context: settings from ~/.claude/contexts/natera (dot-claude repo).
claude() {
    local model="us.anthropic.claude-opus-5-5[1m]" mode= sid= prev= a m
    for a in "$@"; do
        case "$prev" in -r|--resume) case "$a" in -*) ;; *) sid=$a ;; esac ;; esac
        case "$a" in
            -c|--continue) mode=continue ;;
            --resume=*)    sid=${a#--resume=} ;;
        esac
        prev=$a
    done
    if [ -n "$sid" ] || [ "$mode" = continue ]; then
        m=$(_claude_session_model "$sid") && model=$m && echo "claude: resuming on $model" >&2
    fi
    # aws-vault refuses to nest; reuse this profile's creds when already inside it.
    if [ "$AWS_VAULT" = claude ]; then
        ANTHROPIC_MODEL="$model" command claude --settings "$(_claude_settings)" "$@"
    else
        ANTHROPIC_MODEL="$model" env -u AWS_VAULT aws-vault exec claude -- claude --settings "$(_claude_settings)" "$@"
    fi
}
alias claude-aws="claude"
alias claude-opus="ANTHROPIC_MODEL='us.anthropic.claude-opus-5-5[1m]' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""
alias claude55="ANTHROPIC_MODEL='us.anthropic.claude-opus-5-5[1m]' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""
alias claude47="ANTHROPIC_MODEL='us.anthropic.claude-opus-4-7' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""
alias claude-sonnet="ANTHROPIC_MODEL='global.anthropic.claude-sonnet-4-6' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""
alias fable="ANTHROPIC_MODEL='global.anthropic.claude-fable-5-2' aws-vault exec claude -- claude --settings \"\$(_claude_settings)\""
alias c55='claude55'
alias cc55='claude55'

# Model config/standalone launch behavior retained from natera.
alias opencode="OPENCODE_CONFIG_CONTENT='{\"model\":\"amazon-bedrock/us.anthropic.claude-opus-5-5\"}' aws-vault exec --prompt=osascript --ecs-server claude -- opencode --standalone"
alias opencode-claude="opencode"
alias opencode-opus="opencode"
alias opencode-sonnet="OPENCODE_CONFIG_CONTENT='{\"model\":\"amazon-bedrock/global.anthropic.claude-sonnet-5-5\"}' aws-vault exec --prompt=osascript --ecs-server claude -- opencode --standalone"

# Backwards compatibility
alias aws-opencode="opencode"
alias opencode-aws="opencode"
alias aws-opencode-claude="opencode-claude"
alias aws-opencode-opus="opencode-opus"
alias aws-opencode-sonnet="opencode-sonnet"

# Keep this last: the external repository may override these defaults.
export OPENCODE_CONFIG_REPO="$HOME/charlesreid1/opencode-config"
[ ! -r "$OPENCODE_CONFIG_REPO/.aliases" ] || source "$OPENCODE_CONFIG_REPO/.aliases"
