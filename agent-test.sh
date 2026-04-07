#!/bin/bash
target="$1"
tag="${2:-}"            # opcional: tag a aplicar
cmd="puppet agent -t"
[ -n "$tag" ] && cmd="$cmd --tags $tag"
bolt command run "$cmd; ec=\$?; [ \$ec -eq 0 ] || [ \$ec -eq 2 ] && exit 0 || exit \$ec"  -t "$target"

# si queremos debug, añadimos --log-level debug