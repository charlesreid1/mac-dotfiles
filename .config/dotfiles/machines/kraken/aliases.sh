# skill aliases
alias pony='echo   "channel ponytail: @/Users/charles/code/ponytail/skills/ponytail/SKILL.md"'
alias deslop='echo "use deslop: @/Users/charles/code/deslop/SKILL.md"'
alias qedit='echo  "use qedit: @/Users/charles/code/deslop/qedit/SKILL.md"'

# Personal AI tools (formerly on main).
alias oc='opencode'
alias astra='opencode --model openrouter/openai/gpt-6-astra-pro'

alias gemini-flash='gemini --model gemini-3-flash-preview'
alias gemini-pro='gemini --model gemini-3-pro-preview'

# --settings for every kraken launcher: one file per memory store holding the kraken context, the project's
# own autoMemoryDirectory (main checkout root, then $PWD), and the spinner verbs from `claude-config verbs kraken`.
_claude_settings() {
    local ctx=~/.claude/contexts/kraken/settings.json root dir= f out
    root=$(command git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && root=${root%/.git}
    for f in ${root:+"$root/.claude/settings.local.json"} "$PWD/.claude/settings.local.json"; do
        dir=$(command jq -r '.autoMemoryDirectory // empty' "$f" 2>/dev/null) && [ -n "$dir" ] && break
    done
    out=~/.claude/cache/launch-settings/settings${dir//[^a-zA-Z0-9]/-}.json
    command mkdir -p "${out%/*}"
    ~/.claude/bin/claude-config verbs kraken | command jq -c --arg d "$dir" --slurpfile v /dev/stdin '
        . + (if $d == "" then {} else {autoMemoryDirectory: $d} end)
          + (if $v[0] then {spinnerVerbs: $v[0]} else {} end)' "$ctx" > "$out.$$" &&
        command mv "$out.$$" "$out" && printf '%s\n' "$out"
}
alias claude='command claude --model claude-opus-5-5 --settings "$(_claude_settings)"'
alias claude-haiku='claude --model claude-haiku-4-5'
alias claude-sonnet='claude --model claude-sonnet-4-6'

export DEEPSEEK_ARGS="ANTHROPIC_DEFAULT_HAIKU_MODEL='deepseek-flash' CLAUDE_CODE_MAX_CONTEXT_TOKENS=1048576 MAX_THINKING_TOKENS=0 API_TIMEOUT_MS=600000"
alias claude-deep="ANTHROPIC_BASE_URL='https://api.deepseek.com/anthropic'     ANTHROPIC_MODEL='deepseek-v4-pro' ANTHROPIC_AUTH_TOKEN='$DEEPSEEK_API_KEY' ${DEEPSEEK_ARGS} claude"
alias claude-deeplite="ANTHROPIC_BASE_URL='https://api.deepseek.com/anthropic' ANTHROPIC_MODEL='deepseek-flash'  ANTHROPIC_AUTH_TOKEN='$DEEPSEEK_API_KEY' ${DEEPSEEK_ARGS} claude"

# oh-my-openagent personal profiles
alias omo-pd="command cp ~/code/oh-my-openagent-config/personal-deepseek.json ~/.config/opencode/oh-my-openagent.json && echo 'omo: personal-deepseek'"
alias omo-pg="command cp ~/code/oh-my-openagent-config/personal-gemini.json ~/.config/opencode/oh-my-openagent.json && echo 'omo: personal-gemini'"
alias omo-pm="command cp ~/code/oh-my-openagent-config/personal-multi.json ~/.config/opencode/oh-my-openagent.json && echo 'omo: personal-multi'"
alias omo-pb="command cp ~/code/oh-my-openagent-config/personal-budget.json ~/.config/opencode/oh-my-openagent.json && echo 'omo: personal-budget'"

alias council="OPENCODE_CONFIG_DIR=$HOME/code/opencode-config/bedrock-council-markdown-bio opencode --pure"

# Ponytail and deslop skill shortcuts.
alias pony='echo "channel ponytail: @/Users/charles/code/ponytail/skills/ponytail/SKILL.md"'
alias deslop='echo "use deslop: @/Users/charles/code/deslop/SKILL.md"'
alias qedit='echo "use qedit: @/Users/charles/code/deslop/qedit/SKILL.md"'
alias voice='echo "use voice: @/Users/charles/code/deslop/voice/SKILL.md"'
