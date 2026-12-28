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

# PWNED 
The passwords in my_passwords was pwned!!!
![Pwned](pwned.png) 
