# Retractable fountain pen (v0.1 concept)

Source: `scad/retractable.scad`. Independent of the capped pen, apart from the shared thread library.

![Outside and cutaway views: closed, door open, writing](retractable_views.png)

*Top three: outside. Bottom three: cutaway. Each set shows twist 0° (closed), 50° (door open) and 305° (writing).*

## How it works

Twisting the rear barrel turns one printed cam sleeve, which does three jobs in order:

| Twist | What happens |
| --- | --- |
| -20° | Eject position. With the tail cap off, the nib unit and converter slide out the back for filling. |
| 0° | Closed. Click. |
| 6–46° | A music-wire pushrod pulls the nose door open. |
| 50–280° | Two 3 mm balls in helical tracks drive the nib forward 33 mm. |
| 280–305° | The tracks go flat, so writing pressure cannot push the nib back. Click. |

The wire's bent rear tip rides in a groove on the sleeve. Dimples in that groove make the wire the click spring as well.

About 146 mm long closed, 15 mm at the grip, 18.8 mm at the rear barrel. About 17.5 mm of nib shows when writing.

## Printed parts

Set `part` in the Customizer: `front`, `door`, `carrier`, `sleeve`, `tail`. Use `assembly` with `twist` and `cutaway` to see it move.

## Bought parts

- JoWo #6 nib unit and a converter up to 7.5 mm in diameter
- 2 × 3 mm steel balls (nib drive)
- about 20 × 2 mm steel balls (barrel bearing)
- 1 mm music wire (pushrod and door hinge pin)
- 14 × 1 mm O-ring (sleeve neck) and 16 × 1 mm O-ring (tail cap)
- 0.5 mm silicone sheet, or a TPU print of `part="_gasket"`, for the door seal

## Assembly

1. Glue the gasket to the inside of the door. Fit the door in the nose and push the hinge pin through.
2. Put the 14 × 1 O-ring on the sleeve neck, grease it, and push the sleeve into the front body.
3. Feed the 2 mm balls through the hole on the underside while turning the sleeve. Plug the hole with wax or a dab of removable glue.
4. Bend the wire: a sideways leg at the front for the door lever, and a leg pointing inward at the rear for the cam groove. Press it into the spine.
5. Screw the nib unit and converter into the carrier. Stick the 3 mm balls in their pockets with grease.
6. Turn the sleeve to the eject position, slide the carrier in from the back, and turn to 0°.
7. Fit the 16 × 1 O-ring and screw on the tail cap.

## Not proven yet

- Nothing has been printed. Clearances (`clr`, `rot_clr`) are guesses until a test print.
- The nib and housing are simplified shapes. Measure a real unit against `nib_len`, `hsg_bare` and `hsg_r`.
- Click strength, door seal quality and nib dry-out time need a physical test.
- Print the `door` and `front` first: the hinge is the smallest and riskiest feature.
