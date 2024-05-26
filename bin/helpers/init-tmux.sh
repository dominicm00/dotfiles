tmux splitw -d -v -- "cat <$INFO"

exec 3>"$INFO"

"$DF_COMMANDS/$CURRENT_COMMAND" "$@"
tmux capture-pane -p -e -S - -E - >"$DF_LOG"

exec 3>@-
