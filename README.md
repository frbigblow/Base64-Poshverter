![Base64-Poshverter](docs/img/presentation.png)

# Base64-Poshverter

Image to base64 converter for Windows 10 / 11, in a single PowerShell 5.1 script.

## Features
- Open, paste or drop an image: PNG, JPG, GIF, BMP or ICO
- Preview, dimensions, image size and base64 size
- Copy the full base64 text or save it as `.txt`
- Optional `data:image/...;base64,` prefix, ready for HTML and CSS
- Optional: minimize the window after copying or saving (off by default)
- First launch installer, autostart, shortcuts, tray icon
- 9 languages: English, French, German, Spanish, Italian, Portuguese, Russian, Japanese, Chinese
- 3 themes: Base64-Poshverter (dark and lime), Dark, Light
- Update check and automatic update from GitHub releases
- No administrator rights needed

## Run
```powershell
powershell -ExecutionPolicy Bypass -STA -File .\Base64-Poshverter.ps1
```

English and the Base64-Poshverter theme are built in. The other languages and themes are downloaded from this repository when you pick them in Settings.

## Compile (optional)
```powershell
Install-Module ps2exe -Scope CurrentUser
Invoke-ps2exe .\Base64-Poshverter.ps1 .\Base64-Poshverter.exe -noConsole -STA -iconFile .\docs\img\Base64-Poshverter.ico -title 'Base64-Poshverter' -product 'Base64-Poshverter' -company 'FrBigBlow' -version '1.0.0.0' -copyright '(c) 2026 FrBigBlow'
```

See [docs/DOCUMENTATION.md](docs/DOCUMENTATION.md).
