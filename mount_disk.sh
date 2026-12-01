#!/system/bin/busybox sh
#!/usr/bin/busybox sh
#!/usr/bin/busybox sh -x

# NOTE: This script is called in vbus_downup.sh

# LOGFILE=/data/local/ramdisk/mount_disk.log
LOGFILE=/dev/null

DEBUG(){
  # echo "$(date '+%Y-%m-%d %H:%M:%S') :$@" >> "${LOGFILE}"
  true;
}

find_sandisk_rw_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/ -path "*1.4:1.0*" -type d -name "sd*1" -exec busybox basename {} \;
}

find_sandisk_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/ -path "*1.4:1.0*" -type d -name "sd*2" -exec busybox basename {} \;
}

find_JinSun_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/ -path "*1.2:1.0*" -type d -name "sd*1" -exec busybox basename {} \;
}

find_Netac_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/ -path "*1.3:1.0*" -type d -name "sd*1" -exec busybox basename {} \;
}

#sandisk:/data/local/mmxdisk/sandisk \
#  Netac:/data/local/mmxdisk/Netac \

mount_points="
  JinSun:/data/local/mmxdisk/JinSun \
  "

check_num=1
init_delay_sec=5
max_delay_sec=15
delay_sec=${init_delay_sec}
reset_interval=0

check_and_mount_label() {
  local label=$1
  local dst=$2
  local dev_name
  dev_name=$(find_"${label}"_dev)
  local dev_path=/dev/block/${dev_name}
  local label_file=${dst}/label

#  echo "mount ${label} on ${dev_path} to ${dst}"
  local line_cnt
  line_cnt=$(mount |grep "${dev_path}" |grep -c "${dst}")
  if [ "${line_cnt}" -gt 0 ]; then
#    echo "${dev_path} --> ${dst} exist"
    if [ "${label}" == "$(cat "${label_file}")" ]; then
#      echo "label match, ignore"
      return
    fi
#    echo "label not exist or not match, umount"
    umount "${dst}"
  fi

  reset_interval=1
  if [ "${dev_name}" != "" ] && [ -e "${dev_path}" ]; then
    mkdir -p "${dst}"
    mount -o ro -t ext4 "${dev_path}" "${dst}"
#  else
#    echo "dev not exist"
  fi
}


check_and_mount_sdcard() {
  #echo check and fix usb
  local label_val=$(cat "/sdcard/label")
  #echo label is ${label_val}
  if [ "sandisk_rw" != "${label_val}" ]; then
    local dev
    dev=$(find_sandisk_rw_dev)
    #echo dev is ${dev}
    if [ "${dev}" != "" ]; then
      stop sdcard
      local dev_path=/dev/block/${dev}
      mount -t ext4 -o rw "${dev_path}" "/data/media"
      start sdcard
      sleep 1
    fi
  fi
}

check_and_start_app() {
  local dudu
  dudu=$(ps | grep -c com.dudu.autoui)
  local myapp
  myapp=$(ps | grep -c com.martinmimigames.tinymusicplayer)

  if [ ${dudu} -eq 1 ] && [ ${myapp} -lt 1 ]; then
    am startservice com.martinmimigames.tinymusicplayer/com.martinmimigames.tinymusicplayer.Service -a android.intent.action.MAIN
    sleep 3
  fi
}


kick_amap_cnt=0
check_and_start_amap() {
  if [ ${kick_amap_cnt} -lt 1 ]; then
    local dudu
    dudu=$(ps | grep -c com.dudu.autoui)
    if [ ${dudu} -eq 1 ]; then
      local label_val
      label_val=$(cat "/sdcard/label")
      if [ "sandisk_rw" == "${label_val}" ]; then
        am start com.autonavi.amapauto
        kick_amap_cnt=$((kick_amap_cnt+1))
      fi
    fi
  fi
}

check_and_mount() {
#  echo "${check_num} : check and mount"
  check_num=$((check_num+1))
  for pair in ${mount_points} ; do
    local label=${pair%%:*}
    local dst=${pair##*:}
    check_and_mount_label "${label}" "${dst}"
  done
}

mkdir -p /data/local/ramdisk
check_and_mount_ramdisk() {
  if [ $(mount | grep -c "/data/local/ramdisk") -eq 0 ]; then
    mount -t tmpfs tmpfs /data/local/ramdisk
  fi
}
check_and_mount_ramdisk

PID_EASY_TIER=/data/local/ramdisk/easytier.pid

route_is_ready() {
  ip -4 route show table local_network | grep -Eq '^10\.127\.127\.0/24 dev tun[^ ]* '
}

tun0_is_up() {
  ip link show tun0 | grep -q "UP"
}

check_and_start_easytier() {

  old_pid=$(cat "$PID_EASY_TIER" 2>/dev/null)
  if ! [ -n "$old_pid" ] || ! kill -0 "$old_pid" 2>/dev/null; then
    DEBUG "EasyTier not running, starting it..."
    #nohup /data/local/easytier/easytier-core -c /data/local/easytier/apa.conf >/dev/null 2>&1 </dev/null & echo $! > "${PID_EASY_TIER}"
    nohup /data/local/easytier/easytier-core -c /data/local/easytier/apa.conf >$LOGFILE 2>&1 </dev/null & echo $! > "${PID_EASY_TIER}"
  else
    DEBUG "EasyTier is already running (pid $old_pid)"
  fi
  
  # DEBUG $(/data/local/easytier/easytier-cli peer)
  # add route if not ready
  if tun0_is_up; then
    if ! route_is_ready; then
      DEBUG "Route not ready, adding route..."
      ip -4 route add table local_network 10.127.127.0/24 dev tun0 
    fi
  else
    DEBUG "tun0 is not up"
  fi
}

# endless loop
# shellcheck disable=SC2050
while [ 0 -lt 1 ]; do
	check_and_mount_sdcard
	sleep ${delay_sec}
#	date
	reset_interval=0
	check_and_mount
	if [ ${reset_interval} -gt 0 ]; then
	  delay_sec=${init_delay_sec}
	elif [ ${delay_sec} -lt ${max_delay_sec} ]; then
    delay_sec=$((delay_sec+1))
    check_and_start_app
    check_and_start_amap
    check_and_start_easytier
    # see https://github.com/mmxnuaa/dropbear-mycar-android-package
    /data/local/dropbear/start_sshd.sh
	fi
done

#com.dudu.autoui



# am startservice com.martinmimigames.tinymusicplayer/com.martinmimigames.tinymusicplayer.Service -a android.intent.action.MAIN