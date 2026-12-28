#!/usr/bin/env python3
"""VirusTotal Hash Lookup.

Slår upp en SHA-256-hash mot VirusTotals API v3 och visar en sammanfattning
av detektionerna i terminalen.

Läs in din VirusTotal API-nyckel via miljövariabeln VT_API_KEY (eller GitHub
Secrets i en CI/CD-pipeline). Hårdkoda ALDRIG nyckeln i källkoden.

Användning:
    python vt-lookup.py <SHA256_HASH>
    python vt-lookup.py            # frågar efter hashen interaktivt

Nyckeln läses antingen från en riktig miljövariabel, eller från en .env-fil
i samma katalog (kopiera .env.example till .env och fyll i din egen nyckel).

Exempel:
    export VT_API_KEY="din_api_nyckel"          # Linux/macOS
    $env:VT_API_KEY = "din_api_nyckel"          # Windows PowerShell
    python vt-lookup.py 275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f
"""

import os
import re
import sys

EXIT_OK = 0
EXIT_INVALID_INPUT = 1
EXIT_NOT_FOUND = 2
EXIT_ENVIRONMENT = 3
EXIT_AUTH_ERROR = 4
EXIT_RATE_LIMIT = 5
EXIT_INTERRUPTED = 130

VT_URL = "https://www.virustotal.com/api/v3/files/{}"

try:
    from dotenv import load_dotenv
    import requests
except ImportError as error:
    print(f"Error: saknar paketet '{error.name}'. Kör: pip install -r requirements.txt")
    sys.exit(EXIT_ENVIRONMENT)

# Läser in .env (om den finns) så att VT_API_KEY blir en miljövariabel,
# precis som en riktig export/$env: hade gjort
load_dotenv()


def is_valid_sha256(value):
    """True om strängen ser ut som en SHA-256-hash (64 hexadecimala tecken)."""
    return re.fullmatch(r"[0-9a-fA-F]{64}", value) is not None


def get_hash_from_args_or_input():
    """Hämta hashen från kommandoraden, annars fråga användaren interaktivt."""
    if len(sys.argv) > 1:
        return sys.argv[1].strip()
    return input("Ange en SHA-256-hash: ").strip()


def lookup(file_hash, api_key):
    """Fråga VirusTotals filrapport-endpoint om den givna hashen."""
    headers = {"x-apikey": api_key}
    try:
        return requests.get(VT_URL.format(file_hash), headers=headers, timeout=10)
    except requests.RequestException as e:
        print(f"[!] Nätverksfel: {e}")
        sys.exit(EXIT_ENVIRONMENT)


def print_summary(response):
    """Skriv ut en sammanfattning av VirusTotal-svaret i terminalen."""
    data = response.json()
    attributes = data["data"]["attributes"]
    stats = attributes["last_analysis_stats"]
    names = attributes.get("names", [])
    reputation = attributes.get("reputation", "okänt")
    total = sum(stats.values())

    print("=== VirusTotal Hash Lookup ===")
    print(f"[*] Hash:          {data['data']['id']}")
    if names:
        print(f"[*] Kända filnamn: {', '.join(names[:5])}")
    print(f"[*] Reputation:    {reputation}")
    print("-" * 40)
    print(f"[*] Skadlig:       {stats.get('malicious', 0)} / {total}")
    print(f"[*] Misstänkt:     {stats.get('suspicious', 0)} / {total}")
    print(f"[*] Ofarlig:       {stats.get('harmless', 0)} / {total}")
    print(f"[*] Odefinierad:   {stats.get('undetected', 0)} / {total}")
    print("-" * 40)
    print(f"[*] Länk:          https://www.virustotal.com/gui/file/{data['data']['id']}")


def main():
    api_key = os.environ.get("VT_API_KEY")
    if not api_key:
        print("ERROR: Miljövariabeln VT_API_KEY saknas.")
        print('Sätt den med:    export VT_API_KEY="din_api_nyckel"      (Linux/macOS)')
        print('           eller: $env:VT_API_KEY = "din_api_nyckel"     (PowerShell)')
        return EXIT_ENVIRONMENT

    file_hash = get_hash_from_args_or_input()

    if not is_valid_sha256(file_hash):
        print(f"ERROR: '{file_hash}' ser inte ut som en giltig SHA-256-hash (64 hex-tecken).")
        return EXIT_INVALID_INPUT

    response = lookup(file_hash, api_key)

    if response.status_code == 200:
        print_summary(response)
        return EXIT_OK
    if response.status_code == 404:
        print(f"[-] Hashen hittades inte i VirusTotals databas: {file_hash}")
        return EXIT_NOT_FOUND
    if response.status_code == 401:
        print("[!] ERROR: Ogiltig eller saknad API-nyckel (401 Unauthorized).")
        return EXIT_AUTH_ERROR
    if response.status_code == 429:
        print("[!] ERROR: Rate limit nådd (429 Too Many Requests).")
        print("    Gratis API-nivå tillåter max 4 anrop/minut och 500/dygn. Vänta och försök igen.")
        return EXIT_RATE_LIMIT

    print(f"[!] Oväntat svar från VirusTotal: HTTP {response.status_code}")
    print(response.text[:300])
    return EXIT_ENVIRONMENT


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nAvbruten av användaren.")
        sys.exit(EXIT_INTERRUPTED)
