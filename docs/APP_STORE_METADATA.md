# Haptic Zen — App Store Connect Metadata & Release Guide

Document de referència preparat per copiar i enganxar directament a **App Store Connect**.

---

## 1. Configuració General de l'App

* **Nom a l'App Store**: `Haptic Zen: Calm & ASMR` («Haptic Zen» ja l'usa una altra app; sota la icona hi surt «Haptic Zen»)
* **Bundle ID (App principal)**: `com.hapticzen.app`
* **Bundle ID (Widget Extension)**: `com.hapticzen.app.widget`
* **App Group**: `group.com.hapticzen`
* **Categoria principal**: Health & Fitness
* **Categoria secundària**: Lifestyle
* **Edat (Age Rating)**: 9+ (declara temes de benestar; 4+ en sistemes anteriors a la versió 26)
* **Copyright**: `2026 Josep Bernat Sanchez Moner`
* **Preu i disponibilitat**: gratuïta, 174 països (sense la Xina continental), només iPhone (ni Mac ni Vision Pro)
* **Encriptació (`ITSAppUsesNonExemptEncryption`)**: `NO` (ja declarat a `Info.plist`)

### Configuració ràpida de signatura per a dispositiu i TestFlight
Un cop tinguis el teu Team ID d'Apple Developer (10 caràcters alfanumèrics), executa:

```bash
python3 generate_project.py --team-id EL_TEU_TEAM_ID
```

Aquest valor es conservarà automàticament en futures regeneracions de `project.pbxproj`. Per a compilacions sense compte de pagament al simulador, pots netejar-lo amb `--team-id ""`.

---

## 2. Fitxes Localitzades (App Store Connect)

> Les descripcions ja inclouen les funcions de la 1.2: no les publiquis abans que surti aquesta versió. Les de la 1.1 són al commit `a723dd3` i les de la 1.0, al `4648ff4`.

> Nota: App Store Connect suporta català dins l'idioma **Catalan** (`ca`), espanyol dins **Spanish (Spain)** (`es-ES`), i anglès dins **English (U.S.)** / **English (U.K.)** (`en-US`).

### 🟡 Català (`ca`)

* **Subtítol** *(màx. 30 caràcters)*:
  `Mindfulness Tàctil i ASMR` *(25 caràcters)*

* **Text promocional** *(màx. 170 caràcters)*:
  `Transforma el teu iPhone en un refugi tàctil. Sent textures realistes amb el Taptic Engine, respira amb guia hàptica i sincronitza minuts de calma amb Apple Health.` *(163 caràcters)*

* **Paraules clau** *(màx. 100 caràcters)*:
  `hàptic,asmr,mindfulness,relaxació,calma,respiració,tàctil,estrès,ansietat,meditació,zen,son` *(91 caràcters)*

* **Descripció**:
  ```text
  Haptic Zen converteix el teu iPhone en una experiència sensorial dissenyada per reduir l'estrès, calmar l'ansietat i recuperar el focus mitjançant el tacte i el so.

  DISSENYAT PER AL TAPTIC ENGINE
  Llisca el dit per un llenç fosc i minimalista i sent com la pantalla respon en temps real a la velocitat i el ritme del teu moviment amb patrons Core Haptics d'alta precisió i àudio espacial ASMR:
  • Plàstic de bombolles (Bubble Wrap) — gratuïta
  • Sorra cinètica (Kinetic Sand) — gratuïta
  • Màquina d'escriure (Typewriter) — Paquet Mecànic
  • Engranatges (Gears) — Paquet Mecànic
  • Pluja intensa (Heavy Rain) — Paquet Natural
  • Trepitjant neu (Stepping Snow) — Paquet Natural
  • Onades de mar (Ocean Waves) — Paquet Elements
  • Foc de llenya (Campfire) — Paquet Elements

  RESPIRACIÓ GUIADA HÀPTICA
  Tanca els ulls i segueix el ritme amb el dit sobre la pantalla. El motor hàptic modula la intensitat de forma progressiva per guiar cada fase de quatre tècniques conegudes, o del teu propi ritme:
  • Calma 4-2-6-2 (Paced) per activar la resposta parasimpàtica
  • Respiració quadrada 4-4-4-4 (Box Breathing) per a concentració
  • Tècnica 4-7-8 per a relaxació profunda i descans
  • Coherència cardíaca 5-5 per a equilibri HRV
  • El meu ritme: tria tu els segons de cada fase
  Tria una sessió d'1, 3, 5 o 10 minuts, amb un resum del dia al final, o respira sense límit.

  PAISATGES SONORS I PERSONALITZACIÓ
  • 5 paisatges sonors continus generats en estèreo (Jardí Zen, Ressonància Còsmica, Bols Tibetans, Rierol del Bosc i Pluja Nocturna).
  • Barreja dos paisatges alhora, cadascun amb el seu volum.
  • Ajust fi d'intensitat hàptica, nitidesa, volum, sensibilitat tonal i estil visual (Ones, Partícules o Ombra).
  • Objectiu diari personalitzable (de 5 a 60 minuts) sincronitzat amb els widgets de la pantalla d'inici i de bloqueig.
  • Integració opcional amb Apple Health (Mindful Minutes).

  CONVERTEIX LA CALMA EN UN HÀBIT
  • Historial dels últims 7 o 30 dies, amb la mitjana diària i la ratxa més llarga.
  • Recordatori diari opcional, a l'hora que tu triïs.
  • Accions per a l'app Dreceres i per a Siri, en els idiomes que Siri admet.

  PRIVADESA ABSOLUTA
  Sense comptes, sense anuncis i sense seguiment. Les teves preferències i el progrés diari es queden exclusivament al teu dispositiu.
  ```

---

### 🔴 Castellà (`es-ES`)

* **Subtítol** *(màx. 30 caràcters)*:
  `Mindfulness Táctil y ASMR` *(25 caràcters)*

* **Text promocional** *(màx. 170 caràcters)*:
  `Convierte tu iPhone en un refugio táctil. Siente texturas realistas con el Taptic Engine, respira con guía háptica y registra tus minutos de calma en Apple Health.` *(161 caràcters)*

* **Paraules clau** *(màx. 100 caràcters)*:
  `háptico,asmr,mindfulness,relajación,calma,respiración,táctil,estrés,ansiedad,meditación,zen,sueño` *(96 caràcters)*

* **Descripció**:
  ```text
  Haptic Zen convierte tu iPhone en una experiencia sensorial diseñada para reducir el estrés, calmar la ansiedad y recuperar el enfoque a través del tacto y el sonido.

  DISEÑADO PARA EL TAPTIC ENGINE
  Desliza el dedo por un lienzo oscuro y minimalista y siente cómo la pantalla responde en tiempo real a la velocidad y al ritmo de tu movimiento con patrones Core Haptics de alta precisión y audio espacial ASMR:
  • Plástico de burbujas (Bubble Wrap) — gratuita
  • Arena cinética (Kinetic Sand) — gratuita
  • Máquina de escribir (Typewriter) — Paquete Mecánico
  • Engranajes (Gears) — Paquete Mecánico
  • Lluvia intensa (Heavy Rain) — Paquete Naturaleza
  • Pisando nieve (Stepping Snow) — Paquete Naturaleza
  • Olas del mar (Ocean Waves) — Paquete Elementos
  • Fuego de leña (Campfire) — Paquete Elementos

  RESPIRACIÓN GUIADA HÁPTICA
  Cierra los ojos y sigue el ritmo con el dedo sobre la pantalla. El motor háptico modula la intensidad de forma progresiva en cada fase de cuatro técnicas conocidas, o de tu propio ritmo:
  • Calma 4-2-6-2 para activar el sistema parasimpático
  • Respiración cuadrada 4-4-4-4 (Box Breathing) para concentración
  • Técnica 4-7-8 para relajación profunda y descanso
  • Coherencia cardíaca 5-5 para equilibrio HRV
  • Mi ritmo: elige tú los segundos de cada fase
  Elige una sesión de 1, 3, 5 o 10 minutos, con un resumen del día al final, o respira sin límite.

  PAISAJES SONOROS Y PERSONALIZACIÓN
  • 5 paisajes sonoros continuos en estéreo (Jardín Zen, Resonancia Cósmica, Cuencos Tibetanos, Arroyo del Bosque y Lluvia Nocturna).
  • Mezcla dos paisajes a la vez, cada uno con su volumen.
  • Ajuste fino de intensidad háptica, nitidez, volumen, sensibilidad tonal y estilo visual (Ondas, Partículas o Sombra).
  • Objetivo diario personalizable (de 5 a 60 minutos) sincronizado con los widgets de pantalla de inicio y bloqueo.
  • Integración opcional con Apple Health (Mindful Minutes).

  CONVIERTE LA CALMA EN UN HÁBITO
  • Historial de los últimos 7 o 30 días, con la media diaria y la racha más larga.
  • Recordatorio diario opcional, a la hora que tú elijas.
  • Empieza a respirar con Siri o desde la app Atajos.

  PRIVACIDAD ABSOLUTA
  Sin cuentas, sin anuncios y sin rastreadores. Tus preferencias y tu progreso diario permanecen exclusivamente en tu dispositivo.
  ```

---

### 🔵 Anglès (`en-US`)

* **Subtítol** *(màx. 30 caràcters)*:
  `Tactile Mindfulness & ASMR` *(26 caràcters)*

* **Text promocional** *(màx. 170 caràcters)*:
  `Turn your iPhone into a tactile sanctuary. Feel lifelike textures via Core Haptics, practice haptic-guided breathing, and sync Mindful Minutes with Apple Health.` *(158 caràcters)*

* **Paraules clau** *(màx. 100 caràcters)*:
  `haptic,asmr,mindfulness,relaxation,calm,breathing,tactile,stress,anxiety,meditation,zen,sleep,focus` *(99 caràcters)*

* **Descripció**:
  ```text
  Haptic Zen turns your iPhone into a calming sensory sanctuary crafted to ease stress, soothe anxiety, and restore focus through precision touch and spatial sound.

  ENGINEERED FOR THE TAPTIC ENGINE
  Glide your finger across a distraction-free dark canvas and feel dynamic Core Haptics paired with velocity-reactive spatial ASMR audio:
  • Bubble Wrap — included free
  • Kinetic Sand — included free
  • Typewriter — Mechanical Pack
  • Gears — Mechanical Pack
  • Heavy Rain — Nature Pack
  • Stepping Snow — Nature Pack
  • Ocean Waves — Elements Pack
  • Campfire — Elements Pack

  HAPTIC-GUIDED BREATHING
  Close your eyes and rest a finger on the breathing sphere. Continuous haptic modulation guides every inhale, hold, and exhale across four well-known techniques, or your own rhythm:
  • Paced 4-2-6-2 for parasympathetic calming
  • Box Breathing 4-4-4-4 for focus and emotional balance
  • 4-7-8 Relaxation for deep calm and sleep readiness
  • Resonant Coherence 5-5 for Heart Rate Variability coherence
  • My Rhythm: choose the seconds of each phase yourself
  Choose a 1, 3, 5 or 10 minute session, with a summary of your day at the end, or breathe with no limit.

  AMBIENT SOUNDSCAPES & PERSONALIZATION
  • 5 seamless stereo soundscapes (Zen Garden, Cosmic Resonance, Tibetan Bowls, Forest Stream, and Night Rain).
  • Mix two soundscapes at once, each with its own volume.
  • Fine-tune haptic intensity, sharpness, audio volume, pitch response, and visual style (Ripple, Particles, or Shadow).
  • Customizable daily mindful goal (5–60 minutes) synced live to Home Screen and Lock Screen widgets.
  • Optional Apple Health integration to save Mindful Minutes.

  TURN CALM INTO A HABIT
  • History for the last 7 or 30 days, with your daily average and longest streak.
  • Optional daily reminder at the time you choose.
  • Start breathing with Siri or from the Shortcuts app.

  PRIVATE BY DESIGN
  No accounts, no ads, no analytics SDKs. All preferences and daily mindfulness stats stay strictly on your device.
  ```

---

## 3. Productes In-App Purchase (StoreKit 2)

Configurar a **App Store Connect → Monetization → In-App Purchases** amb els mateixos identificadors de `ProductIDs.swift` i `HapticZen.storekit`:

| Product ID | Tipus | Family Sharing | Preu orientatiu | Nom (`ca` / `es` / `en`) |
| :--- | :--- | :---: | :---: | :--- |
| `com.hapticzen.pack.mechanical` | Non-Consumable | Sí | $1.99 | Paquet Mecànic / Paquete Mecánico / Mechanical Pack |
| `com.hapticzen.pack.nature` | Non-Consumable | Sí | $1.99 | Paquet Natural / Paquete Naturaleza / Nature Pack |
| `com.hapticzen.pack.elements` *(1.2, encara no creat)* | Non-Consumable | Sí | $1.99 | Paquet Elements / Paquete Elementos / Elements Pack |

Descripcions *(màx. 45 caràcters)*:
* **`com.hapticzen.pack.mechanical`**:
  * `ca`: *Textures de màquina d'escriure i engranatges*
  * `es`: *Texturas de máquina de escribir y engranajes*
  * `en`: *Typewriter and precision gears textures*
* **`com.hapticzen.pack.nature`**:
  * `ca`: *Textures de pluja intensa i neu trepitjada*
  * `es`: *Texturas de lluvia intensa y nieve pisada*
  * `en`: *Heavy rain and stepping on snow textures*
* **`com.hapticzen.pack.elements`**:
  * `ca`: *Textures d'onades de mar i foc de llenya*
  * `es`: *Texturas de olas del mar y fuego de leña*
  * `en`: *Ocean waves and campfire textures*

---

## 4. Etiqueta de Privadesa (*App Privacy*)

Coherent amb `HapticZen/Resources/PrivacyInfo.xcprivacy` i `HapticZenWidgets/PrivacyInfo.xcprivacy`:

* **Data Not Collected**: Seleccionar **"No, we do not collect data from this app."**
  * L'app no envia cap dada fora del dispositiu, no fa servir analítica ni SDKs de tercers, i les dades de HealthKit només s'escriuen localment a l'app Salut d'Apple sota permís explícit de l'usuari (`NSHealthUpdateUsageDescription`).
* **URL de Política de Privadesa**: `https://pepbernat84.github.io/HapticZen/privacy.html` (també serveix com a URL de suport).

---

## 5. Notes per als Revisors d'Apple (*App Review Notes*)

```text
Thank you for reviewing Haptic Zen!

1. Navigation / Accessing the Menu:
   The main screen is a distraction-free tactile canvas. After dismissing the initial onboarding screen, open the menu using any of these gestures:
   - Tap anywhere with 3 fingers, OR
   - Swipe left from the right edge of the screen, OR
   - Use VoiceOver Magic Tap.

2. Hardware Note (Core Haptics):
   Haptic Zen relies on Apple's Core Haptics / Taptic Engine for tactile textures and guided breathing feedback. Please test on a physical iPhone (iOS Simulator does not produce haptic feedback).

3. HealthKit Integration:
   HealthKit tracking is disabled by default and is strictly opt-in under Menu -> Settings -> Sync with Apple Health. When enabled, sessions longer than 5 seconds are saved locally as Mindful Minutes.

4. Background Audio:
   The audio background mode keeps the ambient soundscape playing with the screen locked while the Sleep Timer is running. To test: Menu -> Settings -> choose a Soundscape, set the Sleep Timer to 5 minutes, and lock the device.

5. In-App Purchases:
   Three Non-Consumable texture packs (com.hapticzen.pack.mechanical, com.hapticzen.pack.nature and com.hapticzen.pack.elements) and a Restore Purchases button are accessible under Menu -> Store (or by tapping any locked texture).

6. New in 1.1:
   - Timed sessions: Menu -> Breathing -> tap the timer at the top right and choose 1, 3, 5 or 10 minutes. The session ends when the current breath cycle finishes, up to about 20 seconds after the timer reaches zero, and then shows a summary.
   - History: Menu -> Settings -> History. It is empty until you complete some activity.
   - Daily reminder: Menu -> Settings -> Daily reminder. It is off by default, and notification permission is only requested when the user turns it on. It is a local notification; the app has no server.
   - Siri and Shortcuts: say "Start breathing with Haptic Zen", or open the Shortcuts app and choose Haptic Zen.

7. New in 1.2:
   - Custom breathing rhythm: Menu -> Breathing -> tap the pattern name at the top left and choose "Adjust My Rhythm". Inhale and exhale can be set from 2 to 12 seconds, and each pause from 0 to 10 seconds.
   - Mixing soundscapes: Menu -> Settings -> choose an Ambient Soundscape, then a second one in "Mix With".
   - Elements Pack: a new Non-Consumable purchase with two textures, Ocean Waves and Campfire, under Menu -> Store.
```

---

## 6. Novetats de la versió 1.1 (*What's New in This Version*)

Camp «Novetats» de la fitxa de la versió *(màx. 4000 caràcters)*. No s'hi esmenta la petició de valoració.

### 🟡 Català (`ca`)

```text
Aquesta versió t'ajuda a convertir la calma en un hàbit.

• Sessions amb durada: respira 1, 3, 5 o 10 minuts. La sessió s'acaba suaument, al final d'una respiració, i et mostra un resum del dia.
• Historial: consulta els teus minuts dels últims 7 o 30 dies, la mitjana diària i la ratxa més llarga.
• Recordatori diari: tria l'hora i rep un avís per fer una pausa. Està desactivat fins que tu l'activis.
• Dreceres i Siri: comença a respirar des de l'app Dreceres, o amb la veu en els idiomes que Siri admet.

També hem corregit el menú de respiració, que a mitja pantalla podia quedar tallat.

Com sempre, sense comptes ni anuncis: l'historial es queda al teu iPhone.
```

### 🔴 Castellà (`es-ES`)

```text
Esta versión te ayuda a convertir la calma en un hábito.

• Sesiones con duración: respira 1, 3, 5 o 10 minutos. La sesión termina con suavidad, al final de una respiración, y te muestra un resumen del día.
• Historial: consulta tus minutos de los últimos 7 o 30 días, la media diaria y la racha más larga.
• Recordatorio diario: elige la hora y recibe un aviso para hacer una pausa. Está desactivado hasta que tú lo actives.
• Siri y Atajos: di «Empieza a respirar con Haptic Zen» o inicia una sesión desde la app Atajos.

También hemos corregido el menú de respiración, que a media pantalla podía quedar cortado.

Como siempre, sin cuentas ni anuncios: el historial se queda en tu iPhone.
```

### 🔵 Anglès (`en-US`)

```text
This update helps you turn calm into a habit.

• Timed sessions: breathe for 1, 3, 5 or 10 minutes. Each session ends gently, at the end of a breath, and shows a summary of your day.
• History: see your minutes for the last 7 or 30 days, your daily average and your longest streak.
• Daily reminder: pick a time and get a nudge to take a break. It stays off until you turn it on.
• Siri and Shortcuts: say “Start breathing with Haptic Zen” or start a session from the Shortcuts app.

We also fixed the breathing menu, which could be cut off at half screen.

As always, no accounts and no ads: your history stays on your iPhone.
```

---

## 7. Novetats de la versió 1.2 (*What's New in This Version*)

### 🟡 Català (`ca`)

```text
Més maneres de trobar la teva calma.

• El meu ritme: tria els segons d'inhalar, mantenir, exhalar i descansar, i deixa't guiar al teu pas.
• Barreja de sons: combina dos paisatges sonors, com bols tibetans i pluja nocturna, cadascun amb el seu volum.
• Paquet Elements: dues textures noves, Onades de Mar i Foc de Llenya, amb so i vibració propis. Es compra a part, a la Botiga.

Com sempre, sense comptes ni anuncis.
```

### 🔴 Castellà (`es-ES`)

```text
Más maneras de encontrar tu calma.

• Mi ritmo: elige los segundos para inhalar, mantener, exhalar y descansar, y déjate guiar a tu paso.
• Mezcla de sonidos: combina dos paisajes sonoros, como cuencos tibetanos y lluvia nocturna, cada uno con su volumen.
• Paquete Elementos: dos texturas nuevas, Olas del Mar y Fuego de Leña, con sonido y vibración propios. Se compra aparte, en la Tienda.

Como siempre, sin cuentas ni anuncios.
```

### 🔵 Anglès (`en-US`)

```text
More ways to find your calm.

• My Rhythm: choose how many seconds to inhale, hold, exhale and rest, and be guided at your own pace.
• Mix sounds: combine two soundscapes, such as Tibetan Bowls and Night Rain, each with its own volume.
• Elements Pack: two new textures, Ocean Waves and Campfire, with their own sound and vibration. Sold separately in the Store.

As always, no accounts and no ads.
```
