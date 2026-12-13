Please see the Wiki!

How it works
Consider two overlapping rectangular bodies.

Before processing
text
Material A:  |AAAAAAAAAAAAAAAAAAAA|
Material B:            |BBBBBBBBBBBBBBBBBBBB|

Combined:    |AAAAAAAAAAXXXXXXXXXXBBBBBBBBBB|
                       └────────┘
                         Overlap

After processing
Viewed from the side, the overlapping region alternates between the two materials:

text
              Material A   Overlap    Material B
              ──────────  ──────────  ──────────

Layer 10      AAAAAAAAAA  BBBBBBBBBB  BBBBBBBBBB
Layer  9      AAAAAAAAAA  AAAAAAAAAA  BBBBBBBBBB
Layer  8      AAAAAAAAAA  BBBBBBBBBB  BBBBBBBBBB
Layer  7      AAAAAAAAAA  AAAAAAAAAA  BBBBBBBBBB
Layer  6      AAAAAAAAAA  BBBBBBBBBB  BBBBBBBBBB
Layer  5      AAAAAAAAAA  AAAAAAAAAA  BBBBBBBBBB
Layer  4      AAAAAAAAAA  BBBBBBBBBB  BBBBBBBBBB
Layer  3      AAAAAAAAAA  AAAAAAAAAA  BBBBBBBBBB
Layer  2      AAAAAAAAAA  BBBBBBBBBB  BBBBBBBBBB
Layer  1      AAAAAAAAAA  AAAAAAAAAA  BBBBBBBBBB
              ──────────────────────────────────
                         Print bed

Each material retains its original geometry outside the overlapping region.

The resulting bodies have:

No overlapping volume.
No intentionally introduced gaps.
An alternating, mechanically interleaved interface.
The same combined exterior geometry as the original bodies.
Support for arbitrarily shaped overlapping regions.
Adjustable parameters
Parameter	Default	Description
layer_height	0.2	Normal slicer layer height
first_layer_height	0.2	Slicer initial layer height
model_height	20	Height from the print bed to the highest geometry
z_offset	0	Print bed Z coordinate
layers_per_material	1	Number of consecutive layers assigned to each material
reverse_order	false	Swaps which material owns the first layer
mask_size	500	XY dimensions of the cutting slabs
mask_center	[0,0]	XY center of the cutting slabs

Exporting for multi-material printing
Set output = "Material A";
Press F6 to render.
Export as Material_A.stl.
Set output = "Material B";
Press F6 again.
Export as Material_B.stl.
Import both files into your slicer as parts of the same multi-material object, preserving their relative positions.
Assign the respective extruders or materials.
Do not export using "Both" because this can merge the complementary solids into a single solid, losing the material boundaries.

Important slicing considerations
Because OpenSCAD is generating the alternating geometry before slicing, rather than during slicing as Cura does, the following are important:

Match the OpenSCAD layer height to the slicer's layer height exactly.
Match the initial layer height separately.
Disable adaptive or variable layer heights.
Disable additional alternate mesh removal in the slicer.
Avoid additional mesh overlap compensation.
Ensure mask_size encompasses the entire overlapping region.
Ensure model_height covers the full model.
Avoid independently repositioning, rotating, or scaling the exported bodies.
For complex models, rendering may take considerable time because a 100 mm tall model printed at 0.2 mm requires 500 layers and approximately 250 Boolean cutting slabs.

The advantage of this approach is that the alternating material interface is embedded directly into the exported geometry, making it usable in slicers that do not natively support Cura's Alternate Mesh Removal feature.

Regarding Convexity:

Recommended values
Geometry	Suggested starting convexity
Simple solid cube	1
Solid sphere	1
Hollow sphere	2
Simple mechanical component	5
General imported STL	10
Complex mechanical assembly	20
Highly intricate lattice	50–100+
These are starting estimates rather than guaranteed values. The OpenSCAD manual suggests that 10 is sufficient for most cases.
