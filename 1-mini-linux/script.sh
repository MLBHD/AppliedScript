#!/bin/bash
#
# Detta skript samlar in grundläggande systeminformation (RECON)
#
# Kan användas för följande attacker:
# - Privilegieeskalering via sårbar kernel (uname -a)
# - Privilegieeskalering via gruppmedlemskap, t.ex. sudo (groups)
# - Riktade attacker mot användare med inloggningsskal (/etc/passwd)
# - Lateral förflyttning i nätverket (ip addr, ip route)
# - Utnyttjande av sårbara tjänster (systemctl)
#
# Author: Marvin Cabral Berg

clear

#Definierar färger och stil för utskrifter
if [ -t 1 ]; then
    BOLD="\033[1m"
    CYAN="\033[36m"
    GREEN="\033[32m"
    YELLOW="\033[33m"
    RESET="\033[0m"
else
    BOLD=""
    CYAN=""
    GREEN=""
    YELLOW=""
    RESET=""
fi

#Definierar en funktion för att skriva ut rubriker med färg och stil
section() {
    printf "\n${YELLOW}${BOLD}[+]${RESET} ${CYAN}${BOLD}--- %s ---${RESET}\n" "$1"
}

#Rubrik för hela skriptet
header() {
    printf "${GREEN}${BOLD}==========================================${RESET}\n"
    printf "${GREEN}${BOLD} SYSTEMINFO - LINUX${RESET}\n"
    printf "${GREEN}${BOLD}==========================================${RESET}\n"
}

header

#ANVÄNDARE
#Användare som har aktivt shell
section "Användare med aktivt shell"
cat /etc/passwd | grep "sh$"
echo ""

#Visar vilka grupper användaren tillhör
section "Visar vilka grupper användaren tillhör"
groups 
echo ""

#HÅRDVARU
#Minnesanvändning
section "Minnesanvändning"
free -h
echo ""

#Diskutrymme och användning
section "Diskutrymme och användning"
df -a
echo ""

#CPU-information (modeller, kärnor och trådar)
section "CPU-information (modeller, kärnor och trådar)"
lscpu
echo ""

#NÄTVERK
#Alla nätverksgränssnitt och IP-adresser
section "Alla nätverksgränssnitt och IP-adresser"
ip addr
echo ""

#Routingtabell
section "Routingtabell"
ip route
echo ""

#PROGRAM OCH SYSTEM
#Information om OS, kernel, arkitektur
section "Information om OS, kernel, arkitektur"
uname -a
echo ""

#Ögonblicksbild av processer i den aktuella terminalen
section "Processer i den aktuella terminalen"
ps
echo ""

#Aktiva/passiva tjänster (systemd)
section "Aktiva/passiva tjänster (systemd)"
systemctl list-unit-files --type=service --state=enabled
echo ""

#PRIVILEGIEESKALERING
#Kontrollerna nedan bygger på LinPEAS:
#https://github.com/peass-ng/PEASS-ng/tree/master/linPEAS

#SUID-filer körs med ägarens rättigheter, ofta root
#Källa: linpeas.sh rad 23745:
#  find $ROOT_FOLDER -perm -4000 -type f ! -path "/dev/*" 2>/dev/null
#-xdev gör att andra filsystem, t.ex. Windows-disken i WSL, inte genomsöks
section "SUID-filer"
find / -xdev -perm -4000 -type f -exec ls -l {} + 2>/dev/null
echo ""

#Capabilities ger ett program vissa root-rättigheter utan SUID
#Källa: linpeas.sh rad 24096:
#  getcap -r / 2>/dev/null | head -n 51
section "Filer med capabilities"
getcap -r / 2>/dev/null | grep -v "^/mnt/" | head -n 50
echo ""