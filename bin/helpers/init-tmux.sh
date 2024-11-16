tmux splitw -d -v -- "cat <$INFO"

tmux pipe-pane -t "{bottom}" "cat >$DF_INFO_LOG"

exec 3>"$INFO"

"$DF_COMMANDS/$CURRENT_COMMAND" "$@"
tmux capture-pane -p -e -S - -E - >"$DF_LOG"

exec 3>&-
