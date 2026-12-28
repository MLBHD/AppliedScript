#!/bin/bash
# Genomför en ordlisteattack (dictionary attack) med John the Ripper mot en
# Linux shadow-post (t.ex. yescrypt, $y$, eller SHA-512 crypt, $6$),
# med rockyou.txt som ordlista.
#
# --format=crypt krävs uttryckligen: John the Ripper har ingen inbyggd,
# namngiven yescrypt-algoritm, utan faller tillbaka på det generiska
# "crypt"-läget som anropar systemets egen crypt(3)-funktion. Utan
# --format=crypt rapporterar John "No password hashes loaded" även om
# hashen hittas och extraheras korrekt.
#
# Scriptet riktar som standard in sig på EN specifik testanvändare
# (TARGET_USER, standard "kali") i stället för att slå ihop hela
# /etc/shadow. Det undviker två problem: dels att en ordlisteattack mot
# yescrypt (medvetet långsam/minneskrävande) kan ta dygn att gå igenom
# hela wordlist för ett konto i taget, dels att man annars oavsiktligt
# kör en ordlisteattack mot sitt eget riktiga lösenord.
#
# Användning:
#   ./solve-shadow-john.sh [SHADOW_INDATA] [ORDLISTA] [TARGET_USER]
#
#   SHADOW_INDATA  Antingen sökvägen till en fil med en eller flera
#                  shadow-poster (en post per rad), eller en enskild
#                  shadow-rad skickad som citerad sträng.
#                  Standard: /etc/shadow (kräver sudo för att läsa).
#   ORDLISTA       Sökväg till ordlistan. Standard:
#                  /usr/share/wordlists/rockyou.txt
#   TARGET_USER    Används bara när SHADOW_INDATA är /etc/shadow (standard):
#                  vilket användarnamn som ska knäckas. Standard: "kali"
#                  (skapa testkontot enligt övningen:
#                  sudo useradd -m -s /bin/bash kali
#                  echo "kali:kali" | sudo chpasswd)

SHADOW_INPUT="${1:-/etc/shadow}"
WORDLIST="${2:-/usr/share/wordlists/rockyou.txt}"
TARGET_USER="${3:-kali}"
WORDLIST_GZ="${WORDLIST}.gz"

if ! command -v john &> /dev/null; then
    echo "ERROR: john (John the Ripper) är inte installerat!"
    echo "Installera med: sudo apt install john"
    exit 1
fi

# Säkerställ att ordlistan finns tillgänglig, packa upp .gz vid behov
if [ ! -f "$WORDLIST" ]; then
    if [ -f "$WORDLIST_GZ" ]; then
        echo "[*] Packar upp $WORDLIST_GZ ..."
        sudo gunzip -k "$WORDLIST_GZ"
    else
        echo "ERROR: Hittar varken $WORDLIST eller $WORDLIST_GZ"
        exit 1
    fi
fi

WORKDIR=$(mktemp -d)
UNSHADOWED="$WORKDIR/unshadowed.txt"
trap 'rm -rf "$WORKDIR"' EXIT

echo "=== John the Ripper - ordlisteattack mot shadow-hashar ==="

# Om vi kör mot det riktiga /etc/shadow och unshadow finns tillgängligt
# används den officiella metoden från övningen, men begränsad till en
# specifik användare (se motivering ovan).
if [ "$SHADOW_INPUT" = "/etc/shadow" ] && command -v unshadow &> /dev/null && [ -r /etc/passwd ]; then
    echo "[*] Slår ihop /etc/passwd och /etc/shadow med unshadow, filtrerat på '$TARGET_USER' ..."
    sudo unshadow /etc/passwd /etc/shadow | grep "^${TARGET_USER}:" > "$UNSHADOWED"
    count=$(wc -l < "$UNSHADOWED")
else
    # Annars: läs shadow-posterna (från fil eller som en citerad rad) och
    # extrahera fält 1 (användarnamn) och fält 2 (hash) manuellt.
    echo "[*] Extraherar användarnamn och hashsträng ur indatan ..."
    if [ -f "$SHADOW_INPUT" ]; then
        if [ -r "$SHADOW_INPUT" ]; then
            SHADOW_LINES=$(cat "$SHADOW_INPUT")
        else
            SHADOW_LINES=$(sudo cat "$SHADOW_INPUT")
        fi
    else
        SHADOW_LINES="$SHADOW_INPUT"
    fi

    : > "$UNSHADOWED"
    count=0
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        user=$(echo "$line" | cut -d: -f1)
        hash=$(echo "$line" | cut -d: -f2)

        # Hoppa över poster utan ett riktigt hashvärde (t.ex. *, !, !! eller tomt)
        case "$hash" in
            ""|"*"|"!"|"!"*) continue ;;
        esac

        echo "${user}:${hash}" >> "$UNSHADOWED"
        count=$((count + 1))
    done <<< "$SHADOW_LINES"
fi

if [ "$count" -eq 0 ]; then
    echo "ERROR: Hittade ingen giltig shadow-post att knäcka (för '$TARGET_USER', om /etc/shadow användes)."
    exit 1
fi

echo "[*] $count post(er) sparade i en tillfällig arbetsfil."
echo "[*] Startar John the Ripper (--format=crypt) med ordlista: $WORDLIST"
echo "=================="

john --format=crypt --wordlist="$WORDLIST" "$UNSHADOWED"

echo "[!] Knäckta lösenord (--show):"
echo "=================="
john --format=crypt --show "$UNSHADOWED"
echo "=================="
echo "[*] John the Ripper körning slutförd! Allt OK!"
