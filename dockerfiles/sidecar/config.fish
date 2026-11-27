if status is-interactive
    zoxide init fish | source

    alias cat="batcat"
    alias ls="eza --icons"
    alias ll="eza -l --icons --git"
    alias la="eza -la --icons --git"
    alias lt="eza --tree --icons"
    alias cd="z"
    alias cdi="zi"
    alias vi="nvim"
    alias vim="nvim"
end
