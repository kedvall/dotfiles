#!/bin/sh
# Copies the previous command and its output in the active pane to the clipboard (bound in config.toml).
# herdr keeps the shell's prompt marks (OSC 133) from Ghostty, so the output is found between the last two prompt
# lines instead: the lines starting with starship's ❯. The current, empty prompt reads back as a bare ❯ because
# trailing spaces are trimmed. Above each ❯ sits starship's status line with a blank line over it (add_newline), and
# both are stepped over. The copy starts at the command's own status line, so it reads as directory, branch and
# environment, then command, then output. Changing that prompt layout means updating the awk below.
# herdr returns at most the last 1000 rows whatever --lines asks for, so longer output has lost its prompt: awk then
# exits 2 and the rows it has are copied, cut short.
output=$("$HERDR_BIN_PATH" pane read "$HERDR_ACTIVE_PANE_ID" --source recent-unwrapped --lines 100000 | awk '
  /^❯( |$)/ { prev = last; last = NR }
  { line[NR] = $0 }
  END {
    if (!last) exit 1
    start = 1
    if (prev) {
      start = prev
      while (start > 1 && line[start - 1] != "") start--
    }
    end = last - 1
    while (end > prev && line[end] != "") end--
    while (end > prev && line[end] ~ /^[[:space:]]*$/) end--
    for (i = start; i <= end; i++) print line[i]
    exit prev ? 0 : 2
  }')
status=$?

notify() {
  osascript -e "display notification \"$1\" with title \"Copy last output\""
}

case $status in
  0) printf '%s\n' "$output" | pbcopy ;;
  2) printf '%s\n' "$output" | pbcopy
     notify "Output too long for herdr to read whole: copied its end only" ;;
  *) notify "No prompt found: clipboard left unchanged" ;;
esac
