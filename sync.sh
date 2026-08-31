#!/bin/bash
export LC_NUMERIC=C
DIR="${1:-.}"
shopt -s nullglob

for FILE in "$DIR"/*.mp3; do
  BASENAME=$(basename "$FILE")
  TITLE=$(ffprobe -v quiet -show_entries format_tags=title -of default=nw=1:nk=1 "$FILE")
  ARTIST=$(ffprobe -v quiet -show_entries format_tags=artist -of default=nw=1:nk=1 "$FILE")
  ALBUM=$(ffprobe -v quiet -show_entries format_tags=album -of default=nw=1:nk=1 "$FILE")
  DURATION_SEC=$(ffprobe -v quiet -show_entries format=duration -of default=nw=1:nk=1 "$FILE")
  TRACKNUM=$(ffprobe -v quiet -show_entries format_tags=track -of default=nw=1:nk=1 "$FILE")

  TITLE=${TITLE:-"${BASENAME%.*}"}
  TRACKNUM="${TRACKNUM%%/*}"

  DURATION=$(awk -v d="$DURATION_SEC" 'BEGIN{printf "%.0f", d}')

  echo "Sending: $TRACKNUM - $TITLE by $ARTIST (${DURATION}s)"
  mtp-sendtr -t "$TITLE" -a "$ARTIST" -l "$ALBUM" -d "$DURATION" -n "$TRACKNUM" -q "$FILE" "/Music/$BASENAME"
done