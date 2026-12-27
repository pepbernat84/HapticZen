# Haptic Zen

**Què és:** app iOS (iPhone, iOS 16+) de relaxació sensorial. Combina textures hàptiques que responen al dit, so ASMR, paisatges sonors, respiració guiada, widgets, Apple Health i compres integrades. Està en català, castellà i anglès.

**Tecnologia:** SwiftUI · Core Haptics · AVAudioEngine · WidgetKit · HealthKit · StoreKit 2. Sense dependències externes. Python només es fa servir per generar el projecte de Xcode i els sons.

> Aquesta part és la descripció bona del projecte. El bloc de Drassana de sota es genera automàticament: no l'editis a mà.

## Estructura i regles
- `HapticZen/`: app principal. `Core/` (àudio, hàptica, Salut, botiga, dades compartides), `Models/`, `Views/` i `Resources/`.
- `HapticZenWidgets/`: widgets. Comparteixen dades amb l'app per l'App Group `group.com.hapticzen`.
- `HapticZenTests/`: tests unitaris i configuració local de StoreKit.
- `project.pbxproj` es genera: els fitxers nous s'han d'afegir a `generate_project.py`, no a mà a Xcode.
- Tot text visible va a `Localizable.xcstrings` en `ca`, `en` i `es`; el CI falla si en falta cap.
- Codi modular per a la síntesi d'actius.

## Esculls tècnics
- **Core Haptics:** el control d'intensitat multiplica la de l'esdeveniment i el de nitidesa s'hi suma. L'esdeveniment principal de cada `.ahap` ha de tenir intensitat 1.0 i nitidesa igual a `baseSharpness`.
- **Core Haptics:** un esdeveniment continu dura 30 s com a màxim. La vibració només es pot validar en un iPhone real.
- **CAF:** el chunk `desc` fa 32 bytes i no té `mBytesPerFrame`. Els sons han de ser estèreo: programar un buffer mono en un node estèreo tanca l'app.
- **AVAudioEngine:** iOS pot aturar el motor pel seu compte (trucades, auriculars). Cal consultar sempre `audioEngine.isRunning`, no una variable pròpia.
- **SwiftUI:** els reproductors i altres objectes amb estat d'una vista han d'anar en `@State`, o es recreen en cada redibuixat.
- **HealthKit:** el `success` de `requestAuthorization` no vol dir que l'usuari hagi donat permís.
- **Identificadors desats:** no canviïs els `id` de textures ni de paisatges (p. ex. `ocean_drift` és «Pluja Nocturna»), perquè són a les preferències dels usuaris.

## Comandes
```bash
# Regenerar el projecte de Xcode (conserva el Team ID)
python3 generate_project.py

# Compilar i passar els tests
xcodebuild test -scheme HapticZen -destination 'platform=iOS Simulator,name=iPhone 17'

# Regenerar els sons (requereix numpy)
python3 generate_audio_assets.py
# Només els del Paquet Elements (sense numpy)
python3 generate_audio_assets.py ocean_waves campfire
```
Textos i notes per a l'App Store: `docs/APP_STORE_METADATA.md`.

<!-- DRASSANA:START -->
# Protocol de Memòria i Vibecoding — Drassana (`haptic-zen`)

Aquest projecte (**Haptic Zen**) es gestiona centralitzadament a **Drassana** (`slug: haptic-zen`).

## 1. Flux obligatori amb el servidor MCP (`drassana`)
- **Al començar la sessió:** Crida `get_project_context("haptic-zen")` i `list_pending_tasks("haptic-zen")`.
- **En tancar una tasca o bug:** Crida `complete_task("<task_id_o_titol>")`.
- **Si detectes una tasca nova o bug:** Crida `add_task("haptic-zen", "Títol concís", "task"|"bug")`.
- **Si descobreixes un parany tècnic nou:** Crida `append_gotcha("haptic-zen", "Explicació curta de l'escull")`.
- **Al final de la sessió:** Crida `update_resume_point("haptic-zen", "On ens hem quedat + Següent pas < 15 min")`.

## 2. Punt de Represa Actual
Scripts generate_project.py i generate_audio_assets.py operatius.

## 3. Regles d'Arquitectura i Disseny
• Codi modular per a síntesi d'actius.

## 4. Avisos per a navegants i Esculls Tècnics Coneguts
• Freqüències hàptiques calibrades per al Taptic Engine d'Apple.

## 5. Comandes d'Execució i Desplegament
```bash
python generate_audio_assets.py
```

<!-- DRASSANA:END -->
