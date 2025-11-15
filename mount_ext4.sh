# NOTE: "busybox mount" works while "mount" will fail with "invalid parameter"

# NOTE!!!!: the partition MUST be format on the device(adb shell) using  "mke2fs -L sandisk -t ext4 /dev/block/sdb2"
# partition formated by using ubuntu format will fail to mount with error "invalid parameter"
# maybe the android version is too old


busybox mount -o rw,nosuid,nodev,relatime,errors=remount-ro -t ext4 /dev/block/sda1 /mnt/media_rw/ttt
