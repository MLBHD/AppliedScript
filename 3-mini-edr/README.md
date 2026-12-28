# 3-mini-edr

I denna övning får man experimentera med EICAR-signaturen. Scriptet skapar en fil med EICAR-strängen, som är en standardiserad, helt ofarlig testsignatur som alla antivirusprogram förväntas känna igen och reagera på.

Windows Defender upptäckte EICAR-filen direkt och satte den i karantän:

- **Hotnamn:** `Virus:DOS/EICAR_Test_File`
- **Åtgärd:** Karantän (`Åtgärd: Karantän` i Event ID 1117)

På VirusTotal flaggas filens SHA-256-hash som skadlig av de allra flesta motorerna (65/67 i min körning). Det är förväntat och korrekt - EICAR är designad för att alla AV/EDR-lösningar ska känna igen och flagga den som ett virus, trots att innehållet är helt ofarligt och aldrig kan skada systemet.

## Filer

| Fil | Beskrivning |
|---|---|
| `av-test.py` | Kontrollerar OS (kan bara köra på Windows), beräknar SHA-256-hashen, skapar EICAR-testfilen och verifierar om filen fortfarande finns kvar efter en kort fördröjning. |
| `get-telemetry.ps1` | Hämtar de senaste Event ID 1116 (detektion) och 1117 (åtgärd) från Windows Defender-loggen. |
| `dump.png` | Skärmdump som visar båda scripten köras, Event ID 1116/1117 i loggen, SHA-256-hashen på VirusTotal och Windows Defenders skyddshistorik. |
| `vt-lookup.py` | Bonus: slår upp en SHA-256-hash mot VirusTotals API och visar en sammanfattning av detektionerna. |
| `requirements.txt` | Paket som krävs av `vt-lookup.py` (`requests`, `python-dotenv`). |
| `.env.example` | Mall för `.env`-filen som `vt-lookup.py` läser API-nyckeln från. |

## Så kör du skripten

Körs i PowerShell på Windows, med Python 3 installerat.

```powershell
python av-test.py
```

Vänta några sekunder så att Windows Defender hinner reagera, kör sedan:

```powershell
.\get-telemetry.ps1
```

 Varning: Kör inte detta i en produktionsmiljö med central loggning eller aktiv XDR - det kan trigga larm eller notifieringar till en SOC/NOC, även om EICAR-filen i sig är helt ofarlig.

![EICAR](dump.png)

## Bonus 1: VirusTotal Hash Lookup

`vt-lookup.py` tar emot en SHA-256-hash (som kommandoradsargument eller interaktivt), kontrollerar att den ser rimlig ut (64 hex-tecken) innan något anrop görs, och frågar sedan VirusTotals API om hashen.

Installera paketen och skapa din `.env`-fil (API-nyckeln hårdkodas aldrig, och `.env` är listad i `.gitignore`):

```bash
pip install -r requirements.txt
cp .env.example .env    # Windows: copy .env.example .env
# Öppna .env och klistra in din egen gratis VirusTotal API-nyckel
```

Kör scriptet mot en hash:

```bash
python vt-lookup.py 275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f
```

Scriptet hanterar följande svar från VirusTotal:

| HTTP-status | Betydelse | Exit-kod |
|---|---|---|
| 200 | Hashen hittades, sammanfattning av detektioner skrivs ut | 0 |
| 404 | Hashen finns inte i VirusTotals databas | 2 |
| 401 | Ogiltig eller saknad API-nyckel | 4 |
| 429 | Rate limit nådd (gratisnivån tillåter 4 anrop/minut, 500/dygn) | 5 |

Prova gärna mot EICAR-hashen ovan (samma fil som `av-test.py` skapar) - den bör ge samma resultat som visas på VirusTotals webbsida.
