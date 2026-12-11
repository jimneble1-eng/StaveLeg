# Sådan får du StaveLeg over på din iPhone fra Windows (uden Mac)

Dette projekt indeholder allerede et færdigt GitHub Actions-workflow (`.github/workflows/build-ios-ipa.yml`), som bygger en rigtig native iPhone-app (`StaveLeg.ipa`) gratis på GitHubs macOS-servere.

---

## Trin 1: Læg projektet på GitHub

1. Opret en gratis konto (eller log ind) på [github.com](https://github.com).
2. Klik på **+** øverst til højre → **New repository**.
   - Navn: fx `StaveLeg`
   - Vælg **Public** eller **Private** *(Private repos har også gratis GitHub Actions-minutter; Public har ubegrænset gratis Actions)*.
   - Lad "Add a README" være **umarkeret** og klik **Create repository**.
3. Upload hele mappen `Elliot` til repoet på en af disse måder:
   - **Nemmeste måde på Windows (anbefalet):** Installer [GitHub Desktop](https://desktop.github.com), vælg **File → Add Local Repository**, peg på denne mappe (`Elliot`), lav en commit og klik **Publish repository**. *(Sørg for at `.github`-mappen kommer med!)*
   - **Alternativt via `git` i PowerShell** (hvis du har Git installeret):
     ```powershell
     git init -b main
     git add .
     git commit -m "Initial StaveLeg iPhone app"
     git remote add origin https://github.com/<DIT-BRUGERNAVN>/StaveLeg.git
     git push -u origin main
     ```

> **Vigtigt:** Hvis du uploader filer via træk-og-slip i browseren på github.com, springer browseren nogle gange skjulte mapper som `.github` over. Brug derfor helst **GitHub Desktop** eller **Git** (eller opret filen `.github/workflows/build-ios-ipa.yml` direkte i GitHubs web-editor via **Add file → Create new file**).

---

## Trin 2: Hent `StaveLeg.ipa` fra GitHub Actions

1. Gå ind på dit repo på GitHub og klik på fanen **Actions** øverst.
2. Du vil se workflowet **"Byg StaveLeg iPhone-app (.ipa)"** køre automatisk (tager typisk 2–4 minutter).
   - Du kan også altid starte et nyt build manuelt via **Actions → Byg StaveLeg iPhone-app (.ipa) → Run workflow**.
3. Når det er grønt ✅, klik på kørslen, scroll ned til **Artifacts**, og klik på **StaveLeg-iOS-IPA** for at hente zip-filen.
4. Pak zip-filen ud på din Windows-PC — indeni ligger filen **`StaveLeg.ipa`**.

---

## Trin 3: Installer `StaveLeg.ipa` på din iPhone fra Windows

### Anbefalet metode: Sideloadly (nemmest at komme i gang med)
1. Hent **Sideloadly** til Windows fra [sideloadly.io](https://sideloadly.io) og sørg for, at **iTunes** og **iCloud** (hentet direkte fra Apples hjemmeside — *ikke* Microsoft Store) er installeret, hvis Sideloadly beder om det.
2. Tilslut din iPhone til PC'en med USB-kabel og tryk **Godkend (Trust)** på iPhonen.
3. Åbn **Sideloadly**:
   - Træk **`StaveLeg.ipa`** ind i IPA-feltet.
   - Indtast dit **Apple-id** (et helt almindeligt gratis Apple-id er nok — brug evt. et ekstra/separat Apple-id, hvis du foretrækker det).
   - Klik **Start** og indtast kodeord + 2-faktor-kode fra din iPhone.
4. Når der står **Done**, ligger **StaveLeg** på din iPhones hjemmeskærm!

*(Alternativ til Sideloadly: **AltStore** fra [altstore.io](https://altstore.io) gør præcis det samme og kan automatisk genopfriske appen over Wi-Fi hver uge, så du ikke behøver kabel bagefter.)*

---

## Trin 4: Første gang du åbner appen på iPhonen

1. Slå **Udviklertilstand** til på iPhonen (hvis den ikke allerede er slået til):
   - *Indstillinger → Anonymitet og sikkerhed → Udviklertilstand* → slå til og genstart iPhonen.
2. Godkend din egen app-profil:
   - *Indstillinger → Generelt → VPN og enhedsadministration* → tryk på dit Apple-id → **Godkend**.
3. Åbn **StaveLeg** og spil løs! 🎉

---

## Godt at vide

- **7-dages fornyelse:** Med et gratis Apple-id udløber sideloadede apps efter 7 dage (en Apple-begrænsning). Du mister **ikke** barnets fremskridt — du kører blot Sideloadly igen (eller bruger **Auto Refresh** i Sideloadly / AltStore over Wi-Fi), så er appen aktiv i 7 nye dage med alle gemte ord intakte.
- **Tilføj flere ord senere:** Du kan redigere `StaveLeg/Data/WordBank.swift` direkte på GitHub.com (blyant-ikonet → **Commit changes**). Så bygger GitHub automatisk en ny `StaveLeg.ipa` på 2 minutter!
- **Bedre dansk stemme på iPhonen:** Gå ind i *Indstillinger → Tilgængelighed → Oplæst indhold → Stemmer → Dansk* og hent en **Forbedret** dansk stemme (fx Sara Forbedret) — så lyder oplæsningen ekstra varm og tydelig.
