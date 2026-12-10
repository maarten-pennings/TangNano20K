@ECHO OFF

REM Attach "Tang nano 20k" USB composite device to WSL-2
REM In WSL file /etc/udev/rules.d/99-usb-wsl.rules must have line SUBSYSTEM=="usb", MODE="0666"

REM usbipd list
REM usbipd bind --busid 2-2

usbipd attach --wsl --busid 2-2
