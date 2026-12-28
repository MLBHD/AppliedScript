# 1-mini-linux

Ett Bash-skript för grundläggande systemrekognosering (recon) i Linux. Skriptet samlar in information om användare, hårdvara, nätverk och system.

## Vad skriptet gör

| Område | Kommando | Visar |
|---|---|---|
| Användare | `cat /etc/passwd \| grep "sh$"` | Användare med inloggningsskal |
| Användare | `groups` | Grupper som den aktuella användaren tillhör |
| Hårdvara | `free -h` | Minnesanvändning |
| Hårdvara | `df -a` | Diskutrymme |
| Hårdvara | `lscpu` | CPU-information |
| Nätverk | `ip addr` | Nätverksgränssnitt och IP-adresser |
| Nätverk | `ip route` | Routingtabell |
| System | `uname -a` | OS, kernel och arkitektur |
| System | `ps` | Processer i den aktuella terminalen |
| System | `systemctl list-unit-files` | Tjänster som startar automatiskt |
| Privilegieeskalering | `find / -perm -4000` | SUID-filer |
| Privilegieeskalering | `getcap -r /` | Filer med capabilities |

## Bonus 1: LinPEAS

Jag körde [LinPEAS](https://github.com/peass-ng/PEASS-ng/tree/master/linPEAS) som vanlig användare, utan `sudo`, i Ubuntu på WSL. Sedan lade jag in två av kontrollerna i `script.sh`. Radnumren gäller den version av `linpeas.sh` som laddades ner 2026-12-28.

| Kontroll | Rad i `linpeas.sh` | Varför den är intressant |
|---|---|---|
| `find $ROOT_FOLDER -perm -4000 -type f ! -path "/dev/*"` | 23745 | Ett SUID-program körs med ägarens rättigheter. Har ett root-ägt program en brist kan en vanlig användare bli root. |
| `getcap -r /` | 24096 | Capabilities ger ett program delar av roots rättigheter. Fel capability på fel program kan utnyttjas för att bli root. |

Att en fil visas betyder inte att den är sårbar. Till exempel är `passwd` och `sudo` SUID-program i en vanlig installation.

## Så kör du skriptet

Skriptet kräver Linux med Bash och systemd. Det behöver inte köras med `sudo`.

```bash
chmod +x script.sh
./script.sh
```

## Bonus 2: Signerade commits

Mina commits signeras med en SSH-nyckel, så att GitHub kan visa dem som **Verified**. Nyckeln är registrerad på GitHub som *Signing Key* och Git är inställt med:

```bash
git config --global gpg.format ssh
git config --global user.signingkey <sökväg till publik nyckel>
git config --global commit.gpgsign true
```

Flaggan `-t ed25519` i `ssh-keygen` väljer nyckeltypen Ed25519, en modern algoritm baserad på elliptiska kurvor som ger korta nycklar med hög säkerhet.

## Skärmdump

![Skriptet körs i terminalen](dump.png)
