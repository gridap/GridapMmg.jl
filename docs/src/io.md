# Medit files

MMG's native format is Medit: `.mesh` (ASCII) or `.meshb` (binary) for meshes,
`.sol` for metrics and level sets.

```@example io
using Gridap, GridapMmg

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (4, 4)))
dir = mktempdir()

# The mesh, and optionally a metric and/or a level set
files = writemesh(model, joinpath(dir, "model.mesh"); metric = x -> 0.05)
basename.(files)
```

The returned files can be used with the MMG executables, e.g.
`mmg2d_O3 model.mesh -sol model.sol`. To read a mesh:

```@example io
model2 = MmgDiscreteModel(joinpath(dir, "model.mesh"))
num_cells(model2)
```

`DiscreteModelFromFile` also accepts Medit files:

```@example io
model3 = DiscreteModelFromFile(joinpath(dir, "model.mesh"))
num_cells(model3)
```

The MMG library (and therefore the model type) is chosen from the file:
`MMG2D` for 2D meshes, `MMG3D` for 3D meshes with tetrahedra, `MMGS` for 3D
meshes without them. Pass `library` (e.g. `library = MMGS()`) to override it.

Medit files store integer references only, not tag names. Models read from
file get one tag per `(dimension, reference)` pair, named `"vertex_<ref>"`,
`"edge_<ref>"`, `"facet_<ref>"` or `"cell_<ref>"`. For example, the boundary
edges of a 2D mesh with reference `3` are in the tag `"facet_3"`:

```@example io
get_face_labeling(model2).tag_to_name
```

The labels written by `writemesh` are Gridap's entities, so a model written
and read back has the same entities, under these generic tag names.
