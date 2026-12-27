# NovaeMawaqit

Prayer times for the [Caelestia shell](https://github.com/caelestia-dots/shell):
a sidebar card with a live countdown to the next prayer, Hijri and Gregorian
dates, prayer notifications, and optional azan playback.

A visual and functional port of the Noctalia `ycf/mawaqit` community plugin
([source](https://github.com/noctalia-dev/community-plugins/tree/main/mawaqit)),
restyled with Caelestia theme tokens so it follows the active colour scheme
automatically.

This repository contains the Mawaqit extension that runs in the shell sidebar,
plus scripts to install and uninstall it.

## Layout

```
mawaqit/
  MawaqitCard.qml       Sidebar card (theme-aware, settings UI, fold/collapse)
  MawaqitService.qml    Singleton: Aladhan fetch, countdown, Hijri date,
                        notifications (Toaster), azan playback (paplay/pw-cat)
  mawaqit.json.example  Config template
install.sh              Installs the files, config, and sidebar/service patches
uninstall.sh            Removes the extension and restores patched files
```

## Requirements

- Caelestia shell installed and working
- `python3`
- Internet now and then: times are fetched from
  [AlAdhan](https://aladhan.com/prayer-times-api) and cached
- `paplay` or `pw-cat` only if you enable azan playback

## Install

```bash
git clone https://github.com/mostafazahra-0x0/NovaeMawaqit.git
cd NovaeMawaqit
./install.sh
```

Then restart/reload the shell and open the sidebar.

The installer uses `~/.config/quickshell/caelestia` (Caelestia's documented
user-level config). If that copy does not exist, it seeds it from
`/etc/xdg/quickshell/caelestia`. It then installs `MawaqitCard.qml` and
`MawaqitService.qml`, creates `~/.config/caelestia/mawaqit.json` if missing,
and patches:

- `modules/ServiceLoader.qml` — starts `MawaqitService` at shell init
- `modules/sidebar/Content.qml` — places `MawaqitCard` at the top of the sidebar

Patched files are backed up as `*.mawaqit-bak`. The installer is idempotent;
re-running it after a shell update re-applies the patches safely.

**While the user shell copy exists, system shell updates do not apply to it.**
To pick up a shell update, remove `~/.config/quickshell/caelestia` (only if
you have no other local changes there) and run `./install.sh` again.

## Settings

Edit `~/.config/caelestia/mawaqit.json`, or click the gear icon in the card
header. Changes apply live and are written back to the file.

| Key | Default | Description |
|---|---|---|
| `city` / `country` | `London` / `UK` | Location (English names, or 2-letter country code) |
| `method` | `3` (MWL) | Calculation method id (`4` = Umm al-Qura, `99` = custom angles) |
| `fajrAngle` / `ishaAngle` | `""` | Custom angles, used with `method: "99"` |
| `school` | `0` | `0` = Shafi/Maliki/Hanbali, `1` = Hanafi (Asr) |
| `hijriDayOffset` | `0` | Shift Hijri day by −1/0/+1 for local moon sighting |
| `twelveHourFormat` | `false` | `5:23 AM` style instead of 24-hour |
| `showNotifications` | `true` | Toast on each prayer time |
| `playAzan` | `false` | Play azan audio on each prayer time |
| `azanPath` | `~/.config/caelestia/mawaqit-azan.mp3` | Audio file |
| `tune` + `tuneFajr…tuneIsha` | `false` / `0` | Per-prayer minute offsets |
| `fontFamily` | `""` | Latin font family for the card (empty = theme font) |
| `arabicFontFamily` | `""` | Arabic font family (empty = same as above) |
| `collapsed` | `false` | Collapse the card to a header-only row |

## Behaviour

- Monthly `calendarByCity` fetch from `api.aladhan.com` with single-day
  fallback, bounded retry backoff, and an on-disk cache reused across restarts.
- Separate next-day Fajr fetch so the countdown keeps working after Isha.
- "Now" window for the first 5 minutes of each prayer; Jumu'ah label on
  Fridays; Sunrise shown display-only; Imsak row during Ramadan.
- Azan via `paplay` or `pw-cat`; a stop button appears on the card while
  playing. No audio file is bundled — point `azanPath` at your own.
- Hijri date and times come from AlAdhan and may differ from your official
  calendar. Check them against it.

## Uninstall

```bash
./uninstall.sh
```

Then restart the shell. If the installer created
`~/.config/quickshell/caelestia`, that copy is removed. Otherwise only the
Mawaqit files are removed and the patched shell files are restored from
backup. Your settings in `~/.config/caelestia/mawaqit.json` are kept.

## Credits

[novae](https://github.com/novae-dots/shell),
[caelestia](https://github.com/caelestia-dots/shell),
[AlAdhan](https://aladhan.com),
[Noctalia Mawaqit plugin](https://github.com/noctalia-dev/community-plugins/tree/main/mawaqit).

## License

GPL-3.0
