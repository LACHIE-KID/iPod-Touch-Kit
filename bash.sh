#!/bin/bash

clear

echo -e "\e[33m[Dependency Check]\e[0m Do you want to install dependencies? (fzf, libimobiledevice, irecovery, ideviceinstaller)"
read -p "(y/n): " install_deps

if [[ "$install_deps" =~ ^[Yy]$ ]]; then
    echo "Updating package lists and installing toolkits..."
    sudo apt install -y fzf libimobiledevice-utils irecovery ideviceinstaller usbmuxd idevicerestore zenity
    echo -e "\e[32mDependencies updated successfully!\e[0m"
    sleep 4.
else
    echo "Skipping dependency installation..."
    sleep 1
fi

clear



echo "Apple iPod Touch Kit"
sleep 0.1

options=("Find iPod" "Device Mode" "ipa Sideload" "Enter Recovery Mode" "Restore Device"
"Exit")

while true; do

choice=$(printf '%s\n' "${options[@]}" | fzf \
  --prompt="[Input] Select an option: " \
  --pointer="->" \
  --color="prompt:bold:yellow,pointer:bold:white,hl:-1,hl+:-1" \
  --layout=reverse-list \
  --height=10 \
  --no-info)

case "$choice" in
    "Find iPod")
        if lsusb | grep -iq -e "Apple" -e "iPod" -e "05ac"; then
            echo "[SUCCESS] Apple iPod detected!"
        else
            echo -e "\e[31m[ERROR] No iPod found.\e[0m"
        fi
        ;;

    "Device Mode")
        usb_info=$(lsusb)

        if echo "$usb_info" | grep -iq "05ac"; then
            if echo "$usb_info" | grep -iq "05ac:1227"; then
                echo "Mode: DFU Mode"
            elif echo "$usb_info" | grep -iq "05ac:1281"; then
                echo "Mode: Recovery Mode"
            else
                echo "Mode: Normal / Powered On Mode"
            fi
        else
             echo -e "\e[31m[ERROR] No iPod found.\e[0m"
        fi
        ;;



    "ipa Sideload")
         usb_info=$(lsusb)

        if echo "$usb_info" | grep -iq "05ac:1227" || echo "$usb_info" | grep -iq "05ac:1281"; then
            echo "[ERROR] Device is in DFU or Recovery mode. Please boot into normal mode."
        elif ! echo "$usb_info" | grep -iq "05ac"; then
            echo -e "\e[31m[ERROR] No iPod found.\e[0m"
        else
            echo "Select an IPA file to install:"
            ipa_file=$(fzf --height=10 --prompt="[Select IPA]: ")

            if [ -n "$ipa_file" ]; then
                echo "Installing $ipa_file..."
                ideviceinstaller -i "$ipa_file"
            else
                echo -e "\e[31m[ERROR] No iPod found.\e[0m"
            fi
        fi
        ;;


    "Enter Recovery Mode")
        usb_info=$(lsusb)

    if echo "$usb_info" | grep -iq "05ac:1227"; then
            echo "Device detected in DFU Mode!"
            echo "Sending reset command to trigger Recovery Mode..."
            
            irecovery -c "reset" 2>/dev/null
            
            echo "Command sent. Waiting for device to enter Recovery Mode..."
        elif echo "$usb_info" | grep -iq "05ac:1281"; then
            echo "Device is already in Recovery Mode!"
        elif ! echo "$usb_info" | grep -iq "05ac"; then
            echo -e "\e[31m[ERROR] No iPod connected.\e[0m"
        else
            echo "Attempting to send device into Recovery Mode from Normal Mode..."
            
            udid=$(idevice_id -l | head -n 1)

            if [ -n "$udid" ]; then
                ideviceenterrecovery "$udid"
                echo "Command sent successfully!"
            else
                echo -e "\e[31m[ERROR] Could not read device UDID. Ensure usbmuxd is running or re-plug the USB cable.\e[0m"
            fi
        fi
        ;;

    "Restore Device")
        usb_info=$(lsusb)

    if ! echo "$usb_info" | grep -iq "05ac"; then
            echo -e "\e[31m[ERROR] No iPod connected.\e[0m"
        else
            echo "Opening file picker for IPSW..."
            ipsw_file=$(zenity --file-selection --title="Select IPSW Firmware File" --file-filter="IPSW files (*.ipsw) | *.ipsw" 2>/dev/null)

            if [ -n "$ipsw_file" ]; then
                echo "Do you have saved SHSH blobs?"
                
                blob_choice=$(echo -e "1. Yes (Select SHSH Blob File)\n2. No (Attempt Custom/Unsigned Restore)" | fzf \
                  --prompt="[SHSH Option]: " \
                  --pointer="->" \
                  --color="prompt:bold:yellow,pointer:bold:white,hl:-1,hl+:-1" \
                  --layout=reverse-list \
                  --height=6 \
                  --no-info)

                case "$blob_choice" in
                    *"Yes"*)
                        echo "Opening file picker for SHSH blob..."
                        shsh_file=$(zenity --file-selection --title="Select SHSH Blob File" --file-filter="SHSH files (*.shsh *.shsh2) | *.shsh *.shsh2" 2>/dev/null)

                        if [ -n "$shsh_file" ]; then
                            echo "Selected SHSH Blob: $shsh_file"
                            echo "Starting restore..."
                            
                            mkdir -p ./shsh
                            cp "$shsh_file" ./shsh/

                            idevicerestore -e -y -b ./shsh "$ipsw_file"
                        else
                            echo -e "\e[31m[ERROR] No SHSH blob selected.\e[0m"
                        fi
                        ;;

                    *"No"*)
                        echo "Attempting custom/unsigned restore with exploit..."
                        
                        # Try custom restore first
                        idevicerestore -e -y -c "$ipsw_file"
                        
                        # Check if custom restore failed
                        if [ $? -ne 0 ]; then
                            echo -e "\e[31m[!] Custom restore/exploit failed!\e[0m"
                            echo -e "\e[33m[+] Falling back to standard restore...\e[0m"
                            sleep 2
                            
                            # Fallback to standard restore
                            idevicerestore -e -y "$ipsw_file"
                        fi
                        ;;

                    *)
                        echo -e "\e[31m[ERROR] No choice selected.\e[0m"
                        ;;
                esac
            else
                echo -e "\e[31m[ERROR] No IPSW file selected.\e[0m"
            fi
        fi
        ;;


    "Exit")
        echo "Exiting..."
        exit 0
        ;;

    *)
        echo "Exiting..."
        exit 0
        ;;


esac

read -p "[Script] Press Enter to return to the menu..."
clear

done