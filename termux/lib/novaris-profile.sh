#!/bin/sh
# Novaris interactive Bash profile.
if [ -n "${BASH_VERSION:-}" ]; then
    if [ "$(id -u)" -eq 0 ] || id -nG 2>/dev/null | tr ' ' '\n' | grep -qx sudo; then
        NOVARIS_ACCOUNT_TYPE=Admin
    else
        NOVARIS_ACCOUNT_TYPE=User
    fi
    export NOVARIS_ACCOUNT_TYPE
    PS1='\\u@'${NOVARIS_ACCOUNT_TYPE}'-$ '

    sudo() {
        case "${1:-}" in
            shutdown|poweroff|halt)
                echo "Novaris is shutting down. Returning to Termux..."
                exit 0
                ;;
            reboot)
                echo "Restarting the Novaris shell..."
                exec /bin/bash --login
                ;;
            *)
                command sudo "$@"
                ;;
        esac
    }
    export -f sudo
fi
