# Bolt-action fountain pen (v0.1 concept)

Source: `scad/bolt/`. A slim retractable pen, designed for resin printing on a Formlabs Form Studio 1 at 50 µm layers.

![Outside and cutaway views: stowed, moving, writing](bolt_views.png)

11.8 mm barrel, 12.8 mm at the nose, about 150 mm long. For comparison, the capped pen is 14.5 mm and the twist pen 18.8 mm.

## How it works

The bolt is a steel M3 set screw fixed to the nib carrier, so your thumb moves the nib directly. There is no cam and no spring.

- **Gates.** Slide the bolt along the slot and tip it sideways into a gate: stowed, short reach (11.5 mm of nib) or full reach (17 mm). The gate wall takes the writing force.
- **Magnets.** A small magnet beside each gate pulls the steel bolt home and holds it.
- **Door.** A one-piece flexible flap with a built-in hinge. The nib nudges it open, it rides on the nib while you write, and it springs shut when the nib is stowed. An O-ring seals the other end of the nib chamber.
- **Refilling.** Unscrew the tail cap, tip the bolt out of its gate and slide the whole cartridge out the back. Turn the converter knob through the carrier's side windows.

## Parts to print

| File | Part | Suggested resin |
| --- | --- | --- |
| `grip.scad` | Nose and grip | Tough 1500 V2 |
| `barrel.scad` | Barrel with gated slot | Tough 1500 V2 |
| `carrier.scad` | Nib and converter carrier | Tough 1500 V2 |
| `plug.scad` | Bolt plug | Tough 1500 V2 |
| `knob.scad` | Bolt knob | Any rigid resin |
| `tail.scad` | Tail cap | Tough 1500 V2 |
| `door.scad` | Nose door | Flexible 80A V2 |

`assembly.scad` is the preview: drag `drive`. `common.scad` holds the shared dimensions.

Resin notes:

- Keep supports off the door's inner face and rim, the seat inside the nose, the bores and the threads.
- Stand the tubes close to upright so they stay round, and wash and dry the bores fully before curing.
- Cure the barrel with the tail cap fitted so the slotted end does not close up.

## Parts to buy

- JoWo #6 nib unit and a converter up to 7.5 mm in diameter
- M3 × 12 steel set screw (must be magnetic, so not stainless)
- 3 magnets, 2 × 1 mm discs
- 9 × 1 mm O-ring

## Assembly

1. Glue the door's tab into the pocket in the nose. Keep glue off the hinge.
2. Glue the magnets into the barrel.
3. Put the O-ring in the barrel socket, then glue the grip in with the door hinge in line with the gates.
4. Fit the nib unit to the front of the carrier and the converter from the back.
5. Slide in the plug, and thread the set screw through the carrier into it.
6. Slide the cartridge in from the back, screw the knob onto the bolt and fit the tail cap.
7. If the nib does not face the bolt, pull the nib and feed from the housing and turn them.

The knob has to come off only if you want to take the plug out. The slot is open at the back, so the bolt slides out with the cartridge.

## Tuning

| Parameter | File | Purpose |
| --- | --- | --- |
| `car_r`, `bore_r` | `common.scad` | Sliding fit (0.1 mm radial) |
| `conv_reach` | `common.scad` | Refill length. 38 instead of 77 gives a pen about 111 mm long. Measure your refill. |
| `show_full`, `show_short` | `common.scad` | How much nib shows in each gate |
| `preload` | `door.scad` | How hard the door springs shut |

## Not proven yet

- Nothing has been printed.
- The nib and housing are simplified shapes. `hsg_r` (4.5 mm) matters most: it leaves only 0.15 mm of clearance.
- The door's closing force, its life in contact with ink, and how long the nib stays wet need a physical test.
- Test a scrap of each cured resin in your ink before trusting it.
