# 3D-Printable Fountain Pen

A parametric fountain pen modelled in [OpenSCAD](https://openscad.org/). It has three printed parts (barrel, section, cap) and is built around a JoWo #6 nib unit and a converter. The cap locks with a push-and-twist bayonet, and the barrel and cap can be printed smooth or with one of four surface textures.

![Hammered, pebble, dunes and bark textures on the barrel and cap](skin_compare.png)

*Left to right: `hammered`, `pebble`, `dunes`, `bark`.*

## Parts

| Part | File | What it does |
| --- | --- | --- |
| Barrel | `scad/barrel.scad` | Body of the pen. Hollow for the converter, with a female M11.5 × 0.75 thread at the mouth. |
| Section | `scad/section.scad` | Grip. Holds the nib unit (M7.5 × 0.5 internal thread), screws into the barrel, and carries the three bayonet lugs for the cap. |
| Cap | `scad/cap.scad` | Three J-slots in the mouth catch the section's lugs. An O-ring inside seals the nib and acts as the detent spring. |

Supporting files:

- `scad/threads.scad` holds the thread generator and every dimension shared between parts (joint thread, seam diameter, bayonet geometry). Each part includes it, so mating features stay in sync.
- `scad/textures.scad` is the surface texture library.
- `scad/assembly.scad` shows the assembled pen for preview only. It is not for printing.

With the default 90 mm barrel, the capped pen is about 147 mm long and 14.5 mm at its widest.

## What you need

- OpenSCAD 2021.01 or newer (the texture code uses function literals)
- A JoWo #6 nib unit
- A converter up to 7.5 mm in diameter
- A 9.5 × 1.0 mm nitrile O-ring (ID × cross-section) for the cap

## Printing

Pre-rendered STLs for the pebble texture are in `stl/`:

- `stl/barrel_pebble.stl`
- `stl/cap_pebble.stl`

There is no section STL in the repo, so export one from `scad/section.scad`. The section is always smooth.

Orientation:

- **Barrel:** mouth up, so the internal thread's axis is vertical.
- **Cap:** finial down, mouth up.

The internal steps and cavity roofs in both parts are cut at 45° so they print without supports in those orientations.

### Exporting other variants

Open a part in OpenSCAD and change `texture` in the Customizer, or export from the command line:

```sh
openscad -o stl/barrel_dunes.stl -D 'texture="dunes"' scad/barrel.scad
openscad -o stl/cap_dunes.stl    -D 'texture="dunes"' scad/cap.scad
openscad -o stl/section.stl      scad/section.scad
```

`texture` accepts `none`, `hammered`, `pebble`, `dunes` or `bark`.

## Assembly

1. Screw the nib unit into the nib end of the section.
2. Fit the converter to the nib unit.
3. Screw the section into the barrel.
4. Seat the O-ring in its pocket inside the cap.
5. To cap the pen, push the cap on and twist it 45° clockwise (the same motion as closing a jar lid) until it clicks. This is the same direction that tightens the section into the barrel, so capping never loosens the section.

## Customizing

Every part sets `cutaway = true` to slice the model in half for inspection, and prints its key wall thicknesses and fit numbers to the OpenSCAD console when rendered.

Parameters you are most likely to change:

| Parameter | File | Default | Purpose |
| --- | --- | --- | --- |
| `texture` | `barrel.scad`, `cap.scad` | `"none"` | Surface texture |
| `barrel_len` | `barrel.scad` | 90 | Barrel length |
| `cav_extra` | `cap.scad` | 10 | Extra cavity length in the cap beyond what the nib needs |
| `conv_reach` | `barrel.scad` | 77 | Measured length of your converter behind the nib housing thread. The console reports whether it fits. |
| `nt_clr` | `section.scad` | 0.10 | Radial clearance on the nib unit thread. Tune after a test print. |
| `tap_mode` | `section.scad` | `false` | Leave a plain 7.0 mm bore to tap M7.5 × 0.5 by hand instead of printing the thread |
| `joint_clr_m`, `joint_clr_f` | `threads.scad` | 0.05 | Radial clearance on the section/barrel thread |
| `bay_clr_c`, `bay_clr_a` | `threads.scad` | 0.15, 0.12 | Bayonet slot clearances |
| `tex_depth`, `tex_seed` | `textures.scad` | 0.45, 7 | Texture carve depth and random layout |

If you change `barrel_len`, change it in `assembly.scad` as well: the assembly preview keeps its own copy.

### Textures

Textures only carve inward from the smooth profile, so the outer diameter, the seam between cap and barrel, and every fit are unchanged by the texture choice. A wall guard keeps at least `tex_min_wall` (0.9 mm) of material everywhere, so the texture fades out by itself near thin areas such as the thread mouth.

## Repository layout

```
scad/   OpenSCAD sources
stl/    Pre-rendered STLs (pebble barrel and cap)
skin_compare.png   Texture comparison render
```
