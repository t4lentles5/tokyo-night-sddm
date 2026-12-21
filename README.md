<h2 align="center">🗼 Tokyo Night SDDM 🗼</h2>

<p align="center">
A sleek, modern, and reactive SDDM theme tailored for the <a href="https://github.com/t4lentles5/minflair"><b>Minflair</b></a> desktop environment, featuring dynamic color scheme and wallpaper synchronization.
</p>

---

## Login screen

The clock and date sit at the center of the wallpaper. Move the pointer, click or start typing to reveal the password field. The first keystroke goes straight into the field. After 12 seconds of inactivity the greeter clears the password and returns to the clock.

- With multiple accounts, click the avatar or username to switch users. Changing accounts clears the password.
- The current desktop session appears below the password. Open the selector to switch sessions when more than one is available.
- Use the power menu to suspend, restart or shut down. Select the same action twice within four seconds to confirm.
- Press Escape to clear the password.

## Minflair integration

Quickshell exports the palette, wallpaper and public display preferences to `/var/tmp/sddm-theme/`. The greeter reads `colorscheme.json`, `wallpaper.png` and `settings_prefs.json` when it starts. Animated wallpapers use a still frame. The greeter uses SDDM accounts and does not need access to private Quickshell settings.

For local, system and cached GitHub photos, Quickshell exports a public 192 × 192 circular thumbnail to `/var/tmp/minflair-avatar-<username>.png` using the selected crop. The greeter never requests the GitHub image or credentials over the network. The greeter falls back to the account icon or an initial if the thumbnail is unavailable.

The QML interface is installed separately. After editing the theme, preview the checkout with `sddm-greeter --test-mode --theme "$PWD"` using the Qt 5 greeter. Copy the tested theme to the directory selected by SDDM to deploy changes.

## 📦 Dependencies

Ensure the following Qt 5 packages are installed on your system:

- `qt5-quickcontrols2`
- `qt5-graphicaleffects`
- `qt5-svg`

On Arch Linux:

```sh
sudo pacman -S qt5-quickcontrols2 qt5-graphicaleffects qt5-svg
```

---

## ⚙️ Configuration (`theme.conf`)

Main customization options available in `theme.conf`:

| Setting                  | Description                                             | Default                   |
| :----------------------- | :------------------------------------------------------ | :------------------------ |
| `Background`             | Fallback wallpaper path relative to theme root          | `"Backgrounds/win11.png"` |
| `Font`                   | UI font family (must be accessible to X11/root)         | `"Geist"`                 |
| `MainColor`              | Primary accent color fallback                           | `"#7aa2f7"`               |
| `BackgroundColor`        | Background color fallback                               | `"#16161e"`               |
| `HourFormat`             | Hour format (`"hh:mm AP"` for 12h or `"HH:mm"` for 24h) | `"HH:mm"`                 |
| `DateFormat`             | Date format used by the clock (`Qt.formatDate` syntax)  | `"dddd, d MMMM"`          |
| `ForceHideSystemButtons` | Completely hide power menu                              | `"false"`                 |

---

## 📜 License

[GNU Lesser General Public License v3.0](LICENSE)
