# zen-mp3-sync

macOS has no native MTP support (unlike Windows or most Linux desktops via GVFS), so plugging in a Creative Zen doesn't
just give you a mounted drive. GUI tools like OpenMTP can copy files onto the device, but they don't write the MTP
object properties (title, artist, duration, etc.) that the Zen's on-device library database relies on - so transferred
tracks show up on disk but never appear in the player's Music menu.

This uses two separate tools together:

- **`libmtp`** (specifically its `mtp-sendtr` command) does the actual transfer - it speaks MTP properly and writes the
  track's metadata into the device's database as part of sending the file.
- **`ffmpeg`** (specifically `ffprobe`) is only used to *read* the existing ID3 tags already embedded in each MP3, so
  the script can pass them to `mtp-sendtr` automatically instead of typing them in by hand.

## Requirements

```bash
brew install libmtp ffmpeg
```

## Usage

#### Verify the Zen is detected

```bash
mtp-detect
```

#### Transfer MP3s to the Zen

```bash
./synch.sh /path/to/album/folder
```

Loops over every `.mp3` and in the given folder (defaults to the current directory), reads
title/artist/album/duration/track number from each file's tags, and sends it to `/Music/` on the device with that
metadata attached.

## Notes / quirks

- **Duration passed to `-d` is in seconds**, matching `mtp-sendtr`'s usage text. Internally, `sendtr.c` multiplies this
  by 1000 itself before storing it (the underlying `LIBMTP_track_struct.duration` field is milliseconds) - so pass plain
  seconds, don't pre-convert, or durations end up 1,000,000x too long.
- **Track numbers** are stripped of a trailing `/total` (e.g. `5/12` - `5`), since some taggers write it that way.
- **Locale-sensitive systems** (e.g. non-US number formats using `,` as a decimal separator) need `LC_NUMERIC=C` set, or
  `printf`/`bc` will choke on the decimal point - the script sets this itself.
- Audio-only (uses `mtp-sendtr`, not the generic `mtp-sendfile`). Other formats like WAV, WMA, or FLAC would need adding
  to the glob - libmtp should auto-detect those codecs too, but they're untested here.
- Destination path (`/Music/`) is a Creative Zen convention - other MTP devices may expect something different.

## Scope

Built and tested against a 2007 Creative Zen (2/4/8/16/32GB model). Should work on other libmtp-recognized MTP audio
players with minimal changes, but the `/Music/` destination is Zen-specific.

## Misc

```bash
for i in *.m4a; do ffmpeg -i "$i" -c:a libmp3lame -q:a 2 "${i%.*}.mp3"; done
```

Loops over every `.m4a` in the current directory and converts to `.mp3`. 