#!/system/bin/busybox sh
#!/usr/bin/busybox sh
#!/usr/bin/busybox sh -x

sandisk_1=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.1/1-1.1.1:1.0 -type d -name "sd*1" -exec busybox basename {} \;)
sandisk_2=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.1/1-1.1.1:1.0 -type d -name "sd*2" -exec busybox basename {} \;)
tf1=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.4/1-1.1.4:1.0 -type d -name "sd*1" -exec busybox basename {} \;)
tf2=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.3/1-1.1.3:1.0 -type d -name "sd*1" -exec busybox basename {} \;)

echo sandisk_1: ${sandisk_1}
echo sandisk_2: ${sandisk_2}
echo tf1: ${tf1}
echo tf2: ${tf2}
#if test -f /dev/block/platform/mt_usb/${sandisk_2}; then
#if [ -e /dev/block/platform/mt_usb/${sandisk_2} ] then
#  echo "File exists and is a regular file."
  busybox mount -r -t vfat /dev/block/platform/mt_usb/${sandisk_2} /data/local/tmp/sandisk
#else
#  echo /dev/block/platform/mt_usb/${sandisk_2} not exist
#fi
#if test -f /dev/block/platform/mt_usb/${tf1}; then
#  echo "File exists and is a regular file."
  busybox mount -r -t vfat /dev/block/platform/mt_usb/${tf1} /data/local/tmp/tf1
#else
#  echo /dev/block/platform/mt_usb/${tf1} not exist
#fi
#if test -f /dev/block/platform/mt_usb/${tf2}; then
#  echo "File exists and is a regular file."
  busybox mount -r -t vfat /dev/block/platform/mt_usb/${tf2} /data/local/tmp/tf2
#else
#  echo /dev/block/platform/mt_usb/${tf2} not exist
#fi
exit

mountlist="/dev/block/platform/mtk-msdc.0/by-name/frp:/mnt/ddd \
  /dev/kkk:/mnt/kkk"


checkcnt=1
check_and_mount() {
  echo "${checkcnt} : check and mount"
  checkcnt=$((checkcnt+1))
  for pair in ${mountlist} ; do
    dev=${pair%%:*}
    dst=${pair##*:}
    #echo mount ${dev} to ${dst}
    line_cnt=`mount |grep ${dev} |grep ${dst} |wc -l`
    if [ ${line_cnt} -gt 0 ]; then
      echo ${dev} --> ${dst} exist
    else
      echo mount -o ro -t ext4 ${dev} ${dst}
    fi
  done
}

# endless loop
# shellcheck disable=SC2050
while [ 0 -lt 1 ]; do
	sleep 10
	check_and_mount
done
	
