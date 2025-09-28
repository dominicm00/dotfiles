user_confirmation () {
    default_prompt="Continue?"
    prompt=${1:-$default_prompt}
    confirmed=2

    printf "%s [y/N]: " "$prompt"

    while [ $confirmed == 2 ]; do
        read -r option
        case $option in
            [yY] ) confirmed=0 ;;
            [nN] ) confirmed=1 ;;
        esac

        if [ $confirmed == 2 ]; then
            printf "Please enter [y/N]: "
        fi
    done

    return $confirmed
}

# Some commands put text in stderr that isn't a true error.
# This helper lets us filter them out and put them back into stdout.
filter_errors () {
    grep_args=()

    while [ "$1" != '--' ]; do
        if [ -z "$1" ]; then
            echo "${Red}filter_errors failed to parse arguments${NC}" 1>&2
            exit 1
        fi

        grep_args+=(-e "$1"); shift
    done

    shift # remove -- separator

    pipe=$(mktemp --dry-run "$DF_WORKDIR/error-pipe.XXXXXXX")
    mkfifo "$pipe" || exit 1

    tee >(grep "${grep_args[@]}") \
        >(grep --invert-match "${grep_args[@]}" 1>&2) \
        >/dev/null \
        <"$pipe" &

    # Run command, redirecting stderr to pipe
    "$@" 2>"$pipe"

    # Cleanup
    rm "$pipe"
}

command_exists () {
    command -v $1 > /dev/null
}

normalize_path_args() {
    local out=() a
    for a in "$@"; do
        if [ -e "$a" ]; then
            out+=("$(realpath -e "$a")")
        else
            out+=("$a")
        fi
    done
    echo "${out[@]}"
}
