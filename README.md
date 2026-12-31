# XTPlayer
XTPlayer is a cross platform TCode media player. 
![Main window](/main.jpg)

## Headless server and Smart Session

See [Docker and standalone server setup](docker/README.md) for a private web player with persistent settings.

In the web library, select a folder or filter, then open **Smart Session**. Set a target duration, maximum clip length and start/end intensity. Preview the queue before starting. The percentages rank available scripted sections by linear actions per minute. They do not change device settings. Each video appears at most once. Empty five-second windows separate runs and runs shorter than 15 seconds are excluded. The preview reports a shorter total if the selection runs out.

Use the browser player. Next advances a clip, End session stops playback, and choosing a different video leaves the session. Playback uses normal media changes and seeks, so buffering can add time. The planner uses readable main or embedded stroke tracks in .funscript files. ZIP-only scripts and external playback are unsupported.

For source builds apply `git -C ../XTEngine apply "$PWD/patches/xtengine-web-library.patch"` to a clean XTEngine Development checkout from the XTPlayer root before building the web bundle and engine. Test the planner from XTEngine/src/wwwsrc with `node --test tests/*.test.mjs` (Node 22.18+).

## Features: 
    * Sync VR/2d/audio/stand alone funscripts with any robot that runs under the TCode standard V2 or V3 
    * Load a folder with videos for easy access.
    * Built in funscript to TCode conversion
    * Load any funscript with any video
    * Customize the player looks via an "easy" CSS like syntax.
    * Add psuedo random motion to TCode's other axis' via the current funscript pos
    * Control the app and TCode devices with a gamepad
    * Sync with DeoVR/HereSphere and Whirligig VR meadia players
    * Built in web server for viewing media collection with a variaty of devices.
    * And much more
    
## Installing from [release package](https://github.com/jcfain/XTPlayer/releases/latest) or [Nightly](https://github.com/jcfain/XTPlayer/releases/tag/nightly)
      1. Grab the latest release package for your OS from the release section on this page. https://github.com/jcfain/XTPlayer/releases/latest.
      3. Run the application (See any special notes for your OS below).
      4. Choose at least one path to the media/funscripts to add.
      5. The application will scan the directory and all subdirectories for media and their funscripts then start generating thumbnails. This can take sometime on first startup depending on how many files you have.

### Windows
Extract the zip to a place where your user has permissions to and run the executable.

### MacOS
The DMG is ad-hoc signed (no Apple Developer account). You need to bypass apples walled garden for the app to run. This should only be required to first run and with any updates.
     ```
     xattr -d com.apple.quarantine /Applications/XTPlayer.app
     ```

### Linux: Appimage
The appimage requires some dependencies installed before running. Most of these probably come with the default installations on most desktops but if not or you run it on a bare minimum system such as an lxc in proxmox like me, here are the stepp I had to take to run XTPlayer headless on a proxmox Debian 13 lxc. 
Steps 1 and 2 will get the appimage running. Step 3 is required for thumb generation. Steps 4 and 5 are required for hardware transcoding and need to be customized foir your system
1. Enable fuse in the lxc options
2. If required, install dependencies.
     ```
     apt install -y fuse libva libgl1 libegl1 libfreetype6 libfontconfig1 libgpg-error0
     ```
3. for thumb generation, desktop media playback and transcoding
     ```
     apt install -y libva2 libva-drm2 libva-x11-2 libsoundio2
     ```
4. Make sure your system gpu drivers are installed to properly do hardware transcoding, otherwise CPU encoding will be used and may be slow depending on your system and the media.
Drivers for my intel A380 GPU (lxc gpu passthrough also needed)
     ```
     apt install -y mesa-va-drivers intel-media-va-driver i965-va-driver intel-gpu-tools
     ```

### Linux: Flatpak

A self-contained Flatpak build (x86_64 and aarch64) is published alongside each release. It bundles Qt6, an AV1-capable FFmpeg, and the web UI, and runs on the standard `org.freedesktop.Platform` base (downloaded from Flathub on first install).

1. [Install Flatpak](https://docs.flatpak.org/en/latest/getting-started.html) if you don't already have it.
2. Download the `XTPlayer-<version>-Linux-<arch>.flatpak` asset for your architecture from the [release](https://github.com/jcfain/XTPlayer/releases/latest) page.
3. Install it:
   ```
   flatpak install XTPlayer-<version>-Linux-x86_64.flatpak
   ```
   (most desktop file managers will also let you double-click the `.flatpak` file.)
4. Launch **XTPlayer** from your app menu (app id `io.github.jcfain.XTPlayer`).

## System requirements

Minimum OS for each build (all 64-bit):

| Platform | Minimum OS | Notes |
|----------|-----------|-------|
| Windows x86_64 | Windows 10 (version 1903+) or Windows 11 | |
| macOS (universal) | macOS 14.4 (Sonoma) or later | Runs on both Intel (x86_64) and Apple Silicon (arm64); the bundled Qt 6.12 dylibs are built for 14.4, which is the app's true floor |
| Linux x86_64 (AppImage) | glibc 2.39+ (Ubuntu 24.04+ / Debian 13+) | libva | The AppImage bundles the build host's system libraries (built on Ubuntu 24.04) but not glibc itself, so the target needs a matching-or-newer glibc |
| Linux aarch64 (ARM64, AppImage) | glibc 2.39+ (Ubuntu 24.04+ / Debian 13+) | libva |  Same note, on ARM64 hardware |

The **Flatpak** is self-contained: it runs on the `org.freedesktop.Platform` base (pulled from Flathub on install), which bundles its own glibc and system libraries, so the glibc requirement above does **not** apply. It only needs [Flatpak](https://docs.flatpak.org/en/latest/getting-started.html) installed (plus a one-time download of the base from Flathub).

(Building from source with Qt 6.12 needs only glibc 2.34+ on Linux.)

## Web library

Choose **Folders** and open a creator or tier to see every matching video below it. Each folder tile shows a preview and the number of matching videos, including nested folders. Switch off **Include subfolders** to see direct files only. **All media** returns to the full grid. Use **−** and **+** to adjust thumbnail size.

The thumbnail badge shows **linear actions per active minute** for the default script. Each stroke-axis action counts once. The average includes every five-second section containing at least one linear action and skips empty sections. For example, a minute at 60 actions/min, two minutes of silence and a minute at 240 actions/min give **150/min**.

The badge shifts continuously from blue through teal, green, gold, orange, red and magenta to purple at 280/min. Under 30 active seconds the badge is gray because a short burst can give a misleading rate. Hover for the action count and active time.

The top toolbar keeps the library in view. During external playback, open **Player** for controls or **Similar** for suggestions. On narrower screens, **•••** reveals the extra tools.

The bottom **↑90%** button sends a single Home command with linear set to 90% of its live range. Other axes use their normal Home targets. The original Home button is unchanged. Check your device orientation before use. Pause playback first if you want the position to hold, since subsequent script commands can override it.

**Similar** uses shared tags (rarer tags count more), shared title words and the creator field. It shuffles groups of ten and fills in with random picks when fewer than ten videos match.

### Favorite motion profiles and smart shuffle

Open **Menu → Profiles** and star the profiles you use. Tap the toolbar **★** to cycle in the order you starred them. Favorites are saved in this browser for this server address. The shortcut disappears when none of the starred profiles are available.

Open a folder, leave **Include subfolders** on and tap **Shuffle**. Each round visits the current filtered selection without repeats and avoids recent picks at the start of the next round. The next shuffled video button skips ahead. The history lasts for this browser session.

### Run alongside another XTPlayer instance

On Windows, extract to a fresh directory. This build automatically uses **web-library** under `%LOCALAPPDATA%\cUrbSide prOd\XTEngine\profiles`. It keeps its own settings, library metadata, generated thumbnails and backups. On first launch it copies settings from a local settings.json or settings.ini beside the executable, otherwise from the current user's XTEngine registry settings. It never writes the copy back to that source. Restore any missing profiles before the first launch. With existing settings the new web port starts at 8091 (8092 if the source used 8091). For example, open `http://127.0.0.1:8091` after enabling the web server. If both servers require passwords, use different browser profiles or hostnames to keep cookies separate.

The backups folder keeps the original import and the ten most recent startup snapshots. Before loading an existing profile the app checks channel data and verifies a fresh backup. If verification fails it stops. To roll back, close the app, save a copy of settings.ini and copy a known-good backup to settings.ini in that same profile. Check the motion limits before reconnecting hardware. Settings backups can contain private information.

For a separate named profile, set `XTPLAYER_PROFILE` before launch. A new custom profile starts clean. For example, in PowerShell use `$env:XTPLAYER_PROFILE = "web-preview"`. On Linux use:

```sh
export XTPLAYER_PROFILE=web-preview
./XTPlayer --add-media-folder "/path/to/videos"
./XTPlayer --web-server-port 8091
./XTPlayer --server
```

## CI builds (GitHub Actions)
* **Nightly** — built on check in (and on demand via the Actions "Run workflow" button) from `Development` (XTEngine `Development`). Published to the rolling [`nightly` release](https://github.com/jcfain/XTPlayer/releases/tag/nightly).
* **Release** — built from `main` (XTEngine `main`) whenever a `v*` tag is pushed (`git tag v0.6.10 && git push origin v0.6.10`).
* Artifacts: Linux x86_64 + aarch64 AppImages, Windows x86_64 zip, macOS universal (arm64 + x86_64) DMG. All bundle an AV1-capable FFmpeg build (dav1d/aom + hwaccel)
* CI applies `patches/xtengine-web-library.patch` to XTEngine before building the engine and its Angular web bundle.

## Building from source

XTPlayer and XTEngine should be sibling checkouts. From the XTPlayer checkout, run `git -C ../XTEngine apply ../XTPlayer/patches/xtengine-web-library.patch` before building. The patch was developed against XTEngine commit `4165b991b208d15b06147618138461857c11058c`. Build the web bundle with `npm ci` and `npm run build -- --configuration production` in XTEngine/src/wwwsrc, then copy the contents of dist/xtp-web/browser into XTEngine/src/www.

     1. Download and install the following apps
          *  QT Creator Community Open source edition: https://www.qt.io/download 
             During installation, make sure to get Qt 6.11. with the aditional libraries: HTTP Server, Serial port, Speech, Connectivity, MultiMedia, Image formats, Wayland(Linux) and WebSockets.
     2. Required libraries needed:
          * https://github.com/pumphaus/qtgamepadlegacy
               * You can make/makeinstall or open CMakeLists.txt in Qt creator and build. Then open the build dir and execute "make install". Make sure to build release if you dont plan to debug it. 
                 You can also manually copy the folders ./bin, ./include etc to the Qt directory of the same names.
      You may need to check the XTEngine.pro and XTPlayer.pro build files for specific library directories. See the win32 section for windows.
      If you have trouble building these I added a couple files in the "dependencies" directory of this repo for reminders.
      3. Clone/download XTPlayer https://github.com/jcfain/XTPlayer/ and XTEngine https://github.com/jcfain/XTEngine/ source into the same directory.
      4. Open the XTEngine and XTPlayer projects in Qt Creator
      5. Select XTPlayer click Projects on the rightside then Dependencies and select XTEngine and check sync.
      6. Select the "Build" item under "Desktop Qt 6.11" and change the Build directory to "path to"/git/XTPlayer/build-release 
      7. Do the same for XTEngine but set it to "path to"git/XTEngine/build-release.
      8. Do the same for the debug build if you want to build debug.
      9. You should be able to build now.
