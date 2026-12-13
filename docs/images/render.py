# Renders the VTK files written by make_images.jl into PNG images:
#
#   pvpython --force-offscreen-rendering render.py <vtkdir> <outdir>
import os
import sys

from paraview.simple import (ColorBy, CreateView, Delete, ExtractSurface, GetColorTransferFunction,
                             SaveScreenshot, Show, XMLPartitionedUnstructuredGridReader,
                             XMLUnstructuredGridReader, Clip)

VTK, OUT = sys.argv[1], sys.argv[2]

BLUE = [0.86, 0.91, 0.965]      # mesh fill
ORANGE = [0.957, 0.635, 0.38]   # accent: inside regions, solids
EDGES = [0.12, 0.12, 0.15]
SIZE = [800, 800]


def read(name):
    path = os.path.join(VTK, name)
    if name.endswith(".pvtu"):
        return XMLPartitionedUnstructuredGridReader(FileName=[path])
    return XMLUnstructuredGridReader(FileName=[path + ".vtu"])


def new_view():
    view = CreateView("RenderView")
    view.ViewSize = SIZE
    view.OrientationAxesVisibility = 0
    view.Background = [1, 1, 1]
    if hasattr(view, "UseColorPaletteForBackground"):
        view.UseColorPaletteForBackground = 0
    return view


def solid(display, color):
    display.ColorArrayName = [None, ""]
    display.AmbientColor = color
    display.DiffuseColor = color


def mesh(view, source, color=BLUE, edges=True, edge_opacity=1.0, flat=True):
    """Surface with edges. `flat`: no lighting (exact colors, for 2D)."""
    d = Show(source, view)
    if flat:
        d.Ambient, d.Diffuse = 1.0, 0.0
    else:
        d.Ambient, d.Diffuse = 0.3, 0.8
    d.SetRepresentationType("Surface With Edges" if edges else "Surface")
    d.EdgeColor = EDGES
    if hasattr(d, "EdgeOpacity"):
        d.EdgeOpacity = edge_opacity
    solid(d, color)
    return d


def field(display, array, association="POINTS", preset="Viridis (matplotlib)"):
    ColorBy(display, (association, array))
    lut = GetColorTransferFunction(array)
    lut.ApplyPreset(preset, True)
    display.RescaleTransferFunctionToDataRange(True, False)


def lines(view, source, color=(0, 0, 0), width=4.0):
    d = Show(source, view)
    solid(d, list(color))
    d.LineWidth = width
    return d


def top_view(view):
    """Camera for 2D models in the unit square."""
    view.InteractionMode = "2D"
    view.CameraPosition = [0.5, 0.5, 5]
    view.CameraFocalPoint = [0.5, 0.5, 0]
    view.CameraViewUp = [0, 1, 0]
    view.CameraParallelProjection = 1
    view.CameraParallelScale = 0.51


def iso_view(view, position=(2.9, -1.7, 2.2)):
    """Camera for 3D models in the unit cube."""
    view.CameraPosition = list(position)
    view.CameraFocalPoint = [0.5, 0.5, 0.45]
    view.CameraViewUp = [0, 0, 1]
    view.ResetCamera()
    view.CameraParallelProjection = 0


def save(view, name):
    path = os.path.join(OUT, name + ".png")
    SaveScreenshot(path, view, ImageResolution=SIZE, TransparentBackground=0)
    Delete(view)
    try:  # 256 colors: about 3 times smaller files, no visible difference
        from PIL import Image
        image = Image.open(path).convert("RGB")
        image.quantize(256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(path, optimize=True)
    except ImportError:
        pass
    print("wrote", name + ".png")


# README: meshes in 2D
for name in ("sizefield", "anisotropic"):
    view = new_view()
    mesh(view, read(name))
    top_view(view)
    save(view, name)

view = new_view()
d = mesh(view, read("levelset"))
ColorBy(d, ("CELLS", "inside"))
lut = GetColorTransferFunction("inside")
lut.RGBPoints = [0.0] + BLUE + [1.0] + ORANGE
lut.ColorSpace = "RGB"
d.SetScalarBarVisibility(view, False)
lines(view, read("levelset_interface"))
top_view(view)
save(view, "levelset")

# README: 3D
view = new_view()
mesh(view, ExtractSurface(Input=read("gyroid")), color=ORANGE, flat=False)
iso_view(view)
save(view, "gyroid")

# Examples
view = new_view()
d = mesh(view, read("adaptive_poisson"), edge_opacity=0.5)
field(d, "uh")
d.SetScalarBarVisibility(view, False)
top_view(view)
save(view, "adaptive_poisson")

view = new_view()
d = mesh(view, read("anisotropic_adaptation"), edge_opacity=0.6)
field(d, "gh", preset="Cool to Warm")
d.SetScalarBarVisibility(view, False)
top_view(view)
save(view, "anisotropic_adaptation")

view = new_view()
d = mesh(view, read("two_materials"), edge_opacity=0.6)
field(d, "uh", preset="Inferno (matplotlib)")
d.SetScalarBarVisibility(view, False)
lines(view, read("two_materials_interface"), color=(1, 1, 1), width=3.0)
top_view(view)
save(view, "two_materials")

# Parallel example: the cells inside the sphere |x - x_c| = r₀, around which
# the mesh is refined, coloured by part (`piece`)
view = new_view()
parallel = read("parallel_remeshing.pvtu")
clip = Clip(Input=parallel)
clip.ClipType = "Sphere"
clip.ClipType.Center = [0.5, 0.5, 0.5]
clip.ClipType.Radius = 0.35
clip.Crinkleclip = 1
clip.Invert = 1
d = mesh(view, ExtractSurface(Input=clip), flat=False)
field(d, "piece", association="CELLS", preset="Cool to Warm")
d.SetScalarBarVisibility(view, False)
box = Show(parallel, view)
box.SetRepresentationType("Outline")
solid(box, EDGES)
iso_view(view, position=(2.9, -1.7, 2.2))
save(view, "parallel_remeshing")
