# Keep each PATH folder only once
typeset -U path PATH
export PATH="$PATH:/opt/homebrew/opt/llvm/bin"
ulimit -n 10240 2>/dev/null

export PATH="/opt/homebrew/opt/python@3.14/libexec/bin:/opt/homebrew/opt/python@3.14/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# >>> vox >>>
export PATH="$HOME/.local/bin:$PATH"
alias vox-up='vox update'
alias vox-send='vox send'
alias vox-read='vox read'
alias vox-fer='vox send fer'
alias vox-agent='vox -c "$HOME/.config/vox/agent.toml"'
# <<< vox <<<

# Plain-text version of the fish prompt
export STARSHIP_CONFIG="$HOME/.config/starship-plain.toml"
(( $+commands[starship] )) && eval "$(starship init zsh)"
# Plugins: Homebrew on macOS, apt on Linux
zsh_plugins=/opt/homebrew/share
[[ -d $zsh_plugins ]] || zsh_plugins=/usr/share
# Grey history suggestions, like fish (right arrow accepts)
[[ -r $zsh_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source $zsh_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# Keep last
[[ -r $zsh_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source $zsh_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
