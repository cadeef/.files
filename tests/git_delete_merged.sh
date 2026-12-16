#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export HOME="$sandbox/home"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
export GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME/.files/bin" "$sandbox/stubs"
cp "$repo_dir/dots/.gitconfig" "$GIT_CONFIG_GLOBAL"
cp "$repo_dir/bin/git-delete-merged" "$HOME/.files/bin/"

# Use a local bare remote and a default branch other than main.
git init --quiet --bare --initial-branch=trunk "$sandbox/origin"
git clone --quiet "$sandbox/origin" "$sandbox/repo" 2>/dev/null
cd "$sandbox/repo"
git config user.name 'Test User'
git config user.email 'user@example.com'
git commit --quiet --allow-empty -m base
git branch retained-in-worktree
git worktree add --quiet "$sandbox/other-worktree" retained-in-worktree
git branch merged
git branch main
git tag merged
git branch open-pr
git branch remote-ahead
git switch --quiet -c squash-pr
git commit --quiet --allow-empty -m 'Feature commit'
feature_tip=$(git rev-parse HEAD)
git branch updated-after-pr
git push --quiet origin HEAD:remote-ahead
git switch --quiet updated-after-pr
git commit --quiet --allow-empty -m 'Extra work after the PR'
git switch --quiet trunk
git commit --quiet --allow-empty -m 'Squash merge'
merge_tip=$(git rev-parse HEAD)
git push --quiet origin trunk
git switch --quiet -c current HEAD^

# Stub only the GitHub identity of origin and return PR rows without using the network.
dm_real_git=$(command -v git)
export dm_real_git feature_tip merge_tip
cat > "$sandbox/stubs/git" <<'EOF'
#!/usr/bin/env bash
if [[ $* == 'remote get-url origin' ]]; then
    printf '%s\n' https://github.com/test/dm.git
else
    exec "$dm_real_git" "$@"
fi
EOF
cat > "$sandbox/stubs/gh" <<'EOF'
#!/usr/bin/env bash
set -eu
[[ $1 == api && $4 == repos/test/dm/pulls ]] || exit 2
case " $* " in
    *' head=test:squash-pr '*)
        printf 'Test/DM\tclosed\t%s\ttrunk\t%s\n' "$feature_tip" "$merge_tip" ;;
    *' head=test:updated-after-pr '*)
        printf 'test/dm\tclosed\t%s\ttrunk\t%s\n' "$feature_tip" "$merge_tip" ;;
    *' head=test:open-pr '*)
        printf 'test/dm\topen\t%s\ttrunk\t-\n' "$feature_tip" ;;
esac
[[ $* != *"head=test:${fail_branch:-none} "* ]]
EOF

# A Git alias can pick up macOS's Bash 3.2 even when the test runner uses Homebrew Bash.
cat > "$sandbox/stubs/bash" <<'EOF'
#!/bin/sh
exec /bin/bash "$@"
EOF
chmod +x "$sandbox/stubs/"{git,gh,bash}
export PATH="$sandbox/stubs:$PATH"
# Git prepends its exec path for aliases, so keep the stub ahead of the real git there.
export GIT_EXEC_PATH="$sandbox/stubs"

# A preview finds both forms of merge even with a stale current branch, but keeps both refs.
output=$(git dm --dry-run)
[[ $output == *'Would delete merged'* && $output == *'Would delete squash-pr'* ]]
git show-ref --verify --quiet refs/heads/merged
git show-ref --verify --quiet refs/heads/squash-pr

# A PR lookup failure leaves the full cleanup unapplied even after a candidate was found.
if fail_branch=updated-after-pr git dm; then
    printf 'Expected the failed PR check to abort cleanup\n' >&2
    exit 1
fi
git show-ref --verify --quiet refs/heads/merged
git show-ref --verify --quiet refs/heads/squash-pr

# Delete exactly the proven local branches. Keep the ambiguous tag and all remote heads.
git dm
[[ $(git for-each-ref --format='%(refname:lstrip=2)' refs/heads) == \
    $'current\nmain\nopen-pr\nremote-ahead\nretained-in-worktree\ntrunk\nupdated-after-pr' ]]
git show-ref --verify --quiet refs/tags/merged
git ls-remote --exit-code origin refs/heads/remote-ahead >/dev/null
