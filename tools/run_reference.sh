#!/bin/sh
# Run a Jsonnet interpreter on generated programs, one process at a time.
#
#   run_reference.sh INTERPRETER DIRECTORY ANSWERS
#
# DIRECTORY has the programs. ANSWERS is a directory, which this script makes:
# the output of a program goes to NAME.out and its errors to NAME.err.
# The external variables are those of JsonnetGeneratedProgram.
set -eu
[ $# -eq 3 ] || { sed -n '2,8s/^# \{0,1\}//p' "$0" >&2; exit 2; }
interpreter=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
mkdir -p "$3"
answers=$(cd "$3" && pwd)
cd "$2"
for program in *.jsonnet; do
    name=${program%.jsonnet}
    if "$interpreter" --ext-str stage=production --ext-code size=3 "$program" \
        > "$answers/$name.out" 2> "$answers/$name.err"; then :; else
        status=$?
        # 1 is an error of the program. Anything else is a crash or a wrong command.
        [ $status -eq 1 ] || { echo "$program: exit status $status" >&2; exit 1; }
    fi
done
