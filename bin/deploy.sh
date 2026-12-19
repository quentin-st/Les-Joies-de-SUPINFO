#!/bin/bash

set -euo pipefail
cd "$(dirname "$0")/.."

APP_ENV=prod
export APP_ENV

git pull --ff-only


# Permissions
function set_acl() {
    # set ACL on var folder if necessary
    CURRENT_USER=`whoami`
    FOLDER="$1"
    ACL=`getfacl "$FOLDER" | grep -E "($CURRENT_USER|www-data):..x$" -ic`
    if [[ "$ACL" != 4 ]]; then
        echo "setting missing ACLs on $FOLDER"
        setfacl -R -m u:www-data:rwX -m u:"$CURRENT_USER":rwX "$FOLDER" && \
        setfacl -dR -m u:www-data:rwX -m u:"$CURRENT_USER":rwX "$FOLDER"
    fi
}
set_acl "var"

# composer
composer --ansi -n install --no-dev --optimize-autoloader

source "${NVM_DIR:-$HOME/.nvm}/nvm.sh"
nvm install
npm ci
npm run build
