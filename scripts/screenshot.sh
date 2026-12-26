#!/run/current-system/sw/bin/bash

geometry=$(slurp "$@") || exit 0
grim -g "$geometry" -t ppm - | satty --filename - --copy-command=wl-copy --disable-notifications --early-exit &
