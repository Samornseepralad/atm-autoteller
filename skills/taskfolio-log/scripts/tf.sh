#!/bin/bash
# Run a JS file inside the open Taskfolio page and print the result.
# Looks in Google Chrome first, then in a cmux browser surface whose title or URL matches.
# usage: tf.sh <file.js> [url-substring, default skilllane-taskfolio]   (escape non-ASCII as \uXXXX inside the JS file)
u="${2:-skilllane-taskfolio}"
r=$(osascript -l JavaScript -e "
const app=Application('Google Chrome');
const js=$(python3 -c 'import json,sys;print(json.dumps(open(sys.argv[1]).read()))' "$1");
let r='NO TASKFOLIO TAB';
if(app.running()){for(const w of app.windows()){const t=w.tabs().find(t=>t.url().includes('$u'));if(t){r=t.execute({javascript:js});break;}}}
r" 2>&1)
if [ "$r" = "NO TASKFOLIO TAB" ] && command -v cmux >/dev/null; then
  s=$(cmux tree 2>/dev/null | grep '\[browser\]' | grep -i "${u#skilllane-}" | grep -o 'surface:[0-9]*' | head -1)
  if [ -n "$s" ]; then
    r=$(cmux browser --surface "$s" eval "$(cat "$1")" 2>&1) || r="NO TASKFOLIO TAB (cmux $s: $r)"
    case "$r" in *"not a browser"*) r="NO TASKFOLIO TAB (cmux $s: $r)";; esac
  fi
fi
printf '%s\n' "$r"
