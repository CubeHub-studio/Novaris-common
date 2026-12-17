#!/bin/sh
if [ -n "${BASH_VERSION:-}" ]; then
    if [ "$(id -u)" -eq 0 ] || id -nG "$USER" 2>/dev/null | grep -qw sudo; then
        NOVARIS_ACCOUNT_TYPE=Admin
    else
        NOVARIS_ACCOUNT_TYPE=User
    fi
    export NOVARIS_ACCOUNT_TYPE
    PS1='\u@'${NOVARIS_ACCOUNT_TYPE}'-$ '
    sudo() {
        if [ "${1:-}" = shutdown ]; then
            echo "Novaris is shutting down. Returning to Termux..."
            exit 0
        fi
        command sudo "$@"
    }
    export -f sudo
fi
