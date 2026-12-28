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
# 10^6 = 1 000 000 möjliga koder.
#
# Bruteforce görs direkt i Python (hashlib) i stället för ett specifikt
# Hashcat-läge. Anledningen är att CryptoJS skickar den inre hashen
# vidare som ett WordArray (råa hash-bytes) till den yttre hashfunktionen,
# och det är inte säkert vilket inbyggt Hashcat-läge som motsvarar exakt
# den tolkningen. Med en nyckelrymd på bara 10^6 är en Python-bruteforce
# klar på någon sekund ändå, så Hashcats hastighetsfördel behövs inte här.
# Scriptet provar både den rimligaste tolkningen (råa hash-bytes) och ett
# alternativ (hex-sträng av den inre hashen), så att rätt tolkning hittas
# automatiskt utan att facit hårdkodas.
#
# Användning: ./solve-pin2.sh <HASH> [PIN_LANGD]
#   HASH       Hashen från utmaningen (correctHash i func.js, 40 hex-tecken).
#              Hårdkodas inte här - inget facit finns i detta script.
#   PIN_LANGD  Antal siffror i PIN-koden (standard: 6, se motivering ovan).

HASH="${1:-}"
PIN_LGT="${2:-6}"

if [ -z "$HASH" ]; then
    echo "Användning: $0 <HASH> [PIN_LANGD]"
    echo "Exempel: $0 724fbb027396e86ab68c116ad40fb9b6ebba09fb 6"
    exit 1
fi

if ! [[ "$HASH" =~ ^[0-9a-fA-F]{40}$ ]]; then
    echo "ERROR: '$HASH' är ${#HASH} tecken långt. Förväntar 40 hex-tecken (sha1(md5(pin)))."
    exit 1
fi

if ! command -v python3 &> /dev/null; then
    echo "ERROR: python3 krävs för att köra detta script."
    exit 1
fi

echo "=== PIN-cracker: sha1(md5(PIN)) ==="
echo "[*] Hash: $HASH"
echo "[*] Mask: $PIN_LGT siffror (nyckelrymd 10^$PIN_LGT)"
echo "=================="
echo "[*] Bruteforcar i Python (hashlib) ..."
echo "=================="

python3 - "$HASH" "$PIN_LGT" <<'PYEOF'
import hashlib
import itertools
import sys
import time

target = sys.argv[1].lower()
length = int(sys.argv[2])
digits = "0123456789"

start = time.time()
found = None
variant = None

for combo in itertools.product(digits, repeat=length):
    pin = "".join(combo)
    md5_digest = hashlib.md5(pin.encode()).digest()

    # Variant 1: den inre hashens råa bytes skickas vidare (vanligast med
    # CryptoJS WordArray-beteende)
    if hashlib.sha1(md5_digest).hexdigest() == target:
        found, variant = pin, "råa MD5-bytes"
        break

    # Variant 2: den inre hashens hex-sträng hashas istället (fallback)
    md5_hex = md5_digest.hex()
    if hashlib.sha1(md5_hex.encode()).hexdigest() == target:
        found, variant = pin, "MD5-hashens hex-sträng"
        break

elapsed = time.time() - start
if found:
    print(f"[+] PIN-kod knäckt: {found}")
    print(f"[+] Tolkning som stämde: sha1({variant})")
    print(f"[+] Tid: {elapsed:.2f} sekunder")
else:
    print(f"[-] Ingen PIN-kod hittades bland {10 ** length} möjliga ({elapsed:.2f} sekunder)")
    sys.exit(1)
PYEOF

echo "=================="
echo "[*] Körning slutförd!"
