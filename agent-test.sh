bolt command run 'puppet agent -t; ec=$?; [ $ec -eq 0 ] || [ $ec -eq 2 ] && exit 0 || exit $ec' --log-level debug -t 10.0.9.15
