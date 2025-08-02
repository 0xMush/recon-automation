#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

install_tool() {
    tool=$1
    install_cmd=$2

    echo -e "${RED}[-] $tool is not installed.${NC}"
    read -p "Do you want to install $tool? (y/n): " choice
    if [[ "$choice" == "y" ]]; then
        echo -e "${GREEN}[+] Installing $tool...${NC}"
        eval "$install_cmd"
    else
        echo -e "${RED}[-] $tool is required. Exiting.${NC}"
        exit 1
    fi
}

command -v sublist3r >/dev/null 2>&1 || install_tool "sublist3r" "pip3 install sublist3r"
command -v httprobe >/dev/null 2>&1 || install_tool "httprobe" "go install github.com/tomnomnom/httprobe@latest && export PATH=\$PATH:\$HOME/go/bin"
command -v nmap >/dev/null 2>&1 || install_tool "nmap" "sudo apt install -y nmap"
[ ! -d "EyeWitness" ] && {
    echo -e "${RED}[-] EyeWitness not found.${NC}"
    read -p "Do you want to clone and set up EyeWitness? (y/n): " ew
    if [[ "$ew" == "y" ]]; then
        git clone https://github.com/FortyNorthSecurity/EyeWitness.git
        cd EyeWitness/setup
        sudo ./setup.sh
        cd ../..
    else
        echo -e "${RED}[-] EyeWitness is required. Exiting.${NC}"
        exit 1
    fi
}

if [ $# -gt 2 ]; then
    echo "Usage: ./recon.sh <domain> [optional_subdomain_filter]"
    exit 1
fi

domain=$1
[ ! -d "thirdlevels" ] && mkdir thirdlevels
[ ! -d "scans" ] && mkdir scans
[ ! -d "eyewitness" ] && mkdir eyewitness

pwd=$(pwd)

echo "[*] Gathering subdomains with Sublist3r..."
sublist3r -d $domain -o final.txt

echo $domain >> final.txt

echo "[*] Compiling third-level domains..."
cat domain-test.txt | grep -Po "(\w+\.\w+\.\w+)" | sort -u >> third-level.txt

echo "[*] Gathering full third-level domains with Sublist3r..."
for sub in $(cat third-level.txt); do
    sublist3r -d $sub -o thirdlevels/$sub.txt
    cat thirdlevels/$sub.txt | sort -u >> final.txt
done

echo "[*] Probing for alive third-levels..."
if [ $# -eq 2 ]; then
    cat final.txt | sort -u | grep -w $2 | httprobe -s -p https:443 | sed 's/https\?:\/\///' | tr -d ":443" > probed.txt
else
    cat final.txt | sort -u | httprobe -s -p https:443 | sed 's/https\?:\/\///' | tr -d ":443" > probed.txt
fi

echo "[*] Scanning for open ports..."
nmap -iL probed.txt -T5 -oA scans/scanned.txt

echo "[*] Running EyeWitness..."
cd EyeWitness
python3 EyeWitness.py -f "$pwd/probed.txt" --web -d ../eyewitness --all-protocols
cd ..
