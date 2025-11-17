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

mount_points="
  sandisk:/data/local/mmxdisk/sandisk \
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
  local line_cnt
  line_cnt=$(mount |grep -c /mnt/media_rw/usbotg)
  if [ "${line_cnt}" -lt 1 ]; then
    local dev
    dev=$(find_sandisk_rw_dev)
    if [ "${dev}" != "" ]; then
#      echo "try fixing usbotg"
      echo 0 > /sys/class/misc/cis_mcu_mpu/usb1_otg_host_mode
      sleep 5
    fi
#  else
#    echo usbotg mounted, pass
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
	check_and_fix_usbotg
	check_and_mount
	if [ ${reset_interval} -gt 0 ]; then
	  delay_sec=${init_delay_sec}
	elif [ ${delay_sec} -lt ${max_delay_sec} ]; then
    delay_sec=$((delay_sec+1))
	fi
done


