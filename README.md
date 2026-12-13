# TangNano20K

Experimenting with the Tang Nano 20K FPGA.


## Install

I decided to use the tooling under Linux - but I have a Windows machine.
These are the installation steps.

### Install WSL/Ubuntu

Add Linux (Ubuntu) to the Windows machine.

- In a command window (eg `cmd`) with _admin rights_ run
  
  ```
  wsl --install
  ```
  
  This create a hypervisor. After a reboot of the PC it installs Ubuntu.
  If not, force install with `wsl --install Ubuntu`.
  
- You might run `wsl --update` to get the latest wsl version.

- Make sure that `wsl --list --verbose` shows version 2 of WSL is running.

- You can start `bash` by typing that command.

- Your Ubuntu directory is mounted in the Windows Explorer.

  ![Ubuntu home](imgs/ubuntu-home-dir.png)
 

### Expose FPGA USB in WSL

We need to expose the _physical_ USB device (the FPGA) to _virtual_ Ubuntu machine.

For this we need an extra tool in windows: the "USB over IP daemon".
After installing this tool, the "exposing" takes two steps "bind" and "attach".
  
- In a command window (eg `cmd`) with _admin rights_ run
  
  ```
  winget install --interactive --exact dorssel.usbipd-win
  ```
  
  Or do the install by hand via [GitHub](https://github.com/dorssel/usbipd-win).
  
  A reboot is needed.
  
- Plug the FPGA into the Windows machine.
  
  In Windows Device Manager it pops up as two COM ports.
  
  ![Tang Nano 20k as two COM ports](imgs/devicemanager.png)

  (Note: if you run the FPGA tooling under Windows instead of Linux,
  You need Zadig to replace the COM drivers with WinUSB driver).
  
- The _bind_ command registers and prepares a USB device as attachable.
  Bind must be run by an admin and is persistent.
  
  In a command window (eg `cmd`) with _admin rights_ run 
  
  ```
  usbipd list
  usbipd bind --busid=<BUSID>
  ```
  
  to first find the `<BUSID>` (in my case `2-2`) of the FTDI device. 
  It is a composite device with Vendor ID 0403 (FTDI) and Product ID 6010, 
  and name `USB Serial Converter A` (and B).
  
  ![usbipd bind](imgs/usbipd.png)
  
- The _attach_ command is the virtual (WSL) equivalent of plugging in a physical device in a PC.

  **Every time the FPGA board is plugged in, we must re`attach` it to WSL.**
  
  In a command window (eg `cmd`) which does not need to be admin, run 
  (with the same `<BUSID>` as before):

  ```
  usbipd attach --wsl  --busid=<BUSID>
  ```
  
  You could make a [batch file](imgs/fpga-attach-wsl.bat) for that.
  
  After the "attach", the two devices are no longer present in Windows Device Manager, 
  instead they pop up in Linux.
  
  ```
  maarten@Dell-laptop:~$ ls /dev/ttyUSB*
  /dev/ttyUSB0  /dev/ttyUSB1
  ```
  
- In Linux, a USB device is typically not usable by a plain user.
  An admin needs to grant users access permissions.

  Make the device (persistently) accessible to plain users. 
  In bash use `sudo` because we need admin rights
  
  ```
  sudo vi /etc/udev/rules.d/99-usb-device.rules
  ```

  and add the line (we could make it more specific by adding USB vendor ID etc)
    
  ```
  SUBSYSTEM=="usb", MODE="0666"
  ```
    
  Reload the udev rules and trigger re-evaluating all devices.
  
  ```
  sudo udevadm control --reload-rules
  sudo udevadm trigger
  ```

  
### FPGA tooling 

Install FPGA tooling, we go for yosys.

- Download from [yosys – Yosys Open SYnthesis Suite](https://github.com/YosysHQ/yosys) page _releases_.

- I used 7-zip to unzip `oss-cad-suite-linux-x64-20261205.tgz` to `oss-cad-suite-linux-x64-20261205.tar`.

- Copy the file to the Ubuntu home directory and execute `tar xvf oss-cad-suite-linux-x64-20261205.tar`.
  You must run this in Linux because there are file system links present.
  
- Test if the tooling can reach the FPGA, note the `source oss-cad-suite/environment`

  ```bash
  maarten@Dell-laptop:~$ ls -al
  total 36
  drwxr-x---  5 maarten maarten 4096 Dec 10 23:49 .
  drwxr-xr-x  3 root    root    4096 Dec 10 22:54 ..
  -rw-------  1 maarten maarten   11 Dec 10 22:54 .bash_history
  -rw-r--r--  1 maarten maarten  220 Dec 10 22:54 .bash_logout
  -rw-r--r--  1 maarten maarten 3771 Dec 10 22:54 .bashrc
  drwxr-x---  4 maarten maarten 4096 Dec 10 22:54 .cache
  drwxr-x---  3 maarten maarten 4096 Dec 10 22:54 .config
  -rw-rw-r--  1 maarten maarten    0 Dec 10 22:54 .motd_shown
  -rw-r--r--  1 maarten maarten  807 Dec 10 22:54 .profile
  drwxr-xr-x 12 maarten maarten 4096 Dec  5 09:48 oss-cad-suite
  maarten@Dell-laptop:~$ source oss-cad-suite/environment
  ⦗OSS CAD Suite⦘ maarten@Dell-laptop:~$ openFPGALoader -b tangnano20k --detect
  Jtag frequency : requested 6.00MHz    -> real 6.00MHz
  index 0:
          idcode 0x81b
          manufacturer Gowin
          family GW2A
          model  GW2A(R)-18(C)
          irlength 8
  ⦗OSS CAD Suite⦘ maarten@Dell-laptop:~$
  ```
  
  Contact!

### Other

I plan to use `make` for the FPGA tooling, so I installed it

```
sudo apt install make
```


### Recall

Each time we open a new _bash_, we have to run `source oss-cad-suite/environment` to 
add yosys to the environment.

Each time we plug the FPGA, we have to run the `usbipd bind --busid=<BUSID>` 
or the batch file with that command in _Windows_.

The `gowin_pack` step in the makefiles used in below projects gives a user warning, three times,
that some Python package is missing. It is just a warning.

 
## Examples

- [001gate](projs/001gate) an AND gate between S1/S2 and LED0.
- [002gates](projs/002gates) LED0 shows S1, LED1 shows S2, LED4 shows S1 AND S2, LED5 shows S1 OR S2.
- [003srff](projs/003srff) set/reset flip flop: LED0 shows S1, LED1 shows S2, LED4 shows QN, LED5 shows Q.
   This example has a loop, so I added --ignore-loops to nextpnr;
   this bypasses timing checks around the loop. I guess I violate some Verilog rules I'm not aware of.
- [004srff](projs/003srff) set/reset flip flop: LED0 shows S1, LED1 shows S2, LED4 shows QN, LED5 shows Q.
   This example uses a `reg` instead of looped NOR ports. But again, I'm violating some Verilog rules I'm not yet aware of.

(end)

