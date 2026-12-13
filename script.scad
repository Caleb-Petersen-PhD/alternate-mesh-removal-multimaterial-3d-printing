/*
    Alternate Mesh Removal
    ----------------------
    Replicates Cura's "Alternate Mesh Removal"
    using alternating horizontal Boolean masks.

    Compatible with native OpenSCAD geometry
    and imported STL files.

    All dimensions in millimeters.
*/


/* [Print Settings] */

// Normal printing layer height
layer_height = 0.2;

// Initial printing layer height
first_layer_height = 0.2;

// Maximum Z height of the model
model_height = 200;

// Z coordinate of the print bed
z_offset = 0;

// Number of consecutive layers per material
layers_per_material = 1;

// Reverse which material owns the first layer
reverse_order = false;


/* [Output Settings] */

// Select which geometry to display or export
output = "Both"; // [Both, Material A, Material B, Original, Overlap, Mask]

// Horizontal size of cutting planes
mask_size = 500;

// Center of cutting planes
mask_center = [0, 0];

// Material colors
color_A = "RoyalBlue";
color_B = "OrangeRed";


/* [Model Definitions] */

// Replace these modules with your own geometry.

module material_A()
{
    import("Part_A.stl", convexity = 10);
}

module material_B()
{
    import("Part_B.stl", convexity = 10);
}


/* [Hidden] */

assert(layer_height > 0);
assert(first_layer_height > 0);
assert(model_height > 0);
assert(layers_per_material >= 1 &&
       layers_per_material == floor(layers_per_material));


// Calculate required number of print layers
layer_count = 1 + ceil(
    max(0, model_height - first_layer_height)
    / layer_height
);


// Calculate bottom Z coordinate of a layer
function layer_z(i) =
    z_offset +
    (i == 0
        ? 0
        : first_layer_height + (i - 1) * layer_height);


// Generate alternating horizontal slabs.
// The slabs represent layers owned by material A.

module alternating_mask()
{
    start_layer = reverse_order ? layers_per_material : 0;
    period = 2 * layers_per_material;

    if (start_layer < layer_count)
        union()
        {
            for (i = [start_layer : period : layer_count - 1])
            {
                bottom = layer_z(i);
                top = layer_z(i + layers_per_material);

                translate([
                    mask_center[0] - mask_size / 2,
                    mask_center[1] - mask_size / 2,
                    bottom
                ])
                    cube([
                        mask_size,
                        mask_size,
                        top - bottom
                    ]);
            }
        }
}


// Original intersecting volume

module overlap()
{
    intersection()
    {
        material_A();
        material_B();
    }
}


// Material A:
// Remove material B only where the mask is absent.

module processed_A()
{
    difference()
    {
        material_A();

        difference()
        {
            material_B();
            alternating_mask();
        }
    }
}


// Material B:
// Remove material A only where the mask is present.

module processed_B()
{
    difference()
    {
        material_B();

        intersection()
        {
            material_A();
            alternating_mask();
        }
    }
}


// Output selection

if (output == "Both")
{
    color(color_A)
        processed_A();

    color(color_B)
        processed_B();
}

else if (output == "Material A")
{
    color(color_A)
        processed_A();
}

else if (output == "Material B")
{
    color(color_B)
        processed_B();
}

else if (output == "Original")
{
    color(color_A, 0.6)
        material_A();

    color(color_B, 0.6)
        material_B();
}

else if (output == "Overlap")
{
    color("LimeGreen")
        overlap();
}

else if (output == "Mask")
{
    color("Gold")
        alternating_mask();
}


// Diagnostic information

echo("Layer height:", layer_height);
echo("First layer height:", first_layer_height);
echo("Total layers:", layer_count);
echo("Layers per material:", layers_per_material);
echo("Output:", output);
