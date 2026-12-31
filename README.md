# immich-on-mac

Runs [Immich](https://immich.app) directly on a Mac with Apple silicon. No Docker, no virtual machine.

The phone apps are the official ones from the App Store and Google Play. They connect to this server as to any other.

**This is not an official Immich project.** Immich supports Docker on Linux only. Do not send problems from here to Immich.

## What you need

- A Mac with Apple silicon (M1 or later) and a recent macOS. Tested only on macOS 27.3 with an M6.
- [Homebrew](https://brew.sh)
- About 5 GB for the programs, and room for thumbnails and converted videos

## Install

```sh
git clone https://github.com/jbaehova/immich-on-mac.git
cd immich-on-mac
bin/immich-on-mac install --photos ~/Pictures/family
```

It takes 5 to 10 minutes. Then open http://127.0.0.1:2283 and make the first account.

| Option | What it does |
| --- | --- |
| `--photos FOLDER` | A folder with photos that you have already. Immich reads it and never changes it. Can be given more than once |
| `--dir FOLDER` | Where everything goes. Default: `~/immich-on-mac-data` |
| `--port N` | Port of the web page. Default: 2283. The next three ports are used too |
| `--lan` | Let other devices, such as your phone, reach it. Default: only this Mac |
| `--boot` | Start with the Mac, before anybody logs in. Asks for the admin password. Default: start when you log in |
| `--user NAME` | With `--boot`: run it under another account |

To show the photos of a `--photos` folder, add the folder in Immich too: Administration, External Libraries. Set the scan there to every
hour or so, and new files show up by themselves.

Other commands: `update`, `status`, `stop`, `start`, `uninstall`. Settings are in `config.env` in the data folder.

To reach it from outside of your home, put a server with HTTPS in front, for example Caddy, or use a VPN. This project does not do that.

## How it works

The server is the one from the official Immich image, file for file. Only what does not fit macOS is changed, and you can read all of it in
[lib/patch.mjs](lib/patch.mjs):

- **Library scan.** Immich 4 cannot read subfolders on macOS and moves the photos in them to its trash
  ([walkrs#104](https://github.com/immich-app/walkrs/issues/104)). Here the scan reads them.
- **A disk that is not connected, or a folder that cannot be read,** stops the scan. The original takes the photos for deleted.
- **File names.** macOS often stores Korean and accents as separate letters. Search finds them here.
- **Database backup** uses the PostgreSQL programs of Homebrew.
- **Machine learning** runs on the Neural Engine.

The image library of Immich is built on your Mac from its source. PostgreSQL, Valkey and the rest come from Homebrew. ffmpeg is the build
that Immich names in its own lock file.

All parts run in the sandbox of macOS. They reach only each other: not the internet, not your home network, not other programs on this Mac.
They cannot read your home folder, except the photo folders that you give.

## Good to know

- **A file that you move or rename** in a `--photos` folder is a new photo for Immich. It loses its albums and its favorite mark. Put files
  in order first, then make albums.
- **Deleting a photo of a `--photos` folder in the app** does not delete the file. The photo comes back with the next scan.
- **Update the server when the app asks for it.** The app and the server must have the same version, but for the last number. A new Immich
  version works here only after this repository names it.
- The map and the check for new versions: the server has no internet, so it does not tell you about new versions.
- FUTO Backups does not work, because it needs a program that is only in the Docker image.
- Videos are converted by the processor, not by the video hardware.

## Tests

Immich 4.0.1 on macOS 27.3, M6:

- The end-to-end tests of Immich for the server and the command line: 438 pass, 6 fail, 3 are skipped by Immich. Of the 6, 4 expect the
  path `/data` of the Docker image, and 2 expect another order of "St." and "State" in a list.
- By hand: 1,400 photos and videos from a folder with HEIC, JPG and MOV, previews, jumping in videos, upload, search by content in Korean,
  faces, text in pictures, files changed from outside, a disk that goes away, a crash of the server and of the database, backup.
- Memory: about 1 GB when idle.

Not tested: the phone apps on a real phone, `--boot`, `update` from one version to the next, other Macs, tens of thousands of photos.

## Thanks

[immich-apple-silicon](https://github.com/epheterson/immich-apple-silicon) found the library scan problem first and showed how to build the
image library. It is the better choice if you want Docker for the server and the Mac for the heavy work.
[immich-native](https://github.com/arter97/immich-native) does the same as this project for Linux.

License: AGPL-3.0, like Immich.
