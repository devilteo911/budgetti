# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run Commands

```bash
flutter pub get                              # Install dependencies
flutter pub run build_runner build           # Generate Drift ORM code (required after schema changes)
flutter run                                  # Run on connected device/emulator
flutter analyze                              # Lint
flutter test                                 # Run tests
flutter build apk / ios / web               # Production builds
python3 tool/make_logo.py                    # Redraw every icon and splash picture (Pillow)
dart run flutter_native_splash:create        # then regenerate the splash screen from them
```

After modifying `lib/core/database/database.dart`, always regenerate with `build_runner build` to update `database.g.dart`.

## Architecture

**Flutter app (Dart)** using feature-driven modular architecture:

- **State management**: Riverpod (`flutter_riverpod`) — all providers defined in `lib/core/providers/providers.dart`
- **Routing**: GoRouter with `StatefulShellRoute` for bottom navigation — configured in `lib/core/router/app_router.dart`
- **Database**: Drift ORM over SQLite for local persistence — schema in `lib/core/database/database.dart`, generated code in `database.g.dart`
- **Backend**: PocketBase for auth and cloud sync (`PocketBaseSyncService`; auth via `AuthService` + `AsyncAuthStore`)
- **Theme**: "Strumento" (redesign, spec #57), light/dark/system — `lib/core/theme/app_theme.dart` builds the `ThemeData` from the tokens in `lib/core/theme/strumento.dart` (`StrumentoTokens`, `StrumentoText`, Geist bundled in `assets/fonts`); the Nero AMOLED switch only turns the dark body pure black. Palettes, Monet and the glass skin are gone (a phone that had one stored reads brightness and AMOLED and ignores the rest). The old look is gone (#83): no `GoogleFonts` call, no `ledger_style.dart`, no palette code, `google_fonts` and its bundled Bricolage / JetBrains Mono / Manrope are out of the build, and no category or tag is drawn in a colour (`test/old_look_policy_test.dart` keeps it so). What lived on in `ledger_style` is in two places: `categoryIcon` (a category's glyph: the picker's own, else the name, else a neutral one) in `lib/core/constants/category_icons.dart`, and `categorySlot` (the stored colour slot a new category is given, the web's hash) in `lib/core/services/color_slots.dart`. The components of the *Componenti* board live in `lib/core/widgets/instrument/` (`Lamp`, `RoundKey`, `BarButton`, `InstrumentDisplay`, `InstrumentTile`, `TickRuler`, `InstrumentSegments`, `InstrumentHeader`, `Keypad`, `NotchKnob` and `JogWheel` (the dials, with `TickGlyph` and `KnobGlyph`, the little pictures of them on the date and split tiles); `InstrumentSwitch` (the 52×30 groove, 48 to touch; with no `onChanged` it is a picture of a state, the tile that holds it is what is touched); `Pressable` sinks them while held; `SheetHandle` and `ConfirmSheet` are the sheets' grip and question: it takes `figures` between the two, and the deed's `confirmTone`; `BarButtonTone.dark` is the main of two quiet choices, `InstrumentDisplay.title` the bold line under a figure; a `BarButton` label too long for the button shrinks instead of being cut with an ellipsis; `InstrumentNotice` is the card that says what is wrong, on the grey body: label and lamp, the thing in bold, why, an amber key and a quiet one; `InstrumentRow` the settings lists' row (14 / 12 type, `vertical` 8, 11 for the board's taller switch rows), a title and a line with a picture before and a thing after, `toggled` making it a switch row that the whole row turns (faded while it has no tap); `InstrumentHeader(back: false)` the root screen's head, with the title where it would be; a level `InstrumentTile`'s `height` is the board's at its text size and grows with a larger font). The bar at the bottom of the main screens is `BottomBar` (`scaffold_with_nav_bar.dart`): a flush strip, not the capsule the board shows as a specimen, because Home and Impostazioni draw it flush; a lamp on *Movimenti* says drafts wait. `DockMetrics` keeps its name: it is how far screens clear the bar. The status bar's icons follow the theme (`AppTheme.overlayBuilder`, the `MaterialApp.builder`): without it the full-screen date picker left them white on the light body

### Data flow

```
Drift SQLite + PocketBase (data layer)
  → Services (lib/core/services/) — business logic
    → Riverpod Providers (lib/core/providers/providers.dart) — state
      → Feature screens (lib/features/)
```

### Key directories

- `lib/core/services/` — FinanceService (main CRUD), BackupService, GoogleDriveService, OCRService, NotificationService, ImportService, PersistenceService
- `lib/core/widgets/` — Shared UI components; `instrument/` holds the Strumento kit
- `lib/features/` — Feature modules: auth, dashboard, transactions, budget, stats, settings, import, profile, home, piva
- `lib/models/` — Data models (Transaction, Account, Category, Tag, Budget, Installment) and `piva.dart`, the pure Partita IVA engine

### Feel: haptics and sound of the dials and sliders

`lib/core/feel.dart` is the one door: `Feel.scrub | detent | land | stop | coin` `.play({pitch})` is one vibration plus one
click, and no widget calls `HapticFeedback` any more. Meanings: **scrub** a mark of a scale passing under the finger,
**detent** a notch (the knob's, a day of the wheel, a segment's edge, a month), **land** a thumb or the ruler let go,
**stop** the end of the travel, **coin** the coin of the logo in its slot when the app opens. Each has its own minimum gap (`minGap`: 35 / 45 / 0 / 150 / 0 ms) so a quick finger is a
run of clicks, not one buzz. The study that chose it, with sources and what could not be verified, is
`docs/design/feedback/studio-vibrazioni-e-suoni.md` (monorepo).

- **Android** (`budgetti/feel`, `FeelPlayer.kt`, called from `MainActivity.kt`): the vibration is
  `ViewCompat.performHapticFeedback` with `HapticFeedbackConstantsCompat` (scrub `SEGMENT_FREQUENT_TICK`, detent
  `SEGMENT_TICK`, land `GESTURE_END`, stop and coin `VIRTUAL_KEY`; no permission, the phone's touch-feedback setting silences
  it, older phones get the Compat fallback). The click is a `SoundPool` of `res/raw/feel_*.wav` as
  `USAGE_ASSISTANCE_SONIFICATION`: `STREAM_SYSTEM` is aliased to the ring stream and affected by the ringer, so silent
  and vibrate mute it (read on the test phone: `dumpsys audio`, `ringer mode affected streams`), and
  `Settings.System.SOUND_EFFECTS_ENABLED` ("touch sounds") is read before every click, because a `SoundPool`
  does not apply it. **Tune a feeling in `hapticFor`** (Kotlin), a click in `tool/make_feel_sounds.py` (it writes the
  five WAVs, no licence, nothing downloaded), the order of `enum Feel` is the index both sides know.
- **No channel** (iOS, a test): `Feel` finds out at the first call (`MissingPluginException`) and stands in with Flutter's
  haptics (`selectionClick` / `lightImpact` / `mediumImpact`), no sound.
- **Settings.** Preferenze → *Vibrazione* and *Suoni* (`feel_haptics`, `feel_sounds`, both on by default,
  `feelSettingsProvider` keeps `Feel.haptics` / `Feel.sounds` in step and `BudgettiApp` watches it so a phone that turned
  them off starts quiet). They are the owner's own switches on top of the phone's.
- **What moves.** `InstrumentSegments` has a thumb (`thumbKey`): a finger carries it, every edge crossed chooses
  (`onChanged` is called then, not at lift) with a detent, past the ends it stops once, let go it lands; a tap slides it
  across (180 ms); each word is cut by the thumb's edges (a `ShaderMask`, only while it is between words). `MonthRuler`
  is a tape: the ticks run under the finger (right is back in time, 12 mm of finger a month at 450 dpi), each tick is a
  scrub, a month changes at 0.6 of its span (so turning back does not flutter) with a detent, the names and the dark
  tick glide to their places, at the present (or `piva`'s first year) the caller's refusal is noticed a frame later and
  becomes one stop. A quick flick that did not travel a month is still one step. `NotchKnob` swings its pointer with a
  small overshoot (`easeOutBack`), a click per notch a little higher for the higher ones, one stop against an end;
  `JogWheel` clicks a day, a week (quick finger) lands heavier, and stops once at today.
- **Tests.** `test/fixtures/feel_log.dart` (`FeelLog.start()`) records what the phone was asked and stands the clock
  still, so the rate limit does not eat a counted call; `feel_test.dart`, `month_ruler_test.dart` and the dials /
  segments suites assert feelings by name. The hardware is not testable: the device proof reads
  `adb shell dumpsys vibrator_manager` (each line says `performHapticFeedback(constant=N)` and the effect played) and
  `dumpsys audio`.
- **Ceilings.** The sounds were synthesised, not heard by the author: judge them on the phone. Effects on the test
  phone (Android 16) last ~190 ms in the HAL and a new one cancels the ongoing (`cancelled_superseded`), so the gaps
  are a starting point, not a measure. No inertia on release (the wheel and the ruler stop where the finger lifts), no
  sound on iOS.

### Logo, icons and the opening

The logo is a coin going into its slot, which reads as the *b* of budgetti. Its numbers (units of Android's 108 × 108
icon grid) are in **two places, change one, change both**: `tool/make_logo.py`, which draws every icon and splash picture
(no PNG is edited by hand), and `LaunchCoinPainter` (`lib/core/widgets/launch_coin.dart`), which moves it. The mark sits
2.5 units right of the centre of its box on purpose (the slot is heavier than the coin).

- **Two icons.** `<activity>` has the launcher's `ic_launcher`; `<application>` has `ic_app`, the same mark at 0.76, which
  Android 16 draws in colour in a notification's small circle (seen on the test phone). `ic_notification` is the one-colour
  glyph of the status bar and of older phones. It is named only from Dart, so `res/raw/keep.xml` keeps it: **without it a
  release build drops it and the app stops on its splash** (`NotificationService.init` throws before `runApp`); a debug
  build does not show it, so try a release one after touching a resource that only Dart names.
- **The opening.** Android shows the mark on the body colour (light and dark, `flutter_native_splash.yaml`), `MainActivity`
  removes that picture at once instead of letting it fade, and `LaunchCoin` (in the `MaterialApp.builder`) goes on from the
  same picture: the coin goes in (`Feel.coin`), the slot thins into the "oggi" line of the Home's ruler
  (`TickRuler.markerKey`; it waits up to 0.4 s for a Home still reading its budget), the app comes through and the amber key rises
  (`LaunchCoin.keyRise`, read by `BottomBar`). One second over an app that loads and takes touches underneath. No ruler on the
  screen in front: the slot fades. Animations off: none of it. The colours start from the *system's* brightness, as
  Android's picture does, and end in the app's. Before Android 15 the mark may sit a few px off (not tried).

### Database schema (Drift)

Tables: Categories, Tags, Accounts, Transactions, Budgets, Installments, PivaProfiles, PivaPayments. All synced tables have `userId`, `isDeleted` (soft delete), and `lastUpdated` (sync tracking) fields. `Transactions` also carries `othersShare` (REAL, `0` = not shared) and `reimbursesId` (nullable text), see "Shared expenses". Schema 23: `Transactions.taxCommitmentId` (nullable text) and `PivaProfiles.fundYear` / `under35`, see "Partita IVA". Schema 22: `Installments` carries `downPayment` and `schedule`, see "Installment plans".

**Cross-isolate writes.** Drift only notifies streams about writes made in their
own isolate, and the `workmanager` tasks (bank capture, PocketBase sync) run in
a separate one — their rows land in SQLite but no `watch()` in the UI isolate
hears about them, so a warm resume shows pre-background state. `main()` covers
this with an `AppLifecycleListener` that calls `markTablesUpdated(db.allTables)`
on resume; any new background writer is already covered by it.

**The signed-in user reaches every provider.** `authStateProvider` emits the
PocketBase user id (`null` on logout), not `void`: Riverpod 3 drops an update
equal to the previous one, so with `void` a login after a logout — a pre-login
401 logs out an empty store — went unseen, and `currentUserIdProvider`,
`financeServiceProvider` and the sync service kept the pre-login id and stamped
every pulled row with an owner that each query then filters out (the ledger read
empty after the first restart). `PocketBaseSyncService.sync()` returns at once
when the client holds no user, so a fresh install never probes: the probe would
401 and the 401 listener would log out a store that holds nothing. An expired
session still has its record, so it still reaches the probe and its 401 still
offers re-login. An install hit before the fix keeps those rows under the old id
until Settings → Integrations → Pull everything, whose full pull restamps them
with the current user (a push never rewrites a row's `userId`).

### Installment plans

`Installments` stores a purchase paid in rates: total, rate count, the date of the
*first* rate, a `downPayment` (`0` = none) and a `schedule` (`RateScheduleConverter`;
empty = equal monthly rates on total less the down payment, otherwise the rates typed
by hand, which `installmentCount` / `startDate` then follow). Everything else — rates
paid, still owed, next due date, active/settled — is derived in
`models/installment.dart` from **one list of `rates`** and today's date, so there is no
per-rate row, no generated transactions (bank capture already posts the real charges)
and no monthly bookkeeping. There is no single "amount per rate": read `nextAmount`
(the next one, the last once settled). `paymentCount` / `duePayments` are the rates plus
the down payment, which is a ledger movement to link like any other. `web/src/finance.ts
installmentStatus` is the mirror; keep the two in step, both are tested
(`test/installment_test.dart`, `web/src/finance.test.ts`).

Sync: a pulled record with no `downPayment` key (a server before `1751000015`) leaves
the local values; a push the server answered without the column keeps the row ahead of
the push cursor (`_planFieldsDropped`), so it goes up again once the server is migrated;
a NULL `schedule` is left out and `[]` clears it; and one sync re-pulls `installments`
from epoch (`pb_installments_repulled`), because the migration does not touch `updated`.
Screen:
`/installments`, reached from the Home's *Rate* key and from the rata rows of *In arrivo*.

**Rate** (`installments_screen.dart`, the *KitRate* board): the display is *Ancora da pagare* (the
sum of `remainingAmount` of the active plans) with "185,80 € al mese, 2 piani attivi." ("Prossime rate
…" once a plan by hand is among them: they need not be monthly; the Budget screen's row says the same); the white sheet
lists *Attivi* then *Estinti*, a row each: the name, "95,80 l'11 gen" (the rate and the next due day;
`elidesArticle` in `lib/core/plan_rules.dart` picks *l'* for 8 and 11), the tick strip of the page's
plan card (`RataTicksBar` over `rataTicks`: tall dark = tied to a movement, outline = paid with none,
short pale = to come), "7/24 pagate, 6 collegate" and "restano 1.628,60". A settled plan is faded and
says "Estinto". No lamp anywhere: a rate with no movement is a thing to link, never a decision. A swipe
to the left asks in a `ConfirmSheet` before `deleteInstallment`. The + key and a row open `PlanScreen`
(`plan_screen.dart`), a full-screen route (the cross, not a back key) guarded by `DiscardGuard`:
*Nuovo piano* has the display of the monthly rate (`planPreview`, pure, in `plan_rules.dart`: the
figure and "12 rate da 90,00 €, l'ultima a novembre 2027." follow what is typed) over stacked tiles
(*Per cosa è*, *Totale* beside *Acconto*, *Rate* with the − + keys, *Prima rata il*, the *Rate a mano*
switch, the optional *Categoria* of expense and *Conto*). The switch replaces the first date with a date
and an amount per rate, seeded with the equal split, and a line under them says what is still to assign:
it saves only when that is zero (`scheduleGapCents`). A count retyped digit by digit never drops a typed
row. *Modifica piano* is a two-column grid with no display and, below, the linked payments
(unlink, *Collega* over `showChoiceSheet`, the dashed mark when a rate that fell due has no movement).
A refusal sits on its tile, a failed save is said in a toast and the screen stays. Choosing from a list
is `showChoiceSheet` (`instrument/choice_sheet.dart`, rows are `ChoiceRow`, shared with the page's pickers).

A real charge is tied to a plan by `transactions.installmentId` (nullable, no
FK — sync delivers rows in any order, so a dangling id just reads as unlinked).
Set it from the transaction editor's INSTALLMENT row or from the plan screen's
linked-payments list (*Modifica piano*). The links are evidence, not arithmetic: they never change
what the plan says you owe, they only expose a rate nobody recorded.

### Shared expenses

An expense paid for others too (a 100 € dinner of which the others owe 75) counts
only the owner's part everywhere it is analysed; the money that comes back is not
income. Two columns on `Transactions` (schema 21), no table:

- `othersShare` — euros the others owe, `0` = not shared, never negative, never
  above `|amount|`. Only on an expense (`type == 'expense'`), `0` on every other type.
- `reimbursesId` — the id of the shared expense an income pays back. Plain text,
  no FK, like `installmentId` (rows arrive from sync in any order). Only on an
  income with `amount > 0`; `''` and null both mean none, read with `isNotEmpty`.

**Invariants live where every write converges**: `FinanceService.addTransaction` /
`updateTransaction` write both columns through one helper (`clampShare` on an
expense, `0` / null on the wrong type), so the editors, the page of a
transaction (every tile there re-types the row through `copyWith`) and the review-inbox
approval cannot break them. The backup import normalises the keys before the
generated `fromJson` (absent, the web's `0` / `null`, or the app's own export all
read), and the push clamps once more for a row written before the writes did. The
server rejects a negative share, which would dead-letter the row. `linkReimbursement`
is the one single-column write of the link (bumps `lastUpdated`): the shared sheet's
Unlink and Attach call it at once, while the income's PAYS BACK picker only sets the
form's `_reimbursesId` and saves with the row. The editor holds `othersShare` and
`reimbursesId` as state seeded from the row being edited and writes them back in
`_submit`, so editing a description on the phone cannot erase a split marked on the web.

**What follows a write lives there too.** `addTransaction`, `updateTransaction`,
`deleteTransactions` and `addTransactions` (the CSV import: one DB transaction, one
check per category, one sync) start the follow-up themselves, `afterTransactionWrite(s)`:
the budget check, then the Google Sheets sync (a delete checks no budget). It is started,
never awaited, and its failures are logged: the write returns once the row is saved, and
a test waits on `followUpsDone`. `followUp: false` is the plain write, for the Sheets
sync's own imports and deletes (or a sync would start a sync) and for the draft booking,
which follows up once after its DB transaction commits. The PocketBase sync, the backup
restore and the background isolate are **not** callers: they write elsewhere, or build
the service without the two collaborators. The write also refuses a transfer into its
own account; the screens say it first (`txPleaseSelectOtherWallet`). A list that is a
live query (`accountsProvider`, `transactionsProvider`, the budgets) is **not** refreshed
by hand after a write. Approving a draft goes through `PendingTransactionService.tryApprove`,
which answers what it still needs or how it ended (`ApprovalStatus`; `booked` is the only
one that reached the ledger, with the `Approval.transaction`) and holds the refusal to
book a foreign-currency draft with its parsed figure.

**The rule** is in `lib/core/finance_math.dart`, the mirror of `web/src/finance.ts`
(**change one, change both**): `ownShare(t)`, `ownView(txns)`, `receivable(expense,
txns)`, `splitShare` (the editor's "split in N", never stored) and `clampShare`.
`test/finance_math_test.dart` (group `shared expenses (mirror: web/src/finance.test.ts)`)
ports the web's cases 1–12 under the same names and figures to the cent; the web
quantities with no Dart twin are noted under each case ("web only, not ported").
`dashboardStats: totals at the own share, recent rows raw` is not in the web suite.
`ownShare` of a fully paid-back expense is `0.0`, never `-0.0` (it would format
"-0,00"), and `_round2` here is the twin of `piva.dart`'s (JavaScript rounding).

**Own or raw.** Own (through `ownView`, applied **once**, on a raw list — the copy
keeps `othersShare`, so a second pass would read a −25 row that still carries 75 as
0): the Home's budget ruler, the old dashboard totals, budgets, stats,
charts, the category screen's totals / trend / budget **and its rows** (the board
shows the owner's part, "tua parte"), the budget alert, and the
Partita IVA income. Raw: balances (the 100 € left, the 75 € came back), every row
list (the ledger), search by
amount, the colour slots, the Sheets export and the import preview. Details:

- `dashboardStats` takes the raw list and splits it itself: the totals loop over
  `ownView(transactions)`, `recentTransactions` stays `transactions.take(n)` (no screen
  shows it since the Home dropped its recent list: a dead field, left with its mirrored tests).
- Movimenti's `watchTotals` is the rule in SQL (it cannot call Dart): income
  skips `COALESCE(reimburses_id, '') != ''`, expense is
  `MAX(0, ROUND(-amount - others_share, 2))`; `count` stays a count of rows (all of
  them, transfers too, and an incoming transfer leg under its destination account, the
  list's own account rule: it is what the list shows and what the filter sheet's button
  promises), `expenseCount` the expenses
  without transfers, which is what the search's "on average X per expense" divides by.
- `pivaIncome` leaves out any row with a `reimbursesId`: a reimbursement is never
  compensi, even when its expense is gone (`_pivaIncomeQuery` stays unfiltered:
  the engine is the one filter, as on the web).
- A reimbursement whose expense does not exist (dangling id) still never counts
  as income.

**`ownView` is window-safe, `receivable` is not.** `ownView` depends only on each
row, so the 12-month `transactionsProvider` and the window of
`statsRowsProvider` can feed it. `receivable` must see every
reimbursement of an expense, however old: it reads `watchShareRelevant()` (the
rows with `others_share > 0` or a non-empty `reimburses_id`, raw, no date window),
through `shareTransactionsProvider`. `receivablesProvider` (expense id →
`Receivable`: owed / received / outstanding) and `toReceiveProvider` (the shared
expenses with money outstanding, newest first, and the total still owed in whole
cents — an over-paid one never lowers it) are what the row badges and the
Home's Da ricevere key read.

**The screens.** The English wording is the web's (`web/src/components`, #15), word
for word; Italian is the app's own. Every text of a share comes from two builders
in `features/transactions/widgets/receivable_badge.dart`, `receivableBadge` and
`reimbursementMarker` (plus their `…Short` forms), with the web's half-cent
thresholds (`stillOwed`: settled under 0.005, still owed from 0.005, over-paid
from −0.005); rows and the editor call them.

- **Editor.** The old modal editor (`add_transaction_modal.dart`, its SHARED and PAYS BACK rows, its "Attach" sheet) is gone (#83): Aggiungi (below) holds the split and the link of a new row, the page of a transaction (*Dettaglio*) those of a saved one, *Rimborsi* included.
- **Ledger rows.** `shareTag` reads a row's badge or marker from
  `receivablesProvider`: "€75.00 to receive · €25.00 received", "settled",
  "received €5.00 more", "pays back", "pays back · expense missing" ("missing" is
  "the id is not among the shared expenses", so a share lowered to 0 reads missing
  too — the web looks the id up in the whole ledger). `TransactionLedgerItem`
  (exactly `kLedgerRowHeight`, hairline included) draws it through
  `ShareTagLine`, which falls back to the web's short form ("€50.00 due", "+€5.00",
  "← pays back", "← missing" — a plain arrow: Android draws the web's "↩" as a colour
  emoji, even with U+FE0E) when the full text does not fit; the full text is
  always the accessibility label. Badges read `receivablesProvider`, never the windowed list.
- **Modifica** (`edit_transaction_screen.dart`, opened by touching the page's display: amount, note and kind)
  refuses to lower a shared expense below what the others owe (`txShareTooMuch`, on its display), as the web
  does, instead of letting `updateTransaction` clamp the share down silently.
- **The Home's Da ricevere key** shows `toReceiveProvider.total` ("niente" at 0) and opens
  `/to-receive`; it never lights its lamp (a receivable is expected, not a decision).
- **Da ricevere** (`to_receive_screen.dart`, route `/to-receive`, top-level like `/installments`): the display
  is *Ti devono* + the total + "Su N spese condivise.", the white sheet a row per shared expense still owed
  (`toReceiveProvider`, newest first; a settled or over-paid one is not there). A row is its name and what is
  missing, "13 dicembre. 43,00 dovuti, niente ricevuto." (or "…, 86,00 ricevuti."), a box bar of the others' share
  (what came back filled, what is missing hollow, from `shareParts`), *Collega* (`showLinkReimbursementSheet`
  over the 12-month ledger, then `linkReimbursement`, said in a toast) and *Rinuncia al resto*
  (`showGiveUpSheet`, then `writeOffShare` as an ordinary update, only once the raw rows are loaded). Touching
  the row opens the expense on its page. Nothing owed: a zero and "Niente da ricevere". The toast is
  `instrumentToast` (`instrument/toast.dart`, shared with the review inbox).

### The Home

`HomeBody` (`features/dashboard/widgets/home_body.dart`, shown by `DashboardScreen`) is
the Home board: the balance, this month's budget as a day ruler with its pace line,
four round keys (Da rivedere, Partita IVA, Rate, Da ricevere) and the *In arrivo* panel.
**Every number comes from a pure rule in `lib/core/home_rules.dart`** (`today` injected,
`test/home_rules_test.dart`): `lampLit` (a lamp only for drafts to review, an official
Partita IVA deadline within `lampWindowDays` = 7 or overdue, a budget over 100%, an error
to fix — never for rates or receivables; an estimate and a deadline of 0 € never light
it), `upcoming` (the unpaid deadlines with a day and an amount, plus the next rata of each
active plan, earliest first, at most three), `pivaKeyState`, `budgetPace` and
`deadlineWhen`. The widget draws; it decides nothing. The ruler is `TickRuler(weekly:
true)`: 1 px ticks, a longer one each seventh, "today" a 2 px line at `day / days`, the
bar dark up to the even pace and orange beyond it. The whole budget block is a link to `/budgets` (with no budget set, the line *Imposta i budget* is). The title row keeps the right-hand words at their own width and lets the month give way, so "118 € oltre il budget" beside the lamp never cuts "dicembre". The layout was matched to `Home.png`
to the pixel on a 390 dp phone (ink rows measured on both: the balance, the ruler, the
keys, the panel and its rows agree within 2 px); the keys sit on a 10 px margin, the
text on 26. A lit key reads its state in ink, a calm one in grey.

### Movimenti

The list screen (`transactions_screen.dart`) is the Movimenti board: a grey head
(title, account, filter key, search field, a month ruler, the net as a figure and one
line under it) and the list as a white sheet laid under it. The sheet is the
Scaffold's own surface and the head is the grey body laid over it, so no two boxes of
the sheet meet at a fractional pixel (a seam showed on the phone otherwise).

- **The period is a month.** It opens on the current month; the ruler
  (`month_ruler.dart`: 25 ticks, five names, the chosen one heavier) steps it by tap or
  by pulling it like a tape (see *Feel*). The rules are pure, in `models/period.dart`: `monthRange` (the end of a month
  is never after today), `monthOf` (the month a range is, or null), `stepMonth`,
  `rulerMonths`, `defaultFilterRange` (the current month so far: it was year-to-date).
  A category/tag filter or a range that is not a month turns the ruler into **chips**
  (dark pills, × to take one off; the period chip's × goes to *all time*, and *all
  time*'s to this month).
- **Own share in the figure, raw in the rows.** The net and the line under it come from
  `filteredTotalsProvider` (`watchTotals`, own share); the rows and the day headers
  (`lib/core/movimenti_rules.dart`: `dayGroups`, `monthGroups`, `dayKind`) stay raw. A day
  header is the plain sum of the rows under it, as the board has it ("Ieri −189,00" over
  a −60 and a −129 dinner of which 86 is the owner's): a header that did not equal its
  rows would read as an error, and the own share is the period figure's rule. A day cut
  by pagination shows the sum of the rows loaded so far (`ponytail:`).
- **Search** narrows the list and rewrites the line: "N movimenti trovati, in media X €
  a spesa". A search or a non-month period groups the rows by *month* (the date goes in
  the sub-line), otherwise by day (Oggi / Ieri / Venerdì 11).
- **States.** Empty: "Niente in questo periodo" + the add button (search and ruler stay:
  they are the way out), the figure is dashes; loading: the list-shaped skeleton and a
  bar where the figure goes.
- **Left out on purpose.** *In arrivo* (the board's collapsed row of upcoming charges):
  the app has no scheduled transactions, so no source; the rate sub-line ("Rata 7 di
  24", #73); the counter-party's name in the share line ("Luca deve restituire 43 €":
  no such data, the row keeps the existing share tag). The review banner moved to the
  bottom bar's lamp and the Home key.
- `figure.dart` (`lib/core/widgets/instrument/`) is the big-figure component the Home
  shares: sign first, then the currency (English) before the whole part, the cents small.
- **Filters** (`movimenti_filter_sheet.dart`): a sheet with the period presets, the
  categories and the tags as plain chips (no category or tag colour). Every chip applies at
  once, and the amber button says "Mostra N movimenti" with N = `filteredTotalsProvider.count`,
  the very query the list runs. The presets are pure, in `models/period.dart`
  (`PeriodPreset.range`, each ending at the end of today; `presetOf` reads a range back as a
  preset, by calendar days; `pickerBounds` pulls the range into the date picker's bounds so
  *Scegli date* can never assert). *Azzera tutto* is back to the current month, no category,
  no tag (`reset`, not "all time").
- **Selection**: the rows selected live in `transactionSelectionProvider` (not in the screen:
  the shell hides its bottom bar while there is one, `bottomBarShown`, only on Movimenti's
  branch). A long press starts it, a tap toggles; the head becomes the cross and "N selezionati"
  (`SelectionHeader`), and `SelectionBar` (*Seleziona tutto* / *Elimina*) takes the dock's place.
  Back ends the selection before it clears a search; the shell holds a `PopScope` of its own
  (`movimentiHoldsBackProvider`) so the app's root navigator keeps reporting "this route
  handles Back" after a sheet closes over the tab (the last report wins, and Back left the
  app). *Seleziona tutto* is the rows loaded so far, a page at a time (`ponytail:`). There is no edit action: a row is edited
  from its page. *Elimina* asks first, in a `ConfirmSheet` (`instrument/confirm_sheet.dart`,
  reused by the states sweep): "Eliminare N movimenti?", the first three names and what they
  add up to as the rows read (`deleteSummary`); *Annulla* or a swipe away deletes nothing.
- On a sheet the quiet key and the chips take `StrumentoTokens.sheetTile` (the ink a
  seventh of the way in), not `tile`, which on the dark sheet is the sheet itself.
  `BarButton(wide: true)` is the sheet's full-width button, 56 high in all tones;
  `onSheet: true` gives the secondary one the sheet's step.

### Aggiungi

`add_transaction_screen.dart` is the Aggiungi board (`Aggiungi3.png`, `Comandi.png`): a full-screen route opened by
`openAddTransaction` over everything, the bottom bar included (the add key, Movimenti's empty state, the twist that
scans, the inbox's *Compila a mano*). From top to bottom: the cross and the Spesa / Entrata / Giroconto switch, the
display (the day, the amount at 72 with the amber caret, the currency, a hairline and one line of caption: a refusal, or
"Da Esselunga spendi in media 53 € a volta" once the ledger has two of that merchant), the five fields and the keypad.

- **The rules are pure**, `lib/core/add_rules.dart` (`test/add_rules_test.dart`): `pressAmountKey` (what a key does to the
  typed text: always a dot inside, two decimals and seven whole digits at most, a lone `0` is replaced, back down to
  nothing), `amountOf`, `amountEntryText`, `tileDate` (Oggi / Ieri / `9 dic`) and `typicalSpend` (the mean own share of
  the same merchant, case and edge spaces ignored, null under two times). The screen swaps its language's separator in to
  show the text; an income reads `+43,00`, an expense and a transfer carry no sign.
- **The keypad only reports keys** (`instrument/keypad.dart`: a digit, `'.'`, `'back'`; scan and Salva are their own
  callbacks, Salva off while a save is on its way). Widths come from one four-column unit, never flex ratios (the gaps would go
  to the wider keys): 0 is two keys and a gap wide, Salva two keys tall.
- **A field with more to choose puts its panel where the keypad was** (`widgets/add_panels.dart`: the category grid, the
  account list, 300 high). Touching the same field again closes it; touching another swaps; **choosing closes it** (the
  board only says "or Fatto", the way out of the date and split panels, which have no choice to make). The description's keyboard takes the keypad's
  place too, keyed on the keyboard being up (Back closes the keyboard and leaves the field focused).
- **Defaults are read, not stored.** The account in use is the chosen one else the default (`_accountOf`), the category the
  chosen one if it is still of this kind else the one used last (`_categoryOf`): a list that loads after the screen opened
  still fills the tiles, and a draft's dead category is defaulted instead of saved.
- **A refusal sits where the value goes**: the amount on the display, the description, the account and the destination in
  their tile (`InstrumentTile.error`, in the lamp colour); it goes away at the next touch of that field.
- **After a save** the page of the new transaction opens on its own (`pushReplacement`, over the bottom bar like the add screen). A draft's `onSave` (the inbox's *Compila a mano*) pops with the snackbar instead.
- **The date and the split are dials** (`instrument/dials.dart`, panels in `widgets/add_panels.dart`).
  *Data* opens a jog wheel with no end of travel: a finger turning round it moves the day a notch per 6° (clockwise is back
  in time, the days run past the orange index), a week at a time once it is quicker than 360°/s (`wheelDays`); it stops at
  today, which it reaches as it is, and at 2020 (`shiftDay`, calendar days, the time of day kept); *Oggi* snaps back.
  *Dividi* opens a knob of eight notches on three quarters of a turn (`splitAngle` / `splitCountAt`: a finger on the rim
  sets the notch it is at), *Di cui offro* beside it (0 … N−1, `clampOffered`) and *Ho anticipato tutto*. **The split is
  never stored as a number**: the screen keeps (people, offered, all) and `othersShareOf`, which is `splitShare` / the
  clamped whole amount of `finance_math.dart` (no second implementation), is read where the display says it and where the
  row is saved, so an amount typed after the knob is still shared. An income has *Restituisce* in the same place: a panel of
  the shared expenses (newest first, with what is still owed, `shareTransactionsProvider`), "Non è un rimborso" at the top;
  picking one fills a blank amount with what is owed. **Linked, an income takes the board's layout** (the account where
  the category was; a reimbursement counts for nothing, so it has no category to choose); unlinked it keeps its category,
  which Partita IVA income and the stats read. A split belongs to an expense and a link to an income: switching the kind
  drops them (touching the kind already chosen drops nothing). The dials read raw pointer events (a pan waits for the finger
  to travel first, and a dial answers from the first touch) and freeze the page's scroll while open; each is also a slider for
  a screen reader (up / down), the one non-gesture way to set them. The middle of a face is dead to a finger (the angle
  swings there), a finger sliding round the knob's unused quarter stays on the end it came from, and the display says "moved
  to…" only once the wheel has moved the day.
- **Left for the tickets after it, on purpose.** The rata, tags and the write-off are not in this flow: they are set from
  the page (below).
- `confirmDiscard` (every `DiscardGuard`) now asks in a `ConfirmSheet`: "Scartare le modifiche?", *Continua* /
  *Scarta*. `InstrumentTile` gained `height` (a level row: label at the top, value at the foot; `caption` a second line under the value, `placeholder` the soft empty value, `flagged` the lamp outline while a message stands elsewhere, `valueStyle` / `inset` for a larger value or a narrower tile, `inert` a fact that is not to be changed, not faded like an unavailable tile; `InstrumentDisplay.captionAlert` says the caption in the lamp colour, `DescriptionTile.hint` the field's own placeholder) and `leading` (the category's
  icon on a disc where the label would be, while its panel is closed) and `adornment` (a small picture at the label's end:
  the date's ticks, the split's knob, the link disc).

### Dettaglio (the page of a transaction)

`transaction_detail_screen.dart` is a pager of `TransactionPage` (`widgets/transaction_page.dart`, the `Dettaglio.png`
board): a swipe or the keys at the foot turn to the previous / next row of the list it was opened from, "2 di 41" between
them (`PagerRow`). It opens over the bottom bar (the root navigator), like Aggiungi. The pager holds its own copy of the
rows: a page that writes hands the saved row back (`onTransactionUpdated`), so the tiles follow without waiting for a
stream. **Every tile changes the value and saves at once** (`updateTransaction`; a refusal or a failed write is said in a
snackbar: a transfer into its own account, an error); the category, account and destination panels are the ones of Aggiungi
and close on a choice, the date and the split are dials that save on *Fatto* (and write nothing if left as they were).
The page keeps the pager from turning while a dial is open (`pagingLocked`).
**The pager's copy is stale by nature**, so a save reads the columns that other pages write
(the share, the reimbursement link, the plan) live from `shareTransactionsProvider` and
`installmentTransactionsProvider` (`_tx`): a link made on the expense's page is not undone by the income's
own category change, and the other way round. *Dividi* writes only what the knob was turned to (a share typed by hand
reads "Altri …" and survives *Fatto*), and *Rinuncia* waits for the reimbursements to be loaded.

- **The rules are pure**, `lib/core/detail_rules.dart` (`test/detail_rules_test.dart`): `shareParts` (the three parts of
  the bar: own / received / missing, and the surplus kept apart), `reimbursementCandidates` (the free incomes of the
  12-month ledger, newest first, the one with the exact outstanding cents preselected), `rataTicks`, `inferSplit` (the
  knob's best guess of how a stored share was split, null for a share typed by hand) and `giveUpPreview`.
- **A shared expense** is the superset page: the display carries the bar (*Tua parte* filled, *Ricevuti* mid grey,
  *Mancano* **an outline, never orange**) and its legend, the figures from `receivable(expense, shareTransactionsProvider)`
  on the raw, unwindowed list. Under the tiles, *Rimborsi* lists the incomes linked to it, each with an unlink key (it
  writes through `linkReimbursement` at once and says so with *Annulla*, which links again); *Collega* opens the sheet of
  free incomes (`showLinkReimbursementSheet`), and *Rinuncia al resto* — offered only while something is still owed —
  shows what it changes (*La tua parte* → *Diventa*) and writes `writeOffShare` as an ordinary update. A reimbursement
  surplus is one neutral line (`receivableBadge`), never a segment and never income. The board's compact variant omits the
  Conto / Data / Tag the page shows for every expense, so the foot of a shared page (Rata, the pager) is a scroll away at 384 dp.
  The bar's segments take the bar's height (`CrossAxisAlignment.stretch`): a child-less box in a `Row` is laid out at no height at all.
- **An income that pays an expense back** keeps its figure signed but says "Un rimborso non conta come entrata."; its
  *Rimborsa* tile names the expense, what has come back of it and a bar, and opens it. A link to an expense that is gone
  still reads so, and is still not income. An income that pays nothing back has the tile *Rimborsa — No*, which opens the
  shared expenses to link one. The link disc of a linked income opens the same choice, whose first row (*Non è un rimborso*)
  takes the link off; a dangling link's tile does it too (its expense cannot be opened).
- **A giroconto** has *Da* / *A* tiles with their balance and a swap key between them; its date tile is full width.
- **The rata**: a row *Rata — Non è una rata* opens the plans; linked, it becomes the plan card (*N di M pagate, K
  collegate a un movimento*, one tick a rate: tall and dark when tied to a movement, an outline when the calendar says it
  is paid with no movement, short and pale to come; the counts are live from `installmentTransactionsProvider`) with
  *Apri il piano* (`/installments`) and *Scollega*. A down payment adds one tick and reads *Acconto + …*. Tags are plain chips (no colour) that toggle at once.
- **No lamp.** The display's dot is never lit here (`InstrumentDisplay.lamp` stays false).
- **Data the model does not have.** The display's first line is the account's name: a transaction does not remember
  whether it came from a notification or an e-mail, so the board's "dalla notifica" is not drawn. *Dividi* reads the
  split back with `inferSplit` ("In 5, offri 1"); a share typed by hand reads "Altri 129,00 €".
- **Modifica** takes the display, the note tile and the keypad of Aggiungi (`widgets/add_parts.dart` holds what the two
  share: `AddDisplay`, `DescriptionTile`, the discs). A giroconto cannot change kind (it needs the two accounts the page
  has tiles for) and no other row becomes one, so the switch offers *Spesa* and *Entrata*; turning one into the other
  flips the sign and takes the first category of the new kind (the page's Categoria tile is a touch away); a shared expense
  and a reimbursement keep theirs (the switch is not drawn: it would drop the split or the link without a word), and a rata
  does not follow a row into an income. The scan key's slot stays empty (`Keypad.showScan`). It saves itself and hands the written row back.

### Da rivedere (the review inbox)

`email_inbox_screen.dart` (`EmailInboxScreen`, route `/review-inbox`, from the Home's key) is the *Da rivedere* board:
the drafts (`pendingTransactionsProvider`) then the messages the parser could not read (`skippedEmailsProvider`) are one
queue, shown **one at a time on a card** (`widgets/review_card.dart`) or as **a list** (header key / segments). Behaviour
of capture and approval is the service's and unchanged; the screen only decides what to ask.

- **The rules are pure**, `lib/core/review_rules.dart` (`test/review_rules_test.dart`): `draftNeed` (what a draft still needs,
  in this order: unreadable > duplicate > foreign > kind > none; the **lamp is lit for anything but none**), `compareRows`
  (the four rows of the table: name by words, day by calendar day, amount by the cent never by sign, account by id),
  `draftTitle` (the merchant without the " · 12,50 USD" suffix), `rawQuote` (the push without its app name;
  null for a Widiba greeting and a statement row).
- **Five card states**, all on the same display (label "Revolut, oggi alle 13:12", the figure at 72, the merchant, a hairline
  and a line): *ready* (four tiles of Aggiungi — Categoria, Conto, Data, Dividi — whose panels replace the tiles;
  `Approva` books with `tryApprove(accountId, date, othersShare, tags)`), *suspected duplicate* (table "Dal messaggio" / "Già nel
  conto", a dot beside the rows that differ; *No, è diversa* lifts the flag, *Sì, è la stessa* rejects), *undecided bank
  transfer* (two big choices; a giroconto asks "Verso quale conto" among the other accounts and the button reads
  *Approva giro*), *foreign currency* (the euro estimate in the display with the amber caret, the **Keypad** below with the
  scan slot saying *Ignora*, `euroAmount` booked), *unreadable* (the text received, selectable, *Copia*; the primary is
  *Compila a mano*, which opens Aggiungi prefilled — there is no booking without an amount). A foreign draft's estimate comes
  through `euroEstimatorProvider` (a provider so tests need no network); offline the display is empty and the caption asks for it.
- **Tags are on the card** (the owner asked, 2026-12-21: they could only be set from the movement's page, after
  approving). Every state that books from the card (ready, undecided transfer, foreign currency) has a *Tag* tile
  (`ReviewKeys.tags`; full width, or beside the date on an income) that opens `TagPanel` as *Categoria* opens its grid
  (the owner's word: tap and it expands, not chips always on show); several can be on, so *Fatto* closes it. No tile
  when there are no tags. They travel with the approval (`ApproveArgs.tags`), are not stored on the draft (lost with
  the page, like the date and the split), and the list's keys book without them. A transfer that takes an income over
  keeps that income's tags beside its own.
- **Where the draft stands** ("1 di 3") is on the display, at the end of the label's line, **where the lamp's dot was**
  (`InstrumentDisplay.counter`: calm, the count alone; a draft that asks something keeps its orange dot beside it). There
  is no strip of ticks and no row of its own: the board draws ticks and the count at the foot, the owner asked for the
  room back (a decision, 2026-12-16). Turning to the next draft is a swipe across the card, jumping to one is the list (header key); `TickStrip` lives on only in
  the all-clear screen. **The foot clears the gesture bar**: `sheetBottomPadding` (the inset, never under 16) under the
  buttons, the keypad and the list's key, as Dettaglio's pager does, so Ignora / Approva are not under the phone's
  pill. A toast keeps 14 over them: `reviewFootClearance(context)` is the rest of that padding plus 70, because a
  floating snackbar is lifted by the inset already (test: `the foot and the gesture bar`, insets 0 / 24 / 48).
- **Annulla** (5 s snackbar, floating above the foot): ignoring restores the status it had (`restore`: `pending`, or `skipped`
  for an unread message), booking deletes the transaction and sets the draft pending again (`undoApproval`). **A booked
  giroconto has no Annulla**: `_creditLeg` may have taken an income already in the ledger over, deleting would lose it.
  The list's key and *Approva le N pronte* book the drafts as captured (what they cannot answer goes to the card); both toast
  with one Undo.
- **The card is not a swipe key.** Only *Approva* / *Ignora* decide (the board draws a drag, right to book and left to
  ignore, with nothing on the card to say so; the owner refused a gesture that moves money unseen, 2026-12-16): a
  finger across the display books and drops nothing. If the deciding gesture ever comes back it needs the card to show
  it (the card following the finger, the two verbs fading in), or it stays out. **A finger across the card turns to the
  next or previous draft** (the owner asked, 2026-12-21: the card could not be swiped, only the list scrolled): the screen
  holds the cards in a `PageView` (`_CardPager`, `ReviewKeys.pager`), the page that is on screen is the draft on the card
  (`_currentId`), so a draft that arrives ahead of it does not take its place, and whatever else moves the card (Annulla,
  a row of the list, the draft decided) restarts the pager on it instead of sliding across the others. **A dial
  (Data, Dividi) open on the card keeps it where it is**: the dials read raw pointers and cannot win the drag, so the
  card claims the horizontal drag with a no-op detector while one is open (`ReviewCard.build`; Dettaglio locks its pager
  by notifier, which would write in `dispose` here: a card can go while its dial is open, *Approva* is still there).
  A page you leave loses what was half typed on it (the euro of a foreign draft, an open panel).
- **The tally** of the empty screen (*Oggi hai registrato N movimenti e scartato M*) is in memory (`reviewTallyProvider`,
  midnight and app start reset it): a draft keeps no moment of its decision (`ponytail:`).
- **Left out of the board on purpose.** The pencil ("modifica e approva") and the compare sheet are gone: the tiles are the
  editor and the table is the compare. A foreign draft books from the keypad, not the edit sheet.

### Statistiche

`stats_screen.dart` is the Statistiche board (`Statistiche.png`, 8 states): the pinned head (title, the account
under it, which says "Dicembre, spese" once the controls have scrolled away; the round filter key, no lamp), the
*Mese / Anno* and *Spese / Entrate / Tutto* segments, a `MonthRuler` (months, or years in *Anno* through its
`nameOf` / `fullOf`) and a white sheet that reads the period. **Every number is a pure rule in
`lib/core/stats_rules.dart`** (`today` injected, `test/stats_rules_test.dart`, expectations worked out by hand
from the board's figures): `dailyAmounts` / `runningTotal` / `readingDay` / `daysLeft`, `projectedTotal` (the
pace to the month's end), `perDay`, `previousAt` / `changeVs` (the month before at the same date), `budgetLine`
(cents-safe, "on the limit" is under), `projectedOverBudget` (**the Previsto lamp**: expenses only, with a budget,
projection above it; income, net and a month with no budget never light it), `breakdown` (rows sorted by amount,
bars on one scale of the amounts and the budgets, the part beyond the budget apart), `untaggedSpend`, `trendOf`
(12 months of a category), `yearFlows` / `lossMonths` (a loss dot only under a month that is **closed**) and
`statsWindow` / `categoryWindow` (the rows to read). The widgets draw; they decide nothing.

- **Own share, once.** The screens watch `statsRowsProvider` (**raw** rows of a window and, if chosen, an
  account: `statsAccountProvider`, the subtitle's choice, its own, not Movimenti's) and apply `ownView` once;
  `statsForPeriod` / the rules read that list. The old `statsDataProvider`, `chartsDataProvider` and
  `periodTransactionsProvider` went in #83; the pure `statsForPeriod` / `chartSeries` stay, unread, with their tests.
- **Reading.** A bare figure on the sheet (`StatsReading`: label, the 46 figure with its small currency, a
  caption; dashes for no data, never a zero), not an `InstrumentDisplay`. Flow follows the scope: *Spese* is
  expenses (the budget line "Restano 1.216 € di budget per 17 giorni." and the Previsto tile, lit by the rule
  above), *Entrate* income (a reimbursement is never income), *Tutto* the net ("Entrate X, uscite Y."). A month that
  is over has no Previsto and says under / over the budget. The month budget is the sum of the category limits,
  as the Home's.
- **The finger on the chart** is raw pointer events (`Listener` plus no-op drag recognisers that win the arena
  over the page's scroll): the figure, the label ("Speso al 9 dicembre", *all'* for 8 and 11 through
  `elidesArticle`), the caption (what the month before was at that date) and the two tiles follow the day, the
  Previsto tile and the dotted pace stay (they are today's); lifting the finger gives the page back to today. A
  bar chart (*Al giorno*) takes the same path.
- **Where it went** (*Categorie / Tag*): icon disc, name, percent, amount and a bar on one scale; a tick at the
  budget, the part beyond it in the lamp's orange (month view only: a budget is a month's). Tags take the tag
  icon and no budget; the note says what has none. **No category or tag colour is drawn anywhere** (the charts
  use the ink, the soft grey and the lamp). A category opens its own page through the *root* navigator, so the
  bottom bar stays behind it, as the board has it.
- **Anno**: the net of the year, the mirrored bars (income grey above, expenses ink below, one scale), the
  loss dot, and the month-by-month table newest first with a bold *Media* row. **The category page**
  (`category_details_screen.dart`, name-based): the share of the period, the budget line, three tiles, twelve
  months of bars with their mean and the transactions of the period **at the owner's share** ("tua parte" in the
  sub-line, `−500,00` for a 900 dinner of which 400 is owed; the list takes the *raw* rows and reads each at its
  own share, so an expense paid back in full stays there at nothing and counts as a transaction), where the
  ledger lists elsewhere are raw. A budget is the whole ledger's: with one account chosen the screen reads none.
- **The filter key** opens a *Periodo* sheet (`StatsPeriodSheet`: year chips, and month chips in a month view,
  never a month or a year to come): the ruler only steps, the sheet jumps. `ponytail:` the loading state is
  dashes and one skeleton bar; a failed read is the `ErrorState` card (*Stati*). The ceilings are marked where they are:
  Previsto is a straight pace (a rent on the 1st lights it early) and *Media* counts the open month whole (it starts at the first month with money in it).

### Budget

`budget_screen.dart` (route `/budgets`, from the Home's budget key) is the Budget board (`KitRate.png`, light and *Quando si
sfora*): the display is the month's usage as **a percentage that is never clamped** ("104 %", "130 %"), the free or the
excess in words ("1.216 € liberi" / "152 € oltre il budget"), "spent di limit", the Home's day ruler and one sentence of
pace ("868 € oltre il ritmo.", "Hai finito il budget con 17 giorni ancora davanti."); the white sheet holds the *Pagamenti a
rate* link row (`/installments`, kept in every state) then a row per category **with a limit**: the name, "312 di 250", the
percent (bold, in the lamp's text colour once over) and a bar (ink, the lamp's orange once over). **The numbers are pure**,
`lib/core/budget_rules.dart` (`today` injected, `test/budget_rules_test.dart`): `budgetPercent` (whole percent, **in cents like the lamp**: 100 only on the limit to the cent, a cent over reads 101, a cent under 99),
`budgetReading` (display: percent, free or over, the note, `daysLeft`), `budgetLines` (rows, sorted), `budgetTotals`
(shared with the Home), `untrackedCategories`, `limitEntryText`, `limitIssue`. It sits on `budgetPace` and **`lampLit` of
`home_rules.dart`**, so the display's lamp and the Home key's agree (`3.952` of `3.800` lights both; exactly 100 % does
not, cents-safe); a test pins it. `PaceRuler` (`instrument/pace_ruler.dart`) is the Home's ruler and pace bar, extracted
and shared. Spent is the owner's share (`budgetStatsProvider` reads `ownView`). **No category colour**: a row's disc is
the ink at 7 %, bars are ink / lamp / pale. The header's swap key toggles two orders, most used first and by name (the old
four-way menu, with limit high-to-low, is gone). **The *Limite* sheet** (`set_budget_modal.dart`, from a row) is the
instrument `Keypad` over `pressAmountKey`: *Aggiorna* saves (`upsertBudget`), *Rimuovi* (the scan slot) only when a limit
exists (`deleteBudget`, said in a toast), an empty or zero entry is refused on the caption in the lamp colour, a failed write says so there
and stays; a success closes with an `instrumentToast`. A category with no limit is a row of the *Senza limite* section under the tracked ones (its name and what is spent on
it this month, one touch to the same sheet, empty), also when no category has a limit yet. Left out of the board on
purpose: its "Quando si sfora" omits the Rate link row, kept here. **Ceiling:** a limit whose category is gone still counts
in `budgetTotals` (the Home always did) but has no row (`ponytail:` in the rule).

### Impostazioni

`settings_screen.dart` (the shell's last tab), `profile_screen.dart` and `preferences_screen.dart` are the
*KitImpostazioni* board (Impostazioni, Profilo, Preferenze; Aspetto is its own section above). **Impostazioni** is a root
(no back key, the bottom bar stays): the white profile card (`AvatarDisc`: the stored picture, else the letter of the name,
`avatarInitial` in `lib/core/settings_rules.dart`), the four tiles (Categorie, Tag, Conti: **live counts** from
`categoriesProvider` / `tagsProvider` / `accountsProvider`, a dash until the stream has answered, never a zero; Partita IVA:
*Forfettario* with a profile, *Da impostare* without), the QIF import and the white sheet of subpages (`InstrumentRow`:
Aspetto, Preferenze, Integrazioni e backup, Codice sorgente to GitHub, Esci). **Profilo and Preferenze are top-level routes**
(`/settings/profile`, `/settings/preferences`, like `/settings/appearance`), drawn without the bar as the boards have it.
**Profilo** (scrolls on a short window, *Esci* at the foot otherwise): the display-like card with an unlit lamp, the disc with the amber camera mark (it opens the image picker; the
picture is a local file kept as `profile_avatar_path`) and a dark *Esci* at the foot. **Preferenze**: an
`InstrumentNotice` (*Notifiche*) whose state is `notificationsReading` (`settings_rules.dart`, pure, like `permissionBlocked`, the rule of the sticky flag): **blocked** (the owner
wants them, the phone refuses: the lamp is lit and the amber key *Correggi permessi* opens the app's page in the **system
settings**, `NotificationService.openSystemSettings` over the `budgetti/notifications` channel's
`openAppNotificationSettings`, not the listener-access page of the bank capture), **on** and **off** (no lamp, no key: the
owner's own switch is not a fault). The screen checks the permission again on resume (`WidgetsBindingObserver`), so coming
back from the system settings with it given puts the lamp out; a refused prompt keeps it lit until the phone lets them
through, and switching the general switch off clears it (they are no longer wanted). The card says "On" / "Off" in its calm states (the board draws only the blocked one; this wording is ours). Then the currency tile (`showChoiceSheet`) and the switch rows.

**Integrazioni** (#79, `integrations_screen.dart`, top-level route `/settings/integrations`, no bottom bar; the lower row of `KitImpostazioni`) is
`InstrumentSegments` **Cloud | Banca | Backup** over a display or notice and a white sheet of `InstrumentRow`s; every control of the old page is in exactly one
tab (`IntegrationKeys` names the ones tests touch). **Cloud**: the display *Ultima sincronizzazione* (the time of the last run as `StrumentoText.figureBoard`,
dashes before the first; the caption by `SyncOutcome`, lamp lit for `failed` / `expired`), amber *Sincronizza ora* with the quiet *Invia tutto* / *Scarica tutto* in it,
then Server (the sheet below), Google Drive (connect / the account with *Esci*, backup now, restore) and the spreadsheet rows. **Banca**: an `InstrumentNotice`
*Cattura dalle notifiche* whose lamp is `captureAccess(wanted, granted)` of `settings_rules.dart` (pure): **missing** (a capture wanted, the phone refuses: lamp lit,
"Manca l'accesso", amber *Apri impostazioni*), **granted** (a capture on and allowed: calm, with a quiet *Apri impostazioni* to check or revoke the access)
and **idle** (nothing switched on, whatever the phone allows: "Cattura spenta") are calm; until the phone has answered, access reads as allowed, so the lamp never lights on a guess. The switches show a capture that is switched on *and* allowed;
a tap without access asks in a `ConfirmSheet` and the switch turns on by itself when access is granted on resume. Widiba's rows appear only with a Google account,
*Leggi le notifiche ora* only while a capture is on. **Backup**: the display *Ultimo backup* (`backupState`: never / ok / failed, the lamp for a failed one), the automatic
backup switch with Time and Folder under it, and a *File* group (export, import). `lastSyncSummary` is joined by `pb_last_sync_ran_at` and `pb_last_sync_outcome`
(`SyncSummary.outcome`: expired > failed > in step > changed) so the display has a time and a sentence, not only the old summary text. *Cambiare server*
(`showPbServerSheet`, shared with the login screen) and every small text question (spreadsheet name and id, custom search window) are `showFieldsSheet`
(`instrument/fields_sheet.dart`: handle, title, a `DescriptionTile` per field with no capital letter and no autocorrect, a wide amber key; returns the trimmed values or null). Every restore asks first in a
`ConfirmSheet` through `confirmRestore` (Drive and the sync-setup file: "this phone"; the file import of Backup, `fromFile: true`: "Importare il backup?", dark
*Importa*), and `instrumentToast` takes an `action` (the *Review* key after a statement import). Tests: `integrations_screen_test.dart`,
`revolut_switch_test.dart` (the capture switches and the lamp), `restore_confirmation_test.dart`, over `fixtures/integrations_pump.dart` (fakes and `pumpIntegrations`).
**Known ceilings.** The detail of a run that moved rows ("↑3 pushed · ↓2 pulled") is the sync service's own English text, in Italian too, as in the sync toast
(`ponytail:` counts stored and a localized sentence are the way out); an install that predates the display has a summary but no `pb_last_sync_ran_at`, so Cloud
reads "Mai sincronizzato" until its next sync (autosync, minutes); the thirty `set*` keys only the old screen used are gone from both ARBs.

**Conti, Categorie, Tag** (#78, the same board: `KitImpostazioni`) are top-level routes too (`/settings/wallets`, `/settings/categories`,
`/settings/tags`, no bottom bar), all on `ManagePage` (`settings/widgets/manage_page.dart`: the header with the plus key, an optional
display, the white sheet; `ManageEmpty` the word and the key of an empty list). **Conti**: the display is the sum
(`InstrumentDisplay(smallCents: true)`, `StrumentoText.figureBoard`), a row a conto (`BudgetDisc` of `accountKind`, the pure name-to-kind rule
of `settings_rules.dart`) and, beside it, the star that makes it the default (a disc: dark with an amber star when it is, outline otherwise).
**Modifica conto** (`wallet_editor_screen.dart`, full-screen, `DiscardGuard`) is the keypad of Aggiungi under the display of the initial
amount (*Elimina* in the scan slot, asking first in a `ConfirmSheet`; the keypad stays at the foot and gives its place to the system keyboard
while the name is typed); **Categorie**: Spese / Entrate segments (`InstrumentSegments(onSheet: true)`), a 3-column grid of cells (icon over name,
no colour), *Ripristina predefiniti* at the foot; **Modifica categoria** (`category_editor_screen.dart`, `DiscardGuard`) is a display with the
icon disc (`InstrumentDisplay.lead`) and the name, a sheet with the name, the kind, the description and the icon picker (the nine **localized**
groups of `category_icon_groups`, all ~100 icons: the board draws a trimmed grid), and a pinned row *Elimina* / *Salva categoria*; **Tag**: a list
(a trash key per row, asking first) and a sheet for a new / renamed tag (`DiscardGuard` too). **No colour is drawn or asked** (ADR 0002): an
existing row keeps its `colorHex` / `colorSlot`, a new category writes `colorSlot` through `FinanceService.addCategory` (`nextColorSlot`, test)
and the old picker is gone. Where it differs from the board, on purpose: *Ripristina predefiniti* is on the Tag list too (the board does not draw it; the
feature stays); and **an initial amount cannot be typed negative** any more (the keypad has no minus: an account that already opened below
zero keeps its sign, a new one cannot start there — the old text field could; say so if a card account needs it). The lists show nothing while they load (the
Conti display reads dashes), where the old ones drew a skeleton or a spinner. `test/fixtures/manage_pump.dart` (`pumpManage`, `manageTest`) is the harness of the five screens' tests: a real `FinanceService`
over an in-memory Drift, and the teardown a screen on a real stream needs. `DescriptionTile` pins `height: 1.3` (the M3 leak, again).
`category_editor_modal.dart` and `wallet_skeleton.dart` are deleted.

**Importa** (#80, `features/import/import_preview_screen.dart`, the *Importa da Quicken* board of `KitStati`): a Quicken file (Settings) and a Revolut statement
(Integrazioni › Banca) both show **the preview before anything is written**: `ImportPreviewScreen` (full-screen route, the cross) is the display *Trovate nel file*
(the row count, "Totale −1.482,60 €." and the way out), the tile *Importa nel conto*, the rows (icon of their category on the ink's tint, the name in words,
`importDay`, the amount) and the amber *Conferma importazione* pinned at the foot. The screen writes nothing itself: its caller hands it `onConfirm(kept,
accountId)` and it closes answering `true` when that returns; a failure is said in a toast kept clear of the key (`_footClearance`) and the screen stays. A
Quicken file is `removable` (a swipe takes a row off; the account is chosen, the default pre-selected, `showChoiceSheet`); a statement has a `fixedAccount`
("Revolut": a statement lands whole in the review inbox, whose approval picks the wallet) so its rows stay and the tile is only a statement of where. The rules
are pure, `lib/core/import_rules.dart` (`previewReading`: count and cents-safe total, never "−0,00"; `importTitle`; `importDay`; `test/import_rules_test.dart`).
A statement with no readable row skips the preview (the notice says what the file held, as before). The statement's count and total include rows the import
will skip as already present (the preview cannot know), so its caption says "le nuove finiscono in Da rivedere"; the tile is the *place* ("Revolut"), not a
wallet (approval picks that). While the write runs the screen cannot be left (`PopScope`, the cross is dead): its answer would be lost. The rows are the
board's compact ones (52 line, 36 disc, 24 margin; Movimenti's are 61 / 40 / 26) and `InstrumentDisplay.tightFigure` trims the line box under a 63 figure so the
caption sits where the board has it (the Cloud and Backup displays use it too); `InstrumentTile.trailing` is the chevron. **The notice after is the kit's toast**
(`instrumentToast`, no *Annulla*; a dark pill in both themes, the key's face with a hairline, amber action, as the boards' light and dark phones): plain for a Quicken import ("Movimenti importati: 2"), with the one key *Rivedi* for a statement ("5 da rivedere, 12 già presenti"),
which carries the router, not a context. Import behaviour and the three dedup layers are untouched (`importStatement` still parses and dedups the whole file).
Tests: `import_preview_test.dart` (the screen), `qif_import_test.dart` (Settings → file → preview → write), `integrations_screen_test.dart` (the statement flow).

**Accesso** (#81, `features/auth/`, the *Accesso* board): the sign-in, the first sync choice and the name are three full-screen routes on the grey body, none with the bottom bar. **`LoginScreen`**
is the home with its lamp out above (*Saldo* in dashes, the month's scale unlit) and one white sheet below (`AuthSheet`: *Accedi*, email and password as **one** field group
`AuthFieldGroup` with *Mostra*, the amber key lit only when both are filled — `canSignIn` — and "Le stesse credenziali della Ledger sul web"); the sheet rises with the keyboard and the
display above is clipped, not squeezed. The head names the server (`serverHost`) with its lamp and is a key to the server sheet (`showPbServerSheet`, "Imposta server" while none is stored). **Only when the server does
not answer** (`classifyError` = network: a refused password is a toast with the server's own message) the head lights and says *non risponde*, the screen says *Il server non risponde* and the sheet
becomes *Server*: host and port, *Indietro* back to the sign-in (what was typed is kept), *Prova di nuovo* stores `http://host:port` (`savePbServer`, the same write as the server sheet) and signs in again. **`SyncSetupScreen`**
(*Primo allineamento*) sets the server's rows and the phone's movements side by side; the rule is pure, `syncChoice` in `lib/core/auth_rules.dart` (`test/auth_rules_test.dart`): download is on when the server holds anything, upload
when the phone holds movements (**a phone with only accounts and budgets reads as empty**: Integrazioni › *Invia tutto* still uploads it, `ponytail:`), the right choice is amber (server full and phone empty → download; the other way → upload; both full → none, the owner's call),
the senseless one faded and dead. The four tiles are *Usa i dati del server*, *Carica quelli del telefono*, *Ripristina un backup* (unchanged: the file question, the import, `adoptLocalData`, the full-push chaser) and *Più tardi*
(the old *Continua senza sincronizzare*). A run (`sync(full: true, …)`, unchanged) puts the same display to work: **"812 di 1.248"** with a lit scale while downloading — `sync(onFetched:)` reports, per collection, the rows that arrived (`listChanges(onPage:)`; the real client pages by hand in 500s as `getFullList` did, the pull still applies once a collection is whole) so the bar is the *fetch*, and
its caption says so ("Prima conti e categorie, poi i movimenti" / "Conti e categorie sono già arrivati. Mancano ancora dei movimenti.": the board's "più vecchi" is not promised, the pull has no order). The name, when the install has none, is asked on this screen while it waits (*Intanto, come ti chiamo?*, one line, `AuthNameField`, at least three letters, `usernameOk`), and *Inizia* at the foot opens the home when the run is over (at once if it already is);
a name already known goes straight on. Only *Più tardi* (with no name stored) goes on to **`OnboardingScreen`**, the same field and key; an upload or a restore asks the name while it runs, like a download. A server that does not answer at this step lights the display's lamp and offers *Riprova* and *Più tardi*; any other failure of the count (a refusal, a fault) is said as it is, not as silence. A 502/503/504 (the proxy has no server behind it) is a silent server everywhere (`classifyError`). A server holding only accounts and categories reads "Scarica i dati" (no transaction count to give); the counts are `decimalPattern` (1.248).
`tool/e2e_phone.py login|logout` follow the new screens. Tests: `login_screen_test.dart`, `sync_setup_test.dart` (the choice, the download, the name), `auth_rules_test.dart`, over `fixtures/auth_pump.dart`. Left as the board has none: a state for a failed *sign-in* beyond the toast (#82).

**Stati** (#82, the *KitStati* board): the same four states everywhere a list can have them. **Error**: `ErrorState` (`instrument/error_state.dart`, the *Errore* board) is an `InstrumentNotice` — label with the lamp lit, the thing in bold, why, amber *Riprova* — plus, when the fault is a silent server (`classifyError` = network: no answer or a 502/503/504), *Cambia server* at the foot (`showPbServerSheet`, a new URL retries); any other fault says "Qualcosa non è andato" and "Quello che hai sul telefono resta dov'è." — never the error's own text (a server refusal adds its `errServer(code)`). `compact` is the card alone, for a scrolling sheet (no foot, no margin of its own); the full one takes `footClearance` (the Home passes the bar's). **Every failed read of a screen is this card**: the Home's three branches (the stats one retries the two reads it derives from), Movimenti, Da rivedere, Statistiche, the category page, Rate, Da ricevere, Budget, Partita IVA (Scadenze, Compensi and Stima), *Tutte le scadenze*, Conti, Categorie, Tag and the wallet/category pickers. `ponytail:` the app reads the phone's database, so the silent-server variant is reached only by a fault that came over the network (a remote read added later): it is there because the board has it. **Loading** is `SheetSkeleton` (`instrument/sheet_skeleton.dart`: two groups of three rows on the sheet, no spinner), on the screens whose rows come from a stream; the figure above waits in dashes (Da rivedere's card has no loading picture: its read is local). **Empty** is drawn per screen (Movimenti, Rate, Budget, Da ricevere, Da rivedere, Conti/Categorie/Tag, Statistiche, Partita IVA); the Home with no account says so with *Nuovo conto* (`test/home_states_test.dart`). **Toast**: no screen builds a `SnackBar` (`test/toast_policy_test.dart` scans `lib/`); the raw ones of the add flow, Movimenti's delete error, the QIF wrong-file notice and the page of a transaction are `instrumentToast`. **Discard**: `DiscardGuard` → `confirmDiscard` (*Scartare le modifiche?*, `ConfirmSheet`) is the one question; `showFieldsSheet` (server, spreadsheet, search window), the Partita IVA entry sheet, the tag sheet and the budget limit sheet ask too, and the fields sheet has the board's *Annulla* beside the amber key. `showAppSheet(enableDrag: false)` on those, so a swipe down cannot go round the guard (Back, the barrier and *Annulla* ask). **A confirmation that needs no decision is no dialog**: *Ripristina predefiniti* runs and says what came back. **Annulla toasts**: the spec defers "toasts with Annulla" as a feature, and the sweep removed the ones no board draws (Da ricevere's link, a budget's *Rimuovi*, Partita IVA's *Segna pagata*: the way back is the page, *Scollega*, the deadline's *Pagata* tile); **kept** are the ones the *Da rivedere* and *Dettaglio* boards draw (a draft's approve/ignore, the link and unlink of a reimbursement). Italian takes "ad" before aprile and agosto through `euphonicA` (`plan_rules.dart`): wrap a new sentence that puts a month after "a". Left, listed: Material 3's `height` 1.43 leaking into any `Text` whose style sets none (a global `textTheme` height would move every screen's matched layout), the wide `BarButton` (56) and the keypad key (54) against the boards' ~51 / ~60, the foreign-currency keypad of the review card (unguarded), and the Home's empty state, which does what `ManageEmpty` does by hand.

### Partita IVA

The phone side of the web Ledger's Partita IVA section (regime forfettario, one
owner, one profile), built in small steps (#16–#21), in four pieces:

- **Data** — `PivaProfiles` and `PivaPayments`, two more specs of the PocketBase
  sync and two more keys of the backup JSON (below, "data layer").
- **Engine** — `lib/models/piva.dart`, pure, a port of `web/src/piva.ts`: *change
  one, change the other*, the same case with the same name in both suites
  (`test/piva_test.dart`, `web/src/piva.test.ts`). The web's simulations are not
  in the app, and **estimates are never stored**: tax, contributions and
  deadlines are derived at every read; only what the accountant says is saved.
- **Screens** — `/piva` (Scadenze | Compensi | Stima), `/piva/deadlines` (*Tutte le
  scadenze*), the Home's Partita IVA key, and three full-screen routes pushed with `Navigator.push`
  (`DiscardGuard`; the cross, except *Il profilo*, which has the back key): `PivaDeadlineScreen` (*Una scadenza*),
  `PivaProfileScreen` (*Il profilo*) and `PivaDeclaredScreen` (*L'anno prima*).
- **Reminders** — a local notification before each unpaid deadline, planned by
  the pure `lib/core/services/piva_reminders.dart` (below, "reminders").

### Partita IVA — data layer

Two synced tables hold what the web Ledger's Partita IVA section writes:
`PivaProfiles` (the one live row: ATECO code, coefficient, fund type and rates,
`incomeCategories`, `declaredIncome`) and `PivaPayments` (one row per deadline that has an
official amount or a payment). Estimates are never stored: tax, contributions
and deadlines are derived at read time from the profile and the ledger. There is
no constraint between the two tables, so a payment can arrive from sync before
its profile; "one live profile" is enforced by whoever saves, not by the schema.

**Names differ.** The Drift tables are `piva_profiles` / `piva_payments`; the
PocketBase collections are `piva_profile` (singular) / `piva_payments`. SQL
written by hand (`adoptLocalData`, schema tests) takes the *table* name; specs,
`syncedCollections`, `sync_failures.collection` and the backup keys take the
*collection* name. `key` is a reserved word in SQLite: quote it in raw SQL.

`incomeCategories` is a JSON-text column (`ListStringConverter`): `null` means
"no categories". In pull it is read by `_toStringListOrNull`, which never throws
and maps a non-list to `null` — an exception in `applyRemotes` would freeze both
sync cursors for good.

`fundYear` / `under35` (schema 23) are the Inarcassa enrolment year and the under-35
reduction. `declaredIncome` (schema 20) is the compensi (integrativo not included) of a year the
ledger does not cover: `{ "<year>": number ≥ 0 | null }`, `null` "derive it from the ledger"
and an absent key "never asked". It is a JSON-text column
(`DeclaredIncomeConverter`) read everywhere through `declaredIncomeFromJson`
(`database.dart`), which never throws, like `_toStringListOrNull`: the converter,
the pull and the backup import all use it, because the generated `fromJson` only
casts and PocketBase hands back whole numbers as ints and keys sorted. A NULL
column is `{}` (`Map<String, double?>`, never null in `PivaProfileData`;
`containsKey` tells *null* from *absent*). Sync: the push sends a non-empty map
**whole** (PocketBase replaces the json object, never merges it) and **omits the
key** for a NULL or empty one — an omitted field keeps the server's value, so a
phone that never learned the web's figure cannot erase it, and it learns the
figure the server kept from the record its own push was answered with
(`PushOutcome.record`; a pull would never bring it back, the pushed row's new
`updated` is behind the cursor), writing only that column so `lastUpdated` stays; the pull keeps the
local value when the record has no such key (a server without
`1751000013_piva_declared_income.js` answers 200 to a write that carries it and
never returns it back). The server migration does not touch `updated`, so the
upgrade makes one sync re-pull `piva_profile` from epoch: `pb_piva_profile_repulled_v23`
(a pref next to the cursors, default false, set by the sync once that pull ran).
`transactions` has the same one-shot for the split fields, `pb_transactions_repulled_v23`
(schema 21, again for `taxCommitmentId` in 23): the migration `1751000014_transaction_split.js` does not touch
`updated` either, so a row marked as shared on the web, pulled earlier by a build
that dropped the two fields, would sit behind the cursor for good. A server
without `1751000014` returns neither key, and a record without them reads as not
shared (`othersShare` 0, `reimbursesId` null).
`savePivaProfile` writes the map as given and `PivaProfileInput.declaredIncome`
is required, so a save can never forget it; the profile screen builds it with
`declaredFromForm` and the banner's "derive it" answer writes it as `{...map,
'<year>': null}` (below, "Last year's income is asked").

**Backup.** Two extra top-level keys, `piva_profile` and `piva_payments`, in the
format the web reads (camelCase, dates as epoch millis, `incomeCategories` an
array or `null`, `declaredIncome` an object — its `null` values kept — or `null`,
absent on a v0.7 backup). Both are optional on import: an *absent* key leaves the table
untouched, a *present* one — even `[]` — replaces it. Unlike `installments`,
which is emptied regardless, because the profile is typed in from the
accountant's figures and a backup that never names it says nothing about it.

**Adding a synced collection touches five places:** `syncedCollections` and
`_specs` (`pocketbase_sync_service.dart`), the `TableUpdateQuery` list in
`PocketBaseAutoSync` (same file), `AuthService.adoptLocalData` (table names), and
`BackupService` (export, import, clearing, inserting).

### Partita IVA engine

`lib/models/piva.dart` is the pure Dart mirror of `web/src/piva.ts` (imposta
sostitutiva, contributions for the four fund types, the calendar of saldi and
acconti, the merge with the accountant's saved amounts, and the declared year:
`compensiForYear` is the one read of a concluded year — the declared figure
divided once by `1 + integrativo %` for a `cassa`, else the ledger's — with
`declaredFor`, the declared-aware `integrativeCollected`, `askDeclaredIncome` and
`ledgerCovers`) — without the web's
simulations and `writeFailure`; `parseProfileForm` (the profile form's rules) and
`declaredFromForm` (the rule of the previous-year field) are in the same file. `test/piva_test.dart` ports the web cases with the same
names and the same figures to the cent (**change one, change both**), plus
nineteen cases the web suite does not have yet: seventeen on the JavaScript-to-Dart
traps (`trappola: …`, among them five for the declared year: a UTC-flagged
`ledgerStart` and `now`, a 41.600 declared on a cassa at 4%, `declaredFor`'s
guards, the `-0` of `declaredFromForm`), `estimateYear, cassa a zero` and `parseProfileForm: declaredIncome passa
intatto`; the artigiani case with saldo and acconti above the minimale was also
written for the web suite, so the two should be kept in step. The seven cases the
web added with its declared year (`compensiForYear …`, `askDeclaredIncome …`, the
two `deadlines … dichiarato …` calendars) are here under the same names, and so is
the eighth, `declaredFromForm: il campo dell'anno prima segue la regola del form`
(its `null`/absent rows are `{}` here: a NULL column reads `{}`). Every fiscal figure lives in the one year-keyed table
at the top of the file, with its source; a new year is one new row.

`pivaIncome` leaves out any income with a `reimbursesId`: the reimbursement of a
shared expense is never compensi (nor the tax base), even when its expense is gone.
It mirrors `piva.ts`, and the case `pivaIncome: il rimborso di una spesa condivisa
non è un compenso` is the web's, under the same name and figures.

No Drift, no Flutter, no I/O, and no `DateTime.now()`: `now` and `today` are
always injected. Days are local `DateTime?` of which only year, month and day
count — compared as `year * 10000 + month * 100 + day`, never as instants — and
`kind`, `fundType` and `key` stay strings, byte for byte as on the server.

Three numeric rules not to break, each with a test that goes red: `_round2`
redoes JavaScript's `Math.round` (halves go towards +infinity, so `-12.5` is
`-12`; Dart's `round()` gives `-13`), and it is the only rounding in the file;
sums and derived fields follow the web's order of operations (month sum, then
divide, then round; every derived field from already-rounded values); and the
final ordering of the calendar breaks ties by generation index, because Dart's
`List.sort` is not guaranteed stable.

The suite does not pin a time zone; rerun it under several (the `fuso del run`
test checks the zone really reached the tester):

```
TZ=UTC PIVA_EXPECT_OFFSET_MIN=0 flutter test test/piva_test.dart
TZ=Pacific/Auckland PIVA_EXPECT_OFFSET_MIN=780 flutter test test/piva_test.dart
TZ=America/Los_Angeles PIVA_EXPECT_OFFSET_MIN=-480 flutter test test/piva_test.dart
TZ=Europe/Rome PIVA_EXPECT_OFFSET_MIN=60 flutter test test/piva_test.dart
```

### Partita IVA screen

`/piva` (`lib/features/piva/`, a top-level route outside the
shell like `/installments`) is the *Partita IVA* board (`PartitaIVA.png`,
`KitPartitaIVA.png`), reached from the Home's Partita IVA key and from the
deadline rows of *In arrivo* (`/piva?section=deadlines`) — and from the
permanent "Partita IVA" entry in Settings, which is also how the no-profile state is
reachable. `PivaScreen` is a head (`InstrumentHeader`, the pencil opening
`PivaProfileScreen(existing)`, only with a profile) over `InstrumentSegments`
**Scadenze | Compensi | Stima** (Scadenze first; `openDeadlines` is kept for the
reminder payload and is a no-op, Scadenze being the default tab) and a white sheet
(`PivaPage`, `piva_parts.dart` holds the pieces the tabs share). Compensi and Stima
choose the year on a `MonthRuler` of years (`PivaYearRuler` over `pivaYears`, from
`startYear` to the current year, bound to `pivaYearProvider`; under five names the
ruler spreads groups of five ticks edge to edge). **The decisions are pure**, in
`lib/core/piva_rules.dart` (`test/piva_rules_test.dart`, `today` injected, figures of
the board by hand): `nextPivaDeadline`, `dayRuler`, `scadenzeTiles`, `thenGroups`,
`deadlineSections`, `deadlineSign`, `showsMarkPaid`, `canRevertToEstimate`, `pctLine`,
`limitReading`, `stepPivaYear`, `integrativoReceipt` / `taxReceipt`, `netStack`. The
widgets draw; the **lamp** is `deadlineLit` of `home_rules.dart` (public: the Home's
key and the *Prossima scadenza* display agree — an official deadline within 7 days or
overdue; an estimate or a 0 € one never lights it).

- **Scadenze** (`piva_deadlines_tab.dart`): the display *Prossima scadenza* (figure,
  name, "Mercoledì 16 dicembre, fra 2 giorni."), the day ruler of the month
  (`PivaDayRuler`), an amber *Segna pagata*, three tiles (imposta / contributi / the
  rest of the year) and *Poi, nel <anno>* by day, ending in *Tutte le scadenze ›*.
  `PivaCalendar` (`piva_calendar.dart`) is the calendar the tab and the list read and
  the one place that opens the screen or marks paid: an **official** row is written at
  once (`paidDate` now) with a toast; an
  **estimate** opens `PivaDeadlineScreen` with `markPaid` (saving freezes it).
- **Tutte le scadenze** (`piva_deadlines_screen.dart`, top-level route
  `pivaAllDeadlinesPath` = `/piva/deadlines`): *Da versare* / *Passate, non registrate*
  / *Pagate*, a row each (sign mark, name, "16 dicembre, ufficiale", amount, a check
  key where `showsMarkPaid`); a row opens the screen, `+` opens it empty.
- **Compensi** (`piva_income_tab.dart`): *Compensi 2026* (+ "· dichiarato"), the
  sentence against the year before at the same date, the paired bars, three tiles, the
  limit bar against 85.000 / 100.000; a `cassa` with an integrativo adds the bank →
  compensi receipt.
- **Stima** (`piva_estimate_tab.dart`): the net with its cents, the stacked bar (net /
  contributions / tax) and *L'imposta, passo per passo*. **The missing-year card**
  (`InstrumentNotice` with its lamp lit) takes the ruler's place on the current year when
  `askDeclaredIncome` asks (see below); the net is then "provvisorio" and grey. It
  lives on Stima only: the other tabs need no nudge.
- **No profile**: the display with dashes and a pale lamp, "Sei in regime forfettario?"
  and an amber *Imposta il profilo*; no pencil, no tabs.

Removed with this look: the stepper, the profile summary, the prospetto and the four
tiles of the old screen, the bar-touch tooltip, `piva_deadlines_section.dart`,
`piva_income_section.dart` and `SectionLabel`.

Reads live in `FinanceService` (`get`/`watch` of `PivaProfile`, `PivaPayments`
and `PivaIncome` — the last one is the whole income history with no date window,
because the acconti of a year look at the years before it — and `getLedgerStart` /
`watchLedgerStart`, the date of the first live transaction of **any type**, which
`askDeclaredIncome` takes as an input because the income rows alone would put the
start too late) and the six providers
in `providers.dart` (`pivaLedgerStartProvider` is the one over `watchLedgerStart`)
sit on Drift streams, so a sync refreshes them; none is invalidated by hand. `pivaViewProvider(year)` is where the derivation is
memoised: it recomputes only when the profile, the payments or the income change
or the year does, never on a rebuild, and reads the clock once per derivation. The
ledger's start is an input of it, not a source it waits for (null while it loads or
fails, which only hides the delta of a year the ledger might not cover): a start
that never comes must not blank the screen.
`lib/features/piva/piva_view.dart` is the pure derivation (tiles, prior year cut
at the same day, reconciliation, the estimate with the deductible contributions,
made on `compensiForYear` for every year like the web's `PivaForecast.tsx`, and so
are the tiles, as in `PivaIncome.tsx`) and mirrors the calculations the web does inside `PivaIncome.tsx` and
`PivaForecast.tsx` — change one, change the other (`test/piva_view_test.dart`).

Fiscal terms ("Compensi", "Imposta sostitutiva", the fund names…) are plain Dart
constants in `piva_format.dart`, identical in both languages, not ARB keys.
`pivaNumber` there is the only place a non-monetary number of this feature
becomes text (`67`, not `67.0`; `26,07` in Italian).

**The profile is created and edited on the phone** from `PivaProfileScreen`
(`piva_profile_screen.dart`, *Il profilo* of `KitPartitaIVA.png`, with its *cassa* and
*artigiani / commercianti* variants): the "Imposta il profilo" button of the empty state
and the pencil open it, with `existing` null to create. The tiles open a text-field
sheet (`piva_entry_sheet.dart`: ATECO and the names need the real keyboard), the fund
is four pills, the switches are `InstrumentSwitch`, the income categories a sheet of
switches (names only, no colour) and Salva is the page's amber button. It validates
nothing itself: `parseProfileForm` in `lib/models/piva.dart` is the mirror of the web's
function of the same name and returns a `ProfileFormError` code that the screen
turns into its (translated) message under the tile it is about (the first broken rule,
scrolled into view, the next edit clears it) — the rules and their order are the web's,
change one, change both. What the form shows and decides beyond that is pure, in
`lib/core/piva_form_rules.dart` (`test/piva_form_rules_test.dart`): the coefficient an ATECO
code suggests, "ministeriale", the 5% line, the deadline form's refusals. A `cassa`'s own
fields are saved blank/0 for any other fund, and the INPS reduction only counts
for artigiani and commercianti. Last year's amount is a tile of the screen that opens
`PivaDeclaredScreen`, with its own rule in `declaredFromForm` (below, "Last year's
income is asked").
`FinanceService.savePivaProfile` keeps **one live
row**: it updates the newest and logically deletes (stamped, so the deletion
syncs) any other live row — two devices that each created a profile offline end
with one. Numbers go back into the fields with `pivaNumber`, never fixed decimals:
`parseAmount` reads a three-digit tail as thousands. Like every screen guarded by
`DiscardGuard`, closing with edits asks first; a failed save is a toast and the screen stays.

**Last year's income is asked** (mirror: the web's `DeclaredBanner` in `Piva.tsx`,
the previous-year field of `PivaProfileForm.tsx`, `PivaIncome.tsx` and
`PivaForecast.tsx`). When `askDeclaredIncome(profile, ledgerStart, now)` returns a
year — the ledger does not reach back to 1 January of last year and the profile
holds no answer for it, not even `null` — Stima shows the missing-year card on the
current year (none while the ledger start is still loading). "Scrivi l'incasso"
opens `PivaDeclaredScreen` (*L'anno prima*: the keypad of Aggiungi, "Dal registro" in the
extra slot) in write mode (`writeTo`: it saves by itself); "Usa il registro, <whole>"
saves `null` for that year through `savePivaProfile` (both buttons wait while it
writes; a failure is a toast and they come back). Either way **the whole map
goes out**: a PocketBase write replaces the json object, so an answer carrying only
its own year would erase every other. The profile's tile (always offered, as on the
web) opens the same screen in form mode (it only answers; the profile saves it) and follows `declaredFromForm`: a number saves the number, an emptied declared
number becomes `null` ("from the ledger"), an unanswered year stays unanswered, and
a field left as it opened carries the map through exactly as it is. The map is
merged into the profile **as it is at save time** (`getPivaProfile`), not as the
screen opened on it: an answer a sync brought meanwhile must not be written back
over, since the newer `lastUpdated` would make the phone win. A year with a number
is *declared* (`declaredFor`, no gating on the year, as on the web): its figure reads
"Compensi 2025 · dichiarato" and `compensiForYear`'s figure, the average and
best-month tiles read "—", a note stands where the chart would be, the bank row of
the receipt is the declared gross, and Stima's first receipt line says so; the year after
it draws one bar per month and names the declared figure instead of a delta
(`PivaYearView.declared` / `priorDeclared` / `noStretch` / `noPrev`). `noPrev` hides
the delta of a previous year with nothing in it and outside the ledger. The wording
is the web's (ARB keys `pivaDecl…`, `pivaDeclared`), the fiscal words stay Italian.

**Deadlines are managed on the phone** (Scadenze and *Tutte le scadenze* above, and
`piva_deadline_screen.dart`; the mirror is
`web/src/components/PivaForecast.tsx`). The rows are the engine's `commitments(deadlines(...))`
and nothing fiscal is computed in the widgets. The five states: `due`, `paid`, `partial` (paid in part, its day past),
`overdue` (past, unpaid, **official**: the only red in the section) and
`unrecorded` (past, unpaid, still an *estimate* — most likely paid and never
entered, so neutral, never red, and not counted in "Da versare"). A tap on a row
opens the screen; "Segna pagata" on an estimate opens it with the estimate
prefilled (saving freezes it as the official amount, so it asks first), on an
official row it writes at once and says so in a toast (a paid row has no key: the screen's *Pagata* tile takes the payment back, leaving the row official). `FinanceService.savePivaPayment` / `deletePivaPayment`
write the whole row (a delete is a stamped soft delete) with both days at **local
noon**, as the web's `dayIso`, so the other client reads the same day; `dueDate`
can be null (a row created through the API or the admin UI) and then reads "Senza
data", never "next" and never past. An amount of 0 is a real answer. The screen is the keypad of Aggiungi under four tiles (*Tipo*, *Scade il*, *Pagata*,
*Nota*) and, for a row with no `key`, the name's field; *Tipo* of a calendar row is read-only
(its `key` fixes the kind: the tile is `inert`, at full strength, because the kind decides which contributions the tax deducts). "Torna alla
stima" (the keypad's extra key, a `ConfirmSheet` first) is offered only if `canRevertToEstimate` — a recomputation of the engine
without that row — still finds an estimate with the same `key` (an official
contributions amount also moves the estimated tax rows); otherwise it is "Elimina".
Destructive actions ask first. `nextPivaDeadline` (`piva_rules.dart`) is the one definition of the
"next deadline" (first unpaid row from today on that has a day), the Scadenze display; the Home's key reads its own `pivaKeyState` (`lib/core/home_rules.dart`). The screen reads its form once, at open: a sync that changes the row
underneath does not touch what is being typed, and the phone's save then wins whole
(newer `lastUpdated`); a *rejected* LWW write (the web was newer) is applied by the
sync and shows nothing on this screen, as for every other collection. A label that
wraps keeps each `·` glued to the word before it (`pivaNoBreak`, display only).

**Commitments and payments.** What the screens list are the engine's `commitments(...)`
(`PivaCommitment extends PivaDeadline`, so the rules of a deadline work on it): one row per
body and day, `itemsOf` for the items behind it. `PivaDeadlineScreen` types one item at a
time (the *Voce* tile picks it) and saves them together with `savePivaPayments`; its
*Pagamenti* tile opens `PivaPaymentsScreen` (`piva_payments_screen.dart`): the linked
expenses, *Collega un pagamento* (`paymentCandidates`), *Considera saldata*. The page of an
expense links it from the other side (*Scadenza fiscale*, `linkTransactionToCommitment`).
`_pivaIncomeQuery` therefore returns the linked expenses too. The Stima tab asks once for the
acconti already paid (`askTaxAdvances`) and says the estimated credit.

**What the Piva screens measure** (against `PartitaIVA.png` at 1 dp = 1 px). The display's lamp is the section's:
`deadlineLit` of the next deadline, and `nextPivaDeadline` skips a 0 € one ("acconto non dovuto" asks for nothing). A
month in another year reads short (`MMM y`, "Entro feb 2027"). The big figure of the Piva displays is `StrumentoText.figureBoard`
(63, −3.15: the board's 62 does not survive Geist's own metrics), shared by Scadenze, *Una scadenza*, *L'anno prima*, Conti and *Modifica conto*.
A title that wraps is broken at the space nearest the middle (`balancedBreak`, 3 words or more) rather than leaving one
word on the second line. **Line height:** Material 3's `DefaultTextStyle` leaks `height` 1.43 into any `Text` whose style
sets none, so a row is ~10 % taller than the board's (Geist's own is 1.3): the Piva rows and tiles set `height: 1.3`
explicitly (a widget test cannot see it: the test font is Ahem). *L'anno prima* shows the ledger's figure **gross**
(`ledgerGross`: for a cassa the compensi plus the integrativo, as the field asks), while *Usa il registro* saves `null`.

### Partita IVA reminders

A local notification before every unpaid deadline: 30, 7 and 1 day before and on
the day, at 9:00 **Europe/Rome** (`tz.local` is pinned there in
`NotificationService.init`, wherever the phone is). Title "Partita IVA · scade tra N
giorni" / "scade domani" / "scade oggi" (ARB keys `pivaRem*`); body `label · DD/MM/YYYY · amount`, "circa … (stima)"
while the amount is an estimate and plain once it is the accountant's. A tap opens
`/piva` on the deadlines.

- **The plan is pure** — `lib/core/services/piva_reminders.dart`: `planPivaReminders`
  and `diffPivaReminders` read no clock, database or `BuildContext` (`now` and the
  language come in, so the same code runs in the UI isolate and the workmanager
  one). Only `due` deadlines with a day and an amount above zero count — never a
  paid or a past one — and a reminder whose instant is not after now is skipped,
  never caught up ("in 7 days" shown late is false). At most 32 are kept (the
  nearest, `pivaReminderCap`). `now` for the engine and the planner is a plain
  wall-clock `DateTime` built from the Europe/Rome components, not a `TZDateTime`
  (the engine calls `toLocal()`); `fireAt` is a UTC `DateTime` used as a carrier of
  year-month-day-hour, so no instant is compared and DST never enters.
- **Ids** are negative, from a SHA-256 of `paymentId ?? key` + days before (not
  `hashCode`: stable across Dart versions and restarts). The other notifications of
  the app use non-negative ids, and the diff only ever looks at the negative ones:
  `NotificationService.syncPivaReminders(plan)` cancels and schedules just the
  difference, and an empty plan clears the reminders without touching anything else.
  Reminders that fire together stack in a group whose summary we post ourselves
  (same payload, so tapping the closed stack opens the same screen). The body goes
  in a big-text style (`pivaReminderDetails(body:)`), or the shade clips it at two
  lines and cuts the "(stima)" off an estimate; the summary has none.
- **Replan** — `pivaRemindersSyncProvider` (`notification_logic.dart`, kept alive by
  `container.listen` in `main.dart`) listens to the profile, the payments, the
  income ledger and the language; each change re-arms one 2 s debounce, and it is
  armed at construction too (every launch). It plans only when all three sources
  have a value (an empty plan would clear every reminder); a `null` profile is a
  value and does clear. The tail of `pbSyncTask` replans from the database too,
  for an official amount pulled while the app was closed.
- **Switch** — pref `piva_reminders_enabled` (default on), a row in Settings →
  Preferences. It only counts under the general notifications switch and with a
  profile; the row says why when it is off ("no profile", "turn notifications on
  first", "blocked by the system", with the notifications card's key above it).
- **Tap** — the payload starts with `piva:`; `openFromNotification` routes it to
  `/piva?section=deadlines` (Scadenze, the first tab, is what opens),
  every other payload (bank drafts) still opens the review inbox, and the daily
  reminder, which has none, only brings the app up.
- **Inexact, so late.** Scheduled with `inexactAllowWhileIdle`: an exact alarm needs
  `SCHEDULE_EXACT_ALARM`, whose absence made `zonedSchedule` throw. Android delivers
  an inexact alarm at the *end* of a window of 0.75 × the time left when it was
  scheduled, at most 1 h. Measured on the test phone, idle: a 9:00 reminder planned
  days ahead (`window=+1h0m0s`) appeared at **10:00:03**; one rescheduled ten minutes
  before (`window=+7m26s`) at **9:07:35**; one rescheduled 3m47s before (`window=+2m50s`)
  at 9:02:51. So "at 9:00" means "between 9:00 and 10:00". Left as is on purpose; an
  exact or alarm-clock mode is the way out.
- Ceilings: the diff compares id, title, body and payload, not the group, so a
  reminder keeps the group it was scheduled with when a twin appears or goes
  (`ponytail:` note in `syncPivaReminders`); the estimates move with `now`, so the
  estimate reminders are rewritten as months pass.

### Vocabulary

User-facing words follow `GLOSSARY.md`: *conto* / Account, *movimento* / Transaction, *giroconto* / Transfer, and the list is *Movimenti* / Transactions. The ARB **keys kept their old names** (`commonWallet` says "Conto"/"Account", `txMovements` and `authNavHistory` say "Movimenti"/"Transactions", `txBetweenYourWallets` a giroconto): renaming ~60 keys across the screens would be churn for no reader; the value is the truth. `test/vocabulary_test.dart` scans both ARB files for the avoided words ("partita di giro" is a tax term and stays). A bank's *bonifico* is "bank transfer" in English, so it never collides with Transfer. Dart identifiers (`wallet`, `Account`) and the seed's `Main Account` name are not user-visible vocabulary; an install that started before #64 keeps "Main Wallet" in its own data.

### Transaction types

Three types: income, expense, and transfer (moves money between accounts via `toAccountId`). Expenses are stored as negative amounts. An expense can be shared (`othersShare`) and an income can be the reimbursement of one (`reimbursesId`): see "Shared expenses".

### Bank capture sources

A `PendingTransactions` draft's `source` is `widiba` (Gmail e-mail), `revolut` or
`paypal` (Android push notifications). Anything that is not `widiba` is a push:
the inbox, `_prefillDescription` and the snippet logic test `source != 'widiba'`,
so a new push source needs no edit there. **PayPal captures money received and
money sent** ("Sincronizza notifiche PayPal"). A payment funded by a card or bank
that is captured too arrives **twice**, once per source — a push never names the
funding source, so the parser cannot tell: the owner drops the twin in the inbox
(the "Forse già registrata" flag helps once one of the two is approved). Only a
payment from the PayPal balance has no other witness, which is why outgoing pushes
are captured at all. Noise (codes, promos) never reaches the inbox (it leaves only
an `ignored` dedup row, invisible), and an unknown wording with an amount surfaces
as an unreadable notification with its raw text. A PayPal draft books into the
account named "PayPal" (the inbox asks once and remembers it); the owner links a
credit to the shared expense afterwards.

**Foreign currency.** A push in USD/GBP (any source) keeps its original figure in
the description (" · 12,50 USD") and its card in the review inbox is the euro keypad,
opened on the euro estimate at the ECB daily reference rate (`fx_rates.dart`: free, no
key; empty when offline). An estimate — PayPal and the card networks add their own
spread — so the owner corrects it against the real debit.

One listener, one buffer per source: `RevolutNotificationListener` keeps its
Revolut-era name because Android stores the notification-access grant per component
name (only the manifest label changed, to "Budgetti bank sync"), and writes
`revolut_notifications.json` for `com.revolut*` and `paypal_notifications.json` for
`com.paypal*`. Each switch (`revolut_sync_enabled`, `paypal_sync_enabled`) drains only
its own file; every capture trigger guards with `notificationSyncEnabled` (either on).

### E2E: the test phone

`tool/e2e_phone.py` (run it with `--help`) does the device-proof chores on the **test**
phone: `up` starts a throwaway PocketBase on :8091 and tunnels it over USB, `login`
drives the login screen to it, `tap` / `wait` / `labels` read and drive the screen by
label, `push` posts a shell notification, `logout` and `down` put everything back.
`ANDROID_SERIAL` is mandatory: never the phone with real data. CI
(`.github/workflows/ci.yml`) runs `flutter analyze` and `flutter test` on every push
to `main` and every pull request.

### E2E: injecting bank pushes

A debug build accepts notifications posted from the adb shell, so the whole capture
path runs without a real payment. A shell push stands in for Revolut, or for PayPal
when its **tag** starts with `paypal`:
`adb shell "cmd notification post -S bigtext -t 'Revolut' <unique-tag> 'Hai pagato 10,00 € presso LO CHEF'"`
`adb shell "cmd notification post -S bigtext -t 'PayPal' paypal-<n> 'Hai ricevuto 20,00 € EUR da Mario Rossi'"`
(a unique tag per push — the listener dedupes on the notification key). **Quote the
whole remote command**, as above: `adb shell` joins its arguments and the phone's
shell splits them again, so without the outer quotes the notification text is just
its first word ("Hai") and the parser rightly ignores it. PayPal's real push has the
amount in the *title* and the payer alone in the text:
`-t 'Hai ricevuto 8,50 € EUR' paypal-<n> 'da Mario Rossi Bianchi'`. Needs
notification access granted to the app, and a debug APK signed with the same
cert as the installed build with an equal versionCode (`flutter build apk --debug
--build-number=2003`, then `adb install -r`). The hook is `BuildConfig.DEBUG`-gated
in `RevolutNotificationListener.kt`: it is compiled out of release APKs.

### E2E: the deadline reminders

No root needed. **Read what is pending:** every replan of a debug build logs one
line, `adb logcat -d | grep -F "PIVA reminders"` →
`pending=N cancelled=N scheduled=N [id @ instant, …]` (a no-op round says `0 0`);
`adb shell dumpsys alarm | grep -A2 "com.devilteo911.budgetti.budgetti}"` lists the
alarms themselves (tag `…ScheduledNotificationReceiver`, `window=` is the inexact
window, see "reminders"); `adb shell dumpsys notification --noredact` reads what
was posted. `run-as` is blocked on this phone, and `BOOT_COMPLETED` cannot be sent
from the shell, so a reboot is only provable by really rebooting.

**Make one fire:** move the phone's clock, then give the alarm a short window by
(re)scheduling it a few minutes before its time — a reminder scheduled days ahead
keeps its 1 h window and shows up an hour late. The cheapest reschedule is the
Preferences row itself: switch "Scadenze partita IVA" off and on (cancels all and
schedules them again at the moved clock); changing the language does the same.

```
adb shell settings put global auto_time 0
adb shell cmd alarm set-time $(( $(TZ=Europe/Rome date -d '2026-10-08 08:56' +%s) * 1000 ))
# then the off/on above, before 9:00: the stack lands at 9:00 + 0.75 x the time left
```

`am force-stop` drops every alarm and opening the app brings them back within
seconds; `adb install -r` keeps them. **Cold-start tap:** `adb shell am kill <pkg>`
(it only works once the app has been in the background a while; `am crash` does
not kill it), see that `pidof <pkg>` is empty, that `dumpsys alarm` and the shade
still hold the reminders, and tap the stack: the app starts straight on the
deadlines.

**Put the clock back, always, and prove it:**

```
adb shell settings put global auto_time 1
adb shell cmd time_detector set_auto_detection_enabled true
adb shell date; date            # the two must agree to the second
```

An estimate's amount depends on `now`, so a moved clock also rewrites the estimate
reminders.

## Style reference

When modifying UI, consult https://docs.flutter.dev/ui/widgets/material for Material Design 3 widget guidance.
