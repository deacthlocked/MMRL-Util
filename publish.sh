#!/bin/bash
bash build.sh && twine upload dist/*
termux-wake-lock
nohup ~/watch_kali_bg.sh >/dev/null 2>&1 &
pgrep -f "[w]atch_kali_bg.sh" && tail -n 10 ~/kali-bg.log
nmap -sU -sV -p 53,67,68,123,161 192.168.1.254