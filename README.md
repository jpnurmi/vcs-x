# VCS X

Various version control system extensions for [Git](https://git-scm.com) and
[Repo](https://source.android.com/docs/setup/reference/repo) with auto-completion
for Bash and compact output suitable for large repo trees.

## Installation

```sh
$ git clone --recurse-submodules https://github.com/jpnurmi/vcs-x.git ~/.vcs-x
$ echo 'source ~/.vcs-x/vcs-x.sh' >> ~/.bashrc
```

## Environment

- `REPO_MANIFEST_URL`: remote repo URL
- `REPO_MIRROR_LOCATION`: local mirror path
- `REPO_REMOTES`: common remote names

## Usage

### `git-gone`

Fetches all remotes and deletes local branches whose upstream is gone.
Worktrees of gone branches are left alone unless their paths are given.
With `--dry-run`, prints the commands without fetching.

```sh
$ git gone
Fetching origin
Deleted branch foo (was 1234567).
Note: leaving worktree '/path/to/repo-bar' for gone branch 'bar' (specify its path to remove it).

$ git gone ../repo-bar
Fetching origin
Removed worktree '/path/to/repo-bar'.
Deleted branch bar (was 89abcde).
```

### `git-handoff`

Hands off the current branch between the main checkout and a worktree, and
changes directory to where the branch ends up. A new target path creates a
worktree. With `--autostash`, uncommitted changes are stashed and reapplied.

```sh
~/repo$ git-handoff ../repo-foo
Handed off 'foo' out to /path/to/repo-foo
~/repo-foo$ git-handoff ../repo
Handed off 'foo' into /path/to/repo
~/repo$ 
```

### `git-remote-dup`

Duplicates a Git remote. Commonly used remote names can be specified via the
`REPO_REMOTES` environment variable.

```sh
$ git remote -v
origin	git@github.com:jpnurmi/vcs-x.git (fetch)
origin	git@github.com:jpnurmi/vcs-x.git (push)

$ export REPO_REMOTES="foo bar"

$ git-remote-dup origin <TAB><TAB>
bar      foo      -h       --help   --https  --ssh

$ git-remote-dup origin foo
foo	git@github.com:foo/vcs-x.git (fetch)
foo	git@github.com:foo/vcs-x.git (push)
origin	git@github.com:jpnurmi/vcs-x.git (fetch)
origin	git@github.com:jpnurmi/vcs-x.git (push)

$ git-remote-dup --https origin bar
bar	https://github.com/bar/vcs-x.git (fetch)
bar	https://github.com/bar/vcs-x.git (push)
foo	git@github.com:foo/vcs-x.git (fetch)
foo	git@github.com:foo/vcs-x.git (push)
origin	git@github.com:jpnurmi/vcs-x.git (fetch)
origin	git@github.com:jpnurmi/vcs-x.git (push)
```

### `git-remote-https`, `git-remote-ssh`

Changes Git remote URLs to HTTPS or SSH.

```sh
$ git remote -v
origin	git@github.com:jpnurmi/vcs-x.git (fetch)
origin	git@github.com:jpnurmi/vcs-x.git (push)

$ git-remote-https origin
origin	https://github.com/jpnurmi/vcs-x.git (fetch)
origin	https://github.com/jpnurmi/vcs-x.git (push)

$ git-remote-ssh origin
origin	git@github.com:jpnurmi/vcs-x.git (fetch)
origin	git@github.com:jpnurmi/vcs-x.git (push)
```

### `git-remote-tidy`

Batch-deletes matching remote branches and tags.

```sh
$ git-remote-tidy origin f* bar
To github.com:jpnurmi/vcs-x.git
 - [deleted]         foo
 - [deleted]         bar
```

### `repo-cd`

Changes directory to the project or root.

```sh
$ repo-cd ark<TAB><TAB>
arkcompiler_ets_frontend     arkcompiler_runtime_core     arkui_ace_engine             arkui_advanced_ui_component  arkui_ui_appearance          
arkcompiler_ets_runtime      arkcompiler_toolchain        arkui_ace_engine_lite        arkui_napi                   arkui_ui_lite

$ repo-cd arkui_ace_engine
foundation/arkui/ace_engine$ repo-cd # repo root
```

### `repo-checkout`

Runs `git checkout` in all projects. Without an argument, checks out the branch
or revision specified for each project in the manifest.

```sh
$ repo-checkout
$ repo-rev-parse > sha1.txt
$ repo-checkout sha1.txt
```

### `repo-clean`

Runs `git clean` in all projects.

```sh
$ repo-clean -xdf
```

### `repo-diff`

Runs `git diff` in all/specified projects.

```sh
$ repo-diff
```

### `repo-forall`

Same as `repo forall` but with auto-completion:

```sh
$ repo-forall ark<TAB><TAB>
arkcompiler_ets_frontend     arkcompiler_runtime_core     arkui_ace_engine             arkui_advanced_ui_component  arkui_ui_appearance          
arkcompiler_ets_runtime      arkcompiler_toolchain        arkui_ace_engine_lite        arkui_napi                   arkui_ui_lite
```

### `repo-ignore`

Ignores files for `repo-status`.

```sh
$ repo-status
project some_project/                           (*** NO BRANCH ***)
 -m	package-lock.json
$ repo-ignore package-lock.json
$ repo-status
nothing to commit (working directory clean)
```

### `repo-init`

Same as `repo init` but with auto-completion, and existing groups are
preserved unless `-g/--groups` is given:

```sh
$ repo-init -<TAB><TAB>
--archive          --clone-filter     --dissociate       --help             --manifest-url     --no-tags          -q                 --repo-url         --verbose          
-b                 --config-name      -g                 -m                 --mirror           -p                 --quiet            --submodules       
-c                 --current-branch   --groups           --manifest-branch  --no-clone-bundle  --partial-clone    --reference        -u                 
--clone-bundle     --depth            -h                 --manifest-name    --no-repo-verify   --platform         --repo-rev         -v
```

### `repo-lfs-fetch`

Runs `git lfs fetch` in all/specified projects.

```sh
$ repo-lfs-fetch -j8
LFS fetch: 100% (487/487) vendor_unionman
```

```sh
$ repo-lfs-fetch ark
arkcompiler_ets_frontend     arkcompiler_runtime_core     arkui_ace_engine             arkui_advanced_ui_component  arkui_ui_appearance          
arkcompiler_ets_runtime      arkcompiler_toolchain        arkui_ace_engine_lite        arkui_napi                   arkui_ui_lite                

$ repo-lfs-fetch -v arkui_ace_engine arkui_napi
LFS fetch: 50% (1/2) arkui_ace_engine
...
LFS fetch: 100% (2/2) arkui_napi
...
```

### `repo-lfs-pull`

Runs `git lfs pull` in all/specified projects.

```sh
$ repo-lfs-pull -j8
LFS pull: 100% (487/487) vendor_unionman
```

```sh
$ repo-lfs-pull ark
arkcompiler_ets_frontend     arkcompiler_runtime_core     arkui_ace_engine             arkui_advanced_ui_component  arkui_ui_appearance          
arkcompiler_ets_runtime      arkcompiler_toolchain        arkui_ace_engine_lite        arkui_napi                   arkui_ui_lite                

$ repo-lfs-pull -v arkui_ace_engine arkui_napi
LFS pull: 50% (1/2) arkui_ace_engine
...
LFS pull: 100% (2/2) arkui_napi
...
```

### `repo-mirror`

Runs `repo-sync` and `repo-lfs-fetch` in `REPO_MIRROR_LOCATION`.

```sh
$ repo-mirror -j8
```

### `repo-reset`

Runs `git reset` in all projects.

```sh
$ repo-reset --hard
```

### `repo-rev-parse`

Runs `git rev-parse` for `HEAD`/ref in all projects.

```sh
$ repo-rev-parse > sha1.txt
$ repo-checkout sha1.txt
```

### `repo-status`

`repo status` for all/specified projects, including Git submodules.
With `-v`, also shows upstreams and clean projects without a branch.

```sh
$ repo-status sentry-native
project sentry-native/                          branch master
 -m	external/crashpad
        external/crashpad/                      (*** NO BRANCH ***)
 -m	util/misc/capture_context_linux.S
```

### `repo-sync`

`repo sync` with auto-completion, followed by recursive Git submodule
synchronization.

```sh
$ repo-sync -<TAB><TAB>
-c                          --fail-fast                 --help                      --manifest-name             --no-clone-bundle           --prune                     --smart-sync
--clone-bundle              --fetch-submodules          -j                          --manifest-server-password  --no-manifest-update        -q                          --smart-tag
--current-branch            --force-broken              --jobs                      --manifest-server-username  --no-repo-verify            --quiet                     -t
-d                          --force-remove-dirty        -l                          -n                          --no-tags                   --retry-fetches             -u
--detach                    --force-sync                --local-only                --network-only              --optimized-fetch           -s                          -v
-f                          -h                          -m                          --nmu                       -p                          --skip-hook                 --verbose
```

### `repo-unignore`

Unignores files for `repo-status`.

```sh
$ repo-status
nothing to commit (working directory clean)
$ repo-unignore package-lock.json
$ repo-status
project some_project/                           (*** NO BRANCH ***)
 -m	package-lock.json
```
