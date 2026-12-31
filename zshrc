# -*- shell-script -*-
: "start .zshrc"

#zmodload zsh/zprof && zprof

#BREW_PREFIX="$(brew --prefix)"
if [ -d "/opt/homebrew" ] ; then
    BREW_PREFIX="/opt/homebrew"
elif [ -d "/usr/local/Cellar" ] ; then
    BREW_PREFIX="/usr/local/Cellar"
elif type brew >/dev/null 2>&1 ; then
    BREW_PREFIX="$(brew --prefix)"
fi

# /usr/share/zsh/5.8 is macOS 11 (Big Sur) default zsh library path
fpath=(/usr/share/zsh/5.8/functions/ $fpath)

# before `autoload -U XXX`,
# you may need to change load path directory permission: 775 -> 755
#   chmod 755 /usr/local/share/zsh
#   chmod 755 /usr/local/share/zsh/site-functions
# see: https://qiita.com/ayihis@github/items/88f627b2566d6341a741

###
### Config
###
# NOTE: Loading order is optimized for function dependencies
# 1. path_functions - defines utility functions (push_path_var, exists, source_if_readable, etc.)
# 2. common_env - uses utility functions for PATH setup and environment configuration
# 3. bash_aliases - uses commands that are now properly available in PATH
source ~/.path_functions
source ~/.common_env
source ~/.bash_aliases
source_if_readable ~/.bash_secret

###
### functions
###
source_if_readable ~/.function_cdwt.shell

### Adaptive shell: switch to a minimal interactive mksh.
typeset -g _adaptive_mksh_rc="${${(%):-%x}:A:h}/mkshrc"
function shell-min {
    if ! zmodload zsh/parameter ; then
        print -u2 'shell-min: ジョブの状態を確認できません'
        return 1
    fi
    if (( ${#jobstates} )) ; then
        print -u2 'shell-min: ジョブが残っているため切り替えません'
        return 1
    fi
    if (( ! $+commands[mksh] )) || [[ ! -r $_adaptive_mksh_rc ]] ; then
        print -u2 'shell-min: mksh または設定ファイルが見つかりません'
        return 1
    fi
    if [[ -n $HISTFILE ]] && ! fc -AI ; then
        print -u2 'shell-min: 履歴を保存できませんでした'
        return 1
    fi
    export ADAPTIVE_SHELL_ENV_SET=${+ENV} ADAPTIVE_SHELL_ENV_VALUE=${ENV-}
    export ADAPTIVE_SHELL_HISTFILE_SET=${+HISTFILE} ADAPTIVE_SHELL_HISTFILE_VALUE=${HISTFILE-}
    export ADAPTIVE_SHELL_RETURN_SHELL=${SHELL:-${commands[zsh]}}
    export ENV=$_adaptive_mksh_rc
    exec mksh
}
alias sh2min='shell-min'

###
### Prompt
###
setopt PROMPT_SUBST
git_prompt_brew="$BREW_PREFIX/etc/bash_completion.d/git-prompt.sh"
git_prompt_macos="/Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh"
for f in "$git_prompt_brew" "$git_prompt_macos" ; do
    test -f "$f" && source "$f" && break
done
if exists __git_ps1 ; then
    # `%%` is character `%` on __git_ps1.
    # zsh color sequence %F{name} and %f are
    # right measurable as line character count.
    # see: https://scrapbox.io/jiro4989/Zsh%E3%81%AE%E3%83%97%E3%83%AD%E3%83%B3%E3%83%97%E3%83%88%E3%81%8C%E5%A4%89%E3%81%AA%E4%BD%8D%E7%BD%AE%E3%81%AB%E6%94%B9%E8%A1%8C%E3%81%95%E3%82%8C%E3%82%8B%E5%95%8F%E9%A1%8C%E3%81%AE%E8%A7%A3%E6%B1%BA
    export PROMPT='%B%F{yellow}%n@%m%f:%F{blue}%0~%f%b$(__git_ps1 " [%%F{green}%s%%f]")%# '
else
    export PROMPT='%B%F{yellow}%n@%m%f:%F{blue}%0~%f%b%# '
fi
if [ "$TERM" = screen ] ; then
    PROMPT+='$(__cdhook_screen_title_pwd)'
fi

#PROMPT="%F{black}%1(?.%K{red}.%K{green})↪%?%k%f @%T $PROMPT"
# Remove exit code from prompt when in VSCode
if is_vscode_local ; then
    prompt_rc=""
else
    prompt_rc="%F{black}%1(?.%K{red}.%K{green})↪%?%k%f"
fi
prompt_dt="%F{white}%K{blue}%T%k%f"
#prompt_jc="%F{black}%1(j.%K{magenta}.%K{white})&%j%k%f"
prompt_jc="%1(j.%F{black}%K{cyan}&%j%k%f .)"
PROMPT="$prompt_rc $prompt_dt $prompt_jc$PROMPT"

#export RPROMPT='[%j%1(j.:$(jobs|perl -e "print join q(,), map { /^\[\d+\](?:  [+-])?\s+\w+\s+(\S+)/ } <>").)] %F{black}%1(?.%K{red}.%K{green})↪%?%k%f @%T'

###
### completion
###
autoload -Uz compinit

function _lazy_compinit {
    zle -M '補完を初期化しています…'
    zle -R
    if compinit ; then
        # zoxide is loaded before compinit, so register its completion now.
        if (( $+functions[__zoxide_z_complete] )) ; then
            compdef __zoxide_z_complete cd
        fi
        bindkey '^I' expand-or-complete
        zle -M '補完の初期化が完了しました'
        zle expand-or-complete
    else
        zle -M '補完の初期化に失敗しました。次の Tab で再試行します'
        return 1
    fi
}
zle -N _lazy_compinit

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

###
### history
###
export HISTSIZE=2000
export SAVEHIST=100000
setopt share_history
setopt hist_ignore_space
setopt hist_ignore_dups
setopt hist_no_store
setopt EXTENDED_HISTORY

###
### keybind
###

# Emacs like keybind
bindkey -e
bindkey '^I' _lazy_compinit

# Edit current command line with external editor like Bash/readline Ctrl-x Ctrl-e
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

bindkey -s '^g' 'git '
bindkey -s '^X^M' 'sh2min'

#zmodload zsh/zprof && zprof

###
### local setting (if exists)
###

source_if_readable ~/.zshrc.local

: "end .zshrc"
