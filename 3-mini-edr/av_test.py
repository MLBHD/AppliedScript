"""Detect the operating system and verify that the script runs on Windows."""

import platform
import sys
import hashlib
import time
from pathlib import Path

system = platform.system()

if system == "Windows":
    print("Windows upptäckt. Scriptet fortsätter..")

elif system == "Linux":
    print("Linux upptäckt. Detta script är avsett för Windows.")
    sys.exit()

elif system == "Darwin":
    print("macOS upptäckt. Detta script är avsett för Windows.")
    sys.exit()

else:
    print(f"Okänt operativsystem ({system}). Detta script är avsett för Windows. Avbryter körning.")
    sys.exit()

# Använd raw string (r"...") så att \P bevaras exakt byte för byte
EICAR_STR = r"X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"

# Spara EICAR sträng i text fil
output_file = Path(__file__).with_name("AV-TEST-NOT-DANGEROUS.txt")
output_file.write_text(EICAR_STR, encoding="ascii")
print(f"[*] EICAR test string written to {output_file}")

# Beräkna SHA-256 IOC och skriv ut en klickbar länk till VirusTotal
SHA256_HASH = hashlib.sha256(EICAR_STR.encode("utf-8")).hexdigest()
print(f"[*] EICAR SHA-256 : {SHA256_HASH}")
print(f"[*] VirusTotal    : https://www.virustotal.com/gui/file/{SHA256_HASH}")

time.sleep(3)

try:
    with open(output_file, "r", encoding="ascii") as f:
        file_content = f.read()
    # Kontrollera om innehållet matchar EICAR-signaturen
    if file_content == EICAR_STR:
        print("[+] Filinnehållet matchar EICAR-signaturen.")
    else:
        print("[-] Filinnehållet matchar inte EICAR-signaturen.")

except (OSError, UnicodeError):
    # Om ett fel uppstår här pga att filen har tagits bort eller flyttats
    print("[!!!] Filen kunde inte läsas!")
    print("[!!!] AV har tagit bort/karantänat filen.")
    print("[---] Din AV/EDR-lösning är helt fungerande och skyddar mot kända virus-signaturer.")
