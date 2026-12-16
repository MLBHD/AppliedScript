# 3-mini-edr

I denna övning så får man experimentera med EICAR signaturen. Enligt skärmdumpen som finns med så kan vi se att scriptet som kör och skapar EICAR strängen hittas av Windows Defender och vidtar åtgärd. EICAR är inte skadlig, den har endast en signatur som kan efterlikna virus. Den är gjord för att testa AV/EDR.

Windows Defender lyckas att se att det är EICAR som har trädit i kraft. Däremot säger den att programmet är farligt och kan sprida sig. Men enligt VirusTotal så är det inte farligt och skadligt utan endast ett test.

## av_test.py
Pyton-skriptet av_test.py är grunden till testet. Den kontrollerar OS (kan endast köra på Windows), beräknar SHA256-hashen, skapar EICAR-testfil och verifierar AV/EDR respons.

## get-telemetry.ps1

PowerShell-skriptet get-telemetry.ps1 hämtar Event ID 1116 och 1117 från Windows Defender-loggen. Den visar information om händelsen.

Nedan kan ni se skriptet som körs, Event ID loggen, SHA256-hashen på VirusTotal och sedan Windows Defender.

![EICAR](dump.png)