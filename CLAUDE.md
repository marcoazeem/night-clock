# Night Clock

Flutter nightstand clock that turns a spare Galaxy Note 8 into a bedside
display. It stands on a wireless charger and turns both ways up, because
the user lays it on its side once it's full to take it off the coil and
stop it charging all night — so both orientations have to read as a clock.
Both ways up the time is one `HH:MM` line (portrait used to stack HH over
MM; the user flattened it to free room for the lights and AC). Either way a fading white hairline and the date sit under the time, on a
true-black background for AMOLED. (There's no battery bar any more — the
phone is always on the charger, so the user had it removed along with
battery_plus. Don't bring it back.)
(A month calendar used to sit on the right in landscape; the user removed
it as redundant — don't reintroduce it, in either orientation.)

Since Oct 2026 it's a bedside *dashboard*: the clock plus a panel of the
user's smart lights, ACs and TV. The phone now lives on the charger, so
battery saving no longer constrains design. On 19 Oct 2026 the user asked
for a "major" modern redesign — colour, a background, glass — see Look
below. The old rule "one font, two colours, spare" no longer holds.

## Target device

- Samsung Galaxy Note 8 (SM-N950F), Android 9, usually connected over USB.
  adb serial: `ce0617165451ea26057e` — always pass `-s` (a stale offline
  emulator entry often makes bare `adb` fail with "more than one device").
- Phone renders at HD+, so in portrait that's 720×1480 at 280 dpi —
  411×845 logical, devicePixelRatio 1.75 (landscape: 1480×720 physical,
  845×411 logical). Screenshots come out at the physical size.
- Package is `com.ismail.night_clock` (not `com.example.…`); launch with
  `adb shell am start -n com.ismail.night_clock/.MainActivity`.
- Screen is failing (Oct 2026): a dark patch top-right and a purple line
  (the S8/Note 8 hardware fault — not fixable in software). Heat speeds it
  up, so fast wireless charging was turned off at the user's request
  (`settings put global wireless_fast_charging 0`). The phone can't stop
  charging at 100% itself (Android 9 has no Protect battery; no root); a
  Tapo smart plug driven by the app was offered as the way to do it.
- Do NOT inject input (`adb shell input ...`) — the user often holds the
  phone. Verify visuals with golden tests instead (see below). That
  includes `keyevent WAKEUP`: if `dumpsys power` says `mWakefulness=Asleep`
  a screencap is all black, and the fix is to ask the user to wake it.

## Door tablet (Dec 2026)

- A Galaxy Tab A 10.1 (SM-T510), Android 10, **32-bit** (armeabi-v7a —
  install `app-armeabi-v7a-release.apk`, not arm64), 1920×1200 at 240 dpi
  = 1280×800 logical, LCD. adb serial `R52MB0WZAQA`. Mounted by the main
  door in **landscape**, luxury look; the "main" dashboard of the house.
- Built with a second define file on top: `--dart-define-from-file=lights.json
  --dart-define-from-file=door.json` (later files override; door.json is
  gitignored). door.json: `START_ROOM` "Home" (opens on, and returns to,
  the home page — `_homeRoom` null), `DOOR_PIN` (the user chose Haam's
  Room's code), `ENERGY_FROM` "" and `ENERGY_SEED_FROM` (the phone).
- **Passcode** (`DOOR_PIN`, the user: "people might press it for fun",
  then "all rooms must need passcode"): every room asks for a code each
  time it's opened — its own ROOM_PINS code, else DOOR_PIN (`_rooms` gives
  the rest DOOR_PIN). The clock and home page stay open to look at; the
  idle walk home (2 min) means the next visit asks again. The earlier
  tablet-wide unlock + padlock is retired (`_locked` stays false) — it
  made people enter the code twice.
- **Leaving** (home page, door tablet only): every light, AC and TV in
  every room off (`_leave`; Hisense only if on, boxes only if on). It
  always asks for the passcode first, locked or not (`_leavePin`, the
  user asked) — the right code runs it, no tap-again step; tapped while
  locked it goes straight to Leaving's pad (`_leaveKey` hit test in
  `_lockedOff`), so the code is entered once. It locks after.
- **Layout = the iPad's** (the user: "same as the ipad", it looked
  "enlarged" with the phone's sizes scaled ×1.95): `_tablet` (landscape,
  short side ≥ 600) switches the screen to `_tabletBody` — a port of
  ClockViewController's luxury layout at the iPad's points × k (short side
  / 768): full-width top bar (title + padlock), clock column `_TabletFace`
  (FaceView: date Inter Medium 15, Jost 142, "MALÉ · SUNNY"), the picture
  filling the column with its right edge fading, `_EnergyStrip` (Lux.m's
  NCEnergyStrip + graph) in a room, full-width tabs with full room names.
  The panels take iPad sizes through `_d(s, phone, pad)` (Panel.m's
  kLightH 150, kDimmerH 56 …); home unit 19.3·k; no HOME card. No drift
  (LCD). The phone's layout is untouched (`_tablet` false).
- **Animated always** (the user: "this will be outside"): the tablet's
  picture plays at every hour and through standby — no grey still.
  Its clip follows the weather on every page, home included (storm /
  night after 19:00 / sunny) — not the forest (the user asked). Rain or
  thunder plays `storm.mp4` (10 Dec 2026, the user's clip; original in
  the root, shrunk like the others), but drizzle (WMO 51–57) plays
  `rainy.mp4` (11 Dec, the user asked); the phone keeps `rainy`.
  On the home page it fills the whole screen under a dark wash (the
  user asked); in a room it's the iPad's column picture.
- **Home page on the tablet** (the user's asks, 5 Dec 2026): the 3D house
  render is replaced by `_RoomGrid` (luxury.dart) — four room cards,
  2×2: number, name (Jost Light), what's on ("2 OF 6 LIGHTS ON ·
  COOLING" / ALL OFF), device glyphs lit gold when on, the room's draw
  and a gold bar for its share of the house's; the edge goes gold when
  anything's on. The counts and energy cards have a dark backing over the
  clip; the face's date, "MALÉ · RAIN" and the title are ivory with a
  shadow there, the weather icon 64 pt. The phone and iPad keep the house.
  The home cards are frosted glass on the tablet (`_LuxCard(glass:)`,
  `_frost` in _GlowCard: blur 14 under black 0.45 — the user wanted them
  "a little transparent but readable"); the top bar says "WELCOME TO OUR HOME"
  on the home page (the tab stays "Home"). Blur cost measured: ~5–10% of one core (`NO_BLUR` define to compare).
- **Screensaver** (7 Dec 2026, the user asked; lib/screensaver.dart):
  untouched 2 min (`_saverAfter`, tablet only), `_Screensaver` covers the
  screen — the weather's clip full-bleed under a wash, date, time (Jost
  200), the Meteocon *always animated* (night too — the user said
  Meteocons animated must be used), temperature, "MALÉ · …", the holiday,
  three glass chips top-right (lights on / ACs cooling / screens on —
  icon + number, gold when > 0) and a quote crossfading every 30 s
  (`_quotes`; some tagged to rainy / night / sunny). The dashboard stays
  built under it (Offstage) and its clips stop (`standby: _saver`); the
  first touch only ends it.
- **Power dial** (screensaver, lib/energy_circuit.dart): under the three
  count chips, traces carry current down into an open watch movement with
  a bolt in its core, turning faster with the draw; only live while
  something's on. **It must look like `screensaver-mockup.png`** (26 Dec
  2026: "why doenst it look like this??") and **aged** ("it shouldnt look
  new give it the same patina"). A first redo that kept the old six equal
  wheels, shiny, was rejected. The mock-up is one flat picture, so it's
  rebuilt in 3D from its measurements: two big wheels behind, a six-spoke
  wheel under the rim meshing with a solid steel one (42 : 28 teeth), the
  60-tooth centre ring on top, a swept skeleton frame, garnets, links
  hanging from the studs. One set per clip (`circuitFinish`): night
  bronze, sunny brass, rainy grey silver, storm gunmetal, each lit from
  its clip's colours and light direction.
  - Layers, back to front (`DialArt`): base, wheels A2, A1, C, B, frame,
    centre — `assets/circuit/<art>_<part>.webp`, 4.1 MB in all; only the
    clip on screen is decoded (~19 MB). A wheel is a sheet of frames under
    fixed light, one tooth/spoke period long, drawn as the nearest frame
    plus a turn of ≤ 1°, so the light and grime never spin with it. The
    vector dial is only the fallback until the pictures load.
  - Traces, studs' light, sparks, bolt and glow are live in code. The
    traces are the dial's metal ("the circuit board also match the
    color"): `_track`, bright edge toward `CircuitFinish.key`. The current
    "sparks a little": `_sparks`, worked out from the phase, no state.
  - Remake (`tool/dial/`): `python shapes.py shapes.json` (needs shapely)
    → `Blender -b -P movement.py -- <night|sunny|rainy|storm> all
    <out>/<finish>` (~1 min each, Blender 5.1 headless, **one at a time**)
    → `python3 sheets.py <out> assets/circuit`. Metal's GPU denoiser
    returns black frames at random: movement.py checks each and redoes it,
    sheets.py refuses a set with one. The patina is in `metal()`: oxide by
    occlusion + clouds, worn edges by the Bevel node, hand-finish swells.
- **Live touches** (13 Dec 2026; the user liked a web board's moving bits
  but said "dont copy the whole thing", just "a little moving elements"
  on lights and AC, in the screensaver too): tablet only, in luxury.dart's
  `_Loop` painters — a lit light's dot is `_livePulse` (breathing core,
  rings going out) and its bulb sits in a breathing `_bulbGlow` (stronger
  with the level); a running AC gets the pulse after AIR CON and
  `_airflow` waves drifting behind its name; the saver's counts get the
  icon moves (`_aliveGlyph`). Then (same day, the user: "just animate the
  existing screen a little … without redesigning the whole thing") the
  home page too, via `_aliveGlyph`: a glyph that's on in a room card or
  the three count cards moves — bulb glows, snowflake turns (14 s),
  screen breathes. Dark page kept. The dashboard under the
  saver is in `TickerMode(enabled: !_saver)` so these stop there.
- **Bars**: immersive mode is re-asserted (`_hideBars`) 3 s after the
  bars show, on resume, every minute and at the saver — the user saw the
  nav and status bars stay up on the tablet.
- Another SM-T510 (`R52MB0WYL8V`) runs the user's fridge_assistant app —
  not the door tablet; don't install Night Clock on it.
- **Energy host**: the tablet now keeps the house's count (was the phone).
  It took the phone's once on first launch (`ENERGY_SEED_FROM`, prefs
  `energySeeded`); the phone and iPad take the tablet's at launch + daily
  (`ENERGY_FROM` in lights.json = tablet:8787; the phone app syncs too
  now — `EnergyMeter.adopt`, `EnergyTracker._sync`). Every device still
  serves GET /energy. If the tablet's IP changes, update ENERGY_FROM and
  rebuild phone + iPad.

## Toolchain & commands

- Flutter at `~/FlutterDev/flutter` (not on PATH — use the full path).
- Android SDK at `~/Library/Android/sdk`.

```sh
~/FlutterDev/flutter/bin/flutter analyze
~/FlutterDev/flutter/bin/flutter test
~/FlutterDev/flutter/bin/flutter build apk --release --split-per-abi --dart-define-from-file=lights.json
adb -s ce0617165451ea26057e install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
adb -s ce0617165451ea26057e push build/app/outputs/flutter-apk/app-arm64-v8a-release.apk /sdcard/Download/night-clock.apk
```

Over Wi-Fi: Android 9 has no wireless pairing, so with the phone on USB
run `adb -s <serial> tcpip 5555`, then `adb connect <phone-ip>:5555`
(IP from `adb shell ip -f inet addr show wlan0`) and use `-s
<phone-ip>:5555` in place of the serial. It lasts until the phone
reboots; after that it needs the cable once more.

After every install, also refresh the `/sdcard/Download/night-clock.apk`
copy (the user keeps it for reinstalling without the Mac).

Always build with `--dart-define-from-file=lights.json` — without it the
app builds fine but the lights panel silently disappears.

## Architecture (lib/main.dart, plus lib/lights.dart)

- Layout: one `LayoutBuilder` branch on `w > h`. The time is `HH:MM` on
  one line either way, always 24-hour with no seconds (the user removed
  the 12h/AM-PM and seconds options and their gestures); then the
  hairline and the date, with the weather card beside the lot. `digitSize` (`min(w * 0.55,
  h * 1.15)`) deliberately overshoots and the outer `FittedBox` scales the
  column down to fit — `BoxFit.scaleDown` never scales *up*, so an
  undershoot leaves the digits small with no way back. The time is `HH:MM` in Chakra Petch Bold, one
  glyph per fixed slot (`_digitSlot` 0.652 em — the widest figure, the
  "0" — and `_colonSlot` 0.232, measured from Flutter's own render; the
  font's figures are proportional, a "1" is 0.382), so `timeWidth` is
  `fontSize * (4 * 0.652 + 0.232)` and the clock doesn't shift as the
  minutes change. `digitSize` is the face's layout unit: the time's ink
  stands `0.79 * digitSize` tall (as Bungee's did), so `fontSize` is
  `digitSize * 0.79 / _capHeight` (0.703, flat — no overshoot), and a
  `Baseline` inside an OverflowBox pins each glyph's baseline to the foot
  of a box that height — the line box has room above and below the
  figures, and without this (the first Inter draft, 28 Oct 2026) the
  digits came out a third smaller with the hairline floating under them. That box needs `width: timeWidth` too: inside the
  FittedBox the width is unbounded, an OverflowBox takes it all, and the
  release build silently drew no clock, date or weather at all (Oct 2026). The hairline is capped to
  `faceWidth` (`timeWidth * 0.61`), and so is the date.
- Face size is set by the *box*, not by `digitSize` — the `FittedBox`
  refills whatever room it's handed, so scaling `digitSize` does nothing
  at all. The dial is the `_faceScale` (0.8) `FractionallySizedBox` around
  it — the user found a full-bleed face too big. Standing it's 0.82 wide ×
  1.0 tall: full width ran the last digit into a dark patch at the top
  right of this phone's OLED (the user can't see that corner), so keep
  the top-right clear. On its side it's still 0.8 × 0.8.
- Clock font: **Chakra Petch Bold** (`_clockFamily`), in one colour that
  follows the sky — `_clockColor(now, night:, raining:)`: Morning amber,
  Day yellow, Evening coral, Rain steel blue, Dark (19–23) moonlit
  lavender, DarkRain deep blue, Night (23–06, red mode) slate. The date
  (0.2 × digitSize) and the temperature are the same font and weight, in
  the same colour. History: Nabla, then Bungee Tint (24–28 Oct 2026, a
  two-colour COLRv0 font with one re-paletted TTF per sky — those colours
  are the fills used now), then Inter Bold for a day (28 Oct, done in
  Codex: "updated the typography") — the user said it "looks bad and does
  not look like a dashboard font" and picked Chakra Petch from a sheet of
  24 dashboard typefaces rendered on the face (Orbitron, Oxanium and
  Michroma were the runners-up; render such a sheet again rather than
  guess). The Bungee files are gone from fonts/ and pubspec (git history
  has them). The Inter change also lightened the dashboard: every
  w600/w700 label is w500 and the w300 readouts (AC setpoint, kelvin) are
  w400 — keep new text to 400/500, 700 only for the clock face.
- Everything else is **Inter** (bundled 300–700), set app-wide as the
  theme font. The date is in the clock's colour (`dateStyle`) — in red Inter it looked out of place (the user
  said so).
- Gestures: vertical swipe = dim, and that's all — long-press 12/24h and
  double-tap seconds were removed at the user's request. The dim level
  persists via SharedPreferences. The 8-second hint says "swipe up / down
  to dim".
- Two-stage dimmer: `_dim` above `_panelFloor` (0.4) drives real
  window-level brightness (screen_brightness plugin, no permissions,
  system setting untouched, reset on pause/dispose, re-asserted on resume
  and post-first-frame); below it the backlight is at hardware floor and
  `_pixelOpacity` fades pixels down to 0.12.
- Timers still stop when the app is not visible
  (`didChangeAppLifecycleState`) and drift is still an instant jump, but
  battery cost is no longer a reason to reject a feature — the user said the
  phone is always on the wireless charger now.
- Burn-in protection: the clock and panel wander each minute — ±8×±12 px
  in portrait, ±12×±8 in landscape — gliding there over 20 s
  (TweenAnimationBuilder) instead of jumping. It was ±20×±40 jumps on a
  static black screen; the user found that too much once the sky started
  moving, and the moving sky covers most of the screen anyway.
  `_drift` holds a unit offset in [-1, 1]² and `build` scales it, so the
  range follows a rotation without the timer knowing the size. The face is
  inset by `drift + 4` on each edge to match, so drift never pushes
  content offscreen.

## Lights (lib/lights.dart, `LightsPanel` in main.dart)

- Local-network only, no cloud. Tapo bulbs over KLAP v2 (HTTP: handshake1/2,
  AES-CBC, signed seq); Mi/Mijia bulbs over miIO (UDP 54321, md5(token)
  key). Mi tries MIoT `set_properties` (siid 2: piid 1 on, piid 2
  brightness) and falls back to legacy `set_power`/`set_bright`.
- The user's two bulbs: the Tapo is "Warm Light", the Mi is "White
  Light"; both dimmable. Each light is a *square* tile, two side by side.
  Restyled 24 Oct 2026 from a mock-up the user sent: the top is one big
  power button (the whole button toggles) holding a bulb icon in a rounded
  square, a round power badge top-right, then the name and a state line
  ("Warm Glow · 50%", "Off · Icy White", Offline / Connecting…). On, the
  button is filled with the light's colour (gradient towards orange) with
  dark ink; off, faint glass. This replaced the earlier icon-only button
  that filled left-to-right with the brightness — the user had asked to
  remove the name and text then, and asked for them back with this look.
  The 1 / 25 / 50 / 100% presets sit under it as one segmented pill. The *nearest*
  preset lights up (`_presets`), since a level set in the bulb's own app
  rarely lands exactly on one. (A slider came
  and went — the user replaced it with the presets.) Which lights get
  dimming is `DIMMABLE_LIGHTS` in lights.json, not the brand.
- **Lightbox tiles (26 Oct 2026)** replaced that power-button look: the
  user picked the Rive "Lightbox" (Gary Simon, CC BY 4.0 — credited in both
  READMEs; keep the credit). Each light tile (`_tile` / `NCLightTile`,
  1.32× as tall as wide) is a shadow box (`_LightBoxPainter`, dark walls in
  perspective, the light's colour pooling on the back wall with the level)
  holding a wall switch (`_WallSwitch`, rocker up + lit when on) and the
  bulb photo (`assets/images/bulb_lit|unlit.png`, extracted from the .riv;
  build.sh copies them to the iPad). Tapping the box — the user asked for
  the on/off to be the switch inside it — toggles. Name + state under the
  box, then the presets. The White Light is a Yeelight Color Bulb
  (`yeelink.light.color3`, legacy miIO): `get_prop ct`, `set_ct_abx`
  1700–6500 K (accepted even while off); `hasKelvin` turns on once a read
  reports ct. Its glow follows the kelvin (`_kelvinColor`: amber at the
  warm end, icy sky at the cool end). Press and hold its box →
  `_KelvinSheet` / `NCKelvinSheet`: a glass card over a dimmed screen with
  the kelvin, a thick candle → daylight slider (sends every 0.4 s while
  dragging and on release) and big presets. (A thin strip across the top
  of the box came first — the user found it ugly.) The state line under a
  light is just "On · 50%" / "Off" — the user called "Warm Glow" /
  "Daylight" useless text. White temperature only, not RGB (user's choice).
  On the iPad the controller's press-and-hold dimmer skips that box
  (`isDialAt`).
- Dashboard styling: see Look below. Header (same mock-up): the home icon
  in a rounded square, ROOM DASHBOARD (renamed from LIGHTS) with "Master
  Bedroom" under it (the user named the room), and two scene pills — GN
  deep navy with a lavender moon, GM a glowing amber gradient — that replaced ALL OFF
  (`_runScene`): **GN** — White Light off, Warm Light on at 1%, Bedroom AC
  on at 24°; **GM** — Bedroom AC off, Warm Light 100%, White Light on.
  Lights are found by "white"/"warm" in their names, the AC by name
  "Bedroom". Steps run in parallel; afterwards `_acNudge` makes the AC
  tiles re-read their units at once.
  Panel (header, light squares, then the AC tiles) sits under the clock in
  portrait and to its right in landscape, laid out at the portrait width
  (`26 * unit`) either way. One page, no swiping — but the panel scrolls
  vertically once it outgrows its room (the user said scrolling is fine
  when they added a second AC), though the user wanted the old set
  (2 lights, 2 ACs, TV) to fit unscrolled — with the bedroom's three
  switch tiles the TV card now needs a scroll (Oct 2026). Standing, its max height leaves
  the clock `0.4 * width`; today everything fits with room to spare.
  (The weather shows just icon + temperature — the user had the low – high
  range removed, on both apps.)
  A status line closes the panel (`_statusLine`, from a second mock-up):
  green Wi-Fi "Connected · Home Wi-Fi" (red "No devices answering" if no
  light or AC answers — the SSID needs location permission on Android, so
  it isn't read), and "All systems nominal" with a shield, or "<name>
  offline" / "N devices offline". AcPanel reports offline via `onOffline`. Polls state every 15 s while visible.
- Config is `lights.json` (gitignored; template in lights.example.json),
  passed as dart-defines. The repo is public — never commit IPs or keys.
  `TAPO_HASH` is sha256(sha1(email)+sha1(password)) from
  `tool/tapo_hash.py`, so the APK never holds the Tapo password. Mi tokens
  come from Xiaomi-cloud-tokens-extractor.
- lights.dart has no Flutter imports so it runs under plain `dart` on the
  Mac (`dart run --packages=.dart_tool/package_config.json script.dart`)
  — test protocol changes against the real bulbs or a python-kasa fake.
- The Tapo bulb's HTTP server needs a fixed `Content-Length` (dart:io
  chunks by default) and matches header names case-sensitively — dart:io's
  lowercase `content-length` gets HTTP 400. Headers are set with
  `preserveHeaderCase: true`; keep it. Verified against the real bulb.
- If the Tapo bulb answers `handshake1` with **HTTP 403** (even to a bare
  request), it's refusing local apps: Tapo app → Me → Third-Party
  Services → **Third-Party Compatibility** must be on. A firmware update
  turned it off once (Oct 2026); switching it on fixed it at once.

## Rooms (Oct 2026: from bedside dashboard to whole-home dashboard)

- `ROOMS` in lights.json splits the devices into rooms: `"Name (Subtitle)=
  device,device; Other Room="`, devices by their config names. The user's
  house: **Haam's Room** (Haam's AC — the third Gree unit — Haam's TV, the
  TCL Android TV, and a Tapo bulb still to add), **M&M's Room** (Master
  Bedroom: Warm/White Light, the Bedroom AC, the Hisense "TV"),
  **Sitting Room** (AC 2, Beyond TV — AC 2 was in M&M's Room by mistake
  until 26 Oct 2026), **Kitchen** (nothing yet). Without ROOMS
  it's one room and no home page, as before.
- `HomePanel` (home page): under the header, **the house** (`_HouseView`,
  27 Oct 2026 — the user sent an interactive three.js "machine" with
  stations on a plate and callouts, and asked for "something like this";
  WebGL in a WebView would heat the phone, so it's the user's own 3D
  render of the apartment, `assets/images/blueprint.png`, drawn as one
  texture): each room gets a label hung from a stem at its floor ("01
  Haam's Room", then "Here · 1 light on · cooling", or its device count
  when quiet), a glow pooling in the room from the house poll (amber by
  the brightest light's level, a cyan halo when an AC cools, violet on a
  TV screen that's on), and the plan is dimmed after dark and red-dimmed
  in night mode. Tap a room's floor or its label → that room; a sideways
  drag turns the plan in perspective (`_matrix`, ±17°) and it springs
  back (up/down still scrolls). `_plots` holds each room's floor polygon,
  glow centre, stem foot and TV positions as fractions of the image,
  matched to rooms by words in their names ("haam", "m&m"/"master",
  "sitting", "kitchen"; a spare bedroom by "bed") — a room with no plot,
  or every room when the PNG is missing, gets the old 2×2 card
  (`_cards`). The PNG is gitignored (it's the user's home); a fresh clone
  shows the cards. The render was swapped for a second version (1448×1086,
  ceiling fans and ACs drawn in) the same day — the plots are tuned to
  *that* file, so a new render means re-plotting both apps (check with a
  golden). iPad: the same in Panel.m (`NCHouseView`, `kPlots`, `NCRoomLabel`,
  `NCHousePlan`; the tilt is a `CATransform3D` on the plan under a
  perspective `sublayerTransform`, sprung back with `CASpringAnimation`;
  dimming multiplies the render once per mode — `tintedRender`; build.sh
  copies the PNG when present), `NCEnergyTracker.roomStates` per room,
  `NCHomeView.dim` set from the clock. Then a tally of the whole house
  (`_HomeStats` / `NCHomeStats`) — three tiles: lights on, ACs cooling
  (on in cool/dry/auto), screens on (TVs + boxes) — from the house poll
  (`EnergyTracker`, which also keeps `roomStates` per room for the house);
  no answer counts as off. The header's house tile goes back home. Each device opens on `START_ROOM` (phone: in
  lights.json, M&M's Room; iPad: build.sh sets M&M's Room too — Haam's iPad sits there) and returns
  there after 2 min untouched (`_idleReturn`). The home page ends in the same status line (`_StatusBar` /
  `NCStatusLine`), Wi-Fi read from the device itself every 30 s ("No
  Wi-Fi" in red when off), "All systems nominal" on the right. Only the room on screen
  polls. GN/GM appear only in a room holding their devices (`_hasScenes`).
- **Energy card (27 Oct 2026, home page of both apps)**: an *estimate*
  — nothing is metered. `lib/energy.dart` / `ipad/src/Energy.m`:
  `EnergyTracker` / `NCEnergyTracker` polls every device every 15 s
  whatever's on screen (the home page's three counts read it too — the
  house is polled once). Draw: an AC is ~1.1 kW per 12,000 BTU (`AC_BTU`:
  Bedroom and Haam's 12k, AC 2 in the Sitting Room 24k) × 45–100% by how
  far the room is from the setpoint, fan mode 45 W; a bulb 9 W × level;
  a TV 100 W, a box 12 W; plus `ENERGY_BASELINE_W` (400) for everything
  unseen. The fridge and water heater are named *inside* that 400 W
  (10 Nov 2026, the user gave the models): a Haier HRB-2763CKG-E (256 L,
  3 star, 234 kWh a year → `fridgeWatts` 32 W for Malé's heat) and a Midea
  D15-20VA (15 L, 2 kW, left on all day ≈ 2.5 kWh a day →
  `waterHeaterWatts` 104 W); "Other" is the remaining 264 W, so the total —
  and the bill projection tuned with it — is unchanged. `Draw.appliances`,
  shown as "Fridge & heater" in the home card's split (iPad:
  `applianceWatts`). **One count, the phone's** (10 Nov 2026 — the user saw the
  phone and iPad show different bills: each kept its own meter from its own
  start date, through its own downtime): the phone serves its meter JSON
  read-only on the home Wi-Fi (`EnergyTracker._serve`, port
  `energySyncPort` 8787, GET /energy — kWh totals only), and the iPad takes
  it 20 s after launch and every 24 h (`-[NCEnergyTracker syncFromPhone]`,
  `ENERGY_FROM="<phone ip>:8787"` in lights.json), adopting the period's
  and today's kWh when both are in the same billing period, then counting
  on from there. No answer → it keeps its own. Verified: both showed
  ≈ MVR 2,397. If the phone's IP changes, update ENERGY_FROM. kWh add up per day and per billing period (from `BILL_DAY`, 14 —
  the new apartment's bills come mid-month),
  saved in prefs ('energy'); a gap counts the last draw for 2 h, then the
  baseline. The first run fills the period's untracked start at last
  year's pace. Projection blends the tracked pace with last year's over
  the first week. `billMvr` is STELCO's domestic tariff (100-unit bands
  stretched by days/30: 1.25, 1.50×3, 2.66, 3.20, then 3.83; −0.12/kWh
  fuel discount; +150 WAMCO) — matches all 10 regular bills to ≤ 6 laari.
  `BILLS` ("2026-07-15=410/12, …") holds the user's bills, in gitignored
  lights.json. They're the **new apartment's** (from July 2026; the first
  covers only 12 days) — from `stelco_new_apartment_energy_values.md`.
  `stelco_energy_consumption_values.md` is the *old* apartment's (another
  account): the user gave it by mistake first; don't use it. Both files
  (account numbers, meter readings) are gitignored (`/stelco*`) — never
  commit them. With no bill from a year earlier, the pace is all bills'
  average. Card: kW now, Today / This bill kWh / Projected MVR, a line
  graph of **kWh a day** per bill (bills run 12–33 days, so per-bill kWh
  would dip falsely; smooth 2 px line + soft fill, a round ~3-line scale,
  bill months along the foot, broken across gaps > 45 days; the
  projection a glowing hollow point "now", dashed on from the last bill;
  touch/drag for "14 Oct bill · 34.8 kWh/day · 1,045 kWh · MVR 2,890" —
  the user asked for a line graph), and the draw split ACs / Lights /
  Screens / Other. **On the clock face too (3 Nov 2026, the user asked)**:
  the phone shows the draw now and "≈ MVR" (the projected bill) in two
  small Inter lines beside the temperature (standing) or under it (on its
  side), but not on the home page (its energy card is there; the user
  didn't want it twice) — `_weatherCard` reads `EnergyTracker.draw` / `projectedMvr`, and
  the clock state listens to the tracker; the iPad draws, under the
  weather (`NCFaceView.energy` / `roomNames` / `room`, `energyRows` in
  FaceView.m), the **room on screen's** watts (`roomWatts` on both
  trackers — the room's own devices; nothing on the home page, which has
  its own energy card — the user asked),
  "This bill ≈ MVR …", and the home card's bill graph — the user asked
  for one room, not all, and the graph "just like on the home screen"
  (the card's graph was lifted into `NCDrawEnergyGraph` / `NCEnergyPoints`
  / `NCEnergyXs` in Panel.m, shared by both; no touch on the face's copy),
  all in the same frosted card as the home page's (`NCFaceEnergyCard`: a
  dark blur view under an "ink" view drawing `NCDrawCard` + rows + graph,
  since a view's own drawing sits under its subviews; frost fades out in
  standby). The face fits in the room left above that card.
- Locked rooms: `ROOM_PINS` in lights.json (`"Room=1234"`; the
  code stays out of the public repos). Opening one from the home page shows
  a passcode pad in the panel's place (`PinPad` / `NCPinView`): dots and a
  keypad, red flash on a wrong code, house icon to cancel. A device's own
  room never asks; the 2-min idle walk back closes the pad.
- The home page has its own background clip, `homescreen.mp4` (a forest),
  at any hour and in any weather — dimmed after dark; on the iPad a still
  after dark, like the others.
- TV card: a Hisense on its own gets the wide button; an Android TV on its
  own (Haam's TCL) gets the wide button plus volume over ADB
  (`KEYCODE_VOLUME_*`). On sends `KEYCODE_WAKEUP` (a TCL keeps ADB up in
  standby) and, with a MAC — learned from the TV once it has answered,
  see the Beyond TV box — Wake-on-LAN too; only with neither does it say
  "Use the remote to turn on".
- iPad: the same in Panel.m (`NCRoom`, `NCConfiguredRooms`, `NCHomeView`,
  `NCPanelView initWithRoom:`) and ClockViewController (`showRoom:`,
  `NCTouchView` for the idle timer).

## Sonoff switches (placeholders, Oct 2026)

- The user plans Sonoff wall switches: Sitting Room — Fan 1, Fan 2,
  Ceiling 1–4, Wall 1, Wall 2; Kitchen — Kitchen Fan, Cabinet Lights,
  Ceiling Light, Hanging Light; M&M's Room and Haam's Room — a fan and
  Ceiling 1, Ceiling 2 each (config names "M&M's Fan", "Haam's Ceiling 1"
  …: names are unique house-wide, and a tile drops its room's first word,
  so it reads "Ceiling 1"). Not installed yet, so they're buttons
  only: `SONOFF_SWITCHES` in lights.json (names, each may get `=IP`
  later), placed by ROOMS like any device. `SonoffSwitch` (lights.dart) /
  `NCSonoffSwitch` (Devices.m) has `isSetUp` NO and stub `isOn`/`setPower`
  — write the protocol there (eWeLink LAN mode, or DIY mode's HTTP API on
  port 8081) and flip `isSetUp`.
- UI (`_switchTile` / `NCSwitchTile`): small tiles three to a row, right
  under the light squares; a room with up to three shares one row (fan
  first), a bigger set gives fans their own row first (mint `_fanGreen`), lights after (amber), each
  greyed with "Not set up". Icons are **Hugeicons** (the user asked;
  `hugeicons` package, stroke rounded), picked by name: Fan01, LampCeiling,
  Lamp02 (hanging), LampWallDown (wall), Cabinet01, Bulb. The iPad's
  copies are drawn from the same SVG paths in glyphs_test.dart (via
  flutter_svg, a dev dependency for that). Fans count in a room's summary
  ("6 lights · 2 fans"); not yet in the home tally.

## Air conditioner (lib/gree.dart, `AcPanel` in main.dart)

- A Gree unit (Gree+ app) over its LAN protocol: JSON on UDP 7000. Scan for
  the MAC, bind with the shared key to get the unit's own key, then
  status/cmd with that. Old firmware is AES-ECB (`a3K8Bx%2r8Y7#xDh`), new
  is AES-GCM (`{yxAHAY_Lm6pbC/<` — ends in `<`, not `v`; nonce + AAD
  "qualcomm-test"). Bind tries ECB, then GCM. Every pack carries `mac`.
  Replies are GCM-decrypted as CTR without checking the tag, like
  greeclimate. TemSen has a +40 offset. The user's units don't beep
  for Wi-Fi commands: `Buzzer_ON_OFF` 0 and 1 were both tried with real
  setpoint changes (Oct 2026) and stayed silent, and status keeps reporting
  1 whatever is sent — so commands don't carry it. Don't retry. Config is just `GREE_AC=Name=IP`
  — the key comes from the unit at runtime, nothing secret is stored.
- Verified against the user's real unit (Oct 2026): it reports firmware
  V3.4.M but answers the bind only in **GCM** (the ECB bind times out, then
  GCM succeeds — that's why the first call, scan + bind, takes ~4 s); scan
  replies are ECB. The house has three Gree units; the dashboard shows two,
  "Bedroom" then "AC 2", one card each (`GREE_AC` is comma-separated,
  `LightsPanel.acs`). Gree+ shows only the MAC, not the IP — find IPs by
  broadcasting `{"t":"scan"}` to UDP 7000 on the subnet and decrypting the
  replies with the generic ECB key.
- A room with a single AC (M&M's Room since AC 2 moved) shows it as one
  wide card (`AcPanel(wide:)` / `NCAcTile.wide`, 10.5 units tall): name,
  mode and "Room 25°" left, dial centre, power top-right with − / + under
  it — the user asked for the lone AC to fill the row.
- UI: one tile per AC, two side by side under the light squares, same
  width as a light tile but 1.3× as tall so the dial has room (it was a
  wide card per AC, then the user wanted both visible at once). Name and
  mode top-left, the lights' power circle top-right (in the AC's yellow
  accent), dial with the setpoint in the middle, − / room temp / + along
  the foot. The user chose power + setpoint
  only — no mode/fan/swing controls. The dial listens to horizontal *and*
  vertical drags so the dimmer swipe doesn't steal it; setpoint changes
  are debounced 0.7 s.

## TV (lib/tv.dart, `_tvCard` in main.dart)

- The user's Hisense TV runs VIDAA. Its remote (the RemoteNOW app's) is an
  MQTT broker on the TV, port 36669, TLS with Hisense's self-signed
  "RemoteCA" cert, login `hisenseservice` / `multimqttservice` (no client
  cert on this firmware). tv.dart hand-rolls the few MQTT 3.1.1 packets it
  needs (CONNECT, PUBLISH QoS 0, DISCONNECT) — no package.
- Paired once (Oct 2026) with client id `nightclock` (`tvClientId`): the TV
  showed a 4-digit code, sent as `{"authNum":"…"}` to
  `/remoteapp/tv/ui_service/nightclock/actions/authenticationcode`.
  Pairing is per client id — change it and the TV asks for a new code.
- Keys go to `/remoteapp/tv/remote_service/nightclock/actions/sendkey`
  (payload `KEY_POWER`, `KEY_VOLUMEUP`, …). NOT the `…/nightclock$normal/…`
  form some guides give — this firmware ignores that one silently.
- State: the broker only listens while the TV is on, so a TCP connect to
  36669 *is* the on/off reading (it closes ~6 s after KEY_POWER). On is
  Wake-on-LAN to the TV's MAC (its Wake on LAN / Wireless settings are
  enabled); it comes up in ~4–6 s. The panel ignores polls for 20 s after
  a tap (`_tvSettle`) so the slow broker doesn't flip the button back.
- Config `HISENSE_TV=Name=IP/MAC`. Off → on → off verified on the real TV.
- UI: a wide card under the AC tiles — a big power button (TV + power
  icons, `_tvBlue` when on) and volume − / + squares, live only when on.
  Between them an **OK** square (9 Nov 2026) to pause / play — on this
  Hisense card only (`okRect` on the iPad); the user said not on the other
  TVs' cards. The TV plays from **HDMI 1**, where a DV8535 box (the
  streamit test box — so the user *does* want it driven, for this) sits,
  and the TV's own `KEY_OK` never reaches an HDMI input: so OK sends
  `KEYCODE_MEDIA_PLAY_PAUSE` to that box over ADB (`MEDIA_BOX="TV=<ip>"`
  in lights.json, by the TV's name; `configuredMediaBoxes` /
  `NCConfiguredMediaBoxes`), falling back to `KEY_OK` without one.
  Verified from the Mac: the box's media session went playing → paused.
  The phone's and iPad's own ADB keys each need one "Allow debugging?" on
  the box.
  It was briefly a chip in the header; the user wanted it below, with
  volume, and the panel scrolling.

## Beyond TV box (lib/adb.dart, `AndroidTvBox` in lib/tv.dart)

- The user's Medianet "Beyond TV" is an Android TV box on the living-room
  TCL (IP in lights.json's BEYOND_TV; its Cast name says "Bedroom TV" —
  ignore that). NOT the other Android TV box on the network ("Living
  Room TV", runs the user's own streamit app) — it was mistaken for the
  Beyond box once and given a debugging approval; leave it alone, except
  play / pause: it's the DV8535 on the M&M's Room Hisense's HDMI 1, and
  that TV card's OK button drives it (see TV).
- Controlled over network ADB (port 5555): lib/adb.dart is a minimal
  hand-written ADB client (CNXN/AUTH/OPEN/WRTE, RSA PKCS#1 signing with
  BigInt, adbd's public-key format — byte-identical to adb's own). The
  phone makes its own key once (`_loadAdbKey`, SharedPreferences
  'adbKey'); the box shows "Allow USB debugging?" the first time and the
  user accepts on the TV. State: `dumpsys power` mWakefulness; off:
  `input keyevent KEYCODE_SLEEP` (works). Asleep, the box drops off the
  network (port 5555 closes), so unreachable reads as Off and it can't be
  woken over ADB. On is Wake-on-LAN to its MAC — **learned from the box
  itself** (3 Nov 2026, the user asked for TVs to switch on from the
  dashboard): the first time a box answers over ADB, `_learnMac` reads the
  MAC of the interface carrying its IP (`ip -o -4 addr show` → wlan0/eth0
  → `/sys/class/net/<if>/address`) and the app keeps it (prefs
  `mac:<host>`; the iPad in NSUserDefaults); `BEYOND_TV=Name=IP/MAC` still
  overrides. On then sends the magic packet *and* `KEYCODE_WAKEUP`
  (harmless whichever applies), records `wokeAt`, and the card holds "On"
  for `_bootTime` (45 s) before polling again — if it's still off then,
  "Didn't wake — use the remote" flashes. Whether the Beyond box and
  Haam's TCL actually wake on LAN is untested (they need their network
  standby / Wake-on-LAN setting on); without a MAC tapping On still says
  "Use the remote to turn on". One command at a time
  per box so a waiting approval prompt isn't stacked.
- Config `BEYOND_TV=Name=IP`. UI (the user's layout): in the TV card, the
  box's big power button first (`_boxBlue`), then the Hisense TV's small
  square power button, then the volume pill (volume goes to the Hisense).
- Don't press keys on these boxes from the Mac without saying so — the
  user noticed and asked what was going on.

## Luxury look (`luxury` branch, 10 Nov 2026)

The user sent a photo of an e-ink tablet home screen, liked its layout in
OLED black, then asked for it "very luxury and premium" and approved a
mock-up (Design canvas https://claude.ai/artifact/W5u1RAUbA4yhLcRonk25Sz,
"Luxury · Phone" / "Luxury · iPad"). Built on the `luxury` branch of both
repos; `main` keeps the glass look below. On this branch it overrides
"Look" where they differ:

- Palette (lib/luxury.dart, a `part` of main.dart): pure black, ivory
  `_ivory` #EDE6DA, muted `_muted` #8E877C, one accent `_gold` #C8A97E
  (`_goldFor(night)` → night red). No glass, glow or drawn sky (the
  `_Backdrop` / `_Sky` / lightbox / dial code was deleted here).
  `_LuxCard`: near-black fill and a 1 px "brushed metal" gradient edge,
  gold-tinted when `lit`, red on `alert`. Labels are `_caps` (Inter,
  small, letter-spaced capitals).
- Face: room name top-left, date caps, the time in **Jost ExtraLight**
  (fonts/Jost-*.ttf, OFL) — ivory, slate in night mode — the holiday line
  in red on the hairline, then Meteocons + temperature (Jost Light) +
  draw · ≈ MVR. Then `_LuxPicture`: the clip (sunny / night / rainy; the
  forest on the home page) in a strip that fades into the black — only
  the picture follows the weather, the screen never goes light (the user
  asked). After dark it's a **greyscale still** (`assets/video/<clip>.jpg`,
  a frame made with ffmpeg; gitignored like the clips) — the user asked.
  Gone in standby. **The picture runs behind the face** (the user asked):
  faint behind the date and time, full under the weather, dim at its foot
  where the bill sits *inside* it ("ENERGY  1.0 KW · ≈ MVR … THIS BILL" —
  moved there from beside the temperature); `_LuxPicture(stops, alphas)`.
  The iPad does the same over its whole clock column
  (`-[NCSkyView setFadeLocations:alphas:]`, `fadeRight` for the column's
  edge), with its bill graph inside the foot.
- Priority (the user): lights most, then AC, then TV. Panel: LIGHTS with
  NIGHT / MORNING (GN / GM) as text, big light tiles two to a row (tap =
  on/off *and* picks it for the dimmer; press-and-hold the Yeelight for
  the kelvin sheet), the dimmer row (`_dimmerRow`: the light's name in
  gold — tap to move to the next dimmable light — and 1 · 25 · 50 · 100,
  the nearest underlined in gold; a level turns it on), Sonoff tiles three
  to a row, each AC as one row (`AcPanel`: "AIR CON" — the user's label —
  name, state, − setpoint + power; the round dial is gone), the TV as a
  slim strip (− , +, then the gold play/pause ring = the OK/MEDIA_BOX
  button right beside power — moved out of the middle, where the user found
  it hard to hit). No status line.
- Rooms are text tabs along the foot (`_roomTabs`, gold dot under the
  active one; HOME first); they replaced the header's house button.
  Locked rooms still go through the PinPad. The home page keeps its house
  view and cards, flattened (`_Look(standby: true)`) on black.
- Sizes are the mock-up's px × `s` (short side / 411).
- Phone, 14 Nov 2026 (the user, half awake, couldn't hit them): the gap
  under the weather shrank (34·s) so the picture sits behind the clock and
  the cards rise; the AC row is 96·s tall (− / + / power 58·s targets,
  setpoint 40·s), the TV strip 62·s (54·s targets, 48·s play ring).

## Look (Oct 2026 redesign)

- Times of day (the user proposed night 20–06 / morning 06–12 /
  afternoon 12–15 / evening 15–20, then chose to keep these): stars from
  19:00 (`_isDark`), red night mode + slate clock 23:00–06:00
  (`_isNight`), morning sun 06–11, sunset glow 17–19, blue sky between.
- Background `_Backdrop`, by time and weather: after dark near-black with
  twinkling stars, two-thirds of them in the top third around the clock
  (the user asked for stars there); morning a sunrise wash with
  `_SunPainter` up-left of the clock; day deep blue with a smaller sun;
  evening violet into a sunset glow; raining (day)
  slate with falling rain; raining at night, faint rain and no stars.
  The sun and anything bright stay off the top-right (dead OLED patch).
  The moving layer is `_Sky`/`_SkyPainter`: one painter driven by a
  ticker throttled to ~30 fps (paused by Flutter when the app is hidden),
  repainting in its own RepaintBoundary without rebuilds. Per scene: night
  — panning twinkling stars, a shooting star every 23 s, drifting nebula
  glows; rain — rolling clouds, three depths of rain, splashes, a lightning
  flash every 41 s (faint at night); morning/day — sun with breathing haze
  and slowly turning short rays, drifting clouds, rising motes; evening —
  pink clouds and motes. (Green parallax mountains along the foot were
  tried and removed — the user said the green looked bad; don't re-add.)
  Clouds are puff clusters drawn in a saveLayer each, kept
  in the top third — big ones over the cards washed the buttons out. The
  user asked for "live wallpaper" skies made in code (not video). Still costs GPU (the glass cards re-blur each frame) —
  measure heat on the phone before adding more.
- **Background videos** (`_VideoSky`, video_player): the user's own clips
  play behind everything — sunny by day (mornings too; the user dropped
  the morning clip, Oct 2026), night (after
  dark), rainy (whenever it rains — after dark too, under a very dark
  wash; the user wants a video at all times, not the drawn rain). Originals sit in the repo root, shrunk by
  ffmpeg to `assets/video/<name>.mp4` (1280×720, 15 fps, H.264 baseline,
  CRF 26, no audio). All gitignored (`/*.mp4`, `/*.mov`,
  `/assets/video/*.mp4`) — likely stock footage, public repo; a fresh
  clone falls back to the drawn sky. Muted, looping, mixWithOthers (never
  pauses music), paused when the app is hidden, under a dark wash
  (heavier in night mode). To change a clip: drop it in the root, re-run
  the same ffmpeg line into assets/video.
- **Power, measured on USB (Oct 2026)**: drawn sky animating at 20 fps
  cost ~200–400 mA — the battery stalled on slow wireless charging. Now the
  drawn sky updates every 2 s (`SKY_FRAME_MS`, ≈ frozen), the burn-in
  drift is a plain jump again (a 20 s glide cost frames), and a video
  costs ~30–130 mA. Measure with `current_now` on USB, interleaving a
  baseline (`FREEZE_SKY`, `NO_VIDEO` dart-defines) — charge current tapers
  as the level rises, so back-to-back numbers drift.
- Cards are frosted glass (`_GlowCard`: BackdropFilter blur 22, a wash of
  the device's hue, `_EdgePainter` gradient border, glow when on).
- Each device keeps its colour on or off: Warm Light amber, White Light
  icy white, TV violet, AC by mode (cool cyan, heat orange, fan green, dry
  blue, auto teal). The AC dial runs cyan → mint → yellow → orange
  (`_dialStops`; straight cyan→orange went grey in the middle). A light's
  power button fills left-to-right with its brightness; presets are one
  segmented pill with a sliding highlight. The TV card names the input
  (`HisenseTv.source()`, "HDMI 1").
- Night mode (23:00–06:00): `_hue()` pulls every device colour 80% to
  `_nightRed`.
- **Standby (3 Nov 2026)**: untouched for 15 s (`_standbyAfter`; 5 min at first, the user cut it to 15 s, counted
  from the last pointer-down, app start or resume; `_touched`), the whole
  dashboard goes true black — the user's "AMOLED style black" to save the
  battery: `_Backdrop` crossfades (3 s) to a plain black box, which
  disposes the video and the sky ticker; `_GlowCard` reads `_Look`
  (an InheritedWidget around the screen) and drops its wash and glow,
  leaving the border on black; the weather icon keeps animating (only
  night mode stills it — the user asked, 6 Nov 2026). Everything stays — clock, date, weather, every button (the
  user wanted all the buttons, not a clock-only face) — and keeps working;
  the first touch brings the full look back and restarts the count. The
  room's 15 s poll carries on (the house poll does anyway). iPad: the
  same in ClockViewController (`kStandbyAfter`, `setStandby:`):
  `NCSkyView.standby` fades the sky to black over 1.5 s and pauses the
  clip's player, `NCPanelPage.standby` fades the frost (UIVisualEffectView
  blur) out and the tiles draw `drawCardStyle(…, flat)`, `NCFaceView`
  keeps the Lottie icon playing, and the backlight drops to `kStandbyBrightness`
  (0.2 on the luxury branch — raised from 0.12 so the date reads; the date is Inter Medium 15 pt there and turns ivory in standby, and the time goes bright red at night / gold by day in Jost Light while dimmed — the user asked) — an LCD doesn't care about black, so there it's the backlight
  and the idle GPU that save power. Outside standby the iPad's backlight
  is capped at `kMaxBrightness` 0.4 (the user asked for ~40% always; the
  press-and-hold still dims below it).
- Weather (lib/weather.dart): Open-Meteo, no key, every 15 min — the only
  internet call. `WEATHER_AT=lat,lon` in lights.json (Malé; the user is in
  the Maldives). Only rain vs not: WMO code ≥ 51 or precipitation > 0.1.
  Shown right of the clock (`_weatherCard`, layout from a wall-panel photo
  the user sent) with no card behind it — the user had the frosted tile
  removed. Its temperature is in the clock's colour too, like the time and date
  (the user asked for the whole top to match); the icon is **Meteocons**
  fill (Bas Milius, MIT; `assets/weather/*.svg` + LICENSE, via
  flutter_svg — the user picked it from a sheet over Material, Hugeicons
  and Meteocons line, 28 Oct 2026), chosen by `weatherIcon(code, isDay)`
  in weather.dart from Open-Meteo's WMO `weather_code` and `is_day`:
  clear, partly cloudy, overcast, fog, drizzle, rain, showers,
  thunderstorms, snow, day/night where they differ (the sky and clock
  colour still only know rain / not). **Animated** (28 Oct 2026): outside
  night mode the card plays Meteocons' Lottie file of the same icon
  (`assets/weather/<name>.json`, from the `@meteocons/lottie` npm package;
  the `lottie` package, 24 fps in its own RepaintBoundary); in night mode
  (23–06) it's the still SVG multiplied towards red — the user asked for
  the animation to stop once the red tint is on. Drawn ~1.3× the old
  Material size (the art fills ~70% of its box).
  iPad: glyphs_test.dart renders the SVGs to full-colour `wx_<name>.png`
  (the night still, red-tinted copy cached); by day FaceView keeps a
  `LOTAnimationView` subview over the icon's box — lottie-ios 2.5.3, the
  last Objective-C release (Apache 2.0), which build.sh fetches from
  GitHub once and builds into `build/liblottie.a` with the app's flags
  (it compiles clean for armv7/iOS 10; all 13 icons were tested on Haam).
  Before: Material sun (06–18) / moon / cloud with drops,
  the temp now, and today's low ~ high (Open-Meteo daily min/max). Standing, it's one small line (icon then temperature) under
  the date, so the clock gets the full width — beside it the (then Bungee)
  digits left the clock small and the user asked for it bigger (Oct
  2026). On its side the card goes under the clock. Its right edge keeps the clock's
  old margin, clear of the dead top-right patch.
- **Holidays (10 Nov 2026)**: a line under the date names the
  next Maldives public holiday within 15 days (`kHolidayDays`): "REPUBLIC
  DAY  ·  TOMORROW" / "TODAY" / "IN 5 DAYS", in the clock's font and
  red (0xFFFF4A3D, every mode and standby — the user asked), smaller than the date (`kHolidaySize` 0.11),
  nothing when none is near. `NCHolidays` (Common.m) reads Google's public
  calendar `en.mv#holiday@group.v.calendar.google.com` (basic.ics, no
  key; it follows the moon-sighted Islamic dates and marks later ones
  "(tentative)", stripped), at most every 12 h alongside the weather, and
  keeps the "yyyyMMdd=Name" list in NSUserDefaults for offline.
  **Phone (same day)**: at first the user said iPad only (the phone's face
  is crowded), then asked where it would fit — it sits *on the hairline*:
  the rule splits into two halves fading out either side of the text
  (`hairline()` in build, `holidayLine` / `fetchHolidays` in
  lib/holidays.dart, prefs 'holidays' / 'holidaysAt'), so the face gains
  no row. Without a holiday near it's the plain hairline. The iPad keeps
  its own row under the date.
- Preview other times with dart-defines `FORCE_NIGHT`, `FORCE_MORNING`,
  `FORCE_RAIN`, `FORCE_CLEAR` (ignores live rain) (=true). Always reinstall a plain build afterwards — the
  user once saw a forced-morning sun at night mid-test.
- The pre-redesign code and APK are in the session scratchpad only;
  git history (4cfabcc) has the last committed pre-redesign state.

## Fonts (fonts/)

ChakraPetch-Bold.ttf with OFL-ChakraPetch.txt — the clock face (time,
date, temperature). Inter Light/Regular/Medium/SemiBold/Bold with
OFL-Inter.txt — the dashboard, in Regular and Medium (Light, SemiBold
and Bold are bundled but unused since 28 Oct 2026). DSEG7, Nabla, Bungee
Tint and then Inter were removed from the clock as its font changed.

## Verifying visuals without the phone

Write a throwaway golden test, run
`flutter test --update-goldens test/<name>.dart`, Read the PNG, then
delete the test and `test/goldens/`. Notes: the test font (Ahem) renders
text as solid boxes (geometry is still checkable; load real TTFs via
FontLoader when glyphs matter).

Two traps that cost real time:

- Never await real file I/O inside `testWidgets` — the fake-async zone
  never pumps it and the test just hangs for the full 10-minute timeout.
  Read the TTF with `readAsBytesSync()` and hand `FontLoader` a
  `Future.value(...)`, or load it in `setUpAll`. Pass `--timeout 60s` so a
  mistake fails fast.
- Ahem is far wider than the real platform font, so never size a layout
  from an Ahem render — the golden shows the date binding the width when
  on-device it doesn't. Measure the clock digits (colour fonts do render for
  real) and cap the other rows to that.

## Measured battery reality (Aug 2026)

App CPU cost is ~0.4 mAh per night — software is at the floor; don't chase
further app-side savings. Panel at minimum brightness ≈ 106 mA on this
device. The battery is aged to ~55% health (~1,800 mAh effective), which
is why percentages look large. Real levers: battery replacement or the
charger. Samsung Maximum power saving mode cannot whitelist third-party
apps without root — don't retry that.

## Repo

Public: github.com/marcoazeem/night-clock. Push only when the user says
so (they ask explicitly, usually as "commit and push"). But **commit
before starting a new feature** — both this repo and `ipad/` — so a
feature that gets dropped can be undone cleanly (the user asked for this,
26 Oct 2026).

## iPad version (ipad/) — the old iPad "Haam"

The user also runs the dashboard on an iPad 4th gen ("Haam", iPad3,6,
iOS 10.3.4, 32-bit armv7, UDID in gitignored `ipad/.udid`).
Flutter and Swift can't target it, so `ipad/` is a hand-written
Objective-C/UIKit port: clock + weather + videos (FaceView, SkyView), the
lights / ACs / TV / Beyond box panel (Panel.m), and the protocols
(Devices.m: Tapo KLAP, Mi miIO, Gree; TV.m: Hisense MQTT-over-TLS via
Secure Transport, ADB with a keychain RSA key, Wake-on-LAN). Changes to
the Flutter app's look or behaviour don't carry over automatically — port
them by hand when the user wants both.
- `ipad/` is its own public git repo, github.com/marcoazeem/night-clock-ipad,
  nested here and gitignored by this one — commit iPad changes from inside
  `ipad/`. Same rule: no IPs or keys (the UDID lives in gitignored
  `ipad/.udid`).

- Build + install: `ipad/build.sh install` — over USB, or over Wi-Fi
  when unplugged (Wi-Fi sync is on; other tools take `-n` then, e.g.
  `idevicedebug -n --detach run …`, `idevicescreenshot -n`) (reads lights.json;
  `FORCE_NIGHT=1` etc. work as env vars). Output in `ipad/build/`
  (gitignored — it holds Config.h with the keys).
- `ipad/tool/glyphs_test.dart` renders the Material icons and Hugeicons
  (and the app icon's "24" in Chakra Petch Bold, `digits_24.png`, which build.sh
  takes as the render's stamp) to PNGs via `flutter test`; the app tints
  and draws them (`NCGlyphs drawIcon`). Add an icon there when the panel
  needs a new one. The clock itself is drawn with the bundled ChakraPetch-Bold.ttf
  (FaceView.m: `clockFont`, each glyph centred in a fixed slot — the
  figures are proportional; every line is placed by its baseline,
  since UIKit's line box is taller than Flutter's `height: 1.0` one), in
  `NCClockColor`, which matches `_clockColor`. Until 28 Oct 2026 it drew
  pre-rendered Bungee Tint PNGs — iOS 10 can't draw colour fonts.
- Toolchain tricks (all in build.sh): the iOS 10.3 SDK from theos/sdks in
  `~/Library/Developer/LegacySDKs`, patched by `ipad/tool/fix_sdk.py`
  (simulator archs out of the .tbd stubs, armv7 objc_msgSend_stret in);
  `-marm` (Thumb entry point → SIGILL at launch); `-fno-objc-exceptions`
  (no SjLj unwinder in the SDK — so no `@try`); armv7 math helpers linked
  from Xcode's `libclang_rt.cc_kext_ios.a`.
- Signing: team D88J248KNQ (seastack) wildcard dev profile, which lists
  Haam; bundle id `mv.seastack.nightclock`. Install with `ideviceinstaller`
  (Xcode can't see iOS 10 devices). build.sh picks the profile whose
  *application-identifier* is `TEAM.*` — other apps' profiles carry that
  string in their keychain groups too, and one signed the app with its
  own entitlements once (Nov 2026: "invalid entitlements" on install).
- The iOS 10.3 DeveloperDiskImage is kept in
  `~/Library/Developer/LegacySDKs/iOS10.3-DDI/` (from
  haikieu/xcode-developer-disk-image-all-platforms, `DeviceSupport/10.3.zip`;
  it used to sit in the session scratchpad, which gets cleaned). Mount it
  with `ideviceimagemounter` when `idevicedebug` asks — once per iPad boot.
- Screenshots and launching: mount the iOS 10.3 DeveloperDiskImage
  (`ideviceimagemounter`, from a community archive) once per iPad boot,
  then `idevicescreenshot` and `idevicedebug --detach run
  mv.seastack.nightclock`. Screenshots come out portrait (rotate them).
- The iPad has its own ADB key (keychain), so the Beyond box asked for
  approval once for it too.
- A voice assistant was tried (26 Oct 2026: offline Pocketsphinx, wake
  word "hey night clock", fixed commands) and removed the same day — it
  didn't respond on the iPad and the user dropped it. Don't re-add unless
  asked; if so, the iPad's NSLog output doesn't reach idevicesyslog when
  launched via idevicedebug, so log to a file (UIFileSharingEnabled for
  afcclient) from the start.
