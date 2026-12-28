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

# Beräkna SHA-256 IOC och skriv ut en klickbar länk till VirusTotal, innan filen skrivs till disk
SHA256_HASH = hashlib.sha256(EICAR_STR.encode("utf-8")).hexdigest()
print(f"[*] EICAR SHA-256 : {SHA256_HASH}")
print(f"[*] VirusTotal    : https://www.virustotal.com/gui/file/{SHA256_HASH}")

# Spara EICAR-strängen i en textfil
output_file = Path(__file__).with_name("AV-TEST-NOT-DANGEROUS.txt")

try:
    output_file.write_text(EICAR_STR, encoding="ascii")
    print(f"[*] EICAR test string written to {output_file}")
except OSError as e:
    # AV/EDR kan blockera filskapandet direkt, istället för att karantänsätta den i efterhand
    print(f"[!!!] Filen kunde inte skapas: {e}")
    print("[!!!] AV/EDR har troligen blockerat filen direkt vid skrivning.")
    print("[---] Din AV/EDR-lösning är helt fungerande och skyddar mot kända virus-signaturer.")
    sys.exit(0)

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
