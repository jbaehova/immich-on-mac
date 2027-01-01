# immich-on-mac

[![install on a clean Mac](https://github.com/jbaehova/immich-on-mac/actions/workflows/install.yml/badge.svg)](https://github.com/jbaehova/immich-on-mac/actions/workflows/install.yml)

Turn a Mac into the place your family's photos live. This installs [Immich](https://immich.app), a self-hosted photo
library, straight onto a Mac with Apple silicon: no Docker, no virtual machine, one command.

```sh
git clone https://github.com/jbaehova/immich-on-mac.git
cd immich-on-mac
bin/immich-on-mac install
```

It asks a handful of questions, then runs. About ten minutes later you open a web page, make an account, and point the
Immich app on your phone at your own Mac.

- Your phone backs up to your Mac instead of somebody's cloud.
- The photos you already have stay exactly where they are. Immich reads those folders and never writes to them.
- The phone apps are the real ones from the App Store and Google Play.
- It can keep running with nobody logged in, so the Mac can sit in a cupboard and nobody has to touch it.

**This is not an official Immich project.** Immich supports Docker on Linux. If something here breaks, it is this
project's problem, not theirs, so please do not open an issue with them.

## Before you start

- A Mac with Apple silicon (M1 or later). Tested on macOS 15 and 27.
- [Homebrew](https://brew.sh). If you do not have it, their page has a one-line installer.
- About 6 GB for the programs, plus room for previews of your photos.

A Mac mini left on at home is the case this was written for, but any Apple silicon Mac works.

## Installing

Run `bin/immich-on-mac install` with nothing after it and it asks five questions. Press Enter to take the answer in
brackets.

1. **Where everything goes.** The programs, the database and the previews. Default `~/immich-on-mac-data`. Keep this on
   the internal disk: when it is slow, everything is slow.
2. **A folder of photos you already have.** Immich only reads it. You can drag a folder from Finder into the terminal
   window instead of typing the path. Ask for none now and add folders later.
3. **Where uploaded photos go.** What your phone sends. Default is inside the install folder; give a folder on an
   external disk to keep them there instead.
4. **Use it from other devices in your home?** Say yes to use the phone app. Default yes.
5. **Start before anybody logs in?** Yes means the Mac comes back on its own after a power cut, with nobody at the
   keyboard. It asks for your admin password once. Default no.

Then it shows you what it is about to do and asks once more. Nothing has happened until you say yes.

When it finishes it prints the address, and from then on you can type `immich-on-mac` in any folder: it remembers where
it put things, so you never need to pass `--dir`.

If you would rather not answer questions, pass the options instead and it installs straight away. `immich-on-mac` with no
command lists them. Note that the options default to this Mac only, so add `--lan` if you want your phone to reach it.

## First things to do

**Make your account.** Open the address it printed. The first account becomes the administrator, and until somebody
makes it, anybody who can open that page can. Do it now.

**Connect your phone.** Install Immich from the App Store or Google Play and give it `http://your-mac:2283` as the
server. `immich-on-mac check` prints the exact address. Then turn on backup in the app.

**Show the photos you already have.** Photos already on the Mac or an external disk go in as an *external library*:

```sh
immich-on-mac add-photos ~/Pictures/family
```

Then in the web page go to **Administration**, **External Libraries**, **Create Library**, put the same folder in as an
import path, and press **Scan**.

One warning here: leave **watch** off. With watch on, unplugging the disk looks to Immich like somebody deleted every
photo on it, and they go to the trash. With it off the folder is read again every hour, which is enough.

## What the settings are, and how to change them

```sh
immich-on-mac settings
```

That prints every setting with its value now, its default, a line on what it means, which file it lives in, and the
command that changes it. The values themselves sit in `config.env` inside the install folder, if you would rather open
that in an editor.

| Setting | Default here | What Immich does by itself | Change it with |
| --- | --- | --- | --- |
| `port` | 2283 | same | `set port 2383` |
| `network` | only this Mac | same | `set network home` or `set network mac` |
| `start` | when you log in | same | `set start boot` or `set start login` |
| `video-copies` | no copies | a copy when needed | `set video-copies off` / `on` / `all` |
| `scan` | every hour | once a day | `set scan hourly` / `daily` / `"*/10 * * * *"` |
| `photos` | none | not applicable | `add-photos <folder>`, `remove-photos <folder>` |
| `uploads` | in the install folder | not applicable | `move-uploads <folder>` |

After a `set`, Immich stops and starts again on its own.

Two of those are deliberately not what Immich would do on its own:

**No converted copies of videos.** When some browsers could not play a video, Immich normally keeps a second, converted
copy of it. Many iPhone videos count as such, because of their audio format, and the copy comes out about as large as the
original, for no benefit: iPhones and Macs play the original as it is. The catch is that a browser on some other device may refuse HEVC
video. If you hit that, `set video-copies on` puts Immich's behaviour back.

**Photo folders are read every hour** instead of once a day, so a photo you drop in a folder shows up the same afternoon.

Both are written into `config.env` as the official `IMMICH_CONFIG_` environment variables, which means the web page shows
them as locked, next to the name of the variable, rather than silently disagreeing with the file. If you would rather set
one in the web page, delete its line from `config.env`, then `immich-on-mac stop` and `immich-on-mac start`. Any other
Immich setting can be fixed the same way; the names are in the Immich documentation under environment-variables.

## Keeping a Mac running as a NAS

```sh
immich-on-mac check
```

A Mac is not sold as a server, and the things that catch people out are not in Immich at all. This looks at them and
tells you what it found. It only reads: when something needs fixing it prints the command and leaves it to you.

- Whether the four parts are running and the web page answers
- **Sleep.** A sleeping Mac cannot be reached from a phone (`sudo pmset -a sleep 0`)
- **Coming back after a power cut** (`sudo pmset -a autorestart 1`)
- **FileVault.** With it on, the disk stays locked after a restart until somebody logs in, so starting at boot does not
  actually help
- Whether your photo folders can really be read, and whether the last scan stopped part way
- Free space, whether a newer version is out, and the address to type into your phone

## Reaching it from outside your home

**Do not put it straight on the internet.** Reading the Immich 4.0.1 code, there is nothing that stops somebody from
trying password after password. Behind a domain name, anybody who finds it can keep guessing for as long as they like.

Use a VPN instead. [Tailscale](https://tailscale.com) is the easy one: install it on the Mac and the phone, sign in on
both, and your phone reaches your home from anywhere. No router settings, no certificates, nothing exposed.

If you really want a domain, put something like Caddy in front of it for HTTPS and go in knowing the above. This project
does not help with that part.

## Worth knowing

- **Moving or renaming a file** makes it a new photo as far as Immich is concerned, and it loses its albums and its
  favourite mark. Tidy your folders first, make albums after.
- **Deleting a photo from a `photos` folder in the app** does not delete the file, and it comes back at the next scan.
- **When the phone app asks to be updated, update the server too.** The two have to agree except on the last number. A
  new Immich version only works here once this repository points at it, which `immich-on-mac check` will tell you.
- **Uploads on an external disk:** if that disk is not connected, Immich will not start. Also, the free space Immich
  shows you is the install folder's disk, not that one.
- **Models.** Search, faces and text-in-pictures use Immich's standard models. Picking a different one in the settings
  does nothing, because that part of Immich has no way out to the internet to fetch it.
- **Before an update** a copy of the database is written to `backups` in the install folder. There is no command to go
  back to the old version.
- FUTO Backups does not work: it needs a program that only exists in the Docker image.
- Videos are converted by the processor, not the video hardware.

## The commands

| Command | What it does |
| --- | --- |
| `install` | install and start. With no options it asks |
| `settings` | every setting, its default, and how to change it |
| `set <name> <value>` | change one and start again |
| `add-photos <folder>`, `remove-photos <folder>` | folders that Immich may read |
| `check` | what to look at when a Mac is a NAS |
| `status`, `stop`, `start` | show, stop, start |
| `update` | get the newest version of this repository and move Immich to it |
| `move-uploads <folder>` | move uploaded photos to another folder or disk |
| `admin <command>` | any [immich-admin](https://docs.immich.app/administration/server-commands) command, such as `admin reset-admin-password` |
| `uninstall` | remove the programs. Photos and the database stay, unless you add `--delete-data` |

## Updating

```sh
immich-on-mac update
```

This pulls the newest version of this repository, and if that names a newer Immich it builds that one and swaps it in,
writing a copy of the database first. With the same version it just refreshes the program files.

## How it works

The server is the one out of the official Immich image, file for file. Only what does not fit macOS is changed, and
every change is in one short file you can read: [lib/patch.mjs](lib/patch.mjs).

- **Reading subfolders.** Immich 4 cannot list a subfolder on macOS, and treats the photos inside as deleted
  ([walkrs#104](https://github.com/immich-app/walkrs/issues/104)). Here they are read properly.
- **A disk that is not connected,** one that is unplugged mid-scan, or a folder that cannot be read now stops the scan
  instead of emptying your library into the trash.
- **File names.** macOS often writes accented and Hangul letters in a split-apart form, which makes them impossible to
  search for. Here they are put back together.
- **Database backup** uses the PostgreSQL that Homebrew installed.
- **Machine learning** runs on the Neural Engine.

That list is kept as short as it can be, so that following Immich's own updates stays easy. If a new Immich version
moves one of those lines, the install stops and says so, and the version you are running is left alone.

The image library is compiled from Immich's source on your own Mac. Node.js and ffmpeg are the exact builds Immich names
in its own lock file. PostgreSQL, Valkey and the rest come from Homebrew.

All four parts run inside the macOS sandbox. They can talk to each other and to nothing else: not the internet, not the
rest of your home network, not other programs on the Mac. They cannot read your home folder or your other disks, except
the photo folders you named, and each one can only write inside its own folder.

## What has been tested, and what has not

Every push installs Immich from nothing on a **clean macOS 15 runner with Apple silicon** and uses it: the four parts,
the settings reaching Immich, an external library with a subfolder and non-English file names, an upload, the preview
made by the image library compiled on that machine, a port change, an update and the uninstall. It takes about ten
minutes and it is the reason this does not only work on the author's desk. Once a week it runs again against whatever
the newest Immich release is by then, so a version that moves one of the patched lines shows up before anybody updates.

By hand, on macOS 27 with an M6 and Immich 4.0.1: 1,400 photos and videos, previews, seeking in videos, upload, search by
content, faces, text in pictures, files changed from outside, a disk pulled out during a scan, the server and the database
crashing, backup and restore, uploads moved to another disk and to a disk that then disappeared, a new admin password, an
update, an install that was cut off, and uninstall followed by a fresh install on the old data. Immich's own end-to-end
test suite for the server and the command line, run on the first version of this project: 438 of 447 pass, 6 fail and 3 are skipped by Immich itself. Four of the
six expect the Docker image's `/data` path and two expect a different sort order. Memory sits around 1 GB when idle.

Not tested:

- **An external disk with `start boot`.** Something started that way was refused when it read a USB disk once, in a test
  with a different program, and which program needs Full Disk Access is still unclear. The home folder turned out not to
  be blocked, but a disk under `/Volumes` has not been tried. If that is your setup, press Scan in the web page once and
  check that photos arrive; `set start login` puts it back.
- Whether `start boot` really comes up after a full restart
- The phone apps on a real phone
- Tens of thousands of photos

## Thanks

[immich-apple-silicon](https://github.com/epheterson/immich-apple-silicon) found the subfolder problem first and showed
how to build the image library. If you would rather keep the server in Docker and only hand the heavy work to the Mac,
go there. [immich-native](https://github.com/arter97/immich-native) does what this does, for Linux.

License: AGPL-3.0, the same as Immich.
