#!/system/bin/sh
log -p e -t VBUS-SWITCH "shell vbus down and up"
UDISK_PATH="/mnt/media_rw/usbotg"
STR1=`busybox mount | grep $UDISK_PATH | busybox awk '{print $3}' | busybox tail -n 1`
if [ ! -z  $STR1 ]; then
   log -p e -t VBUS-SWITCH "first find udisk $STR1, do nothing"
else
   NUMS=`busybox lsusb | busybox wc -l`
   if [ $NUMS == "3" ] || [ $NUMS == "2" ]; then
      log -p e -t VBUS-SWITCH "No any device node, switch once!"
      echo 0 > /sys/class/misc/cis_mcu_mpu/vbus
      sleep 1
      echo 1 > /sys/class/misc/cis_mcu_mpu/vbus
   fi
fi

#echo mmx >> /data/local/tmp/mmxusb.txt
#id >> /data/local/tmp/mmxusb.txt
#date >> /data/local/tmp/mmxusb.txt
#ps >> /data/local/tmp/mmxusb.txt
#echo =========== >> /data/local/tmp/mmxusb.txt

/data/local/mount_disk.sh & 

