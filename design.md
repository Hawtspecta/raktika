# Design system: Avvare concept demo (based on raktika.com)

**Source and confidence:** colors marked "measured" were sampled from a screenshot of the site's "How it works" section. The site's stylesheet could not be read, so fonts, sizes, spacing, shadows and states are estimates. This design.md replaces any earlier blue palette.

## Colors

### Measured
| Token | Hex | Use |
|---|---|---|
| primary | #B4000B | eyebrow labels, icons, step numbers, buttons |
| background | #F9F9F9 | page |
| text | #1A1C1C | headings |
| textSecondary | #5C5F60 | body text |
| surfaceRose | #FEF2F2 | step 1 card |
| surfaceCream | #FFF7ED | step 2 card |
| surfacePink | #FFF1F2 | step 3 card |
| iconRose | #FEE2E2 | step 1 icon tile |
| iconCream | #FFEDD5 | step 2 icon tile |
| iconPink | #FFE4E6 | step 3 icon tile |
| badge | #F6D8DA | step number circle |
| accentRule | #F0C2C4 | short line at card bottom |

### Added for the app (not from the site)
| Token | Hex | Use |
|---|---|---|
| onPrimary | #FFFFFF | text on primary |
| primaryPressed | #8F0009 | pressed buttons |
| border | #E5E7EB | inputs, dividers |

Show errors with an icon and message, not color alone, because primary is already red.

## Typography (estimated match)
- Headings: **Libre Caslon Text**, regular weight, color `text`.
- Body and UI: **Hanken Grotesk**, 400 body, 600 to 700 buttons and labels.

| Style | Size / line height (mobile) |
|---|---|
| display | 32 / 40, serif |
| title | 24 / 32, serif |
| body | 16 / 26, sans |
| caption | 14 / 20, sans |
| eyebrow | 12 / 16, sans 700, uppercase, letter spacing 3, color `primary` |

## Shape and spacing
- Spacing scale: 4, 8, 12, 16, 24, 32, 48.
- Screen padding 24. Gap between cards 16.
- Radius: cards 20, icon tiles 14, inputs and buttons 12, badges fully round.
- Cards: 1 px white border and a very soft shadow (black at 4%, blur 24, y 8).

## Components
- **Section header:** eyebrow, serif title, centred secondary text.
- **Step card:** number circle (01), icon tile, serif title, centred description, 48 x 3 accent rule.
- **Primary button:** primary fill, white text, height 52.
- **Secondary button:** transparent, 1 px primary border, primary text.
- **Input:** white fill, 1 px border, primary border on focus.
- **Icons:** thin rounded outline, Lucide style: droplets (test), scan-line (results), sparkles (understand).

## Voice
Short, calm, direct. Site wording to take tone from: "Meet Avvare", "Take the Test", "Get Results", "Understand". Label sample results clearly and never present them as a diagnosis.
