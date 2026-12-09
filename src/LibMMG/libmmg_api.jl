# Integer type used by MMG for indices and references. It is a preprocessor
# macro in `mmg/common/mmgcmakedefines.h` (the JLL build uses the default,
# `int32_t`), so it is defined here by hand.
const MMG5_int = Int32



"""
    MMG5_type

` MMG5_type`

Type of solutions.

| Enumerator    | Note                       |
| :------------ | :------------------------- |
| MMG5\\_Notype | Undefined type (unusable)  |
| MMG5\\_Scalar | Scalar solution            |
| MMG5\\_Vector | Vectorial solution         |
| MMG5\\_Tensor | Tensorial solution         |
"""
const MMG5_type = UInt32
const MMG5_Notype = 0 % UInt32
const MMG5_Scalar = 1 % UInt32
const MMG5_Vector = 2 % UInt32
const MMG5_Tensor = 3 % UInt32

"""
    MMG5_entities

` MMG5_entities`

Identifies the types of mesh entities.

| Enumerator         | Note                       |
| :----------------- | :------------------------- |
| MMG5\\_Noentity    | Undefined type (unusable)  |
| MMG5\\_Vertex      | Vertex entity              |
| MMG5\\_Edg         | Edge entity                |
| MMG5\\_Triangle    | Triangle entity            |
| MMG5\\_Tetrahedron | Tetra entity               |
"""
const MMG5_entities = UInt32
const MMG5_Noentity = 0 % UInt32
const MMG5_Vertex = 1 % UInt32
const MMG5_Edg = 2 % UInt32
const MMG5_Triangle = 3 % UInt32
const MMG5_Tetrahedron = 4 % UInt32

"""
    MMG5_Format

` MMG5_Format`

Type of supported file format

| Enumerator               | Note                   |
| :----------------------- | :--------------------- |
| MMG5\\_FMT\\_MeditASCII  | ASCII Medit (.mesh)    |
| MMG5\\_FMT\\_MeditBinary | Binary Medit (.meshb)  |
| MMG5\\_FMT\\_GmshASCII   | ASCII Gmsh             |
| MMG5\\_FMT\\_GmshBinary  | Binary Gmsh            |
| MMG5\\_FMT\\_VtkPvtp     | VTK pvtp               |
| MMG5\\_FMT\\_VtkPvtu     | VTK pvtu               |
| MMG5\\_FMT\\_VtkVtu      | VTK vtu                |
| MMG5\\_FMT\\_VtkVtp      | VTK vtp                |
| MMG5\\_FMT\\_VtkVtk      | VTK vtk                |
| MMG5\\_FMT\\_Tetgen      | Tetgen or Triangle     |
| MMG5\\_FMT\\_Unknown     | Unrecognized           |
"""
const MMG5_Format = UInt32
const MMG5_FMT_MeditASCII = 0 % UInt32
const MMG5_FMT_MeditBinary = 1 % UInt32
const MMG5_FMT_GmshASCII = 2 % UInt32
const MMG5_FMT_GmshBinary = 3 % UInt32
const MMG5_FMT_VtkPvtp = 4 % UInt32
const MMG5_FMT_VtkPvtu = 5 % UInt32
const MMG5_FMT_VtkVtu = 6 % UInt32
const MMG5_FMT_VtkVtp = 7 % UInt32
const MMG5_FMT_VtkVtk = 8 % UInt32
const MMG5_FMT_Tetgen = 9 % UInt32
const MMG5_FMT_Unknown = 10 % UInt32

"""
    MMG5_Par

` MMG5_Par`

Local parameters for a specific entity and reference

This struct can store the local values (minimal and maximal edge lengths and Hausdorff distance) associated to the given reference of an element of type *elt* (point, edge... ).

| Field | Note                    |
| :---- | :---------------------- |
| hmin  | minimal size for edges  |
| hmax  | maximal size for edges  |
| hausd | Hausdorff value         |
| ref   | Reference value         |
| elt   | Element type            |
"""
struct MMG5_Par
    hmin::Cdouble
    hmax::Cdouble
    hausd::Cdouble
    ref::Int32
    elt::Int8
end

const MMG5_pPar = Ptr{MMG5_Par}

"""
    MMG5_Point

` MMG5_Point`

Structure to store vertices of an MMG mesh.

\\todo What to do with n[3], try to remove s.

| Field  | Note                                                                                                                          |
| :----- | :---------------------------------------------------------------------------------------------------------------------------- |
| c      | Coordinates                                                                                                                   |
| n      | Unitary normal (regular points) or unitary tangent (ridge and ref points) for mmgs and unitary tangent (if needed) for mmg3d  |
| ref    | Reference of point                                                                                                            |
| xp     | Surface point number                                                                                                          |
| tmp    | Index of point in the saved mesh (we don't count the unused points)                                                           |
| flag   | Flag to know if we have already treated the point                                                                             |
| tag    | Contains binary flags : if  ```c++ tag=23=16+4+2+1 ```  , then the point is *MG_REF*, *MG_GEO*, *MG_REQ* and *MG_BDY*         |
| tagdel | Tag for delaunay                                                                                                              |
"""
struct MMG5_Point
    c::NTuple{3, Cdouble}
    n::NTuple{3, Cdouble}
    ref::Int32
    xp::Int32
    tmp::Int32
    flag::Int32
    s::Int32
    tag::UInt16
    tagdel::Int8
end

const MMG5_pPoint = Ptr{MMG5_Point}

"""
    MMG5_xPoint

` MMG5_xPoint`

Structure to store surface vertices of an MMG mesh.

| Field | Note                                                                |
| :---- | :------------------------------------------------------------------ |
| n1    | Normals at boundary vertex; n1!=n2 if the vertex belong to a ridge  |
| n2    |                                                                     |
"""
struct MMG5_xPoint
    n1::NTuple{3, Cdouble}
    n2::NTuple{3, Cdouble}
    nnor::Int8
end

const MMG5_pxPoint = Ptr{MMG5_xPoint}

"""
    MMG5_Edge

` MMG5_Edge`

Structure to store edges of am MMG mesh.

| Field | Note                                                                                |
| :---- | :---------------------------------------------------------------------------------- |
| a     | Extremities of the edge                                                             |
| b     |                                                                                     |
| ref   | Reference of the edge                                                               |
| base  | 2Donly: used to store the tria+ tria edge indices that allow to access to the edge  |
| tag   | Binary flags                                                                        |
"""
struct MMG5_Edge
    a::Int32
    b::Int32
    ref::Int32
    base::Int32
    tag::UInt16
end

const MMG5_pEdge = Ptr{MMG5_Edge}

"""
    MMG5_Tria

` MMG5_Tria`

Structure to store triangles of a MMG mesh.

\\remark Numbering convention

```c++
  Vertices            Edges                                  *
  2                    .                                     *
  |`\\                  |`\\                                   *
  |  `\\                |  `\\                                 *
  |    `\\              1    `0                               *
  |      `\\            |      `\\                             *
  |        `\\          |        `\\                           *
  0----------1         .--- 2 ----.
```

| Field | Note                                                                                   |
| :---- | :------------------------------------------------------------------------------------- |
| v     | Vertices of the triangle                                                               |
| ref   | Reference of the triangle                                                              |
| cc    | used to store the tetra + tetra face indices that allow to access to the tria 4*k + i  |
| edg   | edg[i] contains the ref of the  ```c++ i^{th} ```  edge of triangle                    |
| tag   | tag[i] contains the tag associated to the  ```c++ i^{th} ```  edge of triangle         |
"""
struct MMG5_Tria
    qual::Cdouble
    v::NTuple{3, Int32}
    ref::Int32
    base::Int32
    cc::Int32
    edg::NTuple{3, Int32}
    flag::Int32
    tag::NTuple{3, UInt16}
end

const MMG5_pTria = Ptr{MMG5_Tria}

"""
    MMG5_Quad

` MMG5_Quad`

Structure to store quadrangles of an MMG mesh.

\\remark Numbering convention

```c++
  Vertices            Edges                                   *
                      .                                       *
  3----------2         +-----3----+                           *
  |          |         |          |                           *
  |          |         1          2                           *
  |          |         |          |                           *
  |          |         |          |                           *
  0----------1         +----0-----+                           *
```

| Field | Note                                                                              |
| :---- | :-------------------------------------------------------------------------------- |
| v     | Vertices of the quadrangle                                                        |
| ref   | Reference of the quadrangle                                                       |
| edg   | edg[i] contains the ref of the  ```c++ i^{th} ```  edge of quadrangle             |
| tag   | tag[i] contains the tag associated to the  ```c++ i^{th} ```  edge of quadrangle  |
"""
struct MMG5_Quad
    v::NTuple{4, Int32}
    ref::Int32
    base::Int32
    edg::NTuple{4, Int32}
    tag::NTuple{4, UInt16}
end

const MMG5_pQuad = Ptr{MMG5_Quad}

"""
    MMG5_Tetra

` MMG5_Tetra`

Structure to store tetrahedra of an MMG mesh.

\\remark The numbering conventions are illustrated below. Face i lies opposite to vertex i.

```c++
      Vertices                     Edges                       Faces           *
           3                          .                           .            *
         ,/|`\\                      ,/|`\\                       ,/|`\\          *
       ,/  |  `\\                  ,/  |  `\\                   ,/  |  `\\        *
     ,/    '.   `\\              ,2    '.   `5               ,/    '.   `\\      *
   ,/       |     `\\          ,/       4     `\\           ,/       1     `\\    *
 ,/         |       `\\      ,/         |       `\\       ,/         |   0   `\\  *
 0-----------'.--------2    .--------1--'.--------.     .------2---'.--------. *
 `\\.         |      ,/      `\\.         |      ,/       `\\.         |      ,/  *
    `\\.      |    ,/           `\\.      |    ,3            `\\.     3|    ,/    *
       `\\.   '. ,/                `0.   '. ,/                 `\\.   '. ,/      *
          `\\. |/                     `\\. |/                      `\\. |/        *
             `1                         `.                          `.         *
```

| Field | Note                                                                                                                |
| :---- | :------------------------------------------------------------------------------------------------------------------ |
| qual  | Quality of the element                                                                                              |
| v     | Vertices of the tetrahedron                                                                                         |
| ref   | Reference of the tetrahedron                                                                                        |
| mark  | Used for delaunay                                                                                                   |
| xt    | Index of the surface MMG5_xTetra associated to the tetrahedron (only for tetrahedra that are adjacent to surfaces)  |
"""
struct MMG5_Tetra
    qual::Cdouble
    v::NTuple{4, Int32}
    ref::Int32
    base::Int32
    mark::Int32
    xt::Int32
    flag::Int32
    tag::UInt16
end

const MMG5_pTetra = Ptr{MMG5_Tetra}

"""
    MMG5_xTetra

` MMG5_xTetra`

Structure to store additional information for the surface tetrahedra of an MMG mesh.

| Field | Note                                                                                                                                                    |
| :---- | :------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ref   | ref[i] is the reference of the opposite triangle to the  ```c++ i^{th} ```  vertex of the tetrahedron;                                                  |
| edg   | edg[i] contains the reference of the  ```c++ i^{th} ```  edge of the tetrahedron                                                                        |
| ftag  | ftag[i] contains the tag associated to the  ```c++ i^{th} ```  face of the tetrahedron                                                                  |
| tag   | tag[i] contains the tag associated to the  ```c++ i^{th} ```  edge of the tetrahedron                                                                   |
| ori   | Orientation of the triangles of the tetrahedron: the \$  ```c++ i^{th} ```  bit of ori is set to 0 when the  ```c++ i^{th} ```  face is bad orientated  |
"""
struct MMG5_xTetra
    ref::NTuple{4, Int32}
    edg::NTuple{6, Int32}
    ftag::NTuple{4, UInt16}
    tag::NTuple{6, UInt16}
    ori::Int8
end

const MMG5_pxTetra = Ptr{MMG5_xTetra}

"""
    MMG5_Prism

` MMG5_Prism`

Structure to store prsim of a MMG mesh.

!!! warning

    prisms are not modified

\\remark Numbering convention

```c++
      Vertices                   Edges                  Faces          *
           3                       .                      .            *
         ,/|`\\                   ,/|`\\                  ,/|`\\          *
       ,/  |  `\\                6  |   7              ,/  |  `\\        *
     ,/    |    `\\           ,/    |    `\\          ,/    1    `\\      *
    4------+------5         .------8------.        .------+------.     *
    |      |      |         |      |      |        |      |      |     *
    |      |      |         |      2      |        |      |      |     *
    |      |      |         |      |      |        |      |      |     *
    |      |      |         |      |      |        |  4   |   3  |     *
    |      |      |         4      |      5        |      2      |     *
    |      0      |         |      .      |        |      .      |     *
    |    ,/ `\\    |         |    ,/ `\\    |        |    ,/ `\\    |     *
    |  ,/     `\\  |         |  ,0     `1  |        |  ,/     `\\  |     *
    |,/         `\\|         |,/         `\\|        |,/     0   `\\|     *
    1-------------2         .------3------.        .-------------.     *

```

| Field | Note                                                      |
| :---- | :-------------------------------------------------------- |
| v     | Vertices of the prism                                     |
| ref   | Reference of the prism                                    |
| xpr   | Index of the surface MMG5_xPrism associated to the prism  |
"""
struct MMG5_Prism
    v::NTuple{6, Int32}
    ref::Int32
    base::Int32
    flag::Int32
    xpr::Int32
    tag::UInt8
end

const MMG5_pPrism = Ptr{MMG5_Prism}

"""
    MMG5_xPrism

` MMG5_xPrism`

Structure to store the surface prism of a MMG mesh.

| Field | Note                                                                                                                                      |
| :---- | :---------------------------------------------------------------------------------------------------------------------------------------- |
| ref   | face references: ref[0]={0,1,2}, ref[1]={3,4,5}, ref[2]={0,3,4,1}, ref[3]={0,2,5,1}                                                       |
| edg   | edges references: edg[0]={0,1},edg[1]={0,2},edg[2]={0,3},edg[3]={1,2}, edg[4]={1,4},edg[5]={2,5},edg[6]={3,4},edg[7]={3,5}, edg[8]={4,5}  |
| ftag  | ftag[i] contains the tag associated to the  ```c++ i^{th} ```  face of the prism                                                          |
| tag   | tag[i] contains the tag associated to the  ```c++ i^{th} ```  edge of the prism                                                           |
"""
struct MMG5_xPrism
    ref::NTuple{5, Int32}
    edg::NTuple{9, Int32}
    ftag::NTuple{5, UInt16}
    tag::NTuple{9, UInt16}
end

const MMG5_pxPrism = Ptr{MMG5_xPrism}

"""
    MMG5_Mat

` MMG5_Mat`

To store user-defined references in the mesh (useful in LS mode)
"""
struct MMG5_Mat
    dospl::Int8
    ref::Int32
    rin::Int32
    rex::Int32
end

const MMG5_pMat = Ptr{MMG5_Mat}

"""
    MMG5_InvMat

` MMG5_InvMat`

To store lookup table for references in the mesh (useful in LS mode)
"""
struct MMG5_InvMat
    offset::Int32
    size::Int32
    lookup::Ptr{Cint}
end

const MMG5_pInvMat = Ptr{MMG5_InvMat}

"""
    MMG5_Info

` MMG5_Info`

Structure to store input parameters of the job.

| Field    | Note                                                                                                                                                                                                                                            |
| :------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| br       | list of based references to which an implicit surface can be attached                                                                                                                                                                           |
| isoref   | isovalue reference in ls mode                                                                                                                                                                                                                   |
| nsd      | index of subdomain to save (0 by default == all subdomains are saved)                                                                                                                                                                           |
| nbr      | number of based references for level-set (BC to which a material can be attached)                                                                                                                                                               |
| nbri     |                                                                                                                                                                                                                                                 |
| opnbdy   | floating surfaces                                                                                                                                                                                                                               |
| renum    | scotch renumbering                                                                                                                                                                                                                              |
| PROctree | octree to speedup delaunay insertion                                                                                                                                                                                                            |
| nmati    | number of materials in ls multimat mode                                                                                                                                                                                                         |
| nmat     |                                                                                                                                                                                                                                                 |
| imprim   | verbosity level                                                                                                                                                                                                                                 |
| nreg     | normal regularization                                                                                                                                                                                                                           |
| xreg     | vertices regularization                                                                                                                                                                                                                         |
| ddebug   | debug mode if 1                                                                                                                                                                                                                                 |
| badkal   | 1 if the mesh contains a very bad element                                                                                                                                                                                                       |
| iso      | level-set discretization mode                                                                                                                                                                                                                   |
| isosurf  | level-set discretization mode on the surface                                                                                                                                                                                                    |
| setfem   | Enforce finite element mesh (try to avoid edges connecting 2 bdy points and tet with more than 1 bdy face)                                                                                                                                      |
| fem      | internal value for fem / no fem mesh output                                                                                                                                                                                                     |
| lag      | lagrangian mode                                                                                                                                                                                                                                 |
| parTyp   | Contains binary flags to say which kind of local param are setted: if  ```c++ tag = 1+2+4 ```  then the point is *MG_Vert*, MG\\_Tria and MG\\_Tetra                                                                                            |
| sethmin  | 1 if user set hmin, 0 otherwise (needed for multiple library calls)                                                                                                                                                                             |
| sethmax  |                                                                                                                                                                                                                                                 |
| fparam   | name of the parameter file  metRidTyp - in 3D: 0 for a classical storage of the aniso metric at ridge, 1 for the Mmg storage (modified by defsiz) - in 2D: used to detect if we call assignEdge function for the first time inside the library  |
"""
struct MMG5_Info
    par::MMG5_pPar
    dhd::Cdouble
    hmin::Cdouble
    hmax::Cdouble
    hsiz::Cdouble
    hgrad::Cdouble
    hgradreq::Cdouble
    hausd::Cdouble
    min::NTuple{3, Cdouble}
    max::NTuple{3, Cdouble}
    delta::Cdouble
    ls::Cdouble
    lxreg::Cdouble
    rmc::Cdouble
    br::Ptr{Int32}
    isoref::Int32
    nsd::Int32
    mem::Cint
    npar::Cint
    npari::Cint
    nbr::Cint
    nbri::Cint
    opnbdy::Cint
    renum::Cint
    PROctree::Cint
    nmati::Cint
    nmat::Cint
    imprim::Cint
    nreg::Int8
    xreg::Int8
    ddebug::Int8
    badkal::Int8
    iso::Int8
    isosurf::Int8
    setfem::Int8
    fem::Int8
    lag::Int8
    parTyp::Int8
    sethmin::Int8
    sethmax::Int8
    ani::UInt8
    optim::UInt8
    optimLES::UInt8
    noinsert::UInt8
    noswap::UInt8
    nomove::UInt8
    nosurf::UInt8
    nosizreq::UInt8
    metRidTyp::UInt8
    fparam::Cstring
    mat::MMG5_pMat
    invmat::MMG5_InvMat
end

"""
    MMG5_hgeom

` MMG5_hgeom`

Cell of the hash table of geometric edges.

| Field | Note                           |
| :---- | :----------------------------- |
| a     | First extremity of edge        |
| b     | Second extremity of edge       |
| ref   | Reference or idx (2D) of edge  |
| nxt   | Next element of hash table     |
| tag   | tag of edge                    |
"""
struct MMG5_hgeom
    a::Int32
    b::Int32
    ref::Int32
    nxt::Int32
    tag::UInt16
end

"""
    MMG5_HGeom

` MMG5_HGeom`

Hash table to store geometric edges.
"""
struct MMG5_HGeom
    geom::Ptr{MMG5_hgeom}
    siz::Int32
    max::Int32
    nxt::Int32
end

"""
    MMG5_hedge

` MMG5_hedge`

Used to hash edges (memory economy compared to MMG5_hgeom).

| Field | Note                                        |
| :---- | :------------------------------------------ |
| k     | k = point along edge a b or triangle index  |
"""
struct MMG5_hedge
    a::Int32
    b::Int32
    nxt::Int32
    k::Int32
    s::Int32
end

"""
    MMG5_Hash

` MMG5_Hash`

Identic as MMG5_HGeom but use MMG5_hedge to store edges instead of MMG5_hgeom (memory economy).
"""
struct MMG5_Hash
    siz::Int32
    max::Int32
    nxt::Int32
    item::Ptr{MMG5_hedge}
end

"""
    MMG5_Mesh

` MMG5_Mesh`

MMG mesh structure.

\\todo try to remove nc1;

| Field   | Note                                                                                                                                                                                              |
| :------ | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| memMax  | Maximum memory available                                                                                                                                                                          |
| memCur  | Current memory used                                                                                                                                                                               |
| gap     | Gap for table reallocation                                                                                                                                                                        |
| ver     | Version of the mesh file                                                                                                                                                                          |
| dim     | Dimension of the mesh                                                                                                                                                                             |
| type    | Type of the mesh                                                                                                                                                                                  |
| nquad   | number of quadrangles and prisms                                                                                                                                                                  |
| nprism  |                                                                                                                                                                                                   |
| nsols   | number of solutions (metric excluded) in the solution file (lower than *NSOLS_MAX*)                                                                                                               |
| base    | Used with *flag* to know if an entity has been treated                                                                                                                                            |
| mark    | Flag for delaunay (to know if an entity has been treated)                                                                                                                                         |
| xp      | Number of surfaces points, triangles/tetrahedra and prisms                                                                                                                                        |
| xt      |                                                                                                                                                                                                   |
| xpr     |                                                                                                                                                                                                   |
| npnil   | Index of first unused point                                                                                                                                                                       |
| nenil   | Index of first unused element                                                                                                                                                                     |
| nanil   | Index of first unused edge (2d only)                                                                                                                                                              |
| adja    | Table of tetrahedron adjacency: if  ```c++ adja[4*(i-1)+1+j]=4*k+l ```  then the  ```c++ i^{th} ```  and  ```c++ k^th ```  tetrahedra are adjacent and share their faces *j* and *l* (resp.)      |
| adjt    | Table of triangles adjacency: if  ```c++ adjt[3*(i-1)+1+j]=3*k+l ```  then the  ```c++ i^{th} ```  and  ```c++ k^th ```  triangles are adjacent and share their edges *j* and *l* (resp.)         |
| adjapr  | Table of prisms adjacency: if  ```c++ adjapr[5*(i-1)+1+j]=5*k+l ```  then the  ```c++ i^{th} ```  and  ```c++ k^th ```  prism are adjacent and share their faces *j* and *l* (resp.)              |
| adjq    | Table of quadrangles adjacency: if  ```c++ adjq[4*(i-1)+1+j]=4*k+l ```  then the  ```c++ i^{th} ```  and  ```c++ k^th ```  quadrilaterals are adjacent and share their edges *j* and *l* (resp.)  |
| ipar    | Store indices of the local parameters                                                                                                                                                             |
| point   | Pointer toward the MMG5_Point structure                                                                                                                                                           |
| xpoint  | Pointer toward the MMG5_xPoint structure                                                                                                                                                          |
| tetra   | Pointer toward the MMG5_Tetra structure                                                                                                                                                           |
| xtetra  | Pointer toward the MMG5_xTetra structure                                                                                                                                                          |
| prism   | Pointer toward the MMG5_Prism structure                                                                                                                                                           |
| xprism  | Pointer toward the MMG5_pxPrism structure                                                                                                                                                         |
| tria    | Pointer toward the MMG5_Tria structure                                                                                                                                                            |
| quadra  | Pointer toward the MMG5_Quad structure                                                                                                                                                            |
| edge    | Pointer toward the MMG5_Edge structure                                                                                                                                                            |
| htab    | MMG5_HGeom structure                                                                                                                                                                              |
| info    | MMG5_Info structure                                                                                                                                                                               |
| namein  | Input mesh name                                                                                                                                                                                   |
| nameout | Output mesh name                                                                                                                                                                                  |
"""
struct MMG5_Mesh
    memMax::Csize_t
    memCur::Csize_t
    gap::Cdouble
    ver::Cint
    dim::Cint
    type::Cint
    npi::Int32
    nti::Int32
    nai::Int32
    nei::Int32
    np::Int32
    na::Int32
    nt::Int32
    ne::Int32
    npmax::Int32
    namax::Int32
    ntmax::Int32
    nemax::Int32
    xpmax::Int32
    xtmax::Int32
    nquad::Int32
    nprism::Int32
    nsols::Cint
    nc1::Int32
    base::Int32
    mark::Int32
    xp::Int32
    xt::Int32
    xpr::Int32
    npnil::Int32
    nenil::Int32
    nanil::Int32
    adja::Ptr{Int32}
    adjt::Ptr{Int32}
    adjapr::Ptr{Int32}
    adjq::Ptr{Int32}
    ipar::Ptr{Cint}
    point::MMG5_pPoint
    xpoint::MMG5_pxPoint
    tetra::MMG5_pTetra
    xtetra::MMG5_pxTetra
    prism::MMG5_pPrism
    xprism::MMG5_pxPrism
    tria::MMG5_pTria
    quadra::MMG5_pQuad
    edge::MMG5_pEdge
    htab::MMG5_HGeom
    info::MMG5_Info
    namein::Cstring
    nameout::Cstring
end

const MMG5_pMesh = Ptr{MMG5_Mesh}

"""
    MMG5_Sol

` MMG5_sol`

MMG Solution structure (for solution or metric).

| Field   | Note                             |
| :------ | :------------------------------- |
| m       | Solution values                  |
| umin    | Min/max values for the solution  |
| umax    |                                  |
| namein  | Input solution file name         |
| nameout | Output solution file name        |
"""
struct MMG5_Sol
    ver::Cint
    dim::Cint
    np::Int32
    npmax::Int32
    npi::Int32
    size::Cint
    type::Cint
    entities::Cint
    m::Ptr{Cdouble}
    umin::Cdouble
    umax::Cdouble
    namein::Cstring
    nameout::Cstring
end

const MMG5_pSol = Ptr{MMG5_Sol}

"""
    MMG2D_Param

` MMG2D_Param`

Input parameters for mmg library.

These are the input parameters for mmg2d library functions. Options prefixed by *MMG2D_IPARAM* require integer values and options prefixed by *MMG2D_DPARAM* require real values. They can be set with the MMG2D_Set_iparameter and MMG2D_Set_dparameter functions, respectively.

| Enumerator                                | Note                                                                             |
| :---------------------------------------- | :------------------------------------------------------------------------------- |
| MMG2D\\_IPARAM\\_verbose                  | [-1..10], Level of verbosity                                                     |
| MMG2D\\_IPARAM\\_mem                      | [n/-1], Max memory size in Mbytes or keep the default value                      |
| MMG2D\\_IPARAM\\_debug                    | [1/0], Turn on/off debug mode                                                    |
| MMG2D\\_IPARAM\\_angle                    | [1/0], Turn on/off angle detection                                               |
| MMG2D\\_IPARAM\\_iso                      | [1/0], Enable level-set discretization                                           |
| MMG2D\\_IPARAM\\_isosurf                  | [1/0], Enable level-set discretization on the surface part only                  |
| MMG2D\\_IPARAM\\_opnbdy                   | [1/0], Preserve edges at the interface of 2 domains with same reference          |
| MMG2D\\_IPARAM\\_lag                      | [-1/0/1/2], Enable Lagrangian motion                                             |
| MMG2D\\_IPARAM\\_3dMedit                  | [0/1/2], Read/write 2D mesh in 3D (Medit only). out if val=1 in/out if val=2     |
| MMG2D\\_IPARAM\\_optim                    | [1/0], Optimize mesh keeping its initial edge sizes                              |
| MMG2D\\_IPARAM\\_noinsert                 | [1/0], Avoid/allow vertex insertion                                              |
| MMG2D\\_IPARAM\\_noswap                   | [1/0], Avoid/allow edge or face flipping                                         |
| MMG2D\\_IPARAM\\_nomove                   | [1/0], Avoid/allow vertex relocation                                             |
| MMG2D\\_IPARAM\\_nosurf                   | [1/0], Avoid/allow surface modifications                                         |
| MMG2D\\_IPARAM\\_nreg                     | [0/1], Enable normal regularization                                              |
| MMG2D\\_IPARAM\\_xreg                     | [0/1], Enable regularization by moving vertices                                  |
| MMG2D\\_IPARAM\\_numsubdomain             | [0/n], Save only the subdomain n (0==all subdomains)                             |
| MMG2D\\_IPARAM\\_numberOfLocalParam       | [n], Number of local parameters                                                  |
| MMG2D\\_IPARAM\\_numberOfLSBaseReferences | [n], Number of base references for bubble removal                                |
| MMG2D\\_IPARAM\\_numberOfMat              | [n], Number of materials in level-set mode                                       |
| MMG2D\\_IPARAM\\_anisosize                | [1/0], Turn on/off anisotropic metric creation when no metric is provided        |
| MMG2D\\_IPARAM\\_nosizreq                 | [0/1], Allow/avoid overwriting of sizes at required vertices (advanced usage)    |
| MMG2D\\_DPARAM\\_angleDetection           | [val], Threshold for angle detection                                             |
| MMG2D\\_DPARAM\\_hmin                     | [val], Minimal edge length                                                       |
| MMG2D\\_DPARAM\\_hmax                     | [val], Maximal edge length                                                       |
| MMG2D\\_DPARAM\\_hsiz                     | [val], Constant edge length                                                      |
| MMG2D\\_DPARAM\\_hausd                    | [val], Global Hausdorff distance (on all the boundary surfaces of the mesh)      |
| MMG2D\\_DPARAM\\_hgrad                    | [val], Global gradation                                                          |
| MMG2D\\_DPARAM\\_hgradreq                 | [val], Global gradation on required entites (advanced usage)                     |
| MMG2D\\_DPARAM\\_ls                       | [val], Function value where the level set is to be discretized                   |
| MMG2D\\_DPARAM\\_xreg                     | [val], Relaxation parameter for coordinate regularization (0<val<1)              |
| MMG2D\\_DPARAM\\_rmc                      | [-1/val], Remove small disconnected components in level-set mode                 |
| MMG2D\\_IPARAM\\_nofem                    | [1/0], Do not attempt to make the mesh suitable for finite-element computations  |
| MMG2D\\_IPARAM\\_isoref                   | [0/n], Iso-surface boundary material reference                                   |
"""
const MMG2D_Param = UInt32
const MMG2D_IPARAM_verbose = 0 % UInt32
const MMG2D_IPARAM_mem = 1 % UInt32
const MMG2D_IPARAM_debug = 2 % UInt32
const MMG2D_IPARAM_angle = 3 % UInt32
const MMG2D_IPARAM_iso = 4 % UInt32
const MMG2D_IPARAM_isosurf = 5 % UInt32
const MMG2D_IPARAM_opnbdy = 6 % UInt32
const MMG2D_IPARAM_lag = 7 % UInt32
const MMG2D_IPARAM_3dMedit = 8 % UInt32
const MMG2D_IPARAM_optim = 9 % UInt32
const MMG2D_IPARAM_noinsert = 10 % UInt32
const MMG2D_IPARAM_noswap = 11 % UInt32
const MMG2D_IPARAM_nomove = 12 % UInt32
const MMG2D_IPARAM_nosurf = 13 % UInt32
const MMG2D_IPARAM_nreg = 14 % UInt32
const MMG2D_IPARAM_xreg = 15 % UInt32
const MMG2D_IPARAM_numsubdomain = 16 % UInt32
const MMG2D_IPARAM_numberOfLocalParam = 17 % UInt32
const MMG2D_IPARAM_numberOfLSBaseReferences = 18 % UInt32
const MMG2D_IPARAM_numberOfMat = 19 % UInt32
const MMG2D_IPARAM_anisosize = 20 % UInt32
const MMG2D_IPARAM_nosizreq = 21 % UInt32
const MMG2D_DPARAM_angleDetection = 22 % UInt32
const MMG2D_DPARAM_hmin = 23 % UInt32
const MMG2D_DPARAM_hmax = 24 % UInt32
const MMG2D_DPARAM_hsiz = 25 % UInt32
const MMG2D_DPARAM_hausd = 26 % UInt32
const MMG2D_DPARAM_hgrad = 27 % UInt32
const MMG2D_DPARAM_hgradreq = 28 % UInt32
const MMG2D_DPARAM_ls = 29 % UInt32
const MMG2D_DPARAM_xreg = 30 % UInt32
const MMG2D_DPARAM_rmc = 31 % UInt32
const MMG2D_IPARAM_nofem = 32 % UInt32
const MMG2D_IPARAM_isoref = 33 % UInt32

"""
    MMG2D_Init_fileNames(mesh, sol)

Initialize file names to their default values.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Init_fileNames(MMG5_pMesh mesh, MMG5_pSol sol);
```
"""
function MMG2D_Init_fileNames(mesh, sol)
    @ccall libmmg2d.MMG2D_Init_fileNames(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMG2D_Init_parameters(mesh)

Initialize the input parameters (stored in the Info structure).


# Arguments
* `mesh`: pointer to the mesh structure.
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Init_parameters(MMG5_pMesh mesh);
```
"""
function MMG2D_Init_parameters(mesh)
    @ccall libmmg2d.MMG2D_Init_parameters(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG2D_Set_inputMeshName(mesh, meshin)

Set the name of the input mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshin`: input mesh name.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_inputMeshName(MMG5_pMesh mesh, const char* meshin);
```
"""
function MMG2D_Set_inputMeshName(mesh, meshin)
    @ccall libmmg2d.MMG2D_Set_inputMeshName(mesh::MMG5_pMesh, meshin::Cstring)::Cint
end

"""
    MMG2D_Set_outputMeshName(mesh, meshout)

Set the name of the output mesh file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshout`: name of the output mesh file.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_outputMeshName(MMG5_pMesh mesh, const char* meshout);
```
"""
function MMG2D_Set_outputMeshName(mesh, meshout)
    @ccall libmmg2d.MMG2D_Set_outputMeshName(mesh::MMG5_pMesh, meshout::Cstring)::Cint
end

"""
    MMG2D_Set_inputSolName(mesh, sol, solin)

Set the name of the input solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solin`: name of the input solution file.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_inputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solin);
```
"""
function MMG2D_Set_inputSolName(mesh, sol, solin)
    @ccall libmmg2d.MMG2D_Set_inputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solin::Cstring)::Cint
end

"""
    MMG2D_Set_outputSolName(mesh, sol, solout)

Set the name of the output solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solout`: name of the output solution file.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_outputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solout);
```
"""
function MMG2D_Set_outputSolName(mesh, sol, solout)
    @ccall libmmg2d.MMG2D_Set_outputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solout::Cstring)::Cint
end

"""
    MMG2D_Set_inputParamName(mesh, fparamin)

Set the name of the input parameter file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `fparamin`: name of the input parameter file.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_inputParamName(MMG5_pMesh mesh, const char* fparamin);
```
"""
function MMG2D_Set_inputParamName(mesh, fparamin)
    @ccall libmmg2d.MMG2D_Set_inputParamName(mesh::MMG5_pMesh, fparamin::Cstring)::Cint
end

"""
    MMG2D_Set_iparameter(mesh, sol, iparam, val)

Set integer parameter *iparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure (unused).
* `iparam`: integer parameter to set (see [`MMG2D_Param`](@ref) structure).
* `val`: value for the parameter.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_iparameter(MMG5_pMesh mesh, MMG5_pSol sol, int iparam, MMG5_int val);
```
"""
function MMG2D_Set_iparameter(mesh, sol, iparam, val)
    @ccall libmmg2d.MMG2D_Set_iparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, iparam::Cint, val::Int32)::Cint
end

"""
    MMG2D_Set_dparameter(mesh, sol, dparam, val)

Set double parameter *dparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `dparam`: double parameter to set (see [`MMG2D_Param`](@ref) structure).
* `val`: value of the parameter.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_dparameter(MMG5_pMesh mesh, MMG5_pSol sol, int dparam, double val);
```
"""
function MMG2D_Set_dparameter(mesh, sol, dparam, val)
    @ccall libmmg2d.MMG2D_Set_dparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, dparam::Cint, val::Cdouble)::Cint
end

"""
    MMG2D_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)

Set local parameters.

Set local parameters: set the Hausdorff distance, minimal desired edge length, and maximal desired edge length for all entities of type *typ* and reference *ref*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typ`: type of entity (triangle, edge,...).
* `ref`: reference of the entity.
* `hmin`: minimal edge size.
* `hmax`: maximal edge size.
* `hausd`: value of the Hausdorff number.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_localParameter(MMG5_pMesh mesh, MMG5_pSol sol, int typ, MMG5_int ref,double hmin,double hmax,double hausd);
```
"""
function MMG2D_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)
    @ccall libmmg2d.MMG2D_Set_localParameter(mesh::MMG5_pMesh, sol::MMG5_pSol, typ::Cint, ref::Int32, hmin::Cdouble, hmax::Cdouble, hausd::Cdouble)::Cint
end

"""
    MMG2D_Set_multiMat(mesh, sol, ref, split, rmin, rplus)

Set the reference mapping for the elements of ref *ref* in LS discretization mode.


With this function you can determine which references will be given to the triangles on both sides of the level set, after discretization. Negative and positive here refer to areas where the function is smaller or larger, respectively, than the isovalue of the level set.

# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `ref`: input tetra reference.
* `split`: MMG5_MMAT_NoSplit if the entity must not be split, MMG5_MMAT_Split otherwise
* `rmin`: reference for the negative side after LS discretization
* `rplus`: reference for the positive side after LS discretization
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_multiMat(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int ref,int split, MMG5_int rmin, MMG5_int rplus);
```
"""
function MMG2D_Set_multiMat(mesh, sol, ref, split, rmin, rplus)
    @ccall libmmg2d.MMG2D_Set_multiMat(mesh::MMG5_pMesh, sol::MMG5_pSol, ref::Int32, split::Cint, rmin::Int32, rplus::Int32)::Cint
end

"""
    MMG2D_Set_lsBaseReference(mesh, sol, br)

Set level-set base reference.

Set a new level-set base reference of ref *br* in ls discretization mode. Based references are boundary conditions to which implicit domain can be attached. All implicit volumes that are not attached to listed base references are deleted as spurious volumes by the *rmc* option.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `br`: new level-set base reference.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_lsBaseReference(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int br);
```
"""
function MMG2D_Set_lsBaseReference(mesh, sol, br)
    @ccall libmmg2d.MMG2D_Set_lsBaseReference(mesh::MMG5_pMesh, sol::MMG5_pSol, br::Int32)::Cint
end

"""
    MMG2D_Set_meshSize(mesh, np, nt, nquad, na)

Set the numbers of entities in the mesh.

Set the number of vertices, triangles, quadrangles and edges of the mesh and allocate the associated tables. If call twice, reset the whole mesh to realloc it at the new size


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: number of vertices.
* `nt`: number of triangles.
* `nquad`: number of quads.
* `na`: number of edges.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_meshSize(MMG5_pMesh mesh, MMG5_int np, MMG5_int nt, MMG5_int nquad, MMG5_int na);
```
"""
function MMG2D_Set_meshSize(mesh, np, nt, nquad, na)
    @ccall libmmg2d.MMG2D_Set_meshSize(mesh::MMG5_pMesh, np::Int32, nt::Int32, nquad::Int32, na::Int32)::Cint
end

"""
    MMG2D_Set_solSize(mesh, sol, typEntity, np, typSol)

Set the size and type of a solution field.

Initialize an array of solution field: set dimension, types and number of data. To use to initialize an array of solution fields (not used by Mmg itself).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: type of solutions entities (vertices, triangles, ...,  see MMG5_entities for possible values).
* `np`: number of solutions.
* `typSol`: type of solution (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int typEntity, MMG5_int np, int typSol);
```
"""
function MMG2D_Set_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmg2d.MMG2D_Set_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Cint, np::Int32, typSol::Cint)::Cint
end

"""
    MMG2D_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Initialize an array of solutions field defined at vertices

Initialize an array of solutions field defined at vertices: set dimension, types and number of data. To use to initialize an array of solution fields (not used by Mmg itself).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an allocatable sol structure.
* `nsols`: number of solutions per entity
* `nentities`: number of entities
* `typSol`: Array of size nsol listing the type of the solutions (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol *sol,int nsols, MMG5_int nentities, int *typSol);
```
"""
function MMG2D_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmg2d.MMG2D_Set_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Cint, nentities::Int32, typSol::Ptr{Cint})::Cint
end

"""
    MMG2D_Set_vertex(mesh, c0, c1, ref, pos)

Set the coordinates and reference of a single vertex.

Set vertex of coordinates *c0*, *c1* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_vertices included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: coordinate of the vertex along the first dimension.
* `c1`: coordinate of the vertex along the second dimension.
* `ref`: vertex reference.
* `pos`: position of the vertex in the mesh.
# Returns
1 on success, 0 in case of failure
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_vertex(MMG5_pMesh mesh, double c0, double c1, MMG5_int ref,MMG5_int pos);
```
"""
function MMG2D_Set_vertex(mesh, c0, c1, ref, pos)
    @ccall libmmg2d.MMG2D_Set_vertex(mesh::MMG5_pMesh, c0::Cdouble, c1::Cdouble, ref::Int32, pos::Int32)::Cint
end

"""
    MMG2D_Set_vertices(mesh, vertices, refs)

Set the coordinates and references of all vertices in the mesh.

```c++
[x_1, y_1, x_2, \\ldots, y_N]
```

```c++
[r_1, r_2, \\ldots, r_N]
```



# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: array of vertex coordinates in the order
* `refs`: array of vertex references
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_vertices(MMG5_pMesh mesh, double *vertices,MMG5_int *refs);
```
"""
function MMG2D_Set_vertices(mesh, vertices, refs)
    @ccall libmmg2d.MMG2D_Set_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32})::Cint
end

"""
    MMG2D_Set_corner(mesh, k)

Assign the "corner" attribute to a vertex.

Set the "corner" attribute at vertex *k*. This affects how the vertex is treated during remeshing.



# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Set_corner(mesh, k)
    @ccall libmmg2d.MMG2D_Set_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Unset_corner(mesh, k)

Remove the "corner" attribute from a vertex.

Remove corner attribute from vertex *k* (from 1 to the number of vertices included).



# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Unset_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Unset_corner(mesh, k)
    @ccall libmmg2d.MMG2D_Unset_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Set_requiredVertex(mesh, k)

Assign the "required" attribute to a vertex.

Set vertex *k* as required (*k* from 1 to the number of vertices included). This prevents the remesher from moving the vertex.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Set_requiredVertex(mesh, k)
    @ccall libmmg2d.MMG2D_Set_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Unset_requiredVertex(mesh, k)

Remove the "required" attribute from a vertex.

This function removes the "required" attribute from vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Unset_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Unset_requiredVertex(mesh, k)
    @ccall libmmg2d.MMG2D_Unset_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Set_triangle(mesh, v0, v1, v2, ref, pos)

Set the vertices and reference of a single triangle in a mesh.

This function defines a triangle with vertices *v0*, *v1*, *v2* and reference *ref* at position *pos* in mesh structure (from 1 to the number of triangles included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of triangle.
* `v1`: second vertex of triangle.
* `v2`: third vertex of triangle.
* `ref`: triangle reference.
* `pos`: triangle position in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_triangle(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int ref, MMG5_int pos);
```
"""
function MMG2D_Set_triangle(mesh, v0, v1, v2, ref, pos)
    @ccall libmmg2d.MMG2D_Set_triangle(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG2D_Set_triangles(mesh, tria, refs)

Set the vertices and references of all triangles in a mesh.

```c++
i^{th}
```

tria are stored in tria[(i-1)*3]@3.

```c++
i^{th}
```

tria.

This function sets the vertices and references of all triangles in a mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to the array of the triangle's vertices. The vertices of the
* `refs`: pointer to the array of the triangle references. refs[i-1] is the ref of the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_triangles(MMG5_pMesh mesh, MMG5_int *tria, MMG5_int *refs);
```
"""
function MMG2D_Set_triangles(mesh, tria, refs)
    @ccall libmmg2d.MMG2D_Set_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG2D_Set_requiredTriangle(mesh, k)

Give triangle *k* the "required" attribute.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Set_requiredTriangle(mesh, k)
    @ccall libmmg2d.MMG2D_Set_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Unset_requiredTriangle(mesh, k)

Remove the "required" attribute from triangle *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Unset_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Unset_requiredTriangle(mesh, k)
    @ccall libmmg2d.MMG2D_Unset_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Set_quadrilateral(mesh, v0, v1, v2, v3, ref, pos)

Set the vertices and reference of a single quadrangle in a mesh.

Define a quadrangle with vertices *v0*, *v1*,*v2*,*v3* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_quad included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of quadrangle.
* `v1`: second vertex of quadrangle.
* `v2`: third vertex of quadrangle.
* `v3`: fourth vertex of quadrangle.
* `ref`: quadrangle reference.
* `pos`: quadrangle position in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_quadrilateral(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int v3, MMG5_int ref, MMG5_int pos);
```
"""
function MMG2D_Set_quadrilateral(mesh, v0, v1, v2, v3, ref, pos)
    @ccall libmmg2d.MMG2D_Set_quadrilateral(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, v3::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG2D_Set_quadrilaterals(mesh, quadra, refs)

Set the vertices and references of all quadrangles in a mesh.

```c++
i^{th}
```

quadrangle are stored in quadra[(i-1)*4]@4.

```c++
i^{th}
```

quadrangle is stored in refs[i-1].



# Arguments
* `mesh`: pointer to the mesh structure.
* `quadra`: vertices of the quadrangles of the mesh Vertices of the
* `refs`: array of references. The reference of the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_quadrilaterals(MMG5_pMesh mesh, MMG5_int *quadra, MMG5_int *refs);
```
"""
function MMG2D_Set_quadrilaterals(mesh, quadra, refs)
    @ccall libmmg2d.MMG2D_Set_quadrilaterals(mesh::MMG5_pMesh, quadra::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG2D_Set_edge(mesh, v0, v1, ref, pos)

Define a single edge.

Define an edge with vertices *v0*, *v1* and reference *ref* at position *pos* in the mesh structure (*pos* from 1 to the number of edges included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of edge.
* `v1`: second vertex of edge.
* `ref`: edge reference.
* `pos`: edge position in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_edge(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int ref, MMG5_int pos);
```
"""
function MMG2D_Set_edge(mesh, v0, v1, ref, pos)
    @ccall libmmg2d.MMG2D_Set_edge(mesh::MMG5_pMesh, v0::Int32, v1::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG2D_Set_edges(mesh, edges, refs)

Set the vertices and references of all edges in a mesh.

```c++
i^{th}
```

edge are stored in edge[(i-1)*2]@2.

```c++
i^{th}
```

edge.


# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to the array of edges. Vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_edges(MMG5_pMesh mesh, MMG5_int *edges, MMG5_int* refs);
```
"""
function MMG2D_Set_edges(mesh, edges, refs)
    @ccall libmmg2d.MMG2D_Set_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG2D_Set_requiredEdge(mesh, k)

Give edge *k* the "required" attribute.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Set_requiredEdge(mesh, k)
    @ccall libmmg2d.MMG2D_Set_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Unset_requiredEdge(mesh, k)

Remove the "required" attribute from edge *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Unset_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Unset_requiredEdge(mesh, k)
    @ccall libmmg2d.MMG2D_Unset_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Set_parallelEdge(mesh, k)

Give edge *k* the "parallel" attribute.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_parallelEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG2D_Set_parallelEdge(mesh, k)
    @ccall libmmg2d.MMG2D_Set_parallelEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG2D_Set_scalarSol(met, s, pos)

Set a single value of a sol structure.

Set scalar value *s* at position *pos* in solution structure. (pos from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `s`: solution scalar value.
* `pos`: position of the solution in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_scalarSol(MMG5_pSol met, double s, MMG5_int pos);
```
"""
function MMG2D_Set_scalarSol(met, s, pos)
    @ccall libmmg2d.MMG2D_Set_scalarSol(met::MMG5_pSol, s::Cdouble, pos::Int32)::Cint
end

"""
    MMG2D_Set_scalarSols(met, s)

Set all values of a scalar sol structure.


# Arguments
* `met`: pointer to the sol structure.
* `s`: array of scalar solutions values. s[i-1] is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_scalarSols(MMG5_pSol met, double *s);
```
"""
function MMG2D_Set_scalarSols(met, s)
    @ccall libmmg2d.MMG2D_Set_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Set_vectorSol(met, vx, vy, pos)

Set a single vector value in a sol structure.

Set vectorial value

```c++
(v_x,v_y)
```

at position *pos* in solution structure. ( pos from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `pos`: position of the solution in the mesh (begins at 1).
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_vectorSol(MMG5_pSol met, double vx,double vy, MMG5_int pos);
```
"""
function MMG2D_Set_vectorSol(met, vx, vy, pos)
    @ccall libmmg2d.MMG2D_Set_vectorSol(met::MMG5_pSol, vx::Cdouble, vy::Cdouble, pos::Int32)::Cint
end

"""
    MMG2D_Set_vectorSols(met, sols)

Set all values in a vector sol structure.

Set vectorial solutions at mesh vertices


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of vectorial solutions sols[2*(i-1)]@2 is the solution at vertex i
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_vectorSols(MMG5_pSol met, double *sols);
```
"""
function MMG2D_Set_vectorSols(met, sols)
    @ccall libmmg2d.MMG2D_Set_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Set_tensorSol(met, m11, m12, m22, pos)

Set a single element of a tensor sol structure.

Set tensor value *s* at position *pos* in solution structure (*pos* from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `m11`: value at position (1,1) in the solution tensor.
* `m12`: value at position (1,2) in the solution tensor.
* `m22`: value at position (2,2) in the solution tensor.
* `pos`: position of the solution in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_tensorSol(MMG5_pSol met, double m11, double m12, double m22, MMG5_int pos);
```
"""
function MMG2D_Set_tensorSol(met, m11, m12, m22, pos)
    @ccall libmmg2d.MMG2D_Set_tensorSol(met::MMG5_pSol, m11::Cdouble, m12::Cdouble, m22::Cdouble, pos::Int32)::Cint
end

"""
    MMG2D_Set_tensorSols(met, sols)

Set all elements of a tensor sol structure.

Set tensorial values at position *pos* in solution structure.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of tensorial solutions. sols[3*(i-1)]@3 is the solution at vertex i
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMG2D_Set_tensorSols(met, sols)
    @ccall libmmg2d.MMG2D_Set_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Set_ithSol_inSolsAtVertices(sol, i, s, pos)

Set a single element of one out of multiple solution fields that are defined on vertices.

Set values of the solution at the ith field of the solution array. (*pos* from 1 to *nb_vertices* included and *i* from 1 to *nb_sols*).


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: solution(s) at mesh vertex *pos*.
* `pos`: index of the vertex on which we set the solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_ithSol_inSolsAtVertices(MMG5_pSol sol,int i, double* s,MMG5_int pos);
```
"""
function MMG2D_Set_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmg2d.MMG2D_Set_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMG2D_Set_ithSols_inSolsAtVertices(sol, i, s)

Set all elements of one out of multiple solution fields that are defined on vertices.

Set scalar values of the solution at the ith field of the solution array. (*i* from 1 to *nb_sols*)


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: array of solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[2*(k-1)]@2 for a vectorial solution and s[3*(k-1)]@3 for a tensor solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_ithSols_inSolsAtVertices(MMG5_pSol sol,int i, double* s);
```
"""
function MMG2D_Set_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmg2d.MMG2D_Set_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_meshSize(mesh, np, nt, nquad, na)

recover datas

Get the number of vertices, triangles and edges of the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: pointer to the number of vertices.
* `nt`: pointer to the number of triangles.
* `nquad`: pointer to the number of quads.
* `na`: pointer to the number of edges.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_meshSize(MMG5_pMesh mesh, MMG5_int* np, MMG5_int* nt, MMG5_int* nquad, MMG5_int* na);
```
"""
function MMG2D_Get_meshSize(mesh, np, nt, nquad, na)
    @ccall libmmg2d.MMG2D_Get_meshSize(mesh::MMG5_pMesh, np::Ptr{Int32}, nt::Ptr{Int32}, nquad::Ptr{Int32}, na::Ptr{Int32})::Cint
end

"""
    MMG2D_Get_solSize(mesh, sol, typEntity, np, typSol)

Get the number of solutions, their dimension and their type.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: pointer to the type of entities to which solutions are applied (see MMG5_entities for possible values).
* `np`: pointer to the number of solutions.
* `typSol`: pointer to the type of the solutions (scalar, vectorial, ..., see MMG5_type for possible values)
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int* typEntity, MMG5_int* np, int* typSol);
```
"""
function MMG2D_Get_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmg2d.MMG2D_Get_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Ptr{Cint}, np::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Get the number of elements and dimension of a solution defined on vertices.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of sol structure.
* `nentities`: pointer to the number of entities.
* `typSol`: array of size MMG5\\_NSOL\\_MAX to store type of each solution (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol* sol,int *nsols, MMG5_int* nentities,int* typSol);
```
"""
function MMG2D_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmg2d.MMG2D_Get_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Ptr{Cint}, nentities::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_vertex(mesh, c0, c1, ref, isCorner, isRequired)

Get the coordinates and reference ref of the next vertex of a mesh.

This function retrieves the coordinates *c0* and *c1*, and reference *ref* of the next vertex of a mesh. It is meant to be used in a loop over all vertices. When this function has been called as many times as there are vertices, the internal loop counter will be reset. To obtain data for a specific vertex, the MMG2D_GetByIdx_vertex function can be used instead.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if vertex is corner.
* `isRequired`: pointer to the flag saying if vertex is required.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_vertex(MMG5_pMesh mesh, double* c0, double* c1, MMG5_int* ref, int* isCorner, int* isRequired);
```
"""
function MMG2D_Get_vertex(mesh, c0, c1, ref, isCorner, isRequired)
    @ccall libmmg2d.MMG2D_Get_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_GetByIdx_vertex(mesh, c0, c1, ref, isCorner, isRequired, idx)

Get the coordinates and reference of a specific vertex in the mesh.

Get coordinates *c0*, *c1* and reference *ref* of vertex *idx* of mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if vertex is corner.
* `isRequired`: pointer to the flag saying if vertex is required.
* `idx`: index of vertex to get.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_GetByIdx_vertex(MMG5_pMesh mesh, double* c0, double* c1, MMG5_int* ref, int* isCorner, int* isRequired,MMG5_int idx);
```
"""
function MMG2D_GetByIdx_vertex(mesh, c0, c1, ref, isCorner, isRequired, idx)
    @ccall libmmg2d.MMG2D_GetByIdx_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint}, idx::Int32)::Cint
end

"""
    MMG2D_Get_vertices(mesh, vertices, refs, areCorners, areRequired)

Get the coordinates and references of all vertices in the mesh.

```c++
i^{th}
```

vertex are stored in vertices[(i-1)*2]@2.

```c++
i^th
```

vertex is stored in refs[i-1].

```c++
i^{th}
```

vertex is corner.

```c++
i^{th}
```

vertex is required.


# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: pointer to the array of vertex coordinates. The coordinates of the
* `refs`: pointer to the array of references. The ref of the
* `areCorners`: pointer to the array of flags saying if vertices are corners. areCorners[i-1]=1 if the
* `areRequired`: pointer to the array of flags saying if vertices are required. areRequired[i-1]=1 if the
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_vertices(MMG5_pMesh mesh, double* vertices, MMG5_int* refs, int* areCorners, int* areRequired);
```
"""
function MMG2D_Get_vertices(mesh, vertices, refs, areCorners, areRequired)
    @ccall libmmg2d.MMG2D_Get_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32}, areCorners::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_triangle(mesh, v0, v1, v2, ref, isRequired)

Get the vertices and reference of the next triangle in the mesh.

This function retrieves the vertices *v0*, *v1*, *v2*, and reference *ref* of the next triangle of *mesh*. It is meant to be called in a loop over all triangles. When it has been called as many times as there are triangles, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of triangle.
* `v1`: pointer to the second vertex of triangle.
* `v2`: pointer to the third vertex of triangle.
* `ref`: pointer to the triangle reference.
* `isRequired`: pointer to the flag saying if triangle is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_triangle(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* ref ,int* isRequired);
```
"""
function MMG2D_Get_triangle(mesh, v0, v1, v2, ref, isRequired)
    @ccall libmmg2d.MMG2D_Get_triangle(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_triangles(mesh, tria, refs, areRequired)

Get the vertices and references of all triangles in the mesh.

```c++
i^{th}
```

tria are stored in tria[(i-1)*3]@3.

```c++
i^{th}
```

tria.

```c++
i^{th}
```

tria is required.


# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to the array of triangles vertices Vertices of the
* `refs`: pointer to the array of triangles references. refs[i-1] is the ref of the
* `areRequired`: pointer to array of flags saying if triangles are required. areRequired[i-1]=1 if the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_triangles(MMG5_pMesh mesh, MMG5_int* tria, MMG5_int* refs, int* areRequired);
```
"""
function MMG2D_Get_triangles(mesh, tria, refs, areRequired)
    @ccall libmmg2d.MMG2D_Get_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_quadrilateral(mesh, v0, v1, v2, v3, ref, isRequired)

Get the vertices and reference of the next quadrangle of the mesh.

Get the vertices *v0*,*v1*,*v2*,*v3* and reference *ref* of the next quadrangle of mesh. This function is meant to be called in a loop over all quadrangles. When it has been called as many times as there are quadrangles, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of quadrangle.
* `v1`: pointer to the second vertex of quadrangle.
* `v2`: pointer to the third vertex of quadrangle.
* `v3`: pointer to the fourth vertex of quadrangle.
* `ref`: pointer to the quadrangle reference.
* `isRequired`: pointer to the flag saying if quadrangle is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_quadrilateral(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* v3,MMG5_int* ref, int* isRequired);
```
"""
function MMG2D_Get_quadrilateral(mesh, v0, v1, v2, v3, ref, isRequired)
    @ccall libmmg2d.MMG2D_Get_quadrilateral(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, v3::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_quadrilaterals(mesh, quadra, refs, areRequired)

Get the vertices and references of all quadrangles of the mesh.

```c++
i^{th}
```

quadrangle are stored in quadra[(i-1)*4]@4.

```c++
i^{th}
```

quad is stored in refs[i-1].

```c++
i^{th}
```

quad is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `quadra`: pointer to the array of quadrangles vertices. Vertices of the
* `refs`: pointer to the array of quadrlaterals references. References of the
* `areRequired`: pointer to the array of flags saying if the quadrangles are required. areRequired[i-1]=1 if the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_quadrilaterals(MMG5_pMesh mesh, MMG5_int* quadra,MMG5_int* refs, int* areRequired);
```
"""
function MMG2D_Get_quadrilaterals(mesh, quadra, refs, areRequired)
    @ccall libmmg2d.MMG2D_Get_quadrilaterals(mesh::MMG5_pMesh, quadra::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)

Get the vertices and reference of the next edge in the mesh.

This function retrieves the extremities *e0*, *e1* and reference *ref* of next edge of *mesh*. It is meant to be called in a loop over all edges. When it has been called as many times as there are edges in the mesh, the internal edge counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `e0`: pointer to the first extremity of the edge.
* `e1`: pointer to the second extremity of the edge.
* `ref`: pointer to the edge reference.
* `isRidge`: pointer to the flag saying if the edge is ridge.
* `isRequired`: pointer to the flag saying if the edge is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_edge(MMG5_pMesh mesh, MMG5_int* e0, MMG5_int* e1, MMG5_int* ref, int* isRidge, int* isRequired);
```
"""
function MMG2D_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)
    @ccall libmmg2d.MMG2D_Get_edge(mesh::MMG5_pMesh, e0::Ptr{Int32}, e1::Ptr{Int32}, ref::Ptr{Int32}, isRidge::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_edges(mesh, edges, refs, areRidges, areRequired)

Get the vertices and references of all edges in a mesh.

```c++
i^{th}
```

edge are stored in edge[(i-1)*2]@2.

```c++
i^{th}
```

edge.



# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to the array of edges. Vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
* `areRidges`: 1 if the edge is a ridge, 0 otherwise.
* `areRequired`: 1 if the edge is required, 0 otherwise.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_edges(MMG5_pMesh mesh,MMG5_int *edges,MMG5_int* refs, int *areRidges,int *areRequired);
```
"""
function MMG2D_Get_edges(mesh, edges, refs, areRidges, areRequired)
    @ccall libmmg2d.MMG2D_Get_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32}, areRidges::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_triangleQuality(mesh, met, k)

Get the quality measure of a single triangle in the mesh.

Get quality of triangle *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure.
* `k`: index of the triangle for which we want to get the quality.
# Returns
the computed quality, or 0 on failure
### Prototype
```c
LIBMMG2D_EXPORT double MMG2D_Get_triangleQuality(MMG5_pMesh mesh,MMG5_pSol met, MMG5_int k);
```
"""
function MMG2D_Get_triangleQuality(mesh, met, k)
    @ccall libmmg2d.MMG2D_Get_triangleQuality(mesh::MMG5_pMesh, met::MMG5_pSol, k::Int32)::Cdouble
end

"""
    MMG2D_Get_scalarSol(met, s)

Get the scalar solution value *s* of next element of a solution.

This function is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `s`: pointer to the scalar solution value.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_scalarSol(MMG5_pSol met, double* s);
```
"""
function MMG2D_Get_scalarSol(met, s)
    @ccall libmmg2d.MMG2D_Get_scalarSol(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_scalarSols(met, s)

Get all elements of a scalar sol structure.


# Arguments
* `met`: pointer to the sol structure.
* `s`: array of scalar solutions at mesh vertices. s[i-1] is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_scalarSols(MMG5_pSol met, double* s);
```
"""
function MMG2D_Get_scalarSols(met, s)
    @ccall libmmg2d.MMG2D_Get_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_vectorSol(met, vx, vy)

Get the next element of a vector sol structure.

This function retrieves vectorial solution

```c++
(v_x,v_y)
```

of the next element of *met*. It is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_vectorSol(MMG5_pSol met, double* vx, double* vy);
```
"""
function MMG2D_Get_vectorSol(met, vx, vy)
    @ccall libmmg2d.MMG2D_Get_vectorSol(met::MMG5_pSol, vx::Ptr{Cdouble}, vy::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_vectorSols(met, sols)

Get all elements of a vector sol structure.

```c++
[x_1, y_1, x_2, \\ldots, y_N]
```


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array to store the data in the order
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_vectorSols(MMG5_pSol met, double* sols);
```
"""
function MMG2D_Get_vectorSols(met, sols)
    @ccall libmmg2d.MMG2D_Get_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_tensorSol(met, m11, m12, m22)

Get the next element of a tensor sol structure.

This function is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `m11`: pointer to the position (1,1) in the solution tensor.
* `m12`: pointer to the position (1,2) in the solution tensor.
* `m22`: pointer to the position (2,2) in the solution tensor.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_tensorSol(MMG5_pSol met, double *m11,double *m12,double *m22);
```
"""
function MMG2D_Get_tensorSol(met, m11, m12, m22)
    @ccall libmmg2d.MMG2D_Get_tensorSol(met::MMG5_pSol, m11::Ptr{Cdouble}, m12::Ptr{Cdouble}, m22::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_tensorSols(met, sols)

Get all elements of a tensor sol structure.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of solutions at mesh vertices. sols[3*(i-1)]@3 is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMG2D_Get_tensorSols(met, sols)
    @ccall libmmg2d.MMG2D_Get_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Get_ithSol_inSolsAtVertices(sol, i, s, pos)

Get one out of several scalar solutions at a specific vertex.

Get values of the ith field of the solution array at vertex *pos*. (pos from 1 to the number of vertices included and *i* from 1 to the number of solutions).


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: solution(s) at mesh vertex *pos*.
* `pos`: index of the vertex on which we get the solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_ithSol_inSolsAtVertices(MMG5_pSol sol,int i, double* s,MMG5_int pos);
```
"""
function MMG2D_Get_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmg2d.MMG2D_Get_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMG2D_Get_ithSols_inSolsAtVertices(sol, i, s)

Get one out of several scalar solutions at all vertices in the mesh.

Get values of the solution at the ith field of the solution array. (*i* from 1 to *nb_sols*)


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: array of solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[2*(k-1)]@2 for a vectorial solution and s[3*(k-1)]@3 for a tensor solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_ithSols_inSolsAtVertices(MMG5_pSol sol,int i, double* s);
```
"""
function MMG2D_Get_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmg2d.MMG2D_Get_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMG2D_Chk_meshData(mesh, met)

Check if the number of given entities match with mesh and sol size

Check if the number of given entities match with mesh and sol size (not mandatory) and check mesh datas.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Chk_meshData(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG2D_Chk_meshData(mesh, met)
    @ccall libmmg2d.MMG2D_Chk_meshData(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG2D_Free_allSols(mesh, sol)

Deallocate an array of solution fields


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of solution structure (that stores solution fields).
# Returns
1
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Free_allSols(MMG5_pMesh mesh,MMG5_pSol *sol);
```
"""
function MMG2D_Free_allSols(mesh, sol)
    @ccall libmmg2d.MMG2D_Free_allSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol})::Cint
end

"""
    MMG2D_loadMesh(mesh, filename)

Load a mesh (in .mesh/.mesb format) from file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the readed file.
# Returns
0 if the file is not found, -1 in case of failure for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadMesh(MMG5_pMesh mesh,const char * filename);
```
"""
function MMG2D_loadMesh(mesh, filename)
    @ccall libmmg2d.MMG2D_loadMesh(mesh::MMG5_pMesh, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtpMesh(mesh, met, sol, filename)

Load a mesh and possibly a solution in VTP (VTK) format from file.

Read a mesh and 0 or 1 data fields in VTK vtp file format (.vtp extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtpMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_loadVtpMesh(mesh, met, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtpMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtpMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTP (VTK) format from file.

Read a mesh and a list of data fields in VTK vtp file format (.vtp extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtpMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_loadVtpMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtpMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtuMesh(mesh, met, sol, filename)

Load a mesh and possibly data in VTU (VTK) format from file.

Read a mesh and 0 or 1 data fields in VTK vtu file format (.vtu extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtuMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_loadVtuMesh(mesh, met, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtuMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtuMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTU (VTK) format from file.

Read a mesh and a list of data fields in VTK vtu file format (.vtu extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtuMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_loadVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtkMesh(mesh, met, sol, filename)

Load a mesh and possibly data in VTK format from file.

Read mesh and 0 or 1 data fields in VTK file format (.vtk extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtkMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_loadVtkMesh(mesh, met, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtkMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadVtkMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTK format from file.

This function reads a mesh and a list of data fields in VTK file format (.vtk extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVtkMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_loadVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_loadMshMesh(mesh, sol, filename)

Load a mesh and possibly a solution in .msh format from file.

This function reads a mesh and 0 or 1 data fields in MSH file format (.msh extension). We read only low-order vertices, edges, triangles, and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (lack of memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadMshMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_loadMshMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadMshMesh_and_allData(mesh, sol, filename)

Load a mesh and all data from a file in MSH format.

This function reads a mesh and all data fields from a file in MSH file format (.msh extension). We read only low-order vertices, edges, triangles, quadrangles, tetrahedra and prisms.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a list of solution structures.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (lack of memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadMshMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_loadMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_loadSol(mesh, sol, filename)

Load a metric field (or other solution) in medit's .sol format.

This function loads a metric field. The file in medit format must contain 1 solution: the metric.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure..
* `filename`: name of the solution file.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadSol(MMG5_pMesh mesh,MMG5_pSol sol,const char * filename);
```
"""
function MMG2D_loadSol(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadSol(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadGenericMesh(mesh, met, sol, filename)

Read mesh data in a format determined by the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadGenericMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_loadGenericMesh(mesh, met, sol, filename)
    @ccall libmmg2d.MMG2D_loadGenericMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_loadAllSols(mesh, sol, filename)

Load one or more solutions in a solution file in medit file format.

Load 1 or more solutions in a solution file in medit file format


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of the file to load.
# Returns
0 if the file is not found, -1 if failing for another reason (insufficient memory, file format...), 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadAllSols(MMG5_pMesh mesh,MMG5_pSol *sol, const char* filename);
```
"""
function MMG2D_loadAllSols(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_loadAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_loadVect(arg1, arg2)

### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_loadVect(MMG5_pMesh ,char *);
```
"""
function MMG2D_loadVect(arg1, arg2)
    @ccall libmmg2d.MMG2D_loadVect(arg1::MMG5_pMesh, arg2::Cstring)::Cint
end

"""
    MMG2D_saveMesh(arg1, arg2)

Save a mesh in .mesh/.meshb format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the readed file.
# Returns
0 or -1 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveMesh(MMG5_pMesh ,const char *);
```
"""
function MMG2D_saveMesh(arg1, arg2)
    @ccall libmmg2d.MMG2D_saveMesh(arg1::MMG5_pMesh, arg2::Cstring)::Cint
end

"""
    MMG2D_saveMshMesh(mesh, sol, filename)

Save a mesh and optionally one data field in MSH format, ascii or binary depending on the filename extension.

This function writes a mesh and optionally one data field in MSH file format (.msh extension). It uses ASCII format for .msh extension, binary format for .msb extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveMshMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_saveMshMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveMshMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in MSH format, ascii or binary depending on the filename extension.

This function writes a mesh and a list of data fields in MSH file format (.msh extension). It uses ASCII format for .msh extension, binary format for .mshb extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveMshMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_saveMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtkMesh(mesh, sol, filename)

Save a mesh and optionally one solution in VTK format.

This function writes a mesh and 0 or 1 data fields in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtkMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_saveVtkMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtkMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtkMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTK format.

This function writes a mesh and a list of data fields in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtkMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_saveVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtuMesh(mesh, sol, filename)

Save a mesh and optionally one data field in VTU format.

This function writes a mesh and 0 or 1 data fields in vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtuMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_saveVtuMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtuMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtuMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTU format.

This function writes a mesh and a list of data fields in vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtuMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_saveVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtpMesh(mesh, sol, filename)

Save a mesh and optionally one data field in VTP format.

This function writes a mesh and optionally one data field in polydata Vtk file format (.vtp extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtpMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_saveVtpMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtpMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveVtpMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTP format.

This function writes a mesh and a list of data fields in polydata Vtk file format (.vtp extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVtpMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG2D_saveVtpMesh_and_allData(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveVtpMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_saveTetgenMesh(arg1, arg2)

Save data in Tetgen's Triangle format.

This function saves mesh data in Triangle (or equivalent to Tetgen in 2D) file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file to write
# Returns
0 or -1 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveTetgenMesh(MMG5_pMesh ,const char *);
```
"""
function MMG2D_saveTetgenMesh(arg1, arg2)
    @ccall libmmg2d.MMG2D_saveTetgenMesh(arg1::MMG5_pMesh, arg2::Cstring)::Cint
end

"""
    MMG2D_saveGenericMesh(mesh, sol, filename)

Save mesh data in a file whose format depends on the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file to write
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveGenericMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG2D_saveGenericMesh(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveGenericMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveSol(mesh, sol, filename)

Save metric field in medit solution file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the solution file to write.
# Returns
0 or -1 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveSol(MMG5_pMesh mesh,MMG5_pSol sol ,const char *filename);
```
"""
function MMG2D_saveSol(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveSol(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG2D_saveAllSols(mesh, sol, filename)

Save one or more solutions in a solution file in medit file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of the solution file.
# Returns
0 or -1 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveAllSols(MMG5_pMesh mesh,MMG5_pSol *sol ,const char *filename);
```
"""
function MMG2D_saveAllSols(mesh, sol, filename)
    @ccall libmmg2d.MMG2D_saveAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG2D_saveVect(mesh, sol, filename, lambda)

### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_saveVect(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename,double lambda);
```
"""
function MMG2D_saveVect(mesh, sol, filename, lambda)
    @ccall libmmg2d.MMG2D_saveVect(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring, lambda::Cdouble)::Cint
end

"""
    MMG2D_mmg2dlib(mesh, sol)

Main "program" for the mesh adaptation library.

This function adapts a given mesh, trying to improve the quality, under the given metric and parameters.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a sol structure (metric).
# Returns
MMG5_SUCCESS if successful, MMG5_LOWFAILURE in case there is a failure but a conform mesh is returned and MMG5_STRONGFAILURE if there is a failure and we can't save the mesh.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_mmg2dlib(MMG5_pMesh mesh,MMG5_pSol sol);
```
"""
function MMG2D_mmg2dlib(mesh, sol)
    preserve_signal_handlers() do
        @ccall libmmg2d.MMG2D_mmg2dlib(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cint
    end
end

"""
    MMG2D_mmg2dmesh(mesh, sol)

Main "program" for the mesh generation library.

FIXME: This function creates a triangular mesh from a given polygon, right?


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a sol structure (metric).
# Returns
MMG5_SUCCESS if successful, MMG5_LOWFAILURE if there is a failure but a conform mesh is returned and MMG5_STRONGFAILURE if there is a failure and we can't save the mesh.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_mmg2dmesh(MMG5_pMesh mesh,MMG5_pSol sol);
```
"""
function MMG2D_mmg2dmesh(mesh, sol)
    preserve_signal_handlers() do
        @ccall libmmg2d.MMG2D_mmg2dmesh(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cint
    end
end

"""
    MMG2D_mmg2dls(mesh, sol, met)

Main "program" for the level-set discretization library.

This is the main program for the level-set discretization library. If a metric *met* is provided, it is used to adapt the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a sol structure (level-set function).
* `met`: pointer to a sol structure (metric).
# Returns
MMG5_SUCCESS if successful, MMG5_LOWFAILURE if there is a failure but a conform mesh is saved and MMG5_STRONGFAILURE if there is a failure and we can't save the mesh.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_mmg2dls(MMG5_pMesh mesh,MMG5_pSol sol,MMG5_pSol met);
```
"""
function MMG2D_mmg2dls(mesh, sol, met)
    preserve_signal_handlers() do
        @ccall libmmg2d.MMG2D_mmg2dls(mesh::MMG5_pMesh, sol::MMG5_pSol, met::MMG5_pSol)::Cint
    end
end

"""
    MMG2D_mmg2dmov(mesh, met, disp)

Main "program" for the rigid-body movement library.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a sol structure (displacement).
* `disp`: pointer to a sol (displacement for the lagrangian motion mode) structure.
# Returns
MMG5_SUCCESS if success, MMG5_LOWFAILURE if there is a failure but a conform mesh is saved and MMG5_STRONGFAILURE if there is a failure and we can't save the mesh.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_mmg2dmov(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol disp);
```
"""
function MMG2D_mmg2dmov(mesh, met, disp)
    preserve_signal_handlers() do
        @ccall libmmg2d.MMG2D_mmg2dmov(mesh::MMG5_pMesh, met::MMG5_pSol, disp::MMG5_pSol)::Cint
    end
end

"""
    MMG2D_defaultValues(mesh)

Print the default parameters values.


# Arguments
* `mesh`: pointer to the mesh structure.
# Returns
0 on failure, 1 on success.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_defaultValues(MMG5_pMesh mesh);
```
"""
function MMG2D_defaultValues(mesh)
    @ccall libmmg2d.MMG2D_defaultValues(mesh::MMG5_pMesh)::Cint
end

"""
    MMG2D_parsar(argc, argv, mesh, met, sol)

Store command line arguments.

\\remark no matching fortran function.

# Arguments
* `argc`: number of command line arguments.
* `argv`: command line arguments.
* `mesh`: pointer to the mesh structure.
* `met`: pointer to a metric
* `sol`: pointer to a level-set or displacement function
# Returns
1 if we want to run Mmg after, 0 if not or in case of failure
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_parsar(int argc,char *argv[],MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol);
```
"""
function MMG2D_parsar(argc, argv, mesh, met, sol)
    @ccall libmmg2d.MMG2D_parsar(argc::Cint, argv::Ptr{Cstring}, mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol)::Cint
end

"""
    MMG2D_parsop(mesh, met)

Read a file containing Local parameters (.mmg2d extension)

This function reads a local parameters file. This file must have the same name as the mesh with the *.mmg2d* extension or must be named *DEFAULT*.mmg2d.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_parsop(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG2D_parsop(mesh, met)
    @ccall libmmg2d.MMG2D_parsop(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG2D_usage(prog)

Print help for mmg2d options.


# Arguments
* `prog`: pointer to the program name.
* `return`: 1 on success, 0 on failure.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_usage(char *prog);
```
"""
function MMG2D_usage(prog)
    @ccall libmmg2d.MMG2D_usage(prog::Cstring)::Cint
end

"""
    MMG2D_Set_constantSize(mesh, met)

Compute a constant size map according to the hsiz, hmin and hmax parameters.

This function computes a constant size map according to mesh->info.hsiz, mesh->info.hmin and mesh->info.hmax. It updates these 3 values if not compatible.


# Arguments
* `mesh`: pointer to the mesh structure
* `met`: pointer to the sol structure
# Returns
1 on success
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Set_constantSize(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG2D_Set_constantSize(mesh, met)
    @ccall libmmg2d.MMG2D_Set_constantSize(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG2D_setfunc(mesh, met)

Set function pointers for length, caltri... depending if case is iso or aniso


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to a sol structure.
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_setfunc(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG2D_setfunc(mesh, met)
    @ccall libmmg2d.MMG2D_setfunc(mesh::MMG5_pMesh, met::MMG5_pSol)::Cvoid
end

"""
    MMG2D_Get_numberOfNonBdyEdges(mesh, nb_edges)

Get the number of non-boundary edges.

This function extracts the number of non boundary edges (for DG methods for example). An edge is boundary if it is located at the interface of two domains with different references, if it belongs to one triangle only or if it is a singular edge (ridge or required).

Append these edges to the list of edges.

!!! warning

    reallocate the edge array and append the internal edges. This may modify the behaviour of other functions.


# Arguments
* `mesh`: pointer to the mesh structure.
* `nb_edges`: pointer to the number of non boundary edges.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_numberOfNonBdyEdges(MMG5_pMesh mesh, MMG5_int* nb_edges);
```
"""
function MMG2D_Get_numberOfNonBdyEdges(mesh, nb_edges)
    @ccall libmmg2d.MMG2D_Get_numberOfNonBdyEdges(mesh::MMG5_pMesh, nb_edges::Ptr{Int32})::Cint
end

"""
    MMG2D_Get_nonBdyEdge(mesh, e0, e1, ref, idx)

Get vertices and reference of a non-boundary edge.

This function returns the extremities *e0*, *e1* and reference *ref* of the idx^th non boundary edge (for DG methods for example). An edge is boundary if it is located at the interface of 2 domains with different references, if it belongs to one triangle only or if it is a singular edge (ridge or required).


# Arguments
* `mesh`: pointer to the mesh structure.
* `e0`: pointer to the first extremity of the edge.
* `e1`: pointer to the second extremity of the edge.
* `ref`: pointer to the edge reference.
* `idx`: index of the non boundary edge to get (between 1 and nb\\_edges)
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_nonBdyEdge(MMG5_pMesh mesh, MMG5_int* e0, MMG5_int* e1, MMG5_int* ref, MMG5_int idx);
```
"""
function MMG2D_Get_nonBdyEdge(mesh, e0, e1, ref, idx)
    @ccall libmmg2d.MMG2D_Get_nonBdyEdge(mesh::MMG5_pMesh, e0::Ptr{Int32}, e1::Ptr{Int32}, ref::Ptr{Int32}, idx::Int32)::Cint
end

"""
    MMG2D_Get_adjaTri(mesh, kel, listri)

Return adjacent elements of a triangle.

Find the indices of the 3 adjacent elements of triangle *kel*.

```c++
v_i = 0
```

if the

```c++
i^{th}
```

face has no adjacent element (so we are on a boundary face).


# Arguments
* `mesh`: pointer to the mesh structure.
* `kel`: triangle index.
* `listri`: pointer to the array of indices of the three adjacent triangles of the elt *kel* (the index is 0 if there is no adjacent).
# Returns
1.
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_adjaTri(MMG5_pMesh mesh, MMG5_int kel, MMG5_int listri[3]);
```
"""
function MMG2D_Get_adjaTri(mesh, kel, listri)
    @ccall libmmg2d.MMG2D_Get_adjaTri(mesh::MMG5_pMesh, kel::Int32, listri::Ptr{Int32})::Cint
end

"""
    MMG2D_Get_adjaVertices(mesh, ip, lispoi)

Return adjacent vertices of a triangle.

Find the indices of the adjacent vertices of the vertex *ip*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ip`: vertex index.
* `lispoi`: pointer to an array of size [`MMG2D_LMAX`](@ref) that will contain the indices of adjacent vertices to the vertex *ip*.
# Returns
nbpoi the number of adjacent vertices if success, 0 on failure.
### Prototype
```c
LIBMMG2D_EXPORT MMG5_int MMG2D_Get_adjaVertices(MMG5_pMesh mesh, MMG5_int ip, MMG5_int lispoi[MMG2D_LMAX]);
```
"""
function MMG2D_Get_adjaVertices(mesh, ip, lispoi)
    @ccall libmmg2d.MMG2D_Get_adjaVertices(mesh::MMG5_pMesh, ip::Int32, lispoi::Ptr{Int32})::Int32
end

"""
    MMG2D_Get_adjaVerticesFast(mesh, ip, start, lispoi)

Return adjacent vertices of a triangle.

Find the indices of the adjacent vertices of the vertex *ip* of the triangle *start*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ip`: vertex index.
* `start`: index of a triangle holding *ip*.
* `lispoi`: pointer to an array of size [`MMG2D_LMAX`](@ref) that will contain the indices of adjacent vertices to the vertex *ip*.
# Returns
nbpoi the number of adjacent vertices if success, 0 on failure.
### Prototype
```c
LIBMMG2D_EXPORT MMG5_int MMG2D_Get_adjaVerticesFast(MMG5_pMesh mesh, MMG5_int ip,MMG5_int start, MMG5_int lispoi[MMG2D_LMAX]);
```
"""
function MMG2D_Get_adjaVerticesFast(mesh, ip, start, lispoi)
    @ccall libmmg2d.MMG2D_Get_adjaVerticesFast(mesh::MMG5_pMesh, ip::Int32, start::Int32, lispoi::Ptr{Int32})::Int32
end

"""
    MMG2D_Get_triFromEdge(mesh, ked, ktri, ied)

Find a triangle given an adjacent triangle and an edge number.

Fill *ktri* by the index of the triangle to which belong a boundary edge and *ied* by the index of the edge of the triangle that correspond to the edge.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ked`: index of the boundary edge.
* `ktri`: pointer to the index of the tri (filled by the function).
* `ied`: pointer to the index of the edge of the triangle *ktri* that correspond to the boundary edge *ked*.
# Returns
0 on failure, 1 otherwise
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_triFromEdge(MMG5_pMesh mesh, MMG5_int ked, MMG5_int *ktri, int *ied);
```
"""
function MMG2D_Get_triFromEdge(mesh, ked, ktri, ied)
    @ccall libmmg2d.MMG2D_Get_triFromEdge(mesh::MMG5_pMesh, ked::Int32, ktri::Ptr{Int32}, ied::Ptr{Cint})::Cint
end

"""
    MMG2D_Get_trisFromEdge(mesh, ked, ktri, ied)

Find two triangles given the edge that they share.

Fill *ktri* by the indices of the triangles to which belong a boundary edge and *ied* by the indices of the matching edge in each triangle. If *ked* belongs to one triangle only, ktri[1] = ied[1] = 0.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ked`: index of the boundary edge.
* `ktri`: pointer to an array of size 2 to fill by the indices of the triangles that share the edge *ked* (filled by the function).
* `ied`: pointer to an array of size two to fill by the indices of the edge in each triangle.
# Returns
0 on failure, 1 otherwise
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Get_trisFromEdge(MMG5_pMesh mesh, MMG5_int ked, MMG5_int ktri[2],int ied[2]);
```
"""
function MMG2D_Get_trisFromEdge(mesh, ked, ktri, ied)
    @ccall libmmg2d.MMG2D_Get_trisFromEdge(mesh::MMG5_pMesh, ked::Int32, ktri::Ptr{Int32}, ied::Ptr{Cint})::Cint
end

"""
    MMG2D_Compute_eigenv(m, lambda, vp)

Compute the real eigenvalues and eigenvectors of a symmetric matrix

This function computes the real eigenvalues and eigenvectors of a symmetric matrix m whose upper part is provided (m11, m12, m22, in this order).

lambda[0] is the eigenvalue associated to the eigenvector ( v[0][0], v[0,1] ) in C and to the eigenvector v(1,:) in fortran

lambda[1] is the eigenvalue associated to the eigenvector ( v[1][0], v[1,1] ) in C and to the eigenvector v(2,:) in fortran


# Arguments
* `m`: upper part of a symMetric matrix diagonalizable in |R
* `lambda`: array of the metric eigenvalues
* `vp`: array of the metric eigenvectors
# Returns
the order of the eigenvalues
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_Compute_eigenv(double m[3],double lambda[2],double vp[2][2]);
```
"""
function MMG2D_Compute_eigenv(m, lambda, vp)
    @ccall libmmg2d.MMG2D_Compute_eigenv(m::Ptr{Cdouble}, lambda::Ptr{Cdouble}, vp::Ptr{NTuple{2, Cdouble}})::Cint
end

"""
    MMG2D_Reset_verticestags(mesh)

Reset the vertex tags.

This function resets the tags of all vertices. Be careful: all the tags are deleted.


# Arguments
* `mesh`: pointer to the mesh structure
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Reset_verticestags(MMG5_pMesh mesh);
```
"""
function MMG2D_Reset_verticestags(mesh)
    @ccall libmmg2d.MMG2D_Reset_verticestags(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG2D_Free_triangles(mesh)

Free the mesh elements (and the adjacency information).


# Arguments
* `mesh`: pointer to the mesh structure
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Free_triangles(MMG5_pMesh mesh);
```
"""
function MMG2D_Free_triangles(mesh)
    @ccall libmmg2d.MMG2D_Free_triangles(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG2D_Free_edges(mesh)

Free the mesh edges (and the associated xpoints).


# Arguments
* `mesh`: pointer to the mesh structure
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Free_edges(MMG5_pMesh mesh);
```
"""
function MMG2D_Free_edges(mesh)
    @ccall libmmg2d.MMG2D_Free_edges(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG2D_Free_solutions(mesh, sol)

Free the solution.


# Arguments
* `mesh`: pointer to the mesh structure
* `sol`: pointer to the solution structure
### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Free_solutions(MMG5_pMesh mesh,MMG5_pSol sol);
```
"""
function MMG2D_Free_solutions(mesh, sol)
    @ccall libmmg2d.MMG2D_Free_solutions(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMG2D_Set_commonFunc()

Set common function pointers between mmgs and mmg2d to the matching mmg2d functions.

### Prototype
```c
LIBMMG2D_EXPORT void MMG2D_Set_commonFunc(void);
```
"""
function MMG2D_Set_commonFunc()
    @ccall libmmg2d.MMG2D_Set_commonFunc()::Cvoid
end

"""
    MMG2D_scaleMesh(mesh, met, ls)

Normalize the mesh and size information.

This function scales the mesh and the size information between 0 and 1. Compute a default value for the hmin/hmax parameters if needed.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure.
* `ls`: pointer to a solution structure (level-set or displacement).
# Returns
1 on success, 0 in case of failure (computed bounding box too small or one af the anisotropic input metric is not valid).
### Prototype
```c
LIBMMG2D_EXPORT int MMG2D_scaleMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol ls);
```
"""
function MMG2D_scaleMesh(mesh, met, ls)
    @ccall libmmg2d.MMG2D_scaleMesh(mesh::MMG5_pMesh, met::MMG5_pSol, ls::MMG5_pSol)::Cint
end

"""
    MMG3D_Param

` MMG3D_Param`

Input parameters for the mmg library.

These are the input parameters for the mmg3d library functions. Options prefixed by *MMG3D_IPARAM* require integer values and options prefixed by *MMG3D_DPARAM* require real values. They can be set with the MMG3D_Set_iparameter and MMG3D_Set_dparameter functions, respectively.

| Enumerator                                | Note                                                                               |
| :---------------------------------------- | :--------------------------------------------------------------------------------- |
| MMG3D\\_IPARAM\\_verbose                  | [-1..10], Level of verbosity                                                       |
| MMG3D\\_IPARAM\\_mem                      | [n/-1], Max memory size in MB or keep the default value                            |
| MMG3D\\_IPARAM\\_debug                    | [1/0], Turn on/off debug mode                                                      |
| MMG3D\\_IPARAM\\_angle                    | [1/0], Turn on/off angle detection                                                 |
| MMG3D\\_IPARAM\\_iso                      | [1/0], Enable level-set discretization (volume and surfaces)                       |
| MMG3D\\_IPARAM\\_isosurf                  | [1/0], Enable level-set discretization on the surfaces only                        |
| MMG3D\\_IPARAM\\_nofem                    | [1/0], Do not attempt to make the mesh suitable for finite-element computations    |
| MMG3D\\_IPARAM\\_opnbdy                   | [1/0], Preserve triangles at interface of 2 domains with the same reference        |
| MMG3D\\_IPARAM\\_lag                      | [-1/0/1/2], Enable Lagrangian motion                                               |
| MMG3D\\_IPARAM\\_optim                    | [1/0], Optimize mesh keeping its initial edge sizes                                |
| MMG3D\\_IPARAM\\_optimLES                 | [1/0], Strong mesh optimization for LES computations                               |
| MMG3D\\_IPARAM\\_noinsert                 | [1/0], Avoid/allow vertex insertion                                                |
| MMG3D\\_IPARAM\\_noswap                   | [1/0], Avoid/allow edge or face flipping                                           |
| MMG3D\\_IPARAM\\_nomove                   | [1/0], Avoid/allow vertex relocation                                               |
| MMG3D\\_IPARAM\\_nosurf                   | [1/0], Avoid/allow surface modifications                                           |
| MMG3D\\_IPARAM\\_nreg                     | [0/1], Enable regularization of normals                                            |
| MMG3D\\_IPARAM\\_xreg                     | [0/1], Enable boundary regularization by moving vertices                           |
| MMG3D\\_IPARAM\\_numberOfLocalParam       | [n], Number of local parameters (which will be set with MMG3D_Set_localParameter)  |
| MMG3D\\_IPARAM\\_numberOfLSBaseReferences | [n], Number of base references for bubble removal (requires MMG3D_DPARAM_rmc)      |
| MMG3D\\_IPARAM\\_numberOfMat              | [n], Number of materials in level-set mode                                         |
| MMG3D\\_IPARAM\\_numsubdomain             | [0/n], Save only the subdomain (reference) n (0==all subdomains)                   |
| MMG3D\\_IPARAM\\_renum                    | [1/0], Turn on/off renumbering with Scotch                                         |
| MMG3D\\_IPARAM\\_anisosize                | [1/0], Turn on/off anisotropic metric creation when no metric is provided          |
| MMG3D\\_IPARAM\\_octree                   | [n], Max number of vertices per PROctree cell (DELAUNAY)                           |
| MMG3D\\_IPARAM\\_nosizreq                 | [0/1], Allow/avoid overwriting of sizes at required vertices (advanced usage)      |
| MMG3D\\_IPARAM\\_isoref                   | [0/n], Isosurface boundary material reference                                      |
| MMG3D\\_DPARAM\\_angleDetection           | [val], Value for angle detection (degrees)                                         |
| MMG3D\\_DPARAM\\_hmin                     | [val], Minimal edge length                                                         |
| MMG3D\\_DPARAM\\_hmax                     | [val], Maximal edge length                                                         |
| MMG3D\\_DPARAM\\_hsiz                     | [val], Constant edge length                                                        |
| MMG3D\\_DPARAM\\_hausd                    | [val], Global Hausdorff distance (on all boundaries in the mesh)                   |
| MMG3D\\_DPARAM\\_hgrad                    | [val], Gradation                                                                   |
| MMG3D\\_DPARAM\\_hgradreq                 | [val], Gradation on required entites (advanced usage)                              |
| MMG3D\\_DPARAM\\_ls                       | [val], Function value where the level set is to be discretized                     |
| MMG3D\\_DPARAM\\_xreg                     | [val], Relaxation parameter for boundary regularization (0<val<1)                  |
| MMG3D\\_DPARAM\\_rmc                      | [-1/val], Remove small disconnected components in level-set mode                   |
| MMG3D\\_PARAM\\_size                      | [n], Number of parameters                                                          |
"""
const MMG3D_Param = UInt32
const MMG3D_IPARAM_verbose = 0 % UInt32
const MMG3D_IPARAM_mem = 1 % UInt32
const MMG3D_IPARAM_debug = 2 % UInt32
const MMG3D_IPARAM_angle = 3 % UInt32
const MMG3D_IPARAM_iso = 4 % UInt32
const MMG3D_IPARAM_isosurf = 5 % UInt32
const MMG3D_IPARAM_nofem = 6 % UInt32
const MMG3D_IPARAM_opnbdy = 7 % UInt32
const MMG3D_IPARAM_lag = 8 % UInt32
const MMG3D_IPARAM_optim = 9 % UInt32
const MMG3D_IPARAM_optimLES = 10 % UInt32
const MMG3D_IPARAM_noinsert = 11 % UInt32
const MMG3D_IPARAM_noswap = 12 % UInt32
const MMG3D_IPARAM_nomove = 13 % UInt32
const MMG3D_IPARAM_nosurf = 14 % UInt32
const MMG3D_IPARAM_nreg = 15 % UInt32
const MMG3D_IPARAM_xreg = 16 % UInt32
const MMG3D_IPARAM_numberOfLocalParam = 17 % UInt32
const MMG3D_IPARAM_numberOfLSBaseReferences = 18 % UInt32
const MMG3D_IPARAM_numberOfMat = 19 % UInt32
const MMG3D_IPARAM_numsubdomain = 20 % UInt32
const MMG3D_IPARAM_renum = 21 % UInt32
const MMG3D_IPARAM_anisosize = 22 % UInt32
const MMG3D_IPARAM_octree = 23 % UInt32
const MMG3D_IPARAM_nosizreq = 24 % UInt32
const MMG3D_IPARAM_isoref = 25 % UInt32
const MMG3D_DPARAM_angleDetection = 26 % UInt32
const MMG3D_DPARAM_hmin = 27 % UInt32
const MMG3D_DPARAM_hmax = 28 % UInt32
const MMG3D_DPARAM_hsiz = 29 % UInt32
const MMG3D_DPARAM_hausd = 30 % UInt32
const MMG3D_DPARAM_hgrad = 31 % UInt32
const MMG3D_DPARAM_hgradreq = 32 % UInt32
const MMG3D_DPARAM_ls = 33 % UInt32
const MMG3D_DPARAM_xreg = 34 % UInt32
const MMG3D_DPARAM_rmc = 35 % UInt32
const MMG3D_PARAM_size = 36 % UInt32

"""
    MMG3D_Init_fileNames(mesh, sol)

Initialize file names to their default values.

This function initializes all file names to their default values.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_Init_fileNames(MMG5_pMesh mesh, MMG5_pSol sol);
```
"""
function MMG3D_Init_fileNames(mesh, sol)
    @ccall libmmg3d.MMG3D_Init_fileNames(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMG3D_Init_parameters(mesh)

Initialize parameters to their default values

Initialization of the input parameters (stored in the Info structure).


# Arguments
* `mesh`: pointer to the mesh structure.
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_Init_parameters(MMG5_pMesh mesh);
```
"""
function MMG3D_Init_parameters(mesh)
    @ccall libmmg3d.MMG3D_Init_parameters(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG3D_Set_inputMeshName(mesh, meshin)

Set the name of input mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshin`: input mesh name.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_inputMeshName(MMG5_pMesh mesh,const char* meshin);
```
"""
function MMG3D_Set_inputMeshName(mesh, meshin)
    @ccall libmmg3d.MMG3D_Set_inputMeshName(mesh::MMG5_pMesh, meshin::Cstring)::Cint
end

"""
    MMG3D_Set_outputMeshName(mesh, meshout)

Set the name of output mesh file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshout`: name of the output mesh file.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_outputMeshName(MMG5_pMesh mesh, const char* meshout);
```
"""
function MMG3D_Set_outputMeshName(mesh, meshout)
    @ccall libmmg3d.MMG3D_Set_outputMeshName(mesh::MMG5_pMesh, meshout::Cstring)::Cint
end

"""
    MMG3D_Set_inputSolName(mesh, sol, solin)

Set the name of input solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solin`: name of the input solution file.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_inputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solin);
```
"""
function MMG3D_Set_inputSolName(mesh, sol, solin)
    @ccall libmmg3d.MMG3D_Set_inputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solin::Cstring)::Cint
end

"""
    MMG3D_Set_outputSolName(mesh, sol, solout)

Set the name of the output solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solout`: name of the output solution file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_outputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solout);
```
"""
function MMG3D_Set_outputSolName(mesh, sol, solout)
    @ccall libmmg3d.MMG3D_Set_outputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solout::Cstring)::Cint
end

"""
    MMG3D_Set_inputParamName(mesh, fparamin)

Set the name of the input parameter file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `fparamin`: name of the input parameter file.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_inputParamName(MMG5_pMesh mesh, const char* fparamin);
```
"""
function MMG3D_Set_inputParamName(mesh, fparamin)
    @ccall libmmg3d.MMG3D_Set_inputParamName(mesh::MMG5_pMesh, fparamin::Cstring)::Cint
end

"""
    MMG3D_Set_solSize(mesh, sol, typEntity, np, typSol)

Initialize a solution field.

Initialize a solution field: set dimension, types and number of data. To use to initialize a metric, a level-set or a displacement field.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: type of entities on which the solution is defined (vertices, triangles, ...). See MMG5_entities for the defined entity types. Currently only MMG5_Vertex is supported.
* `np`: number of solutions.
* `typSol`: type of solution (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int typEntity, MMG5_int np, int typSol);
```
"""
function MMG3D_Set_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmg3d.MMG3D_Set_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Cint, np::Int32, typSol::Cint)::Cint
end

"""
    MMG3D_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Initialize an array of solution values defined at vertices

Initialize a solution field defined at vertices: set dimension, types and number of data values. (not used by Mmg itself).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an allocatable sol structure.
* `nsols`: number of solutions per entity
* `nentities`: number of vertices
* `typSol`: Array of size nsols listing the type of the solutions (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol *sol,int nsols, MMG5_int nentities, int *typSol);
```
"""
function MMG3D_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmg3d.MMG3D_Set_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Cint, nentities::Int32, typSol::Ptr{Cint})::Cint
end

"""
    MMG3D_Set_meshSize(mesh, np, ne, nprism, nt, nquad, na)

Set the number of vertices, tetrahedra, prisms, triangles, quadrilaterals, and edges of a mesh.

This function sets the number of vertices, tetrahedra, prisms, triangles, quadrilaterals and edges of the mesh and allocates the associated arrays. If called again, it will reset the whole mesh to reallocate it at the new size


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: number of vertices.
* `ne`: number of tetrahedra.
* `nprism`: number of prisms.
* `nt`: number of triangles.
* `nquad`: number of quads.
* `na`: number of edges.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_meshSize(MMG5_pMesh mesh,MMG5_int np,MMG5_int ne,MMG5_int nprism, MMG5_int nt,MMG5_int nquad,MMG5_int na);
```
"""
function MMG3D_Set_meshSize(mesh, np, ne, nprism, nt, nquad, na)
    @ccall libmmg3d.MMG3D_Set_meshSize(mesh::MMG5_pMesh, np::Int32, ne::Int32, nprism::Int32, nt::Int32, nquad::Int32, na::Int32)::Cint
end

"""
    MMG3D_Set_vertex(mesh, c0, c1, c2, ref, pos)

Set the coordinates of a single vertex.

This function sets the coordinates of a vertex *c0*, *c1*,*c2* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_vertices included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: coordinate of the vertex along the first dimension.
* `c1`: coordinate of the vertex along the second dimension.
* `c2`: coordinate of the vertex along the third dimension.
* `ref`: vertex reference.
* `pos`: position of the vertex in the mesh.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_vertex(MMG5_pMesh mesh, double c0, double c1, double c2, MMG5_int ref,MMG5_int pos);
```
"""
function MMG3D_Set_vertex(mesh, c0, c1, c2, ref, pos)
    @ccall libmmg3d.MMG3D_Set_vertex(mesh::MMG5_pMesh, c0::Cdouble, c1::Cdouble, c2::Cdouble, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_vertices(mesh, vertices, refs)

Set all vertex coordinates and references in a mesh structure

```c++
[x_1, y_1, z_1, x_2, \\ldots, z_N]
```

where

```c++
N
```

is the number of vertices in the mesh.

```c++
i
```

is stored in refs[

```c++
i-1
```

].

This function sets the coordinates and references of all vertices in a mesh structure. The number of vertices in the mesh must have been set before.



# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: array of vertex coordinates in the order
* `refs`: array of vertex references. The reference of vertex
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_vertices(MMG5_pMesh mesh, double *vertices,MMG5_int *refs);
```
"""
function MMG3D_Set_vertices(mesh, vertices, refs)
    @ccall libmmg3d.MMG3D_Set_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Set_tetrahedron(mesh, v0, v1, v2, v3, ref, pos)

set a single tetrahedron's vertices

Assign the vertices *v0*, *v1*,*v2*,*v3* and reference *ref* to the tetrahedron at position *pos* in the mesh structure. *pos* ranges from 1 to nb\\_tetra included.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of tetrahedron.
* `v1`: second vertex of tetrahedron.
* `v2`: third vertex of tetrahedron.
* `v3`: fourth vertex of tetrahedron.
* `ref`: tetrahedron reference.
* `pos`: tetrahedron position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_tetrahedron(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int v3, MMG5_int ref, MMG5_int pos);
```
"""
function MMG3D_Set_tetrahedron(mesh, v0, v1, v2, v3, ref, pos)
    @ccall libmmg3d.MMG3D_Set_tetrahedron(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, v3::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_tetrahedra(mesh, tetra, refs)

Set the vertices and references of all tetrahedra in a mesh structure

```c++
i^{th}
```

tetrahedron are given by tetra[(i-1)*4] to tetra[(i-1)*4+3] included.

```c++
i^{th}
```

tetrahedron is given by refs[i-1].

This function sets the vertices and references of all tetrahedra in a mesh.



# Arguments
* `mesh`: pointer to the mesh structure.
* `tetra`: vertices of the tetras of the mesh given. The vertices of the
* `refs`: array of the tetrahedra references. The references of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_tetrahedra(MMG5_pMesh mesh, MMG5_int *tetra, MMG5_int *refs);
```
"""
function MMG3D_Set_tetrahedra(mesh, tetra, refs)
    @ccall libmmg3d.MMG3D_Set_tetrahedra(mesh::MMG5_pMesh, tetra::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Set_prism(mesh, v0, v1, v2, v3, v4, v5, ref, pos)

Set the vertices and reference of a single prism in a mesh.

This function sets the six vertices *v0*, *v1*,*v2*,*v3*,*v4*,*v5* and reference *ref* for the prism at position *pos* in the mesh structure (from 1 to nb\\_prisms included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of prism.
* `v1`: second vertex of prism.
* `v2`: third vertex of prism.
* `v3`: fourth vertex of prism.
* `v4`: fifth vertex of prism.
* `v5`: sixth vertex of prism.
* `ref`: prism reference.
* `pos`: prism position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_prism(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int v3, MMG5_int v4, MMG5_int v5, MMG5_int ref, MMG5_int pos);
```
"""
function MMG3D_Set_prism(mesh, v0, v1, v2, v3, v4, v5, ref, pos)
    @ccall libmmg3d.MMG3D_Set_prism(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, v3::Int32, v4::Int32, v5::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_prisms(mesh, prisms, refs)

Set the vertices and references of all prisms in a mesh.

```c++
i^{th}
```

prism are stored in prism[(i-1)*6] to prism[(i-1)*6+5] included.

```c++
i^{th}
```

prism is stored in refs[i-1].

This function sets the vertices and references of all prisms in a mesh.



# Arguments
* `mesh`: pointer to the mesh structure.
* `prisms`: vertices of the prisms of the mesh Vertices of the
* `refs`: array of the prisms references. The references of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_prisms(MMG5_pMesh mesh, MMG5_int *prisms, MMG5_int *refs);
```
"""
function MMG3D_Set_prisms(mesh, prisms, refs)
    @ccall libmmg3d.MMG3D_Set_prisms(mesh::MMG5_pMesh, prisms::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Set_triangle(mesh, v0, v1, v2, ref, pos)

Set the vertices and reference of a single triangle in a mesh.

This function defines a triangle of vertices *v0*, *v1*, *v2* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_triangle included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of triangle.
* `v1`: second vertex of triangle.
* `v2`: third vertex of triangle.
* `ref`: triangle reference.
* `pos`: triangle position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_triangle(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int ref,MMG5_int pos);
```
"""
function MMG3D_Set_triangle(mesh, v0, v1, v2, ref, pos)
    @ccall libmmg3d.MMG3D_Set_triangle(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_triangles(mesh, tria, refs)

Set the vertices and references of all triangles in a mesh.

```c++
i^{th}
```

tria are stored in tria[(i-1)*3]@3.

```c++
i^{th}
```

tria.

This function sets the vertices and references of all triangles in a mesh.



# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to the array of the tria vertices Vertices of the
* `refs`: pointer to the array of the triangle references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_triangles(MMG5_pMesh mesh, MMG5_int *tria, MMG5_int *refs);
```
"""
function MMG3D_Set_triangles(mesh, tria, refs)
    @ccall libmmg3d.MMG3D_Set_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Set_quadrilateral(mesh, v0, v1, v2, v3, ref, pos)

Set the vertices and reference of a single quadrilateral in a mesh.

Set a quadrilateral of vertices *v0*, *v1*, *v2*, *v3* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_quadrangles included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of quadrilateral.
* `v1`: second vertex of quadrilateral.
* `v2`: third vertex of quadrilateral.
* `v3`: fourth vertex of quadrilateral.
* `ref`: quadrilateral reference.
* `pos`: quadrilateral position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_quadrilateral(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int v3, MMG5_int ref,MMG5_int pos);
```
"""
function MMG3D_Set_quadrilateral(mesh, v0, v1, v2, v3, ref, pos)
    @ccall libmmg3d.MMG3D_Set_quadrilateral(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, v3::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_quadrilaterals(mesh, quads, refs)

Set the vertices and references of all quadrilaterals in a mesh.

```c++
i^{th}
```

quadra are stored in quads[(i-1)*3]@3.

```c++
i^{th}
```

quadra.



# Arguments
* `mesh`: pointer to the mesh structure.
* `quads`: pointer to the array of the quads vertices Vertices of the
* `refs`: pointer to the array of the quadrilateral references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_quadrilaterals(MMG5_pMesh mesh, MMG5_int *quads, MMG5_int *refs);
```
"""
function MMG3D_Set_quadrilaterals(mesh, quads, refs)
    @ccall libmmg3d.MMG3D_Set_quadrilaterals(mesh::MMG5_pMesh, quads::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Set_edge(mesh, v0, v1, ref, pos)

Set the vertices and reference of a single edge in a mesh.

Set edges of extremities *v0*, *v1* and reference *ref* at position *pos* in mesh structure (from 1 to nb\\_edges included)


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first extremity of the edge.
* `v1`: second extremity of the edge.
* `ref`: edge reference.
* `pos`: edge position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_edge(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int ref,MMG5_int pos);
```
"""
function MMG3D_Set_edge(mesh, v0, v1, ref, pos)
    @ccall libmmg3d.MMG3D_Set_edge(mesh::MMG5_pMesh, v0::Int32, v1::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMG3D_Set_corner(mesh, k)

Assign the "corner" attribute to a vertex.

Set the "corner" attribute at vertex *k*. This affects how the vertex is treated during remeshing.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_corner(mesh, k)
    @ccall libmmg3d.MMG3D_Set_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_corner(mesh, k)

Remove the "corner" attribute from a vertex.

Remove corner attribute from vertex *k* (from 1 to the number of vertices included).



# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_corner(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_requiredVertex(mesh, k)

Assign the "required" attribute to a vertex.

Set vertex *k* as required (*k* from 1 to nb\\_vertices included). This prevents the remesher from moving the vertex.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_requiredVertex(mesh, k)
    @ccall libmmg3d.MMG3D_Set_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_requiredVertex(mesh, k)

Remove required attribute from a vertex.

This function removes the required attribute from vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_requiredVertex(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_requiredTetrahedron(mesh, k)

Assign the "required" attribute to a tetrahedron.

Set element *k* as required (*k* from 1 to nb\\_tetra included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: element index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredTetrahedron(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_requiredTetrahedron(mesh, k)
    @ccall libmmg3d.MMG3D_Set_requiredTetrahedron(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_requiredTetrahedron(mesh, k)

Remove the "required" attribute from a tetrahedron.

Remove required attribute from element *k* (*k* from 1 to nb\\_tetra included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: element index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredTetrahedron(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_requiredTetrahedron(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_requiredTetrahedron(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_requiredTetrahedra(mesh, reqIdx, nreq)

Assign the "required" attribute to multiple tetrahedra.

Determine which tetrahedra have the "required" attribute.


# Arguments
* `mesh`: pointer to the mesh structure.
* `reqIdx`: array of the indices of the required elements.
* `nreq`: number of required elements
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredTetrahedra(MMG5_pMesh mesh, MMG5_int *reqIdx, MMG5_int nreq);
```
"""
function MMG3D_Set_requiredTetrahedra(mesh, reqIdx, nreq)
    @ccall libmmg3d.MMG3D_Set_requiredTetrahedra(mesh::MMG5_pMesh, reqIdx::Ptr{Int32}, nreq::Int32)::Cint
end

"""
    MMG3D_Unset_requiredTetrahedra(mesh, reqIdx, nreq)

Remove the "required" attribute from multiple tetrahedra.

Remove required attribute from a list of Tetra whose indices are contained in array *reqIdx*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `reqIdx`: array of the indices of the required elements.
* `nreq`: number of required elements
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredTetrahedra(MMG5_pMesh mesh, MMG5_int *reqIdx, MMG5_int nreq);
```
"""
function MMG3D_Unset_requiredTetrahedra(mesh, reqIdx, nreq)
    @ccall libmmg3d.MMG3D_Unset_requiredTetrahedra(mesh::MMG5_pMesh, reqIdx::Ptr{Int32}, nreq::Int32)::Cint
end

"""
    MMG3D_Set_requiredTriangle(mesh, k)

Assign the "required" attribute to a single triangle.

Set triangle *k* as required (*k* from 1 to nb\\_tria included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_requiredTriangle(mesh, k)
    @ccall libmmg3d.MMG3D_Set_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_requiredTriangle(mesh, k)

Remove the "required" attribute from a single triangle.

Remove required attribute from triangle *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_requiredTriangle(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_requiredTriangles(mesh, reqIdx, nreq)

Assign the "required" attribute to multiple triangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `reqIdx`: array of the indices of the required triangles.
* `nreq`: number of required triangles
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredTriangles(MMG5_pMesh mesh, MMG5_int *reqIdx, MMG5_int nreq);
```
"""
function MMG3D_Set_requiredTriangles(mesh, reqIdx, nreq)
    @ccall libmmg3d.MMG3D_Set_requiredTriangles(mesh::MMG5_pMesh, reqIdx::Ptr{Int32}, nreq::Int32)::Cint
end

"""
    MMG3D_Unset_requiredTriangles(mesh, reqIdx, nreq)

Remove the "required" attribute from multiple triangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `reqIdx`: array of the indices of the required trias.
* `nreq`: number of required trias
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredTriangles(MMG5_pMesh mesh, MMG5_int *reqIdx, MMG5_int nreq);
```
"""
function MMG3D_Unset_requiredTriangles(mesh, reqIdx, nreq)
    @ccall libmmg3d.MMG3D_Unset_requiredTriangles(mesh::MMG5_pMesh, reqIdx::Ptr{Int32}, nreq::Int32)::Cint
end

"""
    MMG3D_Set_parallelTriangle(mesh, k)

Assign the "parallel" attribute to a single triangle.

Set triangle *k* as parallel (triangle at the interface between two processors, ie, this triangle is required). (*k* from 1 to nb\\_tria included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_parallelTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_parallelTriangle(mesh, k)
    @ccall libmmg3d.MMG3D_Set_parallelTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_parallelTriangle(mesh, k)

Remove the "parallel" attribute from a single triangle.

Remove parallel attribute from triangle *k* (i.e. triangles aren't preserved anymore). (*k* from 1 to nb\\_tria included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_parallelTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_parallelTriangle(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_parallelTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_parallelTriangles(mesh, parIdx, npar)

Assign the "parallel" attribute to multiple triangles.

Set the parallel triangles (triangles at the interface between processors, i.e. these triangles are required).


# Arguments
* `mesh`: pointer to the mesh structure
* `parIdx`: array of indices of triangles
* `npar`: number of triangles
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_parallelTriangles(MMG5_pMesh mesh, MMG5_int *parIdx, MMG5_int npar);
```
"""
function MMG3D_Set_parallelTriangles(mesh, parIdx, npar)
    @ccall libmmg3d.MMG3D_Set_parallelTriangles(mesh::MMG5_pMesh, parIdx::Ptr{Int32}, npar::Int32)::Cint
end

"""
    MMG3D_Unset_parallelTriangles(mesh, parIdx, npar)

Remove the "parallel" attribute from multiple triangles.

Remove parallel attributes from triangles (i.e. triangles aren't preserved anymore).


# Arguments
* `mesh`: pointer to the mesh structure.
* `parIdx`: array of the indices of triangles
* `npar`: number of triangles
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_parallelTriangles(MMG5_pMesh mesh, MMG5_int *parIdx, MMG5_int npar);
```
"""
function MMG3D_Unset_parallelTriangles(mesh, parIdx, npar)
    @ccall libmmg3d.MMG3D_Unset_parallelTriangles(mesh::MMG5_pMesh, parIdx::Ptr{Int32}, npar::Int32)::Cint
end

"""
    MMG3D_Set_ridge(mesh, k)

Assign the "ridge" attribute to a single edge.

Set the "ridge" attribute at edge *k*. This affects how the remesher treats the edge and the adjacent triangles or tetrahedra.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_ridge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_ridge(mesh, k)
    @ccall libmmg3d.MMG3D_Set_ridge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_ridge(mesh, k)

Remove the "ridge" attribute from a single edge.

Remove ridge attribute at edge *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_ridge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_ridge(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_ridge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_requiredEdge(mesh, k)

Assign the "required" attribute to a single edge.

Set edge *k* as required.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Set_requiredEdge(mesh, k)
    @ccall libmmg3d.MMG3D_Set_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Unset_requiredEdge(mesh, k)

Remove the "required" attribute from a single edge.

Remove required attribute from edge *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Unset_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMG3D_Unset_requiredEdge(mesh, k)
    @ccall libmmg3d.MMG3D_Unset_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMG3D_Set_normalAtVertex(mesh, k, n0, n1, n2)

Set the normal orientation at a single vertex.

Set normal (n0,n1,n2) at vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index
* `n0`: x componant of the normal at vertex *k*.
* `n1`: y componant of the normal at vertex *k*.
* `n2`: z componant of the normal at vertex *k*.
# Returns
1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_normalAtVertex(MMG5_pMesh mesh, MMG5_int k, double n0, double n1, double n2);
```
"""
function MMG3D_Set_normalAtVertex(mesh, k, n0, n1, n2)
    @ccall libmmg3d.MMG3D_Set_normalAtVertex(mesh::MMG5_pMesh, k::Int32, n0::Cdouble, n1::Cdouble, n2::Cdouble)::Cint
end

"""
    MMG3D_Set_scalarSol(met, s, pos)

Set a single element of a scalar solution structure.

Set scalar value *s* at position *pos* in solution structure (pos from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `s`: solution scalar value.
* `pos`: position of the solution in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_scalarSol(MMG5_pSol met, double s,MMG5_int pos);
```
"""
function MMG3D_Set_scalarSol(met, s, pos)
    @ccall libmmg3d.MMG3D_Set_scalarSol(met::MMG5_pSol, s::Cdouble, pos::Int32)::Cint
end

"""
    MMG3D_Set_scalarSols(met, s)

Set the values of all elements of a scalar solution structure.

Set scalar solutions at mesh vertices.


# Arguments
* `met`: pointer to the sol structure.
* `s`: array of the scalar solutions values. s[i-1] is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_scalarSols(MMG5_pSol met, double *s);
```
"""
function MMG3D_Set_scalarSols(met, s)
    @ccall libmmg3d.MMG3D_Set_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Set_vectorSol(met, vx, vy, vz, pos)

Set a single element of a vector solution structure.

Set vectorial value

```c++
(v_x,v_y,v_z)
```

at position *pos* in solution structure. (pos from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
* `pos`: position of the solution in the mesh (begin to 1).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_vectorSol(MMG5_pSol met, double vx,double vy, double vz, MMG5_int pos);
```
"""
function MMG3D_Set_vectorSol(met, vx, vy, vz, pos)
    @ccall libmmg3d.MMG3D_Set_vectorSol(met::MMG5_pSol, vx::Cdouble, vy::Cdouble, vz::Cdouble, pos::Int32)::Cint
end

"""
    MMG3D_Set_vectorSols(met, sols)

Set all elements of a vector solution structure.

Set vectorial solutions at mesh vertices


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of the vectorial solutions sols[3*(i-1)]@3 is the solution at vertex i
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_vectorSols(MMG5_pSol met, double *sols);
```
"""
function MMG3D_Set_vectorSols(met, sols)
    @ccall libmmg3d.MMG3D_Set_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Set_tensorSol(met, m11, m12, m13, m22, m23, m33, pos)

Set a single element of a tensor solution structure.

Set tensorial values at position *pos* in solution structure. (pos from 1 to nb\\_vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `m11`: value of the tensorial solution at position (1,1) in the tensor
* `m12`: value of the tensorial solution at position (1,2) in the tensor
* `m13`: value of the tensorial solution at position (1,3) in the tensor
* `m22`: value of the tensorial solution at position (2,2) in the tensor
* `m23`: value of the tensorial solution at position (2,3) in the tensor
* `m33`: value of the tensorial solution at position (3,3) in the tensor
* `pos`: position of the solution in the mesh (begin to 1).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_tensorSol(MMG5_pSol met, double m11,double m12, double m13, double m22,double m23, double m33, MMG5_int pos);
```
"""
function MMG3D_Set_tensorSol(met, m11, m12, m13, m22, m23, m33, pos)
    @ccall libmmg3d.MMG3D_Set_tensorSol(met::MMG5_pSol, m11::Cdouble, m12::Cdouble, m13::Cdouble, m22::Cdouble, m23::Cdouble, m33::Cdouble, pos::Int32)::Cint
end

"""
    MMG3D_Set_tensorSols(met, sols)

Set all elements of a tensor solution structure.

Set tensorial values by array.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of the tensorial solutions. sols[6*(i-1)]@6 is the solution at vertex i
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMG3D_Set_tensorSols(met, sols)
    @ccall libmmg3d.MMG3D_Set_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Set_ithSol_inSolsAtVertices(sol, i, s, pos)

Set a single element of one out of multiple solution fields that are defined on vertices.

Set values of the solution at the ith field of the solution array and at position *pos* (*pos* from 1 to *nb_vertices* included and *i* from 1 to *nb_sols*).


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: solution(s) at mesh vertex *pos*.
* `pos`: index of the vertex on which we set the solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_ithSol_inSolsAtVertices(MMG5_pSol sol,int i, double* s,MMG5_int pos);
```
"""
function MMG3D_Set_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmg3d.MMG3D_Set_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMG3D_Set_ithSols_inSolsAtVertices(sol, i, s)

Set all elements of one out of multiple solution fields that are defined on vertices.

Set values of the ith field of the solution array by array (*i* from 1 to *nb_sols*).


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: array of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_ithSols_inSolsAtVertices(MMG5_pSol sol,int i, double* s);
```
"""
function MMG3D_Set_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmg3d.MMG3D_Set_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Set_handGivenMesh(mesh)

Finish providing mesh data without using the API functions.

To mark as ended a mesh given without using the API functions (for example, mesh given by mesh->point[i] = 0 ...). This function performs verifications, e.g. to make sure that all tetrahedra are consistently oriented.


# Arguments
* `mesh`: pointer to the mesh structure.
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_Set_handGivenMesh(MMG5_pMesh mesh);
```
"""
function MMG3D_Set_handGivenMesh(mesh)
    @ccall libmmg3d.MMG3D_Set_handGivenMesh(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMG3D_Chk_meshData(mesh, met)

Check if the number of given entities match with mesh and sol size

Check if the number of given entities match with mesh and sol size (not mandatory) and check mesh datas.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Chk_meshData(MMG5_pMesh mesh, MMG5_pSol met);
```
"""
function MMG3D_Chk_meshData(mesh, met)
    @ccall libmmg3d.MMG3D_Chk_meshData(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG3D_Set_iparameter(mesh, sol, iparam, val)

set an integer parameter of the remesher

This function sets the integer parameter *iparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure (unused).
* `iparam`: integer parameter to set (see MMG3D_Param for a list of parameters that can be set).
* `val`: value for the parameter.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_iparameter(MMG5_pMesh mesh,MMG5_pSol sol, int iparam, MMG5_int val);
```
"""
function MMG3D_Set_iparameter(mesh, sol, iparam, val)
    @ccall libmmg3d.MMG3D_Set_iparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, iparam::Cint, val::Int32)::Cint
end

"""
    MMG3D_Set_dparameter(mesh, sol, dparam, val)

set a real-valued parameter of the remesher

This function sets the double parameter *dparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure (unused).
* `dparam`: double parameter to set (see MMG3D_Param for a list of parameters that can be set).
* `val`: value of the parameter.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_dparameter(MMG5_pMesh mesh,MMG5_pSol sol, int dparam, double val);
```
"""
function MMG3D_Set_dparameter(mesh, sol, dparam, val)
    @ccall libmmg3d.MMG3D_Set_dparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, dparam::Cint, val::Cdouble)::Cint
end

"""
    MMG3D_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)

set a local parameter

Set local parameters: set the Hausdorff distance, minimum edge length, and maximum edge length for all entities of type *typ* and reference *ref*.


# Arguments
* `mesh`: pointer to the mesh structure
* `sol`: pointer to the sol structure
* `typ`: type of entity (triangle, edge,...)
* `ref`: reference of the entity
* `hmin`: minimal edge size
* `hmax`: maximal edge size
* `hausd`: Hausdorff distance
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_localParameter(MMG5_pMesh mesh, MMG5_pSol sol, int typ, MMG5_int ref,double hmin,double hmax,double hausd);
```
"""
function MMG3D_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)
    @ccall libmmg3d.MMG3D_Set_localParameter(mesh::MMG5_pMesh, sol::MMG5_pSol, typ::Cint, ref::Int32, hmin::Cdouble, hmax::Cdouble, hausd::Cdouble)::Cint
end

"""
    MMG3D_Set_multiMat(mesh, sol, ref, split, rmin, rplus)

Set the reference mapping for the elements of reference *ref* in level-set discretization mode.


With this function you can determine which references will be given to the tetrahedra on both sides of the level set, after discretization. Negative and positive here refer to volumes where the function is smaller or larger, respectively, than the isovalue of the level set.

# Arguments
* `mesh`: pointer to the mesh structure
* `sol`: pointer to the sol structure
* `ref`: input tetrahedron reference
* `split`: [`MMG5_MMAT_NoSplit`](@ref) if the entity must not be splitted, [`MMG5_MMAT_Split`](@ref) otherwise
* `rmin`: reference for the negative side after LS discretization
* `rplus`: reference for the positive side after LS discretization
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_multiMat(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int ref,int split, MMG5_int rmin, MMG5_int rplus);
```
"""
function MMG3D_Set_multiMat(mesh, sol, ref, split, rmin, rplus)
    @ccall libmmg3d.MMG3D_Set_multiMat(mesh::MMG5_pMesh, sol::MMG5_pSol, ref::Int32, split::Cint, rmin::Int32, rplus::Int32)::Cint
end

"""
    MMG3D_Set_lsBaseReference(mesh, sol, br)

Set a new level-set base reference.

Set a new level-set base reference of ref *br* in LS discretization mode. Base references are boundary conditions to which implicit domains can be attached. All implicit volumes that are not attached to listed base references are deleted as spurious volumes by the *rmc* option.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `br`: new level-set base reference.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_lsBaseReference(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int br);
```
"""
function MMG3D_Set_lsBaseReference(mesh, sol, br)
    @ccall libmmg3d.MMG3D_Set_lsBaseReference(mesh::MMG5_pMesh, sol::MMG5_pSol, br::Int32)::Cint
end

"""
    MMG3D_Get_meshSize(mesh, np, ne, nprism, nt, nquad, na)

recover data

Get the number of vertices, tetrahedra, prisms, triangles, quadrilaterals and edges of the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: pointer to the number of vertices.
* `ne`: pointer to the number of tetrahedra.
* `nprism`: pointer to the number of prisms.
* `nt`: pointer to the number of triangles.
* `nquad`: pointer to the number of quads.
* `na`: pointer to the number of edges.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_meshSize(MMG5_pMesh mesh, MMG5_int* np, MMG5_int* ne,MMG5_int *nprism, MMG5_int* nt, MMG5_int* nquad, MMG5_int* na);
```
"""
function MMG3D_Get_meshSize(mesh, np, ne, nprism, nt, nquad, na)
    @ccall libmmg3d.MMG3D_Get_meshSize(mesh::MMG5_pMesh, np::Ptr{Int32}, ne::Ptr{Int32}, nprism::Ptr{Int32}, nt::Ptr{Int32}, nquad::Ptr{Int32}, na::Ptr{Int32})::Cint
end

"""
    MMG3D_Get_solSize(mesh, sol, typEntity, np, typSol)

Get the number of elements, dimension, and type of a solution structure.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: pointer to the type of entities to which solutions are applied (see MMG5_entities for possible values)
* `np`: pointer to the number of solutions.
* `typSol`: pointer to the type of the solutions (scalar, vectorial, ..., see MMG5_type for possible values)
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int* typEntity, MMG5_int* np,int* typSol);
```
"""
function MMG3D_Get_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmg3d.MMG3D_Get_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Ptr{Cint}, np::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Get the number of elements, type, and dimensions of several solutions defined on vertices.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of sol structure.
* `nsols`: pointer to the number of solutions per entity.
* `nentities`: pointer to the number of solutions.
* `typSol`: array of size [`MMG5_NSOLS_MAX`](@ref) to store type of each solution (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol* sol,int *nsols, MMG5_int* nentities,int* typSol);
```
"""
function MMG3D_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmg3d.MMG3D_Get_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Ptr{Cint}, nentities::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired)

Get the coordinates *c0*, *c1*,*c2* and reference *ref* of the next vertex of *mesh*.

This function retrieves the coordinates *c0*, *c1*,*c2* and reference *ref* of the next vertex of a mesh. It is meant to be used in a loop over all vertices. When this function has been called as many times as there are vertices, the internal loop counter will be reset. To obtain data for a specific vertex, the MMG3D_GetByIdx_vertex function can be used instead.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `c2`: pointer to the coordinate of the vertex along the third dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if vertex is corner.
* `isRequired`: pointer to the flag saying if vertex is required.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_vertex(MMG5_pMesh mesh, double* c0, double* c1, double* c2, MMG5_int* ref,int* isCorner, int* isRequired);
```
"""
function MMG3D_Get_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired)
    @ccall libmmg3d.MMG3D_Get_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, c2::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_GetByIdx_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired, idx)

Get the coordinates and reference of a specific vertex in the mesh.

Get coordinates *c0*, *c1*, *c2* and reference *ref* of vertex *idx* of mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `c2`: pointer to the coordinate of the vertex along the third dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if vertex is corner.
* `isRequired`: pointer to the flag saying if vertex is required.
* `idx`: index of vertex to get.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_GetByIdx_vertex(MMG5_pMesh mesh, double* c0, double* c1, double* c2, MMG5_int* ref, int* isCorner, int* isRequired,MMG5_int idx);
```
"""
function MMG3D_GetByIdx_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired, idx)
    @ccall libmmg3d.MMG3D_GetByIdx_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, c2::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint}, idx::Int32)::Cint
end

"""
    MMG3D_Get_vertices(mesh, vertices, refs, areCorners, areRequired)

Get the coordinates and references of all vertices in the mesh.

```c++
i^{th}
```

vertex are stored in vertices[(i-1)*3]@3.

```c++
i^th
```

vertex is stored in refs[i-1].

```c++
i^{th}
```

vertex is corner.

```c++
i^{th}
```

vertex is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: pointer to the array of coordinates. The coordinates of the
* `refs`: pointer to the array of the vertex references. The ref of the
* `areCorners`: pointer to the array of the flags saying if vertices are corners. areCorners[i-1]=1 if the
* `areRequired`: pointer to the array of flags saying if vertices are required. areRequired[i-1]=1 if the
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_vertices(MMG5_pMesh mesh, double* vertices, MMG5_int* refs, int* areCorners, int* areRequired);
```
"""
function MMG3D_Get_vertices(mesh, vertices, refs, areCorners, areRequired)
    @ccall libmmg3d.MMG3D_Get_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32}, areCorners::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_tetrahedron(mesh, v0, v1, v2, v3, ref, isRequired)

Get the vertices and reference of the next tetrahedron in the mesh.

This function retrieves the vertices *v0*, *v1*, *v2*, *v3* and reference *ref* of the next tetrahedron of *mesh*. It is meant to be called in a loop over all tetrahedra. When it has been called as many times as there are tetrahedra, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of tetrahedron.
* `v1`: pointer to the second vertex of tetrahedron.
* `v2`: pointer to the third vertex of tetrahedron.
* `v3`: pointer to the fourth vertex of tetrahedron.
* `ref`: pointer to the tetrahedron reference.
* `isRequired`: pointer to the flag saying if tetrahedron is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tetrahedron(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* v3,MMG5_int* ref, int* isRequired);
```
"""
function MMG3D_Get_tetrahedron(mesh, v0, v1, v2, v3, ref, isRequired)
    @ccall libmmg3d.MMG3D_Get_tetrahedron(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, v3::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_tetrahedra(mesh, tetra, refs, areRequired)

Get the vertices and reference of all tetrahedra in the mesh.

```c++
i^{th}
```

tetra are stored in tetra[(i-1)*4] to tetra[(i-1)*4+3]

```c++
i^{th}
```

tetra is stored in refs[i-1].

```c++
i^{th}
```

tetrahedron is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `tetra`: pointer to the array where the vertices are to be stored. Vertices of the
* `refs`: pointer to the array of the tetrahedron references. References of the
* `areRequired`: pointer to the array of the flags saying if the tetrahedra are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tetrahedra(MMG5_pMesh mesh, MMG5_int* tetra,MMG5_int* refs, int* areRequired);
```
"""
function MMG3D_Get_tetrahedra(mesh, tetra, refs, areRequired)
    @ccall libmmg3d.MMG3D_Get_tetrahedra(mesh::MMG5_pMesh, tetra::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_prism(mesh, v0, v1, v2, v3, v4, v5, ref, isRequired)

Get the vertices and reference of the next prism in the mesh.

This function retrieves the vertices *v0*, *v1*, *v2*, *v3*, *v4*, *v5* and reference *ref* of the next prism of *mesh*. It is meant to be called in a loop over all prisms. When it has been called as many times as there are prisms, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of prism.
* `v1`: pointer to the second vertex of prism.
* `v2`: pointer to the third vertex of prism.
* `v3`: pointer to the fourth vertex of prism.
* `v4`: pointer to the fifth vertex of prism.
* `v5`: pointer to the sixth vertex of prism.
* `ref`: pointer to the prism reference.
* `isRequired`: pointer to the flag saying if prism is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_prism(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* v3,MMG5_int* v4,MMG5_int* v5,MMG5_int* ref, int* isRequired);
```
"""
function MMG3D_Get_prism(mesh, v0, v1, v2, v3, v4, v5, ref, isRequired)
    @ccall libmmg3d.MMG3D_Get_prism(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, v3::Ptr{Int32}, v4::Ptr{Int32}, v5::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_prisms(mesh, prisms, refs, areRequired)

Get the vertices and references of all prisms in the mesh.

```c++
i^{th}
```

prism are stored in prisms[(i-1)*6] to prisms[(i-1)*6+5].

```c++
i^{th}
```

prism is stored in refs[i-1].

```c++
i^{th}
```

prism is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `prisms`: pointer to the array where the vertices are to be stored Vertices of the
* `refs`: pointer to the array of the prism references. The reference of the
* `areRequired`: pointer to the array of the flags saying if the prisms are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_prisms(MMG5_pMesh mesh, MMG5_int* prisms,MMG5_int* refs, int* areRequired);
```
"""
function MMG3D_Get_prisms(mesh, prisms, refs, areRequired)
    @ccall libmmg3d.MMG3D_Get_prisms(mesh::MMG5_pMesh, prisms::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_triangle(mesh, v0, v1, v2, ref, isRequired)

Get the vertices and reference of the next triangle in the mesh.

This function retrieves the vertices *v0*, *v1*, *v2*, and reference *ref* of the next triangle of *mesh*. It is meant to be called in a loop over all triangles. When it has been called as many times as there are triangles, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of triangle.
* `v1`: pointer to the second vertex of triangle.
* `v2`: pointer to the third vertex of triangle.
* `ref`: pointer to the triangle reference.
* `isRequired`: pointer to the flag saying if triangle is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_triangle(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* ref, int* isRequired);
```
"""
function MMG3D_Get_triangle(mesh, v0, v1, v2, ref, isRequired)
    @ccall libmmg3d.MMG3D_Get_triangle(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_triangles(mesh, tria, refs, areRequired)

Get the vertices and references of all triangles in the mesh.

```c++
i^{th}
```

triangle are stored in tria[(i-1)*3] to tria[(i-1)*3+2].

```c++
i^{th}
```

triangle.

```c++
i^{th}
```

tria is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to the array where the vertices are to be stored Vertices of the
* `refs`: pointer to the array where the references are to be stored. refs[i-1] is the reference of the
* `areRequired`: pointer to array of the flags saying if triangles are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_triangles(MMG5_pMesh mesh, MMG5_int* tria, MMG5_int* refs, int* areRequired);
```
"""
function MMG3D_Get_triangles(mesh, tria, refs, areRequired)
    @ccall libmmg3d.MMG3D_Get_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_quadrilateral(mesh, v0, v1, v2, v3, ref, isRequired)

Get the vertices and reference of the next quadrilateral of the mesh.

Get the vertices *v0*,*v1*,*v2*,*v3* and reference *ref* of the next quadrilateral of mesh. This function is meant to be called in a loop over all quadrilaterals. When it has been called as many times as there are quadrilaterals, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of quadrilateral.
* `v1`: pointer to the second vertex of quadrilateral.
* `v2`: pointer to the third vertex of quadrilateral.
* `v3`: pointer to the fourth vertex of quadrilateral.
* `ref`: pointer to the quadrilateral reference.
* `isRequired`: pointer to the flag saying if quadrilateral is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_quadrilateral(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2,MMG5_int* v3, MMG5_int* ref, int* isRequired);
```
"""
function MMG3D_Get_quadrilateral(mesh, v0, v1, v2, v3, ref, isRequired)
    @ccall libmmg3d.MMG3D_Get_quadrilateral(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, v3::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_quadrilaterals(mesh, quads, refs, areRequired)

Get the vertices and references of all quadrilaterals of the mesh.

```c++
i^{th}
```

quadrilateral are stored in quads[(i-1)*4] to quads[(i-1)*4+3].

```c++
i^{th}
```

quadrilateral.

```c++
i^{th}
```

quadrilateral is required.



# Arguments
* `mesh`: pointer to the mesh structure.
* `quads`: pointer to the array where the vertices will be stored. Vertices of the
* `refs`: pointer to the array of the quadrilaterals references. refs[i-1] is the ref of the
* `areRequired`: pointer to array of the flags saying if quadrilaterals are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_quadrilaterals(MMG5_pMesh mesh, MMG5_int* quads, MMG5_int* refs, int* areRequired);
```
"""
function MMG3D_Get_quadrilaterals(mesh, quads, refs, areRequired)
    @ccall libmmg3d.MMG3D_Get_quadrilaterals(mesh::MMG5_pMesh, quads::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)

Get the vertices and reference of the next edge in the mesh.

This function retrieves the extremities *e0*, *e1* and reference *ref* of next edge of *mesh*. It is meant to be called in a loop over all edges. When it has been called as many times as there are edges in the mesh, the internal edge counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `e0`: pointer to the first extremity of the edge.
* `e1`: pointer to the second extremity of the edge.
* `ref`: pointer to the edge reference.
* `isRidge`: pointer to the flag saying if the edge is ridge.
* `isRequired`: pointer to the flag saying if the edge is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_edge(MMG5_pMesh mesh, MMG5_int* e0, MMG5_int* e1, MMG5_int* ref, int* isRidge, int* isRequired);
```
"""
function MMG3D_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)
    @ccall libmmg3d.MMG3D_Get_edge(mesh::MMG5_pMesh, e0::Ptr{Int32}, e1::Ptr{Int32}, ref::Ptr{Int32}, isRidge::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Set_edges(mesh, edges, refs)

Set the vertices and references of all edges in a mesh.

```c++
i^{th}
```

edge should be given in edges[(i-1)*2] and edges[(i-1)*2+1].

```c++
i^{th}
```

edge.


# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to the array of edges. The vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_edges(MMG5_pMesh mesh, MMG5_int *edges, MMG5_int* refs);
```
"""
function MMG3D_Set_edges(mesh, edges, refs)
    @ccall libmmg3d.MMG3D_Set_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMG3D_Get_edges(mesh, edges, refs, areRidges, areRequired)

Get the vertices and references of all edges in a mesh.

```c++
i^{th}
```

edge are stored in edges[(i-1)*2] and edges[(i-1)*2+1].

```c++
i^{th}
```

edge.


# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to the array of edges. The vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
* `areRidges`: 1 if the edge is a ridge, 0 otherwise.
* `areRequired`: 1 if the edge is required, 0 otherwise.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_edges(MMG5_pMesh mesh,MMG5_int *edges,MMG5_int* refs, int *areRidges,int *areRequired);
```
"""
function MMG3D_Get_edges(mesh, edges, refs, areRidges, areRequired)
    @ccall libmmg3d.MMG3D_Get_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32}, areRidges::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_normalAtVertex(mesh, k, n0, n1, n2)

Get the normal orientation at a single mesh vertex.

This function retrieves the normal (n0,n1,n2) at vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index
* `n0`: x componant of the normal at vertex *k*.
* `n1`: y componant of the normal at vertex *k*.
* `n2`: z componant of the normal at vertex *k*.
# Returns
1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_normalAtVertex(MMG5_pMesh mesh, MMG5_int k, double *n0, double *n1, double *n2);
```
"""
function MMG3D_Get_normalAtVertex(mesh, k, n0, n1, n2)
    @ccall libmmg3d.MMG3D_Get_normalAtVertex(mesh::MMG5_pMesh, k::Int32, n0::Ptr{Cdouble}, n1::Ptr{Cdouble}, n2::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_tetrahedronQuality(mesh, met, k)

Get the quality measure of a single tetrahedron in the mesh.

This function returns the quality measure of tetrahedron *k*. Quality values range from 0 (degenerate) to 1 (best attainable). The function returns 0 if the tetrahedron is flat or has a negative volume, and also if *k* is out of range. In the latter case it will also print a diagnostic message to standard output.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure (may be NULL for an isotropic metric).
* `k`: index of the tetrahedron for which we want to get the quality (from 1 to the number of tetrahedra included)
# Returns
the computed quality or 0 in case of failure.
### Prototype
```c
LIBMMG3D_EXPORT double MMG3D_Get_tetrahedronQuality(MMG5_pMesh mesh, MMG5_pSol met, MMG5_int k);
```
"""
function MMG3D_Get_tetrahedronQuality(mesh, met, k)
    @ccall libmmg3d.MMG3D_Get_tetrahedronQuality(mesh::MMG5_pMesh, met::MMG5_pSol, k::Int32)::Cdouble
end

"""
    MMG3D_Get_scalarSol(met, s)

Get the next element of a scalar solution structure defined at vertices.

This function retrieves the solution *s* of the next vertex of *mesh*. It is meant to be called in a loop over all vertices. When it has been called as many times as there are vertices in the mesh, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `s`: pointer to the scalar solution value.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_scalarSol(MMG5_pSol met, double* s);
```
"""
function MMG3D_Get_scalarSol(met, s)
    @ccall libmmg3d.MMG3D_Get_scalarSol(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_scalarSols(met, s)

Get all elements of a scalar solution structure defined at vertices.


# Arguments
* `met`: pointer to the sol structure.
* `s`: array of the scalar solutions at mesh vertices. The solution at vertex i will be stored in s[i-1].
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_scalarSols(MMG5_pSol met, double* s);
```
"""
function MMG3D_Get_scalarSols(met, s)
    @ccall libmmg3d.MMG3D_Get_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_vectorSol(met, vx, vy, vz)

Get the next element of a vector solution structure.

This function retrieves the next vector-valued element

```c++
(v_x,v_y,vz)
```

of the solution. It is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_vectorSol(MMG5_pSol met, double* vx, double* vy, double* vz);
```
"""
function MMG3D_Get_vectorSol(met, vx, vy, vz)
    @ccall libmmg3d.MMG3D_Get_vectorSol(met::MMG5_pSol, vx::Ptr{Cdouble}, vy::Ptr{Cdouble}, vz::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_vectorSols(met, sols)

Get all elements of a vector solution structure.

Get vectorial solutions at mesh vertices


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of the solutions at mesh vertices. sols[3*(i-1)]@3 is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_vectorSols(MMG5_pSol met, double* sols);
```
"""
function MMG3D_Get_vectorSols(met, sols)
    @ccall libmmg3d.MMG3D_Get_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_tensorSol(met, m11, m12, m13, m22, m23, m33)

Get the next element of a tensor solution structure.

This function retrieves the next element

```c++
(m_{11},m_{12},m_{13},m_{22},m_{23},m_{33})
```

of a tensor-valued solution field. It is meant to be called in a loop over all vertices. When it has been called as many times as there are elements in the solution, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `m11`: pointer to the position (1,1) in the solution tensor.
* `m12`: pointer to the position (1,2) in the solution tensor.
* `m13`: pointer to the position (1,3) in the solution tensor.
* `m22`: pointer to the position (2,2) in the solution tensor.
* `m23`: pointer to the position (2,3) in the solution tensor.
* `m33`: pointer to the position (3,3) in the solution tensor.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tensorSol(MMG5_pSol met, double *m11,double *m12, double *m13, double *m22,double *m23, double *m33);
```
"""
function MMG3D_Get_tensorSol(met, m11, m12, m13, m22, m23, m33)
    @ccall libmmg3d.MMG3D_Get_tensorSol(met::MMG5_pSol, m11::Ptr{Cdouble}, m12::Ptr{Cdouble}, m13::Ptr{Cdouble}, m22::Ptr{Cdouble}, m23::Ptr{Cdouble}, m33::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_tensorSols(met, sols)

Get all elements of a tensor solution field.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of the solutions at mesh vertices. The solution at vertex *i* will be stored in sols[6*(i-1)] to sols[6*(i-1)+5].
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMG3D_Get_tensorSols(met, sols)
    @ccall libmmg3d.MMG3D_Get_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_ithSol_inSolsAtVertices(sol, i, s, pos)

Get one out of several solutions at a specific vertex.

Get values of the ith field of the solution array at vertex *pos*. (pos from 1 to nb\\_vertices included and *i* from 1 to *nb_sols*). The type of solution is inferred from *sol*.


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: solution(s) at mesh vertex *pos*. The required size of this array depends on the type of solution.
* `pos`: index of the vertex on which we get the solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_ithSol_inSolsAtVertices(MMG5_pSol sol,int i, double* s,MMG5_int pos);
```
"""
function MMG3D_Get_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmg3d.MMG3D_Get_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMG3D_Get_ithSols_inSolsAtVertices(sol, i, s)

Get one out of several solutions at all vertices in the mesh.

This function retrieves the values of the solution at the ith field of the solution array (*i* from 1 to *nb_sols*).


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: array of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_ithSols_inSolsAtVertices(MMG5_pSol sol,int i, double* s);
```
"""
function MMG3D_Get_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmg3d.MMG3D_Get_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMG3D_Get_iparameter(mesh, iparam)

Get the value of an integer parameter of the remesher.

Get the value of integer parameter *iparam*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `iparam`: integer parameter to get (see MMG3D_Param for a list of parameters that can be set).
# Returns
The value of integer parameter.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_iparameter(MMG5_pMesh mesh, MMG5_int iparam);
```
"""
function MMG3D_Get_iparameter(mesh, iparam)
    @ccall libmmg3d.MMG3D_Get_iparameter(mesh::MMG5_pMesh, iparam::Int32)::Cint
end

"""
    MMG3D_Add_tetrahedron(mesh, v0, v1, v2, v3, ref)

Add a tetrahedron to the mesh.

This function adds a tetrahedron with vertices *v0*, *v1*, *v2*, *v3* and reference *ref* at the first available position of the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of tetrahedron.
* `v1`: second vertex of tetrahedron.
* `v2`: third vertex of tetrahedron.
* `v3`: fourth vertex of tetrahedron.
* `ref`: tetrahedron reference.
# Returns
0 if unable to create the tetrahedron, the unit-offset index of the new tet if it has strictly positive volume, a negative index if it has a zero or negative volume.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Add_tetrahedron(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int v3, MMG5_int ref);
```
"""
function MMG3D_Add_tetrahedron(mesh, v0, v1, v2, v3, ref)
    @ccall libmmg3d.MMG3D_Add_tetrahedron(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, v3::Int32, ref::Int32)::Cint
end

"""
    MMG3D_Add_vertex(mesh, c0, c1, c2, ref)

Add a vertex to the mesh.

This function adds a vertex with coordinates *c0* *c1* *c2* and reference *ref* at the first available position of the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: x coor of the new vertex
* `c1`: y coor of the new vertex
* `c2`: z coor of the new vertex
* `ref`: vertex reference.
# Returns
0 if unable to create the vertex, the index of the new vertex otherwise.
### Prototype
```c
LIBMMG3D_EXPORT MMG5_int MMG3D_Add_vertex(MMG5_pMesh mesh, double c0, double c1, double c2, MMG5_int ref);
```
"""
function MMG3D_Add_vertex(mesh, c0, c1, c2, ref)
    @ccall libmmg3d.MMG3D_Add_vertex(mesh::MMG5_pMesh, c0::Cdouble, c1::Cdouble, c2::Cdouble, ref::Int32)::Int32
end

"""
    MMG3D_loadMesh(mesh, filename)

Load a mesh (in .mesh/.mesb format) from file.

Read mesh data.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadMesh(MMG5_pMesh mesh,const char *filename);
```
"""
function MMG3D_loadMesh(mesh, filename)
    @ccall libmmg3d.MMG3D_loadMesh(mesh::MMG5_pMesh, filename::Cstring)::Cint
end

"""
    MMG3D_loadMshMesh(mesh, sol, filename)

Load a mesh and possibly a solution in .msh format from file.

This function reads a mesh and 0 or 1 data fields in MSH file format (.msh extension). We read only low-order vertices, edges, triangles, quadrangles, tetrahedra and prisms.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadMshMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_loadMshMesh(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_loadMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_loadVtuMesh(mesh, met, sol, filename)

Load a mesh and possibly a solution in VTU (VTK) format from file.

This function reads a mesh and 0 or 1 data field in VTU (VTK) file format (.vtu extension). We read only low-order vertices, edges, tria, quadra, tetra and prisms. Point and cell references must be stored in PointData or CellData whose names contain the "medit:ref" keyword.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadVtuMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_loadVtuMesh(mesh, met, sol, filename)
    @ccall libmmg3d.MMG3D_loadVtuMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_loadVtuMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTU (VTK) format from file.

This functionreads a mesh and a list of data in VTU file format (.vtu extension). We read only low-order vertices, edges, tria, quadra, tetra and prisms. Point and cell references must be stored in PointData or CellData whose names contains the "medit:ref" keyword.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadVtuMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_loadVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_loadVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_loadVtkMesh(mesh, met, sol, filename)

Load a mesh and possibly a solution from a file in VTK format.

This function reads a mesh and 0 or 1 data fields in VTK file format (.vtu extension). We read only low-order vertices, edges, tria, quadra, tetra and prisms. Point and cell references must be stored in PointData or CellData whose names contain the "medit:ref" keyword.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadVtkMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_loadVtkMesh(mesh, met, sol, filename)
    @ccall libmmg3d.MMG3D_loadVtkMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_loadVtkMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions from a file in VTK format.

Read mesh and a list of data in VTK file format (.vtu extension). We read only low-order vertices, edges, tria, quadra, tetra and prisms. Point and cell references must be stored in PointData or CellData whose names contains the "medit:ref" keyword.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadVtkMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_loadVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_loadVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_loadMshMesh_and_allData(mesh, sol, filename)

Load a mesh and all data from a file in MSH format.

Read mesh and a list of data in MSH file format (.msh extension). We read only low-order vertices, edges, tria, quadra, tetra and prisms.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a list of solution structures.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadMshMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_loadMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_loadMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_loadGenericMesh(mesh, met, sol, filename)

Read mesh data in a format determined by the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadGenericMesh(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_loadGenericMesh(mesh, met, sol, filename)
    @ccall libmmg3d.MMG3D_loadGenericMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_saveMesh(mesh, filename)

Save a mesh in .mesh/.meshb format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: pointer to the name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveMesh(MMG5_pMesh mesh, const char *filename);
```
"""
function MMG3D_saveMesh(mesh, filename)
    @ccall libmmg3d.MMG3D_saveMesh(mesh::MMG5_pMesh, filename::Cstring)::Cint
end

"""
    MMG3D_saveMshMesh(mesh, sol, filename)

Save a mesh in MSH format, ascii or binary depending on the filename extension.

Write mesh and 0 or 1 data in MSH file format (.msh extension). Write binary file for .mshb extension and ASCII for .msh one.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveMshMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_saveMshMesh(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_saveMshMesh_and_allData(mesh, sol, filename)

Save a mesh and data in MSH format, ascii or binary depending on the filename extension.

Write mesh and a list of data fields (that are considered as solutions and not metrics, thus, we do nothing over the ridge vertices) in MSH file format (.msh extension). Save file in ASCII format for .msh extension, in binary format for .mshb one.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveMshMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_saveMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_saveVtkMesh(mesh, sol, filename)

Save a mesh and optionally one solution in VTK format.

Write mesh and 0 or 1 data in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveVtkMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_saveVtkMesh(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveVtkMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_saveVtkMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTK format.

Write mesh and a list of data fields in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveVtkMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_saveVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_saveVtuMesh(mesh, sol, filename)

Save a mesh and optionally one data field in VTU format.

Write mesh and 0 or 1 data in vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveVtuMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_saveVtuMesh(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveVtuMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_saveVtuMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTU format.

Write mesh and a list of data fields in vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveVtuMesh_and_allData(MMG5_pMesh mesh,MMG5_pSol *sol,const char *filename);
```
"""
function MMG3D_saveVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_saveTetgenMesh(arg1, arg2)

Save data in Tetgen's Triangle format.

Save mesh data in Triangle (or equivalent to Tetgen in 3D) file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the readed file.
# Returns
0 or -1 if fail, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveTetgenMesh(MMG5_pMesh ,const char *);
```
"""
function MMG3D_saveTetgenMesh(arg1, arg2)
    @ccall libmmg3d.MMG3D_saveTetgenMesh(arg1::MMG5_pMesh, arg2::Cstring)::Cint
end

"""
    MMG3D_saveGenericMesh(mesh, sol, filename)

Save mesh data in a file whose format depends on the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveGenericMesh(MMG5_pMesh mesh,MMG5_pSol sol,const char *filename);
```
"""
function MMG3D_saveGenericMesh(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveGenericMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_loadSol(mesh, met, filename)

Load a metric field (or other solution).

Load metric field. The solution file must contains only 1 solution: the metric


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if successful.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadSol(MMG5_pMesh mesh,MMG5_pSol met, const char *filename);
```
"""
function MMG3D_loadSol(mesh, met, filename)
    @ccall libmmg3d.MMG3D_loadSol(mesh::MMG5_pMesh, met::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_loadAllSols(mesh, sol, filename)

Load one or more solutions in a solution file in medit file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of file.
# Returns
0 if file is not found, -1 if fail for another reason (insufficient memory, file format...), 1 if successful.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_loadAllSols(MMG5_pMesh mesh,MMG5_pSol *sol, const char* filename);
```
"""
function MMG3D_loadAllSols(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_loadAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_saveSol(mesh, met, filename)

Write isotropic or anisotropic metric.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveSol(MMG5_pMesh mesh,MMG5_pSol met, const char *filename);
```
"""
function MMG3D_saveSol(mesh, met, filename)
    @ccall libmmg3d.MMG3D_saveSol(mesh::MMG5_pMesh, met::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMG3D_saveAllSols(mesh, sol, filename)

Save 1 or more solutions in medit solution file format


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of the solution file.
# Returns
0 or -1 if fail, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_saveAllSols(MMG5_pMesh mesh,MMG5_pSol *sol ,const char *filename);
```
"""
function MMG3D_saveAllSols(mesh, sol, filename)
    @ccall libmmg3d.MMG3D_saveAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMG3D_Free_allSols(mesh, sol)

Deallocate an array of solution fields


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of solution structure (that stores solution fields).
# Returns
1
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Free_allSols(MMG5_pMesh mesh,MMG5_pSol *sol);
```
"""
function MMG3D_Free_allSols(mesh, sol)
    @ccall libmmg3d.MMG3D_Free_allSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol})::Cint
end

"""
    MMG3D_mmg3dlib(mesh, met)

Main "program" for the mesh adaptation library.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol (metric) structure.
# Returns
MMG5_SUCCESS if success, MMG5_LOWFAILURE if fail but a conform mesh is saved or MMG5_STRONGFAILURE if fail and we can't save the mesh.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_mmg3dlib(MMG5_pMesh mesh, MMG5_pSol met );
```
"""
function MMG3D_mmg3dlib(mesh, met)
    preserve_signal_handlers() do
        @ccall libmmg3d.MMG3D_mmg3dlib(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
    end
end

"""
    MMG3D_mmg3dls(mesh, sol, met)

Main "program" for the level-set discretization library.

Main program for the level-set discretization library. If a metric *met* is provided, use it to adapt the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol (level-set) structure.
* `met`: pointer to a sol structure (metric), optional.
# Returns
MMG5_SUCCESS if success, MMG5_LOWFAILURE if fail but a conform mesh is saved or MMG5_STRONGFAILURE if fail and we can't save the mesh.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_mmg3dls(MMG5_pMesh mesh, MMG5_pSol sol, MMG5_pSol met );
```
"""
function MMG3D_mmg3dls(mesh, sol, met)
    preserve_signal_handlers() do
        @ccall libmmg3d.MMG3D_mmg3dls(mesh::MMG5_pMesh, sol::MMG5_pSol, met::MMG5_pSol)::Cint
    end
end

"""
    MMG3D_mmg3dmov(mesh, met, disp)

Main program for the rigid-body movement library.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol (output metric) structure.
* `disp`: pointer to a sol (displacement for the lagrangian motion mode) structure.
# Returns
MMG5_SUCCESS if success, MMG5_LOWFAILURE if fail but a conform mesh is saved or MMG5_STRONGFAILURE if fail and we can't save the mesh.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_mmg3dmov(MMG5_pMesh mesh, MMG5_pSol met, MMG5_pSol disp );
```
"""
function MMG3D_mmg3dmov(mesh, met, disp)
    preserve_signal_handlers() do
        @ccall libmmg3d.MMG3D_mmg3dmov(mesh::MMG5_pMesh, met::MMG5_pSol, disp::MMG5_pSol)::Cint
    end
end

"""
    MMG3D_defaultValues(mesh)

Tools for the library

Print the default parameters values.


# Arguments
* `mesh`: pointer to the mesh structure.
# Returns
0 if fail, 1 if success.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_defaultValues(MMG5_pMesh mesh);
```
"""
function MMG3D_defaultValues(mesh)
    @ccall libmmg3d.MMG3D_defaultValues(mesh::MMG5_pMesh)::Cint
end

"""
    MMG3D_parsar(argc, argv, mesh, met, sol)

Store command-line arguments.

\\remark no matching fortran function.

# Arguments
* `argc`: number of command line arguments.
* `argv`: command line arguments.
* `mesh`: pointer to the mesh structure.
* `met`: pointer to a metric
* `sol`: pointer to a level-set or displacement
# Returns
1 if we want to run Mmg after, 0 if not or if fail.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_parsar(int argc,char *argv[],MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol);
```
"""
function MMG3D_parsar(argc, argv, mesh, met, sol)
    @ccall libmmg3d.MMG3D_parsar(argc::Cint, argv::Ptr{Cstring}, mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol)::Cint
end

"""
    MMG3D_parsop(mesh, met)

Read a file containing Local parameters (.mmg3d extension)

Read local parameters file. This file must have the same name as the mesh with the *.mmg3d* extension or must be named *DEFAULT*.mmg3d.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_parsop(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG3D_parsop(mesh, met)
    @ccall libmmg3d.MMG3D_parsop(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG3D_usage(prog)

Print help for mmg3d options.


# Arguments
* `prog`: pointer to the program name.
* `return`: 1 if success, 0 if fail.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_usage(char *prog);
```
"""
function MMG3D_usage(prog)
    @ccall libmmg3d.MMG3D_usage(prog::Cstring)::Cint
end

"""
    MMG3D_stockOptions(mesh, info)

Store the info structure in the mesh structure.


# Arguments
* `mesh`: pointer to the mesh structure.
* `info`: pointer to the info structure.
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_stockOptions(MMG5_pMesh mesh, MMG5_Info *info);
```
"""
function MMG3D_stockOptions(mesh, info)
    @ccall libmmg3d.MMG3D_stockOptions(mesh::MMG5_pMesh, info::Ptr{MMG5_Info})::Cint
end

"""
    MMG3D_destockOptions(mesh, info)

Recover the info structure stored in the mesh structure.


# Arguments
* `mesh`: pointer to the mesh structure.
* `info`: pointer to the info structure.
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_destockOptions(MMG5_pMesh mesh, MMG5_Info *info);
```
"""
function MMG3D_destockOptions(mesh, info)
    @ccall libmmg3d.MMG3D_destockOptions(mesh::MMG5_pMesh, info::Ptr{MMG5_Info})::Cvoid
end

"""
    MMG3D_mmg3dcheck(mesh, met, sol, critmin, lmin, lmax, eltab, metRidTyp)

Checks

Search invalid elements (in term of quality or edge length) in a mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure (metric).
* `sol`: pointer to the sol structure (ls or displacement).
* `critmin`: minimum quality for elements.
* `lmin`: minimum edge length.
* `lmax`: maximum ede length.
* `eltab`: array of invalid elements.
* `metRidTyp`: Type of storage of ridges metrics: 0 for classic storage (before the MMG5\\_defsiz call), 1 for special storage (after this call).
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_mmg3dcheck(MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol,double critmin, double lmin, double lmax, MMG5_int *eltab,int8_t metRidTyp);
```
"""
function MMG3D_mmg3dcheck(mesh, met, sol, critmin, lmin, lmax, eltab, metRidTyp)
    preserve_signal_handlers() do
        @ccall libmmg3d.MMG3D_mmg3dcheck(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, critmin::Cdouble, lmin::Cdouble, lmax::Cdouble, eltab::Ptr{Int32}, metRidTyp::Int8)::Cint
    end
end

"""
    MMG3D_searchqua(mesh, met, critmin, eltab, metRidTyp)

List bad elements.

Store elements which have worse quality than *critmin* in *eltab*, *eltab* is allocated and could contain *mesh*->ne elements.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `critmin`: minimum quality for elements.
* `eltab`: pointer to the array of invalid elements.
* `metRidTyp`: Type of storage of ridges metrics: 0 for classic storage (before the MMG5\\_defsiz call), 1 for special storage (after this call).
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_searchqua(MMG5_pMesh mesh, MMG5_pSol met, double critmin, MMG5_int *eltab,int8_t metRidTyp);
```
"""
function MMG3D_searchqua(mesh, met, critmin, eltab, metRidTyp)
    @ccall libmmg3d.MMG3D_searchqua(mesh::MMG5_pMesh, met::MMG5_pSol, critmin::Cdouble, eltab::Ptr{Int32}, metRidTyp::Int8)::Cvoid
end

"""
    MMG3D_searchlen(mesh, met, lmin, lmax, eltab, metRidTyp)

List edges that are too short or too long.

Store in *eltab* elements which have edge lengths shorter than *lmin* or longer than *lmax*, *eltab* is allocated and could contain *mesh*->ne elements.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `lmin`: minimum edge length.
* `lmax`: maximum ede length.
* `eltab`: array of invalid elements.
* `metRidTyp`: Type of storage of ridges metrics: 0 for classic storage (before the MMG5\\_defsiz call), 1 for special storage (after this call).
# Returns
1 if success, 0 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_searchlen(MMG5_pMesh mesh, MMG5_pSol met, double lmin, double lmax,MMG5_int *eltab,int8_t metRidTyp);
```
"""
function MMG3D_searchlen(mesh, met, lmin, lmax, eltab, metRidTyp)
    @ccall libmmg3d.MMG3D_searchlen(mesh::MMG5_pMesh, met::MMG5_pSol, lmin::Cdouble, lmax::Cdouble, eltab::Ptr{Int32}, metRidTyp::Int8)::Cint
end

"""
    MMG3D_Get_adjaTet(mesh, kel, listet)

Utils

Return adjacent elements of a tetrahedron.

Find the indices of the 4 adjacent elements of tetrahedron *kel*.

```c++
listet[i] = 0
```

if the

```c++
i^{th}
```

face has no adjacent element (so we are on a boundary face).


# Arguments
* `mesh`: pointer to the mesh structure.
* `kel`: tetrahedron index.
* `listet`: pointer to the array of the 4 tetra adjacent to *kel*. (the index is 0 if there is no adjacent)
# Returns
1.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_adjaTet(MMG5_pMesh mesh,MMG5_int kel, MMG5_int listet[4]);
```
"""
function MMG3D_Get_adjaTet(mesh, kel, listet)
    @ccall libmmg3d.MMG3D_Get_adjaTet(mesh::MMG5_pMesh, kel::Int32, listet::Ptr{Int32})::Cint
end

"""
    MMG3D_hashTetra(mesh, pack)

Create array of adjacency.

```c++
pack=1
```

.

Create array of adjacency. Set pack variable to 0 for a compact mesh and to 1 for a mesh that need to be packed.


# Arguments
* `mesh`: pointer to the mesh structure.
* `pack`: we pack the mesh at function begining if
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_hashTetra(MMG5_pMesh mesh, int pack);
```
"""
function MMG3D_hashTetra(mesh, pack)
    @ccall libmmg3d.MMG3D_hashTetra(mesh::MMG5_pMesh, pack::Cint)::Cint
end

"""
    MMG3D_Set_constantSize(mesh, met)

Compute a constant size map according to the hsiz, hmin and hmax parameters.

This function computes a constant size map according to mesh->info.hsiz, mesh->info.hmin and mesh->info.hmax. It updates these 3 values if not compatible.


# Arguments
* `mesh`: pointer to the mesh structure
* `met`: pointer to the sol structure
# Returns
1 if success
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Set_constantSize(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG3D_Set_constantSize(mesh, met)
    @ccall libmmg3d.MMG3D_Set_constantSize(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG3D_switch_metricStorage(mesh, met)

Swap the m22 and m23 values of the metric.

Switch the m22 and m23 value of the metric to allow to pass from the API storage to the medit storage.


# Arguments
* `mesh`: pointer to the mesh structure
* `met`: pointer to the sol structure
# Returns
1 if success
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_switch_metricStorage(MMG5_pMesh mesh, MMG5_pSol met);
```
"""
function MMG3D_switch_metricStorage(mesh, met)
    @ccall libmmg3d.MMG3D_switch_metricStorage(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMG3D_setfunc(mesh, met)

To associate function pointers without calling [`MMG3D_mmg3dlib`](@ref)

Set function pointers for caltet, lenedg, lenedgCoor defsiz, gradsiz... depending if the metric that was read is anisotropic or isotropic


# Arguments
* `mesh`: pointer to the mesh structure (unused).
* `met`: pointer to the sol structure (unused).
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_setfunc(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMG3D_setfunc(mesh, met)
    @ccall libmmg3d.MMG3D_setfunc(mesh::MMG5_pMesh, met::MMG5_pSol)::Cvoid
end

"""
    MMG3D_Get_numberOfNonBdyTriangles(mesh, nb_tria)

Get the number of non-boundary triangles.

Get the number of non-boundary triangles (for DG methods for example). A triangle is boundary if it is located at the interface of 2 domains with different references or if it belongs to one tetra only. Append these triangles to the list of triangles.

!!! warning

    reallocates the triangle array and appends the internal triangles. This may modify the behaviour of other functions.


# Arguments
* `mesh`: pointer to the mesh structure.
* `nb_tria`: pointer to the number of non-boundary triangles.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_numberOfNonBdyTriangles(MMG5_pMesh mesh, MMG5_int* nb_tria);
```
"""
function MMG3D_Get_numberOfNonBdyTriangles(mesh, nb_tria)
    @ccall libmmg3d.MMG3D_Get_numberOfNonBdyTriangles(mesh::MMG5_pMesh, nb_tria::Ptr{Int32})::Cint
end

"""
    MMG3D_Get_nonBdyTriangle(mesh, v0, v1, v2, ref, idx)

Get vertices and reference of a non-boundary triangle.

Get vertices and reference *ref* of the idx^th non-boundary triangle (for DG methods for example). A tria is boundary if it is located at the interface of 2 domains with different references or if it belongs to one tetra only.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the firts vertex of the triangle
* `v1`: pointer to the second vertex of the triangle.
* `v2`: pointer to the third vertex of the triangle.
* `ref`: pointer to the triangle reference.
* `idx`: index of the non-boundary triangle to get (between 1 and nb\\_tria)
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_nonBdyTriangle(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* ref, MMG5_int idx);
```
"""
function MMG3D_Get_nonBdyTriangle(mesh, v0, v1, v2, ref, idx)
    @ccall libmmg3d.MMG3D_Get_nonBdyTriangle(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, ref::Ptr{Int32}, idx::Int32)::Cint
end

"""
    MMG3D_Get_tetFromTria(mesh, ktri, ktet, iface)

Get a tetrahedron given one of its triangles and the index by which it refers to this triangle (DEPRECATED).

Fill *ktet* by the index of a tetrahedron to which belongs a boundary triangle and *iface* by the index of the triangle in the tetra.

!!! warning

    will be deprecated in release 5.5


# Arguments
* `mesh`: pointer to the mesh structure.
* `ktri`: index of the boundary triangle.
* `ktet`: pointer to an integer that will contains the tetra index.
* `iface`: pointer to the triangle in *ktet*.
# Returns
0 if fail, 1 otherwise
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tetFromTria(MMG5_pMesh mesh, MMG5_int ktri, MMG5_int *ktet, int *iface);
```
"""
function MMG3D_Get_tetFromTria(mesh, ktri, ktet, iface)
    @ccall libmmg3d.MMG3D_Get_tetFromTria(mesh::MMG5_pMesh, ktri::Int32, ktet::Ptr{Int32}, iface::Ptr{Cint})::Cint
end

"""
    MMG3D_Get_tetsFromTria(mesh, ktri, ktet, iface)

Get two tetrahedra given a triangle and face indices.

Fill *ktet* by the indices of the tetrahedra that have a boundary triangle and *iface* by the indices of the faces of the tetras that correspond to the triangle. Fill ktet[1] and iface[1] by 0 if the triangle belongs to 1 tetrahedron only.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ktri`: index of the boundary triangle.
* `ktet`: array of size 2 that will contain the indices of the tetra (filled by the function).
* `iface`: pointer to an array of size 2 that will contains the indices of the faces of the tetras *ktet*[i] that corresponds to the boundary tria *ktri*.
# Returns
0 if fail, 1 otherwise
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Get_tetsFromTria(MMG5_pMesh mesh, MMG5_int ktri, MMG5_int ktet[2], int iface[2]);
```
"""
function MMG3D_Get_tetsFromTria(mesh, ktri, ktet, iface)
    @ccall libmmg3d.MMG3D_Get_tetsFromTria(mesh::MMG5_pMesh, ktri::Int32, ktet::Ptr{Int32}, iface::Ptr{Cint})::Cint
end

"""
    MMG3D_Compute_eigenv(m, lambda, vp)

Compute the real eigenvalues and eigenvectors of a symmetric matrix

Compute the real eigenvalues and eigenvectors of a symmetric matrix m whose upper part is provided (m11, m12, m13, m22, m23, m33 in this order).

lambda[0] is the eigenvalue associated to the eigenvector ( v[0][0], v[0,1], v[0,2] ) in C and to the eigenvector v(1,:) in fortran

lambda[1] is the eigenvalue associated to the eigenvector ( v[1][0], v[1,1], v[1,2] ) in C and to the eigenvector v(2,:) in fortran

lambda[2] is the eigenvalue associated to the eigenvector ( v[2][0], v[2,1], v[2,2] ) in C and to the eigenvector v(3,:) in fortran


# Arguments
* `m`: upper part of a symmetric matrix diagonalizable in |R
* `lambda`: array of the metric eigenvalues
* `vp`: array of the metric eigenvectors
# Returns
the order of the eigenvalues
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Compute_eigenv(double m[6],double lambda[3],double vp[3][3]);
```
"""
function MMG3D_Compute_eigenv(m, lambda, vp)
    @ccall libmmg3d.MMG3D_Compute_eigenv(m::Ptr{Cdouble}, lambda::Ptr{Cdouble}, vp::Ptr{NTuple{3, Cdouble}})::Cint
end

"""
    MMG3D_Clean_isoSurf(mesh)

Clean data (triangles and edges) linked to isosurface.


# Arguments
* `mesh`: pointer to the mesh structure
# Returns
1 if successful, 0 otherwise.
### Prototype
```c
LIBMMG3D_EXPORT int MMG3D_Clean_isoSurf(MMG5_pMesh mesh);
```
"""
function MMG3D_Clean_isoSurf(mesh)
    @ccall libmmg3d.MMG3D_Clean_isoSurf(mesh::MMG5_pMesh)::Cint
end

"""
    MMG3D_Free_solutions(mesh, sol)

Free the solution structure of a given mesh.


# Arguments
* `mesh`: pointer to the mesh structure
* `sol`: pointer to the solution structure
### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_Free_solutions(MMG5_pMesh mesh,MMG5_pSol sol);
```
"""
function MMG3D_Free_solutions(mesh, sol)
    @ccall libmmg3d.MMG3D_Free_solutions(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMG3D_Set_commonFunc()

Set common pointer functions between mmgs and mmg3d to the matching mmg3d functions.

### Prototype
```c
LIBMMG3D_EXPORT void MMG3D_Set_commonFunc(void);
```
"""
function MMG3D_Set_commonFunc()
    @ccall libmmg3d.MMG3D_Set_commonFunc()::Cvoid
end

"""
    MMGS_Param

` MMGS_Param`

Input parameters for mmg library.

Input parameters for mmg library. Options prefixed by *MMGS_IPARAM* asked for integers values ans options prefixed by *MMGS_DPARAM* asked for real values.

| Enumerator                               | Note                                                                            |
| :--------------------------------------- | :------------------------------------------------------------------------------ |
| MMGS\\_IPARAM\\_verbose                  | [-1..10], Level of verbosity                                                    |
| MMGS\\_IPARAM\\_mem                      | [n/-1], Max memory size in MBytes or -1 to keep the default value               |
| MMGS\\_IPARAM\\_debug                    | [1/0], Turn on/off debug mode                                                   |
| MMGS\\_IPARAM\\_angle                    | [1/0], Turn on/off angle detection                                              |
| MMGS\\_IPARAM\\_iso                      | [1/0], Enable level-set discretization                                          |
| MMGS\\_IPARAM\\_isosurf                  | [1/0], Enable level-set discretization on the surface part                      |
| MMGS\\_IPARAM\\_isoref                   | [0/n], Iso-surface boundary material reference                                  |
| MMGS\\_IPARAM\\_keepRef                  | [1/0], Preserve the initial domain references in level-set mode                 |
| MMGS\\_IPARAM\\_optim                    | [1/0], Optimize mesh keeping its initial edge sizes                             |
| MMGS\\_IPARAM\\_noinsert                 | [1/0], Avoid/allow vertex insertion                                             |
| MMGS\\_IPARAM\\_noswap                   | [1/0], Avoid/allow edge or face flipping                                        |
| MMGS\\_IPARAM\\_nomove                   | [1/0], Avoid/allow vertex relocation                                            |
| MMGS\\_IPARAM\\_nreg                     | [0/1], Disable/enable regularization of normals                                 |
| MMGS\\_IPARAM\\_xreg                     | [0/1], Disable/enable regularization by moving vertices                         |
| MMGS\\_IPARAM\\_numberOfLocalParam       | [n], Number of local parameters                                                 |
| MMGS\\_IPARAM\\_numberOfLSBaseReferences | [n], Number of base references for bubble removal                               |
| MMGS\\_IPARAM\\_numberOfMat              | [n], Number of material in level-set mode                                       |
| MMGS\\_IPARAM\\_numsubdomain             | [0/n], Save only subdomain n (0==all subdomains)                                |
| MMGS\\_IPARAM\\_renum                    | [1/0], Turn on/off renumbering with Scotch                                      |
| MMGS\\_IPARAM\\_anisosize                | [1/0], Turn on/off anisotropic metric creation when no metric is provided       |
| MMGS\\_IPARAM\\_nosizreq                 | [0/1], Allow/avoid overwritings of sizes at required vertices (advanced usage)  |
| MMGS\\_DPARAM\\_angleDetection           | [val], Threshold for angle detection                                            |
| MMGS\\_DPARAM\\_hmin                     | [val], Minimal edge length                                                      |
| MMGS\\_DPARAM\\_hmax                     | [val], Maximal edge length                                                      |
| MMGS\\_DPARAM\\_hsiz                     | [val], Constant edge length                                                     |
| MMGS\\_DPARAM\\_hausd                    | [val], Global Hausdorff distance (on all the boundary surfaces of the mesh)     |
| MMGS\\_DPARAM\\_hgrad                    | [val], Gradation                                                                |
| MMGS\\_DPARAM\\_hgradreq                 | [val], Gradation on required entites (advanced usage)                           |
| MMGS\\_DPARAM\\_ls                       | [val], Function value where the level set is to be discretized                  |
| MMGS\\_DPARAM\\_xreg                     | [val], Relaxation parameter for coordinate regularization (0<val<1)             |
| MMGS\\_DPARAM\\_rmc                      | [-1/val], Remove small disconnected components in level-set mode                |
| MMGS\\_PARAM\\_size                      | [n], Number of parameters                                                       |
"""
const MMGS_Param = UInt32
const MMGS_IPARAM_verbose = 0 % UInt32
const MMGS_IPARAM_mem = 1 % UInt32
const MMGS_IPARAM_debug = 2 % UInt32
const MMGS_IPARAM_angle = 3 % UInt32
const MMGS_IPARAM_iso = 4 % UInt32
const MMGS_IPARAM_isosurf = 5 % UInt32
const MMGS_IPARAM_isoref = 6 % UInt32
const MMGS_IPARAM_keepRef = 7 % UInt32
const MMGS_IPARAM_optim = 8 % UInt32
const MMGS_IPARAM_noinsert = 9 % UInt32
const MMGS_IPARAM_noswap = 10 % UInt32
const MMGS_IPARAM_nomove = 11 % UInt32
const MMGS_IPARAM_nreg = 12 % UInt32
const MMGS_IPARAM_xreg = 13 % UInt32
const MMGS_IPARAM_numberOfLocalParam = 14 % UInt32
const MMGS_IPARAM_numberOfLSBaseReferences = 15 % UInt32
const MMGS_IPARAM_numberOfMat = 16 % UInt32
const MMGS_IPARAM_numsubdomain = 17 % UInt32
const MMGS_IPARAM_renum = 18 % UInt32
const MMGS_IPARAM_anisosize = 19 % UInt32
const MMGS_IPARAM_nosizreq = 20 % UInt32
const MMGS_DPARAM_angleDetection = 21 % UInt32
const MMGS_DPARAM_hmin = 22 % UInt32
const MMGS_DPARAM_hmax = 23 % UInt32
const MMGS_DPARAM_hsiz = 24 % UInt32
const MMGS_DPARAM_hausd = 25 % UInt32
const MMGS_DPARAM_hgrad = 26 % UInt32
const MMGS_DPARAM_hgradreq = 27 % UInt32
const MMGS_DPARAM_ls = 28 % UInt32
const MMGS_DPARAM_xreg = 29 % UInt32
const MMGS_DPARAM_rmc = 30 % UInt32
const MMGS_PARAM_size = 31 % UInt32

"""
    MMGS_Init_fileNames(mesh, sol)

Initialize file names to their default values.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
### Prototype
```c
LIBMMGS_EXPORT void MMGS_Init_fileNames(MMG5_pMesh mesh, MMG5_pSol sol);
```
"""
function MMGS_Init_fileNames(mesh, sol)
    @ccall libmmgs.MMGS_Init_fileNames(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMGS_Init_parameters(mesh)

Initialize the input parameters.

Initialization of the input parameters (stored in the Info structure).


# Arguments
* `mesh`: pointer to the mesh structure.
### Prototype
```c
LIBMMGS_EXPORT void MMGS_Init_parameters(MMG5_pMesh mesh);
```
"""
function MMGS_Init_parameters(mesh)
    @ccall libmmgs.MMGS_Init_parameters(mesh::MMG5_pMesh)::Cvoid
end

"""
    MMGS_Set_inputMeshName(mesh, meshin)

Set the name of the input mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshin`: input mesh name.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_inputMeshName(MMG5_pMesh mesh, const char* meshin);
```
"""
function MMGS_Set_inputMeshName(mesh, meshin)
    @ccall libmmgs.MMGS_Set_inputMeshName(mesh::MMG5_pMesh, meshin::Cstring)::Cint
end

"""
    MMGS_Set_outputMeshName(mesh, meshout)

Set the name of the output mesh file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `meshout`: name of the output mesh file.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_outputMeshName(MMG5_pMesh mesh, const char* meshout);
```
"""
function MMGS_Set_outputMeshName(mesh, meshout)
    @ccall libmmgs.MMGS_Set_outputMeshName(mesh::MMG5_pMesh, meshout::Cstring)::Cint
end

"""
    MMGS_Set_inputSolName(mesh, sol, solin)

Set the name of the input solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solin`: name of the input solution file.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_inputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solin);
```
"""
function MMGS_Set_inputSolName(mesh, sol, solin)
    @ccall libmmgs.MMGS_Set_inputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solin::Cstring)::Cint
end

"""
    MMGS_Set_outputSolName(mesh, sol, solout)

Set the name of the output solution file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `solout`: name of the output solution file.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_outputSolName(MMG5_pMesh mesh,MMG5_pSol sol, const char* solout);
```
"""
function MMGS_Set_outputSolName(mesh, sol, solout)
    @ccall libmmgs.MMGS_Set_outputSolName(mesh::MMG5_pMesh, sol::MMG5_pSol, solout::Cstring)::Cint
end

"""
    MMGS_Set_inputParamName(mesh, fparamin)

Set the name of the input parameter file.


# Arguments
* `mesh`: pointer to the mesh structure.
* `fparamin`: name of the input parameter file.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_inputParamName(MMG5_pMesh mesh, const char* fparamin);
```
"""
function MMGS_Set_inputParamName(mesh, fparamin)
    @ccall libmmgs.MMGS_Set_inputParamName(mesh::MMG5_pMesh, fparamin::Cstring)::Cint
end

"""
    MMGS_Set_solSize(mesh, sol, typEntity, np, typSol)

Initialize an array of solution fields: set dimension, types and number of fields.

To use to initialize an array of solution fields (not used by Mmg itself).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: types of solution entities (vertices, triangles, ... see MMG5_entities for possible values).
* `np`: number of solutions.
* `typSol`: type of solution (scalar, vectorial, ..., see MMG5_type for possible values)
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int typEntity, MMG5_int np, int typSol);
```
"""
function MMGS_Set_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmgs.MMGS_Set_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Cint, np::Int32, typSol::Cint)::Cint
end

"""
    MMGS_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Initialize an array of solution fields defined at vertices: set dimension, types and number of fields.

To use to initialize an array of solution fields (not used by Mmg itself).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an allocatable sol structure.
* `nsols`: number of solutions per entity
* `nentities`: number of entities
* `typSol`: Array of size nsol listing the type of the solutions (scalar, vectorial, ..., see MMG5_type for possible values)
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol *sol,int nsols, MMG5_int nentities, int *typSol);
```
"""
function MMGS_Set_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmgs.MMGS_Set_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Cint, nentities::Int32, typSol::Ptr{Cint})::Cint
end

"""
    MMGS_Set_meshSize(mesh, np, nt, na)

Set the number of vertices, triangles and edges of the mesh and allocate the associated tables.

If called again, this function resets the whole mesh to reallocate it at the new size


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: number of vertices.
* `nt`: number of triangles.
* `na`: number of edges.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_meshSize(MMG5_pMesh mesh, MMG5_int np, MMG5_int nt, MMG5_int na);
```
"""
function MMGS_Set_meshSize(mesh, np, nt, na)
    @ccall libmmgs.MMGS_Set_meshSize(mesh::MMG5_pMesh, np::Int32, nt::Int32, na::Int32)::Cint
end

"""
    MMGS_Set_vertex(mesh, c0, c1, c2, ref, pos)

Set the coordinates of a single vertex.

Set vertex coordinates *c0*, *c1*,*c2* and reference *ref* at position *pos* in the mesh structure (*pos* from 1 to the number of vertices included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: coordinate of the vertex along the first dimension.
* `c1`: coordinate of the vertex along the second dimension.
* `c2`: coordinate of the vertex along the third dimension.
* `ref`: vertex reference.
* `pos`: position of the vertex in the mesh.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_vertex(MMG5_pMesh mesh, double c0, double c1, double c2, MMG5_int ref, MMG5_int pos);
```
"""
function MMGS_Set_vertex(mesh, c0, c1, c2, ref, pos)
    @ccall libmmgs.MMGS_Set_vertex(mesh::MMG5_pMesh, c0::Cdouble, c1::Cdouble, c2::Cdouble, ref::Int32, pos::Int32)::Cint
end

"""
    MMGS_Set_vertices(mesh, vertices, refs)

Set the coordinates and references of all vertices in a mesh

```c++
[x_1, y_1, z_1, x_2, \\ldots, z_N]
```

where

```c++
N
```

is the number of vertices.

```c++
i
```

is stored in refs[

```c++
i-1
```

].


# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: array of vertex coordinates in the order
* `refs`: array of references. The reference of vertex
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_vertices(MMG5_pMesh mesh, double *vertices,MMG5_int *refs);
```
"""
function MMGS_Set_vertices(mesh, vertices, refs)
    @ccall libmmgs.MMGS_Set_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32})::Cint
end

"""
    MMGS_Set_triangle(mesh, v0, v1, v2, ref, pos)

Set the coordinates and reference of a single triangle.

This function sets a triangle with vertices *v0*, *v1*, *v2* and reference *ref* at position *pos* in the mesh structure (*pos* from 1 to the number of triangles included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first vertex of triangle.
* `v1`: second vertex of triangle.
* `v2`: third vertex of triangle.
* `ref`: triangle reference.
* `pos`: triangle position in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_triangle(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int v2, MMG5_int ref,MMG5_int pos);
```
"""
function MMGS_Set_triangle(mesh, v0, v1, v2, ref, pos)
    @ccall libmmgs.MMGS_Set_triangle(mesh::MMG5_pMesh, v0::Int32, v1::Int32, v2::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMGS_Set_triangles(mesh, tria, refs)

Set the vertices and references of all triangles in the mesh.

```c++
i^{th}
```

triangles are stored in tria[(i-1)*3]@3.

```c++
i^{th}
```

triangle.


# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to an array of vertex numbers Vertices of the
* `refs`: pointer to an array of triangle references. refs[i-1] is the reference of the
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_triangles(MMG5_pMesh mesh, MMG5_int *tria, MMG5_int *refs);
```
"""
function MMGS_Set_triangles(mesh, tria, refs)
    @ccall libmmgs.MMGS_Set_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMGS_Set_edge(mesh, v0, v1, ref, pos)

Set the vertices and reference of one edge in the mesh.

Assigns vertices *v0*, *v1* and reference *ref* to the edge at position *pos* in the mesh structure (*pos* from 1 to the number of edges included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: first extremity of the edge.
* `v1`: second extremity of the edge.
* `ref`: edge reference.
* `pos`: edge position in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_edge(MMG5_pMesh mesh, MMG5_int v0, MMG5_int v1, MMG5_int ref,MMG5_int pos);
```
"""
function MMGS_Set_edge(mesh, v0, v1, ref, pos)
    @ccall libmmgs.MMGS_Set_edge(mesh::MMG5_pMesh, v0::Int32, v1::Int32, ref::Int32, pos::Int32)::Cint
end

"""
    MMGS_Set_corner(mesh, k)

Assign the "corner" attribute to a vertex.

This function sets the corner attribute at vertex *pos* (*pos* from 1 to the number of vertices included).


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex number.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Set_corner(mesh, k)
    @ccall libmmgs.MMGS_Set_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Unset_corner(mesh, k)

Remove the "corner" attribute from a vertex.

This function removes the corner attribute from vertex *pos* (from 1 to the number of vertices included).



# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex number.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Unset_corner(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Unset_corner(mesh, k)
    @ccall libmmgs.MMGS_Unset_corner(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Set_requiredVertex(mesh, k)

Assign the "required" attribute to a vertex.

This function sets the required attribute at vertex *k*. Vertices with this attribute will not be modified by the remesher.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex number.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Set_requiredVertex(mesh, k)
    @ccall libmmgs.MMGS_Set_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Unset_requiredVertex(mesh, k)

Remove the "required" attribute from a vertex.

This function removes the required attribute from vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex number.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Unset_requiredVertex(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Unset_requiredVertex(mesh, k)
    @ccall libmmgs.MMGS_Unset_requiredVertex(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Set_requiredTriangle(mesh, k)

Assign the "required" attribute to a triangle.

This function sets the required attribute at triangle *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Set_requiredTriangle(mesh, k)
    @ccall libmmgs.MMGS_Set_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Unset_requiredTriangle(mesh, k)

Remove the "required" attribute from a vertex.

This function removes the required attribute from triangle *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Unset_requiredTriangle(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Unset_requiredTriangle(mesh, k)
    @ccall libmmgs.MMGS_Unset_requiredTriangle(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Set_ridge(mesh, k)

Assign the "ridge" attribute to an edge.

This function gives the ridge attribute to edge *k*. This influences how this edge is treated by the remesher.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_ridge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Set_ridge(mesh, k)
    @ccall libmmgs.MMGS_Set_ridge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Unset_ridge(mesh, k)

Remove the "ridge" attribute from an edge.

This function removes the ridge attribute from edge *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Unset_ridge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Unset_ridge(mesh, k)
    @ccall libmmgs.MMGS_Unset_ridge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Set_requiredEdge(mesh, k)

Assign the "required" attribute to an edge.

This function makes edge *k* a required edge. Required edges will not be modified by the remesher.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Set_requiredEdge(mesh, k)
    @ccall libmmgs.MMGS_Set_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Unset_requiredEdge(mesh, k)

Remove the "required" attribute from an edge.

This function removes the "required" attribute from edge *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Unset_requiredEdge(MMG5_pMesh mesh, MMG5_int k);
```
"""
function MMGS_Unset_requiredEdge(mesh, k)
    @ccall libmmgs.MMGS_Unset_requiredEdge(mesh::MMG5_pMesh, k::Int32)::Cint
end

"""
    MMGS_Set_edges(mesh, edges, refs)

Set the vertices and references of all edges in a mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to an array of edges. The vertices of edge i should be given in edges[(i-1)*2] and edges[(i-1)*2+1].
* `refs`: pointer to an array of references. refs[i-1] is the reference of edge i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_edges(MMG5_pMesh mesh, MMG5_int *edges, MMG5_int* refs);
```
"""
function MMGS_Set_edges(mesh, edges, refs)
    @ccall libmmgs.MMGS_Set_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32})::Cint
end

"""
    MMGS_Get_edges(mesh, edges, refs, areRidges, areRequired)

Get vertices, references and attributes of all edges in the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `edges`: pointer to an array of edges. The vertices of edge i are stored in edges[(i-1)*2] and edges[(i-1)*2+1].
* `refs`: edge references. refs[i-1] is the reference of edge *i*.
* `areRidges`: 1 if the edge is a ridge, 0 otherwise.
* `areRequired`: 1 if the edge is required, 0 otherwise.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_edges(MMG5_pMesh mesh,MMG5_int *edges,MMG5_int* refs, int *areRidges,int *areRequired);
```
"""
function MMGS_Get_edges(mesh, edges, refs, areRidges, areRequired)
    @ccall libmmgs.MMGS_Get_edges(mesh::MMG5_pMesh, edges::Ptr{Int32}, refs::Ptr{Int32}, areRidges::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMGS_Set_normalAtVertex(mesh, k, n0, n1, n2)

Set the normal orientation at a single vertex.

Set normal (n0,n1,n2) at vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex index
* `n0`: x componant of the normal at vertex *k*.
* `n1`: y componant of the normal at vertex *k*.
* `n2`: z componant of the normal at vertex *k*.
# Returns
1 on success.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_normalAtVertex(MMG5_pMesh mesh, MMG5_int k, double n0, double n1, double n2);
```
"""
function MMGS_Set_normalAtVertex(mesh, k, n0, n1, n2)
    @ccall libmmgs.MMGS_Set_normalAtVertex(mesh::MMG5_pMesh, k::Int32, n0::Cdouble, n1::Cdouble, n2::Cdouble)::Cint
end

"""
    MMGS_Get_triangleQuality(mesh, met, k)

Get the quality measure of a triangle.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure.
* `k`: index of the triangle for which we want to get the quality.
# Returns
the computed quality or 0 on failure.
### Prototype
```c
double MMGS_Get_triangleQuality(MMG5_pMesh mesh, MMG5_pSol met, MMG5_int k);
```
"""
function MMGS_Get_triangleQuality(mesh, met, k)
    @ccall libmmgs.MMGS_Get_triangleQuality(mesh::MMG5_pMesh, met::MMG5_pSol, k::Int32)::Cdouble
end

"""
    MMGS_Set_scalarSol(met, s, pos)

Set a single element of a scalar solution structure.

This function sets the scalar value *s* at position *pos* in the solution structure (*pos* from 1 to the number of vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `s`: solution scalar value.
* `pos`: position of the solution in the mesh.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_scalarSol(MMG5_pSol met, double s, MMG5_int pos);
```
"""
function MMGS_Set_scalarSol(met, s, pos)
    @ccall libmmgs.MMGS_Set_scalarSol(met::MMG5_pSol, s::Cdouble, pos::Int32)::Cint
end

"""
    MMGS_Set_scalarSols(met, s)

Set the values of all elements of a scalar solution structure.


# Arguments
* `met`: pointer to the sol structure.
* `s`: array of scalar solutions values. s[i-1] is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_scalarSols(MMG5_pSol met, double *s);
```
"""
function MMGS_Set_scalarSols(met, s)
    @ccall libmmgs.MMGS_Set_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMGS_Set_vectorSol(met, vx, vy, vz, pos)

Set a single element of a vector solution structure.

This function sets the vectorial value

```c++
(v_x,v_y,v_z)
```

at position *pos* in the solution structure (*pos* from 1 to the number of vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
* `pos`: position of the solution in the mesh (begin to 1).
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_vectorSol(MMG5_pSol met, double vx,double vy, double vz, MMG5_int pos);
```
"""
function MMGS_Set_vectorSol(met, vx, vy, vz, pos)
    @ccall libmmgs.MMGS_Set_vectorSol(met::MMG5_pSol, vx::Cdouble, vy::Cdouble, vz::Cdouble, pos::Int32)::Cint
end

"""
    MMGS_Set_vectorSols(met, sols)

Set all elements of a vector solution structure.

This function sets a vector-valued solution at each element of solution structure.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of vectorial solutions sols[3*(i-1)]@3 is the solution at vertex i
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_vectorSols(MMG5_pSol met, double *sols);
```
"""
function MMGS_Set_vectorSols(met, sols)
    @ccall libmmgs.MMGS_Set_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMGS_Set_tensorSol(met, m11, m12, m13, m22, m23, m33, pos)

Set a single element of a tensor solution structure.

This function sets a tensor value at position *pos* in solution structure (*pos* from 1 to the number of vertices included).


# Arguments
* `met`: pointer to the sol structure.
* `m11`: value of the tensorial solution at position (1,1) in the tensor.
* `m12`: value of the tensorial solution at position (1,2) in the tensor.
* `m13`: value of the tensorial solution at position (1,3) in the tensor.
* `m22`: value of the tensorial solution at position (2,2) in the tensor.
* `m23`: value of the tensorial solution at position (2,3) in the tensor.
* `m33`: value of the tensorial solution at position (3,3) in the tensor.
* `pos`: position of the solution in the mesh (begin to 1).
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_tensorSol(MMG5_pSol met, double m11,double m12, double m13, double m22,double m23, double m33, MMG5_int pos);
```
"""
function MMGS_Set_tensorSol(met, m11, m12, m13, m22, m23, m33, pos)
    @ccall libmmgs.MMGS_Set_tensorSol(met::MMG5_pSol, m11::Cdouble, m12::Cdouble, m13::Cdouble, m22::Cdouble, m23::Cdouble, m33::Cdouble, pos::Int32)::Cint
end

"""
    MMGS_Set_tensorSols(met, sols)

Set all elements of a tensor solution structure.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of tensorial solutions. sols[6*(i-1)]@6 is the solution at vertex i
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMGS_Set_tensorSols(met, sols)
    @ccall libmmgs.MMGS_Set_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMGS_Set_ithSol_inSolsAtVertices(sol, i, s, pos)

Set a single element of one out of multiple solution fields that are defined on vertices.

Set values of the solution at field *i* of the solution array and at position

\\post (*pos* from 1 to the number of vertices included and *i* from 1 to the number of solutions). The type of solution is determined from *sol*.


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: solution(s) at mesh vertex *pos*.
* `pos`: index of the vertex on which we set the solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_ithSol_inSolsAtVertices(MMG5_pSol sol, int i, double* s, MMG5_int pos);
```
"""
function MMGS_Set_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmgs.MMGS_Set_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMGS_Set_ithSols_inSolsAtVertices(sol, i, s)

Set all elements of one out of multiple solution fields that are defined on vertices.

Set values of the solution at field *i* of the solution array (*i* from 1 to the number of solutions). The type of solution is determined from *sol*.


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to set.
* `s`: array of solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_ithSols_inSolsAtVertices(MMG5_pSol sol,int i, double* s);
```
"""
function MMGS_Set_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmgs.MMGS_Set_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMGS_Chk_meshData(mesh, met)

Check if the numbers of given entities match with mesh and solution size and check mesh data.

This function checks if the numbers of given entities match with the mesh and solution sizes and checks the mesh data. Use of this function is not mandatory.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the solution structure.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Chk_meshData(MMG5_pMesh mesh, MMG5_pSol met);
```
"""
function MMGS_Chk_meshData(mesh, met)
    @ccall libmmgs.MMGS_Chk_meshData(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMGS_Set_iparameter(mesh, sol, iparam, val)

functions to set parameters

set an integer parameter of the remesher

This function sets integer parameter *iparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure (unused).
* `iparam`: integer parameter to set (see MMGS_Param for a list of parameters that can be set).
* `val`: value for the parameter.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_iparameter(MMG5_pMesh mesh,MMG5_pSol sol, int iparam, MMG5_int val);
```
"""
function MMGS_Set_iparameter(mesh, sol, iparam, val)
    @ccall libmmgs.MMGS_Set_iparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, iparam::Cint, val::Int32)::Cint
end

"""
    MMGS_Set_dparameter(mesh, sol, dparam, val)

set a real-valued parameter of the remesher

This function sets the double parameter *dparam* to value *val*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure (unused).
* `dparam`: double parameter to set (see MMGS_Param for a list of parameters that can be set).
* `val`: value of the parameter.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_dparameter(MMG5_pMesh mesh,MMG5_pSol sol, int dparam, double val);
```
"""
function MMGS_Set_dparameter(mesh, sol, dparam, val)
    @ccall libmmgs.MMGS_Set_dparameter(mesh::MMG5_pMesh, sol::MMG5_pSol, dparam::Cint, val::Cdouble)::Cint
end

"""
    MMGS_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)

set a local parameter

Set local parameters: set the hausdorff distance at *hausd*, the minmal edge length at *hmin* and the maximal edge length at *hmax* for all elements of type *typ* and reference *ref*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typ`: type of entity (triangle, edge,...).
* `ref`: reference of the entity.
* `hmin`: minimal edge length.
* `hmax`: maximal edge length.
* `Hausdorff`: distance.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_localParameter(MMG5_pMesh mesh, MMG5_pSol sol, int typ, MMG5_int ref, double hmin, double hmax, double hausd);
```
"""
function MMGS_Set_localParameter(mesh, sol, typ, ref, hmin, hmax, hausd)
    @ccall libmmgs.MMGS_Set_localParameter(mesh::MMG5_pMesh, sol::MMG5_pSol, typ::Cint, ref::Int32, hmin::Cdouble, hmax::Cdouble, hausd::Cdouble)::Cint
end

"""
    MMGS_Set_multiMat(mesh, sol, ref, split, rmin, rplus)

Set the reference mapping for the elements of reference *ref* in level-set discretization mode.

With this function you can determine which references will be given to the triangles on both sides of the level set, after discretization. Negative and positive here refer to areas where the function is smaller or larger, respectively, than the isovalue of the level set.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `ref`: input triangle reference.
* `split`: [`MMG5_MMAT_NoSplit`](@ref) if the entity must not be split, [`MMG5_MMAT_Split`](@ref) otherwise
* `rmin`: reference for the negative side after LS discretization
* `rplus`: reference for the positive side after LS discretization
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_multiMat(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int ref, int split,MMG5_int rmin, MMG5_int rplus);
```
"""
function MMGS_Set_multiMat(mesh, sol, ref, split, rmin, rplus)
    @ccall libmmgs.MMGS_Set_multiMat(mesh::MMG5_pMesh, sol::MMG5_pSol, ref::Int32, split::Cint, rmin::Int32, rplus::Int32)::Cint
end

"""
    MMGS_Set_lsBaseReference(mesh, sol, br)

Set a new level-set base reference.

Set a new level-set base reference of ref *br* in level-set discretization mode. Base references are boundary conditions to which an implicit domain can be attached. All implicit volumes that are not attached to listed base references are deleted as spurious volumes by the *rmc* option.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `br`: new level-set base reference.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_lsBaseReference(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_int br);
```
"""
function MMGS_Set_lsBaseReference(mesh, sol, br)
    @ccall libmmgs.MMGS_Set_lsBaseReference(mesh::MMG5_pMesh, sol::MMG5_pSol, br::Int32)::Cint
end

"""
    MMGS_Get_meshSize(mesh, np, nt, na)

recover data

Get the number of vertices, triangles, and edges of the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `np`: pointer to the number of vertices.
* `nt`: pointer to the number of triangles.
* `na`: pointer to the number of edges.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_meshSize(MMG5_pMesh mesh, MMG5_int* np, MMG5_int* nt, MMG5_int* na);
```
"""
function MMGS_Get_meshSize(mesh, np, nt, na)
    @ccall libmmgs.MMGS_Get_meshSize(mesh::MMG5_pMesh, np::Ptr{Int32}, nt::Ptr{Int32}, na::Ptr{Int32})::Cint
end

"""
    MMGS_Get_solSize(mesh, sol, typEntity, np, typSol)

Get the number of elements, dimension, and type of a solution.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol structure.
* `typEntity`: pointer to the type of entities to which solutions are applied. (see MMG5_entities for possible values)
* `np`: pointer to the number of elements in the solution.
* `typSol`: pointer to the type of the solution (MMG5_Scalar, MMG5_Vector, MMG5_Tensor, MMG5_Notype)
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_solSize(MMG5_pMesh mesh, MMG5_pSol sol, int* typEntity, MMG5_int* np, int* typSol);
```
"""
function MMGS_Get_solSize(mesh, sol, typEntity, np, typSol)
    @ccall libmmgs.MMGS_Get_solSize(mesh::MMG5_pMesh, sol::MMG5_pSol, typEntity::Ptr{Cint}, np::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMGS_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)

Get the number of elements, type, and dimensions of several solutions defined on vertices.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of sol structures.
* `nsols`: number of solutions per entity
* `nentities`: pointer to the number of entities.
* `typSol`: array of size MMG5\\_NSOL\\_MAX to store type of each solution (scalar, vectorial, ..., see MMG5_type for possible values).
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_solsAtVerticesSize(MMG5_pMesh mesh, MMG5_pSol* sol,int *nsols, MMG5_int* nentities,int* typSol);
```
"""
function MMGS_Get_solsAtVerticesSize(mesh, sol, nsols, nentities, typSol)
    @ccall libmmgs.MMGS_Get_solsAtVerticesSize(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, nsols::Ptr{Cint}, nentities::Ptr{Int32}, typSol::Ptr{Cint})::Cint
end

"""
    MMGS_Get_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired)

Get the coordinates *c0*, *c1*,*c2* and reference *ref* of the next vertex of *mesh*.

This function retrieves the coordinates *c0*, *c1*,*c2*, reference *ref*, and attributes of the next vertex of a mesh. It is meant to be used in a loop over all vertices. When this function has been called as many times as there are vertices, the internal loop counter will be reset. To obtain data for a specific vertex, the MMGS_GetByIdx_vertex function can be used instead.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `c2`: pointer to the coordinate of the vertex along the third dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if the vertex is corner.
* `isRequired`: pointer to the flag saying if the vertex is required.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_vertex(MMG5_pMesh mesh, double* c0, double* c1, double* c2, MMG5_int* ref, int* isCorner, int* isRequired);
```
"""
function MMGS_Get_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired)
    @ccall libmmgs.MMGS_Get_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, c2::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMGS_GetByIdx_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired, idx)

Get the coordinates and reference of a specific vertex in the mesh.

This function retrieves the coordinates *c0*, *c1*, *c2* and reference *ref* of vertex *idx* of mesh, as well as its "corner" and "required" attributes.


# Arguments
* `mesh`: pointer to the mesh structure.
* `c0`: pointer to the coordinate of the vertex along the first dimension.
* `c1`: pointer to the coordinate of the vertex along the second dimension.
* `c2`: pointer to the coordinate of the vertex along the third dimension.
* `ref`: pointer to the vertex reference.
* `isCorner`: pointer to the flag saying if the vertex is corner.
* `isRequired`: pointer to the flag saying if the vertex is required.
* `idx`: index of vertex to get.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_GetByIdx_vertex(MMG5_pMesh mesh, double* c0, double* c1, double* c2, MMG5_int* ref, int* isCorner, int* isRequired,MMG5_int idx);
```
"""
function MMGS_GetByIdx_vertex(mesh, c0, c1, c2, ref, isCorner, isRequired, idx)
    @ccall libmmgs.MMGS_GetByIdx_vertex(mesh::MMG5_pMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, c2::Ptr{Cdouble}, ref::Ptr{Int32}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint}, idx::Int32)::Cint
end

"""
    MMGS_Get_vertices(mesh, vertices, refs, areCorners, areRequired)

Get the coordinates, references and attributes of all vertices in the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `vertices`: pointer to the array of coordinates. The coordinates of vertex *i* are stored in vertices[(i-1)*3]@3.
* `refs`: pointer to the array of vertex references. The ref of vertex *i* is stored in refs[i-1].
* `areCorners`: pointer to the array of flags saying if vertices are corners. areCorners[i-1]=1 if vertex *i* is corner.
* `areRequired`: pointer to the table of flags saying if vertices are required. areRequired[i-1]=1 if vertex *i* is required.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_vertices(MMG5_pMesh mesh, double* vertices, MMG5_int* refs, int* areCorners, int* areRequired);
```
"""
function MMGS_Get_vertices(mesh, vertices, refs, areCorners, areRequired)
    @ccall libmmgs.MMGS_Get_vertices(mesh::MMG5_pMesh, vertices::Ptr{Cdouble}, refs::Ptr{Int32}, areCorners::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    MMGS_Get_triangle(mesh, v0, v1, v2, ref, isRequired)

Get the vertices, reference, and required attribute of the next triangle in the mesh.

This function retrieves the vertices *v0*, *v1*, *v2*, reference *ref*, and required attribute *isRequired* of the next triangle of *mesh*. It is meant to be called in a loop over all triangles. When it has been called as many times as there are triangles, the internal loop counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `v0`: pointer to the first vertex of the triangle.
* `v1`: pointer to the second vertex of the triangle.
* `v2`: pointer to the third vertex of the triangle.
* `ref`: pointer to the triangle reference.
* `isRequired`: pointer to the flag saying if the triangle is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_triangle(MMG5_pMesh mesh, MMG5_int* v0, MMG5_int* v1, MMG5_int* v2, MMG5_int* ref, int* isRequired);
```
"""
function MMGS_Get_triangle(mesh, v0, v1, v2, ref, isRequired)
    @ccall libmmgs.MMGS_Get_triangle(mesh::MMG5_pMesh, v0::Ptr{Int32}, v1::Ptr{Int32}, v2::Ptr{Int32}, ref::Ptr{Int32}, isRequired::Ptr{Cint})::Cint
end

"""
    MMGS_Get_triangles(mesh, tria, refs, areRequired)

Get the vertices, references, and required attributes of all triangles in the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `tria`: pointer to an array of vertices Vertices of triangle *i* are stored in tria[(i-1)*3]@3.
* `refs`: pointer to the array of triangles references. refs[i-1] is the ref of triangle *i*.
* `areRequired`: pointer to an array of flags saying if triangles are required. areRequired[i-1]=1 if triangle *i* is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_triangles(MMG5_pMesh mesh, MMG5_int* tria, MMG5_int* refs, int* areRequired);
```
"""
function MMGS_Get_triangles(mesh, tria, refs, areRequired)
    @ccall libmmgs.MMGS_Get_triangles(mesh::MMG5_pMesh, tria::Ptr{Int32}, refs::Ptr{Int32}, areRequired::Ptr{Cint})::Cint
end

"""
    MMGS_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)

Get the vertices, reference, and attributes of the next edge in the mesh.

This function retrieves the extremities *e0*, *e1*, reference *ref*, and attributes of the next edge of *mesh*. It is meant to be called in a loop over all edges. When it has been called as many times as there are edges in the mesh, the internal edge counter will be reset.


# Arguments
* `mesh`: pointer to the mesh structure.
* `e0`: pointer to the index of the first vertex of the edge.
* `e1`: pointer to the index of the second vertex of the edge.
* `ref`: pointer to the edge reference.
* `isRidge`: pointer to the flag saying if the edge is ridge.
* `isRequired`: pointer to the flag saying if the edge is required.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_edge(MMG5_pMesh mesh, MMG5_int* e0, MMG5_int* e1, MMG5_int* ref, int* isRidge, int* isRequired);
```
"""
function MMGS_Get_edge(mesh, e0, e1, ref, isRidge, isRequired)
    @ccall libmmgs.MMGS_Get_edge(mesh::MMG5_pMesh, e0::Ptr{Int32}, e1::Ptr{Int32}, ref::Ptr{Int32}, isRidge::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    MMGS_Get_normalAtVertex(mesh, k, n0, n1, n2)

Get the normal orientation at an edge.

This function retrieves the normal (n0,n1,n2) at vertex *k*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `k`: vertex number
* `n0`: x componant of the normal at vertex *k*.
* `n1`: y componant of the normal at vertex *k*.
* `n2`: z componant of the normal at vertex *k*.
# Returns
1 on success.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_normalAtVertex(MMG5_pMesh mesh, MMG5_int k, double *n0, double *n1, double *n2);
```
"""
function MMGS_Get_normalAtVertex(mesh, k, n0, n1, n2)
    @ccall libmmgs.MMGS_Get_normalAtVertex(mesh::MMG5_pMesh, k::Int32, n0::Ptr{Cdouble}, n1::Ptr{Cdouble}, n2::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_scalarSol(met, s)

Get the next element of a scalar solution structure.

This function retrieves the next element *s* of the solution field *met*. It is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `s`: pointer to the scalar solution value.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_scalarSol(MMG5_pSol met, double* s);
```
"""
function MMGS_Get_scalarSol(met, s)
    @ccall libmmgs.MMGS_Get_scalarSol(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_scalarSols(met, s)

Get all elements of a scalar solution structure.


# Arguments
* `met`: pointer to the solution structure.
* `s`: array of scalar solutions at mesh vertices. s[i-1] is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_scalarSols(MMG5_pSol met, double* s);
```
"""
function MMGS_Get_scalarSols(met, s)
    @ccall libmmgs.MMGS_Get_scalarSols(met::MMG5_pSol, s::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_vectorSol(met, vx, vy, vz)

Get the next element of a vector solution structure.

This function retrieves the next vector-valued element

```c++
(v_x,v_y,vz)
```

of a solution field. It is meant to be called in a loop over all elements. When it has been called as many times as there are elements in the solution, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_vectorSol(MMG5_pSol met, double* vx, double* vy, double* vz);
```
"""
function MMGS_Get_vectorSol(met, vx, vy, vz)
    @ccall libmmgs.MMGS_Get_vectorSol(met::MMG5_pSol, vx::Ptr{Cdouble}, vy::Ptr{Cdouble}, vz::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_vectorSols(met, sols)

Get all elements of a vector solution structure.

This function retrieves all elements of a vector-valued solution field.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of solutions at mesh vertices. sols[3*(i-1)]@3 is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_vectorSols(MMG5_pSol met, double* sols);
```
"""
function MMGS_Get_vectorSols(met, sols)
    @ccall libmmgs.MMGS_Get_vectorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_tensorSol(met, m11, m12, m13, m22, m23, m33)

Get the next element of a tensor solution structure.

This function retrieves the next element

```c++
(m_{11},m_{12},m_{13},m_{22},m_{23},m_{33})
```

of a tensor-valued solution field. It is meant to be called in a loop over all vertices. When it has been called as many times as there are elements in the solution, the internal loop counter will be reset.


# Arguments
* `met`: pointer to the sol structure.
* `m11`: pointer to the position (1,1) in the solution tensor.
* `m12`: pointer to the position (1,2) in the solution tensor.
* `m13`: pointer to the position (1,3) in the solution tensor.
* `m22`: pointer to the position (2,2) in the solution tensor.
* `m23`: pointer to the position (2,3) in the solution tensor.
* `m33`: pointer to the position (3,3) in the solution tensor.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_tensorSol(MMG5_pSol met, double *m11, double *m12, double *m13, double *m22, double *m23, double *m33);
```
"""
function MMGS_Get_tensorSol(met, m11, m12, m13, m22, m23, m33)
    @ccall libmmgs.MMGS_Get_tensorSol(met::MMG5_pSol, m11::Ptr{Cdouble}, m12::Ptr{Cdouble}, m13::Ptr{Cdouble}, m22::Ptr{Cdouble}, m23::Ptr{Cdouble}, m33::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_tensorSols(met, sols)

Get all elements of a tensor solution field.


# Arguments
* `met`: pointer to the sol structure.
* `sols`: array of solution values. sols[6*(i-1)]@6 is the solution at vertex i.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_tensorSols(MMG5_pSol met, double *sols);
```
"""
function MMGS_Get_tensorSols(met, sols)
    @ccall libmmgs.MMGS_Get_tensorSols(met::MMG5_pSol, sols::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_ithSol_inSolsAtVertices(sol, i, s, pos)

Get one out of several solutions at a specific vertex.

This function retreives the value of field *i* of the solution array at vertex *pos*. (*pos* from 1 to the number of vertices included and *i* from 1 to the number of solutions). It works for any type of solution; the types are inferred from *sol*.


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: solution(s) at mesh vertex *pos*. The required size of this array depends on the type of solution.
* `pos`: index of the vertex on which we get the solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_ithSol_inSolsAtVertices(MMG5_pSol sol, int i, double* s, MMG5_int pos);
```
"""
function MMGS_Get_ithSol_inSolsAtVertices(sol, i, s, pos)
    @ccall libmmgs.MMGS_Get_ithSol_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble}, pos::Int32)::Cint
end

"""
    MMGS_Get_ithSols_inSolsAtVertices(sol, i, s)

Get one out of several solutions at all vertices in the mesh.

This function retrieves the values of field *i* of the solution array *sol* (*i* from 1 to *the* number of solutions). It works for any type of solution; the type is inferred from *sol*.


# Arguments
* `sol`: pointer to the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: array of solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_ithSols_inSolsAtVertices(MMG5_pSol sol, int i, double* s);
```
"""
function MMGS_Get_ithSols_inSolsAtVertices(sol, i, s)
    @ccall libmmgs.MMGS_Get_ithSols_inSolsAtVertices(sol::MMG5_pSol, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    MMGS_Get_iparameter(mesh, iparam)

Get the value of an integer parameter of the remesher.

This function retrieves the value of integer parameter *iparam* (see MMGS_Param for a list of parameters). It returns the value of the parameter, or zero if the value of *iparam* is not recognized.


# Arguments
* `mesh`: pointer to the mesh structure.
* `iparam`: integer parameter to get (see MMGS_Param structure).
# Returns
The value of the parameter.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_iparameter(MMG5_pMesh mesh, MMG5_int iparam);
```
"""
function MMGS_Get_iparameter(mesh, iparam)
    @ccall libmmgs.MMGS_Get_iparameter(mesh::MMG5_pMesh, iparam::Int32)::Cint
end

"""
    MMGS_loadMesh(mesh, filename)

Load a mesh (in .mesh/.mesb format) from file.

This function reads .mesh (ASCII) and .meshb (binary) files. If the name contains ".mesh" the file will be read as an ASCII file and if the name contains .meshb it be read as a binary file. If the file contains neither of these strings the function will first try to open "[filename].meshb" and if this fails it will try "[filename].mesh".


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadMesh(MMG5_pMesh mesh, const char* filename);
```
"""
function MMGS_loadMesh(mesh, filename)
    @ccall libmmgs.MMGS_loadMesh(mesh::MMG5_pMesh, filename::Cstring)::Cint
end

"""
    MMGS_loadVtpMesh(mesh, met, sol, filename)

Load a mesh and optionally a solution in VTP (VTK) format from file.

This function reads a mesh and optionally one data field in VTK vtp file format (.vtp extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtpMesh(MMG5_pMesh mesh, MMG5_pSol met, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_loadVtpMesh(mesh, met, sol, filename)
    @ccall libmmgs.MMGS_loadVtpMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadVtpMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTP (VTK) format from file.

Read a mesh and multiple data fields in VTK vtp file format (.vtp extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtpMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_loadVtpMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadVtpMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_loadVtuMesh(mesh, met, sol, filename)

Load a mesh and possibly data in VTU (VTK) format from file.

Read a mesh and optionally one data field in VTK vtu file format (.vtu extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtuMesh(MMG5_pMesh mesh, MMG5_pSol met, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_loadVtuMesh(mesh, met, sol, filename)
    @ccall libmmgs.MMGS_loadVtuMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadVtuMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTU (VTK) format from file.

Read a mesh and multiple data field in VTK vtu file format (.vtu extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtuMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_loadVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_loadVtkMesh(mesh, met, sol, filename)

Load a mesh and possibly data in VTK format from file.

Read a mesh and optionally one data field in VTK vtk file format (.vtk extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtkMesh(MMG5_pMesh mesh, MMG5_pSol met, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_loadVtkMesh(mesh, met, sol, filename)
    @ccall libmmgs.MMGS_loadVtkMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadVtkMesh_and_allData(mesh, sol, filename)

Load a mesh and multiple solutions in VTK format from file.

Read a mesh and multiple data field in VTK vtk file format (.vtk extension). We read only low-order vertices, edges, triangles and quadrangles.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadVtkMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_loadVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_loadMshMesh(mesh, sol, filename)

Load a mesh and possibly a solution in .msh format from file.

Read a mesh and optionally one data field in MSH file format (.msh extension). We read only low-order vertices, edges, triangles, quadrangles, tetrahedra and prisms.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadMshMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_loadMshMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadMshMesh_and_allData(mesh, sol, filename)

Load a mesh and all data from a file in MSH format.

Read a mesh and multiple data in MSH file format (.msh extension). We read only low-order vertices, edges, triangles, quadrangles, tetrahedra and prisms.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to a list of solution structures.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadMshMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_loadMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_loadGenericMesh(mesh, met, sol, filename)

Load a mesh and all data from a file. The format will be guessed from the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the metric structure or the NULL pointer.
* `sol`: pointer to the level-set structure or the NULL pointer.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadGenericMesh(MMG5_pMesh mesh, MMG5_pSol met, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_loadGenericMesh(mesh, met, sol, filename)
    @ccall libmmgs.MMGS_loadGenericMesh(mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveMesh(mesh, filename)

Save a mesh in .mesh or .meshb format.

This function saves a mesh in .mesh or .meshb format (depending on the filename extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveMesh(MMG5_pMesh mesh, const char *filename);
```
"""
function MMGS_saveMesh(mesh, filename)
    @ccall libmmgs.MMGS_saveMesh(mesh::MMG5_pMesh, filename::Cstring)::Cint
end

"""
    MMGS_saveMshMesh(mesh, sol, filename)

Write mesh and optionally one data field in MSH file format (.msh extension).

The file is saved in ASCII format for .msh extension, an in binary format for a .mshb extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveMshMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_saveMshMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveMshMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveMshMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in MSH format, ascii or binary depending on the filename extension.

This function saves a mesh and multiple data fields (that are considered as solutions and not metrics, thus, we do nothing over the ridge vertices) in MSH file format (.msh extension). The file is saved in ASCII format for .msh extension and in binary format for a .mshb extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveMshMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_saveMshMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveMshMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_saveVtkMesh(mesh, sol, filename)

Write mesh and optionally one data field in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtkMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_saveVtkMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtkMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveVtkMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTK format.

This function writes a mesh and a list of data fields in Vtk file format (.vtk extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtkMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_saveVtkMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtkMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_saveVtuMesh(mesh, sol, filename)

Write mesh and optionally one data field vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtuMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_saveVtuMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtuMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveVtuMesh_and_allData(mesh, sol, filename)

Write a mesh and multiple data fields in vtu Vtk file format (.vtu extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtuMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_saveVtuMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtuMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_saveVtpMesh(mesh, sol, filename)

Save a mesh and optionally one data field in VTP format.

This function writes a mesh and optionally one data in polydata Vtk file format (.vtp extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtpMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_saveVtpMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtpMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveVtpMesh_and_allData(mesh, sol, filename)

Save a mesh and multiple data fields in VTP format.

This function writes a mesh and multiple data fields in polydata Vtk file format (.vtp extension).


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solution structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveVtpMesh_and_allData(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_saveVtpMesh_and_allData(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveVtpMesh_and_allData(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_saveGenericMesh(mesh, sol, filename)

Save mesh data in a file whose format depends on the filename extension.


# Arguments
* `mesh`: pointer to the mesh structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveGenericMesh(MMG5_pMesh mesh, MMG5_pSol sol, const char *filename);
```
"""
function MMGS_saveGenericMesh(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveGenericMesh(mesh::MMG5_pMesh, sol::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadSol(mesh, met, filename)

Load a metric field (or other solution) in medit's .sol format.

Load metric field. The solution file (in medit file format) must contain only 1 solution: the metric.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadSol(MMG5_pMesh mesh, MMG5_pSol met, const char* filename);
```
"""
function MMGS_loadSol(mesh, met, filename)
    @ccall libmmgs.MMGS_loadSol(mesh::MMG5_pMesh, met::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_loadAllSols(mesh, sol, filename)

Load one or more solutions in a solution file in medit file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of the file to load.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_loadAllSols(MMG5_pMesh mesh, MMG5_pSol *sol, const char* filename);
```
"""
function MMGS_loadAllSols(mesh, sol, filename)
    @ccall libmmgs.MMGS_loadAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_saveSol(mesh, met, filename)

Write an isotropic or anisotropic metric in medit file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `filename`: name of the file to write.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveSol(MMG5_pMesh mesh, MMG5_pSol met, const char *filename);
```
"""
function MMGS_saveSol(mesh, met, filename)
    @ccall libmmgs.MMGS_saveSol(mesh::MMG5_pMesh, met::MMG5_pSol, filename::Cstring)::Cint
end

"""
    MMGS_saveAllSols(mesh, sol, filename)

Save one or more solutions in a solution file in medit file format.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the solutions array
* `filename`: name of the solution file.
# Returns
0 or -1 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_saveAllSols(MMG5_pMesh mesh, MMG5_pSol *sol, const char *filename);
```
"""
function MMGS_saveAllSols(mesh, sol, filename)
    @ccall libmmgs.MMGS_saveAllSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol}, filename::Cstring)::Cint
end

"""
    MMGS_Free_allSols(mesh, sol)

Deallocate an array of solution fields


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to an array of solution structures (that stores solution fields).
# Returns
1
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Free_allSols(MMG5_pMesh mesh,MMG5_pSol *sol);
```
"""
function MMGS_Free_allSols(mesh, sol)
    @ccall libmmgs.MMGS_Free_allSols(mesh::MMG5_pMesh, sol::Ptr{MMG5_pSol})::Cint
end

"""
    MMGS_mmgslib(mesh, met)

Main "program" for mesh adaptation.

Main program for the library.


# Arguments
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol (metric) structure.
# Returns
MMG5_SUCCESS on success, MMG5_LOWFAILURE in case there is a failure but a conform mesh can be returned or MMG5_STRONGFAILURE if there is a failure and we can't save the mesh.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_mmgslib(MMG5_pMesh mesh, MMG5_pSol met);
```
"""
function MMGS_mmgslib(mesh, met)
    preserve_signal_handlers() do
        @ccall libmmgs.MMGS_mmgslib(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
    end
end

"""
    MMGS_mmgsls(mesh, sol, met)

Main "program" for level-set discretization.

Main program for level set discretization library. If a metric *met* is provided, use it to adapt the mesh.


# Arguments
* `mesh`: pointer to the mesh structure.
* `sol`: pointer to the sol (level-set) structure.
* `met`: pointer to the sol (metric) structure (optionnal).
# Returns
MMG5_SUCCESS on success, MMG5_LOWFAILURE if there is a a failure but a conform mesh is saved or MMG5_STRONGFAILURE if there is a a failure and we can't save the mesh.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_mmgsls(MMG5_pMesh mesh, MMG5_pSol sol,MMG5_pSol met);
```
"""
function MMGS_mmgsls(mesh, sol, met)
    preserve_signal_handlers() do
        @ccall libmmgs.MMGS_mmgsls(mesh::MMG5_pMesh, sol::MMG5_pSol, met::MMG5_pSol)::Cint
    end
end

"""
    MMGS_setfunc(mesh, met)

To associate function pointers without calling [`MMGS_mmgslib`](@ref)

Set function pointers for caltet, lenedg, defsiz and gradsiz.


# Arguments
* `mesh`: pointer to the mesh structure (unused).
* `met`: pointer to the sol structure (unused).
### Prototype
```c
LIBMMGS_EXPORT void MMGS_setfunc(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMGS_setfunc(mesh, met)
    @ccall libmmgs.MMGS_setfunc(mesh::MMG5_pMesh, met::MMG5_pSol)::Cvoid
end

"""
    MMGS_Get_numberOfNonBdyEdges(mesh, nb_edges)

Get the number of non-boundary edges.

Get the number of non-boundary edges (for DG methods for example). An edge is boundary if it is located at the interface of 2 domains with different references, if it belongs to one triangle only or if it is a singular edge (ridge or required). Append these edges to the list of edges.

!!! warning

    reallocate the edge array and append the internal edges. This may modify the behaviour of other functions.


# Arguments
* `mesh`: pointer to the mesh structure.
* `the`: number of edges pointer to the number of non boundary edges.
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_numberOfNonBdyEdges(MMG5_pMesh mesh, MMG5_int* nb_edges);
```
"""
function MMGS_Get_numberOfNonBdyEdges(mesh, nb_edges)
    @ccall libmmgs.MMGS_Get_numberOfNonBdyEdges(mesh::MMG5_pMesh, nb_edges::Ptr{Int32})::Cint
end

"""
    MMGS_Get_nonBdyEdge(mesh, e0, e1, ref, idx)

Get vertices and reference of a non-boundary edge.

This function returns the vertices *e0*, *e1* and reference *ref* of the non boundary edge *idx*. An edge is boundary if it is located at the interface of 2 domains with different references, if it belongs to one triangle only or if it is a singular edge (ridge or required).


# Arguments
* `mesh`: pointer to the mesh structure.
* `e0`: pointer to the first extremity of the edge (a vertex number).
* `e1`: pointer to the second extremity of the edge (a vertex number).
* `ref`: pointer to the edge reference.
* `idx`: index of the non boundary edge to get (between 1 and the number of edges)
# Returns
0 on failure, 1 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_nonBdyEdge(MMG5_pMesh mesh, MMG5_int* e0, MMG5_int* e1, MMG5_int* ref, MMG5_int idx);
```
"""
function MMGS_Get_nonBdyEdge(mesh, e0, e1, ref, idx)
    @ccall libmmgs.MMGS_Get_nonBdyEdge(mesh::MMG5_pMesh, e0::Ptr{Int32}, e1::Ptr{Int32}, ref::Ptr{Int32}, idx::Int32)::Cint
end

"""
    MMGS_Set_constantSize(mesh, met)

Compute a constant size map.

This function computes a constant size map according to mesh->info.hsiz, mesh->info.hmin and mesh->info.hmax. It updates these 3 values if they are not compatible.


# Arguments
* `mesh`: pointer to the mesh structure
* `met`: pointer to the sol structure
# Returns
1 on success
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Set_constantSize(MMG5_pMesh mesh,MMG5_pSol met);
```
"""
function MMGS_Set_constantSize(mesh, met)
    @ccall libmmgs.MMGS_Set_constantSize(mesh::MMG5_pMesh, met::MMG5_pSol)::Cint
end

"""
    MMGS_usage(prog)

Print help for mmgs options.


# Arguments
* `prog`: pointer to the program name.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_usage(char *prog);
```
"""
function MMGS_usage(prog)
    @ccall libmmgs.MMGS_usage(prog::Cstring)::Cint
end

"""
    MMGS_parsar(argc, argv, mesh, met, sol)

Store command line arguments.

\\remark no matching fortran function.

# Arguments
* `argc`: number of command line arguments.
* `argv`: command line arguments.
* `mesh`: pointer to the mesh structure.
* `met`: pointer to the sol structure.
* `sol`: pointer to a level-set or displacement
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_parsar(int argc,char *argv[],MMG5_pMesh mesh,MMG5_pSol met,MMG5_pSol sol);
```
"""
function MMGS_parsar(argc, argv, mesh, met, sol)
    @ccall libmmgs.MMGS_parsar(argc::Cint, argv::Ptr{Cstring}, mesh::MMG5_pMesh, met::MMG5_pSol, sol::MMG5_pSol)::Cint
end

"""
    MMGS_defaultValues(mesh)

Print the default parameter values.


# Arguments
* `mesh`: pointer to the mesh structure.
# Returns
0 on failure, 1 on success.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_defaultValues(MMG5_pMesh mesh);
```
"""
function MMGS_defaultValues(mesh)
    @ccall libmmgs.MMGS_defaultValues(mesh::MMG5_pMesh)::Cint
end

"""
    MMGS_stockOptions(mesh, info)

Store the info structure in the mesh structure.


# Arguments
* `mesh`: pointer to the mesh structure.
* `info`: pointer to the info structure.
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_stockOptions(MMG5_pMesh mesh, MMG5_Info *info);
```
"""
function MMGS_stockOptions(mesh, info)
    @ccall libmmgs.MMGS_stockOptions(mesh::MMG5_pMesh, info::Ptr{MMG5_Info})::Cint
end

"""
    MMGS_destockOptions(mesh, info)

Recover the info structure stored in the mesh structure.


# Arguments
* `mesh`: pointer to the mesh structure.
* `info`: pointer to the info structure.
### Prototype
```c
LIBMMGS_EXPORT void MMGS_destockOptions(MMG5_pMesh mesh, MMG5_Info *info);
```
"""
function MMGS_destockOptions(mesh, info)
    @ccall libmmgs.MMGS_destockOptions(mesh::MMG5_pMesh, info::Ptr{MMG5_Info})::Cvoid
end

"""
    MMGS_Get_adjaTri(mesh, kel, listri)

Return adjacent triangles of a triangle.

Find the indices of the 3 adjacent elements of triangle *kel*.

```c++
v_i = 0
```

if the

```c++
i^{th}
```

face has no adjacent element (so we are on a boundary face).


# Arguments
* `mesh`: pointer to the mesh structure.
* `kel`: triangle index.
* `listri`: pointer to the array of indices of the three adjacent triangles of triangle *kel* (the index is 0 if there is no adjacent triangle).
# Returns
1.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_adjaTri(MMG5_pMesh mesh, MMG5_int kel, MMG5_int listri[3]);
```
"""
function MMGS_Get_adjaTri(mesh, kel, listri)
    @ccall libmmgs.MMGS_Get_adjaTri(mesh::MMG5_pMesh, kel::Int32, listri::Ptr{Int32})::Cint
end

"""
    MMGS_Get_adjaVerticesFast(mesh, ip, start, lispoi)

Find adjacent vertices of a triangle.

Find the indices of the adjacent vertices of the vertex *ip* of the triangle *start*.


# Arguments
* `mesh`: pointer to the mesh structure.
* `ip`: vertex index.
* `start`: index of a triangle holding *ip*.
* `lispoi`: pointer to an array of size [`MMGS_LMAX`](@ref) that will contain the indices of adjacent vertices to the vertex *ip*.
# Returns
nbpoi the number of adjacent vertices on success, 0 on failure.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Get_adjaVerticesFast(MMG5_pMesh mesh, MMG5_int ip,MMG5_int start, MMG5_int lispoi[MMGS_LMAX]);
```
"""
function MMGS_Get_adjaVerticesFast(mesh, ip, start, lispoi)
    @ccall libmmgs.MMGS_Get_adjaVerticesFast(mesh::MMG5_pMesh, ip::Int32, start::Int32, lispoi::Ptr{Int32})::Cint
end

"""
    MMGS_Compute_eigenv(m, lambda, vp)

Compute the real eigenvalues and eigenvectors of a symmetric matrix

Compute the real eigenvalues and eigenvectors of a symmetric matrix m whose upper part is provided (m11, m12, m13, m22, m23, m33 in this order).

lambda[0] is the eigenvalue associated to the eigenvector ( v[0][0], v[0,1], v[0,2] ) in C and to the eigenvector v(1,:) in fortran

lambda[1] is the eigenvalue associated to the eigenvector ( v[1][0], v[1,1], v[1,2] ) in C and to the eigenvector v(2,:) in fortran

lambda[2] is the eigenvalue associated to the eigenvector ( v[2][0], v[2,1], v[2,2] ) in C and to the eigenvector v(3,:) in fortran


# Arguments
* `m`: upper part of a symmetric matrix diagonalizable in |R
* `lambda`: array of eigenvalues
* `vp`: array of eigenvectors
# Returns
the order of the eigenvalues
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Compute_eigenv(double m[6],double lambda[3],double vp[3][3]);
```
"""
function MMGS_Compute_eigenv(m, lambda, vp)
    @ccall libmmgs.MMGS_Compute_eigenv(m::Ptr{Cdouble}, lambda::Ptr{Cdouble}, vp::Ptr{NTuple{3, Cdouble}})::Cint
end

"""
    MMGS_Free_solutions(mesh, sol)

Free a solution.


# Arguments
* `mesh`: pointer to the mesh structure
* `sol`: pointer to the solution structure
### Prototype
```c
LIBMMGS_EXPORT void MMGS_Free_solutions(MMG5_pMesh mesh,MMG5_pSol sol);
```
"""
function MMGS_Free_solutions(mesh, sol)
    @ccall libmmgs.MMGS_Free_solutions(mesh::MMG5_pMesh, sol::MMG5_pSol)::Cvoid
end

"""
    MMGS_Clean_isoSurf(mesh)

Clean data (triangles and edges) linked to isosurface.


# Arguments
* `mesh`: pointer to mesh structure
# Returns
1 if successful, 0 otherwise.
### Prototype
```c
LIBMMGS_EXPORT int MMGS_Clean_isoSurf(MMG5_pMesh mesh);
```
"""
function MMGS_Clean_isoSurf(mesh)
    @ccall libmmgs.MMGS_Clean_isoSurf(mesh::MMG5_pMesh)::Cint
end

"""
    MMGS_Set_commonFunc()

Set common function pointers between mmgs and mmg3d to the matching mmgs functions.

### Prototype
```c
LIBMMGS_EXPORT void MMGS_Set_commonFunc(void);
```
"""
function MMGS_Set_commonFunc()
    @ccall libmmgs.MMGS_Set_commonFunc()::Cvoid
end

const MMG_GIT_BRANCH = "HEAD"

const MMG_GIT_COMMIT = "4d8232c8aebfed877935d75d4d4a67e850962422"

const MMG_GIT_DATE = "2024-10-29 11:41:45 +0100"

const MMG_VERSION_RELEASE = "5.8.0"

const MMG_VERSION_MAJOR = 5

const MMG_VERSION_MINOR = 8

const MMG_VERSION_PATCH = 0

const MMG_RELEASE_DATE = "Oct. 30, 2024"

const MMG_COPYRIGHT = "Copyright (c) Bdx INP/CNRS/Inria/UPMC, 2004-"

const MMG5_SUCCESS = 0

const MMG5_LOWFAILURE = 1

const MMG5_STRONGFAILURE = 2

const MG_ISO = 10

const MG_PLUS = 2

const MG_MINUS = 3

const MMG5_ARG_start = 1

const MMG5_ARG_ppMesh = 2

const MMG5_ARG_ppLs = 3

const MMG5_ARG_ppMet = 4

const MMG5_ARG_ppDisp = 5

const MMG5_ARG_ppSols = 6

const MMG5_ARG_pMesh = 7

const MMG5_ARG_pMet = 8

const MMG5_ARG_pDisp = 9

const MMG5_ARG_end = 10

const MMG5_NSOLS_MAX = 100

const MMG5_FILENAME_LEN_MAX = 255

const MMG5_MMAT_NoSplit = 0

const MMG5_MMAT_Split = 1

const MMG2D_LMAX = 1024

const MMG3D_LMAX = 10240

const MMGS_LMAX = 1024

# exports
const PREFIXES = ["MMG5_", "MMG2D_", "MMG3D_", "MMGS_", "MG_", "MMG_"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

