set -gx GOPATH $HOME/go
fish_add_path ~/.local/bin $GOPATH/bin

if status is-interactive
    starship init fish | source
end


# Added by Antigravity CLI installer
set -gx PATH "/Users/rafaelferraz/.local/bin" $PATH
