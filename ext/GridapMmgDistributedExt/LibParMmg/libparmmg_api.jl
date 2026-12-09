# Opaque handle to the parallel mesh structure. Its fields are internal to
# ParMmg: the API only passes pointers around.
const PMMG_pParMesh = Ptr{Cvoid}

# The C type of MPI communicators depends on the MPI implementation (an `int`
# for MPICH, a pointer for Open MPI). MPI.jl knows the one in use: `libparmmg`
# must be built against that same MPI library.
const MPI_Comm = MPI.API.MPI_Comm


"""
    PMMG_Param

` PMMG_Param`

Input parameters for mmg library.

Input parameters for mmg library. Options prefixed by *PMMG_IPARAM* asked for integers values ans options prefixed by *PMMG_DPARAM* asked for real values.

| Enumerator                         | Note                                                                                 |
| :--------------------------------- | :----------------------------------------------------------------------------------- |
| PMMG\\_IPARAM\\_verbose            | [-10..10], Tune level of verbosity                                                   |
| PMMG\\_IPARAM\\_mmgVerbose         | [-10..10], Tune level of verbosity of Mmg                                            |
| PMMG\\_IPARAM\\_mem                | [n/-1], Set memory size to n Mbytes or keep the default value                        |
| PMMG\\_IPARAM\\_debug              | [1/0], Turn on/off debug mode                                                        |
| PMMG\\_IPARAM\\_distributedOutput  | [0/1], Turn off/on distributed output                                                |
| PMMG\\_IPARAM\\_mmgDebug           | [1/0], Turn on/off debug mode                                                        |
| PMMG\\_IPARAM\\_angle              | [1/0], Turn on/off angle detection                                                   |
| PMMG\\_IPARAM\\_iso                | [1/0], Level-set meshing                                                             |
| PMMG\\_IPARAM\\_isosurf            | [1/0], Level-set meshing along boundaries                                            |
| PMMG\\_IPARAM\\_lag                | [-1/0/1/2], Lagrangian option                                                        |
| PMMG\\_IPARAM\\_opnbdy             | [0/1], Enable preservation of open boundaries                                        |
| PMMG\\_IPARAM\\_optim              | [1/0], Optimize mesh keeping its initial edge sizes                                  |
| PMMG\\_IPARAM\\_optimLES           | [1/0], Strong mesh optimization for Les computations                                 |
| PMMG\\_IPARAM\\_nofem              | [1/0], Generate a non finite element mesh                                            |
| PMMG\\_IPARAM\\_noinsert           | [1/0], Avoid/allow point insertion                                                   |
| PMMG\\_IPARAM\\_noswap             | [1/0], Avoid/allow edge or face flipping                                             |
| PMMG\\_IPARAM\\_nomove             | [1/0], Avoid/allow point relocation                                                  |
| PMMG\\_IPARAM\\_nosurf             | [1/0], Avoid/allow surface modifications                                             |
| PMMG\\_IPARAM\\_numberOfLocalParam | [n], Number of local parameters                                                      |
| PMMG\\_IPARAM\\_purePartitioning   | [0/1], Turn off/on pure mesh partitioning (no ls insertion, no remeshing)            |
| PMMG\\_IPARAM\\_anisosize          | [1/0], Turn on/off anisotropic metric creation when no metric is provided            |
| PMMG\\_IPARAM\\_octree             | [n], Specify the max number of points per octree cell (DELAUNAY)                     |
| PMMG\\_IPARAM\\_meshSize           | [n], Target mesh size of Mmg (advanced use)                                          |
| PMMG\\_IPARAM\\_nobalancing        | [1/0], Deactivate load balancing of the output mesh                                  |
| PMMG\\_IPARAM\\_metisRatio         | [n], wanted ratio # mesh / # metis super nodes (advanced use)                        |
| PMMG\\_IPARAM\\_ifcLayers          | [n], Number of layers of interface displacement                                      |
| PMMG\\_DPARAM\\_groupsRatio        | [val], Allowed imbalance between current and desired groups size                     |
| PMMG\\_IPARAM\\_APImode            | [0/1], Initialize parallel library through interface faces or nodes                  |
| PMMG\\_IPARAM\\_globalNum          | [1,0], Compute nodes and triangles global numbering in output                        |
| PMMG\\_IPARAM\\_niter              | [n], Set the number of remeshing iterations                                          |
| PMMG\\_DPARAM\\_angleDetection     | [val], Value for angle detection                                                     |
| PMMG\\_DPARAM\\_hmin               | [val], Minimal mesh size                                                             |
| PMMG\\_DPARAM\\_hmax               | [val], Maximal mesh size                                                             |
| PMMG\\_DPARAM\\_hsiz               | [val], Constant mesh size                                                            |
| PMMG\\_DPARAM\\_hausd              | [val], Control global Hausdorff distance (on all the boundary surfaces of the mesh)  |
| PMMG\\_DPARAM\\_hgrad              | [val], Control gradation                                                             |
| PMMG\\_DPARAM\\_hgradreq           | [val], Control gradation from required entities                                      |
| PMMG\\_DPARAM\\_ls                 | [val], Value of level-set                                                            |
| PMMG\\_PARAM\\_size                | [n], Number of parameters                                                            |
"""
const PMMG_Param = UInt32
const PMMG_IPARAM_verbose = 0 % UInt32
const PMMG_IPARAM_mmgVerbose = 1 % UInt32
const PMMG_IPARAM_mem = 2 % UInt32
const PMMG_IPARAM_debug = 3 % UInt32
const PMMG_IPARAM_distributedOutput = 4 % UInt32
const PMMG_IPARAM_mmgDebug = 5 % UInt32
const PMMG_IPARAM_angle = 6 % UInt32
const PMMG_IPARAM_iso = 7 % UInt32
const PMMG_IPARAM_isosurf = 8 % UInt32
const PMMG_IPARAM_lag = 9 % UInt32
const PMMG_IPARAM_opnbdy = 10 % UInt32
const PMMG_IPARAM_optim = 11 % UInt32
const PMMG_IPARAM_optimLES = 12 % UInt32
const PMMG_IPARAM_nofem = 13 % UInt32
const PMMG_IPARAM_noinsert = 14 % UInt32
const PMMG_IPARAM_noswap = 15 % UInt32
const PMMG_IPARAM_nomove = 16 % UInt32
const PMMG_IPARAM_nosurf = 17 % UInt32
const PMMG_IPARAM_numberOfLocalParam = 18 % UInt32
const PMMG_IPARAM_purePartitioning = 19 % UInt32
const PMMG_IPARAM_anisosize = 20 % UInt32
const PMMG_IPARAM_octree = 21 % UInt32
const PMMG_IPARAM_meshSize = 22 % UInt32
const PMMG_IPARAM_nobalancing = 23 % UInt32
const PMMG_IPARAM_metisRatio = 24 % UInt32
const PMMG_IPARAM_ifcLayers = 25 % UInt32
const PMMG_DPARAM_groupsRatio = 26 % UInt32
const PMMG_IPARAM_APImode = 27 % UInt32
const PMMG_IPARAM_globalNum = 28 % UInt32
const PMMG_IPARAM_niter = 29 % UInt32
const PMMG_DPARAM_angleDetection = 30 % UInt32
const PMMG_DPARAM_hmin = 31 % UInt32
const PMMG_DPARAM_hmax = 32 % UInt32
const PMMG_DPARAM_hsiz = 33 % UInt32
const PMMG_DPARAM_hausd = 34 % UInt32
const PMMG_DPARAM_hgrad = 35 % UInt32
const PMMG_DPARAM_hgradreq = 36 % UInt32
const PMMG_DPARAM_ls = 37 % UInt32
const PMMG_PARAM_size = 38 % UInt32

"""
    PMMG_parmmglib_distributed(parmesh)

Main program for the parallel remesh library for distributed meshes.


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can one unscaled mesh per proc or PMMG_STRONGFAILURE if fail and we can't return one unscaled mesh per proc.
### Prototype
```c
int PMMG_parmmglib_distributed(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmglib_distributed(parmesh)
    @ccall libparmmg.PMMG_parmmglib_distributed(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_parmmgls_distributed(parmesh)

Main program for the parallel isovalue discretisation library for distributed meshes


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can return a centralized and unscaled mesh or PMMG_STRONGFAILURE if fail and we can't return a centralized and unscaled mesh.
### Prototype
```c
int PMMG_parmmgls_distributed(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmgls_distributed(parmesh)
    @ccall libparmmg.PMMG_parmmgls_distributed(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_parmmg_distributed(parmesh)

Main program for the parallel isovalue discretisation library and remesh library for distributed meshes


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can return a centralized and unscaled mesh or PMMG_STRONGFAILURE if fail and we can't return a centralized and unscaled mesh.
### Prototype
```c
int PMMG_parmmg_distributed(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmg_distributed(parmesh)
    @ccall libparmmg.PMMG_parmmg_distributed(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_parmmglib_centralized(parmesh)

Main program for the parallel remesh library for centralized meshes


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can return a centralized and unscaled mesh or PMMG_STRONGFAILURE if fail and we can't return a centralized and unscaled mesh.
### Prototype
```c
int PMMG_parmmglib_centralized(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmglib_centralized(parmesh)
    @ccall libparmmg.PMMG_parmmglib_centralized(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_parmmgls_centralized(parmesh)

Main program for the parallel isovalue discretisation library for centralized meshes


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can return a centralized and unscaled mesh or PMMG_STRONGFAILURE if fail and we can't return a centralized and unscaled mesh.
### Prototype
```c
int PMMG_parmmgls_centralized(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmgls_centralized(parmesh)
    @ccall libparmmg.PMMG_parmmgls_centralized(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_parmmg_centralized(parmesh)

Main program for the parallel isovalue discretisation library and remesh library for centralized meshes


# Arguments
* `parmesh`: pointer toward the parmesh structure (boundary entities are stored into [`MMG5_Tria`](@ref), [`MMG5_Edge`](@ref)... structures)
# Returns
PMMG_SUCCESS if success, PMMG_LOWFAILURE if fail but we can return a centralized and unscaled mesh or PMMG_STRONGFAILURE if fail and we can't return a centralized and unscaled mesh.
### Prototype
```c
int PMMG_parmmg_centralized(PMMG_pParMesh parmesh);
```
"""
function PMMG_parmmg_centralized(parmesh)
    @ccall libparmmg.PMMG_parmmg_centralized(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_Set_inputMeshName(parmesh, meshin)

Set the name of input mesh.


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `meshin`: input mesh name.
# Returns
1.
### Prototype
```c
int PMMG_Set_inputMeshName(PMMG_pParMesh parmesh,const char* meshin);
```
"""
function PMMG_Set_inputMeshName(parmesh, meshin)
    @ccall libparmmg.PMMG_Set_inputMeshName(parmesh::PMMG_pParMesh, meshin::Cstring)::Cint
end

"""
    PMMG_Set_outputMeshName(parmesh, meshout)

Set the name of output mesh file.


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `meshout`: name of the output mesh file.
# Returns
1.
### Prototype
```c
int PMMG_Set_outputMeshName(PMMG_pParMesh parmesh, const char* meshout);
```
"""
function PMMG_Set_outputMeshName(parmesh, meshout)
    @ccall libparmmg.PMMG_Set_outputMeshName(parmesh::PMMG_pParMesh, meshout::Cstring)::Cint
end

"""
    PMMG_Set_inputSolsName(parmesh, solin)

Set the name of input solution file. The call to this function is mandatory to load a solution field.


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `solin`: name of the input solution file.
# Returns
1.
### Prototype
```c
int PMMG_Set_inputSolsName(PMMG_pParMesh parmesh,const char* solin);
```
"""
function PMMG_Set_inputSolsName(parmesh, solin)
    @ccall libparmmg.PMMG_Set_inputSolsName(parmesh::PMMG_pParMesh, solin::Cstring)::Cint
end

"""
    PMMG_Set_inputMetName(parmesh, metin)

Set the name of input metric file. The parmesh must have been initialized with a metric field (otherwise the metric structure is not allocated).


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `metin`: name of the input metric file.
# Returns
1.
### Prototype
```c
int PMMG_Set_inputMetName(PMMG_pParMesh parmesh,const char* metin);
```
"""
function PMMG_Set_inputMetName(parmesh, metin)
    @ccall libparmmg.PMMG_Set_inputMetName(parmesh::PMMG_pParMesh, metin::Cstring)::Cint
end

"""
    PMMG_Set_inputLsName(parmesh, lsin)

Set the name of input level-set file. The parmesh must have been initialized with a level-set field (otherwise the ls structure is not allocated).


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `lsin`: name of the input level-set file.
# Returns
1.
### Prototype
```c
int PMMG_Set_inputLsName(PMMG_pParMesh parmesh,const char* lsin);
```
"""
function PMMG_Set_inputLsName(parmesh, lsin)
    @ccall libparmmg.PMMG_Set_inputLsName(parmesh::PMMG_pParMesh, lsin::Cstring)::Cint
end

"""
    PMMG_Set_inputDispName(parmesh, dispin)

Set the name of input displacement file. The parmesh must have been initialized with a displacement field (otherwise the displacement structure is not allocated).


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `dispin`: name of the input displacement file.
# Returns
1.
### Prototype
```c
int PMMG_Set_inputDispName(PMMG_pParMesh parmesh,const char* dispin);
```
"""
function PMMG_Set_inputDispName(parmesh, dispin)
    @ccall libparmmg.PMMG_Set_inputDispName(parmesh::PMMG_pParMesh, dispin::Cstring)::Cint
end

"""
    PMMG_Set_outputSolsName(parmesh, solout)

Set the name of output solution file. If not called, an automatic output name is computed from the path of the output mesh and the input solutions name: <inputfield>.sol -> <outputmeshpath>/<inputfield>.o.sol


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `solout`: name of the output solution file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_outputSolsName(PMMG_pParMesh parmesh, const char* solout);
```
"""
function PMMG_Set_outputSolsName(parmesh, solout)
    @ccall libparmmg.PMMG_Set_outputSolsName(parmesh::PMMG_pParMesh, solout::Cstring)::Cint
end

"""
    PMMG_Set_outputMetName(parmesh, metout)

Set the name of output metric file.


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `metout`: name of the output metric file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_outputMetName(PMMG_pParMesh parmesh, const char* metout);
```
"""
function PMMG_Set_outputMetName(parmesh, metout)
    @ccall libparmmg.PMMG_Set_outputMetName(parmesh::PMMG_pParMesh, metout::Cstring)::Cint
end

"""
    PMMG_Set_outputLsName(parmesh, lsout)

Set the name of output level-set file.


# Arguments
* `parmesh`: pointer toward a parmesh structure.
* `lsout`: name of the output level-set file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_outputLsName(PMMG_pParMesh parmesh, const char* lsout);
```
"""
function PMMG_Set_outputLsName(parmesh, lsout)
    @ccall libparmmg.PMMG_Set_outputLsName(parmesh::PMMG_pParMesh, lsout::Cstring)::Cint
end

"""
    PMMG_Init_parameters(parmesh, comm)

Initialization of the input parameters (stored in the Info structure).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `comm`: MPI communicator for ParMmg
### Prototype
```c
void PMMG_Init_parameters(PMMG_pParMesh parmesh,MPI_Comm comm);
```
"""
function PMMG_Init_parameters(parmesh, comm)
    @ccall libparmmg.PMMG_Init_parameters(parmesh::PMMG_pParMesh, comm::MPI_Comm)::Cvoid
end

"""
    PMMG_Set_meshSize(parmesh, np, ne, nprism, nt, nquad, na)

Set the number of vertices, tetrahedra, prisms, triangles, quadrilaterals and edges of the mesh and allocate the associated tables.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `np`: Number of vertices.
* `ne`: Number of tetrahedra.
* `nprism`: Number of prisms.
* `nt`: Number of triangles.
* `nquad`: Number of quads.
* `na`: Number of edges.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_meshSize(PMMG_pParMesh parmesh, int np, int ne, int nprism, int nt, int nquad, int na);
```
"""
function PMMG_Set_meshSize(parmesh, np, ne, nprism, nt, nquad, na)
    @ccall libparmmg.PMMG_Set_meshSize(parmesh::PMMG_pParMesh, np::Cint, ne::Cint, nprism::Cint, nt::Cint, nquad::Cint, na::Cint)::Cint
end

"""
    PMMG_Set_solsAtVerticesSize(parmesh, nsols, nentities, typSol)

Set the number of solutions per entity, the type of entity to which applies each solution and the type of each solution.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `nsols`: Number of solutions per entity.
* `nentities`: Number of entities.
* `typSol`: Array of size nsol listing the type of the solutions (scalar, vectorial...).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_solsAtVerticesSize(PMMG_pParMesh parmesh,int nsols, int nentities,int *typSol);
```
"""
function PMMG_Set_solsAtVerticesSize(parmesh, nsols, nentities, typSol)
    @ccall libparmmg.PMMG_Set_solsAtVerticesSize(parmesh::PMMG_pParMesh, nsols::Cint, nentities::Cint, typSol::Ptr{Cint})::Cint
end

"""
    PMMG_Set_metSize(parmesh, typEntity, np, typMet)

Set the type of entity to which applies the metric and the type of the metric.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `typEntity`: Type of entity to which applies the metric (vertices, triangles...).
* `np`: number of vertices
* `typMet`: Type of the metric (scalar, vectorial...).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_metSize(PMMG_pParMesh parmesh,int typEntity,int np,int typMet);
```
"""
function PMMG_Set_metSize(parmesh, typEntity, np, typMet)
    @ccall libparmmg.PMMG_Set_metSize(parmesh::PMMG_pParMesh, typEntity::Cint, np::Cint, typMet::Cint)::Cint
end

"""
    PMMG_Set_iparameter(parmesh, iparam, val)

Set integer parameter *iparam* at value *val*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `iparam`: integer parameter to set (see *MMG3D_Param* structure).
* `val`: value for the parameter.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_iparameter(PMMG_pParMesh parmesh, int iparam, int val);
```
"""
function PMMG_Set_iparameter(parmesh, iparam, val)
    @ccall libparmmg.PMMG_Set_iparameter(parmesh::PMMG_pParMesh, iparam::Cint, val::Cint)::Cint
end

"""
    PMMG_Set_dparameter(parmesh, dparam, val)

Set double parameter *dparam* at value *val*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `dparam`: double parameter to set (see *MMG3D_Param* structure).
* `val`: value for the parameter.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_dparameter(PMMG_pParMesh parmesh, int dparam, double val);
```
"""
function PMMG_Set_dparameter(parmesh, dparam, val)
    @ccall libparmmg.PMMG_Set_dparameter(parmesh::PMMG_pParMesh, dparam::Cint, val::Cdouble)::Cint
end

"""
    PMMG_Set_localParameter(parmesh, typ, ref, hmin, hmax, hausd)

Set local parameters: set the hausdorff value at *val* for all elements of type *typ* and reference *ref*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `typ`: type of entity (triangle, edge,...).
* `ref`: reference of the entity.
* `hmin`: minimal edge size.
* `hmax`: maximal edge size.
* `hausd`: value of the Hausdorff number.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_localParameter(PMMG_pParMesh parmesh, int typ, int ref,double hmin,double hmax,double hausd);
```
"""
function PMMG_Set_localParameter(parmesh, typ, ref, hmin, hmax, hausd)
    @ccall libparmmg.PMMG_Set_localParameter(parmesh::PMMG_pParMesh, typ::Cint, ref::Cint, hmin::Cdouble, hmax::Cdouble, hausd::Cdouble)::Cint
end

"""
    PMMG_Free_names(parmesh)

Free names stored in the parmesh


# Arguments
* `parmesh`: pointer toward the parmesh structure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Free_names(PMMG_pParMesh parmesh);
```
"""
function PMMG_Free_names(parmesh)
    @ccall libparmmg.PMMG_Free_names(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_distributeMesh_centralized(arg1)

Set integer parameter *iparam* at value *val*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_distributeMesh_centralized(PMMG_pParMesh);
```
"""
function PMMG_distributeMesh_centralized(arg1)
    @ccall libparmmg.PMMG_distributeMesh_centralized(arg1::PMMG_pParMesh)::Cint
end

"""
    PMMG_distribute_mesh(arg1)

Set integer parameter *iparam* at value *val*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_distribute_mesh(PMMG_pParMesh);
```
"""
function PMMG_distribute_mesh(arg1)
    @ccall libparmmg.PMMG_distribute_mesh(arg1::PMMG_pParMesh)::Cint
end

"""
    PMMG_merge_parmesh(parmesh)

Set integer parameter *iparam* at value *val*.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_merge_parmesh( PMMG_pParMesh parmesh );
```
"""
function PMMG_merge_parmesh(parmesh)
    @ccall libparmmg.PMMG_merge_parmesh(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_Set_vertex(parmesh, c0, c1, c2, ref, pos)

Set vertex of coordinates *c0*, *c1*,*c2* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `c0`: coordinate of the point along the first dimension.
* `c1`: coordinate of the point along the second dimension.
* `c2`: coordinate of the point along the third dimension.
* `ref`: point reference.
* `pos`: position of the point in the mesh.
# Returns
1.
### Prototype
```c
int PMMG_Set_vertex(PMMG_pParMesh parmesh, double c0, double c1, double c2, int ref, int pos);
```
"""
function PMMG_Set_vertex(parmesh, c0, c1, c2, ref, pos)
    @ccall libparmmg.PMMG_Set_vertex(parmesh::PMMG_pParMesh, c0::Cdouble, c1::Cdouble, c2::Cdouble, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_vertices(parmesh, vertices, refs)

```c++
i^{th}
```

point are stored in vertices[(i-1)*3]@3.

```c++
i^th
```

point is stored in refs[i-1].

Set vertices coordinates and references in mesh structure (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `vertices`: table of the points coor. The coordinates of the
* `refs`: table of points references. The ref of the
# Returns
1.
### Prototype
```c
int PMMG_Set_vertices(PMMG_pParMesh parmesh, double *vertices, int *refs);
```
"""
function PMMG_Set_vertices(parmesh, vertices, refs)
    @ccall libparmmg.PMMG_Set_vertices(parmesh::PMMG_pParMesh, vertices::Ptr{Cdouble}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Set_tetrahedron(parmesh, v0, v1, v2, v3, ref, pos)

Set tetrahedra of vertices *v0*, *v1*,*v2*,*v3* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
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
int PMMG_Set_tetrahedron(PMMG_pParMesh parmesh, int v0, int v1, int v2, int v3, int ref, int pos);
```
"""
function PMMG_Set_tetrahedron(parmesh, v0, v1, v2, v3, ref, pos)
    @ccall libparmmg.PMMG_Set_tetrahedron(parmesh::PMMG_pParMesh, v0::Cint, v1::Cint, v2::Cint, v3::Cint, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_tetrahedra(parmesh, tetra, refs)

```c++
i^{th}
```

tetra are stored in tetra[(i-1)*4]@4.

```c++
i^{th}
```

tetra is stored in refs[i-1].

Set vertices and references of the mesh tetrahedra.



# Arguments
* `parmesh`: pointer toward the group structure.
* `tetra`: vertices of the tetras of the mesh Vertices of the
* `refs`: table of the tetrahedra references. References of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_tetrahedra(PMMG_pParMesh parmesh, int *tetra, int *refs);
```
"""
function PMMG_Set_tetrahedra(parmesh, tetra, refs)
    @ccall libparmmg.PMMG_Set_tetrahedra(parmesh::PMMG_pParMesh, tetra::Ptr{Cint}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Set_prism(parmesh, v0, v1, v2, v3, v4, v5, ref, pos)

Set prisms of vertices *v0*, *v1*,*v2*,*v3*,*v4*,*v5* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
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
int PMMG_Set_prism(PMMG_pParMesh parmesh, int v0, int v1, int v2, int v3, int v4, int v5, int ref, int pos);
```
"""
function PMMG_Set_prism(parmesh, v0, v1, v2, v3, v4, v5, ref, pos)
    @ccall libparmmg.PMMG_Set_prism(parmesh::PMMG_pParMesh, v0::Cint, v1::Cint, v2::Cint, v3::Cint, v4::Cint, v5::Cint, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_prisms(parmesh, prisms, refs)

```c++
i^{th}
```

prism are stored in prism[(i-1)*6]@6.

```c++
i^{th}
```

prisms is stored in refs[i-1].

Set vertices and references of the mesh prisms (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the mesh structure.
* `prisms`: vertices of the prisms of the mesh Vertices of the
* `refs`: table of the prisms references. References of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_prisms(PMMG_pParMesh parmesh, int *prisms, int *refs);
```
"""
function PMMG_Set_prisms(parmesh, prisms, refs)
    @ccall libparmmg.PMMG_Set_prisms(parmesh::PMMG_pParMesh, prisms::Ptr{Cint}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Set_triangle(parmesh, v0, v1, v2, ref, pos)

Set triangle of vertices *v0*, *v1*, *v2* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `v0`: first vertex of triangle.
* `v1`: second vertex of triangle.
* `v2`: third vertex of triangle.
* `ref`: triangle reference.
* `pos`: triangle position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_triangle(PMMG_pParMesh parmesh, int v0, int v1, int v2, int ref,int pos);
```
"""
function PMMG_Set_triangle(parmesh, v0, v1, v2, ref, pos)
    @ccall libparmmg.PMMG_Set_triangle(parmesh::PMMG_pParMesh, v0::Cint, v1::Cint, v2::Cint, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_triangles(parmesh, tria, refs)

```c++
i^{th}
```

tria are stored in tria[(i-1)*3]@3.

```c++
i^{th}
```

tria.

Set vertices and references of the mesh triangles (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `tria`: pointer toward the table of the tria vertices Vertices of the
* `refs`: pointer toward the table of the triangle references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_triangles(PMMG_pParMesh parmesh, int *tria, int *refs);
```
"""
function PMMG_Set_triangles(parmesh, tria, refs)
    @ccall libparmmg.PMMG_Set_triangles(parmesh::PMMG_pParMesh, tria::Ptr{Cint}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Set_quadrilateral(parmesh, v0, v1, v2, v3, ref, pos)

Set quadrilateral of vertices *v0*, *v1*, *v2*, *v3* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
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
int PMMG_Set_quadrilateral(PMMG_pParMesh parmesh, int v0, int v1, int v2, int v3, int ref,int pos);
```
"""
function PMMG_Set_quadrilateral(parmesh, v0, v1, v2, v3, ref, pos)
    @ccall libparmmg.PMMG_Set_quadrilateral(parmesh::PMMG_pParMesh, v0::Cint, v1::Cint, v2::Cint, v3::Cint, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_quadrilaterals(parmesh, quads, refs)

```c++
i^{th}
```

quad are stored in quads[(i-1)*3]@3.

```c++
i^{th}
```

quad.

Set vertices and references of the mesh quadrilaterals (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `quads`: pointer toward the table of the quads vertices Vertices of the
* `refs`: pointer toward the table of the quadrilateral references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_quadrilaterals(PMMG_pParMesh parmesh, int *quads, int *refs);
```
"""
function PMMG_Set_quadrilaterals(parmesh, quads, refs)
    @ccall libparmmg.PMMG_Set_quadrilaterals(parmesh::PMMG_pParMesh, quads::Ptr{Cint}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Set_edge(parmesh, v0, v1, ref, pos)

Set edges of extremities *v0*, *v1* and reference *ref* at position *pos* in mesh structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `v0`: first extremity of the edge.
* `v1`: second extremity of the edge.
* `ref`: edge reference.
* `pos`: edge position in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_edge(PMMG_pParMesh parmesh, int v0, int v1, int ref, int pos);
```
"""
function PMMG_Set_edge(parmesh, v0, v1, ref, pos)
    @ccall libparmmg.PMMG_Set_edge(parmesh::PMMG_pParMesh, v0::Cint, v1::Cint, ref::Cint, pos::Cint)::Cint
end

"""
    PMMG_Set_corner(parmesh, k)

Set corner at point *pos*.


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
int PMMG_Set_corner(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_corner(parmesh, k)
    @ccall libparmmg.PMMG_Set_corner(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_requiredVertex(parmesh, k)

Set point *k* as required (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: vertex index.
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredVertex(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_requiredVertex(parmesh, k)
    @ccall libparmmg.PMMG_Set_requiredVertex(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_requiredTetrahedron(parmesh, k)

Set element *k* as required (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: element index.
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredTetrahedron(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_requiredTetrahedron(parmesh, k)
    @ccall libparmmg.PMMG_Set_requiredTetrahedron(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_requiredTetrahedra(parmesh, reqIdx, nreq)

Set the required Tetra (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `reqIdx`: table of the indices of the required elements.
* `nreq`: number of required elements
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredTetrahedra(PMMG_pParMesh parmesh, int *reqIdx, int nreq);
```
"""
function PMMG_Set_requiredTetrahedra(parmesh, reqIdx, nreq)
    @ccall libparmmg.PMMG_Set_requiredTetrahedra(parmesh::PMMG_pParMesh, reqIdx::Ptr{Cint}, nreq::Cint)::Cint
end

"""
    PMMG_Set_requiredTriangle(parmesh, k)

Set triangle *k* as required (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: triangle index.
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredTriangle(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_requiredTriangle(parmesh, k)
    @ccall libparmmg.PMMG_Set_requiredTriangle(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_requiredTriangles(parmesh, reqIdx, nreq)

Set the required triangles (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `reqIdx`: table of the indices of the required trias.
* `nreq`: number of required trias
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredTriangles(PMMG_pParMesh parmesh, int *reqIdx, int nreq);
```
"""
function PMMG_Set_requiredTriangles(parmesh, reqIdx, nreq)
    @ccall libparmmg.PMMG_Set_requiredTriangles(parmesh::PMMG_pParMesh, reqIdx::Ptr{Cint}, nreq::Cint)::Cint
end

"""
    PMMG_Set_ridge(parmesh, k)

Set ridge at edge *k* (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
int PMMG_Set_ridge(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_ridge(parmesh, k)
    @ccall libparmmg.PMMG_Set_ridge(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_requiredEdge(parmesh, k)

Set edge *k* as required (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: edge index.
# Returns
1.
### Prototype
```c
int PMMG_Set_requiredEdge(PMMG_pParMesh parmesh, int k);
```
"""
function PMMG_Set_requiredEdge(parmesh, k)
    @ccall libparmmg.PMMG_Set_requiredEdge(parmesh::PMMG_pParMesh, k::Cint)::Cint
end

"""
    PMMG_Set_normalAtVertex(parmesh, k, n0, n1, n2)

Set normals (n0,n1,n2) at point *k* (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `k`: point index
* `n0`: x componant of the normal at point *k*.
* `n1`: y componant of the normal at point *k*.
* `n2`: z componant of the normal at point *k*.
# Returns
1 if success.
### Prototype
```c
int PMMG_Set_normalAtVertex(PMMG_pParMesh parmesh, int k, double n0, double n1, double n2);
```
"""
function PMMG_Set_normalAtVertex(parmesh, k, n0, n1, n2)
    @ccall libparmmg.PMMG_Set_normalAtVertex(parmesh::PMMG_pParMesh, k::Cint, n0::Cdouble, n1::Cdouble, n2::Cdouble)::Cint
end

"""
    PMMG_Set_ithSol_inSolsAtVertices(parmesh, i, s, pos)

Set values of the ith solution array at the vertex *pos*.


# Arguments
* `parmesh`: pointer toward a parmesh structure
* `i`: position of the solution field that we want to set.
* `s`: table of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
* `pos`: position of the vertex to which applies the solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithSol_inSolsAtVertices(PMMG_pParMesh parmesh,int i, double* s,int pos);
```
"""
function PMMG_Set_ithSol_inSolsAtVertices(parmesh, i, s, pos)
    @ccall libparmmg.PMMG_Set_ithSol_inSolsAtVertices(parmesh::PMMG_pParMesh, i::Cint, s::Ptr{Cdouble}, pos::Cint)::Cint
end

"""
    PMMG_Set_ithSols_inSolsAtVertices(parmesh, i, s)

Set values of the solution at the ith field of the solution array.


# Arguments
* `parmesh`: pointer toward a parmesh structure
* `i`: position of the solution field that we want to set.
* `s`: table of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithSols_inSolsAtVertices(PMMG_pParMesh parmesh,int i, double* s);
```
"""
function PMMG_Set_ithSols_inSolsAtVertices(parmesh, i, s)
    @ccall libparmmg.PMMG_Set_ithSols_inSolsAtVertices(parmesh::PMMG_pParMesh, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    PMMG_Set_scalarMet(parmesh, m, pos)

Set scalar value *m* at position *pos* in metrics structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m`: metrics scalar value.
* `pos`: position of the solution in the mesh.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_scalarMet(PMMG_pParMesh parmesh, double m, int pos);
```
"""
function PMMG_Set_scalarMet(parmesh, m, pos)
    @ccall libparmmg.PMMG_Set_scalarMet(parmesh::PMMG_pParMesh, m::Cdouble, pos::Cint)::Cint
end

"""
    PMMG_Set_scalarMets(parmesh, m)

Set scalar metrics at mesh vertices (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m`: table of the metrics solutions values. m[i-1] is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_scalarMets(PMMG_pParMesh parmesh, double *m);
```
"""
function PMMG_Set_scalarMets(parmesh, m)
    @ccall libparmmg.PMMG_Set_scalarMets(parmesh::PMMG_pParMesh, m::Ptr{Cdouble})::Cint
end

"""
    PMMG_Set_vectorMet(parmesh, vx, vy, vz, pos)

Set vectorial value

```c++
(v_x,v_y,v_z)
```

at position *pos* in metrics structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
* `pos`: position of the solution in the mesh (begin to 1).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_vectorMet(PMMG_pParMesh parmesh, double vx,double vy, double vz, int pos);
```
"""
function PMMG_Set_vectorMet(parmesh, vx, vy, vz, pos)
    @ccall libparmmg.PMMG_Set_vectorMet(parmesh::PMMG_pParMesh, vx::Cdouble, vy::Cdouble, vz::Cdouble, pos::Cint)::Cint
end

"""
    PMMG_Set_vectorMets(parmesh, mets)

Set vectorial solutions at mesh vertices (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `mets`: table of the vectorial metrics mets[3*(i-1)]@3 is the solution at vertex i
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_vectorMets(PMMG_pParMesh parmesh, double *mets);
```
"""
function PMMG_Set_vectorMets(parmesh, mets)
    @ccall libparmmg.PMMG_Set_vectorMets(parmesh::PMMG_pParMesh, mets::Ptr{Cdouble})::Cint
end

"""
    PMMG_Set_tensorMet(parmesh, m11, m12, m13, m22, m23, m33, pos)

Set tensorial values at position *pos* in metrics structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m11`: value of the tensorial metrics at position (1,1) in the tensor
* `m12`: value of the tensorial metrics at position (1,2) in the tensor
* `m13`: value of the tensorial metrics at position (1,3) in the tensor
* `m22`: value of the tensorial metrics at position (2,2) in the tensor
* `m23`: value of the tensorial metrics at position (2,3) in the tensor
* `m33`: value of the tensorial metrics at position (3,3) in the tensor
* `pos`: position of the metrics in the mesh (begin to 1).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_tensorMet(PMMG_pParMesh parmesh, double m11,double m12, double m13, double m22,double m23, double m33, int pos);
```
"""
function PMMG_Set_tensorMet(parmesh, m11, m12, m13, m22, m23, m33, pos)
    @ccall libparmmg.PMMG_Set_tensorMet(parmesh::PMMG_pParMesh, m11::Cdouble, m12::Cdouble, m13::Cdouble, m22::Cdouble, m23::Cdouble, m33::Cdouble, pos::Cint)::Cint
end

"""
    PMMG_Set_tensorMets(parmesh, mets)

Set tensorial values at position *pos* in solution structure (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `mets`: table of the tensorial solutions. mets[6*(i-1)]@6 is the solution at vertex i
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_tensorMets(PMMG_pParMesh parmesh, double *mets);
```
"""
function PMMG_Set_tensorMets(parmesh, mets)
    @ccall libparmmg.PMMG_Set_tensorMets(parmesh::PMMG_pParMesh, mets::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_meshSize(parmesh, np, ne, nprism, nt, nquad, na)

Get the number of vertices, tetrahedra, prisms, triangles, quadrilaterals and edges of the mesh and allocate the associated tables.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `np`: Number of vertices.
* `ne`: Number of tetrahedra.
* `nprism`: Number of prisms.
* `nt`: Number of triangles.
* `nquad`: Number of quads.
* `na`: Number of edges.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_meshSize(PMMG_pParMesh parmesh,int *np,int *ne,int *nprism,int *nt, int *nquad, int *na);
```
"""
function PMMG_Get_meshSize(parmesh, np, ne, nprism, nt, nquad, na)
    @ccall libparmmg.PMMG_Get_meshSize(parmesh::PMMG_pParMesh, np::Ptr{Cint}, ne::Ptr{Cint}, nprism::Ptr{Cint}, nt::Ptr{Cint}, nquad::Ptr{Cint}, na::Ptr{Cint})::Cint
end

"""
    PMMG_Get_solsAtVerticesSize(parmesh, nsols, nentities, typSol)

Get the number of solutions per entity, the type of entity to which applies each solution and the type of each solution.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `nsols`: Number of solutions per entity.
* `nentities`: Number of entities.
* `typSol`: Array of size nsol listing the type of the solutions (scalar, vectorial...).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_solsAtVerticesSize(PMMG_pParMesh parmesh,int *nsols, int *nentities,int *typSol);
```
"""
function PMMG_Get_solsAtVerticesSize(parmesh, nsols, nentities, typSol)
    @ccall libparmmg.PMMG_Get_solsAtVerticesSize(parmesh::PMMG_pParMesh, nsols::Ptr{Cint}, nentities::Ptr{Cint}, typSol::Ptr{Cint})::Cint
end

"""
    PMMG_Get_metSize(parmesh, typEntity, np, typMet)

Get the type of entity to which applies the metric and the type of the metric.


# Arguments
* `parmesh`: Pointer towards the parmesh structure.
* `typEntity`: Type of entity to which applies the metric (vertices, triangles...).
* `np`: number of vertices
* `typMet`: Type of the metric (scalar, vectorial...).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_metSize(PMMG_pParMesh parmesh,int *typEntity,int *np,int *typMet);
```
"""
function PMMG_Get_metSize(parmesh, typEntity, np, typMet)
    @ccall libparmmg.PMMG_Get_metSize(parmesh::PMMG_pParMesh, typEntity::Ptr{Cint}, np::Ptr{Cint}, typMet::Ptr{Cint})::Cint
end

"""
    PMMG_Get_vertex(parmesh, c0, c1, c2, ref, isCorner, isRequired)

Get coordinates *c0*, *c1*,*c2* and reference *ref* of next vertex of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `c0`: pointer toward the coordinate of the point along the first dimension.
* `c1`: pointer toward the coordinate of the point along the second dimension.
* `c2`: pointer toward the coordinate of the point along the third dimension.
* `ref`: pointer to the point reference.
* `isCorner`: pointer toward the flag saying if point is corner.
* `isRequired`: pointer toward the flag saying if point is required.
# Returns
1.
### Prototype
```c
int PMMG_Get_vertex(PMMG_pParMesh parmesh, double* c0, double* c1, double* c2, int* ref,int* isCorner, int* isRequired);
```
"""
function PMMG_Get_vertex(parmesh, c0, c1, c2, ref, isCorner, isRequired)
    @ccall libparmmg.PMMG_Get_vertex(parmesh::PMMG_pParMesh, c0::Ptr{Cdouble}, c1::Ptr{Cdouble}, c2::Ptr{Cdouble}, ref::Ptr{Cint}, isCorner::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_vertices(parmesh, vertices, refs, areCorners, areRequired)

```c++
i^{th}
```

point are stored in vertices[(i-1)*3]@3.

```c++
i^th
```

point is stored in refs[i-1].

```c++
i^{th}
```

point is corner.

```c++
i^{th}
```

point is required.

Get the coordinates and references of the mesh vertices (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `vertices`: pointer toward the table of the points coordinates. The coordinates of the
* `refs`: pointer to the table of the point references. The ref of the
* `areCorners`: pointer toward the table of the flags saying if points are corners. areCorners[i-1]=1 if the
* `areRequired`: pointer toward the table of flags saying if points are required. areRequired[i-1]=1 if the
# Returns
1.
### Prototype
```c
int PMMG_Get_vertices(PMMG_pParMesh parmesh, double* vertices, int* refs, int* areCorners, int* areRequired);
```
"""
function PMMG_Get_vertices(parmesh, vertices, refs, areCorners, areRequired)
    @ccall libparmmg.PMMG_Get_vertices(parmesh::PMMG_pParMesh, vertices::Ptr{Cdouble}, refs::Ptr{Cint}, areCorners::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_tetrahedron(parmesh, v0, v1, v2, v3, ref, isRequired)

Get vertices *v0*, *v1*, *v2*, *v3* and reference *ref* of next tetra of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `v0`: pointer toward the first vertex of tetrahedron.
* `v1`: pointer toward the second vertex of tetrahedron.
* `v2`: pointer toward the third vertex of tetrahedron.
* `v3`: pointer toward the fourth vertex of tetrahedron.
* `ref`: pointer toward the tetrahedron reference.
* `isRequired`: pointer toward the flag saying if tetrahedron is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_tetrahedron(PMMG_pParMesh parmesh, int* v0, int* v1, int* v2, int* v3,int* ref, int* isRequired);
```
"""
function PMMG_Get_tetrahedron(parmesh, v0, v1, v2, v3, ref, isRequired)
    @ccall libparmmg.PMMG_Get_tetrahedron(parmesh::PMMG_pParMesh, v0::Ptr{Cint}, v1::Ptr{Cint}, v2::Ptr{Cint}, v3::Ptr{Cint}, ref::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_tetrahedra(parmesh, tetra, refs, areRequired)

```c++
i^{th}
```

tetra are stored in tetra[(i-1)*4]@4.

```c++
i^{th}
```

tetra is stored in refs[i-1].

```c++
i^{th}
```

tetra is required.

Get vertices and references of the mesh tetrahedra (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `tetra`: pointer toward the table of the tetrahedra vertices. Vertices of the
* `refs`: pointer toward the table of the tetrahedron references. References of the
* `areRequired`: pointer toward the table of the flags saying if the tetrahedra are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_tetrahedra(PMMG_pParMesh parmesh, int* tetra,int* refs, int* areRequired);
```
"""
function PMMG_Get_tetrahedra(parmesh, tetra, refs, areRequired)
    @ccall libparmmg.PMMG_Get_tetrahedra(parmesh::PMMG_pParMesh, tetra::Ptr{Cint}, refs::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_prism(parmesh, v0, v1, v2, v3, v4, v5, ref, isRequired)

Get vertices *v0*, *v1*, *v2*, *v3*, *v4*, *v5* and reference *ref* of next prism of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the mesh structure.
* `v0`: pointer toward the first vertex of prism.
* `v1`: pointer toward the second vertex of prism.
* `v2`: pointer toward the third vertex of prism.
* `v3`: pointer toward the fourth vertex of prism.
* `v4`: pointer toward the fifth vertex of prism.
* `v5`: pointer toward the sixth vertex of prism.
* `ref`: pointer toward the prism reference.
* `isRequired`: pointer toward the flag saying if prism is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_prism(PMMG_pParMesh parmesh, int* v0, int* v1, int* v2, int* v3, int* v4, int* v5, int* ref, int* isRequired);
```
"""
function PMMG_Get_prism(parmesh, v0, v1, v2, v3, v4, v5, ref, isRequired)
    @ccall libparmmg.PMMG_Get_prism(parmesh::PMMG_pParMesh, v0::Ptr{Cint}, v1::Ptr{Cint}, v2::Ptr{Cint}, v3::Ptr{Cint}, v4::Ptr{Cint}, v5::Ptr{Cint}, ref::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_prisms(parmesh, prisms, refs, areRequired)

```c++
i^{th}
```

prism are stored in prisms[(i-1)*6]@6.

```c++
i^{th}
```

prism is stored in refs[i-1].

```c++
i^{th}
```

prism is required.

Get vertices and references of the mesh prisms (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `prisms`: pointer toward the table of the prisms vertices. Vertices of the
* `refs`: pointer toward the table of the prism references. References of the
* `areRequired`: pointer toward the table of the flags saying if the prisms are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_prisms(PMMG_pParMesh parmesh, int* prisms,int* refs, int* areRequired);
```
"""
function PMMG_Get_prisms(parmesh, prisms, refs, areRequired)
    @ccall libparmmg.PMMG_Get_prisms(parmesh::PMMG_pParMesh, prisms::Ptr{Cint}, refs::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_triangle(parmesh, v0, v1, v2, ref, isRequired)

Get vertices *v0*,*v1*,*v2* and reference *ref* of next triangle of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `v0`: pointer toward the first vertex of triangle.
* `v1`: pointer toward the second vertex of triangle.
* `v2`: pointer toward the third vertex of triangle.
* `ref`: pointer toward the triangle reference.
* `isRequired`: pointer toward the flag saying if triangle is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_triangle(PMMG_pParMesh parmesh, int* v0, int* v1, int* v2, int* ref, int* isRequired);
```
"""
function PMMG_Get_triangle(parmesh, v0, v1, v2, ref, isRequired)
    @ccall libparmmg.PMMG_Get_triangle(parmesh::PMMG_pParMesh, v0::Ptr{Cint}, v1::Ptr{Cint}, v2::Ptr{Cint}, ref::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_triangles(parmesh, tria, refs, areRequired)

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

Get vertices and references of the mesh triangles (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `tria`: pointer toward the table of the triangles vertices Vertices of the
* `refs`: pointer toward the table of the triangles references. refs[i-1] is the ref of the
* `areRequired`: pointer toward table of the flags saying if triangles are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_triangles(PMMG_pParMesh parmesh, int* tria, int* refs, int* areRequired);
```
"""
function PMMG_Get_triangles(parmesh, tria, refs, areRequired)
    @ccall libparmmg.PMMG_Get_triangles(parmesh::PMMG_pParMesh, tria::Ptr{Cint}, refs::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_quadrilateral(parmesh, v0, v1, v2, v3, ref, isRequired)

Get vertices *v0*,*v1*,*v2*,*v3* and reference *ref* of next quadrilateral of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `v0`: pointer toward the first vertex of quadrilateral.
* `v1`: pointer toward the second vertex of quadrilateral.
* `v2`: pointer toward the third vertex of quadrilateral.
* `v3`: pointer toward the fourth vertex of quadrilateral.
* `ref`: pointer toward the quadrilateral reference.
* `isRequired`: pointer toward the flag saying if quadrilateral is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_quadrilateral(PMMG_pParMesh parmesh, int* v0, int* v1, int* v2,int* v3, int* ref, int* isRequired);
```
"""
function PMMG_Get_quadrilateral(parmesh, v0, v1, v2, v3, ref, isRequired)
    @ccall libparmmg.PMMG_Get_quadrilateral(parmesh::PMMG_pParMesh, v0::Ptr{Cint}, v1::Ptr{Cint}, v2::Ptr{Cint}, v3::Ptr{Cint}, ref::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_quadrilaterals(parmesh, quads, refs, areRequired)

```c++
i^{th}
```

quad are stored in tria[(i-1)*4]@4.

```c++
i^{th}
```

quad.

```c++
i^{th}
```

quad is required.

Get vertices and references of the mesh quadrilaterals (wrapper for MMG3D function).



# Arguments
* `parmesh`: pointer toward the group structure.
* `quads`: pointer toward the table of the quadrilaterals vertices Vertices of the
* `refs`: pointer toward the table of the quadrilaterals references. refs[i-1] is the ref of the
* `areRequired`: pointer toward table of the flags saying if quadrilaterals are required. areRequired[i-1]=1 if the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_quadrilaterals(PMMG_pParMesh parmesh, int* quads, int* refs, int* areRequired);
```
"""
function PMMG_Get_quadrilaterals(parmesh, quads, refs, areRequired)
    @ccall libparmmg.PMMG_Get_quadrilaterals(parmesh::PMMG_pParMesh, quads::Ptr{Cint}, refs::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_edge(parmesh, e0, e1, ref, isRidge, isRequired)

Get extremities *e0*, *e1* and reference *ref* of next edge of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `e0`: pointer toward the first extremity of the edge.
* `e1`: pointer toward the second extremity of the edge.
* `ref`: pointer toward the edge reference.
* `isRidge`: pointer toward the flag saying if the edge is ridge.
* `isRequired`: pointer toward the flag saying if the edge is required.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_edge(PMMG_pParMesh parmesh, int* e0, int* e1, int* ref, int* isRidge, int* isRequired);
```
"""
function PMMG_Get_edge(parmesh, e0, e1, ref, isRidge, isRequired)
    @ccall libparmmg.PMMG_Get_edge(parmesh::PMMG_pParMesh, e0::Ptr{Cint}, e1::Ptr{Cint}, ref::Ptr{Cint}, isRidge::Ptr{Cint}, isRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Set_edges(parmesh, edges, refs)

```c++
i^{th}
```

edge are stored in edge[(i-1)*2]@2.

```c++
i^{th}
```

edge.

Set vertices and references of the mesh edges.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `edges`: pointer toward the array of edges. Vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_edges(PMMG_pParMesh parmesh, int *edges, int* refs);
```
"""
function PMMG_Set_edges(parmesh, edges, refs)
    @ccall libparmmg.PMMG_Set_edges(parmesh::PMMG_pParMesh, edges::Ptr{Cint}, refs::Ptr{Cint})::Cint
end

"""
    PMMG_Get_edges(parmesh, edges, refs, areRidges, areRequired)

```c++
i^{th}
```

edge are stored in edge[(i-1)*2]@2.

```c++
i^{th}
```

edge.

Get vertices and references of the mesh edges.


# Arguments
* `parmesh`: pointer toward the mesh structure.
* `edges`: pointer toward the array of edges. Vertices of the
* `refs`: edges references. refs[i-1] is the ref of the
* `areRidges`: 1 if the edge is a ridge, 0 otherwise.
* `areRequired`: 1 if the edge is required, 0 otherwise.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_edges(PMMG_pParMesh parmesh,int *edges,int* refs, int *areRidges,int *areRequired);
```
"""
function PMMG_Get_edges(parmesh, edges, refs, areRidges, areRequired)
    @ccall libparmmg.PMMG_Get_edges(parmesh::PMMG_pParMesh, edges::Ptr{Cint}, refs::Ptr{Cint}, areRidges::Ptr{Cint}, areRequired::Ptr{Cint})::Cint
end

"""
    PMMG_Get_normalAtVertex(parmesh, k, n0, n1, n2)

Get normals (n0,n1,n2) at point *k* (wrapper for PMMG function).


# Arguments
* `parmesh`: pointer toward the mesh structure.
* `k`: point index
* `n0`: x componant of the normal at point *k*.
* `n1`: y componant of the normal at point *k*.
* `n2`: z componant of the normal at point *k*.
# Returns
1 if success.
### Prototype
```c
int PMMG_Get_normalAtVertex(PMMG_pParMesh parmesh, int k, double *n0, double *n1, double *n2);
```
"""
function PMMG_Get_normalAtVertex(parmesh, k, n0, n1, n2)
    @ccall libparmmg.PMMG_Get_normalAtVertex(parmesh::PMMG_pParMesh, k::Cint, n0::Ptr{Cdouble}, n1::Ptr{Cdouble}, n2::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_ithSol_inSolsAtVertices(parmesh, i, s, pos)

Get values of the ith field of the solution array at vertex *pos*


# Arguments
* `parmesh`: pointer toward the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: table of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
* `pos`: position of the vertew towhich applies the solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_ithSol_inSolsAtVertices(PMMG_pParMesh parmesh,int i, double* s,int pos);
```
"""
function PMMG_Get_ithSol_inSolsAtVertices(parmesh, i, s, pos)
    @ccall libparmmg.PMMG_Get_ithSol_inSolsAtVertices(parmesh::PMMG_pParMesh, i::Cint, s::Ptr{Cdouble}, pos::Cint)::Cint
end

"""
    PMMG_Get_ithSols_inSolsAtVertices(parmesh, i, s)

Get values of the solution at the ith field of the solution array.


# Arguments
* `parmesh`: pointer toward the array of solutions
* `i`: position of the solution field that we want to get.
* `s`: table of the solutions at mesh vertices. The solution at vertex *k* is given by s[k-1] for a scalar sol, s[3*(k-1)]@3 for a vectorial solution and s[6*(k-1)]@6 for a tensor solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_ithSols_inSolsAtVertices(PMMG_pParMesh parmesh,int i, double* s);
```
"""
function PMMG_Get_ithSols_inSolsAtVertices(parmesh, i, s)
    @ccall libparmmg.PMMG_Get_ithSols_inSolsAtVertices(parmesh::PMMG_pParMesh, i::Cint, s::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_scalarMet(parmesh, m)

Get solution *m* of next vertex of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m`: pointer toward the scalar metrics value.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_scalarMet(PMMG_pParMesh parmesh, double* m);
```
"""
function PMMG_Get_scalarMet(parmesh, m)
    @ccall libparmmg.PMMG_Get_scalarMet(parmesh::PMMG_pParMesh, m::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_scalarMets(parmesh, m)

Get metrics at mesh vertices (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m`: table of the scalar solutions at mesh vertices. s[i-1] is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_scalarMets(PMMG_pParMesh parmesh, double* m);
```
"""
function PMMG_Get_scalarMets(parmesh, m)
    @ccall libparmmg.PMMG_Get_scalarMets(parmesh::PMMG_pParMesh, m::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_vectorMet(parmesh, vx, vy, vz)

Get vectorial metrics

```c++
(v_x,v_y,vz)
```

of next vertex of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `vx`: x value of the vectorial solution.
* `vy`: y value of the vectorial solution.
* `vz`: z value of the vectorial solution.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_vectorMet(PMMG_pParMesh parmesh, double* vx, double* vy, double* vz);
```
"""
function PMMG_Get_vectorMet(parmesh, vx, vy, vz)
    @ccall libparmmg.PMMG_Get_vectorMet(parmesh::PMMG_pParMesh, vx::Ptr{Cdouble}, vy::Ptr{Cdouble}, vz::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_vectorMets(parmesh, mets)

Get vectorial metrics at mesh vertices (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `mets`: table of the solutions at mesh vertices. mets[3*(i-1)]@3 is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_vectorMets(PMMG_pParMesh parmesh, double* mets);
```
"""
function PMMG_Get_vectorMets(parmesh, mets)
    @ccall libparmmg.PMMG_Get_vectorMets(parmesh::PMMG_pParMesh, mets::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_tensorMet(parmesh, m11, m12, m13, m22, m23, m33)

Get tensorial metrics of next vertex of mesh (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `m11`: pointer toward the position (1,1) in the metrics tensor.
* `m12`: pointer toward the position (1,2) in the metrics tensor.
* `m13`: pointer toward the position (1,3) in the metrics tensor.
* `m22`: pointer toward the position (2,2) in the metrics tensor.
* `m23`: pointer toward the position (2,3) in the metrics tensor.
* `m33`: pointer toward the position (3,3) in the metrics tensor.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_tensorMet(PMMG_pParMesh parmesh, double *m11,double *m12, double *m13, double *m22,double *m23, double *m33);
```
"""
function PMMG_Get_tensorMet(parmesh, m11, m12, m13, m22, m23, m33)
    @ccall libparmmg.PMMG_Get_tensorMet(parmesh::PMMG_pParMesh, m11::Ptr{Cdouble}, m12::Ptr{Cdouble}, m13::Ptr{Cdouble}, m22::Ptr{Cdouble}, m23::Ptr{Cdouble}, m33::Ptr{Cdouble})::Cint
end

"""
    PMMG_Get_tensorMets(parmesh, mets)

Get tensorial metrics at mesh vertices (wrapper for MMG3D function).


# Arguments
* `parmesh`: pointer toward the group structure.
* `mets`: table of the metrics at mesh vertices. mets[6*(i-1)]@6 is the solution at vertex i.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_tensorMets(PMMG_pParMesh parmesh, double *mets);
```
"""
function PMMG_Get_tensorMets(parmesh, mets)
    @ccall libparmmg.PMMG_Get_tensorMets(parmesh::PMMG_pParMesh, mets::Ptr{Cdouble})::Cint
end

"""
    PMMG_loadMesh_distributed(parmesh, filename)

Read distributed mesh data. Insert rank index to the mesh name.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
1 if success, 0 or -1 otherwise
### Prototype
```c
int PMMG_loadMesh_distributed(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadMesh_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_loadMesh_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadMesh_centralized(parmesh, filename)

Read centralized mesh data.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
1 if success, 0 or -1 otherwise
### Prototype
```c
int PMMG_loadMesh_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadMesh_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadMesh_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadMet_centralized(parmesh, filename)

Load metric field. The solution file must contains only 1 solution: the metric


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadMet_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadMet_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadMet_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadMet_distributed(parmesh, filename)

Load metric field. The solution file must contains only 1 solution: the metric. Insert rank index in the file name.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadMet_distributed(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadMet_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_loadMet_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadDisp_centralized(parmesh, filename)

Load displacement field. The solution file must contains only 1 solution.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadDisp_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadDisp_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadDisp_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadLs_centralized(parmesh, filename)

Load level-set field. The solution file must contains only 1 solution.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadLs_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadLs_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadLs_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadSol_centralized(parmesh, filename)

Load displacement, level-set or metric field depending on the option setted. The solution file must contains only 1 solution.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadSol_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadSol_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadSol_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadSol_distributed(parmesh, filename)

Load distributed displacement, level-set or metric field depending on the option setted. The solution file must contains only 1 solution. Insert rank index to the mesh name.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadSol_distributed(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadSol_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_loadSol_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadAllSols_centralized(parmesh, filename)

Load 1 or more solutions in a solution file at medit file format.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadAllSols_centralized(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadAllSols_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_loadAllSols_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadAllSols_distributed(parmesh, filename)

Load 1 or more distributed solutions in a solution file at medit file format. Insert rank index in the file name.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
-1 data invalid, 0 no file, 1 ok.
### Prototype
```c
int PMMG_loadAllSols_distributed(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadAllSols_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_loadAllSols_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveMesh_centralized(parmesh, filename)

Save mesh data for a centralized mesh.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: pointer toward the name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveMesh_centralized(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveMesh_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_saveMesh_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveMesh_distributed(parmesh, filename)

Save mesh data for a distributed mesh (the MPI rank index is added to the filename)


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: pointer toward the name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveMesh_distributed(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveMesh_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_saveMesh_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveMet_centralized(parmesh, filename)

Write isotropic or anisotropic metric.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveMet_centralized(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveMet_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_saveMet_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveMet_distributed(parmesh, filename)

Write isotropic or anisotropic metric of a distributed mesh (insert rank index to filename).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveMet_distributed(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveMet_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_saveMet_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveLs_centralized(parmesh, filename)

Write level-set in a file at medit format.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveLs_centralized(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveLs_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_saveLs_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveLs_distributed(parmesh, filename)

Write level-set in a file at medit format for a distributed mesh (insert rank index to filename).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveLs_distributed(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveLs_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_saveLs_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveAllSols_centralized(parmesh, filename)

Write 1 or more than 1 solution field in a file at medit format.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveAllSols_centralized(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveAllSols_centralized(parmesh, filename)
    @ccall libparmmg.PMMG_saveAllSols_centralized(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_saveAllSols_distributed(parmesh, filename)

Write 1 or more than 1 solution field in a file at medit format for a distributed mesh (insert rank index to filename).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveAllSols_distributed(PMMG_pParMesh parmesh, const char *filename);
```
"""
function PMMG_saveAllSols_distributed(parmesh, filename)
    @ccall libparmmg.PMMG_saveAllSols_distributed(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_Set_defaultIOEntities(parmesh)

Set the default entities to save into an hdf5 file.

For now, used only by hdf5 I/Os.


# Arguments
* `parmesh`: pointer toward parmesh steructure.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_defaultIOEntities(PMMG_pParMesh parmesh);
```
"""
function PMMG_Set_defaultIOEntities(parmesh)
    @ccall libparmmg.PMMG_Set_defaultIOEntities(parmesh::PMMG_pParMesh)::Cint
end

"""
    PMMG_Set_IOEntities(parmesh, target, val)

Enable or disable entities to save depending on the *val* value.

Passing PMMG_IO_Required as *target* value allows to modify behaviour for all required entites.

Passing PMMG_IO_Parallel as *target* value allows to modify behaviour for all parallel entites.

For now, used only by hdf5 I/Os.


# Arguments
* `parmesh`: pointer toward parmesh steructure.
* `target`: type of entity for which we want to enable/disable saving. target value has to be one of the [`PMMG_IO_entities`](@ref) values.
* `enable`: saving if [`PMMG_ON`](@ref) is passed, disable it if [`PMMG_OFF`](@ref) is passed.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_IOEntities(PMMG_pParMesh parmesh, int target, int val);
```
"""
function PMMG_Set_IOEntities(parmesh, target, val)
    @ccall libparmmg.PMMG_Set_IOEntities(parmesh::PMMG_pParMesh, target::Cint, val::Cint)::Cint
end

"""
    PMMG_saveMesh_hdf5(parmesh, filename)

Write the mesh data, the metric, and all the solutions in an HDF5 file, aswell as an XDMF file for visualisation. This function is to be used for distributed meshes.

The entities that have to be saved can be setted using the PMMG_Set_defaultIOEntities and PMMG_Set_IOEntities functions.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of the HDF5 and XDMF files (can have no extention, .h5 or .xdmf extension).
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_saveMesh_hdf5(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_saveMesh_hdf5(parmesh, filename)
    @ccall libparmmg.PMMG_saveMesh_hdf5(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_loadMesh_hdf5(parmesh, filename)

Load the mesh data, the metric, and all the solutions from an HDF5 file in a distributed parmesh.

The entities that have to be saved can be setted using the PMMG_Set_defaultIOEntities and PMMG_Set_IOEntities functions.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of the HDF5 file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_loadMesh_hdf5(PMMG_pParMesh parmesh,const char *filename);
```
"""
function PMMG_loadMesh_hdf5(parmesh, filename)
    @ccall libparmmg.PMMG_loadMesh_hdf5(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_savePvtuMesh(parmesh, filename)

Write mesh and 0 or 1 data at pvtu Vtk file format (.pvtu extension).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_savePvtuMesh(PMMG_pParMesh parmesh, const char * filename);
```
"""
function PMMG_savePvtuMesh(parmesh, filename)
    @ccall libparmmg.PMMG_savePvtuMesh(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_savePvtuMesh_and_allData(parmesh, filename)

Write mesh and a list of data fields at pvtu Vtk file format (.pvtu extension).


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: name of file.
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_savePvtuMesh_and_allData(PMMG_pParMesh parmesh, const char * filename);
```
"""
function PMMG_savePvtuMesh_and_allData(parmesh, filename)
    @ccall libparmmg.PMMG_savePvtuMesh_and_allData(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_Set_numberOfNodeCommunicators(parmesh, next_comm)

Set the number of node communicators (i.e. parallel node interfaces) seen by the current process.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `next_comm`: number of communicators
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_numberOfNodeCommunicators(PMMG_pParMesh parmesh, int next_comm);
```
"""
function PMMG_Set_numberOfNodeCommunicators(parmesh, next_comm)
    @ccall libparmmg.PMMG_Set_numberOfNodeCommunicators(parmesh::PMMG_pParMesh, next_comm::Cint)::Cint
end

"""
    PMMG_Set_numberOfFaceCommunicators(parmesh, next_comm)

Set the number of face communicators (i.e. parallel face interfaces) seen by the current process.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `next_comm`: number of communicators
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_numberOfFaceCommunicators(PMMG_pParMesh parmesh, int next_comm);
```
"""
function PMMG_Set_numberOfFaceCommunicators(parmesh, next_comm)
    @ccall libparmmg.PMMG_Set_numberOfFaceCommunicators(parmesh::PMMG_pParMesh, next_comm::Cint)::Cint
end

"""
    PMMG_Set_ithNodeCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)

Set size (number of entities) and color (rank of the outward process) of a given node communicator.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `color_out`: rank of the outward process
* `nitem`: number of entities in the communicator
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithNodeCommunicatorSize(PMMG_pParMesh parmesh, int ext_comm_index, int color_out, int nitem);
```
"""
function PMMG_Set_ithNodeCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)
    @ccall libparmmg.PMMG_Set_ithNodeCommunicatorSize(parmesh::PMMG_pParMesh, ext_comm_index::Cint, color_out::Cint, nitem::Cint)::Cint
end

"""
    PMMG_Set_ithFaceCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)

Set size (number of entities) and color (rank of the outward process) of a given face communicator.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `color_out`: rank of the outward process
* `nitem`: number of entities in the communicator
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithFaceCommunicatorSize(PMMG_pParMesh parmesh, int ext_comm_index, int color_out, int nitem);
```
"""
function PMMG_Set_ithFaceCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)
    @ccall libparmmg.PMMG_Set_ithFaceCommunicatorSize(parmesh::PMMG_pParMesh, ext_comm_index::Cint, color_out::Cint, nitem::Cint)::Cint
end

"""
    PMMG_Set_ithNodeCommunicator_nodes(parmesh, ext_comm_index, local_index, global_index, isNotOrdered)

Set the nodes on a parallel interface. Global numbering is used to reorder interface entities if isNotOrdered is equal to 1; otherwise, entities need to be listed in the same order on the two sides of the interface (isNotOrdered equal to 0) and ParMmg assumes this ordering is valid, but global indices are still needed by ParMmg to internally match interface faces.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `local_index`: array of local mesh IDs of interface entities
* `global_index`: array of global mesh IDs of interface entities
* `isNotOrdered`: flag for reordering interface entities if not already done
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithNodeCommunicator_nodes(PMMG_pParMesh parmesh, int ext_comm_index, int* local_index, int* global_index, int isNotOrdered);
```
"""
function PMMG_Set_ithNodeCommunicator_nodes(parmesh, ext_comm_index, local_index, global_index, isNotOrdered)
    @ccall libparmmg.PMMG_Set_ithNodeCommunicator_nodes(parmesh::PMMG_pParMesh, ext_comm_index::Cint, local_index::Ptr{Cint}, global_index::Ptr{Cint}, isNotOrdered::Cint)::Cint
end

"""
    PMMG_Set_ithFaceCommunicator_faces(parmesh, ext_comm_index, local_index, global_index, isNotOrdered)

Set the faces on a parallel interface. Global numbering is used to reorder interface entities if isNotOrdered is equal to 1; otherwise, entities need to be listed in the same order on the two sides of the interface (isNotOrdered equal to 0) and global indices are not read.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `local_index`: array of local mesh IDs of interface entities
* `global_index`: array of global mesh IDs of interface entities
* `isNotOrdered`: flag for reordering interface entities if not already done
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Set_ithFaceCommunicator_faces(PMMG_pParMesh parmesh, int ext_comm_index, int* local_index, int* global_index, int isNotOrdered);
```
"""
function PMMG_Set_ithFaceCommunicator_faces(parmesh, ext_comm_index, local_index, global_index, isNotOrdered)
    @ccall libparmmg.PMMG_Set_ithFaceCommunicator_faces(parmesh::PMMG_pParMesh, ext_comm_index::Cint, local_index::Ptr{Cint}, global_index::Ptr{Cint}, isNotOrdered::Cint)::Cint
end

"""
    PMMG_Get_numberOfNodeCommunicators(parmesh, next_comm)

Get the number of node communicators (i.e. parallel node interfaces) seen by the current process.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `next_comm`: number of communicators
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_numberOfNodeCommunicators(PMMG_pParMesh parmesh, int *next_comm);
```
"""
function PMMG_Get_numberOfNodeCommunicators(parmesh, next_comm)
    @ccall libparmmg.PMMG_Get_numberOfNodeCommunicators(parmesh::PMMG_pParMesh, next_comm::Ptr{Cint})::Cint
end

"""
    PMMG_Get_numberOfFaceCommunicators(parmesh, next_comm)

Get the number of face communicators (i.e. parallel face interfaces) seen by the current process.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `next_comm`: number of communicators
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_numberOfFaceCommunicators(PMMG_pParMesh parmesh, int *next_comm);
```
"""
function PMMG_Get_numberOfFaceCommunicators(parmesh, next_comm)
    @ccall libparmmg.PMMG_Get_numberOfFaceCommunicators(parmesh::PMMG_pParMesh, next_comm::Ptr{Cint})::Cint
end

"""
    PMMG_Get_ithNodeCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)

Get size (number of entities) and color (rank of the outward process) of a given node communicator.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `color_out`: rank of the outward process
* `nitem`: number of entities in the communicator
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_ithNodeCommunicatorSize(PMMG_pParMesh parmesh, int ext_comm_index, int *color_out, int *nitem);
```
"""
function PMMG_Get_ithNodeCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)
    @ccall libparmmg.PMMG_Get_ithNodeCommunicatorSize(parmesh::PMMG_pParMesh, ext_comm_index::Cint, color_out::Ptr{Cint}, nitem::Ptr{Cint})::Cint
end

"""
    PMMG_Get_ithFaceCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)

Get size (number of entities) and color (rank of the outward process) of a given face communicator.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `color_out`: rank of the outward process
* `nitem`: number of entities in the communicator
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_ithFaceCommunicatorSize(PMMG_pParMesh parmesh, int ext_comm_index, int *color_out, int *nitem);
```
"""
function PMMG_Get_ithFaceCommunicatorSize(parmesh, ext_comm_index, color_out, nitem)
    @ccall libparmmg.PMMG_Get_ithFaceCommunicatorSize(parmesh::PMMG_pParMesh, ext_comm_index::Cint, color_out::Ptr{Cint}, nitem::Ptr{Cint})::Cint
end

"""
    PMMG_Get_NodeCommunicator_nodes(parmesh, local_index)

!!! warning

    Non callable from a fortran code as Fortran cannot assign a **int with differing allocations on each index. PMMG_Get_ithNodeCommunicator_nodes should be used instead.

Get the nodes on a parallel interface.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `local_index`: array of local mesh IDs of interface entities
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_NodeCommunicator_nodes(PMMG_pParMesh parmesh, int** local_index);
```
"""
function PMMG_Get_NodeCommunicator_nodes(parmesh, local_index)
    @ccall libparmmg.PMMG_Get_NodeCommunicator_nodes(parmesh::PMMG_pParMesh, local_index::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Get_ithNodeCommunicator_nodes(parmesh, ext_comm_index, local_index)

Get the nodes on a parallel interface for a given node communicator. To be used for Fortran users in place of PMMG_Get_NodeCommunicator_nodes.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `local_index`: array of local mesh IDs of specified interface entities
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_ithNodeCommunicator_nodes(PMMG_pParMesh parmesh, int ext_comm_index, int* local_index);
```
"""
function PMMG_Get_ithNodeCommunicator_nodes(parmesh, ext_comm_index, local_index)
    @ccall libparmmg.PMMG_Get_ithNodeCommunicator_nodes(parmesh::PMMG_pParMesh, ext_comm_index::Cint, local_index::Ptr{Cint})::Cint
end

"""
    PMMG_Get_FaceCommunicator_faces(parmesh, local_index)

Get the faces on a parallel interface.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ext_comm_index`: index of the communicator
* `local_index`: array of local mesh IDs of interface entities
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Get_FaceCommunicator_faces(PMMG_pParMesh parmesh, int** local_index);
```
"""
function PMMG_Get_FaceCommunicator_faces(parmesh, local_index)
    @ccall libparmmg.PMMG_Get_FaceCommunicator_faces(parmesh::PMMG_pParMesh, local_index::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Check_Set_NodeCommunicators(parmesh, ncomm, nitem, color, local_index)

Check the node communicators built through the "Set" functions against input data. It can be called only after a "dry run" of parmmg (i.e. a parallel library call performing 0 remeshing iterations).


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ncomm`: number of input communicators
* `nitem`: array of number of items in each communicator
* `color`: array of ranks of the outward processes
* `local_index`: array of input local mesh IDs of interface entities (for each interface)
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Check_Set_NodeCommunicators(PMMG_pParMesh parmesh,int ncomm,int* nitem, int* color, int** local_index);
```
"""
function PMMG_Check_Set_NodeCommunicators(parmesh, ncomm, nitem, color, local_index)
    @ccall libparmmg.PMMG_Check_Set_NodeCommunicators(parmesh::PMMG_pParMesh, ncomm::Cint, nitem::Ptr{Cint}, color::Ptr{Cint}, local_index::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Check_Set_FaceCommunicators(parmesh, ncomm, nitem, color, trianodes)

Check the face communicators built through the "Set" functions against input data. It can be called only after a "dry run" of parmmg (i.e. a parallel library call performing 0 remeshing iterations).


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ncomm`: number of input communicators
* `nitem`: array of number of items in each input communicator
* `color`: array of ranks of the outward processes
* `trianodes`: array (nt*3) of vertices of input interface triangles (for each interface)
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Check_Set_FaceCommunicators(PMMG_pParMesh parmesh,int ncomm,int* nitem, int* color, int** trianodes);
```
"""
function PMMG_Check_Set_FaceCommunicators(parmesh, ncomm, nitem, color, trianodes)
    @ccall libparmmg.PMMG_Check_Set_FaceCommunicators(parmesh::PMMG_pParMesh, ncomm::Cint, nitem::Ptr{Cint}, color::Ptr{Cint}, trianodes::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Check_Get_NodeCommunicators(parmesh, ncomm_in, nitem_in, color_in, local_index_in, ncomm_out, nitem_out, color_out, local_index_out)

Check the node communicators collected through the "Get" functions against input data. It can be called only after a "dry run" of parmmg (i.e. a parallel library call performing 0 remeshing iterations). Entities and interfaces need not be ordered.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ncomm_in`: number of input communicators
* `nitem_in`: array of number of items in each input communicator
* `color_in`: array of ranks of the outward processes
* `local_index_in`: array of input local mesh IDs of interface entities (for each interface)
* `ncomm_out`: number of output communicators
* `nitem_out`: array of number of items in each output communicator
* `color_out`: array of ranks of the outward processes
* `local_index_out`: array of output local mesh IDs of interface entities (for each interface)
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Check_Get_NodeCommunicators(PMMG_pParMesh parmesh, int ncomm_in,int* nitem_in, int* color_in, int** local_index_in, int ncomm_out,int* nitem_out, int* color_out, int** local_index_out);
```
"""
function PMMG_Check_Get_NodeCommunicators(parmesh, ncomm_in, nitem_in, color_in, local_index_in, ncomm_out, nitem_out, color_out, local_index_out)
    @ccall libparmmg.PMMG_Check_Get_NodeCommunicators(parmesh::PMMG_pParMesh, ncomm_in::Cint, nitem_in::Ptr{Cint}, color_in::Ptr{Cint}, local_index_in::Ptr{Ptr{Cint}}, ncomm_out::Cint, nitem_out::Ptr{Cint}, color_out::Ptr{Cint}, local_index_out::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Check_Get_FaceCommunicators(parmesh, ncomm_in, nitem_in, color_in, trianodes_in, ncomm_out, nitem_out, color_out, trianodes_out)

Check the face communicators collected through the "Get" functions against input data. It can be called only after a "dry run" of parmmg (i.e. a parallel library call performing 0 remeshing iterations). Entities and interfaces need not be ordered.


# Arguments
* `parmesh`: pointer toward the parmesh structure
* `ncomm_in`: number of input communicators
* `nitem_in`: array of number of items in each input communicator
* `color_in`: array of ranks of the outward processes
* `trianodes_in`: array (nt*3) of vertices of input interface triangles (for each interface)
* `ncomm_out`: number of output communicators
* `nitem_out`: array of number of items in each output communicator
* `color_out`: array of ranks of the outward processes
* `trianodes_out`: array (nt*3)of vertices of output interface triangles (for each interface)
# Returns
0 if failed, 1 otherwise.
### Prototype
```c
int PMMG_Check_Get_FaceCommunicators(PMMG_pParMesh parmesh, int ncomm_in,int* nitem_in, int* color_in, int** trianodes_in, int ncomm_out,int* nitem_out, int* color_out, int** trianodes_out);
```
"""
function PMMG_Check_Get_FaceCommunicators(parmesh, ncomm_in, nitem_in, color_in, trianodes_in, ncomm_out, nitem_out, color_out, trianodes_out)
    @ccall libparmmg.PMMG_Check_Get_FaceCommunicators(parmesh::PMMG_pParMesh, ncomm_in::Cint, nitem_in::Ptr{Cint}, color_in::Ptr{Cint}, trianodes_in::Ptr{Ptr{Cint}}, ncomm_out::Cint, nitem_out::Ptr{Cint}, color_out::Ptr{Cint}, trianodes_out::Ptr{Ptr{Cint}})::Cint
end

"""
    PMMG_Get_vertexGloNum(parmesh, idx_glob, owner)

Get global node numbering (starting from 1) and rank of the process owning the node.


# Arguments
* `parmesh`: pointer toward parmesh structure.
* `idx_glob`: pointer to the global node numbering.
* `owner`: pointer to the rank of the process owning the node.
# Returns
1 if success, 0 if fail.
### Prototype
```c
int PMMG_Get_vertexGloNum( PMMG_pParMesh parmesh, int *idx_glob, int *owner );
```
"""
function PMMG_Get_vertexGloNum(parmesh, idx_glob, owner)
    @ccall libparmmg.PMMG_Get_vertexGloNum(parmesh::PMMG_pParMesh, idx_glob::Ptr{Cint}, owner::Ptr{Cint})::Cint
end

"""
    PMMG_Get_verticesGloNum(parmesh, idx_glob, owner)

Get global nodes numbering (starting from 1) and ranks of processes owning each node.


# Arguments
* `parmesh`: pointer toward parmesh structure.
* `idx_glob`: array of global nodes numbering.
* `owner`: array of ranks of processes owning each node.
# Returns
1 if success, 0 if fail.
### Prototype
```c
int PMMG_Get_verticesGloNum( PMMG_pParMesh parmesh, int *idx_glob, int *owner );
```
"""
function PMMG_Get_verticesGloNum(parmesh, idx_glob, owner)
    @ccall libparmmg.PMMG_Get_verticesGloNum(parmesh::PMMG_pParMesh, idx_glob::Ptr{Cint}, owner::Ptr{Cint})::Cint
end

"""
    PMMG_Get_triangleGloNum(parmesh, idx_glob, owner)

Get global node numbering (starting from 1) and rank of the process owning the triangle. If of the triangle is simply a parallel face (but not a boundary), its owner will be negative.


# Arguments
* `parmesh`: pointer toward parmesh structure.
* `idx_glob`: pointer to the global triangle numbering.
* `owner`: pointer to the rank of the process owning the node.
# Returns
1 if success, 0 if fail.
### Prototype
```c
int PMMG_Get_triangleGloNum( PMMG_pParMesh parmesh, int *idx_glob, int *owner );
```
"""
function PMMG_Get_triangleGloNum(parmesh, idx_glob, owner)
    @ccall libparmmg.PMMG_Get_triangleGloNum(parmesh::PMMG_pParMesh, idx_glob::Ptr{Cint}, owner::Ptr{Cint})::Cint
end

"""
    PMMG_Get_trianglesGloNum(parmesh, idx_glob, owner)

Get global nodes numbering (starting from 1) and ranks of processes owning each node. If of the triangle is simply a parallel face (but not a boundary), its owner will be negative.


# Arguments
* `parmesh`: pointer toward parmesh structure.
* `idx_glob`: array of global nodes numbering.
* `owner`: array of ranks of processes owning each node.
# Returns
1 if success, 0 if fail.
### Prototype
```c
int PMMG_Get_trianglesGloNum( PMMG_pParMesh parmesh, int *idx_glob, int *owner );
```
"""
function PMMG_Get_trianglesGloNum(parmesh, idx_glob, owner)
    @ccall libparmmg.PMMG_Get_trianglesGloNum(parmesh::PMMG_pParMesh, idx_glob::Ptr{Cint}, owner::Ptr{Cint})::Cint
end

"""
    PMMG_Get_NodeCommunicator_owners(parmesh, owner, idx_glob, nunique, ntot)

Create global IDs for nodes on parallel interfaces.


# Arguments
* `parmesh`: pointer toward parmesh structure
* `owner`: IDs of the process owning each interface node
* `idx_glob`: global IDs of interface nodes
* `nunique`: nb of non-redundant interface nodes on current rank
* `ntot`: totat nb of non-redundant interface nodes
### Prototype
```c
int PMMG_Get_NodeCommunicator_owners(PMMG_pParMesh parmesh,int **owner,int **idx_glob,int *nunique,int *ntot);
```
"""
function PMMG_Get_NodeCommunicator_owners(parmesh, owner, idx_glob, nunique, ntot)
    @ccall libparmmg.PMMG_Get_NodeCommunicator_owners(parmesh::PMMG_pParMesh, owner::Ptr{Ptr{Cint}}, idx_glob::Ptr{Ptr{Cint}}, nunique::Ptr{Cint}, ntot::Ptr{Cint})::Cint
end

"""
    PMMG_Get_FaceCommunicator_owners(parmesh, owner, idx_glob, nunique, ntot)

Create global IDs for triangles on parallel interfaces.


# Arguments
* `parmesh`: pointer toward parmesh structure
* `owner`: IDs of the process owning each interface triangle
* `idx_glob`: global IDs of interface triangles
* `nunique`: nb of non-redundant interface triangles on current rank
* `ntot`: totat nb of non-redundant interface triangles
### Prototype
```c
int PMMG_Get_FaceCommunicator_owners(PMMG_pParMesh parmesh,int **owner,int **idx_glob,int *nunique,int *ntot);
```
"""
function PMMG_Get_FaceCommunicator_owners(parmesh, owner, idx_glob, nunique, ntot)
    @ccall libparmmg.PMMG_Get_FaceCommunicator_owners(parmesh::PMMG_pParMesh, owner::Ptr{Ptr{Cint}}, idx_glob::Ptr{Ptr{Cint}}, nunique::Ptr{Cint}, ntot::Ptr{Cint})::Cint
end

"""
    PMMG_printCommunicator(parmesh, filename)

Print parallel communicator in ASCII format.

\\remark Mostly for debug purposes.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `filename`: file name (if null, print on stdout).
# Returns
0 if fail, 1 otherwise
### Prototype
```c
int PMMG_printCommunicator( PMMG_pParMesh parmesh,const char *filename );
```
"""
function PMMG_printCommunicator(parmesh, filename)
    @ccall libparmmg.PMMG_printCommunicator(parmesh::PMMG_pParMesh, filename::Cstring)::Cint
end

"""
    PMMG_Get_tetFromTria(parmesh, ktri, ktet, iface)

Fill *ktet* by the indice of a tetra to which belong a boundary triangle and *iface* by the indice of the triangle in the tetra.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `ktri`: index of the boundary triangle.
* `ktet`: pointer toward an integer that will contains the tetra index.
* `iface`: pointer toward the triangle in *ktet*.
# Returns
0 if fail, 1 otherwise
### Prototype
```c
int PMMG_Get_tetFromTria(PMMG_pParMesh parmesh, int ktri, int *ktet, int *iface);
```
"""
function PMMG_Get_tetFromTria(parmesh, ktri, ktet, iface)
    @ccall libparmmg.PMMG_Get_tetFromTria(parmesh::PMMG_pParMesh, ktri::Cint, ktet::Ptr{Cint}, iface::Ptr{Cint})::Cint
end

"""
    PMMG_Get_tetsFromTria(parmesh, ktri, ktet, iface)

Fill *ktet* by the indices of the tetra to which belong a boundary triangle and *iface* by the indices of the faces of the tetras that correspond to the triangle. Fill ktet[1] and iface[1] by 0 if the triangle belongs to 1 tetra only.


# Arguments
* `parmesh`: pointer toward the parmesh structure.
* `ktri`: index of the boundary triangle.
* `ktet`: array of size 2 that will contain the indices of the tetra (filled by the function).
* `iface`: pointer toward an array of size 2 that will contains the indices of the faces of the tetras *ktet*[i] that corresponds to the boundary tria *ktri*.
# Returns
0 if fail, 1 otherwise
### Prototype
```c
int PMMG_Get_tetsFromTria(PMMG_pParMesh parmesh, int ktri, int ktet[2], int iface[2]);
```
"""
function PMMG_Get_tetsFromTria(parmesh, ktri, ktet, iface)
    @ccall libparmmg.PMMG_Get_tetsFromTria(parmesh::PMMG_pParMesh, ktri::Cint, ktet::Ptr{Cint}, iface::Ptr{Cint})::Cint
end

"""
    PMMG_IO_entities

` PMMG_IO_entities`

Type of mesh entities that are saved in/loaded from HDF5 files.
"""
const PMMG_IO_entities = UInt32
const PMMG_IO_Vertex = 0 % UInt32
const PMMG_IO_Edge = 1 % UInt32
const PMMG_IO_Tria = 2 % UInt32
const PMMG_IO_Quad = 3 % UInt32
const PMMG_IO_Tetra = 4 % UInt32
const PMMG_IO_Prism = 5 % UInt32
const PMMG_IO_Corner = 6 % UInt32
const PMMG_IO_RequiredVertex = 7 % UInt32
const PMMG_IO_ParallelVertex = 8 % UInt32
const PMMG_IO_Ridge = 9 % UInt32
const PMMG_IO_RequiredEdge = 10 % UInt32
const PMMG_IO_ParallelEdge = 11 % UInt32
const PMMG_IO_RequiredTria = 12 % UInt32
const PMMG_IO_ParallelTria = 13 % UInt32
const PMMG_IO_RequiredQuad = 14 % UInt32
const PMMG_IO_ParallelQuad = 15 % UInt32
const PMMG_IO_RequiredTetra = 16 % UInt32
const PMMG_IO_ParallelTetra = 17 % UInt32
const PMMG_IO_Normal = 18 % UInt32
const PMMG_IO_Tangent = 19 % UInt32
const PMMG_IO_ENTITIES_size = 20 % UInt32
const PMMG_IO_Required = 21 % UInt32
const PMMG_IO_Parallel = 22 % UInt32

const PMMG_VERSION_RELEASE = "1.5.0"

const PMMG_VERSION_MAJOR = "1"

const PMMG_VERSION_MINOR = "5"

const PMMG_VERSION_PATCH = "0"

const PMMG_RELEASE_DATE = "Nov. 01, 2024"

const PMMG_COPYRIGHT = "Copyright (c) Bx INP/INRIA, 2016-"

const PMMG_SUCCESS = 0

const PMMG_LOWFAILURE = 1

const PMMG_STRONGFAILURE = 2

const PMMG_FAILURE = 4

const PMMG_TMPFAILURE = PMMG_STRONGFAILURE

const PMMG_ARG_start = 1

const PMMG_ARG_ppParMesh = 2

const PMMG_ARG_pMesh = 3

const PMMG_ARG_pMet = 4

const PMMG_ARG_pSols = 5

const PMMG_ARG_pDisp = 6

const PMMG_ARG_pLs = 7

const PMMG_ARG_ngroups = 8

const PMMG_ARG_MPIComm = 9

const PMMG_ARG_dim = 10

const PMMG_ARG_end = 11

const PMMG_REDISTRIBUTION_graph_balancing = 0

const PMMG_REDISTRIBUTION_ifc_displacement = 1

const PMMG_REDISTRIBUTION_mode = PMMG_REDISTRIBUTION_ifc_displacement

const PMMG_LOADBALANCING_metis = 1

const PMMG_LOADBALANCING_parmetis = 2

const PMMG_APIDISTRIB_faces = 0

const PMMG_APIDISTRIB_nodes = 1

const PMMG_UNSET = -1

const PMMG_ON = 1

const PMMG_OFF = 0

const PMMG_GAP = 0.2

# exports
const PREFIXES = ["PMMG_"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

