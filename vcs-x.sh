#!/bin/bash

if [ -n "${ZSH_VERSION:-}" ]; then
    _vcs_x_source="$0"
else
    _vcs_x_source="${BASH_SOURCE[0]}"
fi
_vcs_x_dir=$(cd -- "$(dirname -- "$_vcs_x_source")" && pwd)
export PATH="$_vcs_x_dir:$PATH"

if [ -n "${BASH_VERSION:-}" ]; then
    source "$_vcs_x_dir/complete-alias/complete_alias"
elif [ -n "${ZSH_VERSION:-}" ]; then
    if ! command -v compdef >/dev/null; then
        autoload -Uz compinit && compinit
    fi
    if ! command -v complete >/dev/null; then
        autoload -Uz bashcompinit && bashcompinit
    fi
fi

unset _vcs_x_source _vcs_x_dir

git-handoff() {
    local dir rc
    dir="$(command git-handoff "$@")"
    rc=$?
    [ -n "$dir" ] && cd "$dir"
    return $rc
}

_is_project() {
    repo list -n | grep -q -w -F "$1"
}

repo-cd() {
    local root=$(repo-root 2>/dev/null)
    if [ -n "$root" ]; then
        local project="${1%%/*}"
        local suffix="${1#*/}"
        [[ "$1" == */* ]] || suffix=
        if [ -z "$project" ]; then
            cd "$root" || return 1
        else
            if [ -f ~/.rcd ]; then
                while read -r alias value; do
                    if [ "$project" = "$alias" ]; then
                        if _is_project "$value"; then
                            repo-cd "$value/$suffix" || return 1
                        else
                            cd "$root/$value/$suffix" || return 1
                        fi
                        return 0
                    fi
                done < ~/.rcd
            fi
            local path=$(repo list -p "$project")
            test -n "$path" && cd "$root/$path/$suffix" || return 1
        fi
    fi
}
if [ -n "${BASH_VERSION:-}" ]; then
    export -f repo-cd
fi
alias rcd='repo-cd'
if [ -n "${BASH_VERSION:-}" ]; then
    complete -F _complete_alias -o nospace rcd
elif [ -n "${ZSH_VERSION:-}" ]; then
    complete -F _complete-repo-cd -o nospace rcd
fi

_comp_idx() {
    local idx=0
    for ((i = 1; i < COMP_CWORD; i++)); do
        arg="${COMP_WORDS[i]}"
        if [[ $arg != -* ]]; then
            ((idx++))
            break
        fi
    done
    echo $idx
}

_complete_git_gone() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local opts="--dry-run"
    local worktrees="$(git worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p' | tail -n +2)"
    COMPREPLY=($(compgen -W "$opts $worktrees" -- $cur))
}
complete -F _complete_git_gone git-gone
_git_gone() { _complete_git_gone; }

_git_handoff_bash() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=()
    if [[ $cur == -* ]]; then
        COMPREPLY=($(compgen -W "--autostash" -- "$cur"))
    else
        COMPREPLY=($(compgen -A directory -S / -- "$cur"))
    fi
}
complete -F _git_handoff_bash -o nospace git-handoff

_git_handoff_zsh() {
    _alternative \
        'options:option:(--autostash)' \
        'directories:directory:_files -/'
}

if [ -n "${ZSH_VERSION:-}" ]; then
    command -v compdef >/dev/null 2>&1 && compdef _git_handoff_zsh git-handoff
fi

_complete_git_remote_checkout() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local opts="-h --help -r --rebase -t --track --no-track"
    local remotes=$(compgen -W "$REPO_REMOTES" -S /)
    COMPREPLY=($(compgen -W "$opts $remotes" -- $cur))
}
complete -F _complete_git_remote_checkout -o nospace git-remote-checkout

_complete_git_remote_dup() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local opts="-h --help --fetch --https --ssh --quiet"
    local remotes=""
    if [ "$(_comp_idx)" -eq 0 ]; then
        remotes="$(git remote)"
    else
        remotes="$REPO_REMOTES"
    fi
    COMPREPLY=($(compgen -W "$opts $remotes" -- $cur))
}
complete -F _complete_git_remote_dup git-remote-dup

_complete_git_remote_proto() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local opts="-h --help"
    local remotes="$(git remote)"
    COMPREPLY=($(compgen -W "$opts $remotes" -- $cur))
}
complete -F _complete_git_remote_proto git-remote-https
complete -F _complete_git_remote_proto git-remote-ssh

_complete_git_remote_tidy() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local opts="-h --help --no-branches --no-tags"
    local remotes="$(git remote)"
    COMPREPLY=($(compgen -W "$opts $remotes" -- $cur))
}
complete -F _complete_git_remote_tidy git-remote-tidy

_complete-repo-cd() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local prefix="${cur%%/*}"
    local root="$(repo-root 2>/dev/null)"
    local dirs=
    while IFS=" : " read -r path name; do
        if [[ "$cur" == "$name/"* ]]; then
            local suffix="${cur#"$name/"}"
            local dir=$(cd "$root/$path" 2>/dev/null && compgen -A directory -P $name/ -S / -- $suffix)
            dirs="$dirs $dir"
        else
            dirs="$dirs $name/"
        fi
    done < <(repo list -npr "^$prefix" 2>/dev/null)
    if [ -f ~/.rcd ]; then
        while read -r alias path; do
            if [[ "$cur" == "$alias/"* ]]; then
                local suffix="${cur#"$alias/"}"
                local dir=$(cd "$root/$path" 2>/dev/null && compgen -A directory -P $alias/ -S / -- $suffix)
                dirs="$dirs $dir"
            else
                dirs="$dirs $alias/"
            fi
        done < ~/.rcd
    fi
    COMPREPLY=($(compgen -W "$names $dirs" -- "$cur"))
}

_complete-repo-checkout() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help"
    local files=$(compgen -A file -- $cur)
    COMPREPLY+=($(compgen -W "$opts $files" -- "$cur"))
}

_complete-repo-fetch() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    local remotes="origin upstream $REPO_REMOTES"
    COMPREPLY+=($(compgen -W "$opts $names $remotes" -- "$cur"))
}

_complete-repo-forall() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="
-h --help
-r --regex
-i --inverse-regex
-g --groups
-c --command
-e --abort-on-errors
--ignore-missing
-p
-v --verbose
-j --jobs
"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    COMPREPLY=($(compgen -W "$opts $names" -- "$cur"))
}

_complete-repo-help() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help"
    COMPREPLY=($(compgen -W "$opts" -- "$cur"))
}

_complete-repo-ignore() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    COMPREPLY+=($(compgen -W "$opts $names" -- "$cur"))
}

_complete-repo-manifest() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help -o --output"
    COMPREPLY+=($(compgen -W "$opts" -- "$cur"))
}

_complete-repo-manifest-name() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local prev="${COMP_WORDS[COMP_CWORD-1]}"
    case "$prev" in
        -m|--manifest-name)
            local dirs=$(compgen -A directory -S / -- $cur)
            local files=$(compgen -A file -X '!*.xml' -- $cur)
            COMPREPLY+=($(compgen -W "$dirs $files" -- "$cur"))
            compopt -o nospace
            ;;
    esac
}

_complete-repo-init() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="
-h --help
-v --verbose
-q --quiet
-u --manifest-url
-b --manifest-branch
-c --current-branch
-m --manifest-name
--mirror
--reference
--dissociate
--depth
--partial-clone
--clone-filter
--archive
--submodules
-g --groups
-p --platform
--clone-bundle --no-clone-bundle
--no-tags
--repo-url
--repo-rev
--no-repo-verify
--config-name
"
    COMPREPLY=($(compgen -W "$opts" -- "$cur"))
    _complete-repo-manifest-name
}

_complete-repo-mirror() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help -j --jobs --sync --lfs"
    COMPREPLY=($(compgen -W "$opts" -- "$cur"))
}

_complete-repo-project() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help -v --verbose"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    COMPREPLY=($(compgen -W "$opts $names" -- "$cur"))
}

_complete-repo-sync() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="
-h --help
-f --force-broken
--fail-fast
--force-sync
--force-remove-dirty
-l --local-only
--no-manifest-update --nmu
-n --network-only
-d --detach
-c --current-branch
-v --verbose
-q --quiet
-j --jobs
-m --manifest-name
--clone-bundle --no-clone-bundle
-u --manifest-server-username
-p --manifest-server-password
--fetch-submodules
--no-tags
--optimized-fetch
--retry-fetches
--prune
--skip-hook
-s --smart-sync
-t --smart-tag
--no-repo-verify
"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    COMPREPLY=($(compgen -W "$opts $names" -- "$cur"))
    _complete-repo-manifest-name
}

_complete-repo-unignore() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local opts="-h --help"
    local names=$(repo list -r "^$cur" 2>/dev/null | sed "s/ : / /")
    COMPREPLY+=($(compgen -W "$opts $names" -- "$cur"))
}

complete -F _complete-repo-cd -o nospace repo-cd
complete -F _complete-repo-checkout repo-checkout
complete -F _complete-repo-help repo-clean
complete -F _complete-repo-project repo-diff
complete -F _complete-repo-fetch repo-fetch
complete -F _complete-repo-forall repo-forall
complete -F _complete-repo-ignore repo-ignore
complete -F _complete-repo-init repo-init
complete -F _complete-repo-manifest repo-manifest
complete -F _complete-repo-mirror repo-mirror
complete -F _complete-repo-project repo-lfs-fetch
complete -F _complete-repo-project repo-lfs-pull
complete -F _complete-repo-fetch repo-pull
complete -F _complete-repo-help repo-reset
complete -F _complete-repo-help repo-rev-parse
complete -F _complete-repo-project repo-status
complete -F _complete-repo-sync repo-sync
complete -F _complete-repo-unignore repo-unignore
