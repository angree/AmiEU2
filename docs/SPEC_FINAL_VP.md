# The end-of-game victory-points screen (eu2.exe 0x587b40 / 0x588800)

Read from the disassembly only (agent decode 2026-12-10, notes `C:\temp\amiga_eu2\vp1a.txt`, `vp9.txt`).
800x600 coordinates. Uncertain points are marked **NIEPEWNE**.

## 1. When it appears, how it is left

- The victory check 0x52cc90 (from 0x527619): mode 1 (Supremacy) the highest VP (`country+0x20de`) reaching
  500 (0x619fa4); mode 2 (Death Match) the highest new-province count (`+0x1224`) reaching 50 (0x619fa8).
  It posts message 0x170 with the winner; the handler (~0x5b4a16) switches to 800x600x16 and calls 0x52ce90.
  How mode 0 (by date) reaches it was not traced (**NIEPEWNE**, ours: the end date).
- 0x52ce90 builds the sentence: GAME_NORMAL with int(VP) and GAME_WON / GAME_LOST (mode 3: GAME_MISSION with
  the gold-mine count); GAME_SURRENDER replaces it when `[0x647d4c]+0x119` is set.
- Frontend page 8 (won) or 9 (lost) (0x58efd0); the sentence goes to page+0x1a; the page makes the VP panel
  for the player's country (ctor 0x587b40). Page draw 0x587aa0: 800x600 backdrop (0x57d390), the panel,
  the OK button. Where the sentence is drawn was not found (**NIEPEWNE**).
- The only exit: FEOPT_OK (`btn_frontend_big.bmp`, garamond14bold, hotkey Enter) at (308,561). The page after
  it was not traced (**NIEPEWNE**: the main menu).

## 2. Layout

- Data captured once (loop over the 340 country slots, filter 0x45bce0 **NIEPEWNE** "exists"): the 7 VP
  categories, the province count `+0x1224`, `int(+0x121a)` (mode 3 score), the shield path
  `GFX\map\shields\shield_<tag>.bmp`.
- Tabs (modes 0 and 1 only): a radio group at y=33, x = 256 / 352 / 448 / 544 / 640: FINVP_MILITARY,
  FINVP_RESOURCE, FINVP_DIPLOMACY, FINVP_MISSION on `btn_radio_flik.bmp`, FINVP_TOTAL on
  `btn_radio_flik_2.bmp`; Total is selected at start. Modes 2 / 3 draw two lines (256,56)-(731,55)
  RGB(188,150,92) and (256,55)-(731,54) RGB(110,60,10) instead.
- Header, garamond14bold gold RGB(255,189,0): VP_COUNTRY at (118,70); column titles at y=68, x = 284 (one
  column), 284 / 457 (two), 284 / 408 / 532 (three).
- Rows: every country gets the tab's key, sorted descending (exchange sort, ties keep the order); rows 1-7
  the top 7, row 8 the player when not among them (else empty).
- Row k = 0..7: the shield at (54, 79+60k); the name at (118, 88+60k) garamond20bold gold; under it
  garamond14bold white "AICONTROLL" (Computer Controlled) or, for the player, the player's name; the key as
  `%d` centred on (688, 102+60k) garamond20bold gold (anchor **NIEPEWNE**); bars at y = 94+60k.
- A bar: 16 px high, double frame RGB(172,132,69) / RGB(65,48,23), filled width x clamp(v*100/max,0..100)/100
  where max is the largest value of that column over the 8 rows (at least 1); fill a horizontal gradient
  black -> RGB(26,101,0); the value white garamond14bold centred on it at y+1.

| Tab | Columns | Key | Bars x / width |
|---|---|---|---|
| Military | VP_PEACE, VP_BATTLE | their sum | 284, 460 / 156 |
| Economy (FINVP_RESOURCE) | VP_ECONOMY, VP_DISCOVERIES, VP_ESTABLISHMENT | the sum | 284, 408, 532 / 104 |
| Diplomacy | VP_DIPLOMACY | it | 284 / 346 |
| Mission | VP_MISSION | it | 284 / 346 |
| Total (modes 0/1) | VP_TOTAL | all 7 | 284 / 346 |
| Total (mode 2) | VP_DEATHMATCH ("Provinces") | new provinces | 284 / 346 |
| Total (mode 3) | VP_MISSION | the mission count | 284 / 346 |

## 3. A tab click

Stores the category, reloads the column titles, rebuilds and re-sorts the rows, recreates the shields and
bars, recomputes row 8.

## 4. The mode (0x647d48)

0 Standard (by date; the tutorial forces 0), 1 Supremacy (500 VP), 2 Death Match (50 provinces),
3 Mission scenario.
