# Everything immich-on-mac says. test/text.sh checks that every name the code asks for is here.
# These are printf formats, so a literal percent sign is written %%.

m_usage='usage: immich-on-mac <command>

  install            install Immich and start it. With no options it asks a few questions
  settings           every setting with its value, its default, what it means and how to change it
  set <name> <value> change a setting and start again
  add-photos <folder>   let Immich read a folder of photos you already have
  remove-photos <folder>
  check              look for what is easy to miss when a Mac is used as a NAS
  status             show what runs
  stop / start
  update             get the newest version of this repository and move Immich to it
  move-uploads <folder>
                     move the uploaded photos to another folder or disk
  admin <command>    run a command of immich-admin, for example: admin reset-admin-password
  uninstall          remove the programs. Photos and the database stay
                       --delete-data also removes the database and the previews

Options of install, to skip the questions:
  --dir FOLDER     where everything goes, a new or empty folder (default: ~/immich-on-mac-data)
  --photos FOLDER  a folder with photos that Immich may read, never change. Can be given more than once
  --uploads FOLDER where uploaded photos go (default: in --dir). Previews and the database stay in --dir
  --port N         port of the web page (default: 2283; the next three are used too)
  --lan            let other devices in your home reach it (default: only this Mac)
  --boot           start with the Mac, before anybody logs in (asks for the admin password)
  --user NAME      with --boot: the account that runs it (default: you)
  --yes            install with the defaults, without questions

The install folder is remembered. With only one install you do not need --dir for the other commands.'

# General
m_need_arm='this needs a Mac with Apple silicon (M1 or later)'
m_no_sudo='do not run this with sudo. It asks for the password when it needs it'
m_need_brew='this needs Homebrew: https://brew.sh'
m_need_value='%s needs a value'
m_unknown_option='unknown option: %s'
m_port_number='--port needs a number'
m_no_folder='there is no folder %s'
m_no_install='no Immich in %s. Give its folder with --dir'
m_many_installs='there is more than one install. Pick one with --dir:'
m_bad_dir_letters='the name of --dir must not have one of these letters: " & < \'
m_not_installed='the programs are not here. Use install first'
m_brew_installing='Homebrew:%s'

# The questions of install
m_ask_intro='Installing Immich on this Mac. The value in [ ] is the default: press Enter to take it.'
m_ask_dir_t='Where everything goes'
m_ask_dir_h='The programs, the database and the previews. It starts at 5 GB and grows with your photos.
The internal disk is the better place: when this is slow, all of Immich is slow.'
m_ask_photos_t='A folder with photos you already have (press Enter for none)'
m_ask_photos_h='Immich only reads it and never changes it. You can drag a folder from Finder into this window.
One folder at a time. Press Enter on an empty line when you are done.'
m_ask_photos_added='  added: %s'
m_ask_uploads_t='Where photos uploaded from a phone go'
m_ask_uploads_h='The originals that the phone app sends. To keep them on an external disk, give a folder on it.
The previews and the database stay in the install folder.'
m_ask_uploads_d='in the install folder'
m_ask_lan_t='Use it from other devices in your home?'
m_ask_lan_h='Yes: phones and laptops on the same router can reach it. Say yes to use the phone app.
No: only this Mac. You can change it later.'
m_ask_boot_t='Start before anybody logs in?'
m_ask_boot_h='Yes: after a restart Immich runs even when nobody logs in. Asks for the admin password once.
No: it starts when you log in.'
m_ask_none='none'
m_ask_yn='(y/n)'
m_ask_invalid='Please answer y or n.'
m_summary_t='This is what will be installed'
m_s_dir='Folder'
m_s_photos='Photos'
m_s_uploads='Uploads'
m_s_port='Port'
m_s_network='Reachable from'
m_s_start='Starts'
m_ask_confirm='Go ahead?'
m_cancelled='Stopped. Nothing was changed.'
m_no_tty='Cannot ask here, so the defaults are used. To see the options: immich-on-mac'

# While installing
m_step_server='Immich %s: the server, from the official image'
m_step_linux='The parts that Immich has only for Linux'
m_step_native='  building the image library, this takes some minutes'
m_step_ml='The machine learning'
m_step_db='The database'
m_step_start='Start'
m_build_failed='Immich %s could not be put together, see above and %s. What runs now is not changed'
m_build_tool_gone='Immich does not name a %s for macOS any more'
m_build_checksum='%s does not have the right checksum'
m_build_cargo='the build failed, see %s'

# After the install
m_running_at='Immich runs: %s'
m_next_t='What to do next'
m_next_account='1. Open the address above and make the first account. Until then, anybody who can open the page can do it.'
m_next_phone='2. Install the Immich app on your phone and put %s in as the server address.'
m_next_phone_local='2. Right now only this Mac can open it. To use a phone: immich-on-mac set network home'
m_next_library='3. To see the photos you already have, go to Administration, External Libraries, Create Library in the
   web page, put the folder below in as an import path and press Scan. Leave watch off.'
m_next_settings='To see the settings: immich-on-mac settings     For a Mac used as a NAS: immich-on-mac check'
m_path_added='immich-on-mac can now be typed anywhere (%s)'

# Settings
m_settings_t='Settings'
m_settings_foot='After a change Immich starts again by itself. If you edit a file by hand: immich-on-mac stop, then start'
m_now='now'
m_default='default'
m_not_default='differs from the default'
m_set_unknown='unknown setting: %s. These exist: %s'
m_set_need_value='usage: immich-on-mac set <name> <value>. To see the values: immich-on-mac settings'
m_set_same='it is %s already. Nothing was changed.'
m_set_done='Changed. %s: %s'
m_set_restart='Starting Immich again'
m_set_readonly='set cannot change this one: %s. Use this instead: %s'
m_set_bad_value='%s cannot be %s'
m_photos_added='Immich now reads this folder: %s
Put the same path into Administration, External Libraries in the web page to see the photos.'
m_photos_have='it is in the list already: %s'
m_photos_removed='Immich no longer reads this folder: %s
Remove it from External Libraries in the web page too.'
m_photos_missing='that folder is not in the list: %s'
m_photos_list='Folders that are read now:'

m_set_port='The port of the web page. The next three (+1, +2, +3) are used by the database and the inside traffic.
    file    IMMICH_PORT in config.env
    change  immich-on-mac set port 2383'
m_set_network='Who can reach this Immich.
    file    IMMICH_HOST in config.env
    change  immich-on-mac set network home   other devices in your home too (needed for the phone app)
            immich-on-mac set network mac    only this Mac
    This alone does not open it to the internet. See "From outside your home" in the README.'
m_set_start='When Immich starts.
    file    the boot file in the install folder, if it is there, means at boot
    change  immich-on-mac set start boot    as soon as the Mac is on (asks for the admin password)
            immich-on-mac set start login   when you log in
    With FileVault on, even boot waits: the disk stays locked until somebody logs in.'
m_set_video_copies='Whether Immich keeps a converted copy of a video that some browsers cannot play. The Immich default is
"yes", but this install says "no". An iPhone MOV gets a copy about as large as the original and fills the disk, and
iPhones and Macs play the original as it is. A browser on another device may not show HEVC video.
    file    IMMICH_CONFIG_FFMPEG_TRANSCODE in config.env
    change  immich-on-mac set video-copies off   no copies
            immich-on-mac set video-copies on    only when needed (the Immich default)
            immich-on-mac set video-copies all   a copy of every video'
m_set_scan='How often the folders of photos you already have are read again. The Immich default is once a day,
this install says once an hour.
    file    IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION in config.env
    change  immich-on-mac set scan hourly      every hour
            immich-on-mac set scan daily       once a day (the Immich default)
            immich-on-mac set scan "*/10 * * * *"   a cron expression (every 10 minutes)'
m_set_photos='Folders of photos you already have, which Immich only reads. It never changes or deletes a file.
    file    photo-folders in the install folder, one in each line
    change  immich-on-mac add-photos ~/Pictures/family
            immich-on-mac remove-photos ~/Pictures/family'
m_set_uploads='Where the originals from the phone app pile up. Previews and the database always stay in the install folder.
    file    upload-folder in the install folder
    change  immich-on-mac move-uploads /Volumes/PhotoDisk/immich
    Immich is off while they move, and the old copy goes only after the new one is the same.'

m_v_mac='only this Mac'
m_v_home='other devices in your home too'
m_v_login='when you log in'
m_v_boot='as soon as the Mac is on'
m_v_boot_user='as soon as the Mac is on (account %s)'
m_v_copies_off='no copies'
m_v_copies_on='only when needed'
m_v_copies_all='every video'
m_v_hourly='every hour'
m_v_daily='once a day'
m_v_immich='the Immich default: %s'
m_v_in_dir='in the install folder'
m_v_none='none'

# check
m_check_t='What to look at when a Mac is a NAS'
m_c_services='Services'
m_c_web='Web page'
m_c_answers='answers'
m_c_silent='does not answer'
m_c_not_loaded='not loaded'
m_c_sleep='Sleep'
m_c_sleep_ok='it does not sleep'
m_c_sleep_bad='it sleeps after %s minutes. A sleeping Mac cannot be reached from a phone'
m_c_disksleep_ok='the disks do not sleep'
m_c_disksleep_bad='the disks sleep after %s minutes'
m_c_power='After a power cut'
m_c_power_ok='it comes back by itself'
m_c_power_bad='it does not come back by itself'
m_c_filevault='FileVault'
m_c_fv_off='off. Immich starts right after a restart'
m_c_fv_on='on. After a restart Immich waits until somebody logs in'
m_c_photos='Photo folders'
m_c_photos_none='none. To show photos you already have: immich-on-mac add-photos <folder>'
m_c_photos_ok='can be read'
m_c_photos_bad='cannot be read. Is its disk connected?'
m_c_photos_ext='an external disk. macOS may block it when Immich starts at boot (not confirmed yet)'
m_c_scan_error='the last scan stopped: %s'
m_c_space='Disk space'
m_c_space_line='%s free of %s'
m_c_space_low='- very little left'
m_c_version='Version'
m_c_version_same='Immich %s. That is the newest version this repository knows'
m_c_version_new='Immich %s runs and this repository knows %s. To move: immich-on-mac update'
m_c_repo_new='the repository has new commits. To get them: immich-on-mac update'
m_c_address='Address for the phone'
m_c_address_local='only this Mac can open it. To use a phone: immich-on-mac set network home'
m_c_fix='to fix'

# The rest
m_stop_no_upload='the folder of the uploaded photos is not there: %s. Is its disk connected?'
m_no_answer='Immich does not answer after %s seconds. Look in %s'
m_already_here='Immich is in %s already. To go to a new version: immich-on-mac update'
m_old_data_here='There is a database and uploaded photos in %s/data, they will be used'
m_dir_not_empty='%s is not empty. Give a new folder with --dir'
m_db_no_settings='there is a database in %s/data, but its settings are gone (config.env, secrets.env)'
m_no_account='there is no account %s'
m_port_in_use='port %s is in use. Take another one with --port'
m_cannot_make='cannot make %s'
m_cannot_open='the account %s cannot open %s. Take a folder outside of your home with --dir'
m_uploads_inside='--uploads must be outside of %s'
m_uploads_not_empty='%s is not empty'
m_uploads_need='give the new folder for the uploaded photos'
m_uploads_moving='Moving the uploaded photos to %s'
m_uploads_moved='Done. New photos go to %s too'
m_uploads_failed='the photos could not be moved, see above. They are where they were'
m_uploads_install_ok='cannot use this folder for the uploaded photos: %s. Immich is installed, use start'
m_update_same='Immich %s runs already. Only the program files were refreshed'
m_update_need_run='Immich must run for an update. Use start first'
m_update_dump='A copy of the database: %s'
m_update_done='Immich %s runs. The old version %s is still in %s/versions'
m_update_pull='Getting the newest version of this repository'
m_update_pull_failed='could not update the repository, going on with what is here (try git -C %s pull yourself)'
m_status_version='version'
m_status_address='address'
m_uninstall_kept='The programs are gone. Uploaded photos and the database are still in %s/data'
m_uninstall_all='The programs, the database and everything else in %s are deleted. The folders with your own photos are not touched'
m_uninstall_uploads='These uploaded photos stay: %s'
m_uninstall_brew='These Homebrew packages stay: %s'

# The comments inside config.env
m_cfg_head='Settings of the Immich that runs on this Mac. What they mean and how to change them: immich-on-mac settings
# After a change by hand: immich-on-mac stop, then immich-on-mac start
# The folders of photos that are only read are in the file photo-folders, one in each line.'
m_cfg_port='The port of the web page. The next three are used too.'
m_cfg_host='127.0.0.1 = only this Mac. 0.0.0.0 = other devices in your home too.'
m_cfg_immich='From here on these are settings of Immich itself. A line here shows up as locked in the web
# page; to change it there instead, delete the line and start again.
# The names are in the Immich documentation, under environment-variables.'
m_cfg_video_copies='No converted copies of videos. The Immich default is required (a copy when it is needed), but
# an iPhone MOV gets a copy about as large as the original. Values: disabled, required, optimal, bitrate, all'
m_cfg_scan='Read the folders of photos you already have every hour. The Immich default is "0 0 * * *", once a day.'
m_ask_made='made the folder %s'
m_ask_warn_ext='Careful: macOS may block an external disk under /Volumes when Immich starts at boot (not confirmed yet).
If it does not work, go back with immich-on-mac set start login.'
m_photos_need='give a folder: immich-on-mac %s <folder>'
m_set_cron_bad='a cron expression has five fields separated by spaces (for example "0 * * * *")'
m_ask_port_taken='port 2283 is taken by something else, so %s is used instead.'
m_build_get_failed='could not download Immich %s, see above'
m_bootstrap_failed='macOS did not take the service %s. Where there is no login session, try installing with --boot'
m_user_needs_boot='--user only works together with --boot'
m_build_retry='the download was refused, trying again in %s seconds'
