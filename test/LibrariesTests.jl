# Selection of the libraries through preferences, on a scratch environment
module LibrariesTests

using Test
using GridapMmg
using TOML

mktempdir() do dir
  project = joinpath(dir, "env")
  mkpath(project)
  prefs() = (f = joinpath(project, "LocalPreferences.toml"); isfile(f) ? TOML.parsefile(f) : Dict())

  # A fake MMG prefix
  mmg = joinpath(dir, "mmg")
  libdir = joinpath(mmg, Sys.iswindows() ? "bin" : "lib")
  mkpath(libdir)
  ext = Sys.iswindows() ? "dll" : Base.Libc.Libdl.dlext
  for name in GridapMmg.MMG_JLL_PRODUCTS
    touch(joinpath(libdir, "$name.$ext"))
  end

  GridapMmg.use_mmg_library(mmg; project)
  @test prefs()["MMG_jll"]["libmmg_path"] == joinpath(libdir, "libmmg.$ext")
  @test length(prefs()["MMG_jll"]) == length(GridapMmg.MMG_JLL_PRODUCTS)
  @test haskey(TOML.parsefile(joinpath(project, "Project.toml"))["extras"], "MMG_jll")

  # A prefix or the library itself
  @test_throws ErrorException GridapMmg.use_parmmg_library(mmg; project)   # no libparmmg yet
  touch(joinpath(libdir, "libparmmg.$ext"))
  GridapMmg.use_parmmg_library(mmg; project)
  @test prefs()["GridapMmg"]["libparmmg"] == joinpath(libdir, "libparmmg.$ext")
  GridapMmg.use_parmmg_library(joinpath(libdir, "libparmmg.$ext"); project)
  @test prefs()["GridapMmg"]["libparmmg"] == joinpath(libdir, "libparmmg.$ext")

  # Back to the defaults
  GridapMmg.use_mmg_library(nothing; project)
  GridapMmg.use_parmmg_library(nothing; project)
  @test !haskey(get(prefs(), "MMG_jll", Dict()), "libmmg_path")
  @test !haskey(get(prefs(), "GridapMmg", Dict()), "libparmmg")

  @test_throws ErrorException GridapMmg.use_mmg_library(dir; project)
end

end # module
