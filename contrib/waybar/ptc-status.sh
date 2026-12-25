#!/usr/bin/env bash
# Prints the ptc pomodoro and the current task as JSON for a waybar custom module ("return-type":
# "json"). The text is empty, which hides the module, when there is nothing to show.
# PTC_WAYBAR_MAX_TASK (default 30) is the longest task name shown. Requires jq.
# Classes for style.css: work, short_break, long_break, idle, plus paused or waiting.
file="${PTC_STATUS_FILE:-${XDG_RUNTIME_DIR:-/tmp}/ptc-status.json}"

hidden='{"text": ""}'
if ! command -v jq >/dev/null; then
  echo '{"text": "🍅 jq not found", "class": ["error"]}'
  exit 0
fi
if [ ! -r "$file" ]; then
  echo "$hidden"
  exit 0
fi

# @html escapes the task name, since waybar reads the text and the tooltip as Pango markup.
jq -c --unbuffered --arg max "${PTC_WAYBAR_MAX_TASK:-30}" '
  def pad: tostring | if length < 2 then "0" + . else . end;
  def mmss: "\(. / 60 | floor | pad):\(. % 60 | pad)";
  def clock:
    if . >= 3600 then "\(. / 3600 | floor):\(. % 3600 | mmss)" else mmss end;
  def cut($n): if length > $n then .[:$n - 1] + "…" else . end;

  (now | floor) as $now
  | {work: "Focus", short_break: "Break", long_break: "Long break"}[.state // ""] as $label
  | .current_task as $task
  | ($task.text // "" | gsub("[\\n\\r\\t]"; " ")) as $name
  | (.ends_at != null and (.paused or .waiting | not)) as $counting
  | (if .state == "idle" and .idle_since != null then
       # Idle after a break that finished by itself; a plain idle has no idle_since: hidden.
       {text: "🍅 Idle for \([0, $now - .idle_since] | max | clock)", class: ["idle"]}
     elif $label == null then
       null # off or plain idle
     elif $counting and $now > .ends_at + 5 then
       null # a running phase far past its end means ptc died without saying goodbye
     else
       (if $counting then [0, .ends_at - $now] | max else .remaining_seconds // 0 end) as $left
       | (if .paused then " (paused)" elif .waiting then " (ready)" else "" end) as $suffix
       | (if $name == "" then "" else " · " + ($name | cut($max | tonumber) | @html) end) as $shown
       | {
           text: "🍅 \($label) \($left | mmss)\($suffix)\($shown)",
           class: ([.state] + (if .paused then ["paused"] else [] end)
                            + (if .waiting then ["waiting"] else [] end)),
         }
     end) as $out
  | if $out == null then {text: ""}
    else $out + {
      tooltip: (
        (if $name == "" then ""
         else "\($name | @html)\nTask: \($task.completed_pomodoros)/\($task.estimated_pomodoros) pomodoros\n" end)
        + "Completed pomodoros: \(.completed_pomodoros // 0)"
      )
    } end
' "$file" 2>/dev/null || echo "$hidden"
