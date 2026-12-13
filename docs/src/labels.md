# Labels

Remeshing preserves the face labeling of the model: a boundary condition on
`"tag_5"` or `"boundary"` of the original model is still valid on the
remeshed one.

```@example labels
using Gridap, GridapMmg

model = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (4, 4)))
labels = get_face_labeling(model)
add_tag_from_tags!(labels, "left", [7])          # the left side (entity 7)

model2 = remesh(model; hmax = 0.05)
Γ = BoundaryTriangulation(model2; tags = "left")
sum(∫(1)Measure(Γ, 1))                            # length of the left side
```

## How it works

Gridap labels every face with an *entity*: an integer shared by all the faces
of a geometric entity (a corner, a side, the interior, an interface, ...).
Tags are named groups of entities. MMG labels vertices, edges, triangles and
tetrahedra with *references*, which it preserves while remeshing.

The translation is direct: the MMG reference of a face is its entity.

- **Going to MMG**, a face is handed over only if its entity has its
  dimension, i.e. it is not interior to a larger entity: corners, ridges,
  boundary and interface facets, and all the cells. MMG keeps them: corners
  stay, ridges and interfaces are preserved as edges and surfaces.
- **Coming back**, the faces MMG returns recover their entity from their
  reference. All other faces *inherit* it from the faces around them: the
  entity of lowest dimension, then of lowest id.

Where inheritance would not recover a face's entity, those faces are handed to
MMG too, under an auxiliary reference (a *junction*) that maps back to their
entity. An example is the line where an internal surface meets the boundary:
its edges belong to a boundary entity, but they are surrounded by boundary and
internal facets alike.

The one exception goes the other way: a face that would inherit a *more
specific* entity than its own takes it. This happens when tags are added to
facets only. For example, the edges inside a tagged internal surface keep the
`interior` entity, so they and their vertices then belong to the surface's
tag. The surface is not frozen.

## Internal interfaces

Facets between cells of *different* entities (materials) are interfaces that
MMG keeps. Facets between cells of the *same* entity that carry their own
entity (e.g. a crack, or an internal boundary for a boundary condition) are
kept as well:

- in 3D, with MMG's `opnbdy` mode (`mmg3d`; with ParMmg, surfaces are then not
  remeshed, see [Parallel remeshing (ParMmg)](parallel.md));
- in 2D and on surfaces, as *required edges*, which MMG cannot move or split.
  A warning is shown.

## Models read from files

Medit files only store integer references. Models read from file get one tag
per `(dimension, reference)` pair, named `"vertex_<ref>"`, `"edge_<ref>"`,
`"facet_<ref>"` or `"cell_<ref>"` (see [Medit files](io.md)).
