# TENON — Woodworking Joinery Calculator Suite for DM42

A set of HP-42S/DM42 programs for dimensioning frame-and-panel joinery, angled through-tenon brackets, linear layout/spacing, and woodshop calculations. Default parameters are based on the Ogee 91-501 rail-and-stile router bit set (7/16" groove depth, 1/4" slot thickness).

## Quick Start

```
XEQ "TNSET"                    @ initialize defaults (run once)
15 ENTER 24 XEQ "RPANL"       @ Tw=15, Th=24
  -> Rcut=11.375               @ XEQ "IMP" -> Z=11, Y=3, X=8
  R/S -> PnlW=11.375           @ (same as Rcut)
  R/S -> PnlH=20.375           @ XEQ "IMP" -> Z=20, Y=3, X=8
```

Angled through-tenon bracket:

```
XEQ "BRKT"                     @ prompt for U, S, OU, OS, T, W
  U=10.5  R/S                  @ upright/wall span
  S=13.5  R/S                  @ shelf/desktop span
  OU=1.5  R/S                  @ upright offset (to brace centerline)
  OS=1.5  R/S                  @ shelf/desktop offset (to brace centerline)
  T=0.75  R/S                  @ wall & desktop member thickness
  W=1.5   R/S                  @ brace width in bracket plane (0 for centerline)
    -> AANG=36.8699            @ desktop-end angle (R/S)
    -> UANG=53.1301            @ upright-end angle (R/S)
    -> SSHRT=13.4375           @ short-to-short shoulder (XEQ "IMP" -> 13 7/16")
    -> SLONG=16.5625           @ long-to-long shoulder (XEQ "IMP" -> 16 9/16")
    -> TOTL=18.75              @ overall blank length (XEQ "IMP" -> 18 3/4")
```

Evenly pack `N` objects in a linear space (e.g., 3 cabinets on a 96" wall):

```
XEQ "PACK"                     @ prompt for L, W, G, N
  L=96    R/S                  @ total linear space
  W=24    R/S                  @ object width
  G=3     R/S                  @ gap between adjacent objects
  N=3     R/S                  @ number of objects
    -> EDGE=9                  @ end margin on each side (R/S)
    -> C1=21                   @ center of object 1 (R/S)
    -> C2=48                   @ center of object 2 (R/S)
    -> C3=75                   @ center of object 3 (R/S)
```

Decimal to fraction:

```
11.375 XEQ "IMP"               @ -> Z=11, Y=3, X=8  (11 3/8")
XEQ "METRC"                    @ -> X=11.375         (back to decimal)
```

Or use the menu: `XEQ "TENON"` then press a menu key.

## Programs

### Joinery

| Program | Description | Inputs | Outputs |
|---------|-------------|--------|---------|
| **RPANL** | Raised panel door dimensions | Y=Tw, X=Th | Rcut, PnlW, PnlH (VIEW/STOP) |
| **BRKT** | Angled through-tenon bracket layout | INPUT U, S, OU, OS, T, W | AANG, UANG, SSHRT, SLONG, TOTL (VIEW/STOP) |
| **BRKS** | Bracket angle/offset equation (`SOLVER`) | Any 4 of U, S, OU, OS, AANG | Solves for the 5th (shared with `BRKT`) |
| **PACK** | Evenly pack N objects in linear space | INPUT L, W, G, N | EDGE, C1..CN (VIEW/AVIEW/STOP) |

### Unit Conversion (stack-based)

| Program | Description | Stack In | Stack Out |
|---------|-------------|----------|-----------|
| **IMP** | Decimal to imperial fraction (power-of-2 denom, max 64) | X=decimal | Z=whole, Y=numer, X=denom |
| **METRC** | Imperial fraction to decimal | Z=whole, Y=numer, X=denom | X=decimal |

### Support Programs

| Program | Purpose |
|---------|---------|
| **TNSET** | Initialize/reset default parameters |
| **TENON** | Master menu |

## Variables

### Parameters (defaults set by TNSET)

| Variable | Description | Default |
|----------|-------------|---------|
| `Sw` | Stile face width | 2.25" (2-1/4") |
| `Rw` | Rail face width | 2.25" (2-1/4") |
| `Pw` | Profile / groove depth | 0.4375" (7/16") |

Change a parameter anytime: `2.5 STO "Sw"`. Run `XEQ "TNSET"` to reset all to defaults.

### Results (stored by RPANL)

| Variable | Description | Unit |
|----------|-------------|------|
| `Rcut` | Rail cut length (length of each rail piece) | in |
| `PnlW` | Panel raw stock width (groove-to-groove horizontal span) | in |
| `PnlH` | Panel raw stock height (groove-to-groove vertical span) | in |

### Inputs & Results (BRKT)

| Variable | Description | Unit |
|----------|-------------|------|
| `U` | Upright / wall inside face length (inside corner to outer end) | in |
| `S` | Shelf / desktop inside face length (inside corner to outer end) | in |
| `OU` | Setback inward from outer end of `U` to brace centerline | in |
| `OS` | Setback inward from outer end of `S` to brace centerline | in |
| `T` | Thickness of wall and desktop mating members (determines tenon length) | in |
| `W` | Brace width in the plane of the bracket (`0` for pure centerline lengths) | in |
| `AANG` | Angle where bracket meets the shelf / desktop | degrees |
| `UANG` | Angle where bracket meets the upright / wall | degrees |
| `SHLD` | Centerline shoulder-to-shoulder length along the bracket | in |
| `DELT` | Half-width miter offset `(W/2) * (1/tan(AANG) + 1/tan(UANG))` | in |
| `SSHRT` | Short-to-short (inner) shoulder length (`SHLD - DELT`) | in |
| `SLONG` | Long-to-long (outer) shoulder length (`SHLD + DELT`) | in |
| `TOTL` | Overall rough blank length (`SLONG + T/sin(AANG) + T/sin(UANG)`) | in |

### Inputs & Results (PACK)

| Variable | Description | Unit |
|----------|-------------|------|
| `L` | Total available linear space | in |
| `W` | Width of each object | in |
| `G` | Gap between adjacent objects | in |
| `N` | Number of objects ($N \ge 1$) | count |
| `D` | Center-to-center pitch ($W + G$) | in |
| `SPAN` | Total occupied span ($N \cdot W + (N - 1) \cdot G$) | in |
| `EDGE` | End margin on each side (negative = overflow per side) | in |
| `POS` | Center position of the currently displayed object (also in X at each `STOP`) | in |

### Flag 09

Tracks whether defaults have been initialized. Prevents `TNSET` from overwriting user-modified parameters on repeat `TENON`/`RPANL` calls. Clear with `CF 09` to force re-initialization.

## TENON Menu

`XEQ "TENON"` displays a programmable menu:

```
Page 1:  IMP  METRC  RPANL  BRKT  PACK  TNSET
```

Set up your stack, then press a menu key to run that function. Press **EXIT** to leave the menu.

## Loading onto DM42 / Free42

1. Convert `tenon.hp42s` to binary:
   - **Online:** paste into the [SwissMicros encoder](https://technical.swissmicros.com/decoders/dm42/) and click Encode
   - **CLI:** use `txt2raw` from the [Free42 distribution](https://thomasokken.com/free42/)
2. **DM42:** connect via USB, copy the `.raw` file, import via file manager
3. **Free42 desktop:** File > Import Programs, select the `.raw` file

## Formulas Reference

### Raised Panel Door Dimensions — `RPANL`

A raised panel door consists of a frame (two vertical stiles and two horizontal rails) surrounding a floating panel. The stiles run the full height of the door; the rails fit between them with tongues that extend into grooves cut by the rail-and-stile router bit set.

#### Rail Cut Length

$$R_{cut} = T_w - 2 S_w + 2 P_w$$

The rail's physical length: total door width minus both stile widths, plus two tongue extensions that seat into the stile grooves.

| Symbol | Variable | Description |
|--------|----------|-------------|
| $T\_w$ | `Tw` | Total door width |
| $S\_w$ | `Sw` | Stile face width (default 2-1/4") |
| $P\_w$ | `Pw` | Groove depth / tongue length (default 7/16") |
| $R\_{cut}$ | `Rcut` | Rail cut length |

#### Panel Raw Stock

$$W_{panel} = T_w - 2 S_w + 2 P_w$$

$$H_{panel} = T_h - 2 R_w + 2 P_w$$

The panel raw stock spans from groove bottom to groove bottom in each direction. The width uses stile width $S\_w$ (panel sits between stiles); the height uses rail width $R\_w$ (panel sits between rails).

| Symbol | Variable | Description |
|--------|----------|-------------|
| $T\_h$ | `Th` | Total door height |
| $R\_w$ | `Rw` | Rail face width (default 2-1/4") |
| $W\_{panel}$ | `PnlW` | Panel raw stock width (= $R\_{cut}$) |
| $H\_{panel}$ | `PnlH` | Panel raw stock height |

#### Stile Cut Length

Stiles run the full door height: stile length $= T\_h$. No computation needed.

> **Example:** A 15" x 24" cabinet door with default 2-1/4" stiles/rails and 7/16" Ogee profile:
>
> ```
> 15 ENTER 24 XEQ "RPANL"
>   -> Rcut=11.375               @ XEQ "IMP" -> 11 3/8"
>   R/S -> PnlW=11.375
>   R/S -> PnlH=20.375           @ XEQ "IMP" -> 20 3/8"
> ```
>
> Cut list:
> - **2 stiles:** 2-1/4" x 24"
> - **2 rails:** 2-1/4" x 11-3/8"
> - **1 panel:** 11-3/8" x 20-3/8"

### Angled Through-Tenon Bracket — `BRKT`

Computes miter angles, short-to-short and long-to-long shoulder lengths, and overall rough blank length for a diagonal brace of width $W$ (in the plane of the bracket) spanning a perpendicular upright/wall member and shelf/desktop member of thickness $T$. `U` and `S` are **inside-face lengths** (from the inside corner to each free end, independent of how the corner joint is rabbeted or butted). Offsets `OU` and `OS` are measured inward from the free ends of `U` and `S` to the **brace centerline** (set `W = 0` for pure centerline lengths).

```
  ┌────────────────────────────────────────────┐ ▲
  │            Desktop / Shelf (S)             │ T
  ├────┬───────────────────────────────────────┘ ▼
  │    │◀────────── S (inside face) ──────────▶│
  │    │◀──── A = S - OS ────▶│◀───── OS ─────▶│
  │    │ (inside corner)     ╱ AANG
  │  U │                  ╱
  │    │               ╱  SHLD (brace centerline)
  │    │ B = U - OU ╱
  │    │         ╱
  │    │   UANG╱
  │    │◀── tick (OU from bottom)
  │    │ ▲
  │    │ │ OU
  │    │ ▼
  └────┘
  ◀─T─▶
```

```
                 SSHRT = SHLD - Δ (inner edge)
              ╱──────────────────────────────╲       ▲
            ╱  UANG    SHLD (centerline)  AANG ╲     W (brace width)
          ╱──────────────────────────────────────╲   ▼
                SLONG = SHLD + Δ (outer edge)

  │◀─ T/sin(UANG) ─▶│◀────── SLONG ──────▶│◀─ T/sin(AANG) ─▶│
  │◀──────────────────────── TOTL ─────────────────────────▶│
```

#### Effective Legs & Centerline Shoulder Length

$$A = S - O_S \qquad B = U - O_U$$

$$\text{SHLD} = \sqrt{A^2 + B^2}$$

#### Miter Angles

$$\text{AANG} = \operatorname{atan2}(B, A) \qquad \text{UANG} = 90^\circ - \text{AANG}$$

#### Short & Long Shoulder Lengths

Each angled shoulder cut shifts the outer edge longer and the inner edge shorter by $\Delta$ relative to the centerline (brace thickness perpendicular to the bracket plane has no effect):

$$\Delta = \frac{W}{2}\left(\frac{1}{\tan(\text{AANG})} + \frac{1}{\tan(\text{UANG})}\right)$$

$$\text{SSHRT} = \text{SHLD} - \Delta \qquad \text{SLONG} = \text{SHLD} + \Delta$$

To avoid overhanging the ends of $S$ or $U$, keep $O\_S \ge \dfrac{W}{2\sin(\text{AANG})}$ and $O\_U \ge \dfrac{W}{2\sin(\text{UANG})}$.

#### Overall Blank Length (Including Angled Through-Tenons)

Because each tenon passes at angle $\theta$ through a mating member of perpendicular thickness $T$, the tenon length along the brace axis is $T / \sin(\theta)$. Adding both tenons to $\text{SLONG}$ gives the overall tip-to-tip blank length (exact for a 2-shoulder full-width tenon, and a safe flush-trim upper bound for a 4-shoulder tenon):

$$\text{TOTL} = \text{SLONG} + \frac{T}{\sin(\text{AANG})} + \frac{T}{\sin(\text{UANG})}$$

At each `STOP`, the displayed value is left in `X` so you can run `XEQ "IMP"` immediately to read the imperial fraction.

| Symbol | Variable | Description |
|--------|----------|-------------|
| $U$ | `U` | Upright / wall inside face length (inside corner to outer end) |
| $S$ | `S` | Shelf / desktop inside face length (inside corner to outer end) |
| $O\_U$ | `OU` | Setback inward from outer end of `U` to brace centerline |
| $O\_S$ | `OS` | Setback inward from outer end of `S` to brace centerline |
| $T$ | `T` | Thickness of wall and desktop mating members |
| $W$ | `W` | Brace width in the plane of the bracket (`0` for centerline only) |
| $\text{AANG}$ | `AANG` | Angle at shelf / desktop end (degrees) |
| $\text{UANG}$ | `UANG` | Angle at upright / wall end (degrees) |
| $\text{SHLD}$ | `SHLD` | Centerline shoulder-to-shoulder length |
| $\Delta$ | `DELT` | Half-width miter offset |
| $\text{SSHRT}$ | `SSHRT` | Short-to-short (inner) shoulder length |
| $\text{SLONG}$ | `SLONG` | Long-to-long (outer) shoulder length |
| $\text{TOTL}$ | `TOTL` | Overall blank length including both angled through-tenons |

> **Example:** A 1-1/2" wide brace ($W = 1.5\text{"}$) with $U = 10.5\text{"}$, $S = 13.5\text{"}$, centerline offsets $O\_U = O\_S = 1.5\text{"}$ (giving a 9" × 12" effective triangle), and 3/4" ($T = 0.75\text{"}$) mating members:
>
> ```
> XEQ "BRKT"
>   U=10.5   R/S
>   S=13.5   R/S
>   OU=1.5   R/S
>   OS=1.5   R/S
>   T=0.75   R/S
>   W=1.5    R/S
>     -> AANG=36.8699
>     R/S -> UANG=53.1301
>     R/S -> SSHRT=13.4375       @ XEQ "IMP" -> 13 7/16"
>     R/S -> SLONG=16.5625       @ XEQ "IMP" -> 16 9/16"
>     R/S -> TOTL=18.75          @ XEQ "IMP" -> 18 3/4"
> ```
>
> Centerline `SHLD` $= 15\text{"}$, $\Delta = 1.5625\text{"}$ (1-9/16"), desktop tenon $= 1.25\text{"}$ (1-1/4"), upright tenon $= 0.9375\text{"}$ (15/16"), overall blank $= 16.5625 + 1.25 + 0.9375 = 18.75\text{"}$ (18-3/4").

### Bracket Angle / Offset Solver — `BRKS` (`SOLVER`)

A companion to `BRKT` designed for the DM42's built-in **SOLVER** (`shift` + `7`). Models the leg-and-angle relationship as a single equation:

$$(U - O_U) - (S - O_S)\tan(\text{AANG}) = 0$$

Enter any 4 of `U`, `S`, `OU`, `OS`, `AANG` and press the softkey for the 5th to solve for it. Because `BRKS` shares the same global variables as `BRKT`, you can immediately run `XEQ "BRKT"` afterward and press `R/S` through the pre-filled prompts to compute `UANG`, `SHLD`, and `TOTL`.

> **Example:** Given $U = 10.5\text{"}$, $S = 13.5\text{"}$, $O\_U = 1.5\text{"}$, and a desired brace angle $\text{AANG} = 45^\circ$, find $O\_S$:
>
> ```
> shift+7 (SOLVER) -> BRKS
>   10.5 [U]   13.5 [S]   1.5 [OU]   45 [AANG]
>   [OS] -> 4.5                  @ OS=4.5" gives a 9" x 9" (45°) triangle
> XEQ "BRKT"                     @ R/S through pre-filled values for SHLD & TOTL
> ```

### Evenly Pack Objects in Linear Space — `PACK`

Centers $N$ identical objects of width $W$ separated by fixed gaps $G$ inside a linear span $L$ (for example, spacing wall cabinets on French cleats, hooks, shelves, or drawer pulls).

#### Pitch, Span & End Margin

$$D = W + G$$

$$\text{SPAN} = N \cdot W + (N - 1) \cdot G$$

$$\text{EDGE} = \frac{L - \text{SPAN}}{2}$$

If $\text{SPAN} > L$, $\text{EDGE}$ (and potentially $C_1$) will be negative — negative outcomes indicate that the objects and gaps exhaust the available space $L$, with $\text{EDGE}$ reporting the exact overflow per side. Inputs are not validated; `PACK` assumes $L > 0$, $W > 0$, $G \ge 0$, and integer $N \ge 1$.

#### Object Center Positions

$$C_k = \text{EDGE} + \frac{W}{2} + (k - 1) \cdot D \qquad (k = 1, 2, \dots, N)$$

At each `STOP`, the displayed value is also left in the `X` register so you can run `XEQ "IMP"` immediately to convert it to an imperial fraction before pressing `R/S` for the next position.

| Symbol | Variable | Description |
|--------|----------|-------------|
| $L$ | `L` | Total available linear space |
| $W$ | `W` | Width of each object |
| $G$ | `G` | Fixed gap between adjacent objects |
| $N$ | `N` | Number of objects ($N \ge 1$) |
| $D$ | `D` | Center-to-center spacing (pitch) |
| $\text{SPAN}$ | `SPAN` | Total width occupied by all objects and gaps |
| $\text{EDGE}$ | `EDGE` | Distance from each end of $L$ to the outer edge of the first/last object |
| $C\_k$ | `POS` | Center position of the $k$-th object measured from the left end |

> **Example:** Three 24" cabinets with 3" gaps centered on a 96" wall:
>
> ```
> XEQ "PACK"
>   L=96    R/S
>   W=24    R/S
>   G=3     R/S
>   N=3     R/S
>     -> EDGE=9
>     R/S -> C1=21
>     R/S -> C2=48
>     R/S -> C3=75
> ```
>
> Pitch $D = 27\text{"}$, total span $\text{SPAN} = 78\text{"}$, leaving 9" on each end. Works identically for even counts (e.g., $L=96, W=18, G=2.5, N=4 \rightarrow \text{EDGE}=8.25, C\_1=17.25, C\_2=37.75, C\_3=58.25, C\_4=78.75$).

### Decimal to Imperial Fraction — `IMP`

Converts a decimal value to whole number + fraction with the smallest power-of-2 denominator (2, 4, 8, 16, 32, or 64). If no exact match exists, falls back to the nearest 64th.

Results are left on the stack: Z=whole, Y=numerator, X=denominator.

> **Examples:**
>
> ```
> 11.375 XEQ "IMP"       @ Z=11, Y=3, X=8    (11 3/8")
> 2.4375 XEQ "IMP"       @ Z=2,  Y=7, X=16   (2 7/16")
> 8.5 XEQ "IMP"          @ Z=8,  Y=1, X=2    (8 1/2")
> 5 XEQ "IMP"            @ Z=5,  Y=0, X=1    (5")
> ```
>
> Chain with RPANL:
>
> ```
> XEQ "RPANL"             @ Tw=15, Th=24 -> Rcut=11.375
> RCL "Rcut" XEQ "IMP"   @ Z=11, Y=3, X=8    (11 3/8")
> ```

### Imperial Fraction to Decimal — `METRC`

Converts a fraction on the stack back to a decimal value. The inverse of `IMP`.

$$X_{result} = Z + \frac{Y}{X}$$

> **Examples:**
>
> ```
> 11 ENTER 3 ENTER 8 XEQ "METRC"    @ X=11.375
> 2 ENTER 7 ENTER 16 XEQ "METRC"    @ X=2.4375
> ```
>
> Round-trip: `11.375 XEQ "IMP" XEQ "METRC"` → `X=11.375`
