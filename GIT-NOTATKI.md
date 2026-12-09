# Git — moja ściągawka i instrukcja pracy

Repozytorium: `GroszekProGraSe/my-config`  
Adres SSH: `git@github.com:GroszekProGraSe/my-config.git`  
Główna gałąź: `main`

---

## 1. Jak działa Git?

Git to system kontroli wersji. Pozwala zapisywać kolejne stany plików, śledzić zmiany, wracać do wcześniejszych wersji i współpracować z tym samym repozytorium na wielu komputerach.

Warto rozróżnić trzy rzeczy:

- **Git** — program działający lokalnie na komputerze.
- **GitHub** — serwis przechowujący zdalne repozytorium.
- **SSH** — sposób uwierzytelniania komputera wobec GitHuba.

### Podstawowy przepływ pracy

1. Edytuję lub dodaję pliki.
2. `git add` — wybieram zmiany do zapisania.
3. `git commit` — zapisuję wybrane zmiany w lokalnej historii.
4. `git push` — wysyłam commity na GitHuba.

Schemat:

```text
Pliki → git add → git commit → git push → GitHub
```

`commit` nie wysyła niczego do Internetu. Zapisuje historię lokalnie. Dopiero `push` przesyła ją do zdalnego repozytorium.

---

# CZĘŚĆ I — Nowe repozytorium od pustego katalogu

## 2. Instalacja Gita

Na CachyOS / Arch Linux:

```bash
sudo pacman -S git
```

Sprawdzenie:

```bash
git --version
```

## 3. Konfiguracja tożsamości Gita

Git musi wiedzieć, kto tworzy commity.

```bash
git config --global user.name "GroszekProGraSe"
git config --global user.email "sysms.groszek@gmail.com"
```

`--global` oznacza, że ustawienia obowiązują dla wszystkich repozytoriów danego użytkownika na tym komputerze.

Sprawdzenie:

```bash
git config --global --list
```

Ważne rozróżnienie:

- `user.name` i `user.email` podpisują commity.
- Klucz SSH służy do uwierzytelnienia wobec GitHuba.

To dwie niezależne konfiguracje.

## 4. Tworzenie klucza SSH

Każdy komputer powinien mieć własny klucz SSH.

Generowanie klucza:

```bash
ssh-keygen -t ed25519 -C "asus-my-config"
```

Można zaakceptować domyślną lokalizację:

```text
~/.ssh/id_ed25519
```

Klucz składa się z dwóch plików:

```text
~/.ssh/id_ed25519      — klucz prywatny
~/.ssh/id_ed25519.pub  — klucz publiczny
```

**Klucza prywatnego nigdy nie udostępniam i nie wysyłam na GitHuba.**

Wyświetlenie klucza publicznego:

```bash
cat ~/.ssh/id_ed25519.pub
```

Kopiuję całą zawartość.

## 5. Dodanie klucza do GitHuba

Otwieram:

https://github.com/settings/keys

1. Wybieram `New SSH key`.
2. Podaję nazwę komputera, np. `ASUS`.
3. Wklejam zawartość pliku `.pub`.
4. Zapisuję klucz.

Od tej chwili GitHub rozpoznaje ten komputer.

## 6. Test połączenia SSH

```bash
ssh -T git@github.com
```

Przy pierwszym połączeniu może pojawić się pytanie o zaakceptowanie odcisku klucza serwera GitHuba.

Po poprawnym uwierzytelnieniu pojawi się komunikat podobny do:

```text
Hi GroszekProGraSe! You've successfully authenticated...
```

## 7. Utworzenie lokalnego repozytorium

Przechodzę do katalogu projektu:

```bash
mkdir my-config
cd my-config
```

Inicjalizuję Git:

```bash
git init -b main
```

Git tworzy ukryty katalog `.git`, w którym przechowuje historię i konfigurację repozytorium.

Sprawdzam:

```bash
git status
```

## 8. Dodawanie plików i pierwszy commit

Dodanie wszystkich nowych i zmienionych plików:

```bash
git add .
```

Sprawdzenie, co przygotowałem:

```bash
git status
```

Podgląd przygotowanych zmian:

```bash
git diff --cached
```

Zapisanie pierwszego commita:

```bash
git commit -m "Initial commit"
```

Przykładowe komunikaty commitów:

```text
Initial repository structure
Add ASUS configuration
Add Aspire configuration
Update Fish functions
Remove obsolete configuration
```

Commit powinien krótko opisywać, co zostało zmienione.

## 9. Utworzenie repozytorium na GitHubie

Otwieram:

https://github.com/new

1. Wybieram nazwę repozytorium.
2. Wybieram Public albo Private.
3. Nie zaznaczam automatycznego tworzenia README ani `.gitignore`, jeśli mam już lokalną zawartość.
4. Tworzę repozytorium.

## 10. Podłączenie lokalnego repo do GitHuba

Dodaję zdalne repozytorium:

```bash
git remote add origin git@github.com:USERNAME/REPOSITORY.git
```

Sprawdzam:

```bash
git remote -v
```

Wysyłam pierwszą wersję:

```bash
git push -u origin main
```

Opcja `-u` ustawia powiązanie lokalnej gałęzi `main` ze zdalną `origin/main`.

Przy kolejnych wysyłkach wystarczy:

```bash
git push
```

---

# CZĘŚĆ II — Podłączanie kolejnego komputera

Przykład: mam już repozytorium na GitHubie i chcę pracować na Aspire lub Raspberry Pi.

## 11. Konfiguracja nowego komputera

Instaluję Git:

```bash
sudo pacman -S git
```

Na Debianie:

```bash
sudo apt install git
```

Ustawiam tożsamość:

```bash
git config --global user.name "GroszekProGraSe"
git config --global user.email "TWÓJ_EMAIL"
```

## 12. Generowanie osobnego klucza SSH

Na Aspire:

```bash
ssh-keygen -t ed25519 -C "aspire-my-config"
```

Na Pi:

```bash
ssh-keygen -t ed25519 -C "pi5-my-config"
```

Każdy komputer ma swój klucz prywatny i publiczny.

Wyświetlam klucz publiczny:

```bash
cat ~/.ssh/id_ed25519.pub
```

Dodaję go w ustawieniach GitHuba:

https://github.com/settings/keys

Nadaję mu nazwę odpowiadającą komputerowi.

Testuję połączenie:

```bash
ssh -T git@github.com
```

## 13. Klonowanie istniejącego repozytorium

Przechodzę do miejsca, w którym chcę przechowywać projekt:

```bash
cd ~
```

Klonuję:

```bash
git clone git@github.com:GroszekProGraSe/my-config.git
```

Git pobiera repozytorium wraz z historią commitów.

Wchodzę do katalogu:

```bash
cd my-config
```

Sprawdzam:

```bash
git status
git remote -v
```

Od tej pory komputer pracuje z tym samym repozytorium co ASUS.

---

# CZĘŚĆ III — Codzienna praca

## 14. Pobieranie zmian z GitHuba

Przed rozpoczęciem pracy warto pobrać aktualną wersję:

```bash
git pull
```

To pobiera i integruje zmiany ze zdalnej gałęzi śledzonej przez bieżącą gałąź.

## 15. Dodawanie nowych plików

Przykładowo dodaję konfigurację Aspire do:

```text
default/aspire/
```

Sprawdzam zmiany:

```bash
git status
```

Dodaję konkretny katalog:

```bash
git add default/aspire/
```

Mogę też dodać wszystkie zmiany:

```bash
git add -A
```

Podglądam przygotowane zmiany:

```bash
git diff --cached
```

Zapisuję:

```bash
git commit -m "Add Aspire configuration"
```

Wysyłam na GitHuba:

```bash
git push
```

## 16. Modyfikowanie istniejących plików

Edytuję np. `config.fish`.

Sprawdzam, co zmieniłem:

```bash
git status
git diff
```

`git diff` pokazuje zmiany w plikach, które nie zostały jeszcze dodane do commita.

Przygotowuję zmiany:

```bash
git add default/asus/configs/.config/fish/config.fish
```

Sprawdzam przygotowaną wersję:

```bash
git diff --cached
```

Zapisuję:

```bash
git commit -m "Update ASUS Fish configuration"
git push
```

## 17. Usuwanie plików

Usunięcie pliku z repozytorium:

```bash
git rm ścieżka/do/pliku
```

Następnie:

```bash
git commit -m "Remove obsolete file"
git push
```

Można też usunąć plik zwykłym `rm`, a potem wykonać:

```bash
git add -A
```

Git zarejestruje usunięcie.

**Ważne:** usunięcie pliku w nowym commicie nie usuwa go z wcześniejszej historii Git. Poprzednie wersje nadal można odzyskać.

---

# CZĘŚĆ IV — Przydatne polecenia

## 18. Kontrola repozytorium

| Polecenie | Działanie |
|---|---|
| `git status` | Pokazuje stan repozytorium |
| `git log --oneline` | Pokazuje historię commitów |
| `git diff` | Pokazuje niezapisane zmiany |
| `git diff --cached` | Pokazuje zmiany przygotowane do commita |
| `git remote -v` | Pokazuje zdalne repozytoria |
| `git branch` | Pokazuje lokalne gałęzie |
| `git show` | Pokazuje szczegóły ostatniego commita |

## 19. Cofanie zmian

Cofnięcie zmian w pliku, które nie zostały jeszcze dodane do commita:

```bash
git restore ścieżka/do/pliku
```

Usunięcie pliku ze staging area, ale pozostawienie jego zmian na dysku:

```bash
git restore --staged ścieżka/do/pliku
```

Cofnięcie ostatniego commita bez utraty zmian w plikach:

```bash
git reset --soft HEAD~1
```

Uwaga: `git reset --hard` może bezpowrotnie usunąć lokalne, niezapisane zmiany. Nie używać bez upewnienia się, co dokładnie zostanie skasowane.

## 20. Typowy problem — konflikt zmian

Jeśli dwa komputery zmienią ten sam fragment pliku, Git może zgłosić konflikt podczas `pull` lub integracji zmian.

Wtedy:

1. Nie panikuję.
2. Sprawdzam `git status`.
3. Otwieram plik z konfliktem.
4. Wybieram właściwą zawartość i usuwam znaczniki konfliktu.
5. Zapisuję plik.
6. Wykonuję `git add`.
7. Kończę integrację zgodnie z komunikatem Gita.

Nie nadpisuję pochopnie całego repozytorium.

---

# CZĘŚĆ V — Zasady bezpieczeństwa

- Nigdy nie wysyłam kluczy prywatnych SSH.
- Nie umieszczam haseł, tokenów, prywatnych danych ani plików `.env` w publicznym repozytorium.
- Przed `commit` sprawdzam `git status` i `git diff --cached`.
- Przed rozpoczęciem pracy na innym komputerze wykonuję `git pull`.
- Nie wykonuję `push --force`, jeśli nie wiem dokładnie, dlaczego jest potrzebny.
- Nie traktuję GitHuba jako jedynej kopii zapasowej — historia Git nie zastępuje niezależnego backupu.

---

# Mój podstawowy zestaw do zapamiętania

```bash
git status
git pull
git add -A
git diff --cached
git commit -m "Opis zmian"
git push
```

To jest podstawowy cykl pracy.

**Pobierz → zmień → sprawdź → dodaj → zatwierdź → wyślij.**
