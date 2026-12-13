using Documenter
using Literate
using Gridap
using GridapMmg
# Load the extension, so that its docstrings can be included
using GridapDistributed, PartitionedArrays, MPI

const GridapMmgDistributedExt = Base.get_extension(GridapMmg, :GridapMmgDistributedExt)

const ROOT = joinpath(@__DIR__, "..")
const SRC = joinpath(@__DIR__, "src")
const DOCS_URL = "https://gridap.github.io/GridapMmg.jl/dev/"
const REPO_URL = "https://github.com/gridap/GridapMmg.jl/blob/master/"

# The home page is the README (generated: not in git). Links to the hosted
# documentation become links between pages, links to files of the repository
# point to GitHub, and HTML blocks (images) are passed through as raw HTML.
function readme_to_index(readme, index)
  lines = String[]
  html = false
  for line in readlines(readme)
    startswith(line, "[![") && continue                       # badges
    occursin(r"^\s*<!--.*-->\s*$", line) && continue          # comments
    line = replace(line, "src=\"docs/src/assets/" => "src=\"assets/")
    line = replace(line, r"\]\((?!https?://|#)([^)]+)\)" => SubstitutionString("]($(REPO_URL)\\1)"))
    line = replace(line, Regex("\\]\\(\\Q$(DOCS_URL)\\E\\)") => "](index.md)")
    line = replace(line, Regex("\\]\\(\\Q$(DOCS_URL)\\E([\\w/]+?)/\\)") => s"](\1.md)")
    if !html && startswith(line, "<p")
      html = true
      push!(lines, "```@raw html")
    end
    push!(lines, line)
    if html && occursin("</p>", line)
      html = false
      push!(lines, "```")
    end
  end
  meta = "```@meta\nEditURL = \"../../README.md\"\n```\n\n"
  write(index, meta * join(lines, '\n') * '\n')
end

readme_to_index(joinpath(ROOT, "README.md"), joinpath(SRC, "index.md"))

# The examples, as pages (generated: not in git). The code is shown, not run.
const EXAMPLES = ["adaptive_poisson", "anisotropic_adaptation", "two_materials", "parallel_remeshing"]

for name in EXAMPLES
  source = "examples/$name.jl"
  Literate.markdown(joinpath(ROOT, source), joinpath(SRC, "examples");
    documenter = true, execute = false, credit = false,
    codefence = "```julia" => "```",
    preprocess = s -> replace(s, "../docs/src/assets/" => "../assets/"),
    postprocess = s -> s * """
      ---

      The source of this example is [`$source`]($(REPO_URL)$source). Run it from
      the root of the repository with `julia --project=examples $source`.
      """)
end

pages = [
  "Home" => "index.md",
  "Manual" => [
    "Remeshing" => "remeshing.md",
    "Level sets" => "levelsets.md",
    "Labels" => "labels.md",
    "Medit files" => "io.md",
    "Parallel remeshing (ParMmg)" => "parallel.md",
    "MMG and ParMmg libraries" => "libraries.md",
    "Low-level interface" => "lowlevel.md",
    "Notes and caveats" => "notes.md",
  ],
  "Examples" => [
    "Adaptive Poisson" => "examples/adaptive_poisson.md",
    "Anisotropic adaptation" => "examples/anisotropic_adaptation.md",
    "Two materials" => "examples/two_materials.md",
    "Parallel remeshing" => "examples/parallel_remeshing.md",
  ],
  "API reference" => "api.md",
  "Development" => "development.md",
]

makedocs(
  sitename = "GridapMmg.jl",
  format = Documenter.HTML(prettyurls = get(ENV, "CI", nothing) == "true"),
  # LibMMG is listed explicitly so that its docstrings (e.g. `MMG2D`) can be
  # included, although it is ignored by the missing-docs check below
  modules = [GridapMmg, GridapMmg.LibMMG, GridapMmgDistributedExt],
  pages = pages,
  doctest = false,
  checkdocs = :exports,
  # The generated C bindings: documented by their docstrings, not in the manual
  checkdocs_ignored_modules = [GridapMmg.LibMMG, GridapMmgDistributedExt.LibParMmg],
  warnonly = [:cross_references],
)

deploydocs(
  repo = "github.com/gridap/GridapMmg.jl.git",
)
