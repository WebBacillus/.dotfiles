set -g fish_greeting

if status is-interactive
    fastfetch --file "$__fish_config_dir/dot-art.txt"
end

bind --mode insert \cf forward-char

# zoxide (only if installed)
if type -q zoxide
    zoxide init fish | source
end

set -U FZF_DISABLE_KEYBINDINGS 1
# fzf (only if installed)
if type -q fzf
    fzf --fish | source
end
bind -M insert -e \ec

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx LANG en_US.UTF-8

# Check the Operating System
set -l os_name (uname)

if test "$os_name" = "Darwin"
    # --- MacOS Specific Paths ---
    fish_add_path /Users/t.pasit.khumsena/.antigravity/antigravity/bin
    fish_add_path /Users/pasitk.hu/.docker/bin
    fish_add_path /Users/pasitk.hu/.local/bin

else if test "$os_name" = "Linux"
    # --- Windows/WSL/Linux Specific Paths ---
end


# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
# Only initialize conda if it exists
if test -f /home/webbacillus/miniconda3/bin/conda
    eval /home/webbacillus/miniconda3/bin/conda "shell.fish" "hook" $argv | source
else if test -f "/home/webbacillus/miniconda3/etc/fish/conf.d/conda.fish"
    . "/home/webbacillus/miniconda3/etc/fish/conf.d/conda.fish"
else if test -d "/home/webbacillus/miniconda3"
    set -x PATH "/home/webbacillus/miniconda3/bin" $PATH
end
# <<< conda initialize <<<

# Initialize pyenv (only if installed)
if type -q pyenv
    pyenv init - | source
end

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

# awww (swww fork) aliases
alias swww-daemon='awww-daemon'
alias swww='awww'

# Linuxbrew (only if installed)
if type -q /home/linuxbrew/.linuxbrew/bin/brew
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv fish)"
end

# kimi-code
fish_add_path -g "/home/webbacillus/.kimi-code/bin"

# Hermes Agent command
fish_add_path "$HOME/.local/bin"

# NVIDIA GPU for gaming (force dGPU over Intel iGPU)
set -gx __NV_PRIME_RENDER_OFFLOAD 1
set -gx __GLX_VENDOR_LIBRARY_NAME nvidia
set -gx __VK_LAYER_NV_optimus NVIDIA_only

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/home/webbacillus/20_areas/hermes/google-cloud-sdk/path.fish.inc' ]; . '/home/webbacillus/20_areas/hermes/google-cloud-sdk/path.fish.inc'; end
