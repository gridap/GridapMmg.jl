# Opaque handle to the parallel mesh structure. Its fields are internal to
# ParMmg: the API only passes pointers around.
const PMMG_pParMesh = Ptr{Cvoid}

# The C type of MPI communicators depends on the MPI implementation (an `int`
# for MPICH, a pointer for Open MPI). MPI.jl knows the one in use: `libparmmg`
# must be built against that same MPI library.
const MPI_Comm = MPI.API.MPI_Comm
