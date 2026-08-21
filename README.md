<div align="center">

<img src="assets/icon/icon.png" width="92" alt="mininotes logo" />

# mininotes

**a tiny terminal-flavored notebook for people who live in the shell**

`offline-first` · `no accounts` · `no cloud` · `just text`

[![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-3DF08A)](#getting-started)
[![License: MIT](https://img.shields.io/badge/license-MIT-3DF08A)](LICENSE)
[![Maintainer](https://img.shields.io/badge/maintainer-%40temidayoxyz-181717?logo=github&logoColor=white)](https://github.com/temidayoxyz)

</div>

---

mininotes treats your notes like files in a terminal. Browse them in an `ls`-style
list, filter with a live `grep` bar, and write in a distraction-free monospace
editor that autosaves as you type. If you think in `grep`, live in JetBrains Mono,
and consider a blinking cursor home décor — this is your notes app.

<p>
<img src="screenshots/launch.png" width="260" alt="launch screen" />
<img src="screenshots/notes-list.png" width="260" alt="notes list" />
<img src="screenshots/editor.png" width="260" alt="editor" />
</p>

## features

| | |
|---|---|
| **`$ ls ~/notes`** | numbered, file-style note list — pinned notes float to the top (`▲`) |
| **`$ grep -i`** | live filtering across titles and bodies, with a terminal-red *no matches found* state |
| **`$ nano`** | distraction-free monospace editor — title, body, autosave (600 ms debounce), save-time indicator |
| **developer keys** | toolbar above the keyboard: `TAB` `{}` `()` `[]` `<>` `""` `''` `` `` `` `- ` `# ` `> ` `=>` `|` — bracket pairs wrap the current selection |
| **status bar** | live line / character / word counts and a `✓ saved HH:MM:SS` indicator |
| **`$ rm`** | delete with a terminal-style confirm dialog and a 5-second **UNDO** toast |
| **pin · copy · share** | `▲` pin notes, copy to clipboard, native share sheet |
| **offline-first** | notes persist on-device as JSON — zero network, zero accounts, zero telemetry |
| **CRT aesthetic** | phosphor green on near-black, scanlines, blinking block cursor, zero rounded corners |

## built with

- [Flutter](https://flutter.dev) 3.41 / Dart — one codebase, native performance on Android & iOS
- [shared_preferences](https://pub.dev/packages/shared_preferences) — local JSON persistence
- [share_plus](https://pub.dev/packages/share_plus) — native share sheet
- [JetBrains Mono](https://www.jetbrains.com/lp/mono/) — bundled, four styles

## getting started

Prerequisites: the [Flutter SDK](https://docs.flutter.dev/get-started/install) and
an Android emulator/device or the iOS Simulator (macOS required for iOS builds).

```bash
git clone https://github.com/temidayoxyz/mininotes.git
cd mininotes
flutter pub get
flutter run                     # launches on your device / emulator
```

```bash
flutter analyze                 # static analysis
flutter test                    # widget tests
flutter build apk --release     # Android release APK
flutter build ios               # iOS (requires macOS + Xcode)
```

## project structure

```
lib/
├── main.dart                   # app entry + CRT scanline overlay
├── theme.dart                  # terminal palette & typography
├── models/note.dart            # Note model, slug filenames, counts
├── store/notes_store.dart      # ChangeNotifier + JSON persistence
├── screens/
│   ├── home_screen.dart        # ls-style list, grep bar, actions sheet
│   └── editor_screen.dart      # autosave editor, key toolbar, status bar
└── widgets/term.dart           # blinking cursor, scanline painter
```

## design notes

- **Data** lives in a single JSON blob behind a `ChangeNotifier`; every screen
  subscribes, so saves, deletes, pins and undos render instantly everywhere.
- **Deleting is two-step** (`rm` confirm + undoable) because terminals forgive,
  and so should notes apps.
- **Empty states speak shell**: a fresh install greets you with an ASCII box,
  a blinking cursor and a tappable `$ touch new_note.md`.

## roadmap

- [ ] markdown preview (`$ cat`)
- [ ] amber phosphor & paper-white themes
- [ ] bulk export / import (`$ tar`)
- [ ] home-screen widget
- [ ] syntax highlighting inside notes

## license

MIT © [Temidayo XYZ](https://github.com/temidayoxyz) — see [LICENSE](LICENSE).
