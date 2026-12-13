# # Two materials: a body-fitted inclusion
#
# ![](../docs/src/assets/two_materials.png)
#
# Heat conduction `-∇⋅(κ∇u) = 1` in the unit square with `u = 0` on the
# boundary, around a flower-shaped inclusion with a conductivity 100 times
# larger. The inclusion is described by a level set, and
# [`remesh_levelset`](@ref) builds a mesh that fits it: the interface is made
# of mesh edges, so the jump of `κ` is captured exactly.

using Gridap
using GridapMmg

# ## Geometry
#
# The inclusion is the region `φ < 0` of a level set in polar coordinates.

function φ(x)
  r = x - Point(0.5, 0.5)
  θ = atan(r[2], r[1])
  return sqrt(r ⋅ r) - (0.25 + 0.06 * cos(5θ))
end

# Remesh a Cartesian model so that `φ = 0` is made of mesh edges. The level
# set is sampled at the vertices of this model, which must be fine enough to
# describe the petals. `hmax` bounds the mesh size, and the Hausdorff distance
# `hausd` controls how closely the edges follow the curved interface:

model0 = simplexify(CartesianDiscreteModel((0, 1, 0, 1), (40, 40)))
model = remesh_levelset(model0, φ; hmax = 0.03, hausd = 1e-3,
  inside = "inclusion", outside = "matrix", interface = "interface")

# The model has the tags of the original one (`"boundary"`, ...) and three new
# ones: `"inclusion"` (`φ < 0`), `"matrix"` (`φ > 0`) and `"interface"`.

Ω = Triangulation(model)
Ω_in = Triangulation(model; tags = "inclusion")
Ω_out = Triangulation(model; tags = "matrix")
dΩ_in, dΩ_out, dΩ = Measure(Ω_in, 2), Measure(Ω_out, 2), Measure(Ω, 2)

# ## FE problem
#
# Each material is integrated on its own triangulation:

κ_in, κ_out = 100.0, 1.0
reffe = ReferenceFE(lagrangian, Float64, 1)
V = TestFESpace(model, reffe; dirichlet_tags = "boundary")
U = TrialFESpace(V, 0.0)
a(u, v) = ∫(κ_in * ∇(u) ⋅ ∇(v))dΩ_in + ∫(κ_out * ∇(u) ⋅ ∇(v))dΩ_out
l(v) = ∫(v)dΩ
uh = solve(AffineFEOperator(a, l, U, V))

# ## Heat flux through the interface
#
# `Interface(Ω_in, Ω_out)` is the skeleton between both materials, on which
# `.plus` is the inclusion side. All the heat produced in the inclusion leaves
# it through the interface:
#
# ```math
# -\int_Γ κ_{in} ∇u ⋅ n_Γ \, dΓ = \int_{Ω_{in}} 1 \, dΩ.
# ```
#
# Both sides agree up to the error of the P1 gradient (a few percent here).

Γ = Interface(Ω_in, Ω_out)
dΓ = Measure(Γ, 2)
n_Γ = get_normal_vector(Γ)
flux = -sum(∫(κ_in * (∇(uh).plus ⋅ n_Γ.plus))dΓ)
area = sum(∫(1)dΩ_in)
println("interface length: ", sum(∫(1)dΓ))
println("heat flux through the interface: $flux, heat produced inside: $area")

# ## Output

outdir = mkpath(joinpath(@__DIR__, "output"))
writevtk(Ω, joinpath(outdir, "two_materials"), cellfields = ["uh" => uh])
