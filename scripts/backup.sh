#!/usr/bin/env bash

# if [ "$#" -ne 1 ]; then
#     echo "Usage: $0 <phone|laptop>"
#     exit 1
# fi
#
# input="$1"
#
# if [ "$input" = "phone" ]; then
#   target=0
# elif [ "$input" = "laptop" ]; then
#   target=1
# else
#   echo "No match: input is '$input'. Should be phone or laptop"
#   exit 2
# fi
#

notify-send "Backup in progress..." -w -t 5000 --icon=$HOME/.config/dunst/images/backup.png

# Directories to backup
BACKUP_DIRS=(
    "/home/mia/Documents/" "/home/mia/Desktop/" "/home/mia/Downloads/" "/home/mia/Pictures/"
)

udisksctl mount -b /dev/disk/by-uuid/e3934e46-fb1f-48d8-ba60-5684e99186d8 

BACKUP_DEST="/run/media/mia/e3934e46-fb1f-48d8-ba60-5684e99186d8"
DATE=$(date +'%Y-%m-%d_%H-%M-%S')

# Create the backup directory if it doesn't exist
mkdir -p "$BACKUP_DEST"

# Loop through each directory and create a tar.gz backup
for DIR in "${BACKUP_DIRS[@]}"; do
    # Remove slashes from directory names for filename
    DIR_NAME=$(basename "$DIR")
    TAR_FILE="${BACKUP_DEST}/${DIR_NAME}_backup_${DATE}.tar.gz"
    
    sudo tar -czf "$TAR_FILE" "$DIR";
done

udisksctl unmount -b /dev/disk/by-uuid/e3934e46-fb1f-48d8-ba60-5684e99186d8

notify-send "Backup Done!" -w -t 0 --icon=$HOME/.config/dunst/images/backup.png
