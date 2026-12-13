# Generates the images of the README and the documentation (docs/src/assets).
#
#   julia --project=examples docs/images/make_images.jl [vtkdir]
#
# Runs the code of the README and of the examples, writes VTK files and renders
# them with ParaView (`pvpython`, see render.py), which must be in the PATH.
# The parallel example runs on 4 MPI processes (needs a ParMmg library). The VTK
# files are written to a temporary directory, or to `vtkdir` if given.
using Gridap
using Gridap.Geometry: get_face_labeling, get_face_mask
using GridapMmg
using MPI: mpiexec

const ROOT = joinpath(@__DIR__, "..", "..")
const ASSETS = joinpath(ROOT, "docs", "src", "assets")
const VTK = isempty(ARGS) ? mktempdir() : mkpath(ARGS[1])

include(joinpath(ROOT, "test", "readme.jl"))

# The `append = false` VTK format, which old ParaView versions read too
vtk(trian, name; kwargs...) = writevtk(trian, joinpath(VTK, name); append = false, kwargs...)

# 1 in the cells of `tag`, 0 elsewhere
in_tag(model, tag) = Float64.(get_face_mask(get_face_labeling(model), tag, num_cell_dims(model)))

function run_example(name)
  mod = Module(Symbol(name))
  Base.include(mod, joinpath(ROOT, "examples", "$name.jl"))
  return mod
end

# Each module is used in a later top-level statement than the one that
# creates it, for its bindings to be visible (world age).

# README
readme = run_readme(joinpath(ROOT, "README.md"))
vtk(Triangulation(readme.model1), "sizefield")
vtk(Triangulation(readme.model2), "anisotropic")
vtk(Triangulation(readme.model3), "levelset"; celldata = ["inside" => in_tag(readme.model3, "inside")])
vtk(readme.Γ, "levelset_interface")
vtk(readme.Ω_solid, "gyroid")

# Serial examples
poisson = run_example("adaptive_poisson")
vtk(Triangulation(poisson.model), "adaptive_poisson"; cellfields = ["uh" => poisson.uh])

anisotropic = run_example("anisotropic_adaptation")
vtk(Triangulation(anisotropic.model), "anisotropic_adaptation"; cellfields = ["gh" => anisotropic.gh])

materials = run_example("two_materials")
vtk(materials.Ω, "two_materials"; cellfields = ["uh" => materials.uh])
vtk(Triangulation(ReferenceFE{1}, materials.model; tags = "interface"), "two_materials_interface")

# Parallel example
run(`$(mpiexec()) -n 4 $(Base.julia_cmd()) --project=$(Base.active_project()) $(joinpath(@__DIR__, "parallel.jl")) $VTK`)

mkpath(ASSETS)
get(ENV, "SKIP_RENDER", "false") == "true" || run(`pvpython --force-offscreen-rendering $(joinpath(@__DIR__, "render.py")) $VTK $ASSETS`)
