#!/bin/bash
# Löser en hashad numerisk PIN-kod (t.ex. "Pin2 - SSM") med Hashcat och en
# mask-attack. Algoritmen (MD5 eller SHA-1) avgörs automatiskt av hashens
# längd, inte av vad källkoden råkar kalla sina variabler.
#
# Bakgrund: Källkoden för SSM:s Pin2-utmaning (Dev Tools -> Sources, func.js)
# innehåller bland annat:
#   var sha1 = CryptoJS.MD5;
#   var md5  = CryptoJS.SHA1;
# Variabelnamnen är alltså omkastade med flit: den som heter "sha1" är i
# själva verket MD5-funktionen, och tvärtom. Att lita på namnen räcker
# därför inte - den faktiska algoritmen avslöjas i stället av längden på
# den hashade strängen (correctHash):
#   32 hexadecimala tecken (128 bitar) = MD5
#   40 hexadecimala tecken (160 bitar) = SHA-1
# PIN-koden matas in via ett numeriskt tangentbord (0-9), vilket gör
# nyckelrymden helt numerisk: 10^N möjliga koder för en PIN-kod på N
# siffror. Det gör masken i Hashcat enkel: en siffra (?d) per position.
# Den exakta längden syns inte i källkoden, så om PIN_LANGD utelämnas
# provar scriptet i stället längd 1, 2, 3 ... upp till MAX_LGT i tur och
# ordning och stannar så fort en PIN-kod knäcks. Det visar samtidigt hur
# snabbt nyckelrymden (10^N) växer och blir ohanterlig vid längre PIN-koder.
#
# Användning: ./solve-pin2.sh <HASH> [PIN_LANGD]
#   HASH       Hashen från utmaningen (hämtas manuellt via Dev Tools / källkoden,
#              hårdkodas inte här - inget facit finns i detta script).
#              32 hex-tecken tolkas som MD5, 40 hex-tecken som SHA-1.
#   PIN_LANGD  Antal siffror i PIN-koden. Om den utelämnas provas
#              1 till MAX_LGT (standard 8) siffror i tur och ordning.

HASH="${1:-}"
PIN_LGT="${2:-}"
MAX_LGT="${MAX_LGT:-8}"

if [ -z "$HASH" ]; then
    echo "Användning: $0 <HASH> [PIN_LANGD]"
    echo "Exempel (MD5,  32 tecken): $0 5f4dcc3b5aa765d61d8327deb882cf99 4"
    echo "Exempel (SHA-1, 40 tecken): $0 356a192b7913b04c54574d18c28d46e6395428ab 4"
    exit 1
fi

# Avgör algoritm från hashens längd, inte från variabelnamn i källkoden
case "${#HASH}" in
    32)
        if ! [[ "$HASH" =~ ^[0-9a-fA-F]{32}$ ]]; then
            echo "ERROR: '$HASH' innehåller tecken som inte är hexadecimala."
            exit 1
        fi
        HASH_TYPE=0      # Hashcat-läge 0 = MD5
        ALG_NAME="MD5"
        ;;
    40)
        if ! [[ "$HASH" =~ ^[0-9a-fA-F]{40}$ ]]; then
            echo "ERROR: '$HASH' innehåller tecken som inte är hexadecimala."
            exit 1
        fi
        HASH_TYPE=100    # Hashcat-läge 100 = SHA-1
        ALG_NAME="SHA-1"
        ;;
    *)
        echo "ERROR: '$HASH' är ${#HASH} tecken långt. Förväntar 32 (MD5) eller 40 (SHA-1) hex-tecken."
        exit 1
        ;;
esac

if ! command -v hashcat &> /dev/null; then
    echo "ERROR: hashcat är inte installerat!"
    echo "Installera med: sudo apt install hashcat"
    exit 1
fi

# Vilka PIN-längder ska provas? Antingen bara den angivna längden,
# eller 1 till MAX_LGT i tur och ordning om ingen längd gavs.
if [ -n "$PIN_LGT" ]; then
    LENGTHS=("$PIN_LGT")
else
    LENGTHS=()
    for ((n = 1; n <= MAX_LGT; n++)); do
        LENGTHS+=("$n")
    done
fi

echo "=== Hashcat PIN-cracker ==="
echo "[*] Hash:     $HASH"
echo "[*] Algoritm: $ALG_NAME (avgjort av hashens längd på ${#HASH} tecken)"
echo "[*] Provar PIN-längder: ${LENGTHS[*]}"
echo "=================="

for LEN in "${LENGTHS[@]}"; do
    # Bygg en mask med LEN antal ?d (en siffra 0-9 per position)
    MASK=""
    for ((i = 0; i < LEN; i++)); do
        MASK="${MASK}?d"
    done

    echo "[*] Provar PIN-längd $LEN (mask $MASK, nyckelrymd 10^$LEN) ..."
    hashcat -m "$HASH_TYPE" -a 3 "$HASH" "$MASK" -O -w 3 --force

    RESULT=$(hashcat -m "$HASH_TYPE" "$HASH" --show --force 2>/dev/null)
    if [ -n "$RESULT" ]; then
        echo "=================="
        echo "[+] PIN-kod knäckt vid längd $LEN:"
        echo "$RESULT"
        echo "=================="
        echo "[*] Hashcat körning slutförd! Allt OK!"
        exit 0
    fi

    echo "[-] Ingen träff vid längd $LEN, provar nästa längd ..."
    echo "=================="
done

echo "ERROR: Ingen PIN-kod hittades för längderna: ${LENGTHS[*]}"
echo "Höj MAX_LGT (miljövariabel) om PIN-koden kan vara längre, t.ex.: MAX_LGT=10 $0 $HASH"
exit 1
