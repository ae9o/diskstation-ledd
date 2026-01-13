#!/bin/bash

# Turns the LEDs on/off depending on the actions of the hd-idle service.
#
# Copyright (C) 2026 Alexei Evdokimenko <aevdokimenkosd@gmail.com>
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.

# Disks must be defined exactly as they are specified in your "/etc/default/hd-idle" file.
DISK1="/dev/sda"
DISK2="/dev/sdb"

# LEDs must be defined exactly as they are specified in your model's DTS file.
LED1="/sys/class/leds/ds216j:green:disk1"
LED2="/sys/class/leds/ds216j:green:disk2"

# This delay is necessary to avoid collision with the signal from the controller,
# which is sent to the LED at the moment of switching the disk operating mode.
DELAY=2

journalctl --follow --since=now --output=cat --unit=hd-idle | \
    while read message; do
        case $message in
            "$DISK1 spindown")
                sleep $DELAY
                echo "LED1 off"
                echo 1 > $LED1/brightness # here and below, the signal is inverted
                ;;
             "$DISK1 spinup")
                sleep $DELAY
                echo "LED1 on"
                echo 0 > $LED1/brightness
                echo default > $LED1/trigger
                ;;
             "$DISK2 spindown")
                sleep $DELAY
                echo "LED2 off"
                echo 1 > $LED2/brightness
                ;;
             "$DISK2 spinup")
                sleep $DELAY
                echo "LED2 on"
                echo 0 > $LED2/brightness
                echo default > $LED2/trigger
                ;;
        esac
    done
