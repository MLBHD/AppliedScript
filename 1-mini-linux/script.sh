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