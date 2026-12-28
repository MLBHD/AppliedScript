#!/bin/bash
# Löser SSM:s "Pin2"-utmaning: en 6-siffrig numerisk PIN-kod vars hash
# jämförs mot ett hashvärde beräknat som SHA-1(MD5(PIN)) - en kedjad
# (chained) hash, inte en enkel MD5 eller SHA-1 av själva PIN-koden.
#
# Bakgrund (från func.js, Dev Tools -> Sources):
#   var correctHash = "724fbb..."; // 40 hex-tecken = SHA-1-längd
#   var sha1 = CryptoJS.MD5;       // Namnen är omkastade med flit!
#   var md5  = CryptoJS.SHA1;
#   function verifyPin(pin) {
#       return md5(sha1(pin)).toString() === correctHash;
#   }
# Eftersom namnen är swappade beräknas i själva verket SHA1(MD5(pin)).
# Att bara lita på variabelnamnen (eller bara på hashens längd) räcker
# alltså inte - man måste läsa vilka funktioner som faktiskt anropas.
#
# Klickhanteraren i start() kontrollerar PIN-koden så fort 6 siffror har
# matats in (if (input.length >= 6)) och nollställer sedan input oavsett
# resultat, så PIN-koden är alltid exakt 6 siffror - ingen gissningslek
# behövs för längden. Det numeriska tangentbordet (0-9) gör nyckelrymden
# 10^6 = 1 000 000 möjliga koder, vilket är trivialt snabbt att bruteforca.
#
# Hashcat har ett inbyggt läge för just den här kombinationen:
#   -m 4700  sha1(md5($pass))
# så ingen egen implementation av den kedjade hashen behövs.
#
# Användning: ./solve-pin2.sh <HASH> [PIN_LANGD]
#   HASH       Hashen från utmaningen (correctHash i func.js, 40 hex-tecken).
#              Hårdkodas inte här - inget facit finns i detta script.
#   PIN_LANGD  Antal siffror i PIN-koden (standard: 6, se motivering ovan).

HASH="${1:-}"
PIN_LGT="${2:-6}"
HASH_TYPE=4700   # Hashcat-läge 4700 = sha1(md5($pass))

if [ -z "$HASH" ]; then
    echo "Användning: $0 <HASH> [PIN_LANGD]"
    echo "Exempel: $0 724fbb027396e86ab68c116ad40fb9b6ebba09fb 6"
    exit 1
fi

if ! [[ "$HASH" =~ ^[0-9a-fA-F]{40}$ ]]; then
    echo "ERROR: '$HASH' är ${#HASH} tecken långt. Förväntar 40 hex-tecken (sha1(md5(\$pass)))."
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

echo "=== Hashcat PIN-cracker: sha1(md5(PIN)) ==="
echo "[*] Hash: $HASH"
echo "[*] Läge: $HASH_TYPE (sha1(md5(\$pass)))"
echo "[*] Mask: $MASK ($PIN_LGT siffror, nyckelrymd 10^$PIN_LGT)"
echo "=================="
echo "[*] Startar hashcat ..."
echo "=================="

# Kör hashcat med en mask-attack (-a 3)
hashcat -m "$HASH_TYPE" -a 3 "$HASH" "$MASK" -O -w 3 --force

echo "[!] Knäckt PIN-kod (--show):"
echo "=================="
hashcat -m "$HASH_TYPE" "$HASH" --show --force
echo "=================="
echo "[*] Hashcat körning slutförd! Allt OK!"
