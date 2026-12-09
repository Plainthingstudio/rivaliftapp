# Handoff — Rivalift (status 9 Des 2026)

Ringkasan supaya sesi Claude berikutnya bisa langsung lanjut. Spesifikasi produk ada di
`docs/PRD.md`, aturan kerja di `CLAUDE.md`. Baca dua file itu dulu, lalu dokumen ini.

## Mulai di sini (sesi berikutnya)

- **Posisi:** branch `claude/minimal-design-system`, di-push ke PR #1, commit terakhir `a7e7c1c`
  (9 Des). Working tree bersih.
- **Test:** run penuh terakhir di `650ac93` (8 Des): **105 unit + 14 UI lulus**. Setelah itu hanya
  test terarah: 106 unit (lulus) + UI test onboarding (`testOnboardingPlanIsRecommendedOnStart`,
  `testHomeDumbbellsSwapBarbellLiftsInThePlan`) + capture alur yang berubah. **Jalankan run penuh
  sekali sebelum merge PR #1.**
- **Cara kerja yang diminta Herdetya (sesi ini):**
  - Test **selalu di simulator iPhone 17** `6AA418E7-B03F-47AB-99D4-D20D7EAF6272` dengan
    `-parallel-testing-enabled NO`. iPhone 18 Pro `D8A495E6-…` dipakai Herdetya di panel Simulator;
    test di sana membuat app di panel tertutup terus.
  - Setelah update desain **jangan test semua alur**: cukup unit test, UI test untuk alur yang berubah,
    dan capture alur itu saja (`ScreenCaptureTests/testN…`). Run penuh hanya kalau diminta atau
    sebelum merge.
  - Kirim screenshot hasil (kontak sheet sebelah-sebelahan dengan Figma) sebelum commit desain.
- **Jangan** pasang ke iPhone sebelum diminta (terakhir dipasang 4 Des, lihat Perangkat).
- **Figma:** section lama jangan ditimpa. Desain baru masuk section baru. Desain yang diminta
  diterapkan dari link node Figma; pakai `get_design_context` per frame (section terlalu besar).
- **Notion:** setiap pekerjaan jadi issue RIV-n, dan setiap langkah selesai jadi entri Updates
  (lihat bagian Notion di bawah). Terakhir RIV-84.
- Commit diakhiri `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

### Ringkasan sesi 1–9 Des

| Commit | RIV | Isi |
|---|---|---|
| `4455a2c`, `1adaa83`, `dbc5af8` | 71–73 | Konfirmasi Train anyway, progressive blur hero, "Suggest one for me" → Quick Workout |
| `2df0551`, `98c675f`, `6f14008` | 74–76 | Figma page "App flows · 1 Dec 2026" (57 screen dari kode, alur bercabang dengan hotspot) |
| `4c536d0` | 77 | Bentuk jamak ("1 day", "1 set"; `String(localized:)` tidak meng-inflect, pakai `AttributedString`), tombol Resume dobel dihapus (mini bar yang melanjutkan) |
| `e7cba34` | 78 | Custom dari Figma: Home, intro, ready-made, detail routine, editor (§11) |
| `8f8ca44` | 79 | Layar Your Plan dari Figma (§12) |
| `1f3c532` | 80 | Alat latihan di onboarding, latihan plan disesuaikan alat (§13) |
| `650ac93` | 81 | Onboarding dari Figma (§14) |
| `ba28677` | 82 | Langkah alat ala Hevy (tile, incline bench, ikon), Plan Ready per hari latihan |
| `70020d9`, `3a831ba`, `3cad1d1` | 83 | Hero Plan Ready seperti Figma; tombol → dihapus |
| `7526490`, `f266978`, `a7e7c1c` | 84 | Home rest day dari Figma (§15), "Start Your Program", rest day tetap "Train anyway" |

Keputusan Herdetya sesi ini (jangan dibalik tanpa tanya):
- Onboarding: pilih dulu lalu **Continue**; tombol terakhir **Start Your Program** → Home (tidak
  memulai workout; tanpa tombol → dan tanpa "Not now").
- Di rumah: user memilih alat; plan tetap direkomendasikan dari tujuan, **latihannya diganti** sesuai
  alat (termasuk bench dan pull-up bar). Jumlah hari yang dipilih harus sama dengan sesi per minggu.
- Animasi daftar alat: fade biasa, bukan geser dari atas. Tombol bawah onboarding pakai gradien.
- Hari istirahat: kartu Rest day dari Figma, tapi tombol bawah tetap **Train anyway · <workout>**.
- My Plan Home selalu menampilkan Your Training dan Your Records.

## Konteks

- Rivalift: gym log iOS dengan liga mingguan antar teman. SwiftUI, Swift 6, SwiftData (CloudKit), iOS 17+.
- Proyek Xcode dibuat dengan `xcodegen generate` (jalankan setiap kali menambah atau menghapus file).
- Pemilik: Herdetya (user GitHub `herdetya96`). Bahasa percakapan: Indonesia. Teks di app: Inggris.
- Milestone: M0–M2 selesai. M3 hampir selesai (sisa: build TestFlight). M4 backend belum mulai.
  M5 liga: tampilan lengkap dengan data contoh. M6 belum.

## Branch dan status

| Branch | Isi | Status |
|---|---|---|
| `claude/determined-shannon-e2byic` | Pekerjaan sampai `54b5381` (My Plan Home pertama) | Di-push, base PR #1 |
| `claude/minimal-design-system` | Dibuat dari `54b5381`, berisi semua pekerjaan sejak 23 Nov | **Branch aktif.** Di-push, PR #1 |

Run penuh terakhir di `claude/minimal-design-system` (`650ac93`, 8 Des): **105 unit + 14 UI test lulus.**
PR: https://github.com/Plainthingstudio/rivaliftapp/pull/1 (ke `claude/determined-shannon-e2byic`,
bisa di-merge, belum di-review; repo tidak punya CI).

Commit di branch aktif (lama → baru):

| Commit | Isi |
|---|---|
| `54b5381` | My Plan Home: latihan hari ini, strip minggu, progres plan |
| `58a1357` | Design system minimalis dari Figma + kartu Home sesuai artifact |
| `2303ac2` | Layar Plan dan tukar latihan (⇄) |
| `38a9104` | Detail plan: mode preview, tombol Edit membuka mode edit |
| `7828a3d` | Tab Library menggantikan History; History pindah ke Profile |
| `4ef2191` | Plan bernama tujuan (PlanCatalog); split jadi isi plan |
| `3839565` | Program sendiri untuk Get Lean ("Full body burn") |
| `2aed1ea`, `b557b14` | Dokumen handoff |
| `7562d66` | Layar Streak dengan rest week (RIV-58) |
| `b608f3b` | Quick Workout dari menu mode Home (RIV-59) |
| `acb5f6f` | PRD: PLAN-01…09, LIB-07, PROG-07 (RIV-61) |
| `53a313a` | Pilih jumlah hari per minggu sebuah plan; jadwal minggu ini (RIV-63) |
| `de963cf` | Detail plan: tombol hari besar, pilih hari, mulai di tengah minggu, konfirmasi ganti (RIV-64) |
| `dac39a5` | Plan ditulis dengan nama tujuan di onboarding (RIV-66) |
| `d59e591`, `684d5fc` | Mode Custom dibangun ulang di sekitar workout sendiri; nama tetap "Custom" (RIV-67) |
| `2114e56` | Custom: edit workout, Create workout jadi menu utama, Save as mine (RIV-67) |
| `d0a3059` | Editor workout: kartu rapi, ganti latihan, menu Sets/Reps/Rest (RIV-67) |
| `e74475f` | Editor workout jadi layar sendiri, bukan sheet (RIV-67) |
| `9b2afca` | Dokumen handoff dan panduan: Custom, editor workout |
| `518e003` | Custom = routine milik user, dengan hari dan intro sekali jalan (RIV-68) |
| `e6f8786` | Handoff: status 30 Nov |
| `a58fc0c` | Home baru dari Figma node 1147:1959 (RIV-70) |
| `dbc5af8` … `a7e7c1c` | Sesi 1–9 Des, lihat "Ringkasan sesi 1–9 Des" di atas |

## Latar belakang keputusan (sesi 23 Nov)

Masalah yang disampaikan Herdetya: app terlalu membingungkan untuk pemula, istilahnya tidak ramah
pemula, program tidak konsisten, memilih program susah. Tujuannya:

- Di Home user langsung tahu latihan hari ini; program sudah pasti tapi tetap bisa diubah.
- Nama plan ramah pemula ("Get in Shape", "Get Lean", "Build Muscle"…); split (Push/Pull/Legs dll.)
  hanya isi di dalamnya.
- Dua mode seperti Hevy: **My Plan** (terarah) dan **Custom** (bebas), plus Quick Workout untuk
  satu latihan dadakan (dibuat, lihat bagian 7; Custom dibangun ulang, lihat bagian 8).
- IA baru: tab **Home, Library, Leagues, Profile**. History pindah ke Profile.
- Gaya visual: lebih minimalis, mengikuti Figma node `695:29871` ("Home").

Desain konsep ada di artifact canvas **"Rivalift Coach Mode"**:
https://claude.ai/artifact/DbxV2uho7pZvLZdUJYMdo8 (Home penuh, rest day, menu mode, Quick Workout,
Custom, Plan, Library, Profile, Swap sheet, dan Home untuk 1×–6× seminggu). Desain itu konsep,
bukan spesifikasi piksel; app mengikuti alurnya dengan design system dari Figma.

Keputusan streak (sudah diimplementasikan, `7562d66`): streak **mingguan**, bukan harian (hari
istirahat bagian dari plan; Herdetya setuju tetap mingguan). Rest week **hanya melindungi streak
pribadi**, poin liga tidak berubah. Rest week didapat otomatis: 1 per 4 minggu yang mencapai target,
maksimal 2 disimpan.

## Yang sudah dikerjakan

### 1. My Plan Home (`54b5381`, disempurnakan di commit berikutnya)

- **Domain** `Core/Domain/PlanWeek.swift` (pure, tes di `PlanWeekTests`):
  - `PlanWeek.make(rotation:weekdays:done:lastDone:now:calendar:)` membagi rotasi latihan ke hari
    latihan Senin–Minggu. Status hari: `done`, `today`, `upcoming`, `missed`, `rest`. Latihan
    berikutnya = setelah latihan plan terakhir yang selesai (`PlanRecommender.next`), jadi hari
    terlewat tidak melompati latihan.
  - `PlanWeek.defaultWeekdays(count:)`: hari bawaan kalau user belum memilih (1×: Sab, 2×: Sel/Jum,
    3×: Sen/Rab/Jum, 4×: Sen/Sel/Kam/Jum, 5×: +Sab, 6×: Sen–Sab).
  - `PlanProgress.make`: "Week x of n" dan "x of y workouts done".
- **AppEnvironment** (extension di bawah `TrainingOverview`):
  - `planHome(now:) -> PlanHome?`: program dari `settings.planProgram`, minggu ini, progres. Mengisi
    `planStartedAt` sekali kalau kosong.
  - `planWeekdays()`: hari latihan pilihan user, atau `defaultWeekdays(effectiveWeeklyTarget)`.
  - `prescription(for:)`: "3 sets · 8 reps · 40 kg" (beban dari `ProgressionEngine`, muncul setelah
    ada riwayat).
  - `splitName(for:)`: nama split ("Full body", "Upper / Lower", "Push / Pull / Legs",
    "Strength basics", "Full body burn").
- **UI** `Features/Home/PlanHomeViews.swift`: `PlanCard`, `PlanWeekStrip` (label pendek dari nama
  template lewat `shortLabel`), `PlanToday` (daftar latihan hari ini, atau kartu rest/done dengan
  "Next up"), `PlanStartButton` (menempel di bawah: "Start today's workout" / "Train anyway · …";
  kosong saat ada sesi aktif, karena mini workout bar sudah jadi tombol lanjut).
- **Menu mode** di header Home: "My Plan ▾" / "Custom ▾" (`UserSettings.homeMode`,
  `homeModeRaw`). Isi Custom lihat bagian 8. Tanpa plan, Home selalu Custom. UI test pindah ke
  Custom lewat helper `openStartScreen` (menunggu `startPickExercises`).
- Urutan Home (My Plan): header → kartu plan → strip minggu → latihan hari ini → kartu liga →
  personal best minggu ini → "Your training".

### 2. Design system minimalis (`58a1357`)

Semua token terpusat, jadi seluruh app ikut berubah:

- `Theme.glassFill` = putih 10%, `Theme.border` = putih 16%, `Theme.glassControl` = `#292929`,
  `Theme.success` = `#17B26A`, `Theme.primaryGradient` = biru `#0072BE → #27A9FF` (atas → bawah).
  `AccentColor` sekarang biru `#27A9FF`. `Theme.heat` (merah) hanya untuk ikon api streak.
- `.glassCard(cornerRadius:)` = fill + border tipis + bayangan `0 4 4 / 25%`.
- `.buttonStyle(.primary)` = pill putih, teks hitam, tinggi 48. `.secondary` = pill `#292929`,
  border putih 30%.
- `ScreenBackground` = hitam dengan satu glow biru di atas (path dari Figma "Bg"); glow merah di
  tengah dihapus.
- Dihapus: `redCard`/`redFill`, `barGradient`, `blueGlow`, `dotTexture`, aset `DotGrid`,
  `DotGridWeek`, `BlueGlow`, ring putus-putus. `RingIcon` = lingkaran biru polos.
  `InfoChip` = outline, `PillPicker`/`WeekdayPicker` = fill kartu + border.
- **Font:** tetap SF (sistem); Figtree dari Figma sengaja tidak dipakai (keputusan 24 Nov, RIV-60
  Canceled). Masih ada beberapa inner shadow kecil di level
  fitur (trek progres di History/Exercise detail, `RestTimerBar`) yang belum diseragamkan.
- Kartu Home mengikuti artifact: liga menampilkan top 3 (atau top 2 + kamu) dengan baris kamu
  disorot dan selisih poin; "Personal bests this week"; "Your training" = Workouts, Time trained,
  Total lifted vs minggu lalu + batang 8 minggu.

### 3. Tukar latihan (⇄) dan layar Plan (`2303ac2`, `38a9104`)

- **Domain** `Core/Domain/ExerciseSwap.swift` (tes `ExerciseSwapTests`):
  - `candidates(for:from:excluding:limit:)`: otot utama sama, bukan latihan yang sudah ada di sesi
    itu; urutan berdasar otot pembantu yang sama, lalu jenis (compound/isolation).
  - `DaySwaps`: tukar "Just today", disimpan di `UserSettings.daySwapsRaw` sebagai
    `"yyyy-MM-dd|teID:exID,…"`, otomatis kedaluwarsa besok.
- **AppEnvironment:** `todaySwaps()`, `planExercise(for:)`, `swapCandidates(for:)`,
  `swap(_:to:always:)`. "Always in my plan" mengubah `TemplateExercise.exercise` di template bawaan
  secara langsung (aman: seeder tidak pernah menimpa template yang sudah ada; ada komentar
  `ponytail:`).
- **Start:** `WorkoutStore.StartRequest.template(UUID, swaps: [UUID: UUID] = [:])` →
  `SessionRepository.start(from:swaps:)`. Tombol start plan mengirim `env.todaySwaps()`.
- **UI:** `Features/Home/SwapSheet.swift` (daftar pilihan, PillPicker "Just today / Always in my
  plan", tombol "Swap to …"). Tombol ⇄ di setiap baris latihan hari ini.
- **Layar Plan** `Features/Plan/PlanView.swift`, dibuka dengan mengetuk kartu plan di Home
  (`accessibilityIdentifier("planCard")`). Tidak ada link "Edit plan" di Home (permintaan Herdetya).
  - **Preview** (default): judul, "split · N days a week · N weeks", "Week x of n · Started …",
    kartu per hari latihan (hari jatuhnya minggu ini + foto latihan, buka `TemplateDetailView`),
    ringkasan Training days dan Plan length.
  - **Edit** (tombol toolbar Edit/Done): `WeekdayPicker` untuk hari latihan, Stepper panjang plan
    (4–16 minggu, menulis `streakGoalWeeks`), tombol "Change plan" (sheet berisi katalog plan).
  - Hari latihan = `UserSettings.trainingWeekdays` (sama dengan hari pengingat).

### 4. Library dan History di Profile (`7828a3d`)

- `AppTab` = `home, library, leagues, profile`. Tab History dihapus.
- `Features/Library/LibraryView.swift`: PillPicker **Plans / Exercises / My workouts**.
  - Plans: "CURRENT PLAN" (buka `PlanView`) lalu "ALL PLANS" dari `PlanCatalog` (kartu
    `PlanCatalogCard`: judul, ringkasan, chip hari/minggu/level).
  - `PlanDetailView`: ringkasan, "What's inside: <split>", hari-hari latihan, tombol
    "Start this plan" (`env.startPlan`) → pindah ke tab Home.
  - Exercises = `ExerciseLibraryView` (dulu di Profile). My workouts = `TemplatesView(showsPrograms: false)`.
- Profile: kartu **History** (jumlah latihan bulan ini + latihan terakhir, "See all" →
  `HistoryView` sekarang punya tombol kembali). Menu Templates dan Exercises dihapus dari Profile.

### 5. Plan bernama tujuan (`4ef2191`, `3839565`)

- `Core/Domain/PlanCatalog.swift` (tes `PlanCatalogTests`, termasuk cek ke `templates.json`):

  | ID | Judul | Isi | Hari | Minggu | Level |
  |---|---|---|---|---|---|
  | `get-in-shape` | Get in Shape | Full body; 4 hari → Upper/Lower | 3–4 | 8 | Beginner |
  | `get-lean` | Get Lean | Full body burn; 4 hari → Upper/Lower | 3–4 | 8 | Beginner |
  | `build-muscle` | Build Muscle | Upper/Lower; 5+ hari → Push/Pull/Legs | 4–6 | 12 | All levels |
  | `get-stronger` | Get Stronger | 5×5 | 3 | 8 | Beginner |
  | `overall-fitness` | Overall Fitness | Full body | 2–3 | 6 | Beginner |
  | `go-all-in` | Go All In | Push/Pull/Legs | 5–6 | 12 | Experienced |

- `UserSettings.planID` menyimpan plan yang dipilih. `env.currentPlan` = plan itu, atau
  `PlanCatalog.plan(for: goal)` untuk user lama. Judul di Home/Library/Plan selalu dari sini.
- `env.startPlan(_:)` mengisi `planID`, `planProgram` (dari target mingguan), `streakGoalWeeks`
  (= minggu plan), `planStartedAt`, mengosongkan swap hari ini, dan mode Home = My Plan.
  **Hari latihan tidak ikut berubah** (misalnya Build Muscle tetap jalan 3 hari kalau target 3).
- Onboarding mengisi `planID` dari goal (strength → Get Stronger, muscle → Build Muscle,
  consistency → Get in Shape, fitness → Overall Fitness). `planProgram` masih dari
  `PlanRecommender.program` (mempertimbangkan level).
- Program baru di `templates.json`: **"Get Lean 3×"** (`PlanRecommender.getLean`), hari
  "Full Body Burn A/B/C": 12–15 repetisi, istirahat 45–60 detik, finisher (kettlebell swing,
  burpee, mountain climber, plank).
- Baris Goal di layar Plan dihapus (plan = tujuan). `AppEnvironment.planTitle(for:)` dan
  `programInfo(for:)` sudah tidak ada.

### 6. Layar Streak (`7562d66`)

- `Core/Domain/PersonalStreak.swift` (tes `PersonalStreakTests`): minggu terhitung kalau target
  mingguan tercapai; tiap 4 minggu terhitung memberi 1 rest week (maks 2); minggu terlewat memakai
  1 rest week dan streak lanjut tanpa bertambah; tanpa rest week streak dan simpanan reset; minggu
  berjalan tidak pernah memutus streak. `history` = met/rest/missed per minggu selesai.
- `AppEnvironment.streakOverview()` menghitung dari minggu latihan pertama, target per minggu dari
  `effectiveWeeklyTarget(at:)`. **Liga tetap memakai `WeekCalendar.streak`** (tanpa rest week) di
  `leagueEstimate` dan `WorkoutStore.myLeagueEntry`.
- 🔥 di header Home = streak pribadi, membuka `Features/Streak/StreakView.swift` (hero + best,
  This week, Rest weeks dengan ikon perisai, 12 minggu terakhir, catatan liga). "Best streak" di
  Profile memakai aturan yang sama. 🔥 di kartu This week (mode Custom) dihapus.

### 7. Quick Workout (`b608f3b`)

- `Core/Domain/QuickWorkout.swift` (tes `QuickWorkoutTests`): `Kit` (gym, dumbbells, none, bands →
  peralatan yang boleh), `Focus` (full body, upper, legs, core → slot otot berurutan), jumlah latihan
  15/30/45/60 menit → 3/4/5/6. Tiap slot diisi satu latihan, compound dulu, tanpa duplikat;
  compound 3×10, isolasi 2×12, durasi 2 set. `shuffle` memilih kandidat lain per slot.
  `advancedKeys` (pistol squat, sissy squat, nordic curl) tidak ditawarkan.
- `AppEnvironment.quickWorkout(...)` mengurutkan latihan berdasar seberapa sering dipakai template
  bawaan (squat/bench/row dulu). `createdAt` tidak bisa dipakai untuk urutan seed (semua sama).
- Mulai: `StartRequest.quick([Item])` → `SessionRepository.start(name:items:)`, sesi tanpa template
  sehingga plan tidak bergeser; tetap dihitung untuk streak dan liga.
- UI: menu mode Home (My Plan / Custom / ⚡ Quick Workout) membuka `Features/Home/QuickWorkoutView.swift`
  (pill peralatan, durasi, fokus; daftar dengan foto; tombol acak; Start workout). `FilterPill` tidak
  terpilih sekarang bergaya kartu (putih 10% + border).
- UI test: item menu dicari dengan `label BEGINSWITH "Quick Workout"` karena label-nya ikut subtitle.

### 8. Mode Custom dan editor workout (24–25 Nov, RIV-66, RIV-67)

- **Kenapa:** Custom lama membuka layar "Start a workout" yang kartu utamanya rekomendasi dari plan,
  dan workout buatan sendiri tersebar di tiga tempat. Nama "My Workouts" sempat dicoba lalu
  dikembalikan ke **Custom** (terlalu mirip "My Plan").
- **Home Custom** (`HomeView.myWorkouts`): This week → (Resume workout) → **Your workouts** (workout
  sendiri yang berisi latihan, tombol ▶ langsung mulai, tap kartu = detail, tahan = Edit / Duplicate
  / Delete, "Manage" = `TemplatesView(showsPrograms: false)`) → Repeat last workout → **Create
  workout** (tombol primary, `Menu`: *Start from scratch* = editor kosong, *From a ready-made
  workout* = `TemplatesView(opensPrograms: true)`) → **Pick exercises** (secondary, picker lalu
  latihan mulai). Kosong: kartu "Build your first workout". Tidak ada rekomendasi plan di Custom.
- **Dihapus:** `StartWorkoutView` (layar "Start a workout"), `AppEnvironment.recommendedWorkout()`,
  `WorkoutStore.isStartScreenPresented`, `TemplateRepository.recentlyUsed`, kartu Quick start dan
  aset `QuickStartUpper/Lower`. Empty state History sekarang membawa ke Home.
- **Detail workout** (`TemplateDetailView`): workout sendiri punya **Edit**; template bawaan punya
  **Save as mine** (`templates.duplicate`, lalu editor).
- **Editor** (`TemplateEditorView` di `TemplatesView.swift`): layar yang di-push
  (`navigationDestination(item:)` dari Home, Templates, detail), bukan sheet. Back menyimpan
  (`onDisappear` → `templates.save()`); kanan atas **Reorder** / Done. `TemplateExerciseRow`: foto,
  nama, otot · alat, menu ⋯ (*Replace exercise* lewat `ExercisePickerView` satu pilihan →
  `TemplateRepository.replaceExercise`, sets/reps tetap, rest ikut latihan baru; *Remove*), dan
  tiga kotak `Menu` Sets / Reps / Rest. Saat Reorder baris jadi ringkas dan tanpa tombol hapus.
- `glassListRow()` sekarang punya margin samping 16 (juga dipakai sheet urutkan latihan saat sesi).
- PRD LOG-01 dan PLAN-05 sudah disesuaikan.

### 9. Custom = routines (26 Nov, RIV-68)

- **Tujuan Custom** (disepakati Herdetya): untuk orang yang sudah punya rutinitas sendiri; tugasnya
  memulai routine dengan satu tap dan mencatatnya. Pemula ke My Plan. Istilah: *routine* = template
  milik user, *workout* = satu sesi, *plan* = program bernama tujuan. Mockup:
  https://claude.ai/artifact/48qj57HbhJ4ntL89MZDCX9
- **Domain** `Core/Domain/Routines.swift` (tes `RoutinesTests`): `RoutineNaming.name(primaryMuscles:)`
  ("Chest & Back", "Legs", "Upper Body", "Full Body"), `RoutineNaming.unique` ("Upper A 2"),
  `RoutineWeek.make(assignments:trainedWeekdays:today:)` (done / today / upcoming / missed / rest).
- **Model:** `WorkoutTemplate.weekdaysRaw` (+ `weekdays`), `UserSettings.hasSeenCustomIntro`.
  `TemplateRepository.setDays` (satu routine per hari; hari yang dipakai routine lain dipindah),
  `uniqueName`; `duplicate` dan `createFromSession` memakai nama unik, bukan "Copy".
- **Home** `Features/Home/CustomHomeViews.swift`: `CustomHome` (This week per routine, kartu TODAY,
  Your routines dengan ▶ / label hari / tahan = Edit·Duplicate·Delete, ＋ = Build my own / Start from
  a ready-made one, kartu kosong "Add your first routine"), `SomethingDifferentRow` (sheet: Pick
  exercises myself, Repeat last workout, Quick Workout = `QuickWorkoutView`; juga dipakai di My
  Plan di bawah PlanToday), `CustomIntroSheet` (sekali, saat Custom pertama dibuka). Menu mode tinggal
  My Plan / Custom. `WeekCard` lama dihapus.
- **Editor** (`TemplateEditorView`): "New routine" / "Edit routine", nama fokus kalau baru, bagian
  **Days** (`WeekdayPicker`, footer menyebut hari routine lain). Saat keluar: routine baru tanpa
  latihan dihapus, nama kosong diisi dari otot.
- **Ringkasan latihan:** sesi tanpa `templateID` mendapat kartu "Save as a routine?" (nama otomatis).
  History: "Save as routine". Library: tab "My routines"; Templates: "My routines" / "Ready-made";
  detail bawaan: "Add to my routines".
- UI test baru `testBuildRoutineWithDaysAndStartFromHome`; `testQuickWorkoutFromModeMenu` jadi
  `testSuggestedWorkoutFromMyPlan`. Helper `openCustom` menutup intro (`customIntroDone`),
  `openSomethingDifferent` membuka sheet. Identifier: `somethingDifferent`, `suggestWorkout`,
  `buildRoutine`, `browseReadyMade`, `newRoutineMenu`, `routineName`, `addRoutineExercises`,
  `todayRoutine`, `saveRoutineButton`, `customIntroBuild`, `customIntroDone`.

### 10. Home baru dari Figma (30 Nov)

- Desain: Figma node `1147:1959` ("Home - Active workout"). Font tetap SF; biru memakai `Theme.accent`.
- `Features/Home/PlanHomeViews.swift`: `PlanHero` (tanggal + `HomeModeMenu`, `PlanWeekStrip` baru, foto
  `PlanHero` dari Figma, "Your Active Plan", Workouts completed / Current week, tombol → `PlanView` dengan
  identifier `planCard`). Latar hero naik ke bawah status bar lewat `.padding(.top, -200)`;
  `ignoresSafeArea` tidak berpengaruh di dalam `ScrollView`. `PlanCard` lama dihapus.
- `PlanToday`: "Today's Workout" dengan 3 latihan pertama dan "View All Exercises"; hari istirahat/selesai
  memakai `SectionHeader` + kartu status + Next up.
- `HomeView.swift`: `SectionHeader` (judul kecil biru, judul, baris info), `WeeklySnapshot` (api streak =
  `streakButton`, chip naik/turun), `TrainingSection` (Swift Charts, 12 minggu; `trainingOverview` sekarang
  12 minggu), `LeagueTeaserCard` baru (1st/2nd, mahkota, tombol View League), Your Records (badge
  `IconPRBadge`, jumlah PR vs minggu lalu). Token baru di `Theme`: `error`, `prBadge`, `streakText`,
  `streakGradient`.
- Blur hero: progressive blur di 240 pt bawah, 4 lapisan (4/8/14/20 pt) yang masing-masing muncul sedikit lebih
  bawah, jadi tidak ada tepi kasar (permintaan Herdetya; Figma memakai backdrop blur 20 pt yang terpotong). Foto
  tajam memudar di dalam pita supaya tepi bawah lapisan blur tidak memperlihatkannya.
- Layar Plan (`PlanView`) memakai `PlanStartButton` yang sama, di dalam halaman (`pinned: false`).
- "Train anyway" (hari istirahat atau latihan hari ini sudah selesai) membuka alert konfirmasi dulu; tombol
  `Start anyway` (identifier `confirmTrainAnyway`).
- Sengaja beda dari Figma: ikon lonceng di header tidak dibuat (belum ada notifikasi in-app), "View All" di
  Your Records tidak dibuat (belum ada layar daftar rekor), dan "Something different today" tetap di bawah
  Today's Workout supaya Quick Workout tidak hilang. Custom masih memakai header lama.
- UI test `testStreakScreenOpensFromHome` menggeser layar dulu: api streak ada tepat di atas tombol start yang menempel.
- Dicek di simulator dengan data: hero, snapshot, today, training chart, league. Your Records belum terlihat di
  screenshot (latihan pertama tidak membuat PR).

### 11. Custom dari Figma (7 Des, RIV-78)

Figma section "Custom" (node `1348:3393`) diterjemahkan ke kode; font tetap SF, ukuran dipetakan ke text style.

- **Home Custom** (`CustomHome`, sekarang berisi header sendiri): header biru (hitam di bawah status bar,
  pudar ke biru, sudut bawah 40) dengan tanggal, "Custom ▾" dan `PlanWeekStrip` yang sekarang generik
  (`days`, `today`, `label`) dan diisi minggu routine. Lalu "Train Your Way / Your Routines" dengan
  pill **+ Add** (menu Build my own / ready-made), kartu routine (nama, `RoutineMeta`: exercises, sets,
  menit, tombol ▶ putih 48 pt; routine hari ini paling atas), "Something different today" gaya baru
  (dipakai juga di My Plan). Kartu This week dan Today lama dihapus; tombol Resume di Home juga
  (mini bar yang melanjutkan). Sengaja beda: lonceng di kanan atas tidak dibuat, tetap pill streak.
- **Intro** (`CustomIntroSheet`): judul di tengah, ikon biru dari Figma, "Add My First Routine" + "Got It".
- **Ready-made** (`TemplatesView` dengan programs): halaman hitam tanpa nav bar dan tab bar, tombol ✕,
  "Find your next routine", `SegmentTabs` Templates / My routines, grup program dengan nama split dan
  satu kalimat (`TemplatesView.summary`). Tombol "Save Routine" di Figma tidak dibuat (tidak ada yang
  disimpan di layar ini). Library memakai daftar yang sama tanpa header ini.
- **Routine detail** (`TemplateDetailView`): tombol ‹ bulat, judul besar, Exercises / Sets / Duration,
  Start Routine, "Add to My Routines" (bawaan) atau "Edit Routine" (milik sendiri), kartu latihan
  dengan foto 72 pt, otot · alat, sets × reps, rest.
- **Editor** (`TemplateEditorView`): ✕, "New Routine"/"Edit Routine", pill Reorder (sheet `List`
  dengan drag, muncul kalau ≥ 2 latihan), nama di capsule, `RoutineDaysPicker` (lingkaran Mon…Sun),
  satu kartu latihan: baris foto/nama/"3 Sets • 10 reps"/⋯, tap baris membuka Sets/Reps/Rest. Save
  Routine menempel di bawah (redup kalau belum ada latihan). ✕ dan Save sama-sama menutup; perubahan
  sudah tersimpan saat diubah, routine baru tanpa latihan dibuang.
- **Mini workout bar**: pill putih "Workout in progress" + waktu berjalan ("9m 55s").
- **Tombol primary disabled** sekarang kapsul gelap dengan teks redup (Figma), di seluruh app.
- Ikon Figma ada di `Assets.xcassets/Custom` (SVG vektor). Komponen baru di `Components.swift`:
  `glassPill()`, `CircleIconButton`, `MetaLabel`, `RoutineMeta`.

### 12. Layar Your Plan dari Figma (7 Des, RIV-79)

Figma node `1410:15347` (`PlanView`): halaman hitam tanpa nav bar dan tab bar, ✕ / "Your Plan" / pill Edit.
Judul plan, Focus (`TrainingPlan.focus`, satu kata per plan) / Frequency / Plan duration, divider,
"Plan progress" dengan bar dan "x of y workouts completed", tombol Start di dalam halaman
(`PlanStartButton(pinned: false)`), "This week" dengan kartu per hari latihan (badge Completed / Today /
nama hari; kartu hari ini berbingkai biru dengan "Ready for your next session"), "Plan details"
(Training days, Plan length; saat Edit jadi pemilih hari dan stepper) dan Change Plan yang selalu tampil.

- Sengaja beda: kartu **Missed** menampilkan nama hari, bukan workout, karena plan tidak pernah
  melewati workout (yang terlewat pindah ke hari berikutnya). **Reschedule** membuka mode Edit
  supaya hari latihan bisa digeser.
- Header bulat di halaman penuh (Plan, ready-made, detail routine, editor) sekarang punya latar hitam
  sendiri, karena konten yang di-scroll sempat terlihat di belakang tombol.

### 13. Alat latihan di onboarding (8 Des, RIV-80)

- Langkah baru setelah level: **"Where do you train?"** (`EquipmentChoices` di `OnboardingView.swift`).
  *At a gym* = semua alat, langsung lanjut. *At home* = pilih Dumbbells / Barbell and rack /
  Kettlebell / Resistance bands / Pull-up bar (bodyweight selalu ada), lalu Continue. Onboarding jadi 7 pertanyaan,
  langkah plan = 8. Checklist "Building your plan" menampilkan baris Equipment.
- Disimpan di `UserSettings.equipmentRaw` (kosong = gym; `homeEquipment`, `availableEquipment`,
  `hasPullUpBar`, `setHomeEquipment`).
  Bisa diubah di Settings › Training › Equipment.
- **Plan tetap sama, latihannya disesuaikan**: `ExerciseSwap.fit` (Domain, dites) mengganti latihan plan
  yang butuh alat yang tidak ada (atau bar, `ExerciseSwap.barKeys`, kalau tidak punya pull-up bar)
  dengan latihan otot utama yang sama, tanpa duplikat dalam satu workout dan tanpa gerakan sulit
  (`QuickWorkout.advancedKeys`); kalau tidak ada, latihan yang melatih otot itu sebagai otot bantu;
  kalau tetap tidak ada, dibiarkan. `candidates` sekarang juga menilai kata gerakan di nama
  ("Bench Press"), tetap berbeban untuk latihan berbeban, dan variasi yang lebih sederhana menang
  saat seri (Goblet Squat, bukan Bulgarian Split Squat). Daftar latihan diambil urut abjad, jadi
  tanpa ini Chest Dip sempat menggantikan Bench Press.
  `AppEnvironment.equipmentSwaps()` (di-cache per plan + alat + dataVersion) digabung ke
  `todaySwaps()`, jadi Home, layar Plan, detail workout, Start dan sheet ⇄ (kandidat juga difilter
  alat) ikut. Routine buatan user tidak diubah. Contoh: 5×5 di rumah dengan dumbbell →
  Goblet Squat / Dumbbell Bench Press / Dumbbell Row.
- Quick Workout memulai dari alat user (gym / dumbbells / bands / none).
- Batas: tanpa alat sama sekali beberapa latihan tarik, biceps dan calf tidak punya pengganti dan
  tetap (mis. Lat Pulldown, Hammer Curl); "Add to My Routines" dari plan menyalin latihan asli.

### 14. Onboarding dari Figma (8 Des, RIV-81)

Figma section "Onboarding" (node `1348:4439`) di `OnboardingView.swift`; langkah = `onboardingStep`
(0 welcome, 1 intro, 2 name, 3 goal, 4 level, 5 equipment, 6 unit, 7 schedule, 8 streak, 9 plan).

- **Welcome**: foto (`OnboardingWelcome`) memudar ke hitam, "Rivalift.", "Lift Together, Get Stronger",
  Get Started. **Intro** (baru): "Welcome to Rivalift." dengan tiga poin dan ikon biru.
- **Pertanyaan** (`QuestionPage`): latar hitam memudar ke biru di bawah, ‹ dan progress bar tipis,
  judul 34, lalu **pilih dulu, lalu Continue** (tidak lagi langsung lanjut saat diketuk). Goal dan
  equipment butuh pilihan sebelum Continue aktif; level dan unit menampilkan nilai yang tersimpan.
  Kartu: hitam + garis biru + badge centang saat dipilih (`BigChoice`, `CheckBadge`).
- **Goal**: kartu dengan foto di kanan (`OnboardingGoal_*`, sudah di-crop ke jendela 226 × 132 pt
  supaya bingkai aksesibilitas tidak membesar), berwarna saat dipilih, abu-abu saat tidak. Judul dan
  kalimat goal mengikuti Figma ("Get Stronger", "Lift heavier weights in key lifts…").
- **Equipment** (tidak ada di Figma, mengikuti filter Equipment di Explore Hevy, referensi Mobbin
  https://mobbin.com/screens/e2176d05-3e1e-4e61-9cf9-09c1e56fcc9a): dua tile Gym / At home, lalu grid
  3 kolom None / Dumbbells / Incline bench / Barbell / Kettlebell / Bands / Pull-up bar (`EquipmentTile`).
  Ikon garis `IconGear*` dari Iconify: IconOven (MIT) dan Hugeicons `expander` untuk bands (MIT),
  template sehingga biru saat dipilih. Daftar alat muncul dengan fade (bukan geser dari atas).
  None = bodyweight saja. Dipakai juga di Settings › Equipment.
- Tombol bawah onboarding punya gradien ke warna bawah halaman (`BottomButtons.fadeTo`), jadi konten
  yang di-scroll tidak terlihat tembus.
- **Gear** (`ExerciseSwap.Gear`: pull-up bar, bench; `barKeys`, `benchKeys`, `UserSettings.availableGear`):
  latihan yang butuh bench (bench press, incline/decline press, fly, chest-supported row, incline curl,
  skull crusher, hip thrust) atau bar hanya dipakai kalau user punya; kalau tidak, ikut diganti.
- **Frequency**: kalau user memilih hari, jumlahnya harus sama dengan sesi per minggu (Continue mati
  dengan pesan "Pick 3 days…"); kosong = disebar otomatis (`PlanWeek.defaultWeekdays`).
- **Plan Ready** menampilkan satu baris per hari latihan (Mon, Wed, Fri…), workout dari rotasi plan, dan
  nama latihannya setelah disesuaikan alat (`planExercise`), bukan daftar template. **Frequency**: lingkaran 2/3/4/5+ dan
  `RoutineDaysPicker`. **Streak**: api, "4 weeks / Your streak target", kartu 2/4/8/12 minggu,
  Commit to My Goal / Maybe Later.
- **Plan**: "Creating your training plan…" dengan spinner (1,8 detik), lalu **Plan Ready**: hero biru
  dengan foto (`OnboardingPlanReady`), nama plan, ringkasan, "N days/week" dan focus (tanpa tombol →); "Your Weekly Workouts" bernomor 01, 02… dengan otot utama, set dan menit;
  **Start Your Program** (`onboardingFinish`) menyelesaikan onboarding dan membuka Home (sengaja tidak
  langsung memulai workout; label "Start Workout" dianggap menyesatkan).
- Sengaja beda: baris workout di Plan Ready tanpa chevron (belum ada navigasi ke detail selama onboarding).
- UI test: semua tombol Continue pertanyaan punya identifier `stepContinue`; helper menunggu opsi
  halaman berikutnya sebelum mengetuk.

### 15. Home My Plan hari istirahat dari Figma (9 Des, RIV-84)

Figma "Home - Rest" (node `1485:26938`):
- Hari istirahat: kartu **Recovery Time / Rest day** (`PlanToday.restCard`) dengan tile *Active recovery*
  (Light walking, 15–20 min) dan tile workout berikutnya ("Tomorrow's workout", "Thursday's workout" atau
  "Next workout") yang membuka detailnya. "Something different today" tidak tampil di hari istirahat.
- Tombol bawah di hari istirahat/selesai tetap **Train anyway · <workout>** (secondary, dengan konfirmasi);
  "Start a Workout" dari Figma sempat dicoba lalu dikembalikan atas permintaan Herdetya.
- **Your Training** dan **Your Records** selalu tampil di My Plan (empty state saat belum ada data; grafik
  kosong berskala 0–1k). Your Records: "Personal Achievements", rentang minggu, **View All** ke
  `RecordsListView` (semua rekor per bulan), dan sekarang ikut rekor *Most reps* (`HomeRecordRow`).
- Capture: `ScreenCaptureTests.test2bRestDay` (hari latihan besok, +3, +5).

### Model data baru di `UserSettings` (langsung di V1, app belum pernah rilis)

`planStartedAt: Date?`, `homeModeRaw`, `daySwapsRaw`, `planID`. Semua punya default (aturan CloudKit).

## Belum dikerjakan (urutan yang disarankan)

1. **Run penuh test lalu merge PR #1** setelah Herdetya review (push dan PR sudah; repo tanpa CI).
2. **Figma "App flows"** (`1277:2`, 1 Des) sudah tertinggal: Custom, Your Plan, onboarding baru dan Home
   rest day belum ada di sana. Capture terbaru bisa dibuat dengan `ScreenCaptureTests` (iPhone 17).
3. Alat latihan, sisa:
   - Tanpa alat sama sekali beberapa latihan tarik, biceps dan calf tidak punya pengganti
     (Lat Pulldown, Hammer Curl, Standing Calf Raise tetap muncul). Perlu latihan bodyweight/band baru
     di `exercises.json` (+ foto).
   - "Add to My Routines" dari routine plan menyalin latihan asli, bukan versi yang sudah disesuaikan.
   - Baris Equipment di layar Your Plan (data alat sekarang ada di `UserSettings.equipmentRaw`).
   - Settings › Weekly Target bisa berbeda dari jumlah hari plan; belum diselaraskan seperti di onboarding.
4. Desain yang sengaja belum dibuat: lonceng notifikasi di header Home/Custom (pill streak tetap),
   "Save Routine" di daftar ready-made, chevron di baris Plan Ready, layar Exercise detail dari Figma
   Custom, ikon alat buatan sendiri (sekarang IconOven/Hugeicons MIT).
5. Sisa lama:
   - Pengingat latihan (`ReminderPlanner`) masih membaca hari My Plan, belum hari routine.
   - Fase plan (Foundations/Build/Easy/Push) dan "Rebuild plan" di layar Plan.
   - **2 foto latihan** perlu di-generate ulang: `bayesian_cable_curl` dan `wrist_curl`
     (`scripts/exercise_photos/cutout.py`, `docs/EXERCISE_PHOTOS.md`).
   - **TestFlight (sisa M3):** ikon app belum ada (`AppIcon.appiconset` kosong); app record di App Store
     Connect (bundle `app.rivalift.ios`); `ITSAppUsesNonExemptEncryption = NO`; deploy skema CloudKit
     `iCloud.app.rivalift.ios` ke Production. Akun developer berbayar, team `RXV32BBK97`.
   - Kartu share setelah latihan; setelah M5: badge, rekap bulanan, peta otot, widget.
6. M4: proyek Supabase "rivalift" (organisasi "animos app"), login Apple + Google, sinkronisasi; lalu M5.

## Perangkat

- **Simulator untuk test:** iPhone 17 `6AA418E7-B03F-47AB-99D4-D20D7EAF6272` (boot dengan
  `xcrun simctl boot` kalau mati). **Simulator milik Herdetya di panel:** iPhone 18 Pro
  `D8A495E6-E88B-41A3-A8DC-C511E5F99E7B`, jangan dipakai untuk test.
- **iPhone 17 Herdetya** `00008150-001534C03A01401C`: build 30 Nov `dbc5af8` (Home baru dari Figma, progressive blur).
- **iPhone 15 Bahrur** `00008120-0011385C2663601E`: build 4 Des `6f14008` (sebelum Custom/onboarding
  baru), Developer Mode aktif. Yang tersambung kabel ke laptop. Pasang ulang hanya kalau diminta
  (9 Des Herdetya bilang "nanti saja").
- Pasang ke HP:
  ```sh
  xcodebuild -project Rivalift.xcodeproj -scheme Rivalift -destination 'id=<UDID>' \
    -allowProvisioningUpdates -allowProvisioningDeviceRegistration -derivedDataPath build/device build
  xcrun devicectl device install app --device <UDID> build/device/Build/Products/Debug-iphoneos/Rivalift.app
  xcrun devicectl device process launch --device <UDID> app.rivalift.ios
  ```
- **iPhone Mirroring** bisa dilihat (bukan dikendalikan) dengan `screencapture -x -o -l <windowID>`.
  Computer use diblokir di level organisasi; Herdetya admin-nya (claude.ai → Organization settings →
  Capabilities → Computer use).

## Catatan teknis

- **Screenshot untuk cek visual:** `ScreenCaptureTests` (test1Onboarding, test2MyPlan, test2bRestDay,
  test3…test7). Contoh satu alur:
  `TEST_RUNNER_CAPTURE_DIR=<folder> xcodebuild -project Rivalift.xcodeproj -scheme Rivalift
  -destination 'id=6AA418E7-B03F-47AB-99D4-D20D7EAF6272' -parallel-testing-enabled NO
  -derivedDataPath build/sim test -only-testing:RivaliftUITests/ScreenCaptureTests/test1Onboarding`.
  Capture onboarding memilih rumah + dumbbell; `test2bRestDay` membuat hari ini hari istirahat.
- Cek compile tanpa mengganggu test yang sedang jalan: build ke folder lain
  (`-destination 'generic/platform=iOS Simulator' -derivedDataPath build/onb`).
- Satu run penuh (unit + 14 UI) 10–15 menit, dengan capture semua alur bisa >30 menit. Jalankan di
  background; jangan build ke `build/sim` selama tes berjalan.
- Elemen dengan `Image.scaledToFill` di dalam tombol: bingkai aksesibilitas ikut ukuran gambar sebelum
  dipotong, sehingga XCUITest mengetuk tempat lain. Crop gambar ke ukuran tampilnya (contoh foto goal)
  atau batasi frame-nya.
- Onboarding di UI test kadang gagal menemukan `nameField` kalau diketuk terlalu cepat; `sleep(2)`
  setelah `onboardingGetStarted` di test sementara membantu.
- UI test yang memanggil helper (`labelled`, `exerciseCard`) wajib `@MainActor`.
- UI test: pasang `accessibilityIdentifier` di tombolnya sendiri, bukan di wadah
  `.padding().background(Theme.bottomFade)`. Tutup keyboard (`typeText("…\n")`) sebelum mengetuk
  tombol di bawah. Identifier baru: `planCard`, `swapExercise`, `confirmSwap`, `editPlanButton`,
  `changePlanButton`, `startPlanWorkout`, `homeModeMenu`, `plan-<id>`, `startThisPlan`,
  `profileHistory`, `startPickExercises`, `createWorkoutButton`, `repeatLastWorkout`,
  `saveTemplateCopy`, `editTemplateButton`. Sesi 1–9 Des: onboarding `onboardingGetStarted`,
  `introContinue`, `nameField`, `goal-<goal>`, `level-<level>`, `equipment-gym|home|none|dumbbell|bench|
  barbell|kettlebell|band|pull_up_bar`, `unit-kg`, `target-<n>`, `stepContinue` (semua Continue
  pertanyaan), `stepSecondary`, `onboardingFinish` (Start Your Program); Custom `buildRoutine`,
  `browseReadyMade`, `routineName`, `addRoutineExercises`, `saveRoutine`, `newRoutineMenu`; Home
  `nextWorkoutTile`, `viewAllRecords`; Settings `equipmentSetting`. Item `Menu` dicari lewat label-nya, mis.
  `app.buttons["From a ready-made workout"]`.
- Simulator: setelah `simctl launch` layar bisa hitam beberapa detik; tunggu sebelum mengetuk.
- Referensi desain: Mobbin (Hevy: filter Equipment di Explore dipakai untuk langkah alat). Ikon alat
  dari Iconify (IconOven, Hugeicons, MIT); SVG `currentColor` diganti `#000000` dan di-set template.
- Aset dari Figma: unduh lewat URL `get_design_context` (berlaku 7 hari), foto dikonversi ke JPEG,
  ikon SVG ke imageset vektor (`Assets.xcassets/Custom`, `Onboarding`, `Home`).
- CloudKit: semua atribut model wajib punya default atau optional; jangan pakai `.unique`.
- Figma: [Rivalift — iOS Screens](https://www.figma.com/design/UbndheXZjjzAloGIBkWKPp), node
  minimalis `695:29871`. `get_design_context` per node anak lebih hemat daripada seluruh layar.
  Page **"App flows · 24 Nov 2026"** (`860:2`): semua alur sebagai layer biasa (data contoh), satu
  section per alur (1 Onboarding … 9 Leagues) plus **10 · Custom · updated 26 Nov**. Section 3
  · Workout masih memakai Custom lama. Generatornya HTML → `html_to_figma` (skrip sementara di
  scratchpad, tidak di repo). Artifact "Custom Flow": https://claude.ai/artifact/KqqALriUD83VByiTB8EsDZ
  (versi 24 Nov, sebelum menu Create workout dan editor baru).
- Page **"App flows · 1 Dec 2026"** (`1277:2`, RIV-74, versi 2 RIV-75): semua screen app saat ini sebagai
  layer editable, 57 screen. Disusun sebagai alur bercabang per tab (RIV-76): 1 Onboarding, 2 Home (hub
  ke Plan, Streak, Swap, Something different, Workout, Custom), 3 Library, 4 Leagues, 5 Profile &
  progress. Kotak kuning di screen = yang diklik; panah kuning berlabel ("Tap “Edit”") menuju screen
  tujuan. Section memakai mode Dark dari koleksi variabel "Rivalift / Color" (fill hasil impor terikat
  ke variabel itu; tanpa mode Dark latar screen jadi terang). Versi 2 dibangun dari kode SwiftUI:
  warna dari token `Theme.swift` (mis. teks sekunder `rgba(235,235,245,0.6)`, bukan putih 60%), glow
  `ScreenBackground` persis, dan layar yang bisa di-scroll menjadi satu frame panjang (Home 1866 pt,
  Active workout 2051, Settings 2175 …). Screenshot dari `RivaliftUITests/ScreenCaptureTests`
  (`TEST_RUNNER_CAPTURE_DIR=/path xcodebuild … test -only-testing:RivaliftUITests/ScreenCaptureTests`;
  tanpa variabel itu test di-skip) hanya dipakai untuk state dan data contoh. Generator HTML →
  `html_to_figma` ada di scratchpad, tidak di repo. Catatan impor:
  - `mask-image` CSS hilang saat impor. Progressive blur hero Home diganti setelah impor dengan layer
    blur PROGRESSIVE milik Figma (radius 0 → 40, mulai 43% tinggi foto) lewat `use_figma`.
  - Foto latihan: pakai HEIC transparan dari `Assets.xcassets/Exercises`, bukan JPG berlatar putih.
  - Teks rata tengah bisa tidak membungkus; cek teks yang keluar dari frame 402 pt setelah impor.
  - Safe area atas di screenshot iPhone 17 Pro 62 pt; nav bar inline 62–116.

## Notion

Workspace Plainthing Studio, teamspace "Rivalift App". Database **Issues**
`collection://d7ed16ef-0624-4b38-88d8-74de0aab8e00` dan **Updates**
`collection://b005560f-90aa-4c71-8522-0bbcbd2476e8`. Aturan: setiap pekerjaan jadi issue,
setiap langkah selesai jadi update.

Sesi 23 Nov tercatat: **RIV-51 … RIV-57** (Done, kolom Commit terisi), **RIV-58 … RIV-62** (Todo:
streak, Quick Workout, Figtree, PRD, push + PR; RIV-58, RIV-59, RIV-62 Done, RIV-60 Figtree Canceled), dua entri Updates 23 Nov, baris M3 di tabel
milestone hub, dan open decision soal aturan rest week.

Sesi 24–25 Nov: **RIV-63, RIV-64** (jadwal dan detail plan), **RIV-65** (Figma semua alur),
**RIV-66** (judul plan, `dac39a5`), **RIV-67** (Custom dan editor workout, beberapa commit), semua
Done, dengan entri Updates per langkah.

Sesi 26–30 Nov: **RIV-68** (Custom = routines, `518e003`), **RIV-69** (brief logo untuk graphic designer), **RIV-70** (Home baru dari Figma, `a58fc0c`).

Sesi 1–9 Des: **RIV-71 … RIV-84**, semua Done dengan commit dan entri Updates (lihat tabel
"Ringkasan sesi 1–9 Des"). Helper skrip Notion ada di scratchpad (tidak di repo): fungsi `log(...)`
membuat issue Done + entri Updates sekaligus.

**Akses:** konektor Notion di Claude masuk ke workspace pribadi, bukan Plainthing Studio. Pakai
REST API dengan token integration "Rivalift Claude" (workspace Plainthing Studio, akses ke hub
Rivalift) yang tersimpan di `~/.config/notion/rivalift_token` (izin 600, jangan ditampilkan).
Header `Notion-Version: 2025-09-03`, parent halaman baru `{"type": "data_source_id", ...}`.
Python bawaan python.org butuh `ssl.create_default_context(cafile="/etc/ssl/cert.pem")`.
Di zsh jangan pakai `path` sebagai nama variabel (itu PATH).
