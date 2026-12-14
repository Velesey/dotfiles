#!/bin/sh
# Space d «Запустить игру» of a Unity project (run in the project or a folder in it): its Unity editor open → to front
# and Play (Cmd-P, which stops a running game too); not open → the editor of ProjectVersion.txt opens the project
d=$PWD
while [ "$d" != / ] && [ ! -f "$d/ProjectSettings/ProjectVersion.txt" ]; do d=$(dirname "$d"); done
[ "$d" = / ] && { echo "Not in a Unity project: $PWD"; exit 1; }

# the editor's own process, not its import workers (-batchMode); shortcut: a project path with spaces won't match
pid=$(ps -axwwo pid=,command= | awk -v p="$d" 'tolower($0) ~ /contents\/macos\/unity / && tolower($0) !~ / -batchmode/ {
  for (i = 3; i < NF; i++) if (tolower($i) == "-projectpath" && $(i + 1) == p) { print $1; exit } }')
if [ -n "$pid" ]; then
  # System Events needs Accessibility for VimR, as Space P's window switch does
  osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $pid) to true" \
    -e 'delay 0.3' -e 'tell application "System Events" to keystroke "p" using command down' && echo "Play: $d"
  exit
fi

v=$(sed -n 's/^m_EditorVersion: //p' "$d/ProjectSettings/ProjectVersion.txt")
app=/Applications/Unity/Hub/Editor/$v/Unity.app
[ -d "$app" ] || { echo "No Unity $v: install it in Unity Hub"; exit 1; }
open -na "$app" --args -projectPath "$d" && echo "Unity $v opens $d; once it has loaded, run this again to Play"
