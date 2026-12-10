# TangNano20K

Experimenting with the Tang Nano 20K FPGA.


## Install

I decided to use the tooling under Linux - but I have a Windows machine.
These are the installation steps.

- Add Linux to the Windows machine.

  - In a command window (eg `cmd`) with _admin rights_ run
    
    ```
    wsl --install
    ```
    
    This create a hypervisor. After a reboot of the PC
    it installs Ubuntu.
    
  - You might run `wsl --update` to get the latest wsl version.
  
  - Make sure that `wsl --list --verbose` shows version 2 of WSL is running.
  
  Note: to delete WSL use "Turn Windows features on and off".
  
- We need to expose the physical USB device (the FPGA) to Ubuntu.
  For this we need an extra tool in windows: the "USB over IP daemon".
  After install, the exposing takes two steps "bind" and "attach".
  
  - In a command window (eg `cmd`) with _admin rights_ run
    
    ```
    winget install --interactive --exact dorssel.usbipd-win
    ```
    
    Or do the install by hand via [GitHub](https://github.com/dorssel/usbipd-win).
    
  - The _bind_ command registers and prepares a driver as attachable.
    Bind must be run by an admin and is peristent.
    Plug the FPGA into the Windows machine.
    In a command window (eg `cmd`) with _admin rights_ run 
    
    ```
    usbipd list
    usbipd bind --busid=<BUSID>
    ```
    
    to first find the `<BUSID>` (in my case `2-2`) of the FTDI device. 
    It is a composite device with Vendor ID 0403 (FTDI) and Product ID 6011, 
    and name `USB Serial Converter A` (and B).
    
  - The _attach_ command is the virtual (WSL) equivalent of plugging in a physical device in a PC.
  
    **Every time the FPGA board is plugged in, we must re`attach` it to WSL.**
    In a command window (eg `cmd`) which does not need to be admin, run 
    (with the same `<BUSID>` as before):
  
    ```
    usbipd attach --wsl  --busid=<BUSID>
    ```
      
- In Linux, a USB device is typically not usable by a plain user.
  An admin needs to grant users access permissions.

  - After inserting the FPGA and the attach command, run (install) in a bash shell

    ```
    lsusb
    ```

    and find the new device.

  - Make the device accessible to plain users. In bash use `sudo` because we need admin rights
  
    ```
    sudo vi /etc/udev/rules.d/99-usb-device.rules
    ```

    and add the line
    
    ```
    SUBSYSTEM=="usb", ATTR{idVendor}=="2341", ATTR{idProduct}=="0043", MODE="0660", GROUP="plugdev", TAG+="uaccess"
    ```

    `TAG+="uaccess"` 
    Grants read/write access dynamically to the active local desktop session user via `systemd-logind` 
    (best for desktop workstations; works without adding the user to a group).

    `GROUP="plugdev", MODE="0660"`: Grants group read/write access to members of `plugdev` 
    (or another existing group such as `dialout` for serial devices), 
    useful for headless or multi-user access.

    `MODE="0666"`: Grants read/write access to all local users 
    (simplest for local single-user dev machines, though less restrictive than group or uaccess rules).
    
  - We might need to create a `plugdev` group and add the user
  - 
    ```
    sudo groupadd -f plugdev
    sudo usermod -aG plugdev "$USER"
    ```
    
  - Reload the udev rules
  
    ```
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    ```
  
  - Check presence of the device; we should find two with
  
    ```
    ls -l /dev/ttyUSB*
    ```

   Can we do a simple write test?
   Like `echo sometext > /dev/ttyUSB0`.
  What about `openFPGSLoader -b tangnano20k --detect`.
  
(end)

