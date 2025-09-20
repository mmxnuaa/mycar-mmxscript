#!/usr/bin/busybox sh
#!/usr/bin/busybox sh -x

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
	
