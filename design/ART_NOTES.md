# Adzan — Art Direction & Asset Notes

## 1. Visual Research Takeaways (Calm Full-Bleed Illustrated iOS Apps)

Surveyed calm, single-purpose iOS apps where full-bleed artwork carries the UI (*Pillars*, *Headspace*, *Oak*, *Hello Weather*, *Rise*, *Not Boring Weather*, *Endel*, *Sunlitt*) alongside the *Allo* typeface specimen (`allo.joshpuckett.me`):

1. **Edge-to-edge horizon beats boxed vignettes.** In calm full-bleed apps (*Headspace*, *Hello Weather*, *Not Boring Weather*), artwork bleeds past the left/right edges and runs behind the status bar and home indicator (`ignoresSafeArea()`), eliminating floating "sticker in margins" framing.
2. **Strict vertical zoning protects text without muddy scrims.** Rather than placing heavy dark drop shadows or gray boxes over busy art, high-craft single-purpose apps reserve an intentional, spotless calm zone for the top status bar (top ~12%) and push interactive copy, countdowns, and CTA pills into a dedicated lower calm zone (lower ~40–55%), keeping the focal illustration uncluttered in the upper-middle band.
3. **Atmospheric time-of-day shifts carry state transitions.** Prayer and sleep apps (*Pillars*, *Rise*, *Sunlitt*) communicate state changes through light and sky temperature (cool pre-dawn hush → settled warm morning light) rather than extra chrome, badges, or banners.
4. **Restrained palette with a single spot colour.** Following *Allo*'s "warm without being too cute, clear without being too cold" discipline, keeping 80%+ of the canvas in crisp paper white (`#FCFCFC`) and limiting saturated chroma to one sparing focal spot (e.g. a small indigo crescent or warm dawn-orange sun/lantern) gives live typography effortless >15:1 contrast.
5. **Eased invisible fades prevent visible horizontal seams.** Per Emil Kowalski's UI rule (*"Gradient fade has a visible edge → Use an eased gradient"*), watercolor/mist boundaries must dissolve via smooth cubic falloff into the exact paper ground (`#FCFCFC`) so no rectangular paper edge shows behind status bars or cards.
6. **Zero baked UI, zero filler ornaments.** Keeping text, numbers, Arabic calligraphy, logos, sparkles, and fake chrome completely out of the artwork lets Flutter render crisp native typography (`tabular-nums` for the live countdown) and translucent surfaces cleanly on top.

**Sources consulted:**
- Pillars: Prayer Times & Qibla — `https://www.thepillarsapp.com` & iOS App Store preview
- Allo Typeface Specimen (Josh Puckett) — `https://allo.joshpuckett.me`
- Hello Weather — `https://helloweather.com`
- (Not Boring) Weather — `https://notbor.ing`
- Headspace & Oak iOS App Store screenshots, Dribbble/Mobbin calm full-bleed UI studies (`dribbble.com`, `theappfuel.com`)

---

## 2. Safe Text Zones & Dominant Calm Colours (For Flutter Layout)

Both portrait backgrounds are **1290 × 2796 px** (exact 9:19.5 ratio, opaque sRGB PNG, `hasAlpha: no`). All measurements below were verified programmatically from the final exported pixels.

| Asset | Dimensions | Top Calm Band (Status Bar) | Hero Artwork Band | Lower Calm Band (Live UI) | Dominant Calm Zone Hex | Recommended Text Ink |
| --- | --- | --- | --- | --- | --- | --- |
| `assets/images/bg_permission.png` | `1290 × 2796` | **`0.0% – 20.5%`** | `20.5% – 46.8%` | **`46.8% – 100.0%`** (53.2% of height) | **`#FCFCFC`** | **`#111111`** (primary ink, 18.4:1 contrast); muted copy at ~55–65% ink; dark/accent pill CTA |
| `assets/images/bg_active.png` | `1290 × 2796` | **`0.0% – 14.3%`** | `14.3% – 41.0%` | **`41.0% – 100.0%`** (59.0% of height) | **`#FCFCFC`** | **`#111111`** (primary ink); translucent white/warm-paper card (`#FFFFFF` at 72–85% opacity with hairline border `rgba(17,17,17,0.08)`) sits cleanly from ~45%–96% |

### Layout Guidance
- **Status bar style:** Dark status bar icons (`SystemUiOverlayStyle.dark`) on both screens, since `0%–14%` is spotless `#FCFCFC`.
- **`bg_permission.png`:** Place the headline (*"Let Adzan call you to prayer"*), one-sentence body, and pill button (*"Allow notifications"*) within `56%–92%` vertical height (comfortably inside the `46.8%–100%` calm zone, leaving clean breathing space below the fading mist and above the iOS home indicator).
- **`bg_active.png`:** Place the large "next prayer" countdown (`tabular-nums`) and translucent 5-prayer-row card within `45%–95%` vertical height (comfortably inside the `41.0%–100%` calm zone).
- **Before/After cross-fade:** Both images share the exact same full-bleed architectural world (left stone archway with hanging lantern + twin rounded white mosque domes & slender minaret on rolling hills). Cross-fading from `bg_permission.png` to `bg_active.png` smoothly shifts the scene from pre-Subuh cool blue-gray mist + indigo crescent to settled warm ivory daylight + golden-orange morning sun while gently lifting the horizon by ~6% to make room for the active prayer schedule.

---

## 3. Final Prompts Used

### 3.1 `bg_permission.png` (Selected from Candidate 2)
> Minimalist full-bleed 9:16 editorial matte watercolor and fine-art gouache architectural illustration on pure crisp `#FCFCFC` paper white, representing dawn just before Subuh (quiet, gentle invitation). Asymmetric, serene full-bleed dawn horizon occupying the upper-middle band: a partial pale-stone rounded Islamic archway hugging the far-left edge with one small hanging lantern glowing with a single warm spot-orange (`#FF8C29`) bead of waking light; wide open pre-dawn paper sky on the left holding a delicate indigo-blue (`#4D5CE6`) crescent moon; and a graceful pair of softly rounded white mosque domes with one slender minaret nestled on misty cool pale-stone rolling hills sweeping off the right edge. Ultra-delicate hairline architectural contours (5–10% warm ink opacity), soft diffused pre-dawn light, no harsh shadows, no generic wallpaper gradients, no chrome/glass ribbons. Top ~20% and bottom ~48% dissolve smoothly via eased mist into pure uninterrupted `#FCFCFC` paper white. No text, no letters, no numbers, no Arabic calligraphy, no logos, no UI elements, no people or faces.

*Post-processing:* White-point calibrated the faint cream sky-wash band to exact Allo `#FCFCFC` paper white, applied cubic smoothstep vertical feathering to remove any horizontal paper-band seam, and composited at exact `1290 × 2796` opaque sRGB PNG (`artBand` at `20.5%–46.8%`).

### 3.2 `bg_active.png` (Selected from Candidate 1, anchored to `bg_permission` reference)
> Direct settled morning ("after") companion to the `bg_permission` illustration in the exact same editorial matte watercolor/gouache + delicate architectural hairline style on pure `#FCFCFC` paper white. Same full-bleed panoramic viewpoint: partial pale-stone archway hugging the left edge with its small hanging lantern calmly lit in warm amber, the same two softly rounded pale mosque domes and slender minaret on gentle warm ivory-sand rolling hills sweeping off the right edge, and a peaceful small circular warm golden-orange morning sun orb (`#FF8C29` / `#FFCC00`) floating cleanly in the upper-left sky (replacing the pre-dawn crescent). Mood: settled, peaceful, complete morning stillness. Compactly framed in the upper-middle band, dissolving seamlessly into spotless pure `#FCFCFC` paper white across the top ~14% and the entire bottom ~56%. No text, no letters, no numbers, no Arabic calligraphy, no logos, no UI cards, no buttons, no people or faces, no harsh shadows.

*Post-processing:* Identical `#FCFCFC` white-point paper calibration + cubic smoothstep feathering, composited at exact `1290 × 2796` opaque sRGB PNG (`artBand` at `14.3%–41.0%`, leaving `59.0%` lower calm zone).

### 3.3 `app_icon.png` (Selected from Candidate 3)
> Square 1:1 app icon for iOS and Android representing Adzan, a calm single-purpose Muslim prayer-time notification app. Soft 3D matte tactile sculpture (clay / smooth matte ceramic) on a quiet full-bleed serene Allo teal background (restrained two-stop vertical shift from `#00C2AE` at top to `#009488` at bottom). Centered subject filling ~76% of the square with ~12% safe breathing margin: a playful shape-pun sculpture where a plump, friendly vibrant coral-orange (`#FF8C29`) crescent moon gently cradles a smooth, rounded soft-white (`#F8F6F5`) mosque dome nestled in its curve, with one glowing warm golden-yellow (`#FFCC00`) lantern-orb perched cleanly inside the dome's arch. Built from 3 broad rounded inflated forms, broad soft upper-left lighting, wide bevels, soft ambient occlusion at overlaps, one short diffuse contact shadow. Readable at 32 px and 60 px, strong grayscale separation, full-bleed square edge-to-edge, no rounded corners baked in, no transparency, no text, no thin filigree, no cartoon faces, no hard chrome, no existing logos or artist imitation.

### 3.4 `app_icon_foreground.png` (Android Adaptive Icon Foreground)
Extracted directly from the winning `app_icon.png` symbol via chroma-distance + exterior flood-fill alpha matting with anti-aliased edge color decontamination (despill) and underside cast-shadow removal, then optically centered and scaled so the entire symbol's enclosing circle fits strictly inside the **66% Android adaptive icon safe zone**:
- Canvas: `1024 × 1024` sRGB RGBA PNG (`hasAlpha: yes`)
- Transparent exterior: `78.7%` of pixels (`alpha == 0`)
- Enclosing radius from center `(512, 512)`: **`316.2 px`** (safely inside the 66% safe-zone circle radius of `338.0 px`, leaving `21.8 px` of breathing room against circular launcher masks)
- Recommended Android adaptive icon background color (`adaptive_icon_background` in `flutter_launcher_icons` / `ic_launcher_background`): **`#05A797`** (exact sampled teal mid-tone of `app_icon.png`, or vertical gradient `#05BEA8` → `#068F86`).

---

## 4. App Icon Quality Report (`design-playful-app-icons` Rubric)

```text
Lane: Soft 3D object (tactile sculpted clay/matte-ceramic, no forced face per respectful Allo warmth)
Metaphor: Crescent moon cradling a softly lit mosque dome + glowing prayer-call lantern + warm, peaceful, approachable
Palette: Serene Allo Teal ground (#05BEA8 -> #068F86), Coral-Orange crescent (#FF8C29), Matte Soft-White dome (#F8F6F5), Warm Yellow lantern spot (#FFCC00)
Signature hook: Shape-pun asymmetric embrace — plump crescent cradling the cozy illuminated dome
Score: 95/100
  - Product meaning:   19/20 (unmistakably Islamic prayer/Adzan at a glance; cannot be confused with unrelated categories)
  - Silhouette:        19/20 (bold asymmetric crescent + peaked dome reads cleanly as a solid silhouette)
  - Small-size clarity:18/20 (tested at 1024, 180, 60, and 32 px; crescent, white dome, and warm glowing arch dot remain clear at 32 px)
  - Color & contrast:  15/15 (strong color and grayscale separation; pops crisply on both #F2F2F7 light and #111111 dark launchers)
  - Style coherence:   10/10 (consistent soft matte-ceramic material, single upper-left light, broad bevels, soft overlap AO)
  - Originality:        9/10 (fresh Allo coral-orange + teal + paper-white direction, distinct from generic green/gold silhouettes)
  - Platform readiness: 5/5  (opaque 1024x1024 full-bleed square for iOS; verified transparent 66%-safe foreground for Android)
Small-size result: At 32 px and 60 px on both light and dark launchers, the orange crescent and white dome silhouette separate sharply from the teal field and the glowing lantern dot remains legible inside the arch.
Production status: Ready
```

---

## 5. Candidate Selection Log

Rejected candidates are preserved in `/Users/dzikran/dev/adzan/design/candidates/`:
- `bg_permission_cand1.png` *(rejected)* — Centered courtyard archway vignette; very refined, but floats inside side margins rather than true full-bleed edge-to-edge and compresses poorly for the 55% lower zone of `bg_active`.
- `bg_permission_cand3.png` *(rejected)* — Intimate Moroccan horseshoe window arch; poetic, but floats as a vignette and lacks the sweeping dawn mosque horizon.
- `bg_active_cand2.png` *(rejected)* — Pulled-back morning hills without the left archway; loses the direct 1:1 visual continuity with the winning `bg_permission` scene and leaves slight side margins on the hills.
- `app_icon_cand1.png` *(rejected)* — White dome + floating yellow crescent on cobalt blue; clean at 32 px, but the dome risks reading slightly like a white igloo/tent at tiny sizes when the detached crescent shrinks.
- `app_icon_cand2.png` *(rejected)* — Tilted white lantern on Allo orange; great tactility, but weaker product specificity (could read as a camping or sleep-lamp app without an Islamic crescent/dome cue).

## Icon change (2026-12-11)

The user chose the blue candidate, a white dome with a yellow crescent (`design/candidates/app_icon_cand1.png`), over the teal crescent-and-mosque icon. The teal version is kept as `design/candidates/app_icon_teal*.png`. The Android adaptive foreground was keyed out of the blue background and scaled so the symbol fits the 66% safe zone (bbox diagonal 660px). Adaptive background colour: `#0B7CE9`.
