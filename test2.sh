#!/usr/bin/busybox sh
#!/system/bin/busybox sh
#!/usr/bin/busybox sh -x

find_sandisk_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.4/1-1.1.4:1.0 -type d -name "sd*2" -exec busybox basename {} \;
}

find_JinSun_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.2/1-1.1.2:1.0 -type d -name "sd*1" -exec busybox basename {} \;
}

find_Netac_dev() {
  busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.1/1-1.1.1.3/1-1.1.1.3:1.0 -type d -name "sd*1" -exec busybox basename {} \;
}

#indirect_val_get() {
#    local val
#    val=$(eval "echo \"\$$1\"")
#    eval "echo \"\$$val\""
#}

mount_points="
  sandisk:/data/local/tmp/sandisk \
  JinSun:/data/local/tmp/JinSun \
  Netac:/data/local/tmp/Netac \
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

  echo "mount ${label} on ${dev_path} to ${dst}"
  line_cnt=$(mount |grep "${dev_path}" |grep -c "${dst}")
  if [ "${line_cnt}" -gt 0 ]; then
    echo "${dev_path} --> ${dst} exist"
    if [ "${label}" == "$(cat "${label_file}")" ]; then
      echo "label match, ignore"
      return
    fi
    echo "label not exist or not match, umount"
    umount "${dst}"
  fi

  reset_interval=1
  if [ "${dev_name}" != "" ] && [ -e "${dev_path}" ]; then
    echo "mount -o ro -t ext4 ${dev_path} ${dst}"
  else
    echo "dev not exist"
  fi
}

check_and_mount() {
  echo "${check_num} : check and mount"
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
	reset_interval=0
	check_and_mount
	if [ ${reset_interval} -gt 0 ]; then
	  delay_sec=${init_delay_sec}
	elif [ ${delay_sec} -lt ${max_delay_sec} ]; then
    delay_sec=$((delay_sec+1))
	fi
done
	

/dev/block/vold/8:17 /mnt/media_rw/usbotg vfat rw,dirsync,nosuid,nodev,noexec,relatime,uid=1023,gid=1023,fmask=0007,dmask=0007,allow_utime=0020,codepage=437,iocharset=iso8859-1,shortname=mixed,utf8,errors=remount-ro 0 0
/dev/fuse /storage/usbotg fuse rw,nosuid,nodev,noexec,relatime,user_id=1023,group_id=1023,default_permissions,allow_other 0 0
root@g0009h:/sys/class/misc/cis_mcu_mpu #

=== otg
./1-1/1-1.1/1-1.1.3/1-1.1.3:1.0/host5/target5:0:0/5:0:0:0/block/sdc
./1-1/1-1.1/1-1.1.3/1-1.1.3:1.0/host5/target5:0:0/5:0:0:0/block/sdc/sdc1
./1-1/1-1.2/1-1.2:1.0/host3/target3:0:0/3:0:0:0/block/sda
./1-1/1-1.2/1-1.2:1.0/host3/target3:0:0/3:0:0:0/block/sda/sda1
./1-1/1-1.4/1-1.4:1.0/host4/target4:0:0/4:0:0:0/block/sdb
./1-1/1-1.4/1-1.4:1.0/host4/target4:0:0/4:0:0:0/block/sdb/sdb1
./1-1/1-1.4/1-1.4:1.0/host4/target4:0:0/4:0:0:0/block/sdb/sdb2

=== host
./1-1/1-1.1/1-1.1.1/1-1.1.1.3/1-1.1.1.3:1.0/host2/target2:0:0/2:0:0:0/block/sdc
./1-1/1-1.1/1-1.1.1/1-1.1.1.3/1-1.1.1.3:1.0/host2/target2:0:0/2:0:0:0/block/sdc/sdc1
./1-1/1-1.1/1-1.1.2/1-1.1.2:1.0/host0/target0:0:0/0:0:0:0/block/sda
./1-1/1-1.1/1-1.1.2/1-1.1.2:1.0/host0/target0:0:0/0:0:0:0/block/sda/sda1
./1-1/1-1.1/1-1.1.4/1-1.1.4:1.0/host1/target1:0:0/1:0:0:0/block/sdb
./1-1/1-1.1/1-1.1.4/1-1.1.4:1.0/host1/target1:0:0/1:0:0:0/block/sdb/sdb1
./1-1/1-1.1/1-1.1.4/1-1.1.4:1.0/host1/target1:0:0/1:0:0:0/block/sdb/sdb2


Intent intent = new Intent();
intent.setAction("com.autonavi.map.Navigation");
intent.putExtra("sourceName", "我的位置");
intent.putExtra("sourceStreet", "北京市");
intent.putExtra("endName", "北京故宫");
intent.putExtra("endStreet", "故宫路");
intent.putExtra("dev", 1); // 1 表示驾车
intent.putExtra("style", 0); // 0 表示普通导航
startActivity(intent);


 adb shell am start -n com.example.app/.MainActivity --es "key_name" "string_value"


/system/bin/hostapd-e/data/misc/wifi/entropy.bin/data/misc/wifi/hostapd.conf

/system/bin/dnsmasq--keep-in-foreground--no-resolv--no-poll--dhcp-authoritative--dhcp-option-force=43,ANDROID_METERED--pid-file--dhcp-range=192.168.42.2,192.168.42.254,1h--dhcp-range=192.168.43.2,192.168.43.254,1h--dhcp-range=192.168.44.2,192.168.44.254,1h--dhcp-range=192.168.45.2,192.168.45.254,1h--dhcp-range=192.168.46.2,192.168.46.254,1h--dhcp-range=192.168.47.2,192.168.47.254,1h--dhcp-range=192.168.48.2,192.168.48.254,1h--dhcp-range=192.168.49.2,192.168.49.254,1h

