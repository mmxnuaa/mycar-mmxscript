#!/system/bin/busybox sh
#!/usr/bin/busybox sh
#!/usr/bin/busybox sh -x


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

mount_points="
  JinSun:/data/local/mmxdisk/JinSun \
  Netac:/data/local/mmxdisk/Netac \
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


check_and_fix_usbotg() {
  #echo check and fix usb
  local label_val=$(cat "/storage/usbotg/label")
  #echo label is ${label_val}
  if [ "sandisk_rw" != "${label_val}" ]; then
    local dev
    dev=$(find_sandisk_rw_dev)
    echo dev is ${dev}
    if [ "${dev}" != "" ]; then
      local dev_path=/dev/block/${dev}
#      mount -t vfat -o rw,dirsync,nosuid,nodev,noexec,relatime,uid=1023,gid=1023,fmask=0007,dmask=0007,allow_utime=0020,codepage=437,iocharset=iso8859-1,shortname=mixed,utf8,errors=remount-ro "${dev_path}" "/mnt/media_rw/usbotg"
      echo mount -t vfat -o rw "${dev_path}" "/storage/usbotg"
#/dev/block/vold/8:17 /mnt/media_rw/usbotg vfat rw,dirsync,nosuid,nodev,noexec,relatime,uid=1023,gid=1023,fmask=0007,dmask=0007,allow_utime=0020,codepage=437,iocharset=iso8859-1,shortname=mixed,utf8,errors=remount-ro 0 0
#/dev/fuse /storage/usbotg fuse rw,nosuid,nodev,noexec,relatime,user_id=1023,group_id=1023,default_permissions,allow_other 0 0
#/dev/block/sdb1 /storage/usbotg vfat rw,relatime,fmask=0000,dmask=0000,allow_utime=0022,codepage=437,iocharset=iso8859-1,shortname=mixed,errors=remount-ro 0 0

      sleep 5
    fi
#  else
#    echo usbotg mounted, pass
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
      label_val=$(cat "/storage/usbotg/label")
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

# endless loop
# shellcheck disable=SC2050
while [ 0 -lt 1 ]; do
	sleep ${delay_sec}
#	date
	reset_interval=0
	#check_and_fix_usbotg
	check_and_mount
	if [ ${reset_interval} -gt 0 ]; then
	  delay_sec=${init_delay_sec}
	elif [ ${delay_sec} -lt ${max_delay_sec} ]; then
    delay_sec=$((delay_sec+1))
    check_and_start_app
    check_and_start_amap
	fi
done

#com.dudu.autoui



}# am startservice com.martinmimigames.tinymusicplayer/com.martinmimigames.tinymusicplayer.Service -a android.intent.action.MAIN