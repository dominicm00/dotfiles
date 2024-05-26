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
