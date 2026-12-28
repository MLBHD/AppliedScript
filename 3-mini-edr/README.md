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
