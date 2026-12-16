#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause
#
# Fail if a commit in the given revision range has no Signed-off-by line
# from its author.

set -eu

if [ $# -ne 1 ]; then
	echo "usage: $0 <revision-range>" >&2
	exit 2
fi

# A separate assignment, so that an invalid range stops the script.
commits=$(git rev-list "$1")

status=0
for commit in $commits; do
	author=$(git log -1 --format='%an <%ae>' "$commit")
	if ! git log -1 --format='%(trailers:key=Signed-off-by,valueonly)' \
		"$commit" | grep -qxF "$author"; then
		printf '%s: no Signed-off-by: %s\n' \
			"$(git log -1 --format='%h ("%s")' "$commit")" \
			"$author" >&2
		status=1
	fi
done
exit $status
