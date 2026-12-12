#!/usr/bin/env bash
# Leak scan for a package that is about to be sent to a maintainer.
# Usage: bash leak_scan.sh <directory-or-.tar> <terms-file>
#   terms-file: one fixed string per line (user name, project folder, host name, account, home path).
# Reports (1) cache and build folders that should not ship, (2) every file, of any type
# (binary included, grep -a), that contains a term, (3) for a tar, the same checks on its
# listing and on the extracted content. Exit 1 when anything is found, 0 when clean.
# Reading the listing yourself before upload is still the final check.
set -u
src=${1:?directory or .tar}; terms=${2:?terms file}
bs='\'; src=${src//"$bs"//}; terms=${terms//"$bs"//}   # accept Windows backslashes
[ -s "$terms" ] || { echo "terms file empty or missing" >&2; exit 2; }
work=""
if [ -f "$src" ]; then
  work=$(mktemp -d); tar --force-local -xf "$src" -C "$work" 2>/dev/null || { echo "cannot extract $src" >&2; exit 2; }
  listing=$(tar --force-local -tf "$src"); root=$work
else
  [ -d "$src" ] || { echo "not a file or directory: $src" >&2; exit 2; }
  root=$src; listing=$(cd "$root" && find . -print)
fi
bad=0
caches=$(printf '%s\n' "$listing" | grep -E '(^|/)(__pycache__|\.ipynb_checkpoints|\.git|\.Rproj\.user|\.venv)(/|$)|\.pyc$|\.RData$|\.Rhistory$')
if [ -n "$caches" ]; then echo "== caches or history that should not ship:"; printf '%s\n' "$caches" | head -20; bad=1; fi
hits=$(grep -rlaF -f "$terms" "$root" 2>/dev/null)
if [ -n "$hits" ]; then echo "== files containing a term (any file type):"; printf '%s\n' "${hits//"$root"\//}" | head -50; bad=1; fi
names=$(printf '%s\n' "$listing" | grep -F -f "$terms")
if [ -n "$names" ]; then echo "== file names containing a term:"; printf '%s\n' "$names" | head -20; bad=1; fi
[ -n "$work" ] && rm -rf "$work"
[ "$bad" -eq 0 ] && echo "clean: no caches, no term found in $(printf '%s\n' "$listing" | wc -l) entries"
exit $bad
