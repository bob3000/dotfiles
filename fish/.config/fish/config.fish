set fish_greeting

# fisher install decors/fish-colored-man
# fisher install PatrickF1/fzf.fish

set script_pwd (dirname (status --current-filename))
set fzf_preview_file_cmd fzf-preview.sh
set fzf_diff_highlighter delta --paging=never --width=20
set fzf_preview_dir_cmd eza --all --color=always --tree

# publish fish_private_mode
if test -n "$fish_private_mode"
    set -x FISH_PRIVATE_MODE "󰗹 "
end

if set -q $SSH_CONNECTION
    set EDITOR vim
else
    set EDITOR nvim
end
# XDG base directories.
set --export XDG_CACHE_HOME "$HOME/.cache"
set --export XDG_CONFIG_HOME "$HOME/.config"
set --export XDG_DATA_HOME "$HOME/.local/share"
set --export XDG_PICTURES_DIR "$HOME/Pictures"
set --export XDG_STATE_HOME "$HOME/.local/state"

set --export SHELL $(which fish)
set --export GPG_TTY $(tty)
set --export OSTYPE (uname)
# set --export TTY /dev/(ps -p $fish_pid -o tty=)
set --export LC_ALL en_US.UTF-8
set --export LANG en_US.UTF-8
set --export PAGER less
set --export BROWSER brave
set --export TERMINAL kitty
set --export MANPAGER 'nvim +Man!'
set --export GOPATH $HOME/.go
set --export PATH "$GOPATH/bin:$PATH"
set --export PATH "/usr/local/bin:$PATH"
set --export PATH "$HOME/.cargo/bin:$PATH"
set --export PATH "$HOME/.local/bin:$PATH"
set --export PATH "$HOME/.dotnet/tools:$PATH"
set --export PATH "$HOME/.local/share/bob/$(ls $HOME/.local/share/bob 2>/dev/null)/bin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/libpq/bin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/mysql-client/bin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/make/libexec/gnubin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/postgresql@*/bin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/opt/libpq/bin:$PATH"
set --export PATH "$HOMEBREW_PREFIX/opt/llvm/bin:$PATH"
# slows down startup and currently unused
# command -q luarocks && eval "$(luarocks path --bin)"

set --export FZF_DEFAULT_OPTS '--color "bg+:-1:underline,fg+:-1:underline,hl+:-1:underline" --ansi'\
' --cycle --layout=reverse --border --height=90% --preview-window=wrap --pointer="" --marker=" "'\
' --bind ctrl-k:preview-up,ctrl-j:preview-down,ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down'
set --export FZF_DEFAULT_COMMAND 'fd --hidden --type f'
set --export FZF_CTRL_T_COMMAND 'fd --color always --exclude "Library/*" . $HOME'
set --export FZF_CTRL_T_OPTS '--ansi --multi --prompt="File> " --preview "fzf-preview.sh {}"'
set --export FZF_ALT_C_COMMAND 'fd --color always --exclude "Library/*" -t d . $HOME'
set --export FZF_ALT_C_OPTS '--ansi --multi --prompt="Directory> " --preview "eza --color always -la {}"'

# man colors
set -g man_blink -o red
set -g man_bold -o green
set -g man_standout -b black 93a1a1
set -g man_underline -u 93a1a1

# convenience
alias npvim 'nvim --noplugin'
alias l 'eza --icons --hyperlink'
alias la 'eza -a --icons --hyperlink=auto'
alias ll 'eza -l --icons --mounts --hyperlink=auto'
alias lla 'eza -la --icons --mounts --hyperlink=auto'
alias lt 'eza --tree --hyperlink=auto'
alias lta 'eza -a --tree --hyperlink=auto'
alias tmux-cwd 'tmux command-prompt -I $PWD -p "New session dir:" "attach -c %1"'
alias wanip 'curl -s ifconfig.me'
alias icat "kitty +kitten icat"
alias d "kitty +kitten diff"
alias s "kitten ssh"
alias emoji "kitty +kitten unicode_input"
alias tlmgr "/usr/share/texmf-dist/scripts/texlive/tlmgr.pl --usermode"
alias aws-ssm "aws ssm start-session --target"
alias aws-ssm-user 'test -z $U; and set U ubuntu; aws ssm start-session --document-name AWS-StartInteractiveCommand --parameters command="sudo su -l $U" --target'
alias aws-caller-identity "aws sts get-caller-identity --output text"
alias lish "limactl shell --shell fish default"
alias nerdctl nerdctl.lima

type -q direnv && direnv hook fish | source

if [ "$OSTYPE" = Darwin ]
    set -gx appearance $([ $(defaults read -g AppleInterfaceStyle) = 'Dark' ] && echo dark || echo light)
else
    set -gx appearance dark
end

function toggle_theme
    [ $appearance = dark ] && set -gx appearance light || set -gx appearance dark
    set -f nvim_socket $HOME/.cache/nvim
    for f in $nvim_socket/nvim-*
        nvim --server $f --remote-send ':set background='$appearance'<cr>' 2>&1 >/dev/null
    end
    if [ "$OSTYPE" = Darwin ]
        [ $appearance = dark ] && set -f dark_mode true || set -f dark_mode false
        osascript -e "tell application \"System Events\" to tell appearance preferences to set dark mode to $dark_mode"
    end
    if [ "$OSTYPE" = Linux ]
        gsettings set org.gnome.desktop.interface color-scheme "prefer-$appearance"
        which foot >/dev/null && pkill ([ "$appearance" = "dark" ] && echo '-USR1' || echo '-USR2') foot
    end
end

if test -d /home/linuxbrew/.linuxbrew
    # Homebrew is installed on Linux
    set -gx HOMEBREW_PREFIX "/home/linuxbrew/.linuxbrew"
    set -gx HOMEBREW_CELLAR "/home/linuxbrew/.linuxbrew/Cellar"
    set -gx HOMEBREW_REPOSITORY "/home/linuxbrew/.linuxbrew/Homebrew"
    set -gx PATH "/home/linuxbrew/.linuxbrew/bin" "/home/linuxbrew/.linuxbrew/sbin" $PATH
    set -q MANPATH; or set MANPATH ''
    set -gx MANPATH "/home/linuxbrew/.linuxbrew/share/man" $MANPATH
    set -q INFOPATH; or set INFOPATH ''
    set -gx INFOPATH "/home/linuxbrew/.linuxbrew/share/info" $INFOPATH

    # Homebrew asked for this in order to `brew upgrade`
    # set -gx HOMEBREW_GITHUB_API_TOKEN {api token goes here}
else if test -d /opt/homebrew
    # Homebrew is installed on MacOS
    /opt/homebrew/bin/brew shellenv | source
    # set --export PATH "/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH"
    set -gx SHELL /opt/homebrew/bin/fish
    set -gx HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS 1
    set -gx CPLUS_INCLUDE_PATH /opt/homebrew/include
    set -gx C_INCLUDE_PATH /opt/homebrew/include
    set -gx CC "$HOMEBREW_PREFIX/opt/llvm/bin/clang"
    set -gx CXX "$HOMEBREW_PREFIX/opt/llvm/bin/clang++"
    # set -gx SDKROOT "$(xcrun --show-sdk-path)" # slow -> hardcoded below
    set -gx SDKROOT /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk
    alias flush-dns 'sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
end

if status is-interactive
    # Commands to run in interactive sessions can go here
    function starship_transient_rprompt_func
        starship module $argv status
        starship module time
        starship module $argv cmd_duration
    end
    function starship_transient_prompt_func
        starship module character
    end
    if command -q starship
        starship init fish | source
        enable_transience
    end
    command -q fnm && fnm env --use-on-cd | source # fast node manager

    # key bindings
    bind ctrl-r _fzf_search_history
    bind alt-up 'cd ..; commandline -f repaint'
    bind alt-down 'cd $(fd --type d . | fzf --prompt "goto> "); commandline -f repaint'
    bind ctrl-alt-g _fzf_grep_current_dir
    bind ctrl-alt-b git_switch_branch
    bind ctrl-alt-a aws_switch_profile
    bind ctrl-alt-shift-a aws_switch_region
    bind ctrl-alt-r aws_assume_role
    bind ctrl-alt-k kube_switch_context
    bind ctrl-alt-e aws_ec2_select_replace
    bind ctrl-alt-j kitty_switch_session
    bind ctrl-alt-m 'toggle_theme; commandline -f repaint'
    fzf_configure_bindings --variables=\e\cv
    if type -q aws_completer
        complete --command aws --no-files --arguments '(begin; set --local --export COMP_SHELL fish; set --local --export COMP_LINE (commandline); aws_completer | sed \'s/ $//\'; end)'
    end
end
