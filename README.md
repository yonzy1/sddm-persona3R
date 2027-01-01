# Persona 3 Reload - SDDM Theme 

Animated SDDM theme inspired by **Persona 3 Reload**, built for Qt 6 (`sddm-greeter-qt6`).

![Preview](preview.png)

## Features
- Live date, clock & Moon phase HUD
- Keyboard shortcuts: `Enter` (Login), `Tab` / `F2` (Session), `F1` (User), `Esc` (Clear / Cancel)

## Dependencies (Arch Linux)
```bash
sudo pacman -S sddm qt6-multimedia qt6-multimedia-ffmpeg
```

## Install
```bash
git clone https://github.com/yonzy1/sddm-persona3R.git
cd sddm-persona3R
chmod +x install.sh

# Install system-wide (writes /etc/sddm.conf.d/zz-persona3-reload.conf)
./install.sh
```

## Configuration (`theme.conf`)
- `playIntro=false` - skip the intro and loop `loop.mp4` immediately
- `uiIntroTriggerMs=1050` - delay (ms) before the menu slides in during the intro
- `showBubblesOverVideo=true` - enable subtle ambient bubbles over the video
- `fontFamily` / `monoFontFamily` - customize fonts (or place custom fonts inside `fonts/`)
