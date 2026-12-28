# Capy Desktop · Simplified Chinese Language Pack

[简体中文](README.md) | English

A Simplified Chinese language pack for the [Capy](https://capy.ai) desktop client. It translates interface text at runtime using a local dictionary, without modifying the application itself, your account data, or any functionality.

The translations have been reviewed and hand-polished for consistent terminology and natural Chinese phrasing, rather than left as literal machine output.

> Currently built for **Capy Desktop 0.14.1.0**. New text added in later versions can be contributed to the dictionary.

## Features

- **Runtime translation**: a lightweight injected script translates interface text without touching application code or data
- **Natural wording**: about 15,000 entries reviewed and polished to read like native Chinese instead of machine translation
- **Large coverage**: about 15,000 English–Chinese entries and 46 dynamic translation rules for counts, durations, limits, and similar patterns
- **Tracks live UI changes**: a `MutationObserver` translates newly opened menus, dialogs, and toasts automatically
- **Skips content areas safely**: chat messages, code blocks, terminals, editors, and input fields are left untouched
- **No network requests**: the dictionary is loaded locally; nothing is sent or uploaded
- **One-step install and uninstall**: common installation paths are detected automatically; re-run the installer after a Capy update to restore Chinese UI

## Requirements

- Windows 10 / Windows 11 (x64)
- Capy Desktop **0.14.1.0** installed (default location: `%LOCALAPPDATA%\Programs\Capy`)

## Install

1. Make sure Capy Desktop is installed.
2. Double-click `安装汉化.bat` (or run `install.ps1` in PowerShell).
3. Right-click the Capy tray icon and choose **Quit**, then reopen Capy.
4. The interface switches to Simplified Chinese.

If Capy is running during installation, the script will warn you; fully quit and reopen Capy afterward.

## Uninstall

Double-click `卸载汉化.bat` (or run `uninstall.ps1`) and reopen Capy to restore the English interface.

The uninstaller removes the injected script tag and copied language-pack files, and cleans up the local `backup/` folder. It still works after Capy updates.

## After a Capy update

Capy updates overwrite the renderer page, so the interface returns to English. Run `安装汉化.bat` again to restore Chinese.

## Files

| File | Description |
| --- | --- |
| `capy-zh.js` | Runtime translation script (only translates displayed UI text; does not alter app behavior) |
| `capy-zh-dict.json` | English–Chinese dictionary and dynamic translation rules |
| `install.ps1` / `安装汉化.bat` | Install or re-apply the language pack after an update |
| `uninstall.ps1` / `卸载汉化.bat` | Remove the language pack and restore the English interface |
| `backup/` | Original renderer page backup created during installation (ignored by `.gitignore`) |

## How it works

1. `install.ps1` inserts `<script src="/capy-zh.js"></script>` into the Capy renderer's `_shell.html` and copies `capy-zh.js` and `capy-zh-dict.json` into the renderer directory.
2. `capy-zh.js` loads the dictionary, scans text nodes and attributes such as `placeholder`, `title`, and `aria-label`, and replaces matching strings with Chinese.
3. A `MutationObserver` handles newly added UI elements; unmatched text is cached to avoid repeated lookups.
4. Code blocks, terminals, chat editors, and input fields are skipped so user content is never translated.

## Contributing

If something is missing or reads awkwardly, edit `capy-zh-dict.json` and open a pull request:

- **Static strings**: add `"English source": "中文译文"` to `dict`. The key must match the text shown in the UI; extra whitespace is normalized automatically.
- **Dynamic strings with numbers**: add a regex rule to `rules`, for example:
  ```json
  { "p": "(\\d+)\\s+files?", "r": "$1 个文件" }
  ```
  `p` is the pattern (anchored automatically), and `r` is the replacement.
- Keep brand names, commands, variable names, and code paths in English.
- Validate the JSON before submitting:
  ```bash
  node -e "JSON.parse(require('fs').readFileSync('capy-zh-dict.json','utf8'))"
  ```

## Notes and limitations

- Applies only to the Capy desktop client installed on this machine; it never modifies cloud data.
- Chat messages, code, terminal output, and file contents are not translated.
- Translation is exact-match based, so newly added English text in later Capy versions may remain untranslated.
- If an entry causes problems, replace its value with the original English text or open an issue.

## License

[MIT](LICENSE)
