#!/bin/bash
# Compare the installed files that are not code with the source files of the same name.
# Usage: cmpfiles.sh PACKAGE-DIR...   (extracted original packages; run from match/)
for p in "$@"; do
  echo "$(basename "$p")"
  (cd "$p" && find . -type f) | sort | while read -r f; do
    head -c 4 "$p/$f" | grep -q ELF && continue
    b=$(basename "$f"); hit=; near=
    while read -r c; do
      if cmp -s "$p/$f" "$c"; then hit=$c; break; fi
      near="$near $c"
    done < <(find .. -path ../match -prune -o -type f -name "$b*" -print)
    if [ -n "$hit" ]; then echo "  same    $f = $hit"; else echo "  DIFFERS $f:${near:- no source file}"; fi
  done
done
