# Level sets

[`remesh_levelset`](@ref) discretizes the isoline (2D) or isosurface (3D)
`φ = isovalue` of a level-set function `φ` as a conforming interface, and
remeshes. The result is a body-fitted model of both sides.

```@example ls
using Gridap, GridapMmg

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (20, 20)))
φ(x) = sqrt((x[1] - 0.5)^2 + (x[2] - 0.5)^2) - 0.3      # a circle of radius 0.3
model2 = remesh_levelset(model, φ; hmax = 0.02)
nothing # hide
```

New tags are added:

- `"inside"`: the cells where `φ < isovalue`,
- `"outside"`: the cells where `φ > isovalue`,
- `"interface"`: the facets on `φ = isovalue`.

```@example ls
Ω_in = Triangulation(model2; tags = "inside")
Γ = Triangulation(ReferenceFE{1}, model2; tags = "interface")
sum(∫(1)Measure(Ω_in, 2)), sum(∫(1)Measure(Γ, 2))      # ≈ π 0.3², 2π 0.3
```

The tags of the original model are kept, and contain both sides: here,
`"interior"` holds all the cells and `"boundary"` the outer boundary.

## Options

- `φ` is anything accepted by [`GridapMmg.vertex_values`](@ref): a function,
  a `CellField` (e.g. an FE function from a level-set method) or vertex values.
- `isovalue` (default `0`): the level to discretize.
- `inside`, `outside`, `interface`: names of the new tags.
- `adapt` (default `false`): when `true`, reset any existing `inside`, `outside`
  and `interface` entities on `model` before discretizing `φ`, so repeated calls
  adapt the mesh to an evolving level-set function while keeping all other
  boundary tags, internal interfaces and background materials. By default,
  `adapt = true` also disables sharp angle detection (`angle = 0`, equivalent to
  `-nr`) and enables small disconnected component removal (`rmc = 0.0`, MMG's
  default `1e-5` threshold, equivalent to `-rmc`); both can be overridden via
  keyword arguments. When `adapt = false`, existing entities are kept and each
  cell entity is split again.
- `metric`: target size, as in [`remesh`](@ref).
- MMG parameters, e.g. `hmin`, `hmax`, `hausd`, `hgrad`, or `rmc` to remove
  small components (parasitic bubbles) of relative volume below `rmc`.

```@example ls
model3 = remesh_levelset(model, φ; isovalue = 0.1, inside = "solid", outside = "void", interface = "Γ", hmax = 0.03)
Triangulation(model3; tags = "solid")
nothing # hide
```

## Several materials

Each cell entity (material) of the input model is split into an inside and an
outside part, and the original tags contain both parts. In 2D the materials can
be several. In 3D and for surfaces, MMG 5.8's multi-material mode is unreliable,
so `remesh_levelset` requires a single cell entity there (see
[Notes and caveats](notes.md)).

Level sets are not supported in parallel (ParMmg) yet.
