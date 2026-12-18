#!/bin/sh
# Rebuilds wordpress-paste.html from index.html: everything the post needs and
# nothing a page already has. Drops the doctype, <html>, <head>, <title> and
# <body> wrappers — WordPress supplies those — and keeps the two stylesheet
# links, the <style> block, the four top-level <div>s and the three <script>s.
# Run it again after any edit to index.html.
set -e
cd "$(dirname "$0")"
awk '
  /^<\/head>$/ { inhead = 0 }
  /^<body>$/   { inbody = 1; next }
  /^<\/body>$/ { inbody = 0 }
  NR == 7      { inhead = 1 }
  inhead || inbody { print }
' index.html > wordpress-paste.html
# WordPress rewrites a bare ampersand in post content as a numeric character
# reference, which inside a script is six literal characters and a syntax
# error. One of those stops the whole piece. Refuse to build a paste that
# carries one.
amps=$(awk '/^<script>$/{f=1;next} /^<\/script>$/{f=0} f' wordpress-paste.html | tr -cd '&' | wc -c | tr -d ' ')
if [ "$amps" != "0" ]; then
  echo "REFUSING: $amps ampersand(s) in the inline script - see the note at the top of it" >&2
  exit 1
fi
echo "wordpress-paste.html — $(wc -l < wordpress-paste.html) lines, $(wc -c < wordpress-paste.html) bytes"
