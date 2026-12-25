# Documentation

## Use
1. Choose an image, paste one from the clipboard, or drop a file on the window.
2. Tick the prefix box if you need `data:image/...;base64,` before the text.
3. Copy the text, or save it as `<image name>-base64img.txt`.

The text box shows the first 20,000 characters of long texts. Copy and Save as always use the full text.
A pasted image is converted to PNG. A file is encoded as it is, without any change.

## Settings
| Setting | Effect | Default |
|---|---|---|
| Minimize after copying or saving | Minimizes to the tray, or to the taskbar when the tray option is off | off |
| Minimize to the system tray | The minimized window goes to the notification area | on |
| Minimize the window (taskbar) | Only without the tray option: minimizes to the taskbar after copying or saving | off |
| Close the app after the main action starts | Closes the app after copying or saving | off |

## Data folder
`Base64-PoshverterData`, next to the program.

| Item | Content |
|---|---|
| `config.json` | Settings |
| `Base64-Poshverter.ico` | Program icon, used by the shortcuts. Written at startup from the copy built into the script. |
| `lang\`, `themes\` | Installed languages and themes |
| `.base\` (inside both) | Original copies used for updates. Do not edit. |
| `remote.json` | Cached list of the files available on GitHub |

## Languages and themes
- Only English and the Base64-Poshverter theme are built in. The internal code of this theme is `dark`; the classic dark theme is `dark-classic`.
- Add one for everybody: push `lang/xx.json` or `themes/xx.json` to the `main` branch, then use the refresh button in Settings.
- Add one locally: drop the JSON file in the data folder.
- New text: add the key to the English block in the script and to every `lang/*.json`.
- Updates keep the values you edited.

## Icon
The source file is `docs/img/Base64-Poshverter.ico`, used to compile the `.exe`. The same icon is built into the script (`$AppIconBase64`): update both when you change it.

## Release
1. Increase `$Version`.
2. Create a GitHub release tagged `vX.Y.Z`.
3. Attach `Base64-Poshverter.ps1` and/or `Base64-Poshverter.exe`.
4. Optional: attach `<file>.sha256`.

The repository must be public, and its main branch must be named `main`.
