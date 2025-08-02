# Recon Automation 🔍

Automates domain reconnaissance: subdomain enumeration, live host detection, port scanning, and screenshot capture.

## 🛠️ Tools Used
- [Sublist3r](https://github.com/aboul3la/Sublist3r)
- [httprobe](https://github.com/tomnomnom/httprobe)
- [nmap](https://nmap.org/)
- [EyeWitness](https://github.com/FortyNorthSecurity/EyeWitness)

## 🚀 Features
- Automatically installs missing tools (asks permission)
- Probes and filters only live HTTPS hosts
- Uses EyeWitness for screenshots
- Nmap scan results saved

## 📦 Setup Requirements

Before running:
```bash
sudo apt update
sudo apt install python3-pip golang git nmap -y
pip3 install sublist3r
