# 2-mini-hash

Denna mapp innehåller en övning för hash cracking på kursen Applied Script i Frans Schartaus Handelsinstitut. Övningen går ut på att generera lösenord som är för långa för rainbow tables, men som ändå går att knäcka med Hashcat inom rimlig tid.

## Password policy

Lösenorden som genereras är **11 siffror [0-9]**, t.ex. `72302d4ea835`. Det är tillräckligt långt för att inte gå att slå upp direkt i CrackStations rainbow tables (gränsen ligger vid 9 siffror), men tillräckligt kort för att Hashcat ska kunna bruteforca det på en VM med enbart CPU inom några minuter.

## Filer

| Fil | Beskrivning |
|---|---|
| `safe-hash.py` | Genererar 10 slumpmässiga 11-siffriga lösenord med `secrets` (kryptografiskt säker slump) och skriver ut enbart deras MD5-hashar, en per rad. |
| `crack-hash.sh` | Bash-script som kör Hashcat med en mask-attack för att knäcka MD5-hasharna. |
| `my_passwords.txt` | 10 genererade MD5-hashar, knäckta av min labbpartner. |
| `pwned.png` | Skärmdump från labbpartnern som visar `Recovered: 10/10`. |
| `solve-pin2.sh` | Bonus 1: löser SSM:s "Pin2"-utmaning. |
| `solve-shadow-john.sh` | Bonus 2: ordlisteattack med John the Ripper mot en Linux shadow-post. |

## Så kör du skripten

Körs i Kali Linux, med Hashcat installerat (`hashcat --version`).

Generera 10 nya hashar och spara dem i en fil:

```bash
chmod +x safe-hash.py
./safe-hash.py > my_passwords.txt
```

Knäck hasharna med Hashcat (mask med 11 siffror):

```bash
chmod +x crack-hash.sh
./crack-hash.sh my_passwords.txt ?d?d?d?d?d?d?d?d?d?d?d
```

Utan argument används scriptets standardvärden (`mina_hashar.txt` och en kortare mask).

## Bonus 1: Lös SSM-PIN2

Utmaningen "Pin2 - SSM" ser ut som en enkel PIN-kodslås (ett numeriskt tangentbord, 0-9) där koden hashas i webbläsaren och jämförs mot ett `correctHash`-värde i `func.js`. Att identifiera algoritmen räckte inte med att läsa variabelnamnen:

```js
var sha1 = CryptoJS.MD5;   // namnen är omkastade med flit
var md5  = CryptoJS.SHA1;
function verifyPin(pin) {
    return md5(sha1(pin)).toString() === correctHash;
}
```

Trots namnen beräknas i verkligheten **SHA-1(MD5(PIN))** - en kedjad (chained) hash, inte en enkel MD5 eller SHA-1. Det syntes genom att följa vilka funktioner som faktiskt anropas, inte vad de heter. Klickhanteraren kontrollerar koden så fort 6 siffror matats in (`if (input.length >= 6)`), så PIN-koden är alltid exakt 6 siffror - en nyckelrymd på 10⁶, trivialt snabb att bruteforca.

`solve-pin2.sh` tar emot hashen som argument (inget facit hårdkodas) och bruteforcar kedjan direkt i Python med `hashlib`, eftersom det var osäkert vilket inbyggt Hashcat-läge som exakt motsvarar hur CryptoJS kedjar hash-funktionerna. Scriptet provar automatiskt båda rimliga tolkningarna (råa hash-bytes respektive hex-sträng av den inre hashen) tills rätt en hittas.

```bash
chmod +x solve-pin2.sh
./solve-pin2.sh <HASH_FRÅN_UTMANINGEN>
```

Scriptet knäckte koden på under 2 sekunder, och koden gav `CORRECT!` på utmaningens sida. Den faktiska PIN-koden och flaggan är medvetet uteslutna här eftersom detta är ett publikt repository och utmaningen troligen återanvänds i framtida kurstillfällen.

## Bonus 2: Ordlisteattack mot yescrypt med John the Ripper

`solve-shadow-john.sh` extraherar användarnamn och hashsträng ur en `/etc/shadow`-post (den riktiga systemfilen, en egen fil, eller en citerad rad), slår ihop dem med `/etc/passwd` via `unshadow` när det är möjligt, och kör sedan John the Ripper med ordlistan `rockyou.txt` mot hashen.

```bash
sudo useradd -m -s /bin/bash kali
echo "kali:kali" | sudo chpasswd

chmod +x solve-shadow-john.sh
./solve-shadow-john.sh
```

Utan argument körs scriptet mot det riktiga `/etc/shadow`, men **bara mot en specifik testanvändare** (standard `kali`), inte hela systemet - annars hade man oavsiktligt startat en ordlisteattack mot sitt eget riktiga lösenord också, vilket varken är meningen eller snabbt (yescrypt är designad för att vara långsam att testa). Det går att ange en egen fil eller en enstaka shadow-rad som första argument, en annan ordlista som andra argument, och ett annat användarnamn som tredje argument.

John anropas med `--format=crypt`, eftersom John the Ripper saknar ett namngivet yescrypt-läge. `$y$`-hashar hanteras i stället av det generiska `crypt`-läget, som anropar systemets egen `crypt(3)`-funktion. Utan `--format=crypt` rapporterar John `No password hashes loaded` trots att hashen hittas och extraheras korrekt.

Testat mot `kali:kali` med den riktiga `rockyou.txt` (rensat potfile för en ärlig mätning): knäckt på 10 minuter och 20 sekunder.

# PWNED 
The passwords in my_passwords was pwned!!!
![Pwned](pwned.png) 
