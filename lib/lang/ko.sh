# 한국어 문장. en.sh와 변수 이름이 같아야 한다 (test/lang.sh가 검사한다).
# printf의 서식으로 쓰이므로 % 는 %% 로 적는다.

m_usage='쓰는 법: immich-on-mac <명령>

  install            Immich을 설치하고 켠다. 옵션 없이 치면 몇 가지를 묻는다
  settings           설정마다 지금 값, 기본값, 뜻, 바꾸는 법을 보여 준다
  set <이름> <값>    설정을 바꾸고 다시 켠다
  add-photos <폴더>  이미 있는 사진 폴더를 Immich이 읽게 한다
  remove-photos <폴더>
  check              맥을 NAS로 쓸 때 놓치기 쉬운 것을 살펴본다
  status             무엇이 도는지 보여 준다
  stop / start       멈추고 켠다
  update             이 저장소를 최신으로 받고 Immich을 그 버전으로 올린다
  move-uploads <폴더>
                     올린 사진을 다른 폴더나 디스크로 옮긴다
  admin <명령>       immich-admin 명령을 돌린다 (예: admin reset-admin-password)
  uninstall          프로그램을 지운다. 사진과 데이터베이스는 남는다
                       --delete-data 를 붙이면 데이터베이스와 미리보기까지 지운다

install의 옵션 (묻지 않고 바로 깔 때):
  --dir 폴더       모든 것이 들어갈, 새로 만들거나 빈 폴더 (기본: ~/immich-on-mac-data)
  --photos 폴더    Immich이 읽기만 할 사진 폴더. 여러 번 쓸 수 있다
  --uploads 폴더   올린 사진을 둘 곳 (기본: --dir 안). 미리보기와 데이터베이스는 --dir에 남는다
  --port 번호      웹 페이지의 포트 (기본: 2283. 바로 뒤의 세 개도 쓴다)
  --lan            집 안의 다른 기기도 접속하게 한다 (기본: 이 맥만)
  --boot           로그인하기 전에도 켠다 (관리자 비밀번호를 묻는다)
  --user 계정      --boot와 함께: 서비스를 돌릴 계정 (기본: 나)
  --yes            묻지 않고 기본값으로 깐다

설치한 폴더는 기억한다. 설치가 하나뿐이면 다른 명령에 --dir을 안 써도 된다.'

# 일반
m_need_arm='애플 실리콘 맥이 필요합니다 (M1 이상)'
m_no_sudo='sudo로 돌리지 마세요. 비밀번호가 필요할 때 알아서 묻습니다'
m_need_brew='Homebrew가 필요합니다: https://brew.sh'
m_need_value='%s 에는 값이 필요합니다'
m_unknown_option='모르는 옵션입니다: %s'
m_port_number='--port 에는 숫자를 넣으세요'
m_no_folder='그런 폴더가 없습니다: %s'
m_no_install='이 폴더에 Immich이 없습니다: %s. --dir 로 폴더를 알려 주세요'
m_many_installs='설치가 여러 개입니다. --dir 로 하나를 고르세요:'
m_bad_dir_letters='--dir 폴더 이름에는 이 글자를 쓸 수 없습니다: " & < \'
m_not_installed='프로그램이 없습니다. 먼저 install 을 쓰세요'
m_brew_installing='Homebrew로 받을 것:%s'

# 설치할 때 묻는 것
m_ask_intro='Immich을 이 맥에 설치합니다. 대괄호 [ ] 안이 기본값이고, 그냥 Enter를 누르면 그대로 씁니다.'
m_ask_dir_t='설치 위치'
m_ask_dir_h='프로그램, 데이터베이스, 미리보기가 들어갑니다. 5GB로 시작해서 사진 수만큼 늘어납니다.
내장 디스크를 권합니다. 여기가 느리면 Immich 전체가 느립니다.'
m_ask_photos_t='이미 있는 사진 폴더 (없으면 그냥 Enter)'
m_ask_photos_h='Immich이 읽기만 하고 절대 바꾸지 않습니다. Finder에서 폴더를 끌어다 놓아도 됩니다.
하나씩 넣으세요. 다 넣었으면 빈 줄에서 Enter.'
m_ask_photos_added='  넣음: %s'
m_ask_uploads_t='폰에서 올린 사진을 둘 곳'
m_ask_uploads_h='폰 앱이 올리는 원본이 쌓이는 곳입니다. 외장 디스크에 두려면 그 폴더를 넣으세요.
미리보기와 데이터베이스는 설치 폴더에 남습니다.'
m_ask_uploads_d='설치 폴더 안'
m_ask_lan_t='집 안의 다른 기기에서도 쓸까요?'
m_ask_lan_h='예: 같은 공유기에 있는 폰과 노트북에서 접속합니다. 폰 앱을 쓰려면 예로 하세요.
아니오: 이 맥에서만 열립니다. 나중에 바꿀 수 있습니다.'
m_ask_boot_t='로그인하기 전에도 켜 둘까요?'
m_ask_boot_h='예: 맥을 껐다 켜면 아무도 로그인하지 않아도 Immich이 돕니다. 관리자 비밀번호를 한 번 묻습니다.
아니오: 내가 로그인할 때 켜집니다.'
m_ask_none='없음'
m_ask_yn='(y/n)'
m_ask_invalid='y 또는 n 으로 답해 주세요.'
m_summary_t='이렇게 설치합니다'
m_s_dir='설치 위치'
m_s_photos='사진 폴더'
m_s_uploads='올린 사진'
m_s_port='포트'
m_s_network='접속'
m_s_start='켜지는 때'
m_ask_confirm='이대로 할까요?'
m_cancelled='그만두었습니다. 아무것도 바뀌지 않았습니다.'
m_no_tty='물어볼 수가 없어서 기본값으로 깝니다. 옵션을 보려면: immich-on-mac'

# 설치 진행
m_step_server='Immich %s: 서버, 공식 이미지에서 가져옵니다'
m_step_linux='Immich이 리눅스용으로만 내놓는 부분'
m_step_native='  이미지 라이브러리를 빌드합니다. 몇 분 걸립니다'
m_step_ml='기계 학습'
m_step_db='데이터베이스'
m_step_start='켭니다'
m_patched='macOS에 맞게 고쳤습니다'
m_build_failed='Immich %s 을 만들지 못했습니다. 위의 내용과 이 파일을 보세요: %s. 지금 도는 것은 바뀌지 않았습니다'
m_build_tool_gone='Immich이 더는 macOS용으로 이것을 내놓지 않습니다: %s'
m_build_checksum='체크섬이 맞지 않습니다: %s'
m_build_cargo='빌드가 실패했습니다. 여기를 보세요: %s'

# 설치가 끝나고
m_running_at='Immich이 돕니다: %s'
m_next_t='다음에 할 일'
m_next_account='1. 위 주소를 열고 첫 계정을 만드세요. 그때까지는 페이지를 여는 누구나 만들 수 있습니다.'
m_next_phone='2. 폰에 Immich 앱을 깔고, 서버 주소에 %s 를 넣으세요.'
m_next_phone_local='2. 지금은 이 맥에서만 열립니다. 폰에서 쓰려면: immich-on-mac set network home'
m_next_library='3. 이미 있는 사진 폴더를 보이게 하려면, 웹에서 관리 > 외부 라이브러리 > 새 라이브러리 를 만들고
   가져올 경로에 아래 폴더를 넣은 다음 스캔을 누르세요. 감시(watch)는 꺼 두세요.'
m_next_settings='설정을 보려면: immich-on-mac settings     맥을 NAS로 쓸 때 볼 것: immich-on-mac check'
m_path_added='이제 어디서나 immich-on-mac 이라고 치면 됩니다 (%s)'

# 설정
m_settings_t='설정'
m_settings_foot='바꾼 뒤에는 Immich이 저절로 다시 켜집니다. 파일을 손으로 고쳤다면: immich-on-mac stop 다음 immich-on-mac start'
m_now='지금'
m_default='기본'
m_not_default='기본값과 다름'
m_set_unknown='모르는 설정입니다: %s. 쓸 수 있는 것: %s'
m_set_need_value='쓰는 법: immich-on-mac set <이름> <값>. 값을 보려면: immich-on-mac settings'
m_set_same='이미 %s 입니다. 바뀐 것이 없습니다.'
m_set_done='바꾸었습니다. %s: %s'
m_set_restart='Immich을 다시 켭니다'
m_set_readonly='이 설정은 set 으로 못 바꿉니다: %s. 대신 이것을 쓰세요: %s'
m_set_bad_value='%s 에 쓸 수 없는 값입니다: %s'
m_photos_added='이제 Immich이 이 폴더를 읽습니다: %s
웹에서 관리 > 외부 라이브러리 에도 같은 경로를 넣어야 사진이 보입니다.'
m_photos_have='이미 들어 있습니다: %s'
m_photos_removed='이제 Immich이 이 폴더를 읽지 않습니다: %s
웹의 외부 라이브러리에서도 빼세요.'
m_photos_missing='그 폴더는 목록에 없습니다: %s'
m_photos_list='지금 읽는 폴더:'

m_set_port='웹 페이지 주소의 포트입니다. 바로 뒤의 세 개(+1, +2, +3)는 데이터베이스와 안쪽 통신이 씁니다.
    파일    config.env 의 IMMICH_PORT
    바꾸기  immich-on-mac set port 2383'
m_set_network='누가 이 Immich에 접속할 수 있는지입니다.
    파일    config.env 의 IMMICH_HOST
    바꾸기  immich-on-mac set network home   집 안의 다른 기기도 (폰 앱을 쓰려면 이것)
            immich-on-mac set network mac    이 맥에서만
    집 밖에서 쓰려면 이것만으로는 안 됩니다. README의 "집 밖에서 쓰기"를 보세요.'
m_set_start='언제 Immich이 켜지는지입니다.
    파일    설치 폴더의 boot 파일이 있으면 부팅 때
    바꾸기  immich-on-mac set start boot    맥이 켜지면 바로 (관리자 비밀번호를 묻습니다)
            immich-on-mac set start login   내가 로그인할 때
    FileVault가 켜져 있으면 boot 로 해도 누군가 로그인할 때까지 디스크가 잠겨 있어 켜지지 않습니다.'
m_set_video_copies='Immich이 영상마다 사본을 만들어 둘지입니다. Immich 자체 기본값은 "만듦"이지만,
여기서는 "안 만듦"으로 깝니다. 아이폰 MOV는 원본과 거의 같은 크기의 사본이 생겨 디스크를 채우고,
아이폰과 맥은 원본을 그대로 재생하기 때문입니다. 다른 기기의 브라우저에서 HEVC 영상이 안 나올 수 있습니다.
    파일    config.env 의 IMMICH_CONFIG_FFMPEG_TRANSCODE
    바꾸기  immich-on-mac set video-copies off   안 만듦
            immich-on-mac set video-copies on    필요할 때만 만듦 (Immich 기본값)
            immich-on-mac set video-copies all   모든 영상에 만듦'
m_set_scan='이미 있는 사진 폴더를 얼마나 자주 다시 훑을지입니다. Immich 자체 기본값은 하루 한 번이지만,
여기서는 한 시간마다로 깝니다.
    파일    config.env 의 IMMICH_CONFIG_LIBRARY_SCAN_CRON_EXPRESSION
    바꾸기  immich-on-mac set scan hourly      한 시간마다
            immich-on-mac set scan daily       하루 한 번 (Immich 기본값)
            immich-on-mac set scan "*/10 * * * *"   cron 식을 그대로 (10분마다)'
m_set_photos='Immich이 읽기만 하는, 이미 있는 사진 폴더입니다. 파일을 고치거나 지우지 않습니다.
    파일    설치 폴더의 photo-folders, 한 줄에 하나
    바꾸기  immich-on-mac add-photos ~/Pictures/가족
            immich-on-mac remove-photos ~/Pictures/가족'
m_set_uploads='폰 앱이 올린 원본이 쌓이는 곳입니다. 미리보기와 데이터베이스는 늘 설치 폴더에 있습니다.
    파일    설치 폴더의 upload-folder
    바꾸기  immich-on-mac move-uploads /Volumes/사진디스크/immich
    옮기는 동안 Immich은 꺼집니다. 다 옮기고 같은지 확인한 다음에야 원래 것을 지웁니다.'

m_v_mac='이 맥만'
m_v_home='집 안의 다른 기기도'
m_v_login='내가 로그인할 때'
m_v_boot='맥이 켜지면 바로'
m_v_boot_user='맥이 켜지면 바로 (계정 %s)'
m_v_copies_off='안 만듦'
m_v_copies_on='필요할 때만 만듦'
m_v_copies_all='모든 영상에'
m_v_hourly='한 시간마다'
m_v_daily='하루 한 번'
m_v_immich='Immich 기본값: %s'
m_v_in_dir='설치 폴더 안'
m_v_none='없음'

# check
m_check_t='맥을 NAS로 쓸 때 볼 것'
m_c_services='서비스'
m_c_web='웹 페이지'
m_c_answers='답합니다'
m_c_silent='답하지 않습니다'
m_c_not_loaded='꺼져 있음'
m_c_sleep='잠자기'
m_c_sleep_ok='잠들지 않습니다'
m_c_sleep_bad='%s분 뒤에 잠듭니다. 잠들면 폰에서 접속할 수 없습니다'
m_c_disksleep_ok='디스크가 잠들지 않습니다'
m_c_disksleep_bad='디스크가 %s분 뒤에 잠듭니다'
m_c_power='정전이나 전원이 빠진 뒤'
m_c_power_ok='전기가 들어오면 저절로 켜집니다'
m_c_power_bad='저절로 켜지지 않습니다'
m_c_filevault='FileVault'
m_c_fv_off='꺼져 있음. 재부팅해도 Immich이 바로 켜집니다'
m_c_fv_on='켜져 있음. 재부팅하면 누군가 로그인할 때까지 Immich이 켜지지 않습니다'
m_c_photos='사진 폴더'
m_c_photos_none='없음. 이미 있는 사진을 보이게 하려면: immich-on-mac add-photos <폴더>'
m_c_photos_ok='읽을 수 있음'
m_c_photos_bad='읽을 수 없습니다. 디스크가 연결되어 있나요?'
m_c_photos_ext='외장 디스크입니다. 부팅 때 켜지는 설정에서 macOS가 막을 수 있습니다 (아직 확인 못 함)'
m_c_scan_error='마지막 훑기가 멈췄습니다: %s'
m_c_space='디스크 공간'
m_c_space_line='%s 남음 (전체 %s)'
m_c_space_low='- 너무 적습니다'
m_c_version='버전'
m_c_version_same='Immich %s. 이 저장소가 아는 가장 새 버전입니다'
m_c_version_new='Immich %s 이 돌고, 이 저장소는 %s 을 압니다. 올리려면: immich-on-mac update'
m_c_repo_new='저장소에 새 커밋이 있습니다. 받으려면: immich-on-mac update'
m_c_address='폰에 넣을 주소'
m_c_address_local='이 맥에서만 열립니다. 폰에서 쓰려면: immich-on-mac set network home'
m_c_fix='고치려면'

# 그 밖
m_stop_no_upload='올린 사진의 폴더가 없습니다: %s. 그 디스크가 연결되어 있나요?'
m_no_answer='Immich이 %s초 동안 답하지 않습니다. 여기를 보세요: %s'
m_already_here='이 폴더에 Immich이 이미 있습니다: %s. 새 버전으로 올리려면: immich-on-mac update'
m_old_data_here='데이터베이스와 올린 사진이 이미 있습니다: %s/data. 그것을 씁니다'
m_dir_not_empty='이 폴더가 비어 있지 않습니다: %s. --dir 로 새 폴더를 알려 주세요'
m_db_no_settings='데이터베이스는 있는데 설정(config.env, secrets.env)이 없습니다: %s/data'
m_no_account='그런 계정이 없습니다: %s'
m_port_in_use='이 포트를 이미 누가 씁니다: %s. --port 로 다른 번호를 고르세요'
m_cannot_make='이 폴더를 만들 수 없습니다: %s'
m_cannot_open='계정 %s 가 이 폴더를 열 수 없습니다: %s. --dir 로 집 폴더 밖을 고르세요'
m_uploads_inside='--uploads 는 설치 폴더 밖에 있어야 합니다: %s'
m_uploads_not_empty='이 폴더가 비어 있지 않습니다: %s'
m_uploads_need='--uploads 로 새 폴더를 알려 주세요'
m_uploads_moving='올린 사진을 여기로 옮깁니다: %s'
m_uploads_moved='다 옮겼습니다. 새로 올리는 사진도 여기로 갑니다: %s'
m_uploads_failed='사진을 옮기지 못했습니다. 위를 보세요. 사진은 원래 자리에 있습니다'
m_uploads_install_ok='올린 사진을 이 폴더에 둘 수 없습니다: %s. Immich은 설치되었으니 start 로 켜세요'
m_update_same='Immich %s 이 이미 돕니다. 프로그램 파일만 새로 고쳤습니다'
m_update_need_run='업데이트하려면 Immich이 돌고 있어야 합니다. 먼저 start 를 쓰세요'
m_update_dump='데이터베이스 사본: %s'
m_update_done='Immich %s 이 돕니다. 옛 버전 %s 은 여기 남아 있습니다: %s/versions'
m_update_pull='저장소를 최신으로 받습니다'
m_update_pull_failed='저장소를 받지 못했습니다. 있는 것으로 계속합니다. 직접 해 보세요: git -C %s pull'
m_status_version='버전'
m_status_address='주소'
m_uninstall_kept='프로그램을 지웠습니다. 올린 사진과 데이터베이스는 여기 남아 있습니다: %s/data'
m_uninstall_all='이 폴더 안의 프로그램, 데이터베이스, 그 밖의 모든 것을 지웠습니다: %s. 내 사진 폴더는 건드리지 않았습니다'
m_uninstall_uploads='이 올린 사진은 남습니다: %s'
m_uninstall_brew='이 Homebrew 꾸러미는 남습니다: %s'

# config.env 안의 설명
m_cfg_head='이 맥에서 도는 Immich의 설정입니다. 뜻과 바꾸는 법: immich-on-mac settings
# 손으로 고쳤으면: immich-on-mac stop 다음 immich-on-mac start
# 읽기만 하는 사진 폴더는 photo-folders 파일에 한 줄씩 들어 있습니다.'
m_cfg_port='웹 페이지의 포트. 바로 뒤의 세 개도 같이 씁니다.'
m_cfg_host='127.0.0.1 = 이 맥만. 0.0.0.0 = 집 안의 다른 기기도.'
m_cfg_immich='여기부터는 Immich 자체 설정입니다. 적어 두면 웹 화면에서 잠긴 것으로 보이고,
# 웹에서 바꾸고 싶으면 그 줄을 지우고 다시 켜면 됩니다.
# 쓸 수 있는 이름은 Immich 문서의 environment-variables 에 있습니다.'
m_cfg_video_copies='영상 사본을 만들지 않습니다. Immich 기본값은 required(필요할 때 만듦)인데,
# 아이폰 MOV는 원본만 한 사본이 생겨 디스크를 채웁니다. 값: disabled, required, optimal, bitrate, all'
m_cfg_scan='이미 있는 사진 폴더를 한 시간마다 훑습니다. Immich 기본값은 "0 0 * * *"(하루 한 번)입니다.'
m_ask_made='폴더를 만들었습니다: %s'
m_ask_warn_ext='주의: /Volumes 의 외장 디스크는 부팅 때 켜지는 설정에서 macOS가 막을 수 있습니다 (아직 확인 못 함).
안 되면 immich-on-mac set start login 으로 되돌리세요.'
m_photos_need='폴더를 알려 주세요: immich-on-mac %s <폴더>'
m_set_cron_bad='cron 식은 빈칸으로 나눈 다섯 칸이어야 합니다 (예: "0 * * * *")'
m_ask_port_taken='포트 2283을 이미 다른 프로그램이 써서 %s 번을 씁니다.'
m_build_get_failed='Immich %s 을 받지 못했습니다. 위를 보세요'
m_bootstrap_failed='macOS가 서비스를 받아들이지 않았습니다: %s. 로그인 세션이 없는 곳이라면 --boot 로 설치해 보세요'
m_user_needs_boot='--user 는 --boot 와 함께 써야 합니다'
m_build_retry='받기가 막혔습니다. %s초 뒤에 다시 해 봅니다'
