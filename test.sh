#!/usr/bin/busybox sh
#!/system/bin/busybox sh
#!/usr/bin/busybox sh -x

sandisk=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.4/1-1.1.4:1.0 -type d -name "sd*2" -exec busybox basename {} \;)
tf1=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.2/1-1.1.2:1.0 -type d -name "sd*1" -exec busybox basename {} \;)
tf2=$(busybox find /sys/devices/platform/mt_usb/musb-hdrc.0.auto/usb1/1-1/1-1.1/1-1.1.1/1-1.1.1.3/1-1.1.1.3:1.0 -type d -name "sd*1" -exec busybox basename {} \;)

sandisk=kkkkk
echo sandisk: ${sandisk}
echo tf1: ${tf1}
echo tf2: ${tf2}

    VAR_NAME="MY_VARIABLE"
    MY_VARIABLE="Hello from indirect expansion!"
    eval "echo \"\$$VAR_NAME\""

#aaa=sandisk
aaa=tf1
eval "echo \"\$$aaa\""
exit
mountlist="
  sandisk:/data/local/tmp/sandisk \
  tf1:/data/local/tmp/tf1 \
  tf2:/data/local/tmp/tf2 \
  "

checkcnt=1


check_and_mount_label() {
  label=$1
  dev=${echo $(echo ${label}) }
  echo mount ${label} on ${dev} to ${dst}
  line_cnt=`mount |grep ${dev} |grep ${dst} |wc -l`
  if [ ${line_cnt} -gt 0 ]; then
    echo ${dev} --> ${dst} exist
    if [ "${label}" == "$(cat ${dst})" ]; then
      echo "label match, ignore"
      return
    fi
    echo "label not exist or not match, umount"
    umount ${dst}
  fi

  if [ -e "$dev" ]; then
    echo mount -o ro -t ext4 ${dev} ${dst}
  else
    echo "dev not exist"
  fi
}

check_and_mount() {
  echo "${checkcnt} : check and mount"
  checkcnt=$((checkcnt+1))
  for pair in ${mountlist} ; do
    label=${pair%%:*}
    dst=${pair##*:}
    check_and_mount_label ${label} ${dst}
  done
}

# endless loop
# shellcheck disable=SC2050
#while [ 0 -lt 1 ]; do
#	sleep 10
	check_and_mount
#done
	

