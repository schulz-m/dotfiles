#!/bin/bash

# GIT Helpers
function git_notrack {
	git for-each-ref --format='%(if:equals=[gone])%(upstream:track)%(then)%(refname:short)%(end)' refs/heads | grep .
}

function git_clean {
	git fetch origin
	git remote prune origin
	local current="$(git rev-parse --show-toplevel)"
	# Remove linked worktrees whose branch is gone from origin or was never pushed.
	# Never-pushed branches themselves are kept; dirty worktrees are refused by git.
	git for-each-ref --format='%(refname:short)|%(worktreepath)|%(upstream)|%(upstream:track)' refs/heads |
	while IFS='|' read -r branch wt upstream track; do
		if [ -n "$wt" ] && [ "$wt" != "$current" ] && { [ -z "$upstream" ] || [ "$track" = "[gone]" ]; }; then
			echo "Removing worktree $wt ($branch)"
			git worktree remove "$wt"
		fi
	done
	git worktree prune
	if ! git_notrack >/dev/null; then
		echo "No branches found to clean"
	else
		echo "Deleting dead branches: $(git_notrack | tr '\n' ' ')"
		git_notrack | xargs git branch -D
	fi
}

export GITAWAREPROMPT=${SCRIPT_DIR}/git-aware-prompt
source "${GITAWAREPROMPT}/main.sh"

alias git_tree='git log --graph --oneline --all --decorate'
alias git_submodule_update='git submodule update --init --recursive && git submodule update --recursive'