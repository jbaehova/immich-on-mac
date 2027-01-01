# immich-on-mac

[![install on a clean Mac](https://github.com/jbaehova/immich-on-mac/actions/workflows/install.yml/badge.svg)](https://github.com/jbaehova/immich-on-mac/actions/workflows/install.yml)

Turns a Mac with Apple silicon into a photo NAS: it runs [Immich](https://immich.app) directly, with no Docker and no
virtual machine.

The phone apps are the official ones from the App Store and Google Play. They connect to this server as to any other.

**This is not an official Immich project.** Immich supports Docker on Linux only. Do not send problems from here to Immich.

[한국어](README.md)

## What you need

- A Mac with Apple silicon (M1 or later). Tested on macOS 15 and 27
- [Homebrew](https://brew.sh)
- About 6 GB for the programs, and room for the previews

## Install

```sh
git clone https://github.com/jbaehova/immich-on-mac.git
cd immich-on-mac
bin/immich-on-mac install
```

It asks a few questions. Pressing Enter takes the default.

1. **Where everything goes** (default `~/immich-on-mac-data`). The programs, the database and the previews. The internal disk
   is the better place.
2. **A folder of photos you already have** (default: none). Immich only reads it and never changes it. You can drag a folder
   from Finder into the terminal window.
3. **Where uploaded photos go** (default: in the install folder). Give a folder on an external disk to keep them there.
4. **Use it from other devices in your home** (default: yes). Needed for the phone app.
5. **Start before anybody logs in** (default: no). Yes asks for the admin password once.

At the end it shows a summary and asks once more. The install takes 5 to 10 minutes.

When it is done it prints the address and what to do next. It speaks Korean when the Mac has Korean among its languages;
put `IMMICH_ON_MAC_LANG=en` in front to force English.

After the install, `immich-on-mac` can be typed in any folder. The install folder is remembered, so `--dir` is not needed.

With options, nothing is asked and the defaults differ a little: add `--lan` to reach it from other devices in your home.

## Connect a phone

1. Open the web address and make the first account. Until you do, anybody who can open the page can become the administrator.
2. Install the Immich app and put `http://your-mac:2283` in as the server address. `immich-on-mac check` prints the address.
3. Turn on backup in the app and the phone's photos start coming in.

If other devices in your home cannot open it, run `immich-on-mac set network home`.

## Show photos you already have

Photos already on the Mac or on an external disk go in as an **external library**. Immich only reads those files; it never
changes or deletes them.

```sh
immich-on-mac add-photos ~/Pictures/family
```

Then, in the web page, go to **Administration, External Libraries, Create Library**, put the same folder in as an
**import path**, and press **Scan**.

**Leave watch off.** With it, unplugging a disk can send the photos on it to the trash. The folder is read again every hour
instead.

## Defaults, and how to change them

```sh
immich-on-mac settings
```

Every setting with its value now, its default, one line on what it means, which file it lives in, and the command to change it.

| Setting | Default here | The Immich default | Change |
| --- | --- | --- | --- |
| `port` | 2283 | same | `set port 2383` |
| `network` | only this Mac | same | `set network home` / `set network mac` |
| `start` | when you log in | same | `set start boot` / `set start login` |
| `video-copies` | no copies | a copy when needed | `set video-copies on` / `off` / `all` |
| `scan` | every hour | once a day | `set scan daily` / `hourly` / `"*/10 * * * *"` |
| `photos` | none | not applicable | `add-photos <folder>` / `remove-photos <folder>` |
| `uploads` | in the install folder | not applicable | `move-uploads <folder>` |

After a `set`, Immich starts again by itself.

**The two places where this differs from Immich**

- **No converted copies of videos.** Immich normally keeps a converted copy of every video. An iPhone MOV gets a copy about
  as large as the original, because of its audio format, and that fills the disk quickly. iPhones and Macs play the original
  as it is. A browser on another device may not show HEVC video; `set video-copies on` puts it back.
- **Photo folders are read every hour** instead of once a day.

Both live in `config.env` as official `IMMICH_CONFIG_` environment variables, so the web page shows them as **locked**, next to
the name of the variable. To set them in the web page instead, delete the line from `config.env` and run `immich-on-mac stop`
and then `immich-on-mac start`. Any other Immich setting can be fixed the same way; the names are in the Immich documentation
under environment-variables.

## What to check when a Mac is a NAS

```sh
immich-on-mac check
```

It only reads. A command that would change something is printed, never run.

- Whether the four parts run and the web page answers
- **Sleep.** A sleeping Mac cannot be reached from a phone (`sudo pmset -a sleep 0`)
- **Coming back after a power cut** (`sudo pmset -a autorestart 1`)
- **FileVault.** With it on, the disk stays locked after a restart until somebody logs in, so Immich does not start
- Whether the photo folders can really be read, and whether the last scan stopped
- Free disk space, a newer version, and the address for the phone

## From outside your home

**Do not put it straight on the internet.** In the Immich 4.0.1 code there is nothing that stops somebody from trying
passwords over and over. Behind a domain and HTTPS, anybody can keep guessing.

A VPN such as [Tailscale](https://tailscale.com) is the better answer. Install it on the Mac and the phone, log in, and you
reach your home from anywhere. No router settings, no certificates.

If you must use a domain, put something like Caddy in front for HTTPS, knowing the risk above. This project does not help
with that part.

## Good to know

- **A file you move or rename** is a new photo for Immich. It loses its albums and its favorite mark. Put files in order
  first, make albums after.
- **Deleting a photo of a `photos` folder in the app** does not delete the file. It comes back with the next scan.
- **Update the server when the app asks for it.** The app and the server must have the same version, but for the last number.
  A new Immich version works here only after this repository points at it.
- The server cannot reach the internet, so it does not tell you about new versions. `immich-on-mac check` does.
- **Uploads on an external disk:** when that disk is not connected, Immich does not start. The free space Immich shows is the
  one of the install folder.
- **Models.** The standard Immich models are used. Another model chosen in the settings does not work, because the machine
  learning part cannot reach the internet to get it.
- **Before an update** a copy of the database goes to `backups` in the install folder. There is no command to go back.
- FUTO Backups does not work: it needs a program that is only in the Docker image.
- Videos are converted by the processor, not by the video hardware.

## Commands

| Command | What it does |
| --- | --- |
| `install` | install and start. With no options it asks a few questions |
| `settings` | every setting with its value, its default, what it means and how to change it |
| `set <name> <value>` | change a setting and start again |
| `add-photos <folder>`, `remove-photos <folder>` | add and remove a folder that is only read |
| `check` | look for what is easy to miss when a Mac is used as a NAS |
| `status`, `stop`, `start` | show, stop and start |
| `update` | get the newest version of this repository and move Immich to it |
| `move-uploads <folder>` | move the uploaded photos to another folder or disk |
| `admin <command>` | a command of [immich-admin](https://docs.immich.app/administration/server-commands), for example `admin reset-admin-password` |
| `uninstall` | remove the programs. Photos and the database stay, unless you add `--delete-data` |

To install in one go, without questions, give options: `--dir`, `--photos`, `--uploads`, `--port`, `--lan`, `--boot`,
`--user`, `--yes`. Typing `immich-on-mac` alone prints the whole list.

## Update

```sh
immich-on-mac update
```

It gets the newest version of this repository and, when that names a newer Immich, puts that version together and swaps it in.
A copy of the database is written first. With the same version it only refreshes the program files.

## How it works

The server is the one from the official Immich image, file for file. Only what does not fit macOS is changed, and all of it is
in [lib/patch.mjs](lib/patch.mjs):

- **Library scan.** Immich 4 cannot read subfolders on macOS and moves the photos in them to its trash
  ([walkrs#104](https://github.com/immich-app/walkrs/issues/104)). Here the scan reads them.
- **A disk that is not connected or goes away during a scan, or a folder that cannot be read,** stops the scan. The original
  takes those photos for deleted.
- **File names.** macOS often stores Korean and accents as separate letters. Search finds them here.
- **Database backup** uses the PostgreSQL programs of Homebrew.
- **Machine learning** runs on the Neural Engine.

The list is kept as short as possible so that Immich updates are easy to follow. When a new Immich version changes one of
those places, the install stops and the version that runs stays untouched.

The image library is built from the Immich source on your Mac. Node.js and ffmpeg are the builds that Immich names in its own
lock file. PostgreSQL, Valkey and the rest come from Homebrew.

All four parts run in the macOS sandbox. They connect only to each other: not to the internet, not to your home network, not
to other programs on this Mac. They cannot read the files in your home folder or on other disks, except the photo folders you
name. Each part writes only in its own folder.

## Tests

On macOS 27.3, M6, with Immich 4.0.1:

- **The end-to-end tests of Immich** for the server and the command line: 438 pass, 6 fail, 3 are skipped by Immich. Of the 6,
  4 expect the `/data` path of the Docker image and 2 expect another order of "St." and "State" in a list. That count was
  measured on the version before the fixes from a code review.
- **By hand:** 1,400 photos and videos with HEIC, JPG and MOV, previews, jumping in videos, upload, search by content in
  Korean, faces, text in pictures, files changed from outside, a disk pulled out during a scan, a crash of the server and of
  the database, backup and restore, uploads moved to another disk, to a full disk and to a disk that goes away, a new admin
  password, the update from 4.0.0 to 4.0.1, an install that was cut off, uninstall and install again with the old data.
- **The questions of install** from nothing, in an empty folder; a Korean subfolder and a Korean file name showing up in an
  external library; a value changed with `set` really reaching Immich and showing as locked in the web page; a port change;
  an update to the same version; uninstall.
- **`set start boot` and `set start login`, there and back.** In boot mode all four parts run, and in that mode the photos in
  the home folder and in `~/Pictures` could be read: macOS does not block those two. No restart was tried.
- Memory: about 1 GB when idle.

GitHub Actions runs the whole thing on a **clean macOS 15.8.3 runner with Apple silicon**, in about 9 and a half minutes:
the install, the four parts, whether the settings reach Immich, an external library with a Korean subfolder, an upload, the
preview made by the image library built on that Mac, a port change, an update and the uninstall. That is the proof it works
on a Mac other than the author's. Once a week it also runs with whatever the newest Immich release is then, so a version that
moved one of the patched places shows up early.

**Not confirmed yet**

- **An external disk with `start boot`.** A program started that way was refused when it read a USB disk, in a test with
  another program. Which program needs Full Disk Access is not known yet. The home folder turned out not to be blocked, but a
  disk under `/Volumes` has not been tried. If your photos are on an external disk and you want it to start at boot, press
  Scan in the web page once and see whether the photos come in. If they do not, `set start login` puts it back.
- Whether `start boot` really comes up after a restart
- The official apps on a real phone
- Tens of thousands of photos

## Thanks

[immich-apple-silicon](https://github.com/epheterson/immich-apple-silicon) found the library scan problem first and showed how
to build the image library. It is the better choice if you want Docker for the server and the Mac for the heavy work.
[immich-native](https://github.com/arter97/immich-native) does the same as this project for Linux.

License: AGPL-3.0, like Immich.
