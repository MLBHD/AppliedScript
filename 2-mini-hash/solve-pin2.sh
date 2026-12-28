#!/bin/bash
# Löser en MD5-hashad numerisk PIN-kod (t.ex. "Pin2 - SSM") med Hashcat
# och en mask-attack.
#
# Bakgrund: Källkoden för SSM:s Pin2-utmaning (Dev Tools -> Sources) visar
# att PIN-koden hashas i webbläsaren med CryptoJS MD5-implementation.
# Konstanterna 1732584193, 4023233417, 2562383102 och 271733878 i
# _doReset() är standardkonstanterna A/B/C/D för MD5 (0x67452301, 0xefcdab89,
# 0x98badcfe, 0x10325476), vilket avslöjar algoritmen. Ingen salt används.
# PIN-koden matas in via ett numeriskt tangentbord (0-9), vilket gör
# nyckelrymden helt numerisk: 10^N möjliga koder för en PIN-kod på N siffror.
# Det gör masken i Hashcat enkel: en siffra (?d) per position.
#
# Användning: ./solve-pin2.sh <MD5_HASH> [PIN_LANGD]
#   MD5_HASH   Hashen från utmaningen (hämtas manuellt via Dev Tools / nätverkstrafik,
#              hårdkodas inte här - inget facit finns i detta script).
#   PIN_LANGD  Antal siffror i PIN-koden (standard: 4).
#              Justera om du i sidan ser en annan längd på PIN-fältet.

HASH="${1:-}"
PIN_LGT="${2:-4}"

if [ -z "$HASH" ]; then
    echo "Användning: $0 <MD5_HASH> [PIN_LANGD]"
    echo "Exempel:    $0 5f4dcc3b5aa765d61d8327deb882cf99 4"
    exit 1
fi

# Kontrollera att hashen ser ut som MD5 (32 hexadecimala tecken)
if ! [[ "$HASH" =~ ^[0-9a-fA-F]{32}$ ]]; then
    echo "ERROR: '$HASH' ser inte ut som en giltig MD5-hash (32 hex-tecken)."
    exit 1
fi

if ! command -v hashcat &> /dev/null; then
    echo "ERROR: hashcat är inte installerat!"
    echo "Installera med: sudo apt install hashcat"
    exit 1
fi

# Bygg en mask med PIN_LGT antal ?d (en siffra 0-9 per position)
MASK=""
for ((i = 0; i < PIN_LGT; i++)); do
    MASK="${MASK}?d"
done

echo "=== Hashcat MD5 PIN-cracker ==="
echo "[*] Hash: $HASH"
echo "[*] Mask: $MASK ($PIN_LGT siffror, nyckelrymd 10^$PIN_LGT)"
echo "=================="
echo "[*] Startar hashcat ..."
echo "=================="

# Kör hashcat med en mask-attack (-a 3) i MD5-läge (-m 0)
hashcat -m 0 -a 3 "$HASH" "$MASK" -O -w 3 --force

echo "[!] Knäckt PIN-kod (--show):"
echo "=================="
hashcat -m 0 "$HASH" --show --force
echo "=================="
echo "[*] Hashcat körning slutförd! Allt OK!"
