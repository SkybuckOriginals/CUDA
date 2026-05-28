unit unit_cuda_driver_api_version_016;

// =======================
// === CUDA Driver API ===
// =======================

	// This unit describes the low-level CUDA driver application programming
	// interface.
{

CUDA 4.0 Driver API

version 0.01 created on 12 june 2011 by Skybuck Flying

Translated from C/C++ to Pascal/Delphi XE.

(Source code uses 4 "virtual/visual/fake" spaces per tab character)

Todo (done in 0.02): add loading code ;) :)
Todo (done in 0.02): perhaps also check conditional compilation directives and make them work.
(though this is not really needed... I think... getprocaddress will just return nil
for non existing functions and user should check that... but I guess such conditional
compilation could help with testing such things but ok, that's not really what it's ment for
this unit... but ok.)

}

{

version 0.02 created on 13 and 14 june 2011 by Skybuck Flying

+ Conditionals added
+ Loading coded added
+ Nice class/object wrappers added, still need to implement more ;)


}

interface

// Minimum Enumeration Size of 4 bytes required for C/C++ NVCUDA.DLL driver api library.
{$MINENUMSIZE 4}

const
	uCudaDriverAPILibraryName = 'nvcuda.dll';

var
	uCudaDriverAPILibraryLoaded : boolean;

// =======================
// === CUDA Data types ===
// =======================

//
// This section describes the data types used by the CUDA driver.
//

// CUDA Conditional Compilation Version
const
	__CUDA_API_VERSION = 4000;

type
	size_t = NativeUInt;
	float = single;

//
// CUDA API version number
//
const
	CUDA_VERSION = 4000; // 4.0

type
	CUdeviceptr = NativeUInt;				// CUDA device pointer

	CUdevice = integer;					// CUDA device
	CUcontext = pointer;				// CUDA context
	CUmodule = pointer;					// CUDA module
	CUfunction = pointer;				// CUDA function
	CUarray = pointer;					// CUDA array
	CUtexref = pointer;					// CUDA texture reference
	CUsurfref = pointer;				// CUDA surface reference
	CUevent = pointer;					// CUDA event
	CUstream = pointer;					// CUDA stream
	CUgraphicsResource = pointer;		// CUDA graphics interop resource
	CUgraphicsResourceArray = array[0..(MaxInt div SizeOf(CUgraphicsResource))-1] of CUgraphicsResource;
	CUgraphicsResourceArrayPointer = ^CUgraphicsResourceArray;

	CUuuid = array[0..15] of byte;		// CUDA definition of UUID

	// Skybuck: extra handy types for cuLaunchKernel:
	CUKernelParam = pointer;
	CUKernelParamArray = array[0..(MaxInt div SizeOf(CUKernelParam))-1] of CUKernelParam;
	CUKernelParamArrayPointer = ^CUKernelParamArray;

//
// Context creation flags
//
	CUctx_flags_enum =
	(
		CU_CTX_SCHED_AUTO          = $00, // Automatic scheduling
		CU_CTX_SCHED_SPIN          = $01, // Set spin as default scheduling
		CU_CTX_SCHED_YIELD         = $02, // Set yield as default scheduling
		CU_CTX_SCHED_BLOCKING_SYNC = $04, // Set blocking synchronization as default scheduling
		CU_CTX_BLOCKING_SYNC       = $04, // Set blocking synchronization as default scheduling \deprecated
		CU_CTX_SCHED_MASK          = $07,
		CU_CTX_MAP_HOST            = $08, // Support mapped pinned allocations
		CU_CTX_LMEM_RESIZE_TO_MAX  = $10, // Keep local memory allocation after launch
		CU_CTX_FLAGS_MASK          = $1f
	);
	CUctx_flags = CUctx_flags_enum;

//
// Event creation flags
//
	CUevent_flags_enum =
	(
		CU_EVENT_DEFAULT        = 0, // Default event flag
		CU_EVENT_BLOCKING_SYNC  = 1, // Event uses blocking synchronization
		CU_EVENT_DISABLE_TIMING = 2  // Event will not record timing data
	);
	CUevent_flags = CUevent_flags_enum;

//
// Array formats
//
	CUarray_format_enum =
	(
		CU_AD_FORMAT_UNSIGNED_INT8  = $01, // Unsigned 8-bit integers
		CU_AD_FORMAT_UNSIGNED_INT16 = $02, // Unsigned 16-bit integers
		CU_AD_FORMAT_UNSIGNED_INT32 = $03, // Unsigned 32-bit integers
		CU_AD_FORMAT_SIGNED_INT8    = $08, // Signed 8-bit integers
		CU_AD_FORMAT_SIGNED_INT16   = $09, // Signed 16-bit integers
		CU_AD_FORMAT_SIGNED_INT32   = $0a, // Signed 32-bit integers
		CU_AD_FORMAT_HALF           = $10, // 16-bit floating point
		CU_AD_FORMAT_FLOAT          = $20  // 32-bit floating point
	);
	CUarray_format = CUarray_format_enum;

//
// Texture reference addressing modes
//
	CUaddress_mode_enum =
	(
		CU_TR_ADDRESS_MODE_WRAP   = 0, // Wrapping address mode
		CU_TR_ADDRESS_MODE_CLAMP  = 1, // Clamp to edge address mode
		CU_TR_ADDRESS_MODE_MIRROR = 2, // Mirror address mode
		CU_TR_ADDRESS_MODE_BORDER = 3  // Border address mode
	);
	CUaddress_mode = CUaddress_mode_enum;

//
// Texture reference filtering modes
//
	CUfilter_mode_enum =
	(
		CU_TR_FILTER_MODE_POINT  = 0, // Point filter mode
		CU_TR_FILTER_MODE_LINEAR = 1  // Linear filter mode
	);
	CUfilter_mode = CUfilter_mode_enum;

//
// Device properties
//
	CUdevice_attribute_enum =
	(
		CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_BLOCK = 1,              // Maximum number of threads per block
		CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_X = 2,                    // Maximum block dimension X
		CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Y = 3,                    // Maximum block dimension Y
		CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Z = 4,                    // Maximum block dimension Z
		CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_X = 5,                     // Maximum grid dimension X
		CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Y = 6,                     // Maximum grid dimension Y
		CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Z = 7,                     // Maximum grid dimension Z
		CU_DEVICE_ATTRIBUTE_MAX_SHARED_MEMORY_PER_BLOCK = 8,        // Maximum shared memory available per block in bytes
		CU_DEVICE_ATTRIBUTE_SHARED_MEMORY_PER_BLOCK = 8,            // Deprecated, use CU_DEVICE_ATTRIBUTE_MAX_SHARED_MEMORY_PER_BLOCK
		CU_DEVICE_ATTRIBUTE_TOTAL_CONSTANT_MEMORY = 9,              // Memory available on device for __constant__ variables in a CUDA C kernel in bytes
		CU_DEVICE_ATTRIBUTE_WARP_SIZE = 10,                         // Warp size in threads
		CU_DEVICE_ATTRIBUTE_MAX_PITCH = 11,                         // Maximum pitch in bytes allowed by memory copies
		CU_DEVICE_ATTRIBUTE_MAX_REGISTERS_PER_BLOCK = 12,           // Maximum number of 32-bit registers available per block
		CU_DEVICE_ATTRIBUTE_REGISTERS_PER_BLOCK = 12,               // Deprecated, use CU_DEVICE_ATTRIBUTE_MAX_REGISTERS_PER_BLOCK
		CU_DEVICE_ATTRIBUTE_CLOCK_RATE = 13,                        // Peak clock frequency in kilohertz
		CU_DEVICE_ATTRIBUTE_TEXTURE_ALIGNMENT = 14,                 // Alignment requirement for textures
		CU_DEVICE_ATTRIBUTE_GPU_OVERLAP = 15,                       // Device can possibly copy memory and execute a kernel concurrently. Deprecated. Use instead CU_DEVICE_ATTRIBUTE_ASYNC_ENGINE_COUNT.
		CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT = 16,              // Number of multiprocessors on device
		CU_DEVICE_ATTRIBUTE_KERNEL_EXEC_TIMEOUT = 17,               // Specifies whether there is a run time limit on kernels
		CU_DEVICE_ATTRIBUTE_INTEGRATED = 18,                        // Device is integrated with host memory
		CU_DEVICE_ATTRIBUTE_CAN_MAP_HOST_MEMORY = 19,               // Device can map host memory into CUDA address space
		CU_DEVICE_ATTRIBUTE_COMPUTE_MODE = 20,                      // Compute mode (See CUcomputemode for details)
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_WIDTH = 21,           // Maximum 1D texture width
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_WIDTH = 22,           // Maximum 2D texture width
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_HEIGHT = 23,          // Maximum 2D texture height
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_WIDTH = 24,           // Maximum 3D texture width
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_HEIGHT = 25,          // Maximum 3D texture height
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_DEPTH = 26,           // Maximum 3D texture depth
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_WIDTH = 27,   // Maximum 2D layered texture width
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_HEIGHT = 28,  // Maximum 2D layered texture height
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_LAYERS = 29,  // Maximum layers in a 2D layered texture
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_WIDTH = 27,     // Deprecated, use CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_WIDTH
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_HEIGHT = 28,    // Deprecated, use CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_HEIGHT
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_NUMSLICES = 29, // Deprecated, use CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_LAYERS
		CU_DEVICE_ATTRIBUTE_SURFACE_ALIGNMENT = 30,                 // Alignment requirement for surfaces
		CU_DEVICE_ATTRIBUTE_CONCURRENT_KERNELS = 31,                // Device can possibly execute multiple kernels concurrently
		CU_DEVICE_ATTRIBUTE_ECC_ENABLED = 32,                       // Device has ECC support enabled
		CU_DEVICE_ATTRIBUTE_PCI_BUS_ID = 33,                        // PCI bus ID of the device
		CU_DEVICE_ATTRIBUTE_PCI_DEVICE_ID = 34,                     // PCI device ID of the device
		CU_DEVICE_ATTRIBUTE_TCC_DRIVER = 35,                        // Device is using TCC driver model
		CU_DEVICE_ATTRIBUTE_MEMORY_CLOCK_RATE = 36,                 // Peak memory clock frequency in kilohertz
		CU_DEVICE_ATTRIBUTE_GLOBAL_MEMORY_BUS_WIDTH = 37,           // Global memory bus width in bits
		CU_DEVICE_ATTRIBUTE_L2_CACHE_SIZE = 38,                     // Size of L2 cache in bytes
		CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_MULTIPROCESSOR = 39,    // Maximum resident threads per multiprocessor
		CU_DEVICE_ATTRIBUTE_ASYNC_ENGINE_COUNT = 40,                // Number of asynchronous engines
		CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING = 41,                // Device shares a unified address space with the host
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_WIDTH = 42,   // Maximum 1D layered texture width
		CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_LAYERS = 43,  // Maximum layers in a 1D layered texture
		CU_DEVICE_ATTRIBUTE_PCI_DOMAIN_ID = 50                      // PCI domain ID of the device
	);
	CUdevice_attribute = CUdevice_attribute_enum;

//
// Legacy device properties
//
	CUdevprop_st = record
		maxThreadsPerBlock : integer;				// Maximum number of threads per block
		maxThreadsDim : array [0..2] of integer;	// Maximum size of each dimension of a block
		maxGridSize : array[0..2] of integer;		// Maximum size of each dimension of a grid
		sharedMemPerBlock : integer;				// Shared memory available per block in bytes
		totalConstantMemory : integer;				// Constant memory available on device in bytes
		SIMDWidth : integer;						// Warp size in threads
		memPitch : integer;							// Maximum pitch in bytes allowed by memory copies
		regsPerBlock : integer;						// 32-bit registers available per block
		clockRate : integer;						// Clock frequency in kilohertz
		textureAlign : integer;						// Alignment requirement for textures
	end;
	CUdevprop = CUdevprop_st;

//
// Pointer information
//
	CUpointer_attribute_enum =
	(
		CU_POINTER_ATTRIBUTE_CONTEXT = 1,        // The CUcontext on which a pointer was allocated or registered
		CU_POINTER_ATTRIBUTE_MEMORY_TYPE = 2,    // The CUmemorytype describing the physical location of a pointer
		CU_POINTER_ATTRIBUTE_DEVICE_POINTER = 3, // The address at which a pointer's memory may be accessed on the device
		CU_POINTER_ATTRIBUTE_HOST_POINTER = 4    // The address at which a pointer's memory may be accessed on the host
	);
	CUpointer_attribute = CUpointer_attribute_enum;

//
// Function properties
//
	CUfunction_attribute_enum =
	(
		//
		// The maximum number of threads per block, beyond which a launch of the
		// function would fail. This number depends on both the function and the
		// device on which the function is currently loaded.
		//
		CU_FUNC_ATTRIBUTE_MAX_THREADS_PER_BLOCK = 0,

		//
		// The size in bytes of statically-allocated shared memory required by
		// this function. This does not include dynamically-allocated shared
		// memory requested by the user at runtime.
		//
		CU_FUNC_ATTRIBUTE_SHARED_SIZE_BYTES = 1,

		//
		// The size in bytes of user-allocated constant memory required by this
		// function.
		//
		CU_FUNC_ATTRIBUTE_CONST_SIZE_BYTES = 2,

		//
		// The size in bytes of local memory used by each thread of this function.
		//
		CU_FUNC_ATTRIBUTE_LOCAL_SIZE_BYTES = 3,

		//
		// The number of registers used by each thread of this function.
		//
		CU_FUNC_ATTRIBUTE_NUM_REGS = 4,

		//
		// The PTX virtual architecture version for which the function was
		// compiled. This value is the major PTX version// 10 + the minor PTX
		// version, so a PTX version 1.3 function would return the value 13.
		// Note that this may return the undefined value of 0 for cubins
		// compiled prior to CUDA 3.0.
		//
		CU_FUNC_ATTRIBUTE_PTX_VERSION = 5,

		//
		// The binary architecture version for which the function was compiled.
		// This value is the major binary version// 10 + the minor binary version,
		// so a binary version 1.3 function would return the value 13. Note that
		// this will return a value of 10 for legacy cubins that do not have a
		// properly-encoded binary architecture version.
		//
		CU_FUNC_ATTRIBUTE_BINARY_VERSION = 6,

		CU_FUNC_ATTRIBUTE_MAX
	);
	CUfunction_attribute = CUfunction_attribute_enum;

//
// Function cache configurations
//
	CUfunc_cache_enum =
	(
		CU_FUNC_CACHE_PREFER_NONE    = $00, // no preference for shared memory or L1 (default)
		CU_FUNC_CACHE_PREFER_SHARED  = $01, // prefer larger shared memory and smaller L1 cache
		CU_FUNC_CACHE_PREFER_L1      = $02  // prefer larger L1 cache and smaller shared memory
	);
	CUfunc_cache = CUfunc_cache_enum;

//
// Memory types
//
	CUmemorytype_enum =
	(
		CU_MEMORYTYPE_HOST    = $01,    // Host memory
		CU_MEMORYTYPE_DEVICE  = $02,    // Device memory
		CU_MEMORYTYPE_ARRAY   = $03,    // Array memory
		CU_MEMORYTYPE_UNIFIED = $04     // Unified device or host memory
	);
	CUmemorytype = CUmemorytype_enum;

//
// Compute Modes
//
	CUcomputemode_enum =
	(
		CU_COMPUTEMODE_DEFAULT 			 = 0, // Default compute mode (Multiple contexts allowed per device)
		CU_COMPUTEMODE_EXCLUSIVE         = 1, // Compute-exclusive-thread mode (Only one context used by a single thread can be present on this device at a time)
		CU_COMPUTEMODE_PROHIBITED        = 2, // Compute-prohibited mode (No contexts can be created on this device at this time)
		CU_COMPUTEMODE_EXCLUSIVE_PROCESS = 3  // Compute-exclusive-process mode (Only one context used by a single process can be present on this device at a time)
	);
	CUcomputemode = CUcomputemode_enum;

//
// Online compiler options
//
	CUjit_option_enum =
	(
		//
		// Max number of registers that a thread may use.
		// Option type: unsigned int
		//
		CU_JIT_MAX_REGISTERS = 0,

		//
		// IN: Specifies minimum number of threads per block to target compilation
		// for
		// OUT: Returns the number of threads the compiler actually targeted.
		// This restricts the resource utilization fo the compiler (e.g. max
		// registers) such that a block with the given number of threads should be
		// able to launch based on register limitations. Note, this option does not
		// currently take into account any other resource limitations, such as
		// shared memory utilization.
		// Option type: unsigned int
		//
		CU_JIT_THREADS_PER_BLOCK,

		//
		// Returns a float value in the option of the wall clock time, in
		// milliseconds, spent creating the cubin
		// Option type: float
		//
		CU_JIT_WALL_TIME,

		//
		// Pointer to a buffer in which to print any log messsages from PTXAS
		// that are informational in nature (the buffer size is specified via
		// option CU_JIT_INFO_LOG_BUFFER_SIZE_BYTES)
		// Option type: char*
		//
		CU_JIT_INFO_LOG_BUFFER,

		//
		// IN: Log buffer size in bytes.  Log messages will be capped at this size
		// (including null terminator)
		// OUT: Amount of log buffer filled with messages
		// Option type: unsigned int
		//
		CU_JIT_INFO_LOG_BUFFER_SIZE_BYTES,

		//
		// Pointer to a buffer in which to print any log messages from PTXAS that
		// reflect errors (the buffer size is specified via option
		// CU_JIT_ERROR_LOG_BUFFER_SIZE_BYTES)
		// Option type: char*
		//
		CU_JIT_ERROR_LOG_BUFFER,

		//
		// IN: Log buffer size in bytes.  Log messages will be capped at this size
		// (including null terminator)
		// OUT: Amount of log buffer filled with messages
		// Option type: unsigned int
		//
		CU_JIT_ERROR_LOG_BUFFER_SIZE_BYTES,

		//
		// Level of optimizations to apply to generated code (0 - 4), with 4
		// being the default and highest level of optimizations.
		// Option type: unsigned int
		//
		CU_JIT_OPTIMIZATION_LEVEL,

		//
		// No option value required. Determines the target based on the current
		// attached context (default)
		// Option type: No option value needed
		//
		CU_JIT_TARGET_FROM_CUCONTEXT,

		//
		// Target is chosen based on supplied CUjit_target_enum.
		// Option type: unsigned int for enumerated type CUjit_target_enum
		//
		CU_JIT_TARGET,

		//
		// Specifies choice of fallback strategy if matching cubin is not found.
		// Choice is based on supplied CUjit_fallback_enum.
		// Option type: unsigned int for enumerated type CUjit_fallback_enum
		//
		CU_JIT_FALLBACK_STRATEGY

	);
	CUjit_option = CUjit_option_enum;
	CUjit_option_array = array[0..(MaxInt div SizeOf(CUjit_option_enum))-1] of CUjit_option;
	CUjit_option_array_pointer = ^CUjit_option_array;

	CUjit_option_value = pointer;
	CUjit_option_value_array = array[0..(MaxInt div SizeOf(CUjit_option_value))-1] of CUjit_option_value;
	CUjit_option_value_array_pointer = ^CUjit_option_value_array;

//
// Online compilation targets
//
	CUjit_target_enum =
	(
		CU_TARGET_COMPUTE_10 = 0,   // Compute device class 1.0
		CU_TARGET_COMPUTE_11,       // Compute device class 1.1
		CU_TARGET_COMPUTE_12,       // Compute device class 1.2
		CU_TARGET_COMPUTE_13,       // Compute device class 1.3
		CU_TARGET_COMPUTE_20,       // Compute device class 2.0
		CU_TARGET_COMPUTE_21        // Compute device class 2.1
	);
	CUjit_target = CUjit_target_enum;

//
// Cubin matching fallback strategies
//
	CUjit_fallback_enum =
	(
		CU_PREFER_PTX = 0,  // Prefer to compile ptx
		CU_PREFER_BINARY    // Prefer to fall back to compatible binary code
	);
	CUjit_fallback = CUjit_fallback_enum;

//
// Flags to register a graphics resource
//
	CUgraphicsRegisterFlags_enum =
	(
		CU_GRAPHICS_REGISTER_FLAGS_NONE          = $00,
		CU_GRAPHICS_REGISTER_FLAGS_READ_ONLY     = $01,
		CU_GRAPHICS_REGISTER_FLAGS_WRITE_DISCARD = $02,
		CU_GRAPHICS_REGISTER_FLAGS_SURFACE_LDST  = $04
	);
	CUgraphicsRegisterFlags = CUgraphicsRegisterFlags_enum;

//
// Flags for mapping and unmapping interop resources
//
	CUgraphicsMapResourceFlags_enum =
	(
		CU_GRAPHICS_MAP_RESOURCE_FLAGS_NONE          = $00,
		CU_GRAPHICS_MAP_RESOURCE_FLAGS_READ_ONLY     = $01,
		CU_GRAPHICS_MAP_RESOURCE_FLAGS_WRITE_DISCARD = $02
	);
	CUgraphicsMapResourceFlags = CUgraphicsMapResourceFlags_enum;

//
// Array indices for cube faces
//
	CUarray_cubemap_face_enum =
	(
		CU_CUBEMAP_FACE_POSITIVE_X  = $00, // Positive X face of cubemap
		CU_CUBEMAP_FACE_NEGATIVE_X  = $01, // Negative X face of cubemap
		CU_CUBEMAP_FACE_POSITIVE_Y  = $02, // Positive Y face of cubemap
		CU_CUBEMAP_FACE_NEGATIVE_Y  = $03, // Negative Y face of cubemap
		CU_CUBEMAP_FACE_POSITIVE_Z  = $04, // Positive Z face of cubemap
		CU_CUBEMAP_FACE_NEGATIVE_Z  = $05  // Negative Z face of cubemap
	);
	CUarray_cubemap_face = CUarray_cubemap_face_enum;

//
// Limits
//
	CUlimit_enum =
	(
		CU_LIMIT_STACK_SIZE        = $00, // GPU thread stack size
		CU_LIMIT_PRINTF_FIFO_SIZE  = $01, // GPU printf FIFO size
		CU_LIMIT_MALLOC_HEAP_SIZE  = $02  // GPU malloc heap size
	);
	CUlimit = CUlimit_enum;

//
// Error codes
//
	cudaError_enum =
	(
		//
		// The API call returned with no errors. In the case of query calls, this
		// can also mean that the operation being queried is complete (see
		// cuEventQuery() and cuStreamQuery()).
		//
		CUDA_SUCCESS                              = 0,

		//
		// This indicates that one or more of the parameters passed to the API call
		// is not within an acceptable range of values.
		//
		CUDA_ERROR_INVALID_VALUE                  = 1,

		//
		// The API call failed because it was unable to allocate enough memory to
		// perform the requested operation.
		//
		CUDA_ERROR_OUT_OF_MEMORY                  = 2,

		//
		// This indicates that the CUDA driver has not been initialized with
		// cuInit() or that initialization has failed.
		//
		CUDA_ERROR_NOT_INITIALIZED                = 3,

		//
		// This indicates that the CUDA driver is in the process of shutting down.
		//
		CUDA_ERROR_DEINITIALIZED                  = 4,

		//
		// This indicates profiling APIs are called while application is running
		// in visual profiler mode.
		//
		CUDA_ERROR_PROFILER_DISABLED			  = 5,

		//
		// This indicates profiling has not been initialized for this context.
		// Call cuProfilerInitialize() to resolve this.
		//
		CUDA_ERROR_PROFILER_NOT_INITIALIZED       = 6,

		//
		// This indicates profiler has already been started and probably
		// cuProfilerStart() is incorrectly called.
		//
		CUDA_ERROR_PROFILER_ALREADY_STARTED       = 7,

		//
		// This indicates profiler has already been stopped and probably
		// cuProfilerStop() is incorrectly called.
		//
		CUDA_ERROR_PROFILER_ALREADY_STOPPED       = 8,

		//
		// This indicates that no CUDA-capable devices were detected by the installed
		// CUDA driver.
		//
		CUDA_ERROR_NO_DEVICE                      = 100,

		//
		// This indicates that the device ordinal supplied by the user does not
		// correspond to a valid CUDA device.
		//
		CUDA_ERROR_INVALID_DEVICE                 = 101,

		//
		// This indicates that the device kernel image is invalid. This can also
		// indicate an invalid CUDA module.
		//
		CUDA_ERROR_INVALID_IMAGE                  = 200,

		//
		// This most frequently indicates that there is no context bound to the
		// current thread. This can also be returned if the context passed to an
		// API call is not a valid handle (such as a context that has had
		// cuCtxDestroy() invoked on it). This can also be returned if a user
		// mixes different API versions (i.e. 3010 context with 3020 API calls).
		// See cuCtxGetApiVersion() for more details.
		//
		CUDA_ERROR_INVALID_CONTEXT                = 201,

		//
		// This indicated that the context being supplied as a parameter to the
		// API call was already the active context.
		// \deprecated
		// This error return is deprecated as of CUDA 3.2. It is no longer an
		// error to attempt to push the active context via cuCtxPushCurrent().
		//
		CUDA_ERROR_CONTEXT_ALREADY_CURRENT        = 202,

		//
		// This indicates that a map or register operation has failed.
		//
		CUDA_ERROR_MAP_FAILED                     = 205,

		//
		// This indicates that an unmap or unregister operation has failed.
		//
		CUDA_ERROR_UNMAP_FAILED                   = 206,

		//
		// This indicates that the specified array is currently mapped and thus
		// cannot be destroyed.
		//
		CUDA_ERROR_ARRAY_IS_MAPPED                = 207,

		//
		// This indicates that the resource is already mapped.
		//
		CUDA_ERROR_ALREADY_MAPPED                 = 208,

		//
		// This indicates that there is no kernel image available that is suitable
		// for the device. This can occur when a user specifies code generation
		// options for a particular CUDA source file that do not include the
		// corresponding device configuration.
		//
		CUDA_ERROR_NO_BINARY_FOR_GPU              = 209,

		//
		// This indicates that a resource has already been acquired.
		//
		CUDA_ERROR_ALREADY_ACQUIRED               = 210,

		//
		// This indicates that a resource is not mapped.
		//
		CUDA_ERROR_NOT_MAPPED                     = 211,

		//
		// This indicates that a mapped resource is not available for access as an
		// array.
		//
		CUDA_ERROR_NOT_MAPPED_AS_ARRAY            = 212,

		//
		// This indicates that a mapped resource is not available for access as a
		// pointer.
		//
		CUDA_ERROR_NOT_MAPPED_AS_POINTER          = 213,

		//
		// This indicates that an uncorrectable ECC error was detected during
		// execution.
		//
		CUDA_ERROR_ECC_UNCORRECTABLE              = 214,

		//
		// This indicates that the CUlimit passed to the API call is not
		// supported by the active device.
		//
		CUDA_ERROR_UNSUPPORTED_LIMIT              = 215,

		//
		// This indicates that the CUcontext passed to the API call can
		// only be bound to a single CPU thread at a time but is already
		// bound to a CPU thread.
		//
		CUDA_ERROR_CONTEXT_ALREADY_IN_USE         = 216,

		//
		// This indicates that the device kernel source is invalid.
		//
		CUDA_ERROR_INVALID_SOURCE                 = 300,

		//
		// This indicates that the file specified was not found.
		//
	   CUDA_ERROR_FILE_NOT_FOUND                 = 301,

		//
		// This indicates that a link to a shared object failed to resolve.
		//
		CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND = 302,

		//
		// This indicates that initialization of a shared object failed.
		//
		CUDA_ERROR_SHARED_OBJECT_INIT_FAILED      = 303,

		//
		// This indicates that an OS call failed.
		//
		CUDA_ERROR_OPERATING_SYSTEM               = 304,

		//
		// This indicates that a resource handle passed to the API call was not
		// valid. Resource handles are opaque types like CUstream and CUevent.
		//
		CUDA_ERROR_INVALID_HANDLE                 = 400,

		//
		// This indicates that a named symbol was not found. Examples of symbols
		// are global/constant variable names, texture names, and surface names.
		//
		CUDA_ERROR_NOT_FOUND                      = 500,

		//
		// This indicates that asynchronous operations issued previously have not
		// completed yet. This result is not actually an error, but must be indicated
		// differently than CUDA_SUCCESS (which indicates completion). Calls that
		// may return this value include cuEventQuery() and cuStreamQuery().
		//
		CUDA_ERROR_NOT_READY                      = 600,

		//
		// An exception occurred on the device while executing a kernel. Common
		// causes include dereferencing an invalid device pointer and accessing
		// out of bounds shared memory. The context cannot be used, so it must
		// be destroyed (and a new one should be created). All existing device
		// memory allocations from this context are invalid and must be
		// reconstructed if the program is to continue using CUDA.
		//
		CUDA_ERROR_LAUNCH_FAILED                  = 700,

		//
		// This indicates that a launch did not occur because it did not have
		// appropriate resources. This error usually indicates that the user has
		// attempted to pass too many arguments to the device kernel, or the
		// kernel launch specifies too many threads for the kernel's register
		// count. Passing arguments of the wrong size (i.e. a 64-bit pointer
		// when a 32-bit int is expected) is equivalent to passing too many
		// arguments and can also result in this error.
		//
		CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES        = 701,

		//
		// This indicates that the device kernel took too long to execute. This can
		// only occur if timeouts are enabled - see the device attribute
		// CU_DEVICE_ATTRIBUTE_KERNEL_EXEC_TIMEOUT for more information. The
		// context cannot be used (and must be destroyed similar to
		// CUDA_ERROR_LAUNCH_FAILED). All existing device memory allocations from
		// this context are invalid and must be reconstructed if the program is to
		// continue using CUDA.
		//
		CUDA_ERROR_LAUNCH_TIMEOUT                 = 702,

		//
		// This error indicates a kernel launch that uses an incompatible texturing
		// mode.
		//
		CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING  = 703,

		//
		// This error indicates that a call to cuCtxEnablePeerAccess() is
		// trying to re-enable peer access to a context which has already
		// had peer access to it enabled.
		//
		CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED = 704,

		//
		// This error indicates that cuCtxDisablePeerAccess() is
		// trying to disable peer access which has not been enabled yet
		// via cuCtxEnablePeerAccess().
		//
		CUDA_ERROR_PEER_ACCESS_NOT_ENABLED    = 705,

		//
		// This error indicates that the primary context for the specified device
		// has already been initialized.
		//
	   CUDA_ERROR_PRIMARY_CONTEXT_ACTIVE         = 708,

		//
		// This error indicates that the context current to the calling thread
		// has been destroyed using cuCtxDestroy, or is a primary context which
		// has not yet been initialized.
		//
		CUDA_ERROR_CONTEXT_IS_DESTROYED           = 709,

		//
		// This indicates that an unknown internal error has occurred.
		//
		CUDA_ERROR_UNKNOWN                        = 999,

		// special/custom cuda error codes by me/Skybuck for ease of use ;)
		// custom error codes by Skybuck
		//
		// This indicates it was not a problem with cuda.
		//
		NO_CUDA_ERROR 							  = 8888,

		// This indicates an api function pointer is missing from the dll/driver.
		CUDA_ERROR_API_FUNCTION_MISSING			  = 8889
	);
	CUresult = cudaError_enum;


//
// If set, host memory is portable between CUDA contexts.
// Flag for cuMemHostAlloc()
//
const CU_MEMHOSTALLOC_PORTABLE =        $01;

//
// If set, host memory is mapped into CUDA address space and
// cuMemHostGetDevicePointer() may be called on the host pointer.
// Flag for cuMemHostAlloc()
//
const CU_MEMHOSTALLOC_DEVICEMAP =      $02;

//
// If set, host memory is allocated as write-combined - fast to write,
// faster to DMA, slow to read except via SSE4 streaming load instruction
// (MOVNTDQA).
// Flag for cuMemHostAlloc()
//
const CU_MEMHOSTALLOC_WRITECOMBINED =   $04;

//
// If set, host memory is portable between CUDA contexts.
// Flag for cuMemHostRegister()
//
const CU_MEMHOSTREGISTER_PORTABLE =    $01;

//
// If set, host memory is mapped into CUDA address space and
// cuMemHostGetDevicePointer() may be called on the host pointer.
// Flag for cuMemHostRegister()
//
const CU_MEMHOSTREGISTER_DEVICEMAP = 	$02;

{$if __CUDA_API_VERSION >= 3020}

//
// 2D memory copy parameters
//
type
	CUDA_MEMCPY2D_st = record
		srcXInBytes : size_t;			// Source X in bytes
		srcY : size_t;					// Source Y

		srcMemoryType : CUmemorytype;	// Source memory type (host, device, array)
//		const void *srcHost;			// Source host pointer
		srcHost : pointer;				// Source host pointer

		srcDevice : CUdeviceptr;	  	// Source device pointer
		srcArray : CUarray;				// Source array reference
		srcPitch : size_t;				// Source pitch (ignored when src is array)

		dstXInBytes : size_t;			// Destination X in bytes
		dstY : size_t;					// Destination Y

		dstMemoryType : CUmemorytype;	// Destination memory type (host, device, array)
		dstHost : pointer;			  	// Destination host pointer
		dstDevice : CUdeviceptr;	  	// Destination device pointer
		dstArray : CUarray;		   		// Destination array reference
		dstPitch : size_t;				// Destination pitch (ignored when dst is array)

		WidthInBytes : size_t;			// Width of 2D memory copy in bytes
		Height : size_t;		  		// Height of 2D memory copy
	end;
	CUDA_MEMCPY2D = CUDA_MEMCPY2D_st;
	CUDA_MEMCPY2D_POINTER = ^CUDA_MEMCPY2D;

//
// 3D memory copy parameters
//
	CUDA_MEMCPY3D_st = record
		srcXInBytes : size_t;			// Source X in bytes
		srcY : size_t;					// Source Y
		srcZ : size_t;					// Source Z
		srcLOD : size_t;			  	// Source LOD
		srcMemoryType : CUmemorytype; 	// Source memory type (host, device, array)
//		const void *srcHost;			// Source host pointer
		srcHost : pointer;				// Source host pointer
		srcDevice : CUdeviceptr;	  	// Source device pointer
		srcArray : CUarray;				// Source array reference
		reserved0 : pointer;			// Must be NULL
		srcPitch : size_t;				// Source pitch (ignored when src is array)
		srcHeight : size_t;		   		// Source height (ignored when src is array; may be 0 if Depth==1)

		dstXInBytes : size_t;		 	// Destination X in bytes
		dstY : size_t;					// Destination Y
		dstZ : size_t;					// Destination Z
		dstLOD : size_t;			  	// Destination LOD
		dstMemoryType : CUmemorytype; 	// Destination memory type (host, device, array)
		dstHost : pointer;			  	// Destination host pointer
		dstDevice : CUdeviceptr;	  	// Destination device pointer
		dstArray : CUarray ;		   	// Destination array reference
		reserved1 : pointer;			// Must be NULL
		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
		dstHeight : size_t;		   		// Destination height (ignored when dst is array; may be 0 if Depth==1)

		WidthInBytes : size_t;			// Width of 3D memory copy in bytes
		Height : size_t;			  	// Height of 3D memory copy
		Depth : size_t;			   		// Depth of 3D memory copy
	end;
	CUDA_MEMCPY3D = CUDA_MEMCPY3D_st;
	CUDA_MEMCPY3D_POINTER = ^CUDA_MEMCPY3D;

//
// 3D memory cross-context copy parameters
//
	CUDA_MEMCPY3D_PEER_st = record
		srcXInBytes : size_t;         // Source X in bytes
		srcY : size_t;                // Source Y
		srcZ : size_t;                // Source Z
		srcLOD : size_t;              // Source LOD
		srcMemoryType : CUmemorytype; // Source memory type (host, device, array)
//		const void *srcHost;        // Source host pointer
		srcHost : pointer;        // Source host pointer
		srcDevice : CUdeviceptr;      // Source device pointer
		srcArray : CUarray;           // Source array reference
		srcContext : CUcontext;       // Source context (ignored with srcMemoryType is CU_MEMORYTYPE_ARRAY)
		srcPitch : size_t;            // Source pitch (ignored when src is array)
		srcHeight : size_t;           // Source height (ignored when src is array; may be 0 if Depth==1)

		dstXInBytes : size_t;         // Destination X in bytes
		dstY : size_t;                // Destination Y
		dstZ : size_t;                // Destination Z
		dstLOD : size_t;              // Destination LOD
		dstMemoryType : CUmemorytype; // Destination memory type (host, device, array)
		dstHost : pointer;              // Destination host pointer
		dstDevice : CUdeviceptr;      // Destination device pointer
		dstArray : CUarray;           // Destination array reference
		dstContext : CUcontext;       // Destination context (ignored with dstMemoryType is CU_MEMORYTYPE_ARRAY)
		dstPitch : size_t;            // Destination pitch (ignored when dst is array)
		dstHeight : size_t;           // Destination height (ignored when dst is array; may be 0 if Depth==1)

		WidthInBytes : size_t;        // Width of 3D memory copy in bytes
		Height : size_t;              // Height of 3D memory copy
		Depth : size_t;               // Depth of 3D memory copy
	end;
	CUDA_MEMCPY3D_PEER = CUDA_MEMCPY3D_PEER_st;
	CUDA_MEMCPY3D_PEER_POINTER = ^CUDA_MEMCPY3D_PEER;

//
// Array descriptor
//
	CUDA_ARRAY_DESCRIPTOR_st = record
		Width : size_t;             // Width of array
		Height : size_t;            // Height of array
		Format : CUarray_format;    // Array format
		NumChannels : longword;		// Channels per array element
	end;
	CUDA_ARRAY_DESCRIPTOR = CUDA_ARRAY_DESCRIPTOR_st;
	CUDA_ARRAY_DESCRIPTOR_POINTER = ^CUDA_ARRAY_DESCRIPTOR_st;

//
// 3D array descriptor
//
	CUDA_ARRAY3D_DESCRIPTOR_st = record
		Width : size_t;             // Width of 3D array
		Height : size_t;            // Height of 3D array
		Depth : size_t;             // Depth of 3D array
		Format : CUarray_format;    // Array format
		NumChannels : longword; // Channels per array element
		Flags : longword;       // Flags
	end;
	CUDA_ARRAY3D_DESCRIPTOR = CUDA_ARRAY3D_DESCRIPTOR_st;
	CUDA_ARRAY3D_DESCRIPTOR_POINTER = ^CUDA_ARRAY3D_DESCRIPTOR;

{$ifend} // __CUDA_API_VERSION >= 3020

//
// If set, the CUDA array is a collection of layers, where each layer is either a 1D
// or a 2D array and the Depth member of CUDA_ARRAY3D_DESCRIPTOR specifies the number
// of layers, not the depth of a 3D array.
//
const CUDA_ARRAY3D_LAYERED =        $01;

//
// Deprecated, use CUDA_ARRAY3D_LAYERED
//
const CUDA_ARRAY3D_2DARRAY =        $01;

//
// This flag must be set in order to bind a surface reference
// to the CUDA array
//
const CUDA_ARRAY3D_SURFACE_LDST =   $02;

//
// Override the texref format with a format inferred from the array.
// Flag for cuTexRefSetArray()
//
const CU_TRSA_OVERRIDE_FORMAT = $01;

//
// Read the texture as integers rather than promoting the values to floats
// in the range [0,1].
// Flag for cuTexRefSetFlags()
//
const CU_TRSF_READ_AS_INTEGER =        $01;

//
// Use normalized texture coordinates in the range [0,1) instead of [0,dim).
// Flag for cuTexRefSetFlags()
//
const CU_TRSF_NORMALIZED_COORDINATES = $02;

//
// Perform sRGB->linear conversion during texture read.
// Flag for cuTexRefSetFlags()
//
const CU_TRSF_SRGB = $10;

//
// End of array terminator for the extra parameter to
// cuLaunchKernel
//
const CU_LAUNCH_PARAM_END  =          $00;

//
// Indicator that the next value in the extra parameter to
// cuLaunchKernel will be a pointer to a buffer containing all kernel
// parameters used for launching kernel f.  This buffer needs to
// honor all alignment/padding requirements of the individual parameters.
// If CU_LAUNCH_PARAM_BUFFER_SIZE is not also specified in the
// extra array, then CU_LAUNCH_PARAM_BUFFER_POINTER will have no
// effect.
//
const CU_LAUNCH_PARAM_BUFFER_POINTER = $01;

//
// Indicator that the next value in the extra parameter to
// cuLaunchKernel will be a pointer to a size_t which contains the
// size of the buffer specified with CU_LAUNCH_PARAM_BUFFER_POINTER.
// It is required that CU_LAUNCH_PARAM_BUFFER_POINTER also be specified
// in the extra array if the value associated with
// CU_LAUNCH_PARAM_BUFFER_SIZE is not zero.
//
const CU_LAUNCH_PARAM_BUFFER_SIZE = $02;

//
// For texture references loaded into the module, use default texunit from
// texture reference.
//
const CU_PARAM_TR_DEFAULT = -1;

type
// ===========================
// === CUDA Initialization ===
// ===========================

	//
	// This section describes the initialization functions of the low-level CUDA
	// driver application programming interface.
	//

	//
	// brief Initialize the CUDA driver API
	//
	// Initializes the driver API and must be called before any other function from
	// the driver API. Currently, the Flags parameter must be 0. If cuInit()
	// has not been called, any function from the driver API will return
	// CUDA_ERROR_NOT_INITIALIZED.
	//
	// parameter Flags - Initialization flag for CUDA.
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuInit = function(Flags : longword) : CUresult; stdcall;

// ===============================
// === CUDA Version Management ===
// ===============================

	//
	// This section describes the version management functions of the low-level
	// CUDA driver application programming interface.
	//

	//
	// brief Returns the CUDA driver version
	//
	// Returns in driverVersion the version number of the installed CUDA
	// driver. This function automatically returns CUDA_ERROR_INVALID_VALUE if
	// the driverVersion argument is NULL.
	//
	// param driverVersion - Returns the CUDA driver version
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuDriverGetVersion = function (var driverVersion : integer) : CUresult stdcall;

// ==============================
// === CUDA Device Management ===
// ==============================

	//
	// This section describes the device management functions of the low-level
	// CUDA driver application programming interface.
	//

	//
	// brief Returns a handle to a compute device
	//
	// Returns in device a device handle given an ordinal in the range [0,cuDeviceGetCount()-1].
	//
	// param device  - Returned device handle
	// param ordinal - Device number to get handle for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceGet = function(var device : CUdevice; ordinal : longword) : CUresult; stdcall;

	//
	// brief Returns the number of compute-capable devices
	//
	// Returns in count the number of devices with compute capability greater
	// than or equal to 1.0 that are available for execution. If there is no such
	// device, cuDeviceGetCount() returns 0.
	//
	// param count - Returned number of compute-capable devices
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuDeviceGetCount = function(var count : integer) : CUresult; stdcall;

	//
	// brief Returns an identifer string for the device
	//
	// Returns an ASCII string identifying the device dev in the NULL-terminated
	// string pointed to by name. len specifies the maximum length of the
	// string that may be returned.
	//
	// param name - Returned identifier string for the device
	// param len  - Maximum length of string to store in name
	// param dev  - Device to get identifier string for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceGetName = function(name : PAnsiChar; len : integer; dev : CUdevice) : CUresult; stdcall;

	//
	// brief Returns the compute capability of the device
	//
	// Returns in major and minor the major and minor revision numbers that
	// define the compute capability of the device dev.
	//
	// param major - Major revision number
	// param minor - Minor revision number
	// param dev   - Device handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceComputeCapability = function(var major : integer; var minor : integer; dev : CUdevice) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}

	//
	// brief Returns the total amount of memory on the device
	//
	// Returns in bytes the total amount of memory available on the device
	// dev in bytes.
	//
	// param bytes - Returned memory available on device in bytes
	// param dev   - Device handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	TcuDeviceTotalMem = function(var bytes : size_t; dev : CUdevice) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Returns properties for a selected device
	//
	// Returns in prop the properties of device dev. The CUdevprop
	// structure is defined as:
	//
	// 	CUdevprop_st = record
	//		maxThreadsPerBlock : integer;				// Maximum number of threads per block
	//		maxThreadsDim : array [0..2] of integer;	// Maximum size of each dimension of a block
	//		maxGridSize : array[0..2] of integer;		// Maximum size of each dimension of a grid
	//		sharedMemPerBlock : integer;				// Shared memory available per block in bytes
	//		totalConstantMemory : integer;				// Constant memory available on device in bytes
	//		SIMDWidth : integer;						// Warp size in threads
	//		memPitch : integer;							// Maximum pitch in bytes allowed by memory copies
	//		regsPerBlock : integer;						// 32-bit registers available per block
	//		clockRate : integer;						// Clock frequency in kilohertz
	//		textureAlign : integer;						// Alignment requirement for textures
	//		end;
	//	CUdevprop = CUdevprop_st;
	//
	// where:
	//
	//- maxThreadsPerBlock is the maximum number of threads per block;
	//- maxThreadsDim[0..2] is the maximum sizes of each dimension of a block;
	//- maxGridSize[0..2] is the maximum sizes of each dimension of a grid;
	//- sharedMemPerBlock is the total amount of shared memory available per block in bytes;
	//- totalConstantMemory is the total amount of constant memory available on the device in bytes;
	//- SIMDWidth is the warp size;
	//- memPitch is the maximum pitch allowed by the memory copy functions that involve memory regions allocated through cuMemAllocPitch();
	//- regsPerBlock is the total number of registers available per block;
	//- clockRate is the clock frequency in kilohertz;
	//- textureAlign is the alignment requirement; texture base addresses that
	//  are aligned to textureAlign bytes do not need an offset applied to
	//  texture fetches.
	//
	// param prop - Returned properties of device
	// param dev  - Device to get properties for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceGetProperties = function(var prop : CUdevprop; dev : CUdevice) : CUresult; stdcall;

	//
	// brief Returns information about the device
	//
	// Returns in pi the integer value of the attribute attrib on device
	// dev. The supported attributes are:
	//- CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_BLOCK: Maximum number of threads per
	//  block;
	//- CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_X: Maximum x-dimension of a block;
	//- CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Y: Maximum y-dimension of a block;
	//- CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Z: Maximum z-dimension of a block;
	//- CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_X: Maximum x-dimension of a grid;
	//- CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Y: Maximum y-dimension of a grid;
	//- CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Z: Maximum z-dimension of a grid;
	//- CU_DEVICE_ATTRIBUTE_MAX_SHARED_MEMORY_PER_BLOCK: Maximum amount of
	//  shared memory available to a thread block in bytes; this amount is shared
	//  by all thread blocks simultaneously resident on a multiprocessor;
	//- CU_DEVICE_ATTRIBUTE_TOTAL_CONSTANT_MEMORY: Memory available on device for
	//  __constant__ variables in a CUDA C kernel in bytes;
	//- CU_DEVICE_ATTRIBUTE_WARP_SIZE: Warp size in threads;
	//- CU_DEVICE_ATTRIBUTE_MAX_PITCH: Maximum pitch in bytes allowed by the
	//  memory copy functions that involve memory regions allocated through
	//  cuMemAllocPitch();
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_WIDTH: Maximum 1D texture width;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_WIDTH: Maximum 2D texture width;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_HEIGHT: Maximum 2D texture height;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_WIDTH: Maximum 3D texture width;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_HEIGHT: Maximum 3D texture height;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_DEPTH: Maximum 3D texture depth;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_WIDTH: Maximum 1D layered texture width;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_LAYERS: Maximum layers in a 1D layered texture;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_WIDTH: Maximum 2D layered texture width;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_HEIGHT: Maximum 2D layered texture height;
	//- CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_LAYERS: Maximum layers in a 2D layered texture;
	//- CU_DEVICE_ATTRIBUTE_MAX_REGISTERS_PER_BLOCK: Maximum number of 32-bit
	//  registers available to a thread block; this number is shared by all thread
	//  blocks simultaneously resident on a multiprocessor;
	//- CU_DEVICE_ATTRIBUTE_CLOCK_RATE: Peak clock frequency in kilohertz;
	//- CU_DEVICE_ATTRIBUTE_TEXTURE_ALIGNMENT: Alignment requirement; texture
	//  base addresses aligned to ::textureAlign bytes do not need an offset
	//  applied to texture fetches;
	//- CU_DEVICE_ATTRIBUTE_GPU_OVERLAP: 1 if the device can concurrently copy
	//  memory between host and device while executing a kernel, or 0 if not;
	//- CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT: Number of multiprocessors on
	//  the device;
	//- CU_DEVICE_ATTRIBUTE_KERNEL_EXEC_TIMEOUT: 1 if there is a run time limit
	//  for kernels executed on the device, or 0 if not;
	//- CU_DEVICE_ATTRIBUTE_INTEGRATED: 1 if the device is integrated with the
	//  memory subsystem, or 0 if not;
	//- CU_DEVICE_ATTRIBUTE_CAN_MAP_HOST_MEMORY: 1 if the device can map host
	//  memory into the CUDA address space, or 0 if not;
	//- CU_DEVICE_ATTRIBUTE_COMPUTE_MODE: Compute mode that device is currently
	//  in. Available modes are as follows:
	//  - CU_COMPUTEMODE_DEFAULT: Default mode - Device is not restricted and
	//    can have multiple CUDA contexts present at a single time.
	//  - CU_COMPUTEMODE_EXCLUSIVE: Compute-exclusive mode - Device can have
	//    only one CUDA context present on it at a time.
	//  - CU_COMPUTEMODE_PROHIBITED: Compute-prohibited mode - Device is
	//    prohibited from creating new CUDA contexts.
	//  - CU_COMPUTEMODE_EXCLUSIVE_PROCESS:  Compute-exclusive-process mode - Device
	//    can have only one context used by a single process at a time.
	//- CU_DEVICE_ATTRIBUTE_CONCURRENT_KERNELS: 1 if the device supports
	//  executing multiple kernels within the same context simultaneously, or 0 if
	//  not. It is not guaranteed that multiple kernels will be resident
	//  on the device concurrently so this feature should not be relied upon for
	//  correctness;
	//- CU_DEVICE_ATTRIBUTE_ECC_ENABLED: 1 if error correction is enabled on the
	//   device, 0 if error correction is disabled or not supported by the device;
	//- CU_DEVICE_ATTRIBUTE_PCI_BUS_ID: PCI bus identifier of the device;
	//- CU_DEVICE_ATTRIBUTE_PCI_DEVICE_ID: PCI device (also known as slot) identifier
	//  of the device;
	//- CU_DEVICE_ATTRIBUTE_TCC_DRIVER: 1 if the device is using a TCC driver. TCC
	//   is only available on Tesla hardware running Windows Vista or later;
	//- CU_DEVICE_ATTRIBUTE_MEMORY_CLOCK_RATE: Peak memory clock frequency in kilohertz;
	//- CU_DEVICE_ATTRIBUTE_GLOBAL_MEMORY_BUS_WIDTH: Global memory bus width in bits;
	//- CU_DEVICE_ATTRIBUTE_L2_CACHE_SIZE: Size of L2 cache in bytes. 0 if the device doesn't have L2 cache;
	//- CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_MULTIPROCESSOR: Maximum resident threads per multiprocessor;
	//- CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING: 1 if the device shares a unified address space with
	//  the host, or 0 if not;
	//
	// param pi     - Returned device attribute value
	// param attrib - Device attribute to query
	// param dev    - Device handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceGetAttribute = function(var pi : integer; attrib : CUdevice_attribute; dev : CUdevice) : CUresult; stdcall;

// ===============================
// === CUDA Context Management ===
// ===============================

	//
	// This section describes the context management functions of the low-level
	// CUDA driver application programming interface.
	//

{$if __CUDA_API_VERSION >= 3020}

	//
	// brief Create a CUDA context
	//
	// Creates a new CUDA context and associates it with the calling thread. The
	// flags parameter is described below. The context is created with a usage
	// count of 1 and the caller of cuCtxCreate() must call cuCtxDestroy() or
	// when done using the context. If a context is already current to the thread,
	// it is supplanted by the newly created context and may be restored by a subsequent
	// call to cuCtxPopCurrent().
	//
	// The three LSBs of the flags parameter can be used to control how the OS
	// thread, which owns the CUDA context at the time of an API call, interacts
	// with the OS scheduler when waiting for results from the GPU. Only one of
	// the scheduling flags can be set when creating a context.
	//
	// - CU_CTX_SCHED_AUTO: The default value if the flags parameter is zero,
	// uses a heuristic based on the number of active CUDA contexts in the
	// process C and the number of logical processors in the system P. If
	// C > P, then CUDA will yield to other OS threads when waiting for
	// the GPU, otherwise CUDA will not yield while waiting for results and
	// actively spin on the processor.
	//
	// - CU_CTX_SCHED_SPIN: Instruct CUDA to actively spin when waiting for
	// results from the GPU. This can decrease latency when waiting for the GPU,
	// but may lower the performance of CPU threads if they are performing work in
	// parallel with the CUDA thread.
	//
	// - CU_CTX_SCHED_YIELD: Instruct CUDA to yield its thread when waiting for
	// results from the GPU. This can increase latency when waiting for the GPU,
	// but can increase the performance of CPU threads performing work in parallel
	// with the GPU.
	//
	// - CU_CTX_SCHED_BLOCKING_SYNC: Instruct CUDA to block the CPU thread on a
	// synchronization primitive when waiting for the GPU to finish work.
	//
	// - CU_CTX_BLOCKING_SYNC: Instruct CUDA to block the CPU thread on a
	// synchronization primitive when waiting for the GPU to finish work.
	// \deprecated This flag was deprecated as of CUDA 4.0 and was replaced
	// with CU_CTX_SCHED_BLOCKING_SYNC.
	//
	// - CU_CTX_MAP_HOST: Instruct CUDA to support mapped pinned allocations.
	// This flag must be set in order to allocate pinned host memory that is
	// accessible to the GPU.
	//
	// - CU_CTX_LMEM_RESIZE_TO_MAX: Instruct CUDA to not reduce local memory
	// after resizing local memory for a kernel. This can prevent thrashing by
	// local memory allocations when launching many kernels with high local
	// memory usage at the cost of potentially increased memory usage.
	//
	// Context creation will fail with CUDA_ERROR_UNKNOWN if the compute mode of
	// the device is CU_COMPUTEMODE_PROHIBITED. Similarly, context creation will
	// also fail with CUDA_ERROR_UNKNOWN if the compute mode for the device is
	// set to CU_COMPUTEMODE_EXCLUSIVE and there is already an active context on
	// the device. The function cuDeviceGetAttribute() can be used with
	// CU_DEVICE_ATTRIBUTE_COMPUTE_MODE to determine the compute mode of the
	// device. The nvidia-smi tool can be used to set the compute mode for
	// devices. Documentation for nvidia-smi can be obtained by passing a
	// -h option to it.
	//
	// param pctx  - Returned context handle of the new context
	// param flags - Context creation flags
	// param dev   - Device to create context on
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_DEVICE,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_UNKNOWN
	TcuCtxCreate = function(var pctx : CUcontext; flags : longword; dev : CUdevice) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Destroy a CUDA context
	//
	// Destroys the CUDA context specified by ctx.  The context ctx will be
	// destroyed regardless of how many threads it is current to.  It is the
	// caller's responsibility to ensure that no API call is issued to ctx
	// while cuCtxDestroy() is executing.
	//
	// If ctx is current to the calling thread then ctx will also be
	// popped from the current thread's context stack (as though cuCtxPopCurrent()
	// were called).  If ctx is current to other threads, then ctx will
	// remain current to those threads, and attempting to access ctx from
	// those threads will result in the error CUDA_ERROR_CONTEXT_IS_DESTROYED.
	//
	// param ctx - Context to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxDestroy = function(ctx : CUcontext) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// This section describes the deprecated context management functions of the low-level
	// CUDA driver application programming interface.
	//

	// brief Increment a context's usage-count
	//
	// deprecated
	//
	// Note that this function is deprecated and should not be used.
	//
	// Increments the usage count of the context and passes back a context handle
	// in pctx that must be passed to cuCtxDetach() when the application is
	// done with the context. cuCtxAttach() fails if there is no context current
	// to the thread.
	//
	// Currently, the flags parameter must be 0.
	//
	// param pctx  - Returned context handle of the current context
	// param flags - Context attach flags (must be 0)
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxAttach = function(var pctx : CUcontext; flags : longword) : CUresult; stdcall;

	//
	// brief Decrement a context's usage-count
	//
	// deprecated
	//
	// Note that this function is deprecated and should not be used.
	//
	// Decrements the usage count of the context ctx, and destroys the context
	// if the usage count goes to 0. The context must be a handle that was passed
	// back by ::cuCtxCreate() or ::cuCtxAttach(), and must be current to the
	// calling thread.
	//
	// param ctx - Context to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT
	//
	TcuCtxDetach = function(ctx : CUcontext) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}

	//
	// brief Pushes a context on the current CPU thread
	//
	// Pushes the given context ctx onto the CPU thread's stack of current
	// contexts. The specified context becomes the CPU thread's current context, so
	// all CUDA functions that operate on the current context are affected.
	//
	// The previous current context may be made current again by calling
	// cuCtxDestroy() or cuCtxPopCurrent().
	//
	// param ctx - Context to push
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxPushCurrent = function(ctx : CUcontext) : CUresult; stdcall;

	//
	// brief Pops the current CUDA context from the current CPU thread.
	//
	// Pops the current CUDA context from the CPU thread and passes back the
	// old context handle in pctx. That context may then be made current
	// to a different CPU thread by calling cuCtxPushCurrent().
	//
	// If a context was current to the CPU thread before cuCtxCreate() or
	// cuCtxPushCurrent() was called, this function makes that context current to
	// the CPU thread again.
	//
	// param pctx - Returned new context handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT
	//
	TcuCtxPopCurrent = function(var pctx : CUcontext) : CUresult; stdcall;

	//
	// brief Binds the specified CUDA context to the calling CPU thread
	//
	// Binds the specified CUDA context to the calling CPU thread.
	// If ctx is NULL then the CUDA context previously bound to the
	// calling CPU thread is unbound and CUDA_SUCCESS is returned.
	//
	// If there exists a CUDA context stack on the calling CPU thread, this
	// will replace the top of that stack with ctx.
	// If ctx is NULL then this will be equivalent to popping the top
	// of the calling CPU thread's CUDA context stack (or a no-op if the
	// calling CPU thread's CUDA context stack is empty).
	//
	// param ctx - Context to bind to the calling CPU thread
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT
	//
	TcuCtxSetCurrent = function(ctx : CUcontext) : CUresult; stdcall;

	//
	// brief Returns the CUDA context bound to the calling CPU thread.
	//
	// Returns in pctx the CUDA context bound to the calling CPU thread.
	// If no context is bound to the calling CPU thread then pctx is
	// set to NULL and CUDA_SUCCESS is returned.
	//
	// param pctx - Returned context handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	//
	TcuCtxGetCurrent = function(var pctx : CUcontext) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// brief Returns the device ID for the current context
	//
	// Returns in device the ordinal of the current context's device.
	//
	// param device - Returned device ID for the current context
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	//
	TcuCtxGetDevice = function(var device : CUdevice) : CUresult; stdcall;

	//
	// brief Block for a context's tasks to complete
	//
	// Blocks until the device has completed all preceding requested tasks.
	// cuCtxSynchronize() returns an error if one of the preceding tasks failed.
	// If the context was created with the CU_CTX_SCHED_BLOCKING_SYNC flag, the
	// CPU thread will block until the GPU context has finished its work.
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT
	//
	TcuCtxSynchronize = function() : CUresult; stdcall;

	//
	// brief Set resource limits
	//
	// Setting limit to value is a request by the application to update
	// the current limit maintained by the context.  The driver is free to
	// modify the requested value to meet h/w requirements (this could be
	// clamping to minimum or maximum values, rounding up to nearest element
	// size, etc).  The application can use cuCtxGetLimit() to find out exactly
	// what the limit has been set to.
	//
	// Setting each CUlimit has its own specific restrictions, so each is
	// discussed here.
	//
	// - CU_LIMIT_STACK_SIZE controls the stack size of each GPU thread.
	//   This limit is only applicable to devices of compute capability
	//   2.0 and higher.  Attempting to set this limit on devices of
	//   compute capability less than 2.0 will result in the error
	//   CUDA_ERROR_UNSUPPORTED_LIMIT being returned.
	//
	// - CU_LIMIT_PRINTF_FIFO_SIZE controls the size of the FIFO used
	//   by the printf() device system call.  Setting
	//   CU_LIMIT_PRINTF_FIFO_SIZE must be performed before launching any
	//   kernel that uses the printf() device system call, otherwise
	//   CUDA_ERROR_INVALID_VALUE will be returned.
	//   This limit is only applicable to devices of compute capability
	//   2.0 and higher.  Attempting to set this limit on devices of
	//   compute capability less than 2.0 will result in the error
	//   CUDA_ERROR_UNSUPPORTED_LIMIT being returned.
	//
	// - CU_LIMIT_MALLOC_HEAP_SIZE controls the size of the heap used
	//   by the malloc() and free() device system calls.  Setting
	//   CU_LIMIT_MALLOC_HEAP_SIZE must be performed before launching
	//   any kernel that uses the malloc() or free() device system calls,
	//   otherwise CUDA_ERROR_INVALID_VALUE will be returned.
	//   This limit is only applicable to devices of compute capability
	//   2.0 and higher.  Attempting to set this limit on devices of
	//   compute capability less than 2.0 will result in the error
	//   CUDA_ERROR_UNSUPPORTED_LIMIT being returned.
	//
	// param limit - Limit to set
	// param value - Size in bytes of limit
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_UNSUPPORTED_LIMIT
	//
	TcuCtxSetLimit = function(limit : CUlimit; value : size_t) : CUresult; stdcall;

	//
	// brief Returns resource limits
	//
	// Returns in pvalue the current size of limit.  The supported
	// CUlimit values are:
	// - CU_LIMIT_STACK_SIZE: stack size of each GPU thread;
	// - CU_LIMIT_PRINTF_FIFO_SIZE: size of the FIFO used by the
	//   printf() device system call.
	// - CU_LIMIT_MALLOC_HEAP_SIZE: size of the heap used by the
	//   malloc() and free() device system calls;
	//
	// param limit  - Limit to query
	// param pvalue - Returned size in bytes of limit
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_UNSUPPORTED_LIMIT
	//
	TcuCtxGetLimit = function(var pvalue : size_t; limit : CUlimit) : CUresult; stdcall;

	//
	// brief Returns the preferred cache configuration for the current context.
	//
	// On devices where the L1 cache and shared memory use the same hardware
	// resources, this returns through pconfig the preferred cache configuration
	// for the current context. This is only a preference. The driver will use
	// the requested configuration if possible, but it is free to choose a different
	// configuration if required to execute functions.
	//
	// This will return a pconfig of CU_FUNC_CACHE_PREFER_NONE on devices
	// where the size of the L1 cache and shared memory are fixed.
	//
	// The supported cache configurations are:
	// - CU_FUNC_CACHE_PREFER_NONE: no preference for shared memory or L1 (default)
	// - CU_FUNC_CACHE_PREFER_SHARED: prefer larger shared memory and smaller L1 cache
	// - CU_FUNC_CACHE_PREFER_L1: prefer larger L1 cache and smaller shared memory
	//
	// param pconfig - Returned cache configuration
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxGetCacheConfig = function(var pconfig : CUfunc_cache) : CUresult; stdcall;

	//
	// brief Sets the preferred cache configuration for the current context.
	//
	// On devices where the L1 cache and shared memory use the same hardware
	// resources, this sets through config the preferred cache configuration for
	// the current context. This is only a preference. The driver will use
	// the requested configuration if possible, but it is free to choose a different
	// configuration if required to execute the function. Any function preference
	// set via cuFuncSetCacheConfig() will be preferred over this context-wide
	// setting. Setting the context-wide cache configuration to
	// CU_FUNC_CACHE_PREFER_NONE will cause subsequent kernel launches to prefer
	// to not change the cache configuration unless required to launch the kernel.
	//
	// This setting does nothing on devices where the size of the L1 cache and
	// shared memory are fixed.
	//
	// Launching a kernel with a different preference than the most recent
	// preference setting may insert a device-side synchronization point.
	//
	// The supported cache configurations are:
	// - CU_FUNC_CACHE_PREFER_NONE: no preference for shared memory or L1 (default)
	// - CU_FUNC_CACHE_PREFER_SHARED: prefer larger shared memory and smaller L1 cache
	// - CU_FUNC_CACHE_PREFER_L1: prefer larger L1 cache and smaller shared memory
	//
	// param config - Requested cache configuration
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxSetCacheConfig = function(config : CUfunc_cache) : CUresult; stdcall;

	//
	// brief Gets the context's API version.
	//
	// Returns the API version used to create ctx in version. If ctx
	// is NULL, returns the API version used to create the currently bound
	// context.
	//
	// This wil return the API version used to create a context (for example,
	// 3010 or 3020), which library developers can use to direct callers to a
	// specific API version. Note that this API version may not be the same as
	// returned by cuDriverGetVersion.
	//
	// param ctx     - Context to check
	// param version - Pointer to version
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_UNKNOWN
	//
	TcuCtxGetApiVersion = function(ctx : CUcontext; var version : longword) : CUresult; stdcall;

// ==============================
// === CUDA Module Management ===
// ==============================

	//
	// This section describes the module management functions of the low-level CUDA
	// driver application programming interface.
	//

	// brief Loads a compute module
	//
	// Takes a filename fname and loads the corresponding module module into
	// the current context. The CUDA driver API does not attempt to lazily
	// allocate the resources needed by a module; if the memory for functions and
	// data (constant and global) needed by the module cannot be allocated,
	// cuModuleLoad() fails. The file should be a cubin file as output by
	// nvcc, or a PTX file either as output by nvcc or handwritten, or
	// a fatbin file as output by nvcc from toolchain 4.0 or later.
	//
	// param module - Returned module
	// param fname  - Filename of module to load
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_FILE_NOT_FOUND,
	// CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuModuleLoad = function(var module : CUmodule; const fname : PAnsiChar) : CUresult; stdcall;

	//
	// brief Load a module's data
	//
	// Takes a pointer image and loads the corresponding module module into
	// the current context. The pointer may be obtained by mapping a cubin or
	// PTX or fatbin file, passing a cubin or PTX or fatbin file
	// as a NULL-terminated text string, or incorporating a cubin or fatbin
	// object into the executable resources and using operating system calls such
	// as Windows FindResource() to obtain the pointer.
	//
	// param module - Returned module
	// param image  - Module data to load
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuModuleLoadData = function(var module : CUmodule; const image : pointer) : CUresult; stdcall;

	//
	// brief Load a module's data with options
	//
	// Takes a pointer image and loads the corresponding module module into
	// the current context. The pointer may be obtained by mapping a cubin or
	// PTX or fatbin file, passing a cubin or PTX or fatbin file
	// as a NULL-terminated text string, or incorporating a cubin or fatbin
	// object into the executable resources and using operating system calls such
	// as Windows FindResource() to obtain the pointer. Options are passed as
	// an array via options and any corresponding parameters are passed in
	// optionValues. The number of total options is supplied via numOptions.
	// Any outputs will be returned via optionValues. Supported options are
	// (types for the option values are specified in parentheses after the option
	// name):
	//
	// - CU_JIT_MAX_REGISTERS: (unsigned int) input specifies the maximum number
	// of registers per thread;
	// - CU_JIT_THREADS_PER_BLOCK: (unsigned int) input specifies number of
	// threads per block to target compilation for; output returns the number of
	// threads the compiler actually targeted;
	// - CU_JIT_WALL_TIME: (float) output returns the float value of wall clock
	// time, in milliseconds, spent compiling the PTX code;
	// - CU_JIT_INFO_LOG_BUFFER: (char*) input is a pointer to a buffer in
	// which to print any informational log messages from PTX assembly (the
	// buffer size is specified via option CU_JIT_INFO_LOG_BUFFER_SIZE_BYTES);
	// - CU_JIT_INFO_LOG_BUFFER_SIZE_BYTES: (unsigned int) input is the size in
	// bytes of the buffer; output is the number of bytes filled with messages;
	// - CU_JIT_ERROR_LOG_BUFFER: (char*) input is a pointer to a buffer in
	// which to print any error log messages from PTX assembly (the buffer size
	// is specified via option ::CU_JIT_ERROR_LOG_BUFFER_SIZE_BYTES);
	// - CU_JIT_ERROR_LOG_BUFFER_SIZE_BYTES: (unsigned int) input is the size in
	// bytes of the buffer; output is the number of bytes filled with messages;
	// - CU_JIT_OPTIMIZATION_LEVEL: (unsigned int) input is the level of
	// optimization to apply to generated code (0 - 4), with 4 being the default
	// and highest level;
	// - CU_JIT_TARGET_FROM_CUCONTEXT: (No option value) causes compilation
	// target to be determined based on current attached context (default);
	// - CU_JIT_TARGET: (unsigned int for enumerated type CUjit_target_enum)
	// input is the compilation target based on supplied CUjit_target_enum;
	// possible values are:
	//   - CU_TARGET_COMPUTE_10
	//   - CU_TARGET_COMPUTE_11
	//   - CU_TARGET_COMPUTE_12
	//   - CU_TARGET_COMPUTE_13
	//   - CU_TARGET_COMPUTE_20
	// - CU_JIT_FALLBACK_STRATEGY: (unsigned int for enumerated type
	// CUjit_fallback_enum) chooses fallback strategy if matching cubin is not
	// found; possible values are:
	//   - CU_PREFER_PTX
	//   - CU_PREFER_BINARY
	//
	// param module       - Returned module
	// param image        - Module data to load
	// param numOptions   - Number of options
	// param options      - Options for JIT
	// param optionValues - Option values for JIT
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_NO_BINARY_FOR_GPU,
	// CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuModuleLoadDataEx = function
	(
		var module : CUmodule;
		const image : pointer;
		numOptions : longword;
		options : CUjit_option_array_pointer;
		optionValues : CUjit_option_value_array_pointer
	) : CUresult; stdcall;

	//
	// brief Load a module's data
	//
	// Takes a pointer fatCubin and loads the corresponding module module
	// into the current context. The pointer represents a fat binary object,
	// which is a collection of different cubin and/or PTX files, all
	// representing the same device code, but compiled and optimized for different
	// architectures.
	//
	// Prior to CUDA 4.0, there was no documented API for constructing and using
	// fat binary objects by programmers. Starting with CUDA 4.0, fat binary
	// objects can be constructed by providing the -fatbin option to nvcc.
	// More information can be found in the nvcc document.
	//
	// param module   - Returned module
	// param fatCubin - Fat binary to load
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_NO_BINARY_FOR_GPU,
	// CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuModuleLoadFatBinary = function(var module : CUmodule; const fatCubin : pointer) : CUresult; stdcall;

	//
	// brief Unloads a module
	//
	// Unloads a module hmod from the current context.
	//
	// param hmod - Module to unload
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuModuleUnload = function(hmod : CUmodule) : CUresult; stdcall;

	//
	// brief Returns a function handle
	//
	// Returns in hfunc the handle of the function of name name located in
	// module hmod. If no function of that name exists, cuModuleGetFunction()
	// returns CUDA_ERROR_NOT_FOUND.
	//
	// param hfunc - Returned function handle
	// param hmod  - Module to retrieve function from
	// param name  - Name of function to retrieve
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND
	//
	TcuModuleGetFunction = function(var hfunc : CUfunction; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Returns a global pointer from a module
	//
	// Returns in dptr and bytes the base pointer and size of the
	// global of name name located in module hmod. If no variable of that name
	// exists, cuModuleGetGlobal() returns CUDA_ERROR_NOT_FOUND. Both
	// parameters dptr and bytes are optional. If one of them is
	// NULL, it is ignored.
	//
	// param dptr  - Returned global device pointer
	// param bytes - Returned global size in bytes
	// param hmod  - Module to retrieve global from
	// param name  - Name of global to retrieve
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND
	//
	TcuModuleGetGlobal = function(var dptr : CUdeviceptr; var bytes : size_t; hmod : CUmodule; const name : PAnsiChar) : CUresult;

{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Returns a handle to a texture reference
	//
	// Returns in pTexRef the handle of the texture reference of name name
	// in the module hmod. If no texture reference of that name exists,
	// cuModuleGetTexRef() returns CUDA_ERROR_NOT_FOUND. This texture reference
	// handle should not be destroyed, since it will be destroyed when the module
	// is unloaded.
	//
	// param pTexRef  - Returned texture reference
	// param hmod     - Module to retrieve texture reference from
	// param name     - Name of texture reference to retrieve
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND
	//
	TcuModuleGetTexRef = function(var pTexRef : CUtexref; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;

	//
	// brief Returns a handle to a surface reference
	//
	// Returns in pSurfRef the handle of the surface reference of name name
	// in the module hmod. If no surface reference of that name exists,
	// cuModuleGetSurfRef() returns CUDA_ERROR_NOT_FOUND.
	//
	// param pSurfRef  - Returned surface reference
	// param hmod     - Module to retrieve surface reference from
	// param name     - Name of surface reference to retrieve
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_FOUND
	//
	TcuModuleGetSurfRef = function(var pSurfRef : CUsurfref; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;

// ==============================
// === CUDA Memory Management ===
// ==============================

	//
	// This section describes the memory management functions of the low-level CUDA
	// driver application programming interface.
	//

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Gets free and total memory
	//
	// Returns in free and total respectively, the free and total amount of
	// memory available for allocation by the CUDA context, in bytes.
	//
	// param free  - Returned free memory in bytes
	// param total - Returned total memory in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	TcuMemGetInfo = function(var free : size_t; var total : size_t ) : CUresult; stdcall;

	//
	// brief Allocates device memory
	//
	// Allocates bytesize bytes of linear memory on the device and returns in
	// dptr a pointer to the allocated memory. The allocated memory is suitably
	// aligned for any kind of variable. The memory is not cleared. If bytesize
	// is 0, cuMemAlloc() returns CUDA_ERROR_INVALID_VALUE.
	//
	// param dptr     - Returned device pointer
	// param bytesize - Requested allocation size in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemAlloc = function(var dptr : CUdeviceptr; bytesize : size_t) : CUresult; stdcall;

	//
	// brief Allocates pitched device memory
	//
	// Allocates at least WidthInBytes * Height bytes of linear memory on
	// the device and returns in dptr a pointer to the allocated memory. The
	// function may pad the allocation to ensure that corresponding pointers in
	// any given row will continue to meet the alignment requirements for
	// coalescing as the address is updated from row to row. ElementSizeBytes
	// specifies the size of the largest reads and writes that will be performed
	// on the memory range. ElementSizeBytes may be 4, 8 or 16 (since coalesced
	// memory transactions are not possible on other data sizes). If
	// ElementSizeBytes is smaller than the actual read/write size of a kernel,
	// the kernel will run correctly, but possibly at reduced speed. The pitch
	// returned in pPitch by cuMemAllocPitch() is the width in bytes of the
	// allocation. The intended usage of pitch is as a separate parameter of the
	// allocation, used to compute addresses within the 2D array. Given the row
	// and column of an array element of type T, the address is computed as:
	// begin of code:
	//   T* pElement = (T*)((char*)BaseAddress + Row * Pitch) + Column;
	//   pElement := PointerTypeToT( longword(BaseAddress) + Row * Pitch + Column );
	// end of code
	//
	// The pitch returned by cuMemAllocPitch() is guaranteed to work with
	// cuMemcpy2D() under all circumstances. For allocations of 2D arrays, it is
	// recommended that programmers consider performing pitch allocations using
	// cuMemAllocPitch(). Due to alignment restrictions in the hardware, this is
	// especially true if the application will be performing 2D memory copies
	// between different regions of device memory (whether linear memory or CUDA
	// arrays).
	//
	// The byte alignment of the pitch returned by cuMemAllocPitch() is guaranteed
	// to match or exceed the alignment requirement for texture binding with
	// cuTexRefSetAddress2D().
	//
	// param dptr             - Returned device pointer
	// param pPitch            - Returned pitch of allocation in bytes
	// param WidthInBytes     - Requested allocation width in bytes
	// param Height           - Requested allocation height in rows
	// param ElementSizeBytes - Size of largest reads/writes for range
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemAllocPitch = function
	(
		var dptr : CUdeviceptr;
		var pPitch : size_t;
		WidthInBytes : size_t;
		Height : size_t;
		ElementSizeBytes : longword
	) : CUresult; stdcall;

	//
	// brief Frees device memory
	//
	// Frees the memory space pointed to by dptr, which must have been returned
	// by a previous call to cuMemAlloc() or cuMemAllocPitch().
	//
	// param dptr - Pointer to memory to free
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemFree = function(dptr : CUdeviceptr) : CUresult; stdcall;

	//
	// brief Get information on memory allocations
	//
	// Returns the base address in *pbase and size in *psize of the
	// allocation by cuMemAlloc() or cuMemAllocPitch() that contains the input
	// pointer dptr. Both parameters pbase and psize are optional. If one
	// of them is NULL, it is ignored.
	//
	// param pbase - Returned base address
	// param psize - Returned size of device memory allocation
	// param dptr  - Device pointer to query
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemGetAddressRange = function(var pbase : CUdeviceptr; var psize : size_t; dptr : CUdeviceptr) : CUresult; stdcall;

	//
	// brief Allocates page-locked host memory
	//
	// Allocates bytesize bytes of host memory that is page-locked and
	// accessible to the device. The driver tracks the virtual memory ranges
	// allocated with this function and automatically accelerates calls to
	// functions such as cuMemcpy(). Since the memory can be accessed directly by
	// the device, it can be read or written with much higher bandwidth than
	// pageable memory obtained with functions such as malloc(). Allocating
	// excessive amounts of memory with cuMemAllocHost() may degrade system
	// performance, since it reduces the amount of memory available to the system
	// for paging. As a result, this function is best used sparingly to allocate
	// staging areas for data exchange between host and device.
	//
	// Note all host memory allocated using cuMemHostAlloc() will automatically
	// be immediately accessible to all contexts on all devices which support unified
	// addressing (as may be queried using CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING).
	// The device pointer that may be used to access this host memory from those
	// contexts is always equal to the returned host pointer *pp.
	// See CUDA_UNIFIED for additional details.
	//
	// param pp       - Returned host pointer to page-locked memory
	// param bytesize - Requested allocation size in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemAllocHost = function( var pp : pointer; bytesize : size_t ) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Frees page-locked host memory
	//
	// Frees the memory space pointed to by p, which must have been returned by
	// a previous call to cuMemAllocHost().
	//
	// param p - Pointer to memory to free
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemFreeHost = function(p : pointer) : CUresult; stdcall;

	//
	// brief Allocates page-locked host memory
	//
	// Allocates bytesize bytes of host memory that is page-locked and accessible
	// to the device. The driver tracks the virtual memory ranges allocated with
	// this function and automatically accelerates calls to functions such as
	// cuMemcpyHtoD(). Since the memory can be accessed directly by the device,
	// it can be read or written with much higher bandwidth than pageable memory
	// obtained with functions such as malloc(). Allocating excessive amounts of
	// pinned memory may degrade system performance, since it reduces the amount
	// of memory available to the system for paging. As a result, this function is
	// best used sparingly to allocate staging areas for data exchange between
	// host and device.
	//
	// The Flags parameter enables different options to be specified that
	// affect the allocation, as follows.
	//
	// - CU_MEMHOSTALLOC_PORTABLE: The memory returned by this call will be
	//   considered as pinned memory by all CUDA contexts, not just the one that
	//   performed the allocation.
	//
	// - CU_MEMHOSTALLOC_DEVICEMAP: Maps the allocation into the CUDA address
	//   space. The device pointer to the memory may be obtained by calling
	//   cuMemHostGetDevicePointer(). This feature is available only on GPUs
	//   with compute capability greater than or equal to 1.1.
	//
	// - CU_MEMHOSTALLOC_WRITECOMBINED: Allocates the memory as write-combined
	//   (WC). WC memory can be transferred across the PCI Express bus more
	//   quickly on some system configurations, but cannot be read efficiently by
	//   most CPUs. WC memory is a good option for buffers that will be written by
	//   the CPU and read by the GPU via mapped pinned memory or host->device
	//   transfers.
	//
	// All of these flags are orthogonal to one another: a developer may allocate
	// memory that is portable, mapped and/or write-combined with no restrictions.
	//
	// The CUDA context must have been created with the CU_CTX_MAP_HOST flag in
	// order for the CU_MEMHOSTALLOC_MAPPED flag to have any effect.
	//
	// The CU_MEMHOSTALLOC_MAPPED flag may be specified on CUDA contexts for
	// devices that do not support mapped pinned memory. The failure is deferred
	// to cuMemHostGetDevicePointer() because the memory may be mapped into
	// other CUDA contexts via the CU_MEMHOSTALLOC_PORTABLE flag.
	//
	// The memory allocated by this function must be freed with cuMemFreeHost().
	//
	// Note all host memory allocated using cuMemHostAlloc() will automatically
	// be immediately accessible to all contexts on all devices which support unified
	// addressing (as may be queried using CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING).
	// Unless the flag CU_MEMHOSTALLOC_WRITECOMBINED is specified, the device pointer
	// that may be used to access this host memory from those contexts is always equal
	// to the returned host pointer pp.  If the flag CU_MEMHOSTALLOC_WRITECOMBINED
	// is specified, then the function cuMemHostGetDevicePointer() must be used
	// to query the device pointer, even if the context supports unified addressing.
	// See CUDA_UNIFIED for additional details.
	//
	// param pp       - Returned host pointer to page-locked memory
	// param bytesize - Requested allocation size in bytes
	// param Flags    - Flags for allocation request
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemHostAlloc = function(var pp : pointer; bytesize : size_t; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Passes back device pointer of mapped pinned memory
	//
	// Passes back the device pointer pdptr corresponding to the mapped, pinned
	// host buffer p allocated by cuMemHostAlloc.
	//
	// cuMemHostGetDevicePointer() will fail if the CU_MEMALLOCHOST_DEVICEMAP
	// flag was not specified at the time the memory was allocated, or if the
	// function is called on a GPU that does not support mapped pinned memory.
	//
	// Flags provides for future releases. For now, it must be set to 0.
	//
	// param pdptr - Returned device pointer
	// param p     - Host pointer
	// param Flags - Options (must be 0)
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemHostGetDevicePointer = function(var pdptr : CUdeviceptr; p : pointer; Flags : longword) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Passes back flags that were used for a pinned allocation
	//
	// Passes back the flags pFlags that were specified when allocating
	// the pinned host buffer p allocated by cuMemHostAlloc.
	//
	// cuMemHostGetFlags() will fail if the pointer does not reside in
	// an allocation performed by cuMemAllocHost() or cuMemHostAlloc().
	//
	// param pFlags - Returned flags word
	// param p     - Host pointer
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemHostGetFlags = function(var pFlags : longword; p : pointer) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Registers an existing host memory range for use by CUDA
	//
	// Page-locks the memory range specified by p and bytesize and maps it
	// for the device(s) as specified by Flags. This memory range also is added
	// to the same tracking mechanism as cuMemHostAlloc to automatically accelerate
	// calls to functions such as cuMemcpyHtoD(). Since the memory can be accessed
	// directly by the device, it can be read or written with much higher bandwidth
	// than pageable memory that has not been registered.  Page-locking excessive
	// amounts of memory may degrade system performance, since it reduces the amount
	// of memory available to the system for paging. As a result, this function is
	// best used sparingly to register staging areas for data exchange between
	// host and device.
	//
	// This function is not yet supported on Mac OS X.
	//
	// The Flags parameter enables different options to be specified that
	// affect the allocation, as follows.
	//
	// - CU_MEMHOSTREGISTER_PORTABLE: The memory returned by this call will be
	//   considered as pinned memory by all CUDA contexts, not just the one that
	//   performed the allocation.
	//
	// - CU_MEMHOSTREGISTER_DEVICEMAP: Maps the allocation into the CUDA address
	//   space. The device pointer to the memory may be obtained by calling
	//   cuMemHostGetDevicePointer(). This feature is available only on GPUs
	//   with compute capability greater than or equal to 1.1.
	//
	// All of these flags are orthogonal to one another: a developer may page-lock
	// memory that is portable or mapped with no restrictions.
	//
	// The CUDA context must have been created with the CU_CTX_MAP_HOST flag in
	// order for the CU_MEMHOSTREGISTER_DEVICEMAP flag to have any effect.
	//
	// The CU_MEMHOSTREGISTER_DEVICEMAP flag may be specified on CUDA contexts for
	// devices that do not support mapped pinned memory. The failure is deferred
	// to cuMemHostGetDevicePointer() because the memory may be mapped into
	// other CUDA contexts via the CU_MEMHOSTREGISTER_PORTABLE flag.
	//
	// The pointer p and size bytesize must be aligned to the host page
	// size (4 KB).
	//
	// The memory page-locked by this function must be unregistered with
	// cuMemHostUnregister().
	//
	// param p        - Host pointer to memory to page-lock
	// param bytesize - Size in bytes of the address range to page-lock
	// param Flags    - Flags for allocation request
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemHostRegister = function( p : pointer; bytesize : size_t; Flags : longword) : CUresult; stdcall;

	//
	// brief Unregisters a memory range that was registered with cuMemHostRegister().
	//
	// Unmaps the memory range whose base address is specified by p, and makes
	// it pageable again.
	//
	// The base address must be the same one specified to cuMemHostRegister().
	//
	// param p - Host pointer to memory to unregister
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	//
	TcuMemHostUnregister = function(p : pointer) : CUresult; stdcall;

	//
	// brief Copies memory
	//
	// Copies data between two pointers.
	// dst and src are base pointers of the destination and source, respectively.
	// ByteCount specifies the number of bytes to copy.
	// Note that this function infers the type of the transfer (host to host, host to
	//   device, device to device, or device to host) from the pointer values.  This
	//   function is only allowed in contexts which support unified addressing.
	// Note that this function is synchronous.
	//
	// param dst - Destination unified virtual address space pointer
	// param src - Source unified virtual address space pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy = function(dst : CUdeviceptr; src : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies device memory between two contexts
	//
	// Copies from device memory in one context to device memory in another
	// context. dstDevice is the base device pointer of the destination memory
	// and dstContext is the destination context. srcDevice is the base
	// device pointer of the source memory and srcContext is the source pointer.
	// ByteCount specifies the number of bytes to copy.
	//
	// Note that this function is asynchronous with respect to the host, but
	// serialized with respect all pending and future asynchronous work in to the
	// current context, srcContext, and dstContext (use cuMemcpyPeerAsync
	// to avoid this synchronization).
	//
	// param dstDevice  - Destination device pointer
	// param dstContext - Destination context
	// param srcDevice  - Source device pointer
	// param srcContext - Source context
	// param ByteCount  - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyPeer = function
	(
		dstDevice : CUdeviceptr;
		dstContext : CUcontext;
		srcDevice : CUdeviceptr;
		srcContext : CUcontext;
		ByteCount : size_t
	) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Copies memory from Host to Device
	//
	// Copies from host memory to device memory. dstDevice and srcHost are
	// the base addresses of the destination and source, respectively. ByteCount
	// specifies the number of bytes to copy. Note that this function is
	// synchronous.
	//
	// param dstDevice - Destination device pointer
	// param srcHost   - Source host pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyHtoD = function(dstDevice : CUdeviceptr; const srcHost : pointer; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Device to Host
	//
	// Copies from device to host memory. dstHost and srcDevice specify the
	// base pointers of the destination and source, respectively. ByteCount
	// specifies the number of bytes to copy. Note that this function is
	// synchronous.
	//
	// param dstHost   - Destination host pointer
	// param srcDevice - Source device pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyDtoH = function(dstHost : pointer; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Device to Device
	//
	// Copies from device memory to device memory. dstDevice and srcDevice
	// are the base pointers of the destination and source, respectively.
	// ByteCount specifies the number of bytes to copy. Note that this function
	// is asynchronous.
	//
	// param dstDevice - Destination device pointer
	// param srcDevice - Source device pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyDtoD = function(dstDevice : CUdeviceptr; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Device to Array
	//
	// Copies from device memory to a 1D CUDA array. dstArray and dstOffset
	// specify the CUDA array handle and starting index of the destination data.
	// srcDevice specifies the base pointer of the source. ByteCount
	// specifies the number of bytes to copy.
	//
	// param dstArray  - Destination array
	// param dstOffset - Offset in bytes of destination array
	// param srcDevice - Source device pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyDtoA = function(dstArray : CUarray; dstOffset : size_t; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Array to Device
	//
	// Copies from one 1D CUDA array to device memory. dstDevice specifies the
	// base pointer of the destination and must be naturally aligned with the CUDA
	// array elements. srcArray and srcOffset specify the CUDA array handle
	// and the offset in bytes into the array where the copy is to begin.
	// ByteCount specifies the number of bytes to copy and must be evenly
	// divisible by the array element size.
	//
	// param dstDevice - Destination device pointer
	// param srcArray  - Source array
	// param srcOffset - Offset in bytes of source array
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyAtoD = function(dstDevice : CUdeviceptr; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Host to Array
	//
	// Copies from host memory to a 1D CUDA array. dstArray and dstOffset
	// specify the CUDA array handle and starting offset in bytes of the destination
	// data. pSrc specifies the base address of the source. ByteCount specifies
	// the number of bytes to copy.
	//
	// param dstArray  - Destination array
	// param dstOffset - Offset in bytes of destination array
	// param srcHost   - Source host pointer
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyHtoA = function(dstArray : CUarray; dstOffset : size_t; const srcHost : pointer; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Array to Host
	//
	// Copies from one 1D CUDA array to host memory. dstHost specifies the base
	// pointer of the destination. srcArray and srcOffset specify the CUDA
	// array handle and starting offset in bytes of the source data.
	// ByteCount specifies the number of bytes to copy.
	//
	// param dstHost   - Destination device pointer
	// param srcArray  - Source array
	// param srcOffset - Offset in bytes of source array
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyAtoH = function(dstHost : pointer; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory from Array to Array
	//
	// Copies from one 1D CUDA array to another. dstArray and srcArray
	// specify the handles of the destination and source CUDA arrays for the copy,
	// respectively. dstOffset and srcOffset specify the destination and
	// source offsets in bytes into the CUDA arrays. ByteCount is the number of
	// bytes to be copied. The size of the elements in the CUDA arrays need not be
	// the same format, but the elements must be the same size; and count must be
	// evenly divisible by that size.
	//
	// param dstArray  - Destination array
	// param dstOffset - Offset in bytes of destination array
	// param srcArray  - Source array
	// param srcOffset - Offset in bytes of source array
	// param ByteCount - Size of memory copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyAtoA = function(dstArray : CUarray; dstOffset : size_t; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;

	//
	// brief Copies memory for 2D arrays
	//
	// Perform a 2D memory copy according to the parameters specified in pCopy.
	// The CUDA_MEMCPY2D structure is defined as:
	//
	// begin of code:
	//	CUDA_MEMCPY2D_st = record
	//		srcXInBytes : size_t;			// Source X in bytes
	//		srcY : size_t;					// Source Y
	//
	//		srcMemoryType : CUmemorytype;	// Source memory type (host, device, array)
	//		srcHost : pointer;				// Source host pointer
	//
	//		srcDevice : CUdeviceptr;	  	// Source device pointer
	//		srcArray : CUarray;				// Source array reference
	//		srcPitch : size_t;				// Source pitch (ignored when src is array)
	//
	//		dstXInBytes : size_t;			// Destination X in bytes
	//		dstY : size_t;					// Destination Y
	//
	//		dstMemoryType : CUmemorytype;	// Destination memory type (host, device, array)
	//		dstHost : pointer;			  	// Destination host pointer
	//		dstDevice : CUdeviceptr;	  	// Destination device pointer
	//		dstArray : CUarray;		   		// Destination array reference
	//		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
	//
	//		WidthInBytes : size_t;			// Width of 2D memory copy in bytes
	//		Height : size_t;		  		// Height of 2D memory copy
	//	end;
	//	CUDA_MEMCPY2D = CUDA_MEMCPY2D_st;
	// end of code.
	//
	// where:
	// - srcMemoryType and dstMemoryType specify the type of memory of the
	//   source and destination, respectively; CUmemorytype_enum is defined as:
	//
	// begin of code:
	// CUmemorytype_enum =
	// (
	//		CU_MEMORYTYPE_HOST = $01,
	// 		CU_MEMORYTYPE_DEVICE = $02,
	// 		CU_MEMORYTYPE_ARRAY = $03,
	// 		CU_MEMORYTYPE_UNIFIED = $04
	// );
	// CUmemorytype = CUmemorytype_enum;
	// end of code
	//
	// If srcMemoryType is CU_MEMORYTYPE_UNIFIED, srcDevice and srcPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  srcArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If srcMemoryType is CU_MEMORYTYPE_HOST, srcHost and srcPitch
	// specify the (host) base address of the source data and the bytes per row to
	// apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_DEVICE, srcDevice and srcPitch
	// specify the (device) base address of the source data and the bytes per row
	// to apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_ARRAY, srcArray specifies the
	// handle of the source data. srcHost, srcDevice and srcPitch are
	// ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_HOST, dstHost and dstPitch
	// specify the (host) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_UNIFIED, dstDevice and dstPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  dstArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If dstMemoryType is CU_MEMORYTYPE_DEVICE, dstDevice and dstPitch
	// specify the (device) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_ARRAY, dstArray specifies the
	// handle of the destination data. dstHost, dstDevice and dstPitch are
	// ignored.
	//
	// - srcXInBytes and srcY specify the base address of the source data for
	//   the copy.
	//
	// For host pointers, the starting address is
	// begin of code:
	//  void* Start = (void*)((char*)srcHost+srcY*srcPitch + srcXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//   CUdeviceptr Start = srcDevice+srcY*srcPitch+srcXInBytes;
	// end of code.
	//
	// For CUDA arrays, srcXInBytes must be evenly divisible by the array
	// element size.
	//
	// - dstXInBytes and dstY specify the base address of the destination data
	//   for the copy.
	//
	// For host pointers, the base address is
	// begin of code:
	// 	void* dstStart = (void*)((char*)dstHost+dstY*dstPitch + dstXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr dstStart = dstDevice+dstY*dstPitch+dstXInBytes;
	// end of code.
	//
	// For CUDA arrays, dstXInBytes must be evenly divisible by the array
	// element size.
	//
	// - WidthInBytes and Height specify the width (in bytes) and height of
	//   the 2D copy being performed.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	//
	// cuMemcpy2D() returns an error if any pitch is greater than the maximum
	// allowed (CU_DEVICE_ATTRIBUTE_MAX_PITCH). cuMemAllocPitch() passes back
	// pitches that always work with cuMemcpy2D(). On intra-device memory copies
	// (device to device, CUDA array to device, CUDA array to CUDA array),
	// cuMemcpy2D() may fail for pitches not computed by cuMemAllocPitch().
	// cuMemcpy2DUnaligned() does not have this restriction, but may run
	// significantly slower in the cases where cuMemcpy2D() would have returned
	// an error code.
	//
	// param pCopy - Parameters for the memory copy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy2D = function(const pCopy : CUDA_MEMCPY2D_POINTER) : CUresult; stdcall;

	//
	// brief Copies memory for 2D arrays
	//
	// Perform a 2D memory copy according to the parameters specified in pCopy.
	// The CUDA_MEMCPY2D structure is defined as:
	//
	// begin of code:
	//	CUDA_MEMCPY2D_st = record
	//		srcXInBytes : size_t;			// Source X in bytes
	//		srcY : size_t;					// Source Y
	//
	//		srcMemoryType : CUmemorytype;	// Source memory type (host, device, array)
	//		srcHost : pointer;				// Source host pointer
	//
	//		srcDevice : CUdeviceptr;	  	// Source device pointer
	//		srcArray : CUarray;				// Source array reference
	//		srcPitch : size_t;				// Source pitch (ignored when src is array)
	//
	//		dstXInBytes : size_t;			// Destination X in bytes
	//		dstY : size_t;					// Destination Y
	//
	//		dstMemoryType : CUmemorytype;	// Destination memory type (host, device, array)
	//		dstHost : pointer;			  	// Destination host pointer
	//		dstDevice : CUdeviceptr;	  	// Destination device pointer
	//		dstArray : CUarray;		   		// Destination array reference
	//		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
	//
	//		WidthInBytes : size_t;			// Width of 2D memory copy in bytes
	//		Height : size_t;		  		// Height of 2D memory copy
	//	end;
	//	CUDA_MEMCPY2D = CUDA_MEMCPY2D_st;
	// end of code.
	//
	// where:
	// - srcMemoryType and dstMemoryType specify the type of memory of the
	//   source and destination, respectively; CUmemorytype_enum is defined as:
	//
	// begin of code:
	// CUmemorytype_enum =
	// (
	//      CU_MEMORYTYPE_HOST = $01,
	//      CU_MEMORYTYPE_DEVICE = $02,
	//      CU_MEMORYTYPE_ARRAY = $03,
	//      CU_MEMORYTYPE_UNIFIED = $04
	// );
	// CUmemorytype = CUmemorytype_enum;
	// end of code.
	//
	// If srcMemoryType is CU_MEMORYTYPE_UNIFIED, srcDevice and srcPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  srcArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If srcMemoryType is CU_MEMORYTYPE_HOST, srcHost and srcPitch
	// specify the (host) base address of the source data and the bytes per row to
	// apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_DEVICE, srcDevice and srcPitch
	// specify the (device) base address of the source data and the bytes per row
	// to apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_ARRAY, srcArray specifies the
	// handle of the source data. srcHost, srcDevice and srcPitch are
	// ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_UNIFIED, dstDevice and dstPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  dstArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If dstMemoryType is CU_MEMORYTYPE_HOST, dstHost and dstPitch
	// specify the (host) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_DEVICE, dstDevice and dstPitch
	// specify the (device) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_ARRAY, dstArray specifies the
	// handle of the destination data. dstHost, dstDevice and dstPitch are
	// ignored.
	//
	// - srcXInBytes and srcY specify the base address of the source data for
	//   the copy.
	//
	// For host pointers, the starting address is
	// begin of code:
	//  void* Start = (void*)((char*)srcHost+srcY*srcPitch + srcXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr Start = srcDevice+srcY*srcPitch+srcXInBytes;
	// end of code.
	//
	// For CUDA arrays, srcXInBytes must be evenly divisible by the array
	// element size.
	//
	// - dstXInBytes and dstY specify the base address of the destination data
	//   for the copy.
	//
	// For host pointers, the base address is
	// begin of code:
	//  void* dstStart = (void*)((char*)dstHost+dstY*dstPitch + dstXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr dstStart = dstDevice+dstY*dstPitch+dstXInBytes;
	// end of code.
	//
	// For CUDA arrays, dstXInBytes must be evenly divisible by the array
	// element size.
	//
	// - WidthInBytes and Height specify the width (in bytes) and height of
	//   the 2D copy being performed.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	//
	// cuMemcpy2D() returns an error if any pitch is greater than the maximum
	// allowed (CU_DEVICE_ATTRIBUTE_MAX_PITCH). cuMemAllocPitch() passes back
	// pitches that always work with cuMemcpy2D(). On intra-device memory copies
	// (device to device, CUDA array to device, CUDA array to CUDA array),
	// cuMemcpy2D() may fail for pitches not computed by cuMemAllocPitch().
	// cuMemcpy2DUnaligned() does not have this restriction, but may run
	// significantly slower in the cases where cuMemcpy2D() would have returned
	// an error code.
	//
	// param pCopy - Parameters for the memory copy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy2DUnaligned = function(const pCopy : CUDA_MEMCPY2D_POINTER) : CUresult; stdcall;

	//
	// brief Copies memory for 3D arrays
	//
	// Perform a 3D memory copy according to the parameters specified in
	// pCopy. The CUDA_MEMCPY3D structure is defined as:
	//
	// begin of code:
	// CUDA_MEMCPY3D_st = record
	//		srcXInBytes : size_t;			// Source X in bytes
	//		srcY : size_t;					// Source Y
	//		srcZ : size_t;					// Source Z
	//		srcLOD : size_t;			  	// Source LOD
	//		srcMemoryType : CUmemorytype; 	// Source memory type (host, device, array)
	//		srcHost : pointer;				// Source host pointer
	//		srcDevice : CUdeviceptr;	  	// Source device pointer
	//		srcArray : CUarray;				// Source array reference
	//		reserved0 : pointer;			// Must be NULL
	//		srcPitch : size_t;				// Source pitch (ignored when src is array)
	//		srcHeight : size_t;		   		// Source height (ignored when src is array; may be 0 if Depth==1)
	//
	//		dstXInBytes : size_t;		 	// Destination X in bytes
	//		dstY : size_t;					// Destination Y
	//		dstZ : size_t;					// Destination Z
	//		dstLOD : size_t;			  	// Destination LOD
	//		dstMemoryType : CUmemorytype; 	// Destination memory type (host, device, array)
	//		dstHost : pointer;			  	// Destination host pointer
	//		dstDevice : CUdeviceptr;	  	// Destination device pointer
	//		dstArray : CUarray ;		   	// Destination array reference
	//		reserved1 : pointer;			// Must be NULL
	//		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
	//		dstHeight : size_t;		   		// Destination height (ignored when dst is array; may be 0 if Depth==1)
	//
	//		WidthInBytes : size_t;			// Width of 3D memory copy in bytes
	//		Height : size_t;			  	// Height of 3D memory copy
	// 		Depth : size_t;			   		// Depth of 3D memory copy
	// end;
	// CUDA_MEMCPY3D = CUDA_MEMCPY3D_st;
	// end of code.
	// where:
	// - srcMemoryType and dstMemoryType specify the type of memory of the
	//   source and destination, respectively; CUmemorytype_enum is defined as:
	//
	// begin of code:
	// CUmemorytype_enum =
	// (
	//      CU_MEMORYTYPE_HOST = $01,
	//      CU_MEMORYTYPE_DEVICE = $02,
	//      CU_MEMORYTYPE_ARRAY = $03,
	//      CU_MEMORYTYPE_UNIFIED = $04
	// );
	// CUmemorytype = CUmemorytype_enum;
	// end of code.
	//
	// If srcMemoryType is CU_MEMORYTYPE_UNIFIED, srcDevice and srcPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  srcArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If srcMemoryType is CU_MEMORYTYPE_HOST, srcHost, srcPitch and
	// srcHeight specify the (host) base address of the source data, the bytes
	// per row, and the height of each 2D slice of the 3D array. srcArray is
	// ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_DEVICE, srcDevice, srcPitch and
	// srcHeight specify the (device) base address of the source data, the bytes
	// per row, and the height of each 2D slice of the 3D array. srcArray is
	// ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_ARRAY, srcArray specifies the
	// handle of the source data. srcHost, srcDevice, srcPitch and
	// srcHeight are ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_UNIFIED, dstDevice and dstPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  dstArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If dstMemoryType is CU_MEMORYTYPE_HOST, dstHost and dstPitch
	// specify the (host) base address of the destination data, the bytes per row,
	// and the height of each 2D slice of the 3D array. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_DEVICE, dstDevice and dstPitch
	// specify the (device) base address of the destination data, the bytes per
	// row, and the height of each 2D slice of the 3D array. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_ARRAY, dstArray specifies the
	// handle of the destination data. dstHost, dstDevice, dstPitch and
	// dstHeight are ignored.
	//
	// - srcXInBytes, srcY and srcZ specify the base address of the source
	//   data for the copy.
	//
	// For host pointers, the starting address is
	// begin of code:
	//  void* Start = (void*)((char*)srcHost+(srcZ*srcHeight+srcY)*srcPitch + srcXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr Start = srcDevice+(srcZ*srcHeight+srcY)*srcPitch+srcXInBytes;
	// end of code.
	//
	// For CUDA arrays, srcXInBytes must be evenly divisible by the array
	// element size.
	//
	// - dstXInBytes, dstY and dstZ specify the base address of the
	//   destination data for the copy.
	//
	// For host pointers, the base address is
	// begin of code:
	//  void* dstStart = (void*)((char*)dstHost+(dstZ*dstHeight+dstY)*dstPitch + dstXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr dstStart = dstDevice+(dstZ*dstHeight+dstY)*dstPitch+dstXInBytes;
	// end of code.
	//
	// For CUDA arrays, dstXInBytes must be evenly divisible by the array
	// element size.
	//
	// - WidthInBytes, Height and Depth specify the width (in bytes), height
	//   and depth of the 3D copy being performed.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	// - If specified, srcHeight must be greater than or equal to Height +
	//   srcY, and dstHeight must be greater than or equal to Height + dstY.
	//
	// cuMemcpy3D() returns an error if any pitch is greater than the maximum
	// allowed (CU_DEVICE_ATTRIBUTE_MAX_PITCH).
	//
	// The srcLOD and dstLOD members of the CUDA_MEMCPY3D structure must be
	// set to 0.
	//
	// param pCopy - Parameters for the memory copy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy3D = function(const pCopy : CUDA_MEMCPY3D_POINTER) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Copies memory between contexts
	//
	// Perform a 3D memory copy according to the parameters specified in
	// pCopy. See the definition of the CUDA_MEMCPY3D_PEER structure
	// for documentation of its parameters.
	//
	// Note that this function is synchronous with respect to the host only if
	// the source or destination memory is of type CU_MEMORYTYPE_HOST.
	// Note also that this copy is serialized with respect all pending and future
	// asynchronous work in to the current context, the copy's source context,
	// and the copy's destination context (use cuMemcpy3DPeerAsync to avoid
	// this synchronization).
	//
	// param pCopy - Parameters for the memory copy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy3DPeer = function(const pCopy : CUDA_MEMCPY3D_PEER_POINTER) : CUresult; stdcall;

	//
	// brief Copies memory asynchronously
	//
	// Copies data between two pointers.
	// dst and src are base pointers of the destination and source, respectively.
	// ByteCount specifies the number of bytes to copy.
	// Note that this function infers the type of the transfer (host to host, host to
	//   device, device to device, or device to host) from the pointer values.  This
	//   function is only allowed in contexts which support unified addressing.
	// Note that this function is asynchronous and can optionally be associated to
	//   a stream by passing a non-zero hStream argument
	//
	// param dst       - Destination unified virtual address space pointer
	// param src       - Source unified virtual address space pointer
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyAsync = function(dst : CUdeviceptr; src : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Copies device memory between two contexts asynchronously.
	//
	// Copies from device memory in one context to device memory in another
	// context. dstDevice is the base device pointer of the destination memory
	// and dstContext is the destination context. srcDevice is the base
	// device pointer of the source memory and srcContext is the source pointer.
	// ByteCount specifies the number of bytes to copy.  Note that this function
	// is asynchronous with respect to the host and all work in other streams in
	// other devices.
	//
	// param dstDevice  - Destination device pointer
	// param dstContext - Destination context
	// param srcDevice  - Source device pointer
	// param srcContext - Source context
	// param ByteCount  - Size of memory copy in bytes
	// param hStream    - Stream identifier
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyPeerAsync = function
	(
		dstDevice : CUdeviceptr;
		dstContext : CUcontext;
		srcDevice : CUdeviceptr;
		srcContext : CUcontext;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Copies memory from Host to Device
	//
	// Copies from host memory to device memory. dstDevice and srcHost are
	// the base addresses of the destination and source, respectively. ByteCount
	// specifies the number of bytes to copy.
	//
	// cuMemcpyHtoDAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero hStream argument. It only works on
	// page-locked memory and returns an error if a pointer to pageable memory is
	// passed as input.
	//
	// param dstDevice - Destination device pointer
	// param srcHost   - Source host pointer
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyHtoDAsync = function(dstDevice : CUdeviceptr; const srcHost : pointer; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Copies memory from Device to Host
	//
	// Copies from device to host memory. dstHost and srcDevice specify the
	// base pointers of the destination and source, respectively. ByteCount
	// specifies the number of bytes to copy.
	//
	// cuMemcpyDtoHAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero hStream argument. It only works on
	// page-locked memory and returns an error if a pointer to pageable memory is
	// passed as input.
	//
	// param dstHost   - Destination host pointer
	// param srcDevice - Source device pointer
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyDtoHAsync = function(dstHost : pointer; srcDevice : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Copies memory from Device to Device
	//
	// Copies from device memory to device memory. dstDevice and srcDevice
	// are the base pointers of the destination and source, respectively.
	// ByteCount specifies the number of bytes to copy. Note that this function
	// is asynchronous and can optionally be associated to a stream by passing a
	// non-zero hStream argument
	//
	// param dstDevice - Destination device pointer
	// param srcDevice - Source device pointer
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyDtoDAsync = function(dstDevice : CUdeviceptr; srcDevice : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Copies memory from Host to Array
	//
	// Copies from host memory to a 1D CUDA array. dstArray and dstOffset
	// specify the CUDA array handle and starting offset in bytes of the
	// destination data. srcHost specifies the base address of the source.
	// ByteCount specifies the number of bytes to copy.
	//
	// cuMemcpyHtoAAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero hStream argument. It only works on
	// page-locked memory and returns an error if a pointer to pageable memory is
	// passed as input.
	//
	// param dstArray  - Destination array
	// param dstOffset - Offset in bytes of destination array
	// param srcHost   - Source host pointer
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyHtoAAsync = function
	(
		dstArray : CUarray;
		dstOffset : size_t;
		const srcHost : pointer;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

	//
	// brief Copies memory from Array to Host
	//
	// Copies from one 1D CUDA array to host memory. dstHost specifies the base
	// pointer of the destination. srcArray and srcOffset specify the CUDA
	// array handle and starting offset in bytes of the source data.
	// ByteCount specifies the number of bytes to copy.
	//
	// cuMemcpyAtoHAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument. It only works on
	// page-locked host memory and returns an error if a pointer to pageable
	// memory is passed as input.
	//
	// param dstHost   - Destination pointer
	// param srcArray  - Source array
	// param srcOffset - Offset in bytes of source array
	// param ByteCount - Size of memory copy in bytes
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpyAtoHAsync = function
	(
		dstHost : pointer;
		srcArray : CUarray;
		srcOffset : size_t;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

	//
	// brief Copies memory for 2D arrays
	//
	// Perform a 2D memory copy according to the parameters specified in pCopy.
	// The CUDA_MEMCPY2D structure is defined as:
	//
	// begin of code:
	//	CUDA_MEMCPY2D_st = record
	//		srcXInBytes : size_t;			// Source X in bytes
	//		srcY : size_t;					// Source Y
	//
	//		srcMemoryType : CUmemorytype;	// Source memory type (host, device, array)
	//		srcHost : pointer;				// Source host pointer
	//
	//		srcDevice : CUdeviceptr;	  	// Source device pointer
	//		srcArray : CUarray;				// Source array reference
	//		srcPitch : size_t;				// Source pitch (ignored when src is array)
	//
	//		dstXInBytes : size_t;			// Destination X in bytes
	//		dstY : size_t;					// Destination Y
	//
	//		dstMemoryType : CUmemorytype;	// Destination memory type (host, device, array)
	//		dstHost : pointer;			  	// Destination host pointer
	//		dstDevice : CUdeviceptr;	  	// Destination device pointer
	//		dstArray : CUarray;		   		// Destination array reference
	//		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
	//
	//		WidthInBytes : size_t;			// Width of 2D memory copy in bytes
	//		Height : size_t;		  		// Height of 2D memory copy
	//	end;
	//	CUDA_MEMCPY2D = CUDA_MEMCPY2D_st;
	// end of code.
	// where:
	// - srcMemoryType and dstMemoryType specify the type of memory of the
	//   source and destination, respectively; CUmemorytype_enum is defined as:
	//
	// begin of code:
	// CUmemorytype_enum =
	// (
	//      CU_MEMORYTYPE_HOST = $01,
	//      CU_MEMORYTYPE_DEVICE = $02,
	//      CU_MEMORYTYPE_ARRAY = $03,
	//      CU_MEMORYTYPE_UNIFIED = $04
	// );
	// CUmemorytype = CUmemorytype_enum;
	// end of code.
	//
	// If srcMemoryType is CU_MEMORYTYPE_HOST, srcHost and srcPitch
	// specify the (host) base address of the source data and the bytes per row to
	// apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_UNIFIED, srcDevice and srcPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  srcArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If srcMemoryType is CU_MEMORYTYPE_DEVICE, srcDevice and srcPitch
	// specify the (device) base address of the source data and the bytes per row
	// to apply. srcArray is ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_ARRAY, srcArray specifies the
	// handle of the source data. srcHost, srcDevice and srcPitch are
	// ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_UNIFIED, dstDevice and dstPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  dstArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If dstMemoryType is CU_MEMORYTYPE_HOST, dstHost and dstPitch
	// specify the (host) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_DEVICE, dstDevice and dstPitch
	// specify the (device) base address of the destination data and the bytes per
	// row to apply. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_ARRAY, dstArray specifies the
	// handle of the destination data. dstHost, dstDevice and dstPitch are
	// ignored.
	//
	// - srcXInBytes and srcY specify the base address of the source data for
	//   the copy.
	//
	// For host pointers, the starting address is
	// begin of code:
	//  void* Start = (void*)((char*)srcHost+srcY*srcPitch + srcXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr Start = srcDevice+srcY*srcPitch+srcXInBytes;
	// end of code.
	//
	// For CUDA arrays, srcXInBytes must be evenly divisible by the array
	// element size.
	//
	// - dstXInBytes and dstY specify the base address of the destination data
	//   for the copy.
	//
	// For host pointers, the base address is
	// begin of code:
	//  void* dstStart = (void*)((char*)dstHost+dstY*dstPitch + dstXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr dstStart = dstDevice+dstY*dstPitch+dstXInBytes;
	// end of code.
	//
	// For CUDA arrays, dstXInBytes must be evenly divisible by the array
	// element size.
	//
	// - WidthInBytes and Height specify the width (in bytes) and height of
	//   the 2D copy being performed.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	// - If specified, srcHeight must be greater than or equal to Height +
	//   srcY, and dstHeight must be greater than or equal to Height + dstY.
	//
	// cuMemcpy2D() returns an error if any pitch is greater than the maximum
	// allowed (CU_DEVICE_ATTRIBUTE_MAX_PITCH). cuMemAllocPitch() passes back
	// pitches that always work with cuMemcpy2D(). On intra-device memory copies
	// (device to device, CUDA array to device, CUDA array to CUDA array),
	// cuMemcpy2D() may fail for pitches not computed by cuMemAllocPitch().
	// cuMemcpy2DUnaligned() does not have this restriction, but may run
	// significantly slower in the cases where cuMemcpy2D() would have returned
	// an error code.
	//
	// cuMemcpy2DAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero hStream argument. It only works on
	// page-locked host memory and returns an error if a pointer to pageable
	// memory is passed as input.
	//
	// param pCopy   - Parameters for the memory copy
	// param hStream - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy2DAsync = function(const pCopy : CUDA_MEMCPY2D_POINTER; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Copies memory for 3D arrays
	//
	// Perform a 3D memory copy according to the parameters specified in
	// pCopy. The CUDA_MEMCPY3D structure is defined as:
	//
	// begin of code:
	// CUDA_MEMCPY3D_st = record
	//		srcXInBytes : size_t;			// Source X in bytes
	//		srcY : size_t;					// Source Y
	//		srcZ : size_t;					// Source Z
	//		srcLOD : size_t;			  	// Source LOD
	//		srcMemoryType : CUmemorytype; 	// Source memory type (host, device, array)
	//		srcHost : pointer;				// Source host pointer
	//		srcDevice : CUdeviceptr;	  	// Source device pointer
	//		srcArray : CUarray;				// Source array reference
	//		reserved0 : pointer;			// Must be NULL
	//		srcPitch : size_t;				// Source pitch (ignored when src is array)
	//		srcHeight : size_t;		   		// Source height (ignored when src is array; may be 0 if Depth==1)
	//
	//		dstXInBytes : size_t;		 	// Destination X in bytes
	//		dstY : size_t;					// Destination Y
	//		dstZ : size_t;					// Destination Z
	//		dstLOD : size_t;			  	// Destination LOD
	//		dstMemoryType : CUmemorytype; 	// Destination memory type (host, device, array)
	//		dstHost : pointer;			  	// Destination host pointer
	//		dstDevice : CUdeviceptr;	  	// Destination device pointer
	//		dstArray : CUarray ;		   	// Destination array reference
	//		reserved1 : pointer;			// Must be NULL
	//		dstPitch : size_t;				// Destination pitch (ignored when dst is array)
	//		dstHeight : size_t;		   		// Destination height (ignored when dst is array; may be 0 if Depth==1)
	//
	//		WidthInBytes : size_t;			// Width of 3D memory copy in bytes
	//		Height : size_t;			  	// Height of 3D memory copy
	// 		Depth : size_t;			   		// Depth of 3D memory copy
	// end;
	// CUDA_MEMCPY3D = CUDA_MEMCPY3D_st;
	// end of code.
	// where:
	// - srcMemoryType and dstMemoryType specify the type of memory of the
	//   source and destination, respectively; CUmemorytype_enum is defined as:
	//
	// begin of code:
	// CUmemorytype_enum =
	// (
	//      CU_MEMORYTYPE_HOST = $01,
	//      CU_MEMORYTYPE_DEVICE = $02,
	//      CU_MEMORYTYPE_ARRAY = $03,
	//      CU_MEMORYTYPE_UNIFIED = $04
	// );
	// CUmemorytype = CUmemorytype_enum;
	// end of code.
	//
	// If srcMemoryType is CU_MEMORYTYPE_UNIFIED, srcDevice and srcPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  srcArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If srcMemoryType is CU_MEMORYTYPE_HOST, srcHost, srcPitch and
	// srcHeight specify the (host) base address of the source data, the bytes
	// per row, and the height of each 2D slice of the 3D array. srcArray is
	// ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_DEVICE, srcDevice, srcPitch and
	// srcHeight specify the (device) base address of the source data, the bytes
	// per row, and the height of each 2D slice of the 3D array. srcArray is
	// ignored.
	//
	// If srcMemoryType is CU_MEMORYTYPE_ARRAY, srcArray specifies the
	// handle of the source data. srcHost, srcDevice, srcPitch and
	// srcHeight are ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_UNIFIED, dstDevice and dstPitch
	//   specify the (unified virtual address space) base address of the source data
	//   and the bytes per row to apply.  dstArray is ignored.
	// This value may be used only if unified addressing is supported in the calling
	//   context.
	//
	// If dstMemoryType is CU_MEMORYTYPE_HOST, dstHost and dstPitch
	// specify the (host) base address of the destination data, the bytes per row,
	// and the height of each 2D slice of the 3D array. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_DEVICE, dstDevice and dstPitch
	// specify the (device) base address of the destination data, the bytes per
	// row, and the height of each 2D slice of the 3D array. dstArray is ignored.
	//
	// If dstMemoryType is CU_MEMORYTYPE_ARRAY, dstArray specifies the
	// handle of the destination data. dstHost, dstDevice, dstPitch and
	// dstHeight are ignored.
	//
	// - srcXInBytes, srcY and srcZ specify the base address of the source
	//   data for the copy.
	//
	// For host pointers, the starting address is
	// begin of code:
	//  void* Start = (void*)((char*)srcHost+(srcZ*srcHeight+srcY)*srcPitch + srcXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr Start = srcDevice+(srcZ*srcHeight+srcY)*srcPitch+srcXInBytes;
	// end of code.
	//
	// For CUDA arrays, srcXInBytes must be evenly divisible by the array
	// element size.
	//
	// - dstXInBytes, dstY and dstZ specify the base address of the
	//   destination data for the copy.
	//
	// For host pointers, the base address is
	// begin of code:
	//  void* dstStart = (void*)((char*)dstHost+(dstZ*dstHeight+dstY)*dstPitch + dstXInBytes);
	// end of code.
	//
	// For device pointers, the starting address is
	// begin of code:
	//  CUdeviceptr dstStart = dstDevice+(dstZ*dstHeight+dstY)*dstPitch+dstXInBytes;
	// end of code.
	//
	// For CUDA arrays, dstXInBytes must be evenly divisible by the array
	// element size.
	//
	// - WidthInBytes, Height and Depth specify the width (in bytes), height
	//   and depth of the 3D copy being performed.
	// - If specified, srcPitch must be greater than or equal to WidthInBytes +
	//   srcXInBytes, and dstPitch must be greater than or equal to
	//   WidthInBytes + dstXInBytes.
	// - If specified, srcHeight must be greater than or equal to Height +
	//   srcY, and dstHeight must be greater than or equal to Height + dstY.
	//
	// cuMemcpy3D() returns an error if any pitch is greater than the maximum
	// allowed (CU_DEVICE_ATTRIBUTE_MAX_PITCH).
	//
	// cuMemcpy3DAsync() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero hStream argument. It only works on
	// page-locked host memory and returns an error if a pointer to pageable
	// memory is passed as input.
	//
	// The srcLOD and dstLOD members of the CUDA_MEMCPY3D structure must be
	// set to 0.
	//
	// param pCopy - Parameters for the memory copy
	// param hStream - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy3DAsync = function(const pCopy : CUDA_MEMCPY3D_POINTER; hStream : CUstream) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Copies memory between contexts asynchronously.
	//
	// Perform a 3D memory copy according to the parameters specified in
	// pCopy.  See the definition of the CUDA_MEMCPY3D_PEER structure
	// for documentation of its parameters.
	//
	// param pCopy - Parameters for the memory copy
	// param hStream - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemcpy3DPeerAsync = function(const pCopy : CUDA_MEMCPY3D_PEER_POINTER; hStream : CUstream) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Initializes device memory
	//
	// Sets the memory range of N 8-bit values to the specified value
	// uc.
	//
	// param dstDevice - Destination device pointer
	// param uc        - Value to set
	// param N         - Number of elements
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD8 = function(dstDevice : CUdeviceptr; uc : byte; N : size_t) : CUresult; stdcall;

	//
	// brief Initializes device memory
	//
	// Sets the memory range of N 16-bit values to the specified value
	// us.
	//
	// param dstDevice - Destination device pointer
	// param us        - Value to set
	// param N         - Number of elements
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD16 = function(dstDevice : CUdeviceptr; us : word; N : size_t) : CUresult; stdcall;

	//
	// brief Initializes device memory
	//
	// Sets the memory range of N 32-bit values to the specified value
	// ui.
	//
	// param dstDevice - Destination device pointer
	// param ui        - Value to set
	// param N         - Number of elements
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD32 = function(dstDevice : CUdeviceptr; ui : longword; N : size_t) : CUresult; stdcall;

	//
	// brief Initializes device memory
	//
	// Sets the 2D memory range of Width 8-bit values to the specified value
	// uc. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param uc        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D8 = function(dstDevice : CUdeviceptr; dstPitch : size_t; uc : byte; Width : size_t; Height : size_t) : CUresult; stdcall;

	//
	// brief Initializes device memory
	//
	// Sets the 2D memory range of Width 16-bit values to the specified value
	// us. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param us        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D16 = function(dstDevice : CUdeviceptr; dstPitch : size_t; us : word; Width : size_t; Height : size_t) : CUresult; stdcall;

	//
	// brief Initializes device memory
	//
	// Sets the 2D memory range of Width 32-bit values to the specified value
	// ui. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param ui        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D32 = function(dstDevice : CUdeviceptr; dstPitch : size_t; ui : longword; Width : size_t; Height : size_t) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the memory range of N 8-bit values to the specified value
	// uc.
	//
	// cuMemsetD8Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param uc        - Value to set
	// param N         - Number of elements
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD8Async = function(dstDevice : CUdeviceptr; uc : byte; N : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the memory range of N 16-bit values to the specified value
	// us.
	//
	// cuMemsetD16Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param us        - Value to set
	// param N         - Number of elements
	// param hStream   - Stream identifier
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD16Async = function(dstDevice : CUdeviceptr; us : word; N : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the memory range of N 32-bit values to the specified value
	// ui.
	//
	// cuMemsetD32Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param ui        - Value to set
	// param N         - Number of elements
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD32Async = function(dstDevice : CUdeviceptr; ui : longword; N : size_t; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the 2D memory range of Width 8-bit values to the specified value
	// uc. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// cuMemsetD2D8Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param uc        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D8Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		uc : byte;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the 2D memory range of Width 16-bit values to the specified value
	// us. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// cuMemsetD2D16Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param us        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D16Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		us : word;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

	//
	// brief Sets device memory
	//
	// Sets the 2D memory range of Width 32-bit values to the specified value
	// ui. Height specifies the number of rows to set, and dstPitch
	// specifies the number of bytes between each row. This function performs
	// fastest when the pitch is one that has been passed back by
	// cuMemAllocPitch().
	//
	// cuMemsetD2D32Async() is asynchronous and can optionally be associated to a
	// stream by passing a non-zero stream argument.
	//
	// param dstDevice - Destination device pointer
	// param dstPitch  - Pitch of destination device pointer
	// param ui        - Value to set
	// param Width     - Width of row
	// param Height    - Number of rows
	// param hStream   - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuMemsetD2D32Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		ui : longword;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;

	//
	// brief Creates a 1D or 2D CUDA array
	//
	// Creates a CUDA array according to the CUDA_ARRAY_DESCRIPTOR structure
	// pAllocateArray and returns a handle to the new CUDA array in pHandle.
	// The CUDA_ARRAY_DESCRIPTOR is defined as:
	// begin of code:
	// 	CUDA_ARRAY_DESCRIPTOR_st = record
	// 		Width : size_t;             // Width of array
	//		Height : size_t;            // Height of array
	//		Format : CUarray_format;    // Array format
	//		NumChannels : longword;		// Channels per array element
	//	end;
	//	CUDA_ARRAY_DESCRIPTOR = CUDA_ARRAY_DESCRIPTOR_st;
	// end of code.
	// where:
	//
	// - Width, and Height are the width, and height of the CUDA array (in
	// elements); the CUDA array is one-dimensional if height is 0, two-dimensional
	// otherwise;
	// - Format specifies the format of the elements; CUarray_format is
	// defined as:
	// begin of code:
	//	CUarray_format_enum =
	//	(
	//		CU_AD_FORMAT_UNSIGNED_INT8  = $01, // Unsigned 8-bit integers
	//		CU_AD_FORMAT_UNSIGNED_INT16 = $02, // Unsigned 16-bit integers
	//		CU_AD_FORMAT_UNSIGNED_INT32 = $03, // Unsigned 32-bit integers
	//		CU_AD_FORMAT_SIGNED_INT8    = $08, // Signed 8-bit integers
	//		CU_AD_FORMAT_SIGNED_INT16   = $09, // Signed 16-bit integers
	//		CU_AD_FORMAT_SIGNED_INT32   = $0a, // Signed 32-bit integers
	//		CU_AD_FORMAT_HALF           = $10, // 16-bit floating point
	//		CU_AD_FORMAT_FLOAT          = $20  // 32-bit floating point
	//	);
	//	CUarray_format = CUarray_format_enum;
	// end of code.
	// - NumChannels specifies the number of packed components per CUDA array
	// element; it may be 1, 2, or 4;
	//
	// Here are examples of CUDA array descriptions:
	//
	// Description for a CUDA array of 2048 floats:
	// begin of code:
	//	CUDA_ARRAY_DESCRIPTOR desc;
	//	desc.Format = CU_AD_FORMAT_FLOAT;
	// 	desc.NumChannels = 1;
	//	desc.Width = 2048;
	//	desc.Height = 1;
	// end of code.
	//
	// Description for a 64 x 64 CUDA array of floats:
	// begin of code:
	//	CUDA_ARRAY_DESCRIPTOR desc;
	//	desc.Format = CU_AD_FORMAT_FLOAT;
	//	desc.NumChannels = 1;
	//	desc.Width = 64;
	//	desc.Height = 64;
	// end of code.
	//
	// Description for a width x height CUDA array of 64-bit, 4x16-bit
	// float16's:
	// begin of code:
	//	CUDA_ARRAY_DESCRIPTOR desc;
	//	desc.FormatFlags = CU_AD_FORMAT_HALF;
	//	desc.NumChannels = 4;
	//	desc.Width = width;
	//	desc.Height = height;
	// end of code.
	//
	// Description for a width x height CUDA array of 16-bit elements, each
	// of which is two 8-bit unsigned chars:
	// begin of code:
	//	CUDA_ARRAY_DESCRIPTOR arrayDesc;
	//	desc.FormatFlags = CU_AD_FORMAT_UNSIGNED_INT8;
	//	desc.NumChannels = 2;
	//	desc.Width = width;
	//	desc.Height = height;
	// end of code.
	//
	// param pHandle        - Returned array
	// param pAllocateArray - Array descriptor
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_UNKNOWN
	//
	TcuArrayCreate = function(var pHandle : CUarray; const pAllocateArray : CUDA_ARRAY_DESCRIPTOR_POINTER ) : CUresult; stdcall;

	//
	// brief Get a 1D or 2D CUDA array descriptor
	//
	// Returns in pArrayDescriptor a descriptor containing information on the
	// format and dimensions of the CUDA array hArray. It is useful for
	// subroutines that have been passed a CUDA array, but need to know the CUDA
	// array parameters for validation or other purposes.
	//
	// param pArrayDescriptor - Returned array descriptor
	// param hArray           - Array to get descriptor of
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_HANDLE
	//
	TcuArrayGetDescriptor = function(var pArrayDescriptor : CUDA_ARRAY_DESCRIPTOR; hArray : CUarray) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Destroys a CUDA array
	//
	// Destroys the CUDA array hArray.
	//
	// param hArray - Array to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_ARRAY_IS_MAPPED
	//
	TcuArrayDestroy = function(hArray : CUarray) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Creates a 3D CUDA array
	//
	// Creates a CUDA array according to the CUDA_ARRAY3D_DESCRIPTOR structure
	// pAllocateArray and returns a handle to the new CUDA array in pHandle.
	// The CUDA_ARRAY3D_DESCRIPTOR is defined as:
	//
	// begin of code:
	//	CUDA_ARRAY3D_DESCRIPTOR_st = record
	//		Width : size_t;             // Width of 3D array
	//		Height : size_t;            // Height of 3D array
	//		Depth : size_t;             // Depth of 3D array
	//		Format : CUarray_format;    // Array format
	//		NumChannels : longword; // Channels per array element
	//		Flags : longword;       // Flags
	//	end;
	//	CUDA_ARRAY3D_DESCRIPTOR = CUDA_ARRAY3D_DESCRIPTOR_st;
	// end of code.
	// where:
	//
	// - Width, Height, and Depth are the width, height, and depth of the
	// CUDA array (in elements); the CUDA array is one-dimensional if height and
	// depth are 0, two-dimensional if depth is 0, and three-dimensional otherwise;
	// If the CUDA_ARRAY3D_LAYERED flag is set, then the CUDA array is a collection of
	// layers, where Depth indicates the number of layers. Each layer is a 1D array
	// if Height is 0, and a 2D array otherwise.
	// - Format specifies the format of the elements; CUarray_format is
	// defined as:
	// begin of code:
	//	CUarray_format_enum =
	//	(
	//		CU_AD_FORMAT_UNSIGNED_INT8  = $01, // Unsigned 8-bit integers
	//		CU_AD_FORMAT_UNSIGNED_INT16 = $02, // Unsigned 16-bit integers
	//		CU_AD_FORMAT_UNSIGNED_INT32 = $03, // Unsigned 32-bit integers
	//		CU_AD_FORMAT_SIGNED_INT8    = $08, // Signed 8-bit integers
	//		CU_AD_FORMAT_SIGNED_INT16   = $09, // Signed 16-bit integers
	//		CU_AD_FORMAT_SIGNED_INT32   = $0a, // Signed 32-bit integers
	//		CU_AD_FORMAT_HALF           = $10, // 16-bit floating point
	//		CU_AD_FORMAT_FLOAT          = $20  // 32-bit floating point
	//	);
	//	CUarray_format = CUarray_format_enum;
	// end of code.
	// - NumChannels specifies the number of packed components per CUDA array
	// element; it may be 1, 2, or 4;
	// - Flags may be set to
	//   - CUDA_ARRAY3D_LAYERED to enable creation of layered CUDA arrays. If this flag is set,
	//     Depth specifies the number of layers, not the depth of a 3D array.
	//   - CUDA_ARRAY3D_SURFACE_LDST to enable surface references to be bound to the CUDA array.
	//     If this flag is not set, cuSurfRefSetArray will fail when attempting to bind the CUDA array
	//     to a surface reference.
	//
	// Here are examples of CUDA array descriptions:
	//
	// Description for a CUDA array of 2048 floats:
	// begin of code:
	//	CUDA_ARRAY3D_DESCRIPTOR desc;
	//	desc.Format = CU_AD_FORMAT_FLOAT;
	//	desc.NumChannels = 1;
	//	desc.Width = 2048;
	//	desc.Height = 0;
	//	desc.Depth = 0;
	// end of code.
	//
	// Description for a 64 x 64 CUDA array of floats:
	// begin of code:
	//	CUDA_ARRAY3D_DESCRIPTOR desc;
	//	desc.Format = CU_AD_FORMAT_FLOAT;
	//	desc.NumChannels = 1;
	//	desc.Width = 64;
	//	desc.Height = 64;
	//	desc.Depth = 0;
	// end of code.
	//
	// Description for a width x height x depth CUDA array of 64-bit,
	// 4x16-bit float16's:
	// begin of code:
	//	CUDA_ARRAY3D_DESCRIPTOR desc;
	//	desc.FormatFlags = CU_AD_FORMAT_HALF;
	//	desc.NumChannels = 4;
	//	desc.Width = width;
	//	desc.Height = height;
	//	desc.Depth = depth;
	// end of code.
	//
	// param pHandle        - Returned array
	// param pAllocateArray - 3D array descriptor
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY,
	// CUDA_ERROR_UNKNOWN
	//
	TcuArray3DCreate = function(var pHandle : CUarray; const pAllocateArray : CUDA_ARRAY3D_DESCRIPTOR_POINTER ) : CUresult; stdcall;

	//
	// brief Get a 3D CUDA array descriptor
	//
	// Returns in *pArrayDescriptor a descriptor containing information on the
	// format and dimensions of the CUDA array hArray. It is useful for
	// subroutines that have been passed a CUDA array, but need to know the CUDA
	// array parameters for validation or other purposes.
	//
	// This function may be called on 1D and 2D arrays, in which case the Height
	// and/or Depth members of the descriptor struct will be set to 0.
	//
	// param pArrayDescriptor - Returned 3D array descriptor
	// param hArray           - 3D array to get descriptor of
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_HANDLE
	//
	TcuArray3DGetDescriptor = function(var pArrayDescriptor : CUDA_ARRAY3D_DESCRIPTOR; hArray : CUarray) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

	//
	// This section describes the unified addressing functions of the
	// low-level CUDA driver application programming interface.
	//

	// Overview
	//
	// CUDA devices can share a unified address space with the host.
	// For these devices there is no distinction between a device
	// pointer and a host pointer -- the same pointer value may be
	// used to access memory from the host program and from a kernel
	// running on the device (with exceptions enumerated below).
	//
	// Supported Platforms
	//
	// Whether or not a device supports unified addressing may be
	// queried by calling cuDeviceGetAttribute() with the device
	// attribute CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING.
	//
	// Unified addressing is automatically enabled in 64-bit processes
	// on devices with compute capability greater than or equal to 2.0.
	//
	// Unified addressing is not yet supported on Windows Vista or
	// Windows 7 for devices that do not use the TCC driver model.
	//
	// Looking Up Information from Pointer Values
	//
	// It is possible to look up information about the memory which backs a
	// pointer value.  For instance, one may want to know if a pointer points
	// to host or device memory.  As another example, in the case of device
	// memory, one may want to know on which CUDA device the memory
	// resides.  These properties may be queried using the function
	// cuPointerGetAttribute()
	//
	// Because pointers are unique, it is not necessary to specify information
	// about the pointers specified to the various copy functions in the
	// CUDA API.  The function cuMemcpy() may be used to perform a copy
	// between two pointers, ignoring whether they point to host or device
	// memory (making cuMemcpyHtoD(), cuMemcpyDtoD(), and cuMemcpyDtoH()
	// unnecessary for devices supporting unified addressing).  For
	// multidimensional copies, the memory type CU_MEMORYTYPE_UNIFIED may be
	// used to specify that the CUDA driver should infer the location of the
	// pointer from its value.
	//
	// Automatic Mapping of Host Allocated Host Memory
	//
	// All host memory allocated in all contexts using cuMemAllocHost() and
	// cuMemHostAlloc() is always directly accessible from all contexts on
	// all devices that support unified addressing.  This is the case regardless
	// of whether or not the flags CU_MEMHOSTALLOC_PORTABLE and
	// CU_MEMHOSTALLOC_DEVICEMAP are specified.
	//
	// The pointer value through which allocated host memory may be accessed
	// in kernels on all devices that support unified addressing is the same
	// as the pointer value through which that memory is accessed on the host,
	// so it is not necessary to call cuMemHostGetDevicePointer() to get the device
	// pointer for these allocations.
	//
	// Note that this is not the case for memory allocated using the flag
	// CU_MEMHOSTALLOC_WRITECOMBINED, as discussed below.
	//
	// Automatic Registration of Peer Memory
	//
	// Upon enabling direct access from a context that supports unified addressing
	// to another peer context that supports unified addressing using
	// cuCtxEnablePeerAccess() all memory allocated in the peer context using
	// cuMemAlloc() and cuMemAllocPitch() will immediately be accessible
	// by the current context.  The device pointer value through
	// which any peer memory may be accessed in the current context
	// is the same pointer value through which that memory may be
	// accessed in the peer context.
	//
	// Exceptions, Disjoint Addressing
	//
	// Not all memory may be accessed on devices through the same pointer
	// value through which they are accessed on the host.  These exceptions
	// are host memory registered using cuMemHostRegister() and host memory
	// allocated using the flag CU_MEMHOSTALLOC_WRITECOMBINED.  For these
	// exceptions, there exists a distinct host and device address for the
	// memory.  The device address is guaranteed to not overlap any valid host
	// pointer range and is guaranteed to have the same value across all
	// contexts that support unified addressing.
	//
	// This device address may be queried using cuMemHostGetDevicePointer()
	// when a context using unified addressing is current.  Either the host
	// or the unified device pointer value may be used to refer to this memory
	// through cuMemcpy() and similar functions using the
	// CU_MEMORYTYPE_UNIFIED memory type.
	//

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Returns information about a pointer
	//
	// The supported attributes are:
	//
	// - CU_POINTER_ATTRIBUTE_CONTEXT:
	//
	//      Returns in *data the CUcontext in which ptr was allocated or
	//      registered.
	//      The type of data must be CUcontext *.
	//
	//      If ptr was not allocated by, mapped by, or registered with
	//      a CUcontext which uses unified virtual addressing then
	//      CUDA_ERROR_INVALID_VALUE is returned.
	//
	// - CU_POINTER_ATTRIBUTE_MEMORY_TYPE:
	//
	//      Returns in *data the physical memory type of the memory that
	//      ptr addresses as a CUmemorytype enumerated value.
	//      The type of data must be unsigned int.
	//
	//      If ptr addresses device memory then *data is set to
	//      CU_MEMORYTYPE_DEVICE.  The particular CUdevice on which the
	//      memory resides is the CUdevice of the CUcontext returned by the
	//      CU_POINTER_ATTRIBUTE_CONTEXT attribute of  ptr.
	//
	//      If ptr addresses host memory then *data is set to
	//      CU_MEMORYTYPE_HOST.
	//
	//      If ptr was not allocated by, mapped by, or registered with
	//      a CUcontext which uses unified virtual addressing then
	//      CUDA_ERROR_INVALID_VALUE is returned.
	//
	//      If the current CUcontext does not support unified virtual
	//      addressing then CUDA_ERROR_INVALID_CONTEXT is returned.
	//
	// - CU_POINTER_ATTRIBUTE_DEVICE_POINTER:
	//
	//      Returns in *data the device pointer value through which
	//       ptr may be accessed by kernels running in the current
	//      CUcontext.
	//      The type of data must be CUdeviceptr *.
	//
	//      If there exists no device pointer value through which
	//      kernels running in the current CUcontext may access
	//       ptr then CUDA_ERROR_INVALID_VALUE is returned.
	//
	//      If there is no current CUcontext then
	//      CUDA_ERROR_INVALID_CONTEXT is returned.
	//
	//      Except in the exceptional disjoint addressing cases discussed
	//      below, the value returned in *data will equal the input
	//      value ptr.
	//
	// - CU_POINTER_ATTRIBUTE_HOST_POINTER:
	//
	//      Returns in *data the host pointer value through which
	//      ptr may be accessed by by the host program.
	//      The type of  data must be void **.
	//      If there exists no host pointer value through which
	//      the host program may directly access  ptr then
	//      CUDA_ERROR_INVALID_VALUE is returned.
	//
	//      Except in the exceptional disjoint addressing cases discussed
	//      below, the value returned in *data will equal the input
	//      value ptr.
	//
	//
	//
	// Note that for most allocations in the unified virtual address space
	// the host and device pointer for accessing the allocation will be the
	// same.  The exceptions to this are
	//  - user memory registered using cuMemHostRegister
	//  - host memory allocated using cuMemHostAlloc with the
	//    CU_MEMHOSTALLOC_WRITECOMBINED flag
	// For these types of allocation there will exist separate, disjoint host
	// and device addresses for accessing the allocation.  In particular
	//  - The host address will correspond to an invalid unmapped device address
	//    (which will result in an exception if accessed from the device)
	//  - The device address will correspond to an invalid unmapped host address
	//    (which will result in an exception if accessed from the host).
	// For these types of allocations, querying CU_POINTER_ATTRIBUTE_HOST_POINTER
	// and CU_POINTER_ATTRIBUTE_DEVICE_POINTER may be used to retrieve the host
	// and device addresses from either address.
	//
	// param data      - Returned pointer attribute value
	// param attribute - Pointer attribute to query
	// param ptr       - Pointer
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuPointerGetAttribute = function(var data : pointer; attribute : CUpointer_attribute; ptr : CUdeviceptr ) : CUresult; stdcall;

	// could maybe be changed to but I am not sure:
	// this would allow integers to be passed as well, but other incorrect types as well which is less save.
//	TcuPointerGetAttribute = function(var data; attribute : CUpointer_attribute; ptr : CUdeviceptr ) : CUresult; stdcall;

	// a second function variable could also be used which would simply return a longword which is type compatible with CUdeviceptr ;)
	// so might as well put that there... not yet sure ;)
//	TcuPointerGetAttributeLongword = function(var data : longword; attribute : CUpointer_attribute; ptr : CUdeviceptr ) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	//
	// This section describes the stream management functions of the low-level CUDA
	// driver application programming interface.
	//

	//
	// brief Create a stream
	//
	// Creates a stream and returns a handle in phStream. Flags is required
	// to be 0.
	//
	// param phStream - Returned newly created stream
	// param Flags    - Parameters for stream creation (must be 0)
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	TcuStreamCreate = function(var phStream : CUstream; Flags : longword) : CUresult; stdcall;

	//
	// brief Make a compute stream wait on an event
	//
	// Makes all future work submitted to hStream wait until hEvent
	// reports completion before beginning execution.  This synchronization
	// will be performed efficiently on the device.  The event hEvent may
	// be from a different context than hStream, in which case this function
	// will perform cross-device synchronization.
	//
	// The stream hStream will wait only for the completion of the most recent
	// host call to cuEventRecord() on hEvent.  Once this call has returned,
	// any functions (including cuEventRecord() and cuEventDestroy()) may be
	// called on hEvent again, and the subsequent calls will not have any
	// effect on hStream.
	//
	// If hStream is 0 (the NULL stream) any future work submitted in any stream
	// will wait for hEvent to complete before beginning execution. This
	// effectively creates a barrier for all future work submitted to the context.
	//
	// If cuEventRecord() has not been called on hEvent, this call acts as if
	// the record has already completed, and so is a functional no-op.
	//
	// param hStream - Stream to wait
	// param hEvent  - Event to wait on (may not be NULL)
	// param Flags   - Parameters for the operation (must be 0)
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	TcuStreamWaitEvent = function(hStream : CUstream; hEvent : CUevent; Flags : longword) : CUresult; stdcall;

	//
	// brief Determine status of a compute stream
	//
	// Returns CUDA_SUCCESS if all operations in the stream specified by
	// hStream have completed, or CUDA_ERROR_NOT_READY if not.
	//
	// param hStream - Stream to query status of
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_NOT_READY
	//
	TcuStreamQuery = function(hStream : CUstream) : CUresult; stdcall;

	//
	// brief Wait until a stream's tasks are completed
	//
	// Waits until the device has completed all operations in the stream specified
	// by hStream. If the context was created with the
	// CU_CTX_SCHED_BLOCKING_SYNC flag, the CPU thread will block until the
	// stream is finished with all of its tasks.
	//
	// param hStream - Stream to wait for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE
	//
	TcuStreamSynchronize = function(hStream : CUstream) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Destroys a stream
	//
	// Destroys the stream specified by hStream.
	//
	// In the case that the device is still doing work in the stream hStream
	// when cuStreamDestroy() is called, the function will return immediately
	// and the resources associated with hStream will be released automatically
	// once the device has completed all work in hStream.
	//
	// param hStream - Stream to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	TcuStreamDestroy = function(hStream : CUstream) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	//
	// This section describes the event management functions of the low-level CUDA
	// driver application programming interface.
	//

	// brief Creates an event
	//
	// Creates an event phEvent with the flags specified via Flags. Valid flags
	// include:
	// - CU_EVENT_DEFAULT: Default event creation flag.
	// - CU_EVENT_BLOCKING_SYNC: Specifies that the created event should use blocking
	//   synchronization.  A CPU thread that uses cuEventSynchronize() to wait on
	//   an event created with this flag will block until the event has actually
	//   been recorded.
	// - CU_EVENT_DISABLE_TIMING: Specifies that the created event does not need
	//   to record timing data.  Events created with this flag specified and
	//   the CU_EVENT_BLOCKING_SYNC flag not specified will provide the best
	//   performance when used with cuStreamWaitEvent() and cuEventQuery().
	//
	// param phEvent - Returns newly created event
	// param Flags   - Event creation flags
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_OUT_OF_MEMORY
	TcuEventCreate = function(var phEvent : CUevent; Flags : longword) : CUresult; stdcall;

	//
	// brief Records an event
	//
	// Records an event. If hStream is non-zero, the event is recorded after all
	// preceding operations in hStream have been completed; otherwise, it is
	// recorded after all preceding operations in the CUDA context have been
	// completed. Since operation is asynchronous, cuEventQuery and/or
	// cuEventSynchronize() must be used to determine when the event has actually
	// been recorded.
	//
	// If cuEventRecord() has previously been called on hEvent, then this
	// call will overwrite any existing state in hEvent.  Any subsequent calls
	// which examine the status of hEvent will only examine the completion of
	// this most recent call to cuEventRecord().
	//
	// It is necessary that hEvent and hStream be created on the same context.
	//
	// param hEvent  - Event to record
	// param hStream - Stream to record event for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE
	TcuEventRecord = function(hEvent : CUevent; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Queries an event's status
	//
	// Query the status of all device work preceding the most recent
	// call to cuEventRecord() (in the appropriate compute streams,
	// as specified by the arguments to cuEventRecord()).
	//
	// If this work has successfully been completed by the device, or if
	// cuEventRecord() has not been called on hEvent, then CUDA_SUCCESS is
	// returned. If this work has not yet been completed by the device then
	// CUDA_ERROR_NOT_READY is returned.
	//
	// param hEvent - Event to query
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_NOT_READY
	//
	TcuEventQuery = function(hEvent : CUevent) : CUresult; stdcall;

	//
	// brief Waits for an event to complete
	//
	// Wait until the completion of all device work preceding the most recent
	// call to cuEventRecord() (in the appropriate compute streams, as specified
	// by the arguments to cuEventRecord()).
	//
	// If cuEventRecord() has not been called on hEvent, CUDA_SUCCESS is
	// returned immediately.
	//
	// Waiting for an event that was created with the CU_EVENT_BLOCKING_SYNC
	// flag will cause the calling CPU thread to block until the event has
	// been completed by the device.  If the CU_EVENT_BLOCKING_SYNC flag has
	// not been set, then the CPU thread will busy-wait until the event has
	// been completed by the device.
	//
	// param hEvent - Event to wait for
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE
	//
	TcuEventSynchronize = function(hEvent : CUevent) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Destroys an event
	//
	// Destroys the event specified by hEvent.
	//
	// In the case that hEvent has been recorded but has not yet been completed
	// when cuEventDestroy() is called, the function will return immediately and
	// the resources associated with hEvent will be released automatically once
	// the device has completed hEvent.
	//
	// param hEvent - Event to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE
	//
	TcuEventDestroy = function(hEvent : CUevent) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// brief Computes the elapsed time between two events
	//
	// Computes the elapsed time between two events (in milliseconds with a
	// resolution of around 0.5 microseconds).
	//
	// If either event was last recorded in a non-NULL stream, the resulting time
	// may be greater than expected (even if both used the same stream handle). This
	// happens because the cuEventRecord() operation takes place asynchronously
	// and there is no guarantee that the measured latency is actually just between
	// the two events. Any number of other different stream operations could execute
	// in between the two measured events, thus altering the timing in a significant
	// way.
	//
	// If cuEventRecord() has not been called on either event then
	// CUDA_ERROR_INVALID_HANDLE is returned. If cuEventRecord() has been called
	// on both events but one or both of them has not yet been completed (that is,
	// cuEventQuery() would return CUDA_ERROR_NOT_READY on at least one of the
	// events), CUDA_ERROR_NOT_READY is returned. If either event was created with
	// the CU_EVENT_DISABLE_TIMING flag, then this function will return
	// CUDA_ERROR_INVALID_HANDLE.
	//
	// param pMilliseconds - Time between hStart and hEnd in ms
	// param hStart        - Starting event
	// param hEnd          - Ending event
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_NOT_READY
	//
	TcuEventElapsedTime = function(var pMilliseconds : float; hStart : CUevent; hEnd : CUevent) : CUresult; stdcall;

// ==============================
// === CUDA Execution Control ===
// ==============================

	//
	// This section describes the execution control functions of the low-level CUDA
	// driver application programming interface.
	//

	//
	// brief Returns information about a function
	//
	// Returns in pi the integer value of the attribute attrib on the kernel
	// given by hfunc. The supported attributes are:
	// - CU_FUNC_ATTRIBUTE_MAX_THREADS_PER_BLOCK: The maximum number of threads
	//   per block, beyond which a launch of the function would fail. This number
	//   depends on both the function and the device on which the function is
	//   currently loaded.
	// - CU_FUNC_ATTRIBUTE_SHARED_SIZE_BYTES: The size in bytes of
	//   statically-allocated shared memory per block required by this function.
	//   This does not include dynamically-allocated shared memory requested by
	//   the user at runtime.
	// - CU_FUNC_ATTRIBUTE_CONST_SIZE_BYTES: The size in bytes of user-allocated
	//   constant memory required by this function.
	// - CU_FUNC_ATTRIBUTE_LOCAL_SIZE_BYTES: The size in bytes of local memory
	//   used by each thread of this function.
	// - CU_FUNC_ATTRIBUTE_NUM_REGS: The number of registers used by each thread
	//   of this function.
	// - CU_FUNC_ATTRIBUTE_PTX_VERSION: The PTX virtual architecture version for
	//   which the function was compiled. This value is the major PTX version * 10
	//   + the minor PTX version, so a PTX version 1.3 function would return the
	//   value 13. Note that this may return the undefined value of 0 for cubins
	//   compiled prior to CUDA 3.0.
	// - CU_FUNC_ATTRIBUTE_BINARY_VERSION: The binary architecture version for
	//   which the function was compiled. This value is the major binary
	//   version * 10 + the minor binary version, so a binary version 1.3 function
	//   would return the value 13. Note that this will return a value of 10 for
	//   legacy cubins that do not have a properly-encoded binary architecture
	//   version.
	//
	// param pi     - Returned attribute value
	// param attrib - Attribute requested
	// param hfunc  - Function to query attribute of
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuFuncGetAttribute = function(var pi : integer; attrib : CUfunction_attribute; hfunc : CUfunction) : CUresult; stdcall;

	//
	// brief Sets the preferred cache configuration for a device function
	//
	// On devices where the L1 cache and shared memory use the same hardware
	// resources, this sets through config the preferred cache configuration for
	// the device function hfunc. This is only a preference. The driver will use
	// the requested configuration if possible, but it is free to choose a different
	// configuration if required to execute hfunc.  Any context-wide preference
	// set via cuCtxSetCacheConfig() will be overridden by this per-function
	// setting unless the per-function setting is CU_FUNC_CACHE_PREFER_NONE. In
	// that case, the current context-wide setting will be used.
	//
	// This setting does nothing on devices where the size of the L1 cache and
	// shared memory are fixed.
	//
	// Launching a kernel with a different preference than the most recent
	// preference setting may insert a device-side synchronization point.
	//
	//
	// The supported cache configurations are:
	// - CU_FUNC_CACHE_PREFER_NONE: no preference for shared memory or L1 (default)
	// - CU_FUNC_CACHE_PREFER_SHARED: prefer larger shared memory and smaller L1 cache
	// - CU_FUNC_CACHE_PREFER_L1: prefer larger L1 cache and smaller shared memory
	//
	// param hfunc  - Kernel to configure cache for
	// param config - Requested cache configuration
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT
	//
	TcuFuncSetCacheConfig = function(hfunc : CUfunction; config : CUfunc_cache) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	//
	// brief Launches a CUDA function
	//
	// Invokes the kernel f on a gridDimX x gridDimY x gridDimZ
	// grid of blocks. Each block contains blockDimX x blockDimY x
	// blockDimZ threads.
	//
	// sharedMemBytes sets the amount of dynamic shared memory that will be
	// available to each thread block.
	//
	// cuLaunchKernel() can optionally be associated to a stream by passing a
	// non-zero hStream argument.
	//
	// Kernel parameters to f can be specified in one of two ways:
	//
	// 1) Kernel parameters can be specified via kernelParams. If f
	// has N parameters, then kernelParams needs to be an array of N
	// pointers.  Each of kernelParams[0] through kernelParams[N-1]
	// must point to a region of memory from which the actual kernel
	// parameter will be copied.  The number of kernel parameters and their
	// offsets and sizes do not need to be specified as that information is
	// retrieved directly from the kernel's image.
	//
	// 2) Kernel parameters can also be packaged by the application into
	// a single buffer that is passed in via the extra parameter.
	// This places the burden on the application of knowing each kernel
	// parameter's size and alignment/padding within the buffer.  Here is
	// an example of using the extra parameter in this manner:
	// begin of code:
	//	size_t argBufferSize;
	//	char argBuffer[256];
	//
	//	// populate argBuffer and argBufferSize
	//
	//	void *config[] = {
	//		CU_LAUNCH_PARAM_BUFFER_POINTER, argBuffer,
	//		CU_LAUNCH_PARAM_BUFFER_SIZE,    &argBufferSize,
	//		CU_LAUNCH_PARAM_END
	//	};
	//	status = cuLaunchKernel(f, gx, gy, gz, bx, by, bz, sh, s, NULL, config);
	// end of code.
	//
	// The extra parameter exists to allow cuLaunchKernel to take
	// additional less commonly used arguments. extra specifies a list of
	// names of extra settings and their corresponding values.  Each extra
	// setting name is immediately followed by the corresponding value. The
	// list must be terminated with either NULL or CU_LAUNCH_PARAM_END.
	//
	// - CU_LAUNCH_PARAM_END, which indicates the end of the extra
	//   array;
	// - CU_LAUNCH_PARAM_BUFFER_POINTER, which specifies that the next
	//   value in extra will be a pointer to a buffer containing all
	//   the kernel parameters for launching kernel f;
	// - CU_LAUNCH_PARAM_BUFFER_SIZE, which specifies that the next
	//   value in extra will be a pointer to a size_t containing the
	//   size of the buffer specified with CU_LAUNCH_PARAM_BUFFER_POINTER;
	//
	// The error CUDA_ERROR_INVALID_VALUE will be returned if kernel
	// parameters are specified with both kernelParams and extra
	// (i.e. both kernelParams and extra are non-NULL).
	//
	// Calling cuLaunchKernel() sets persistent function state that is
	// the same as function state set through the following deprecated APIs:
	//
	//  cuFuncSetBlockShape()
	//  cuFuncSetSharedSize()
	//  cuParamSetSize()
	//  cuParamSeti()
	//  cuParamSetf()
	//  cuParamSetv()
	//
	// When the kernel f is launched via cuLaunchKernel(), the previous
	// block shape, shared size and parameter info associated with f
	// is overwritten.
	//
	// Note that to use cuLaunchKernel(), the kernel f must either have
	// been compiled with toolchain version 3.2 or later so that it will
	// contain kernel parameter information, or have no kernel parameters.
	// If either of these conditions is not met, then cuLaunchKernel() will
	// return CUDA_ERROR_INVALID_IMAGE.
	//
	// param f              - Kernel to launch
	// param gridDimX       - Width of grid in blocks
	// param gridDimY       - Height of grid in blocks
	// param gridDimZ       - Depth of grid in blocks
	// param blockDimX      - X dimension of each thread block
	// param blockDimY      - Y dimension of each thread block
	// param blockDimZ      - Z dimension of each thread block
	// param sharedMemBytes - Dynamic shared-memory size per thread block in bytes
	// param hStream        - Stream identifier
	// param kernelParams   - Array of pointers to kernel parameters
	// param extra          - Extra options
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_IMAGE,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_LAUNCH_FAILED,
	// CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES,
	// CUDA_ERROR_LAUNCH_TIMEOUT,
	// CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuLaunchKernel = function
	(
		f : CUfunction;
		gridDimX : longword;
		gridDimY : longword;
		gridDimZ : longword;
		blockDimX : longword;
		blockDimY : longword;
		blockDimZ : longword;
		sharedMemBytes : longword;
		hStream : CUstream;
//		kernelParams : Ppointer;
//		extra : Ppointer
		kernelParams : CUKernelParamArrayPointer;
		extra : CUKernelParamArrayPointer
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//

	//
	// brief Sets the block-dimensions for the function
	//
	// deprecated
	//
	// Specifies the x, y, and z dimensions of the thread blocks that are
	// created when the kernel given by hfunc is launched.
	//
	// param hfunc - Kernel to specify dimensions of
	// param x     - X dimension
	// param y     - Y dimension
	// param z     - Z dimension
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuFuncSetBlockShape = function(hfunc : CUfunction; x : integer; y : integer; z : integer) : CUresult; stdcall;

	//
	// brief Sets the dynamic shared-memory size for the function
	//
	// deprecated
	//
	// Sets through bytes the amount of dynamic shared memory that will be
	// available to each thread block when the kernel given by hfunc is launched.
	//
	// param hfunc - Kernel to specify dynamic shared-memory size for
	// param bytes - Dynamic shared-memory size per thread in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuFuncSetSharedSize = function(hfunc : CUfunction; bytes : longword) : CUresult; stdcall;

	//
	// brief Sets the parameter size for the function
	//
	// deprecated
	//
	// Sets through numbytes the total size in bytes needed by the function
	// parameters of the kernel corresponding to hfunc.
	//
	// param hfunc    - Kernel to set parameter size for
	// param numbytes - Size of parameter list in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuParamSetSize = function(hfunc : CUfunction; numbytes : longword) : CUresult; stdcall;

	//
	// brief Adds an integer parameter to the function's argument list
	//
	// deprecated
	//
	// Sets an integer parameter that will be specified the next time the
	// kernel corresponding to hfunc will be invoked. offset is a byte offset.
	//
	// param hfunc  - Kernel to add parameter to
	// param offset - Offset to add parameter to argument list
	// param value  - Value of parameter
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuParamSeti = function(hfunc : CUfunction; offset : integer; value : longword) : CUresult; stdcall;

	//
	// brief Adds a floating-point parameter to the function's argument list
	//
	// deprecated
	//
	// Sets a floating-point parameter that will be specified the next time the
	// kernel corresponding to hfunc will be invoked. offset is a byte offset.
	//
	// param hfunc  - Kernel to add parameter to
	// param offset - Offset to add parameter to argument list
	// param value  - Value of parameter
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuParamSetf = function(hfunc : CUfunction; offset : integer; value : float) : CUresult; stdcall;

	//
	// brief Adds arbitrary data to the function's argument list
	//
	// deprecated
	//
	// Copies an arbitrary amount of data (specified in numbytes) from ptr
	// into the parameter space of the kernel corresponding to hfunc. offset
	// is a byte offset.
	//
	// param hfunc    - Kernel to add data to
	// param offset   - Offset to add data to argument list
	// param ptr      - Pointer to arbitrary data
	// param numbytes - Size of data to copy in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuParamSetv = function(hfunc : CUfunction; offset : integer; ptr : pointer; numbytes : longword) : CUresult; stdcall;

	//
	// brief Launches a CUDA function
	//
	// deprecated
	//
	// Invokes the kernel f on a 1 x 1 x 1 grid of blocks. The block
	// contains the number of threads specified by a previous call to
	// cuFuncSetBlockShape().
	//
	// param f - Kernel to launch
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_LAUNCH_FAILED,
	// CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES,
	// CUDA_ERROR_LAUNCH_TIMEOUT,
	// CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuLaunch = function(f : CUfunction) : CUresult; stdcall;

	//
	// brief Launches a CUDA function
	//
	// deprecated
	//
	// Invokes the kernel f on a grid_width x grid_height grid of
	// blocks. Each block contains the number of threads specified by a previous
	// call to cuFuncSetBlockShape().
	//
	// param f           - Kernel to launch
	// param grid_width  - Width of grid in blocks
	// param grid_height - Height of grid in blocks
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_LAUNCH_FAILED,
	// CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES,
	// CUDA_ERROR_LAUNCH_TIMEOUT,
	// CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuLaunchGrid = function(f : CUfunction; grid_width : integer; grid_height : integer) : CUresult; stdcall;

	//
	// brief Launches a CUDA function
	//
	// deprecated
	//
	// Invokes the kernel f on a grid_width x grid_height grid of
	// blocks. Each block contains the number of threads specified by a previous
	// call to cuFuncSetBlockShape().
	//
	// cuLaunchGridAsync() can optionally be associated to a stream by passing a
	// non-zero hStream argument.
	//
	// param f           - Kernel to launch
	// param grid_width  - Width of grid in blocks
	// param grid_height - Height of grid in blocks
	// param hStream     - Stream identifier
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_LAUNCH_FAILED,
	// CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES,
	// CUDA_ERROR_LAUNCH_TIMEOUT,
	// CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING,
	// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED
	//
	TcuLaunchGridAsync = function(f : CUfunction; grid_width : integer; grid_height : integer; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Adds a texture-reference to the function's argument list
	//
	// deprecated
	//
	// Makes the CUDA array or linear memory bound to the texture reference
	// hTexRef available to a device program as a texture. In this version of
	// CUDA, the texture-reference must be obtained via cuModuleGetTexRef() and
	// the texunit parameter must be set to CU_PARAM_TR_DEFAULT.
	//
	// param hfunc   - Kernel to add texture-reference to
	// param texunit - Texture unit (must be CU_PARAM_TR_DEFAULT)
	// param hTexRef - Texture-reference to add to argument list
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuParamSetTexRef = function(hfunc : CUfunction; texunit : integer; hTexRef : CUtexref) : CUresult; stdcall;

// =========================================
// === CUDA Texture Reference Management ===
// =========================================

	//
	// This section describes the texture reference management functions of the
	// low-level CUDA driver application programming interface.
	//

	//
	// brief Binds an array as a texture reference
	//
	// Binds the CUDA array hArray to the texture reference hTexRef. Any
	// previous address or CUDA array state associated with the texture reference
	// is superseded by this function. Flags must be set to
	// CU_TRSA_OVERRIDE_FORMAT. Any CUDA array previously bound to hTexRef is
	// unbound.
	//
	// param hTexRef - Texture reference to bind
	// param hArray  - Array to bind
	// param Flags   - Options (must be CU_TRSA_OVERRIDE_FORMAT)
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetArray = function(hTexRef : CUtexref; hArray : CUarray; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Binds an address as a texture reference
	//
	// Binds a linear address range to the texture reference hTexRef. Any
	// previous address or CUDA array state associated with the texture reference
	// is superseded by this function. Any memory previously bound to hTexRef
	// is unbound.
	//
	// Since the hardware enforces an alignment requirement on texture base
	// addresses, cuTexRefSetAddress() passes back a byte offset in
	// ByteOffset that must be applied to texture fetches in order to read from
	// the desired memory. This offset must be divided by the texel size and
	// passed to kernels that read from the texture so they can be applied to the
	// tex1Dfetch() function.
	//
	// If the device memory pointer was returned from cuMemAlloc(), the offset
	// is guaranteed to be 0 and NULL may be passed as the ByteOffset parameter.
	//
	// param ByteOffset - Returned byte offset
	// param hTexRef    - Texture reference to bind
	// param dptr       - Device pointer to bind
	// param bytes      - Size of memory to bind in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetAddress = function(var ByteOffset : size_t; hTexRef : CUtexref; dptr : CUdeviceptr; bytes : size_t) : CUresult; stdcall;

	//
	// brief Binds an address as a 2D texture reference
	//
	// Binds a linear address range to the texture reference hTexRef. Any
	// previous address or CUDA array state associated with the texture reference
	// is superseded by this function. Any memory previously bound to hTexRef
	// is unbound.
	//
	// Using a tex2D() function inside a kernel requires a call to either
	// cuTexRefSetArray() to bind the corresponding texture reference to an
	// array, or cuTexRefSetAddress2D() to bind the texture reference to linear
	// memory.
	//
	// Function calls to cuTexRefSetFormat() cannot follow calls to
	// cuTexRefSetAddress2D() for the same texture reference.
	//
	// It is required that dptr be aligned to the appropriate hardware-specific
	// texture alignment. You can query this value using the device attribute
	// CU_DEVICE_ATTRIBUTE_TEXTURE_ALIGNMENT. If an unaligned dptr is
	// supplied, CUDA_ERROR_INVALID_VALUE is returned.
	//
	// param hTexRef - Texture reference to bind
	// param desc    - Descriptor of CUDA array
	// param dptr    - Device pointer to bind
	// param Pitch   - Line pitch in bytes
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetAddress2D = function
	(
		hTexRef : CUtexref;
		const desc : CUDA_ARRAY_DESCRIPTOR_POINTER;
		dptr : CUdeviceptr;
		Pitch : size_t
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Sets the format for a texture reference
	//
	// Specifies the format of the data to be read by the texture reference
	// hTexRef. fmt and NumPackedComponents are exactly analogous to the
	// Format and NumChannels members of the CUDA_ARRAY_DESCRIPTOR structure:
	// They specify the format of each component and the number of components per
	// array element.
	//
	// param hTexRef             - Texture reference
	// param fmt                 - Format to set
	// param NumPackedComponents - Number of components per array element
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetFormat = function(hTexRef : CUtexref; fmt : CUarray_format; NumPackedComponents : integer) : CUresult; stdcall;

	//
	// brief Sets the addressing mode for a texture reference
	//
	// Specifies the addressing mode am for the given dimension dim of the
	// texture reference hTexRef. If dim is zero, the addressing mode is
	// applied to the first parameter of the functions used to fetch from the
	// texture; if dim is 1, the second, and so on. CUaddress_mode is defined
	// as:
	// begin of code
	//	CUaddress_mode_enum =
	//	(
	//		CU_TR_ADDRESS_MODE_WRAP = 0,
	//		CU_TR_ADDRESS_MODE_CLAMP = 1,
	//		CU_TR_ADDRESS_MODE_MIRROR = 2,
	//		CU_TR_ADDRESS_MODE_BORDER = 3
	//	);
	//	CUaddress_mode = CUaddress_mode_enum;
	// end of code.
	//
	// Note that this call has no effect if hTexRef is bound to linear memory.
	// Also, if the flag, CU_TRSF_NORMALIZED_COORDINATES, is not set, the only
	// supported address mode is CU_TR_ADDRESS_MODE_CLAMP.
	//
	// param hTexRef - Texture reference
	// param dim     - Dimension
	// param am      - Addressing mode to set
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetAddressMode = function(hTexRef : CUtexref; dim : integer; am : CUaddress_mode) : CUresult; stdcall;

	//
	// brief Sets the filtering mode for a texture reference
	//
	// Specifies the filtering mode fm to be used when reading memory through
	// the texture reference hTexRef. CUfilter_mode_enum is defined as:
	//
	// begin of code:
	//	CUfilter_mode_enum =
	//	(
	//		CU_TR_FILTER_MODE_POINT = 0,
	//		CU_TR_FILTER_MODE_LINEAR = 1
	//	);
	//	CUfilter_mode = CUfilter_mode_enum;
	// end of code.
	//
	// Note that this call has no effect if hTexRef is bound to linear memory.
	//
	// param hTexRef - Texture reference
	// param fm      - Filtering mode to set
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetFilterMode = function(hTexRef : CUtexref; fm : CUfilter_mode) : CUresult; stdcall;

	//
	// brief Sets the flags for a texture reference
	//
	// Specifies optional flags via Flags to specify the behavior of data
	// returned through the texture reference hTexRef. The valid flags are:
	//
	// - CU_TRSF_READ_AS_INTEGER, which suppresses the default behavior of
	//   having the texture promote integer data to floating point data in the
	//   range [0, 1];
	// - CU_TRSF_NORMALIZED_COORDINATES, which suppresses the default behavior
	//   of having the texture coordinates range from [0, Dim) where Dim is the
	//   width or height of the CUDA array. Instead, the texture coordinates
	//   [0, 1.0) reference the entire breadth of the array dimension;
	//
	// param hTexRef - Texture reference
	// param Flags   - Optional flags to set
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefSetFlags = function(hTexRef : CUtexref; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Gets the address associated with a texture reference
	//
	// Returns in pdptr the base address bound to the texture reference
	// hTexRef, or returns CUDA_ERROR_INVALID_VALUE if the texture reference
	// is not bound to any device memory range.
	//
	// param pdptr   - Returned device address
	// param hTexRef - Texture reference
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefGetAddress = function(var pdptr : CUdeviceptr; hTexRef : CUtexref) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Gets the array bound to a texture reference
	//
	// Returns in phArray the CUDA array bound to the texture reference
	// hTexRef, or returns CUDA_ERROR_INVALID_VALUE if the texture reference
	// is not bound to any CUDA array.
	//
	// param phArray - Returned array
	// param hTexRef - Texture reference
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefGetArray = function(var phArray : CUarray; hTexRef : CUtexref) : CUresult; stdcall;

	//
	// brief Gets the addressing mode used by a texture reference
	//
	// Returns in pam the addressing mode corresponding to the
	// dimension dim of the texture reference hTexRef. Currently, the only
	// valid value for dim are 0 and 1.
	//
	// param pam     - Returned addressing mode
	// param hTexRef - Texture reference
	// param dim     - Dimension
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefGetAddressMode = function(var pam : CUaddress_mode; hTexRef : CUtexref; dim : integer) : CUresult; stdcall;

	//
	// brief Gets the filter-mode used by a texture reference
	//
	// Returns in pfm the filtering mode of the texture reference
	// hTexRef.
	//
	// param pfm     - Returned filtering mode
	// param hTexRef - Texture reference
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefGetFilterMode = function(var pfm : CUfilter_mode; hTexRef : CUtexref) : CUresult; stdcall;

	//
	// brief Gets the format used by a texture reference
	//
	// Returns in pFormat and pNumChannels the format and number
	// of components of the CUDA array bound to the texture reference hTexRef.
	// If pFormat or pNumChannels is NULL, it will be ignored.
	//
	// param pFormat      - Returned format
	// param pNumChannels - Returned number of components
	// param hTexRef      - Texture reference
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	// Skybuck comment: incase ignoring parameters is important then the pointer version would be needed, this pointer version is unfinished but gives an idea how to do it.
//	TcuTexRefGetFormat = function( pFormat : ^CUarray_format; pNumChannels : ^integer; hTexRef : CUtexref) : CUresult; stdcall;
	// Skybuck comment: the var parameter/call by reference version which assumes it's not a problem to pass dummy variables.
	// Skybuck comment: setting the variable to zero when passing them in has the same effect as passing nil ;)
	TcuTexRefGetFormat = function( var pFormat : CUarray_format; var pNumChannels : integer; hTexRef : CUtexref) : CUresult; stdcall;

	//
	// brief Gets the flags used by a texture reference
	//
	// Returns in pFlags the flags of the texture reference \p hTexRef.
	//
	// param pFlags  - Returned flags
	// param hTexRef - Texture reference
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefGetFlags = function(var pFlags : longword; hTexRef : CUtexref) : CUresult; stdcall;

	//
	// This section describes the deprecated texture reference management
	// functions of the low-level CUDA driver application programming interface.
	//

	//
	// brief Creates a texture reference
	//
	// deprecated
	//
	// Creates a texture reference and returns its handle in pTexRef. Once
	// created, the application must call cuTexRefSetArray() or
	// cuTexRefSetAddress() to associate the reference with allocated memory.
	// Other texture reference functions are used to specify the format and
	// interpretation (addressing, filtering, etc.) to be used when the memory is
	// read through this texture reference.
	//
	// param pTexRef - Returned texture reference
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefCreate = function(var pTexRef : CUtexref) : CUresult; stdcall;

	//
	// brief Destroys a texture reference
	//
	// deprecated
	//
	// Destroys the texture reference specified by hTexRef.
	//
	// param hTexRef - Texture reference to destroy
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuTexRefDestroy = function(hTexRef : CUtexref) : CUresult; stdcall;

// =========================================
// === CUDA Surface Reference Management ===
// =========================================

	//
	// This section describes the surface reference management functions of the
	// low-level CUDA driver application programming interface.
	//

	//
	// brief Sets the CUDA array for a surface reference.
	//
	// Sets the CUDA array hArray to be read and written by the surface reference
	// hSurfRef. Any previous CUDA array state associated with the surface
	// reference is superseded by this function. Flags must be set to 0.
	// The CUDA_ARRAY3D_SURFACE_LDST flag must have been set for the CUDA array.
	// Any CUDA array previously bound to hSurfRef is unbound.
	//
	// param hSurfRef - Surface reference handle
	// param hArray - CUDA array handle
	// param Flags - set to 0
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuSurfRefSetArray = function(hSurfRef : CUsurfref; hArray : CUarray; Flags : longword) : CUresult; stdcall;

	//
	// brief Passes back the CUDA array bound to a surface reference.
	//
	// Returns in phArray the CUDA array bound to the surface reference
	// hSurfRef, or returns CUDA_ERROR_INVALID_VALUE if the surface reference
	// is not bound to any CUDA array.
	//
	// param phArray - Surface reference handle
	// param hSurfRef - Surface reference handle
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuSurfRefGetArray = function( var phArray : CUarray; hSurfRef : CUsurfref) : CUresult; stdcall;

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	//
	// This section describes the direct peer context memory access functions
	// of the low-level CUDA driver application programming interface.
	//

	//
	// brief Queries if a device may directly access a peer device's memory.
	//
	// Returns in canAccessPeer a value of 1 if contexts on dev are capable of
	// directly accessing memory from contexts on peerDev and 0 otherwise.
	// If direct access of peerDev from dev is possible, then access may be
	// enabled on two specific contexts by calling cuCtxEnablePeerAccess().
	//
	// param canAccessPeer - Returned access capability
	// param dev           - Device from which allocations on peerDev are to
	//                        be directly accessed.
	// param peerDev       - Device on which the allocations to be directly accessed
	//                        by dev reside.
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_DEVICE
	//
	TcuDeviceCanAccessPeer = function(var canAccessPeer : integer; dev : CUdevice; peerDev : CUdevice) : CUresult; stdcall;

	//
	// brief Enables direct access to memory allocations in a peer context.
	//
	// If both the current context and peerContext are on devices which support unified
	// addressing (as may be queried using CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING), then
	// on success all allocations from peerContext will immediately be accessible
	// by the current context.  See CUDA_UNIFIED for additional
	// details.
	//
	// Note that access granted by this call is unidirectional and that in order to access
	// memory from the current context in peerContext, a separate symmetric call
	// to cuCtxEnablePeerAccess() is required.
	//
	// Returns CUDA_ERROR_INVALID_DEVICE if cuDeviceCanAccessPeer() indicates
	// that the CUdevice of the current context cannot directly access memory
	// from the CUdevice of peerContext.
	//
	// Returns CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED if direct access of
	// peerContext from the current context has already been enabled.
	//
	// Returns CUDA_ERROR_INVALID_CONTEXT if there is no current context, peerContext
	// is not a valid context, or if the current context is peerContext.
	//
	// Returns CUDA_ERROR_INVALID_VALUE if Flags is not 0.
	//
	// param peerContext - Peer context to enable direct access to from the current context
	// param Flags       - Reserved for future use and must be set to 0
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_DEVICE,
	// CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE
	//
	TcuCtxEnablePeerAccess = function(peerContext : CUcontext; Flags : longword) : CUresult; stdcall;

	//
	// brief Disables direct access to memory allocations in a peer context and
	// unregisters any registered allocations.
	//
	// Returns CUDA_ERROR_PEER_ACCESS_NOT_ENABLED if direct peer access has
	// not yet been enabled from peerContext to the current context.
	//
	// Returns CUDA_ERROR_INVALID_CONTEXT if there is no current context, or if
	// peerContext is not a valid context.
	//
	// param peerContext - Peer context to disable direct access to
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_PEER_ACCESS_NOT_ENABLED,
	// CUDA_ERROR_INVALID_CONTEXT,
	//
	TcuCtxDisablePeerAccess = function(peerContext : CUcontext) : CUresult; stdcall;

{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	//
	// This section describes the graphics interoperability functions of the
	// low-level CUDA driver application programming interface.
	//

	//
	// brief Unregisters a graphics resource for access by CUDA
	//
	// Unregisters the graphics resource resource so it is not accessible by
	// CUDA unless registered again.
	//
	// If resource is invalid then CUDA_ERROR_INVALID_HANDLE is
	// returned.
	//
	// param resource - Resource to unregister
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_UNKNOWN
	//
	TcuGraphicsUnregisterResource = function(resource : CUgraphicsResource) : CUresult; stdcall;

	//
	// brief Get an array through which to access a subresource of a mapped graphics resource.
	//
	// Returns in pArray an array through which the subresource of the mapped
	// graphics resource resource which corresponds to array index arrayIndex
	// and mipmap level mipLevel may be accessed.  The value set in *pArray may
	// change every time that resource is mapped.
	//
	// If resource is not a texture then it cannot be accessed via an array and
	// CUDA_ERROR_NOT_MAPPED_AS_ARRAY is returned.
	// If arrayIndex is not a valid array index for resource then
	// CUDA_ERROR_INVALID_VALUE is returned.
	// If mipLevel is not a valid mipmap level for resource then
	// CUDA_ERROR_INVALID_VALUE is returned.
	// If resource is not mapped then CUDA_ERROR_NOT_MAPPED is returned.
	//
	// param pArray      - Returned array through which a subresource of \p resource may be accessed
	// param resource    - Mapped resource to access
	// param arrayIndex  - Array index for array textures or cubemap face
	//                      index as defined by CUarray_cubemap_face for
	//                      cubemap textures for the subresource to access
	// param mipLevel    - Mipmap level for the subresource to access
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_NOT_MAPPED
	// CUDA_ERROR_NOT_MAPPED_AS_ARRAY
	//
	TcuGraphicsSubResourceGetMappedArray = function
	(
		var pArray : CUarray;
		resource : CUgraphicsResource;
		arrayIndex : longword;
		mipLevel : longword
	) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	//
	// brief Get a device pointer through which to access a mapped graphics resource.
	//
	// Returns in pDevPtr a pointer through which the mapped graphics resource
	// resource may be accessed.
	// Returns in pSize the size of the memory in bytes which may be accessed from that pointer.
	// The value set in pPointer may change every time that resource is mapped.
	//
	// If resource is not a buffer then it cannot be accessed via a pointer and
	// CUDA_ERROR_NOT_MAPPED_AS_POINTER is returned.
	// If resource is not mapped then CUDA_ERROR_NOT_MAPPED is returned.
	//
	// param pDevPtr    - Returned pointer through which resource may be accessed
	// Skybuck: probably a documentation mistake:
	// // param pSize      - Returned size of the buffer accessible starting at *pPointer
	// Skybuck: probably should be:
	// param pSize      - Returned size of the buffer accessible starting at *pDevPtr
	// param resource   - Mapped resource to access
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_NOT_MAPPED
	// CUDA_ERROR_NOT_MAPPED_AS_POINTER
	//
	TcuGraphicsResourceGetMappedPointer = function(var pDevPtr : CUdeviceptr; var pSize : size_t; resource : CUgraphicsResource) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	//
	// brief Set usage flags for mapping a graphics resource
	//
	// Set flags for mapping the graphics resource resource.
	//
	// Changes to flags will take effect the next time resource is mapped.
	// The flags argument may be any of the following:
	//
	// - CU_GRAPHICS_MAP_RESOURCE_FLAGS_NONE: Specifies no hints about how this
	//   resource will be used. It is therefore assumed that this resource will be
	//   read from and written to by CUDA kernels.  This is the default value.
	// - CU_GRAPHICS_MAP_RESOURCE_FLAGS_READONLY: Specifies that CUDA kernels which
	//   access this resource will not write to this resource.
	// - CU_GRAPHICS_MAP_RESOURCE_FLAGS_WRITEDISCARD: Specifies that CUDA kernels
	//   which access this resource will not read from this resource and will
	//   write over the entire contents of the resource, so none of the data
	//   previously stored in the resource will be preserved.
	//
	// If resource is presently mapped for access by CUDA then
	// CUDA_ERROR_ALREADY_MAPPED is returned.
	// If flags is not one of the above values then CUDA_ERROR_INVALID_VALUE is returned.
	//
	// param resource - Registered resource to set flags for
	// param flags    - Parameters for resource mapping
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_VALUE,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_ALREADY_MAPPED
	//
	TcuGraphicsResourceSetMapFlags = function(resource : CUgraphicsResource; flags : longword) : CUresult; stdcall;

	//
	// brief Map graphics resources for access by CUDA
	//
	// Maps the count graphics resources in resources for access by CUDA.
	//
	// The resources in resources may be accessed by CUDA until they
	// are unmapped. The graphics API from which resources were registered
	// should not access any resources while they are mapped by CUDA. If an
	// application does so, the results are undefined.
	//
	// This function provides the synchronization guarantee that any graphics calls
	// issued before cuGraphicsMapResources() will complete before any subsequent CUDA
	// work issued in stream begins.
	//
	// If resources includes any duplicate entries then CUDA_ERROR_INVALID_HANDLE is returned.
	// If any of resources are presently mapped for access by CUDA then CUDA_ERROR_ALREADY_MAPPED is returned.
	//
	// param count      - Number of resources to map
	// param resources  - Resources to map for CUDA usage
	// param hStream    - Stream with which to synchronize
	//
	// returns
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_ALREADY_MAPPED,
	// CUDA_ERROR_UNKNOWN
	//
	TcuGraphicsMapResources = function(count : longword; resources : CUgraphicsResourceArrayPointer; hStream : CUstream) : CUresult; stdcall;

	//
	// brief Unmap graphics resources.
	//
	// Unmaps the count graphics resources in resources.
	//
	// Once unmapped, the resources in resources may not be accessed by CUDA
	// until they are mapped again.
	//
	// This function provides the synchronization guarantee that any CUDA work issued
	// in stream before cuGraphicsUnmapResources() will complete before any
	// subsequently issued graphics work begins.
	//
	//
	// If resources includes any duplicate entries then CUDA_ERROR_INVALID_HANDLE is returned.
	// If any of resources are not presently mapped for access by CUDA then CUDA_ERROR_NOT_MAPPED is returned.
	//
	// param count      - Number of resources to unmap
	// param resources  - Resources to unmap
	// param hStream    - Stream with which to synchronize
	//
	// return
	// CUDA_SUCCESS,
	// CUDA_ERROR_DEINITIALIZED,
	// CUDA_ERROR_NOT_INITIALIZED,
	// CUDA_ERROR_INVALID_CONTEXT,
	// CUDA_ERROR_INVALID_HANDLE,
	// CUDA_ERROR_NOT_MAPPED,
	// CUDA_ERROR_UNKNOWN
	//
	TcuGraphicsUnmapResources = function(count : longword; resources : CUgraphicsResourceArrayPointer; hStream : CUstream) : CUresult; stdcall;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// CUDA Driver API libary routine variable sections

var

// ===========================
// === CUDA Initialization ===
// ===========================

	cuInit : TcuInit;

// ===============================
// === CUDA Version Management ===
// ===============================

	cuDriverGetVersion : TcuDriverGetVersion;

// ==============================
// === CUDA Device Management ===
// ==============================

	cuDeviceGet : TcuDeviceGet;
	cuDeviceGetCount : TcuDeviceGetCount;
	cuDeviceGetName : TcuDeviceGetName;
	cuDeviceComputeCapability : TcuDeviceComputeCapability;

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem : TcuDeviceTotalMem;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuDeviceGetProperties : TcuDeviceGetProperties;
	cuDeviceGetAttribute : TcuDeviceGetAttribute;

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
	cuCtxCreate : TcuCtxCreate;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy : TcuCtxDestroy;
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxAttach : TcuCtxAttach;
	cuCtxDetach : TcuCtxDetach;

{$if __CUDA_API_VERSION >= 4000}
	cuCtxPushCurrent : TcuCtxPushCurrent;
	cuCtxPopCurrent : TcuCtxPopCurrent;
	cuCtxSetCurrent : TcuCtxSetCurrent;
	cuCtxGetCurrent : TcuCtxGetCurrent;
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxGetDevice : TcuCtxGetDevice;
	cuCtxSynchronize : TcuCtxSynchronize;
	cuCtxSetLimit : TcuCtxSetLimit;
	cuCtxGetLimit : TcuCtxGetLimit;
	cuCtxGetCacheConfig : TcuCtxGetCacheConfig;
	cuCtxSetCacheConfig : TcuCtxSetCacheConfig;
	cuCtxGetApiVersion : TcuCtxGetApiVersion;

// ==============================
// === CUDA Module Management ===
// ==============================

	cuModuleLoad : TcuModuleLoad;
	cuModuleLoadData : TcuModuleLoadData;
	cuModuleLoadDataEx : TcuModuleLoadDataEx;
	cuModuleLoadFatBinary : TcuModuleLoadFatBinary;
	cuModuleUnload : TcuModuleUnload;
	cuModuleGetFunction : TcuModuleGetFunction;

{$if __CUDA_API_VERSION >= 3020}
	cuModuleGetGlobal : TcuModuleGetGlobal;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuModuleGetTexRef : TcuModuleGetTexRef;
	cuModuleGetSurfRef : TcuModuleGetSurfRef;

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
	cuMemGetInfo : TcuMemGetInfo;
	cuMemAlloc : TcuMemAlloc;
	cuMemAllocPitch : TcuMemAllocPitch;
	cuMemFree : TcuMemFree;
	cuMemGetAddressRange : TcuMemGetAddressRange;
	cuMemAllocHost : TcuMemAllocHost;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemFreeHost : TcuMemFreeHost;
	cuMemHostAlloc : TcuMemHostAlloc;

{$if __CUDA_API_VERSION >= 3020}
	cuMemHostGetDevicePointer : TcuMemHostGetDevicePointer;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemHostGetFlags : TcuMemHostGetFlags;

{$if __CUDA_API_VERSION >= 4000}
	cuMemHostRegister : TcuMemHostRegister;
	cuMemHostUnregister : TcuMemHostUnregister;
	cuMemcpy : TcuMemcpy;
	cuMemcpyPeer : TcuMemcpyPeer;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoD : TcuMemcpyHtoD;
	cuMemcpyDtoH : TcuMemcpyDtoH;
	cuMemcpyDtoD : TcuMemcpyDtoD;
	cuMemcpyDtoA : TcuMemcpyDtoA;
	cuMemcpyAtoD : TcuMemcpyAtoD;
	cuMemcpyHtoA : TcuMemcpyHtoA;
	cuMemcpyAtoH : TcuMemcpyAtoH;
	cuMemcpyAtoA : TcuMemcpyAtoA;
	cuMemcpy2D : TcuMemcpy2D;
	cuMemcpy2DUnaligned : TcuMemcpy2DUnaligned;
	cuMemcpy3D : TcuMemcpy3D;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeer : TcuMemcpy3DPeer;
	cuMemcpyAsync : TcuMemcpyAsync;
	cuMemcpyPeerAsync : TcuMemcpyPeerAsync;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoDAsync : TcuMemcpyHtoDAsync;
	cuMemcpyDtoHAsync : TcuMemcpyDtoHAsync;
	cuMemcpyDtoDAsync : TcuMemcpyDtoDAsync;
	cuMemcpyHtoAAsync : TcuMemcpyHtoAAsync;
	cuMemcpyAtoHAsync : TcuMemcpyAtoHAsync;
	cuMemcpy2DAsync : TcuMemcpy2DAsync;
	cuMemcpy3DAsync : TcuMemcpy3DAsync;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeerAsync : TcuMemcpy3DPeerAsync;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemsetD8 : TcuMemsetD8;
	cuMemsetD16 : TcuMemsetD16;
	cuMemsetD32 : TcuMemsetD32;
	cuMemsetD2D8 : TcuMemsetD2D8;
	cuMemsetD2D16 : TcuMemsetD2D16;
	cuMemsetD2D32 : TcuMemsetD2D32;
	cuMemsetD8Async : TcuMemsetD8Async;
	cuMemsetD16Async : TcuMemsetD16Async;
	cuMemsetD32Async : TcuMemsetD32Async;
	cuMemsetD2D8Async : TcuMemsetD2D8Async;
	cuMemsetD2D16Async : TcuMemsetD2D16Async;
	cuMemsetD2D32Async : TcuMemsetD2D32Async;
	cuArrayCreate : TcuArrayCreate;
	cuArrayGetDescriptor : TcuArrayGetDescriptor;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuArrayDestroy : TcuArrayDestroy;

{$if __CUDA_API_VERSION >= 3020}
	cuArray3DCreate : TcuArray3DCreate;
	cuArray3DGetDescriptor : TcuArray3DGetDescriptor;
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
	cuPointerGetAttribute : TcuPointerGetAttribute;
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	cuStreamCreate : TcuStreamCreate;
	cuStreamWaitEvent : TcuStreamWaitEvent;
	cuStreamQuery : TcuStreamQuery;
	cuStreamSynchronize : TcuStreamSynchronize;

{$if __CUDA_API_VERSION >= 4000}
	cuStreamDestroy : TcuStreamDestroy;
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	cuEventCreate : TcuEventCreate;
	cuEventRecord : TcuEventRecord;
	cuEventQuery : TcuEventQuery;
	cuEventSynchronize : TcuEventSynchronize;

{$if __CUDA_API_VERSION >= 4000}
	cuEventDestroy : TcuEventDestroy;
{$ifend} // __CUDA_API_VERSION >= 4000
	cuEventElapsedTime : TcuEventElapsedTime;

// ==============================
// === CUDA Execution Control ===
// ==============================
	cuFuncGetAttribute : TcuFuncGetAttribute;
	cuFuncSetCacheConfig : TcuFuncSetCacheConfig;

{$if __CUDA_API_VERSION >= 4000}
	cuLaunchKernel : TcuLaunchKernel;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
	cuFuncSetBlockShape : TcuFuncSetBlockShape;
	cuFuncSetSharedSize : TcuFuncSetSharedSize;
	cuParamSetSize : TcuParamSetSize;
	cuParamSeti : TcuParamSeti;
	cuParamSetf : TcuParamSetf;
	cuParamSetv : TcuParamSetv;
	cuLaunch : TcuLaunch;
	cuLaunchGrid : TcuLaunchGrid;
	cuLaunchGridAsync : TcuLaunchGridAsync;
	cuParamSetTexRef : TcuParamSetTexRef;

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
	cuTexRefSetArray : TcuTexRefSetArray;

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefSetAddress : TcuTexRefSetAddress;
	cuTexRefSetAddress2D : TcuTexRefSetAddress2D;
{$ifend} // __CUDA_API_VERSION >= 3020
	cuTexRefSetFormat : TcuTexRefSetFormat;
	cuTexRefSetAddressMode : TcuTexRefSetAddressMode;
	cuTexRefSetFilterMode : TcuTexRefSetFilterMode;
	cuTexRefSetFlags : TcuTexRefSetFlags;

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefGetAddress : TcuTexRefGetAddress;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuTexRefGetArray : TcuTexRefGetArray;
	cuTexRefGetAddressMode : TcuTexRefGetAddressMode;
	cuTexRefGetFilterMode : TcuTexRefGetFilterMode;
	cuTexRefGetFormat : TcuTexRefGetFormat;
	cuTexRefGetFlags : TcuTexRefGetFlags;
	cuTexRefCreate : TcuTexRefCreate;
	cuTexRefDestroy : TcuTexRefDestroy;

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
	cuSurfRefSetArray : TcuSurfRefSetArray;
	cuSurfRefGetArray : TcuSurfRefGetArray;

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	cuDeviceCanAccessPeer : TcuDeviceCanAccessPeer;
	cuCtxEnablePeerAccess : TcuCtxEnablePeerAccess;
	cuCtxDisablePeerAccess : TcuCtxDisablePeerAccess;
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	cuGraphicsUnregisterResource : TcuGraphicsUnregisterResource;
	cuGraphicsSubResourceGetMappedArray : TcuGraphicsSubResourceGetMappedArray;

{$if __CUDA_API_VERSION >= 3020}
	cuGraphicsResourceGetMappedPointer : TcuGraphicsResourceGetMappedPointer;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuGraphicsResourceSetMapFlags : TcuGraphicsResourceSetMapFlags;
	cuGraphicsMapResources : TcuGraphicsMapResources;
	cuGraphicsUnmapResources : TcuGraphicsUnmapResources;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem_v2 : TcuDeviceTotalMem;
	cuCtxCreate_v2 : TcuCtxCreate;
	cuModuleGetGlobal_v2 : TcuModuleGetGlobal;
	cuMemGetInfo_v2 : TcuMemGetInfo;

	cuMemAlloc_v2 : TcuMemAlloc;
	cuMemAllocPitch_v2 : TcuMemAllocPitch;
	cuMemFree_v2 : TcuMemFree;
	cuMemGetAddressRange_v2 : TcuMemGetAddressRange;
	cuMemAllocHost_v2 : TcuMemAllocHost;
	cuMemHostGetDevicePointer_v2 : TcuMemHostGetDevicePointer;
	cuMemcpyHtoD_v2 : TcuMemcpyHtoD;
	cuMemcpyDtoH_v2 : TcuMemcpyDtoH;
	cuMemcpyDtoD_v2 : TcuMemcpyDtoD;
	cuMemcpyDtoA_v2 : TcuMemcpyDtoA;
	cuMemcpyAtoD_v2 : TcuMemcpyAtoD;
	cuMemcpyHtoA_v2 : TcuMemcpyHtoA;
	cuMemcpyAtoH_v2 : TcuMemcpyAtoH;
	cuMemcpyAtoA_v2 : TcuMemcpyAtoA;
	cuMemcpyHtoAAsync_v2 : TcuMemcpyHtoAAsync;
	cuMemcpyAtoHAsync_v2 : TcuMemcpyAtoHAsync;
	cuMemcpy2D_v2 : TcuMemcpy2D;
	cuMemcpy2DUnaligned_v2 : TcuMemcpy2DUnaligned;
	cuMemcpy3D_v2 : TcuMemcpy3D;
	cuMemcpyHtoDAsync_v2 : TcuMemcpyHtoDAsync;
	cuMemcpyDtoHAsync_v2 : TcuMemcpyDtoHAsync;
	cuMemcpyDtoDAsync_v2 : TcuMemcpyDtoDAsync;
	cuMemcpy2DAsync_v2 : TcuMemcpy2DAsync;
	cuMemcpy3DAsync_v2 : TcuMemcpy3DAsync;
	cuMemsetD8_v2 : TcuMemsetD8;
	cuMemsetD16_v2 : TcuMemsetD16;
	cuMemsetD32_v2 : TcuMemsetD32;
	cuMemsetD2D8_v2 : TcuMemsetD2D8;
	cuMemsetD2D16_v2 : TcuMemsetD2D16;
	cuMemsetD2D32_v2 : TcuMemsetD2D32;
	cuArrayCreate_v2 : TcuArrayCreate;
	cuArrayGetDescriptor_v2 : TcuArrayGetDescriptor;
	cuArray3DCreate_v2 : TcuArray3DCreate;
	cuArray3DGetDescriptor_v2 : TcuArray3DGetDescriptor;
	cuTexRefSetAddress_v2 : TcuTexRefSetAddress;
	cuTexRefGetAddress_v2 : TcuTexRefGetAddress;
	cuGraphicsResourceGetMappedPointer_v2 : TcuGraphicsResourceGetMappedPointer;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy_v2 : TcuCtxDestroy;
	cuCtxPopCurrent_v2 : TcuCtxPopCurrent;
	cuCtxPushCurrent_v2 : TcuCtxPushCurrent;
	cuStreamDestroy_v2 : TcuStreamDestroy;
	cuEventDestroy_v2 : TcuEventDestroy;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	cuTexRefSetAddress2D_v3 : TcuTexRefSetAddress2D;
{$ifend} // __CUDA_API_VERSION >= 4010

// unsure what to do with this investigate later ;)
(*
#if !defined(__CUDA_API_VERSION_INTERNAL)
#if defined(__CUDA_API_VERSION) && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010
	#define cuTexRefSetAddress2D                cuTexRefSetAddress2D_v2
#endif /* __CUDA_API_VERSION && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010 */
#endif /* __CUDA_API_VERSION_INTERNAL */
*)


type
	TCudaDriverAPIFunctionEnum =
	(

// ===========================
// === CUDA Initialization ===
// ===========================
		api_cuInit,

// ===============================
// === CUDA Version Management ===
// ===============================

		api_cuDriverGetVersion,

// ==============================
// === CUDA Device Management ===
// ==============================

		api_cuDeviceGet,
		api_cuDeviceGetCount,
		api_cuDeviceGetName,
		api_cuDeviceComputeCapability,

{$if __CUDA_API_VERSION >= 3020}
		api_cuDeviceTotalMem,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuDeviceGetProperties,
		api_cuDeviceGetAttribute,

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
		api_cuCtxCreate,
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
		api_cuCtxDestroy,
{$ifend} // __CUDA_API_VERSION >= 4000

		api_cuCtxAttach,
		api_cuCtxDetach,

{$if __CUDA_API_VERSION >= 4000}
		api_cuCtxPushCurrent,
		api_cuCtxPopCurrent,
		api_cuCtxSetCurrent,
		api_cuCtxGetCurrent,
{$ifend} // __CUDA_API_VERSION >= 4000

		api_cuCtxGetDevice,
		api_cuCtxSynchronize,
		api_cuCtxSetLimit,
		api_cuCtxGetLimit,
		api_cuCtxGetCacheConfig,
		api_cuCtxSetCacheConfig,
		api_cuCtxGetApiVersion,

// ==============================
// === CUDA Module Management ===
// ==============================

		api_cuModuleLoad,
		api_cuModuleLoadData,
		api_cuModuleLoadDataEx,
		api_cuModuleLoadFatBinary,
		api_cuModuleUnload,
		api_cuModuleGetFunction,

{$if __CUDA_API_VERSION >= 3020}
		api_cuModuleGetGlobal,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuModuleGetTexRef,
		api_cuModuleGetSurfRef,

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
		api_cuMemGetInfo,
		api_cuMemAlloc,
		api_cuMemAllocPitch,
		api_cuMemFree,
		api_cuMemGetAddressRange,
		api_cuMemAllocHost,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuMemFreeHost,
		api_cuMemHostAlloc,

{$if __CUDA_API_VERSION >= 3020}
		api_cuMemHostGetDevicePointer,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuMemHostGetFlags,

{$if __CUDA_API_VERSION >= 4000}
		api_cuMemHostRegister,
		api_cuMemHostUnregister,
		api_cuMemcpy,
		api_cuMemcpyPeer,
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
		api_cuMemcpyHtoD,
		api_cuMemcpyDtoH,
		api_cuMemcpyDtoD,
		api_cuMemcpyDtoA,
		api_cuMemcpyAtoD,
		api_cuMemcpyHtoA,
		api_cuMemcpyAtoH,
		api_cuMemcpyAtoA,
		api_cuMemcpy2D,
		api_cuMemcpy2DUnaligned,
		api_cuMemcpy3D,
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
		api_cuMemcpy3DPeer,
		api_cuMemcpyAsync,
		api_cuMemcpyPeerAsync,
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
		api_cuMemcpyHtoDAsync,
		api_cuMemcpyDtoHAsync,
		api_cuMemcpyDtoDAsync,
		api_cuMemcpyHtoAAsync,
		api_cuMemcpyAtoHAsync,
		api_cuMemcpy2DAsync,
		api_cuMemcpy3DAsync,
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
		api_cuMemcpy3DPeerAsync,
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
		api_cuMemsetD8,
		api_cuMemsetD16,
		api_cuMemsetD32,
		api_cuMemsetD2D8,
		api_cuMemsetD2D16,
		api_cuMemsetD2D32,
		api_cuMemsetD8Async,
		api_cuMemsetD16Async,
		api_cuMemsetD32Async,
		api_cuMemsetD2D8Async,
		api_cuMemsetD2D16Async,
		api_cuMemsetD2D32Async,
		api_cuArrayCreate,
		api_cuArrayGetDescriptor,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuArrayDestroy,

{$if __CUDA_API_VERSION >= 3020}
		api_cuArray3DCreate,
		api_cuArray3DGetDescriptor,
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
		api_cuPointerGetAttribute,
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

		api_cuStreamCreate,
		api_cuStreamWaitEvent,
		api_cuStreamQuery,
		api_cuStreamSynchronize,

{$if __CUDA_API_VERSION >= 4000}
		api_cuStreamDestroy,
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

		api_cuEventCreate,
		api_cuEventRecord,
		api_cuEventQuery,
		api_cuEventSynchronize,

{$if __CUDA_API_VERSION >= 4000}
		api_cuEventDestroy,
{$ifend} // __CUDA_API_VERSION >= 4000
		api_cuEventElapsedTime,

// ==============================
// === CUDA Execution Control ===
// ==============================
		api_cuFuncGetAttribute,
		api_cuFuncSetCacheConfig,

{$if __CUDA_API_VERSION >= 4000}
		api_cuLaunchKernel,
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
		api_cuFuncSetBlockShape,
		api_cuFuncSetSharedSize,
		api_cuParamSetSize,
		api_cuParamSeti,
		api_cuParamSetf,
		api_cuParamSetv,
		api_cuLaunch,
		api_cuLaunchGrid,
		api_cuLaunchGridAsync,
		api_cuParamSetTexRef,

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
		api_cuTexRefSetArray,

{$if __CUDA_API_VERSION >= 3020}
		api_cuTexRefSetAddress,
		api_cuTexRefSetAddress2D,
{$ifend} // __CUDA_API_VERSION >= 3020
		api_cuTexRefSetFormat,
		api_cuTexRefSetAddressMode,
		api_cuTexRefSetFilterMode,
		api_cuTexRefSetFlags,

{$if __CUDA_API_VERSION >= 3020}
		api_cuTexRefGetAddress,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuTexRefGetArray,
		api_cuTexRefGetAddressMode,
		api_cuTexRefGetFilterMode,
		api_cuTexRefGetFormat,
		api_cuTexRefGetFlags,
		api_cuTexRefCreate,
		api_cuTexRefDestroy,

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
		api_cuSurfRefSetArray,
		api_cuSurfRefGetArray,

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
		api_cuDeviceCanAccessPeer,
		api_cuCtxEnablePeerAccess,
		api_cuCtxDisablePeerAccess,
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

		api_cuGraphicsUnregisterResource,
		api_cuGraphicsSubResourceGetMappedArray,

{$if __CUDA_API_VERSION >= 3020}
		api_cuGraphicsResourceGetMappedPointer,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuGraphicsResourceSetMapFlags,
		api_cuGraphicsMapResources,
		api_cuGraphicsUnmapResources,

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

{$if __CUDA_API_VERSION >= 3020}
		api_cuGLCtxCreate,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuGraphicsGLRegisterBuffer,
		api_cuGraphicsGLRegisterImage,

// {$ifdef _WIN32}
		api_cuWGLGetDevice,
// {$ifend} // _WIN32

		api_cuGLGetDevices,

// This section describes deprecated OpenGL interoperability functionality.

		api_cuGLInit,
		api_cuGLRegisterBufferObject,

{$if __CUDA_API_VERSION >= 3020}
		api_cuGLMapBufferObject,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_cuGLUnmapBufferObject,
		api_cuGLUnregisterBufferObject,
		api_cuGLSetBufferObjectMapFlags,

{$if __CUDA_API_VERSION >= 3020}
		api_cuGLMapBufferObjectAsync,
{$ifend} // __CUDA_API_VERSION >= 3020
		api_cuGLUnmapBufferObjectAsync,

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

{$if __CUDA_API_VERSION >= 3020}
		api_cuDeviceTotalMem_v2,
		api_cuCtxCreate_v2,
		api_cuModuleGetGlobal_v2,
		api_cuMemGetInfo_v2,

		api_cuMemAlloc_v2,
		api_cuMemAllocPitch_v2,
		api_cuMemFree_v2,
		api_cuMemGetAddressRange_v2,
		api_cuMemAllocHost_v2,
		api_cuMemHostGetDevicePointer_v2,
		api_cuMemcpyHtoD_v2,
		api_cuMemcpyDtoH_v2,
		api_cuMemcpyDtoD_v2,
		api_cuMemcpyDtoA_v2,
		api_cuMemcpyAtoD_v2,
		api_cuMemcpyHtoA_v2,
		api_cuMemcpyAtoH_v2,
		api_cuMemcpyAtoA_v2,
		api_cuMemcpyHtoAAsync_v2,
		api_cuMemcpyAtoHAsync_v2,
		api_cuMemcpy2D_v2,
		api_cuMemcpy2DUnaligned_v2,
		api_cuMemcpy3D_v2,
		api_cuMemcpyHtoDAsync_v2,
		api_cuMemcpyDtoHAsync_v2,
		api_cuMemcpyDtoDAsync_v2,
		api_cuMemcpy2DAsync_v2,
		api_cuMemcpy3DAsync_v2,
		api_cuMemsetD8_v2,
		api_cuMemsetD16_v2,
		api_cuMemsetD32_v2,
		api_cuMemsetD2D8_v2,
		api_cuMemsetD2D16_v2,
		api_cuMemsetD2D32_v2,
		api_cuArrayCreate_v2,
		api_cuArrayGetDescriptor_v2,
		api_cuArray3DCreate_v2,
		api_cuArray3DGetDescriptor_v2,
		api_cuTexRefSetAddress_v2,
		api_cuTexRefGetAddress_v2,
		api_cuGraphicsResourceGetMappedPointer_v2,
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
		api_cuCtxDestroy_v2,
		api_cuCtxPopCurrent_v2,
		api_cuCtxPushCurrent_v2,
		api_cuStreamDestroy_v2,
		api_cuEventDestroy_v2,
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
		api_cuTexRefSetAddress2D_v3,
{$ifend} // __CUDA_API_VERSION >= 4010

// unsure what to do with this investigate later ;)
(*
#if !defined(__CUDA_API_VERSION_INTERNAL)
#if defined(__CUDA_API_VERSION) && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010
	#define cuTexRefSetAddress2D                cuTexRefSetAddress2D_v2
#endif /* __CUDA_API_VERSION && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010 */
#endif /* __CUDA_API_VERSION_INTERNAL */
*)

// additional CUDA OpenGL Interoperability

{$if __CUDA_API_VERSION >= 3020}
		api_cuGLCtxCreate_v2,
		api_cuGLMapBufferObject_v2,
		api_cuGLMapBufferObjectAsync_v2,
{$ifend} // __CUDA_API_VERSION >= 3020

		api_dummy
	);


// nice routine for determining minimum required api version for a function pointer

// version 1 probably slow
// function GetMinimumCudaAPIVersionForFunctionPointer( ParaFunctionPointer : pointer; var ParaMinimumVersion : integer ) : boolean;

procedure SetupFunctionRecord( ParaFunctionEnum : TCudaDriverAPIFunctionEnum; ParaFunctionPointer : pointer; ParaFunctionMinimumAPIVersion : integer );

// version 2 probably much faster, but does require some setup first ;) but this is done by library initialization ;)
function GetMinimumCudaAPIVersionForFunctionEnum( ParaFunctionEnum : TCudaDriverAPIFunctionEnum; var ParaMinimumAPIVersion : integer ) : boolean;

// ***

// this allows other units to initialize their part as well, make sure other units are used below the main one
// for proper unit initialization order.
var
	uCudaDriverAPILibraryHandle : HMODULE;

implementation

uses
	Windows;

type
	TCudaDriverAPIFunctionRecord = record
		mFunctionPointer : pointer;
		mMinimumAPIVersion : integer;
	end;

var
	uCudaDriverAPIFunctionRecord : array[TCudaDriverAPIFunctionEnum] of TCudaDriverAPIFunctionRecord;

procedure ResetCudaDriverAPILibraryRoutineVariables;
begin

// ===========================
// === CUDA Initialization ===
// ===========================

	cuInit := nil;

// ===============================
// === CUDA Version Management ===
// ===============================

	cuDriverGetVersion := nil;

// ==============================
// === CUDA Device Management ===
// ==============================

	cuDeviceGet := nil;
	cuDeviceGetCount := nil;
	cuDeviceGetName := nil;
	cuDeviceComputeCapability := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuDeviceGetProperties := nil;
	cuDeviceGetAttribute := nil;

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
	cuCtxCreate := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxAttach := nil;
	cuCtxDetach := nil;

{$if __CUDA_API_VERSION >= 4000}
	cuCtxPushCurrent := nil;
	cuCtxPopCurrent := nil;
	cuCtxSetCurrent := nil;
	cuCtxGetCurrent := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxGetDevice := nil;
	cuCtxSynchronize := nil;
	cuCtxSetLimit := nil;
	cuCtxGetLimit := nil;
	cuCtxGetCacheConfig := nil;
	cuCtxSetCacheConfig := nil;
	cuCtxGetApiVersion := nil;

// ==============================
// === CUDA Module Management ===
// ==============================

	cuModuleLoad := nil;
	cuModuleLoadData := nil;
	cuModuleLoadDataEx := nil;
	cuModuleLoadFatBinary := nil;
	cuModuleUnload := nil;
	cuModuleGetFunction := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuModuleGetGlobal := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuModuleGetTexRef := nil;
	cuModuleGetSurfRef := nil;

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
	cuMemGetInfo := nil;
	cuMemAlloc := nil;
	cuMemAllocPitch := nil;
	cuMemFree := nil;
	cuMemGetAddressRange := nil;
	cuMemAllocHost := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemFreeHost := nil;
	cuMemHostAlloc := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuMemHostGetDevicePointer := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemHostGetFlags := nil;

{$if __CUDA_API_VERSION >= 4000}
	cuMemHostRegister := nil;
	cuMemHostUnregister := nil;
	cuMemcpy := nil;
	cuMemcpyPeer := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoD := nil;
	cuMemcpyDtoH := nil;
	cuMemcpyDtoD := nil;
	cuMemcpyDtoA := nil;
	cuMemcpyAtoD := nil;
	cuMemcpyHtoA := nil;
	cuMemcpyAtoH := nil;
	cuMemcpyAtoA := nil;
	cuMemcpy2D := nil;
	cuMemcpy2DUnaligned := nil;
	cuMemcpy3D := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeer := nil;
	cuMemcpyAsync := nil;
	cuMemcpyPeerAsync := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoDAsync := nil;
	cuMemcpyDtoHAsync := nil;
	cuMemcpyDtoDAsync := nil;
	cuMemcpyHtoAAsync := nil;
	cuMemcpyAtoHAsync := nil;
	cuMemcpy2DAsync := nil;
	cuMemcpy3DAsync := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeerAsync := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemsetD8 := nil;
	cuMemsetD16 := nil;
	cuMemsetD32 := nil;
	cuMemsetD2D8 := nil;
	cuMemsetD2D16 := nil;
	cuMemsetD2D32 := nil;
	cuMemsetD8Async := nil;
	cuMemsetD16Async := nil;
	cuMemsetD32Async := nil;
	cuMemsetD2D8Async := nil;
	cuMemsetD2D16Async := nil;
	cuMemsetD2D32Async := nil;
	cuArrayCreate := nil;
	cuArrayGetDescriptor := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuArrayDestroy := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuArray3DCreate := nil;
	cuArray3DGetDescriptor := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
	cuPointerGetAttribute := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	cuStreamCreate := nil;
	cuStreamWaitEvent := nil;
	cuStreamQuery := nil;
	cuStreamSynchronize := nil;

{$if __CUDA_API_VERSION >= 4000}
	cuStreamDestroy := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	cuEventCreate := nil;
	cuEventRecord := nil;
	cuEventQuery := nil;
	cuEventSynchronize := nil;

{$if __CUDA_API_VERSION >= 4000}
	cuEventDestroy := nil;
{$ifend} // __CUDA_API_VERSION >= 4000
	cuEventElapsedTime := nil;

// ==============================
// === CUDA Execution Control ===
// ==============================
	cuFuncGetAttribute := nil;
	cuFuncSetCacheConfig := nil;

{$if __CUDA_API_VERSION >= 4000}
	cuLaunchKernel := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
	cuFuncSetBlockShape := nil;
	cuFuncSetSharedSize := nil;
	cuParamSetSize := nil;
	cuParamSeti := nil;
	cuParamSetf := nil;
	cuParamSetv := nil;
	cuLaunch := nil;
	cuLaunchGrid := nil;
	cuLaunchGridAsync := nil;
	cuParamSetTexRef := nil;

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
	cuTexRefSetArray := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefSetAddress := nil;
	cuTexRefSetAddress2D := nil;
{$ifend} // __CUDA_API_VERSION >= 3020
	cuTexRefSetFormat := nil;
	cuTexRefSetAddressMode := nil;
	cuTexRefSetFilterMode := nil;
	cuTexRefSetFlags := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefGetAddress := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuTexRefGetArray := nil;
	cuTexRefGetAddressMode := nil;
	cuTexRefGetFilterMode := nil;
	cuTexRefGetFormat := nil;
	cuTexRefGetFlags := nil;
	cuTexRefCreate := nil;
	cuTexRefDestroy := nil;

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
	cuSurfRefSetArray := nil;
	cuSurfRefGetArray := nil;

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	cuDeviceCanAccessPeer := nil;
	cuCtxEnablePeerAccess := nil;
	cuCtxDisablePeerAccess := nil;
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	cuGraphicsUnregisterResource := nil;
	cuGraphicsSubResourceGetMappedArray := nil;

{$if __CUDA_API_VERSION >= 3020}
	cuGraphicsResourceGetMappedPointer := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

	cuGraphicsResourceSetMapFlags := nil;
	cuGraphicsMapResources := nil;
	cuGraphicsUnmapResources := nil;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem_v2 := nil;
	cuCtxCreate_v2 := nil;
	cuModuleGetGlobal_v2 := nil;
	cuMemGetInfo_v2 := nil;

	cuMemAlloc_v2 := nil;
	cuMemAllocPitch_v2 := nil;
	cuMemFree_v2 := nil;
	cuMemGetAddressRange_v2 := nil;
	cuMemAllocHost_v2 := nil;
	cuMemHostGetDevicePointer_v2 := nil;
	cuMemcpyHtoD_v2 := nil;
	cuMemcpyDtoH_v2 := nil;
	cuMemcpyDtoD_v2 := nil;
	cuMemcpyDtoA_v2 := nil;
	cuMemcpyAtoD_v2 := nil;
	cuMemcpyHtoA_v2 := nil;
	cuMemcpyAtoH_v2 := nil;
	cuMemcpyAtoA_v2 := nil;
	cuMemcpyHtoAAsync_v2 := nil;
	cuMemcpyAtoHAsync_v2 := nil;
	cuMemcpy2D_v2 := nil;
	cuMemcpy2DUnaligned_v2 := nil;
	cuMemcpy3D_v2 := nil;
	cuMemcpyHtoDAsync_v2 := nil;
	cuMemcpyDtoHAsync_v2 := nil;
	cuMemcpyDtoDAsync_v2 := nil;
	cuMemcpy2DAsync_v2 := nil;
	cuMemcpy3DAsync_v2 := nil;
	cuMemsetD8_v2 := nil;
	cuMemsetD16_v2 := nil;
	cuMemsetD32_v2 := nil;
	cuMemsetD2D8_v2 := nil;
	cuMemsetD2D16_v2 := nil;
	cuMemsetD2D32_v2 := nil;
	cuArrayCreate_v2 := nil;
	cuArrayGetDescriptor_v2 := nil;
	cuArray3DCreate_v2 := nil;
	cuArray3DGetDescriptor_v2 := nil;
	cuTexRefSetAddress_v2 := nil;
	cuTexRefGetAddress_v2 := nil;
	cuGraphicsResourceGetMappedPointer_v2 := nil;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy_v2 := nil;
	cuCtxPopCurrent_v2 := nil;
	cuCtxPushCurrent_v2 := nil;
	cuStreamDestroy_v2 := nil;
	cuEventDestroy_v2 := nil;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	cuTexRefSetAddress2D_v3 := nil;
{$ifend} // __CUDA_API_VERSION >= 4010
end;


procedure GetCudaDriverAPILibraryRoutinesVariables;
begin
// ===========================
// === CUDA Initialization ===
// ===========================

	cuInit := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuInit' );

// ===============================
// === CUDA Version Management ===
// ===============================

	cuDriverGetVersion := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDriverGetVersion' );

// ==============================
// === CUDA Device Management ===
// ==============================

	cuDeviceGet := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceGet' );
	cuDeviceGetCount := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceGetCount' );
	cuDeviceGetName := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceGetName' );
	cuDeviceComputeCapability := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceComputeCapability' );

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceTotalMem' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuDeviceGetProperties := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceGetProperties' );
	cuDeviceGetAttribute := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceGetAttribute' );

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
	cuCtxCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxCreate' );
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxDestroy' );
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxAttach := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxAttach' );
	cuCtxDetach := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxDetach' );

{$if __CUDA_API_VERSION >= 4000}
	cuCtxPushCurrent := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxPushCurrent' );
	cuCtxPopCurrent := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxPopCurrent' );
	cuCtxSetCurrent := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxSetCurrent' );
	cuCtxGetCurrent := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxGetCurrent' );
{$ifend} // __CUDA_API_VERSION >= 4000

	cuCtxGetDevice := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxGetDevice' );
	cuCtxSynchronize := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxSynchronize' );
	cuCtxSetLimit := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxSetLimit' );
	cuCtxGetLimit := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxGetLimit' );
	cuCtxGetCacheConfig := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxGetCacheConfig' );
	cuCtxSetCacheConfig := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxSetCacheConfig' );
	cuCtxGetApiVersion := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxGetApiVersion' );

// ==============================
// === CUDA Module Management ===
// ==============================

	cuModuleLoad := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleLoad' );
	cuModuleLoadData := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleLoadData' );
	cuModuleLoadDataEx := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleLoadDataEx' );
	cuModuleLoadFatBinary := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleLoadFatBinary' );
	cuModuleUnload := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleUnload' );
	cuModuleGetFunction := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleGetFunction' );

{$if __CUDA_API_VERSION >= 3020}
	cuModuleGetGlobal := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleGetGlobal' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuModuleGetTexRef := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleGetTexRef' );
	cuModuleGetSurfRef := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleGetSurfRef' );

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
	cuMemGetInfo := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemGetInfo' );
	cuMemAlloc := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAlloc' );
	cuMemAllocPitch := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAllocPitch' );
	cuMemFree := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemFree' );
	cuMemGetAddressRange := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemGetAddressRange' );
	cuMemAllocHost := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAllocHost' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemFreeHost := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemFreeHost' );
	cuMemHostAlloc := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostAlloc' );

{$if __CUDA_API_VERSION >= 3020}
	cuMemHostGetDevicePointer := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostGetDevicePointer' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuMemHostGetFlags := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostGetFlags' );

{$if __CUDA_API_VERSION >= 4000}
	cuMemHostRegister := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostRegister' );
	cuMemHostUnregister := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostUnregister' );
	cuMemcpy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy' );
	cuMemcpyPeer := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyPeer' );
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoD := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoD' );
	cuMemcpyDtoH := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoH' );
	cuMemcpyDtoD := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoD' );
	cuMemcpyDtoA := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoA' );
	cuMemcpyAtoD := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoD' );
	cuMemcpyHtoA := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoA' );
	cuMemcpyAtoH := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoH' );
	cuMemcpyAtoA := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoA' );
	cuMemcpy2D := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2D' );
	cuMemcpy2DUnaligned := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2DUnaligned' );
	cuMemcpy3D := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3D' );
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeer := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3DPeer' );
	cuMemcpyAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAsync' );
	cuMemcpyPeerAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyPeerAsync' );
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemcpyHtoDAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoDAsync' );
	cuMemcpyDtoHAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoHAsync' );
	cuMemcpyDtoDAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoDAsync' );
	cuMemcpyHtoAAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoAAsync' );
	cuMemcpyAtoHAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoHAsync' );
	cuMemcpy2DAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2DAsync' );
	cuMemcpy3DAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3DAsync' );
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuMemcpy3DPeerAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3DPeerAsync' );
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	cuMemsetD8 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD8' );
	cuMemsetD16 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD16' );
	cuMemsetD32 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD32' );
	cuMemsetD2D8 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D8' );
	cuMemsetD2D16 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D16' );
	cuMemsetD2D32 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D32' );
	cuMemsetD8Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD8Async' );
	cuMemsetD16Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD16Async' );
	cuMemsetD32Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD32Async' );
	cuMemsetD2D8Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D8Async' );
	cuMemsetD2D16Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D16Async' );
	cuMemsetD2D32Async := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D32Async' );
	cuArrayCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArrayCreate' );
	cuArrayGetDescriptor := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArrayGetDescriptor' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuArrayDestroy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArrayDestroy' );

{$if __CUDA_API_VERSION >= 3020}
	cuArray3DCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArray3DCreate' );
	cuArray3DGetDescriptor := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArray3DGetDescriptor' );
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
	cuPointerGetAttribute := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuPointerGetAttribute' );
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	cuStreamCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamCreate' );
	cuStreamWaitEvent := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamWaitEvent' );
	cuStreamQuery := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamQuery' );
	cuStreamSynchronize := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamSynchronize' );

{$if __CUDA_API_VERSION >= 4000}
	cuStreamDestroy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamDestroy' );
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	cuEventCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventCreate' );
	cuEventRecord := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventRecord' );
	cuEventQuery := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventQuery' );
	cuEventSynchronize := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventSynchronize' );

{$if __CUDA_API_VERSION >= 4000}
	cuEventDestroy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventDestroy' );
{$ifend} // __CUDA_API_VERSION >= 4000
	cuEventElapsedTime := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventElapsedTime' );

// ==============================
// === CUDA Execution Control ===
// ==============================
	cuFuncGetAttribute := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuFuncGetAttribute' );
	cuFuncSetCacheConfig := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuFuncSetCacheConfig' );

{$if __CUDA_API_VERSION >= 4000}
	cuLaunchKernel := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuLaunchKernel' );
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
	cuFuncSetBlockShape := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuFuncSetBlockShape' );
	cuFuncSetSharedSize := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuFuncSetSharedSize' );
	cuParamSetSize := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuParamSetSize' );
	cuParamSeti := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuParamSeti' );
	cuParamSetf := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuParamSetf' );
	cuParamSetv := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuParamSetv' );
	cuLaunch := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuLaunch' );
	cuLaunchGrid := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuLaunchGrid' );
	cuLaunchGridAsync := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuLaunchGridAsync' );
	cuParamSetTexRef := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuParamSetTexRef' );

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
	cuTexRefSetArray := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetArray' );

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefSetAddress := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetAddress' );
	cuTexRefSetAddress2D := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetAddress2D' );
{$ifend} // __CUDA_API_VERSION >= 3020
	cuTexRefSetFormat := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetFormat' );
	cuTexRefSetAddressMode := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetAddressMode' );
	cuTexRefSetFilterMode := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetFilterMode' );
	cuTexRefSetFlags := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetFlags' );

{$if __CUDA_API_VERSION >= 3020}
	cuTexRefGetAddress := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetAddress' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuTexRefGetArray := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetArray' );
	cuTexRefGetAddressMode := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetAddressMode' );
	cuTexRefGetFilterMode := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetFilterMode' );
	cuTexRefGetFormat := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetFormat' );
	cuTexRefGetFlags := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetFlags' );
	cuTexRefCreate := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefCreate' );
	cuTexRefDestroy := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefDestroy' );

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
	cuSurfRefSetArray := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuSurfRefSetArray' );
	cuSurfRefGetArray := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuSurfRefGetArray' );

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	cuDeviceCanAccessPeer := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceCanAccessPeer' );
	cuCtxEnablePeerAccess := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxEnablePeerAccess' );
	cuCtxDisablePeerAccess := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxDisablePeerAccess' );
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	cuGraphicsUnregisterResource := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsUnregisterResource' );
	cuGraphicsSubResourceGetMappedArray := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsSubResourceGetMappedArray' );

{$if __CUDA_API_VERSION >= 3020}
	cuGraphicsResourceGetMappedPointer := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsResourceGetMappedPointer' );
{$ifend} // __CUDA_API_VERSION >= 3020

	cuGraphicsResourceSetMapFlags := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsResourceSetMapFlags' );
	cuGraphicsMapResources := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsMapResources' );
	cuGraphicsUnmapResources := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsUnmapResources' );

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuDeviceTotalMem_v2' );
	cuCtxCreate_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxCreate_v2' );
	cuModuleGetGlobal_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuModuleGetGlobal_v2' );
	cuMemGetInfo_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemGetInfo_v2' );

	cuMemAlloc_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAlloc_v2' );
	cuMemAllocPitch_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAllocPitch_v2' );
	cuMemFree_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemFree_v2' );
	cuMemGetAddressRange_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemGetAddressRange_v2' );
	cuMemAllocHost_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemAllocHost_v2' );
	cuMemHostGetDevicePointer_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemHostGetDevicePointer_v2' );
	cuMemcpyHtoD_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoD_v2' );
	cuMemcpyDtoH_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoH_v2' );
	cuMemcpyDtoD_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoD_v2' );
	cuMemcpyDtoA_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoA_v2' );
	cuMemcpyAtoD_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoD_v2' );
	cuMemcpyHtoA_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoA_v2' );
	cuMemcpyAtoH_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoH_v2' );
	cuMemcpyAtoA_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoA_v2' );
	cuMemcpyHtoAAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoAAsync_v2' );
	cuMemcpyAtoHAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyAtoHAsync_v2' );
	cuMemcpy2D_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2D_v2' );
	cuMemcpy2DUnaligned_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2DUnaligned_v2' );
	cuMemcpy3D_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3D_v2' );
	cuMemcpyHtoDAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyHtoDAsync_v2' );
	cuMemcpyDtoHAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoHAsync_v2' );
	cuMemcpyDtoDAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpyDtoDAsync_v2' );
	cuMemcpy2DAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy2DAsync_v2' );
	cuMemcpy3DAsync_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemcpy3DAsync_v2' );
	cuMemsetD8_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD8_v2' );
	cuMemsetD16_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD16_v2' );
	cuMemsetD32_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD32_v2' );
	cuMemsetD2D8_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D8_v2' );
	cuMemsetD2D16_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D16_v2' );
	cuMemsetD2D32_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuMemsetD2D32_v2' );
	cuArrayCreate_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArrayCreate_v2' );
	cuArrayGetDescriptor_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArrayGetDescriptor_v2' );
	cuArray3DCreate_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArray3DCreate_v2' );
	cuArray3DGetDescriptor_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuArray3DGetDescriptor_v2' );
	cuTexRefSetAddress_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetAddress_v2' );
	cuTexRefGetAddress_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefGetAddress_v2' );
	cuGraphicsResourceGetMappedPointer_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuGraphicsResourceGetMappedPointer_v2' );
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxDestroy_v2' );
	cuCtxPopCurrent_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxPopCurrent_v2' );
	cuCtxPushCurrent_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuCtxPushCurrent_v2' );
	cuStreamDestroy_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuStreamDestroy_v2' );
	cuEventDestroy_v2 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuEventDestroy_v2' );
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	cuTexRefSetAddress2D_v3 := GetProcAddress( uCudaDriverAPILibraryHandle, 'cuTexRefSetAddress2D_v3' );
{$ifend} // __CUDA_API_VERSION >= 4010


end;

(*

// version 1 of GetMinimumCudaAPIVersionForFunctionPointer
// this version is probably way too slow with all those compares, definetly, so going to replace it with a faster table lookup method

// helper routine for routine below
function MatchAndMaximum( ParaFunctionPointerA, ParaFunctionPointerB : pointer; var ParaMinimumVersion : integer; ParaVersion : integer  ) : boolean;
begin
	result := false;

	if (ParaFunctionPointerA <> nil) and (ParaFunctionPointerB <> nil) then
	begin
		if ParaFunctionPointerA = ParaFunctionPointerB then
		begin
			if ParaVersion > ParaMinimumVersion then
			begin
				ParaMinimumVersion := ParaVersion;
			end;

			result := true;
		end;
	end;
end;

// this could probably be implemented better/faster if all of the api function pointers were in a piece of memory a little
// bit like an array...
function GetMinimumCudaAPIVersionForFunctionPointer( ParaFunctionPointer : pointer; var ParaMinimumVersion : integer ) : boolean;
begin
	result := true;
	ParaMinimumVersion := 0;

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuInit, 			  			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDriverGetVersion,			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceGet, 					ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceGetCount, 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceGetName, 				ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceComputeCapability,	ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceTotalMem,				ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceGetProperties,		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceGetAttribute,			ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxCreate,					ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxDestroy,					ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxAttach,					ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxDetach,					ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxPushCurrent,		   		ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxPopCurrent,		   		ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxSetCurrent,		   		ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxGetCurrent,		   		ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxGetDevice,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxSynchronize,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxSetLimit,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxGetLimit,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxGetCacheConfig,		   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxSetCacheConfig,		   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxGetApiVersion,		   	ParaMinimumVersion, 1000 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuModuleLoad,		   			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleLoadData,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleLoadDataEx,		   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleLoadFatBinary,		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleUnload,		   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleGetFunction,		   	ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleGetGlobal,		   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleGetTexRef,		   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleGetSurfRef,		   	ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemGetInfo,		   			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemAlloc,		   			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemAllocPitch,			   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemFree,		 		  	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemGetAddressRange,		   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemAllocHost,		  	 	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuMemFreeHost,		  	 	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostAlloc,		  	 	ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostGetDevicePointer,   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostGetFlags,		  	ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostRegister,		  	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostUnregister,		  	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy,		  				ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyPeer,			  		ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoD,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoH,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoD,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoA,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoD,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoA,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoH,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoA,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2D,			  		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2DUnaligned,		    ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3D,			  		ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3DPeer,			  	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAsync,		    	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyPeerAsync,			ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoDAsync,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoHAsync,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoDAsync,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoAAsync,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoHAsync,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2DAsync,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3DAsync,				ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3DPeerAsync,		   	ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD8,		   			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD16,				   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD32,				   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D8,		  		 	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D16,		 	  	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D32,		 	  	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD8Async,		  	 	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD16Async,		  	 	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD32Async,		  	 	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D8Async,		   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D16Async,		   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D32Async,		   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArrayCreate,		   		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArrayGetDescriptor,		   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuArrayDestroy,		   		ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuArray3DCreate,		   		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArray3DGetDescriptor,	   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuPointerGetAttribute,	   	ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamCreate,	  		 	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamWaitEvent,		   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamQuery,	   			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamSynchronize,	  	 	ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamDestroy,	  	 		ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuEventCreate,	  	 		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuEventRecord,	  	 		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuEventQuery,	  	 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuEventSynchronize,	  	 	ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuEventDestroy,	  	 		ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuEventElapsedTime,	  		ParaMinimumVersion, 1000 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuFuncGetAttribute,	  		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuFuncSetCacheConfig,	  		ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuLaunchKernel,	  	 		ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuFuncSetBlockShape,	  	  	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuFuncSetSharedSize,	  	  	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuParamSetSize,	  	 		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuParamSeti,	  	 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuParamSetf,	  	 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuParamSetv,	  	 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuLaunch,	  	 				ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuLaunchGrid,	  	 			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuLaunchGridAsync,	  		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuParamSetTexRef,	  	 		ParaMinimumVersion, 1000 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetArray,	  	 		ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetAddress,	  	   	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetAddress2D,	  	   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetFormat,	  	   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetAddressMode,	    ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetFilterMode,	  	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetFlags,	  	   		ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetAddress,	  	   	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetArray,	  	   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetAddressMode,	   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetFilterMode,	   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetFormat,	  	   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetFlags,	  	   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefCreate,	  	   		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefDestroy,	  	   		ParaMinimumVersion, 1000 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuSurfRefSetArray,	  	   	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuSurfRefGetArray,	  	   	ParaMinimumVersion, 1000 ) then exit;

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceCanAccessPeer,	  	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxEnablePeerAccess,	  	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxDisablePeerAccess,	  	ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsUnregisterResource,	  		ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsSubResourceGetMappedArray,	ParaMinimumVersion, 1000 ) then exit;

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsResourceGetMappedPointer,	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsResourceSetMapFlags,	ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsMapResources,			ParaMinimumVersion, 1000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsUnmapResources,			ParaMinimumVersion, 1000 ) then exit;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsResourceGetMappedPointer,	ParaMinimumVersion, 3020 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuDeviceTotalMem_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxCreate_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuModuleGetGlobal_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemGetInfo_v2,				ParaMinimumVersion, 3020 ) then exit;

	if MatchAndMaximum( ParaFunctionPointer, @cuMemAlloc_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemAllocPitch_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemFree_v2,					ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemGetAddressRange_v2,		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemAllocHost_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemHostGetDevicePointer_v2,	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoD_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoH_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoD_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoA_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoD_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoA_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoH_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoA_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoAAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyAtoHAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2D_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2DUnaligned_v2,		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3D_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyHtoDAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoHAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpyDtoDAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy2DAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemcpy3DAsync_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD8_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD16_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD32_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D8_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D16_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuMemsetD2D32_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArrayCreate_v2,				ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArrayGetDescriptor_v2,		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArray3DCreate_v2,			ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuArray3DGetDescriptor_v2,	ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetAddress_v2,		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefGetAddress_v2,		ParaMinimumVersion, 3020 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuGraphicsResourceGetMappedPointer_v2,	ParaMinimumVersion, 3020 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxDestroy_v2,		ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxPopCurrent_v2,	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuCtxPushCurrent_v2,	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuStreamDestroy_v2,	ParaMinimumVersion, 4000 ) then exit;
	if MatchAndMaximum( ParaFunctionPointer, @cuEventDestroy_v2,	ParaMinimumVersion, 4000 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4000

	// 4010
{$if __CUDA_API_VERSION >= 4010}
	if MatchAndMaximum( ParaFunctionPointer, @cuTexRefSetAddress2D_v3,	ParaMinimumVersion, 4010 ) then exit;
{$ifend} // __CUDA_API_VERSION >= 4010

	result := false;
end;

*)

// faster version:

procedure ResetFunctionRecordArray;
var
	vFunctionEnum : TCudaDriverAPIFunctionEnum;
begin
	// reset cuda driver api function record array
	for vFunctionEnum := Low(TCudaDriverAPIFunctionEnum) to High(TCudaDriverAPIFunctionEnum) do
	begin
		uCudaDriverAPIFunctionRecord[vFunctionEnum].mFunctionPointer := nil;
		uCudaDriverAPIFunctionRecord[vFunctionEnum].mMinimumAPIVersion := 0;
	end;
end;

procedure SetupFunctionRecord( ParaFunctionEnum : TCudaDriverAPIFunctionEnum; ParaFunctionPointer : pointer; ParaFunctionMinimumAPIVersion : integer );
begin
	if ParaFunctionPointer <> nil then
	begin
		uCudaDriverAPIFunctionRecord[ParaFunctionEnum].mFunctionPointer := ParaFunctionPointer;
		uCudaDriverAPIFunctionRecord[ParaFunctionEnum].mMinimumAPIVersion := ParaFunctionMinimumAPIVersion;
	end;
end;

procedure SetupCudaDriverAPIFunctionRecordArray;
begin;
	ResetFunctionRecordArray;

	// setup function records

	// 1000
	SetupFunctionRecord( api_cuInit, 					@cuInit, 			  		 1000 );
	SetupFunctionRecord( api_cuDriverGetVersion, 		@cuDriverGetVersion,		 1000 );
	SetupFunctionRecord( api_cuDeviceGet, 				@cuDeviceGet, 				 1000 );
	SetupFunctionRecord( api_cuDeviceGetCount, 			@cuDeviceGetCount, 			 1000 );
	SetupFunctionRecord( api_cuDeviceGetName,			@cuDeviceGetName, 			 1000 );
	SetupFunctionRecord( api_cuDeviceComputeCapability, @cuDeviceComputeCapability,	 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuDeviceTotalMem, 			@cuDeviceTotalMem,			 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuDeviceGetProperties,		@cuDeviceGetProperties,		 1000 );
	SetupFunctionRecord( api_cuDeviceGetAttribute, 		@cuDeviceGetAttribute,		 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuCtxCreate, 				@cuCtxCreate,				 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuCtxDestroy, 				@cuCtxDestroy,				 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuCtxAttach,	 			@cuCtxAttach,				 1000 );
	SetupFunctionRecord( api_cuCtxDetach, 				@cuCtxDetach,				 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuCtxPushCurrent, 			@cuCtxPushCurrent,			 4000 );
	SetupFunctionRecord( api_cuCtxPopCurrent, 			@cuCtxPopCurrent,		   	 4000 );
	SetupFunctionRecord( api_cuCtxSetCurrent, 			@cuCtxSetCurrent,		   	 4000 );
	SetupFunctionRecord( api_cuCtxGetCurrent, 			@cuCtxGetCurrent,		   	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuCtxGetDevice, 			@cuCtxGetDevice,		   	 1000 );
	SetupFunctionRecord( api_cuCtxSynchronize,	 		@cuCtxSynchronize,		   	 1000 );
	SetupFunctionRecord( api_cuCtxSetLimit,		  		@cuCtxSetLimit,		   		 1000 );
	SetupFunctionRecord( api_cuCtxGetLimit,		  		@cuCtxGetLimit,		   		 1000 );
	SetupFunctionRecord( api_cuCtxGetCacheConfig,		@cuCtxGetCacheConfig,		 1000 );
	SetupFunctionRecord( api_cuCtxSetCacheConfig,		@cuCtxSetCacheConfig,		 1000 );
	SetupFunctionRecord( api_cuCtxGetApiVersion,		@cuCtxGetApiVersion,		 1000 );

	SetupFunctionRecord( api_cuModuleLoad,		    	@cuModuleLoad,		   		 1000 );
	SetupFunctionRecord( api_cuModuleLoadData,			@cuModuleLoadData,		   	 1000 );
	SetupFunctionRecord( api_cuModuleLoadDataEx,		@cuModuleLoadDataEx,		 1000 );
	SetupFunctionRecord( api_cuModuleLoadFatBinary,		@cuModuleLoadFatBinary,		 1000 );
	SetupFunctionRecord( api_cuModuleUnload,		   	@cuModuleUnload,		   	 1000 );
	SetupFunctionRecord( api_cuModuleGetFunction,		@cuModuleGetFunction,		 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuModuleGetGlobal, 		@cuModuleGetGlobal,		   	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuModuleGetTexRef, 		@cuModuleGetTexRef,		   	 1000 );
	SetupFunctionRecord( api_cuModuleGetSurfRef, 		@cuModuleGetSurfRef,		 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuMemGetInfo,		   		@cuMemGetInfo,		   		 3020 );
	SetupFunctionRecord( api_cuMemAlloc,		   		@cuMemAlloc,		   		 3020 );
	SetupFunctionRecord( api_cuMemAllocPitch,			@cuMemAllocPitch,			 3020 );
	SetupFunctionRecord( api_cuMemFree,		 			@cuMemFree,		 		  	 3020 );
	SetupFunctionRecord( api_cuMemGetAddressRange,		@cuMemGetAddressRange,		 3020 );
	SetupFunctionRecord( api_cuMemAllocHost,		  	@cuMemAllocHost,		  	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuMemFreeHost, 			@cuMemFreeHost,		  	 	 1000 );
	SetupFunctionRecord( api_cuMemHostAlloc, 			@cuMemHostAlloc,		  	 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuMemHostGetDevicePointer, @cuMemHostGetDevicePointer,  3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuMemHostGetFlags, 		@cuMemHostGetFlags,		  	 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuMemHostRegister,			@cuMemHostRegister,		  	 4000 );
	SetupFunctionRecord( api_cuMemHostUnregister,		@cuMemHostUnregister,		 4000 );
	SetupFunctionRecord( api_cuMemcpy,		  			@cuMemcpy,		  			 4000 );
	SetupFunctionRecord( api_cuMemcpyPeer,				@cuMemcpyPeer,			  	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuMemcpyHtoD,				@cuMemcpyHtoD,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyDtoH,				@cuMemcpyDtoH,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyDtoD,				@cuMemcpyDtoD,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyDtoA,				@cuMemcpyDtoA,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyAtoD,				@cuMemcpyAtoD,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyHtoA,				@cuMemcpyHtoA,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyAtoH,				@cuMemcpyAtoH,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpyAtoA,				@cuMemcpyAtoA,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpy2D,			  	@cuMemcpy2D,			  	 3020 );
	SetupFunctionRecord( api_cuMemcpy2DUnaligned,		@cuMemcpy2DUnaligned,		 3020 );
	SetupFunctionRecord( api_cuMemcpy3D,			  	@cuMemcpy3D,			  	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuMemcpy3DPeer,			@cuMemcpy3DPeer,			 4000 );
	SetupFunctionRecord( api_cuMemcpyAsync,				@cuMemcpyAsync,		    	 4000 );
	SetupFunctionRecord( api_cuMemcpyPeerAsync,			@cuMemcpyPeerAsync,			 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuMemcpyHtoDAsync,			@cuMemcpyHtoDAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpyDtoHAsync,			@cuMemcpyDtoHAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpyDtoDAsync,			@cuMemcpyDtoDAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpyHtoAAsync,			@cuMemcpyHtoAAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpyAtoHAsync,			@cuMemcpyAtoHAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpy2DAsync,			@cuMemcpy2DAsync,			 3020 );
	SetupFunctionRecord( api_cuMemcpy3DAsync,			@cuMemcpy3DAsync,			 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuMemcpy3DPeerAsync, 		@cuMemcpy3DPeerAsync,		 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuMemsetD8,		   		@cuMemsetD8,		   		 3020 );
	SetupFunctionRecord( api_cuMemsetD16,				@cuMemsetD16,				 3020 );
	SetupFunctionRecord( api_cuMemsetD32,				@cuMemsetD32,				 3020 );
	SetupFunctionRecord( api_cuMemsetD2D8,		  		@cuMemsetD2D8,		  		 3020 );
	SetupFunctionRecord( api_cuMemsetD2D16,		 		@cuMemsetD2D16,		 	  	 3020 );
	SetupFunctionRecord( api_cuMemsetD2D32,		 		@cuMemsetD2D32,		 	  	 3020 );
	SetupFunctionRecord( api_cuMemsetD8Async,			@cuMemsetD8Async,		  	 3020 );
	SetupFunctionRecord( api_cuMemsetD16Async,			@cuMemsetD16Async,		  	 3020 );
	SetupFunctionRecord( api_cuMemsetD32Async,			@cuMemsetD32Async,		  	 3020 );
	SetupFunctionRecord( api_cuMemsetD2D8Async,			@cuMemsetD2D8Async,		   	 3020 );
	SetupFunctionRecord( api_cuMemsetD2D16Async,		@cuMemsetD2D16Async,		 3020 );
	SetupFunctionRecord( api_cuMemsetD2D32Async,		@cuMemsetD2D32Async,		 3020 );
	SetupFunctionRecord( api_cuArrayCreate,		   		@cuArrayCreate,		   		 3020 );
	SetupFunctionRecord( api_cuArrayGetDescriptor,		@cuArrayGetDescriptor,		 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuArrayDestroy, 			@cuArrayDestroy,		   	 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuArray3DCreate, 			@cuArray3DCreate,		   	 3020 );
	SetupFunctionRecord( api_cuArray3DGetDescriptor,	@cuArray3DGetDescriptor,	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuPointerGetAttribute,		@cuPointerGetAttribute,	   	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuStreamCreate,	  		@cuStreamCreate,	  		 1000 );
	SetupFunctionRecord( api_cuStreamWaitEvent,			@cuStreamWaitEvent,		   	 1000 );
	SetupFunctionRecord( api_cuStreamQuery,	   			@cuStreamQuery,	   			 1000 );
	SetupFunctionRecord( api_cuStreamSynchronize,		@cuStreamSynchronize,	  	 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuStreamDestroy, 			@cuStreamDestroy,	  	 	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuEventCreate,	  			@cuEventCreate,	  	 		 1000 );
	SetupFunctionRecord( api_cuEventRecord,	  			@cuEventRecord,	  	 		 1000 );
	SetupFunctionRecord( api_cuEventQuery,	  			@cuEventQuery,	  	 		 1000 );
	SetupFunctionRecord( api_cuEventSynchronize,		@cuEventSynchronize,	  	 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuEventDestroy, 			@cuEventDestroy,	  	 	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuEventElapsedTime, 		@cuEventElapsedTime,	  	 1000 );

	SetupFunctionRecord( api_cuFuncGetAttribute, 		@cuFuncGetAttribute,	  	 1000 );
	SetupFunctionRecord( api_cuFuncSetCacheConfig, 		@cuFuncSetCacheConfig,	  	 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuLaunchKernel, 			@cuLaunchKernel,	  	 	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuFuncSetBlockShape,		@cuFuncSetBlockShape,	  	 1000 );
	SetupFunctionRecord( api_cuFuncSetSharedSize,		@cuFuncSetSharedSize,	  	 1000 );
	SetupFunctionRecord( api_cuParamSetSize,	  	 	@cuParamSetSize,	  	 	 1000 );
	SetupFunctionRecord( api_cuParamSeti,	  	 		@cuParamSeti,	  	 		 1000 );
	SetupFunctionRecord( api_cuParamSetf,	  	 		@cuParamSetf,	  	 		 1000 );
	SetupFunctionRecord( api_cuParamSetv,	  	 		@cuParamSetv,	  	 		 1000 );
	SetupFunctionRecord( api_cuLaunch,	  	 			@cuLaunch,	  	 			 1000 );
	SetupFunctionRecord( api_cuLaunchGrid,	  	 		@cuLaunchGrid,	  	 		 1000 );
	SetupFunctionRecord( api_cuLaunchGridAsync,	  		@cuLaunchGridAsync,	  		 1000 );
	SetupFunctionRecord( api_cuParamSetTexRef,	  		@cuParamSetTexRef,	  	 	 1000 );

	SetupFunctionRecord( api_cuTexRefSetArray, 			@cuTexRefSetArray,	  	 	 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuTexRefSetAddress, 		@cuTexRefSetAddress,	  	 3020 );
	SetupFunctionRecord( api_cuTexRefSetAddress2D, 		@cuTexRefSetAddress2D,	  	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuTexRefSetFormat,	  		@cuTexRefSetFormat,	  	   	 1000 );
	SetupFunctionRecord( api_cuTexRefSetAddressMode,	@cuTexRefSetAddressMode,	 1000 );
	SetupFunctionRecord( api_cuTexRefSetFilterMode,		@cuTexRefSetFilterMode,	  	 1000 );
	SetupFunctionRecord( api_cuTexRefSetFlags,	  		@cuTexRefSetFlags,	  	   	 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuTexRefGetAddress, 		@cuTexRefGetAddress,	  	 3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuTexRefGetArray,	  		@cuTexRefGetArray,	  	   	 1000 );
	SetupFunctionRecord( api_cuTexRefGetAddressMode,	@cuTexRefGetAddressMode,	 1000 );
	SetupFunctionRecord( api_cuTexRefGetFilterMode,		@cuTexRefGetFilterMode,	   	 1000 );
	SetupFunctionRecord( api_cuTexRefGetFormat,	  		@cuTexRefGetFormat,	  	   	 1000 );
	SetupFunctionRecord( api_cuTexRefGetFlags,	  		@cuTexRefGetFlags,	  	   	 1000 );
	SetupFunctionRecord( api_cuTexRefCreate,	  	   	@cuTexRefCreate,	  	   	 1000 );
	SetupFunctionRecord( api_cuTexRefDestroy,	  		@cuTexRefDestroy,	  	   	 1000 );

	SetupFunctionRecord( api_cuSurfRefSetArray, 		@cuSurfRefSetArray,	  	   	 1000 );
	SetupFunctionRecord( api_cuSurfRefGetArray, 		@cuSurfRefGetArray,	  	   	 1000 );

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuDeviceCanAccessPeer,		@cuDeviceCanAccessPeer,	  	 4000 );
	SetupFunctionRecord( api_cuCtxEnablePeerAccess,		@cuCtxEnablePeerAccess,	  	 4000 );
	SetupFunctionRecord( api_cuCtxDisablePeerAccess,	@cuCtxDisablePeerAccess,	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 1000
	SetupFunctionRecord( api_cuGraphicsUnregisterResource,	  		@cuGraphicsUnregisterResource,	  	  1000 );
	SetupFunctionRecord( api_cuGraphicsSubResourceGetMappedArray,	@cuGraphicsSubResourceGetMappedArray, 1000 );

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuGraphicsResourceGetMappedPointer,	@cuGraphicsResourceGetMappedPointer,  3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 1000
	SetupFunctionRecord( api_cuGraphicsResourceSetMapFlags,			@cuGraphicsResourceSetMapFlags,	 	  1000 );
	SetupFunctionRecord( api_cuGraphicsMapResources,				@cuGraphicsMapResources,		 	  1000 );
	SetupFunctionRecord( api_cuGraphicsUnmapResources,				@cuGraphicsUnmapResources,		 	  1000 );

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuGraphicsResourceGetMappedPointer, @cuGraphicsResourceGetMappedPointer, 3020 );

	SetupFunctionRecord( api_cuDeviceTotalMem_v2, 			@cuDeviceTotalMem_v2,			3020 );
	SetupFunctionRecord( api_cuCtxCreate_v2,				@cuCtxCreate_v2,				3020 );
	SetupFunctionRecord( api_cuModuleGetGlobal_v2,			@cuModuleGetGlobal_v2,			3020 );
	SetupFunctionRecord( api_cuMemGetInfo_v2,				@cuMemGetInfo_v2,				3020 );

	SetupFunctionRecord( api_cuMemAlloc_v2,					@cuMemAlloc_v2,					3020 );
	SetupFunctionRecord( api_cuMemAllocPitch_v2,			@cuMemAllocPitch_v2,			3020 );
	SetupFunctionRecord( api_cuMemFree_v2,					@cuMemFree_v2,					3020 );
	SetupFunctionRecord( api_cuMemGetAddressRange_v2,		@cuMemGetAddressRange_v2,		3020 );
	SetupFunctionRecord( api_cuMemAllocHost_v2,			 	@cuMemAllocHost_v2,			 	3020 );
	SetupFunctionRecord( api_cuMemHostGetDevicePointer_v2,	@cuMemHostGetDevicePointer_v2,	3020 );
	SetupFunctionRecord( api_cuMemcpyHtoD_v2,				@cuMemcpyHtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoH_v2,				@cuMemcpyDtoH_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoD_v2,				@cuMemcpyDtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoA_v2,				@cuMemcpyDtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoD_v2,				@cuMemcpyAtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyHtoA_v2,				@cuMemcpyHtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoH_v2,				@cuMemcpyAtoH_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoA_v2,				@cuMemcpyAtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyHtoAAsync_v2,			@cuMemcpyHtoAAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyAtoHAsync_v2,			@cuMemcpyAtoHAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy2D_v2,					@cuMemcpy2D_v2,					3020 );
	SetupFunctionRecord( api_cuMemcpy2DUnaligned_v2,		@cuMemcpy2DUnaligned_v2,		3020 );
	SetupFunctionRecord( api_cuMemcpy3D_v2,				 	@cuMemcpy3D_v2,				 	3020 );
	SetupFunctionRecord( api_cuMemcpyHtoDAsync_v2,			@cuMemcpyHtoDAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyDtoHAsync_v2,			@cuMemcpyDtoHAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyDtoDAsync_v2,			@cuMemcpyDtoDAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy2DAsync_v2,			@cuMemcpy2DAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy3DAsync_v2,			@cuMemcpy3DAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemsetD8_v2,					@cuMemsetD8_v2,					3020 );
	SetupFunctionRecord( api_cuMemsetD16_v2,				@cuMemsetD16_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD32_v2,				@cuMemsetD32_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D8_v2,				@cuMemsetD2D8_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D16_v2,				@cuMemsetD2D16_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D32_v2,				@cuMemsetD2D32_v2,				3020 );
	SetupFunctionRecord( api_cuArrayCreate_v2,				@cuArrayCreate_v2,				3020 );
	SetupFunctionRecord( api_cuArrayGetDescriptor_v2,		@cuArrayGetDescriptor_v2,		3020 );
	SetupFunctionRecord( api_cuArray3DCreate_v2,			@cuArray3DCreate_v2,			3020 );
	SetupFunctionRecord( api_cuArray3DGetDescriptor_v2,		@cuArray3DGetDescriptor_v2,		3020 );
	SetupFunctionRecord( api_cuTexRefSetAddress_v2,			@cuTexRefSetAddress_v2,			3020 );
	SetupFunctionRecord( api_cuTexRefGetAddress_v2,			@cuTexRefGetAddress_v2,			3020 );
	SetupFunctionRecord( api_cuGraphicsResourceGetMappedPointer_v2, @cuGraphicsResourceGetMappedPointer_v2,	3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuCtxDestroy_v2, 		@cuCtxDestroy_v2,		 4000 );
	SetupFunctionRecord( api_cuCtxPopCurrent_v2,	@cuCtxPopCurrent_v2,	 4000 );
	SetupFunctionRecord( api_cuCtxPushCurrent_v2, 	@cuCtxPushCurrent_v2,	 4000 );
	SetupFunctionRecord( api_cuStreamDestroy_v2,	@cuStreamDestroy_v2,	 4000 );
	SetupFunctionRecord( api_cuEventDestroy_v2,		@cuEventDestroy_v2,	 	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 4010
{$if __CUDA_API_VERSION >= 4010}
	SetupFunctionRecord( api_cuTexRefSetAddress2D_v3, @cuTexRefSetAddress2D_v3,	 4010 );
{$ifend} // __CUDA_API_VERSION >= 4010

end;

function GetMinimumCudaAPIVersionForFunctionEnum( ParaFunctionEnum : TCudaDriverAPIFunctionEnum; var ParaMinimumAPIVersion : integer ) : boolean;
begin
	result := false;

	if (ParaFunctionEnum >= Low(TCudaDriverAPIFunctionEnum)) and (ParaFunctionEnum <= High(TCudaDriverAPIFunctionEnum)) then
	begin
		ParaMinimumAPIVersion := uCudaDriverAPIFunctionRecord[ParaFunctionEnum].mMinimumAPIVersion;
		result := true;
	end;
end;


// for debug/library/function loading inspection
// determine presence of each function and return this in a string
const NewLine = #13;
const CarriageReturn = #10;
const NextLine = NewLine + CarriageReturn;

function CheckRoutineVariable( ParaRoutineVariable : pointer ) : string;
begin
	if ParaRoutineVariable <> nil then
	begin
		result := 'true';
	end else
	begin
		result := 'false';
	end;
end;

function CheckCudaDriverAPILibraryRoutineVariables : string;
begin
	result := '';

// ===========================
// === CUDA Initialization ===
// ===========================

	result := result + 'cuInit: ' + CheckRoutineVariable(@cuInit) + NextLine;

// ===============================
// === CUDA Version Management ===
// ===============================

	result := result + 'cuDriverGetVersion: ' + CheckRoutineVariable(@cuDriverGetVersion) + NextLine;

// ==============================
// === CUDA Device Management ===
// ==============================

	result := result + 'cuDeviceGet: ' + CheckRoutineVariable(@cuDeviceGet) + NextLine;
	result := result + 'cuDeviceGetCount: ' + CheckRoutineVariable(@cuDeviceGetCount) + NextLine;
	result := result + 'cuDeviceGetName: ' + CheckRoutineVariable(@cuDeviceGetName) + NextLine;
	result := result + 'cuDeviceComputeCapability: ' + CheckRoutineVariable(@cuDeviceComputeCapability) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuDeviceTotalMem: ' + CheckRoutineVariable(@cuDeviceTotalMem) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuDeviceGetProperties: ' + CheckRoutineVariable(@cuDeviceGetProperties) + NextLine;
	result := result + 'cuDeviceGetAttribute: ' + CheckRoutineVariable(@cuDeviceGetAttribute) + NextLine;

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuCtxCreate: ' + CheckRoutineVariable(@cuCtxCreate) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuCtxDestroy: ' + CheckRoutineVariable(@cuCtxDestroy) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

	result := result + 'cuCtxAttach: ' + CheckRoutineVariable(@cuCtxAttach) + NextLine;
	result := result + 'cuCtxDetach: ' + CheckRoutineVariable(@cuCtxDetach) + NextLine;

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuCtxPushCurrent: ' + CheckRoutineVariable(@cuCtxPushCurrent) + NextLine;
	result := result + 'cuCtxPopCurrent: ' + CheckRoutineVariable(@cuCtxPopCurrent) + NextLine;
	result := result + 'cuCtxSetCurrent: ' + CheckRoutineVariable(@cuCtxSetCurrent) + NextLine;
	result := result + 'cuCtxGetCurrent: ' + CheckRoutineVariable(@cuCtxGetCurrent) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

	result := result + 'cuCtxGetDevice: ' + CheckRoutineVariable(@cuCtxGetDevice) + NextLine;
	result := result + 'cuCtxSynchronize: ' + CheckRoutineVariable(@cuCtxSynchronize) + NextLine;
	result := result + 'cuCtxSetLimit: ' + CheckRoutineVariable(@cuCtxSetLimit) + NextLine;
	result := result + 'cuCtxGetLimit: ' + CheckRoutineVariable(@cuCtxGetLimit) + NextLine;
	result := result + 'cuCtxGetCacheConfig: ' + CheckRoutineVariable(@cuCtxGetCacheConfig) + NextLine;
	result := result + 'cuCtxSetCacheConfig: ' + CheckRoutineVariable(@cuCtxSetCacheConfig) + NextLine;
	result := result + 'cuCtxGetApiVersion: ' + CheckRoutineVariable(@cuCtxGetApiVersion) + NextLine;

// ==============================
// === CUDA Module Management ===
// ==============================

	result := result + 'cuModuleLoad: ' + CheckRoutineVariable(@cuModuleLoad) + NextLine;
	result := result + 'cuModuleLoadData: ' + CheckRoutineVariable(@cuModuleLoadData) + NextLine;
	result := result + 'cuModuleLoadDataEx: ' + CheckRoutineVariable(@cuModuleLoadDataEx) + NextLine;
	result := result + 'cuModuleLoadFatBinary: ' + CheckRoutineVariable(@cuModuleLoadFatBinary) + NextLine;
	result := result + 'cuModuleUnload: ' + CheckRoutineVariable(@cuModuleUnload) + NextLine;
	result := result + 'cuModuleGetFunction: ' + CheckRoutineVariable(@cuModuleGetFunction) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuModuleGetGlobal: ' + CheckRoutineVariable(@cuModuleGetGlobal) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuModuleGetTexRef: ' + CheckRoutineVariable(@cuModuleGetTexRef) + NextLine;
	result := result + 'cuModuleGetSurfRef: ' + CheckRoutineVariable(@cuModuleGetSurfRef) + NextLine;

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuMemGetInfo: ' + CheckRoutineVariable(@cuMemGetInfo) + NextLine;
	result := result + 'cuMemAlloc: ' + CheckRoutineVariable(@cuMemAlloc) + NextLine;
	result := result + 'cuMemAllocPitch: ' + CheckRoutineVariable(@cuMemAllocPitch) + NextLine;
	result := result + 'cuMemFree: ' + CheckRoutineVariable(@cuMemFree) + NextLine;
	result := result + 'cuMemGetAddressRange: ' + CheckRoutineVariable(@cuMemGetAddressRange) + NextLine;
	result := result + 'cuMemAllocHost: ' + CheckRoutineVariable(@cuMemAllocHost) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuMemFreeHost: ' + CheckRoutineVariable(@cuMemFreeHost) + NextLine;
	result := result + 'cuMemHostAlloc: ' + CheckRoutineVariable(@cuMemHostAlloc) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuMemHostGetDevicePointer: ' + CheckRoutineVariable(@cuMemHostGetDevicePointer) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuMemHostGetFlags: ' + CheckRoutineVariable(@cuMemHostGetFlags) + NextLine;

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuMemHostRegister: ' + CheckRoutineVariable(@cuMemHostRegister) + NextLine;
	result := result + 'cuMemHostUnregister: ' + CheckRoutineVariable(@cuMemHostUnregister) + NextLine;
	result := result + 'cuMemcpy: ' + CheckRoutineVariable(@cuMemcpy) + NextLine;
	result := result + 'cuMemcpyPeer: ' + CheckRoutineVariable(@cuMemcpyPeer) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuMemcpyHtoD: ' + CheckRoutineVariable(@cuMemcpyHtoD) + NextLine;
	result := result + 'cuMemcpyDtoH: ' + CheckRoutineVariable(@cuMemcpyDtoH) + NextLine;
	result := result + 'cuMemcpyDtoD: ' + CheckRoutineVariable(@cuMemcpyDtoD) + NextLine;
	result := result + 'cuMemcpyDtoA: ' + CheckRoutineVariable(@cuMemcpyDtoA) + NextLine;
	result := result + 'cuMemcpyAtoD: ' + CheckRoutineVariable(@cuMemcpyAtoD) + NextLine;
	result := result + 'cuMemcpyHtoA: ' + CheckRoutineVariable(@cuMemcpyHtoA) + NextLine;
	result := result + 'cuMemcpyAtoH: ' + CheckRoutineVariable(@cuMemcpyAtoH) + NextLine;
	result := result + 'cuMemcpyAtoA: ' + CheckRoutineVariable(@cuMemcpyAtoA) + NextLine;
	result := result + 'cuMemcpy2D: ' + CheckRoutineVariable(@cuMemcpy2D) + NextLine;
	result := result + 'cuMemcpy2DUnaligned: ' + CheckRoutineVariable(@cuMemcpy2DUnaligned) + NextLine;
	result := result + 'cuMemcpy3D: ' + CheckRoutineVariable(@cuMemcpy3D) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuMemcpy3DPeer: ' + CheckRoutineVariable(@cuMemcpy3DPeer) + NextLine;
	result := result + 'cuMemcpyAsync: ' + CheckRoutineVariable(@cuMemcpyAsync) + NextLine;
	result := result + 'cuMemcpyPeerAsync: ' + CheckRoutineVariable(@cuMemcpyPeerAsync) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuMemcpyHtoDAsync: ' + CheckRoutineVariable(@cuMemcpyHtoDAsync) + NextLine;
	result := result + 'cuMemcpyDtoHAsync: ' + CheckRoutineVariable(@cuMemcpyDtoHAsync) + NextLine;
	result := result + 'cuMemcpyDtoDAsync: ' + CheckRoutineVariable(@cuMemcpyDtoDAsync) + NextLine;
	result := result + 'cuMemcpyHtoAAsync: ' + CheckRoutineVariable(@cuMemcpyHtoAAsync) + NextLine;
	result := result + 'cuMemcpyAtoHAsync: ' + CheckRoutineVariable(@cuMemcpyAtoHAsync) + NextLine;
	result := result + 'cuMemcpy2DAsync: ' + CheckRoutineVariable(@cuMemcpy2DAsync) + NextLine;
	result := result + 'cuMemcpy3DAsync: ' + CheckRoutineVariable(@cuMemcpy3DAsync) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuMemcpy3DPeerAsync: ' + CheckRoutineVariable(@cuMemcpy3DPeerAsync) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuMemsetD8: ' + CheckRoutineVariable(@cuMemsetD8) + NextLine;
	result := result + 'cuMemsetD16: ' + CheckRoutineVariable(@cuMemsetD16) + NextLine;
	result := result + 'cuMemsetD32: ' + CheckRoutineVariable(@cuMemsetD32) + NextLine;
	result := result + 'cuMemsetD2D8: ' + CheckRoutineVariable(@cuMemsetD2D8) + NextLine;
	result := result + 'cuMemsetD2D16: ' + CheckRoutineVariable(@cuMemsetD2D16) + NextLine;
	result := result + 'cuMemsetD2D32: ' + CheckRoutineVariable(@cuMemsetD2D32) + NextLine;
	result := result + 'cuMemsetD8Async: ' + CheckRoutineVariable(@cuMemsetD8Async) + NextLine;
	result := result + 'cuMemsetD16Async: ' + CheckRoutineVariable(@cuMemsetD16Async) + NextLine;
	result := result + 'cuMemsetD32Async: ' + CheckRoutineVariable(@cuMemsetD32Async) + NextLine;
	result := result + 'cuMemsetD2D8Async: ' + CheckRoutineVariable(@cuMemsetD2D8Async) + NextLine;
	result := result + 'cuMemsetD2D16Async: ' + CheckRoutineVariable(@cuMemsetD2D16Async) + NextLine;
	result := result + 'cuMemsetD2D32Async: ' + CheckRoutineVariable(@cuMemsetD2D32Async) + NextLine;
	result := result + 'cuArrayCreate: ' + CheckRoutineVariable(@cuArrayCreate) + NextLine;
	result := result + 'cuArrayGetDescriptor: ' + CheckRoutineVariable(@cuArrayGetDescriptor) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuArrayDestroy: ' + CheckRoutineVariable(@cuArrayDestroy) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuArray3DCreate: ' + CheckRoutineVariable(@cuArray3DCreate) + NextLine;
	result := result + 'cuArray3DGetDescriptor: ' + CheckRoutineVariable(@cuArray3DGetDescriptor) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuPointerGetAttribute: ' + CheckRoutineVariable(@cuPointerGetAttribute) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	result := result + 'cuStreamCreate: ' + CheckRoutineVariable(@cuStreamCreate) + NextLine;
	result := result + 'cuStreamWaitEvent: ' + CheckRoutineVariable(@cuStreamWaitEvent) + NextLine;
	result := result + 'cuStreamQuery: ' + CheckRoutineVariable(@cuStreamQuery) + NextLine;
	result := result + 'cuStreamSynchronize: ' + CheckRoutineVariable(@cuStreamSynchronize) + NextLine;

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuStreamDestroy: ' + CheckRoutineVariable(@cuStreamDestroy) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	result := result + 'cuEventCreate: ' + CheckRoutineVariable(@cuEventCreate) + NextLine;
	result := result + 'cuEventRecord: ' + CheckRoutineVariable(@cuEventRecord) + NextLine;
	result := result + 'cuEventQuery: ' + CheckRoutineVariable(@cuEventQuery) + NextLine;
	result := result + 'cuEventSynchronize: ' + CheckRoutineVariable(@cuEventSynchronize) + NextLine;

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuEventDestroy: ' + CheckRoutineVariable(@cuEventDestroy) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000
	result := result + 'cuEventElapsedTime: ' + CheckRoutineVariable(@cuEventElapsedTime) + NextLine;

// ==============================
// === CUDA Execution Control ===
// ==============================
	result := result + 'cuFuncGetAttribute: ' + CheckRoutineVariable(@cuFuncGetAttribute) + NextLine;
	result := result + 'cuFuncSetCacheConfig: ' + CheckRoutineVariable(@cuFuncSetCacheConfig) + NextLine;

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuLaunchKernel: ' + CheckRoutineVariable(@cuLaunchKernel) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
	result := result + 'cuFuncSetBlockShape: ' + CheckRoutineVariable(@cuFuncSetBlockShape) + NextLine;
	result := result + 'cuFuncSetSharedSize: ' + CheckRoutineVariable(@cuFuncSetSharedSize) + NextLine;
	result := result + 'cuParamSetSize: ' + CheckRoutineVariable(@cuParamSetSize) + NextLine;
	result := result + 'cuParamSeti: ' + CheckRoutineVariable(@cuParamSeti) + NextLine;
	result := result + 'cuParamSetf: ' + CheckRoutineVariable(@cuParamSetf) + NextLine;
	result := result + 'cuParamSetv: ' + CheckRoutineVariable(@cuParamSetv) + NextLine;
	result := result + 'cuLaunch: ' + CheckRoutineVariable(@cuLaunch) + NextLine;
	result := result + 'cuLaunchGrid: ' + CheckRoutineVariable(@cuLaunchGrid) + NextLine;
	result := result + 'cuLaunchGridAsync: ' + CheckRoutineVariable(@cuLaunchGridAsync) + NextLine;
	result := result + 'cuParamSetTexRef: ' + CheckRoutineVariable(@cuParamSetTexRef) + NextLine;

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
	result := result + 'cuTexRefSetArray: ' + CheckRoutineVariable(@cuTexRefSetArray) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuTexRefSetAddress: ' + CheckRoutineVariable(@cuTexRefSetAddress) + NextLine;
	result := result + 'cuTexRefSetAddress2D: ' + CheckRoutineVariable(@cuTexRefSetAddress2D) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020
	result := result + 'cuTexRefSetFormat: ' + CheckRoutineVariable(@cuTexRefSetFormat) + NextLine;
	result := result + 'cuTexRefSetAddressMode: ' + CheckRoutineVariable(@cuTexRefSetAddressMode) + NextLine;
	result := result + 'cuTexRefSetFilterMode: ' + CheckRoutineVariable(@cuTexRefSetFilterMode) + NextLine;
	result := result + 'cuTexRefSetFlags: ' + CheckRoutineVariable(@cuTexRefSetFlags) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuTexRefGetAddress: ' + CheckRoutineVariable(@cuTexRefGetAddress) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuTexRefGetArray: ' + CheckRoutineVariable(@cuTexRefGetArray) + NextLine;
	result := result + 'cuTexRefGetAddressMode: ' + CheckRoutineVariable(@cuTexRefGetAddressMode) + NextLine;
	result := result + 'cuTexRefGetFilterMode: ' + CheckRoutineVariable(@cuTexRefGetFilterMode) + NextLine;
	result := result + 'cuTexRefGetFormat: ' + CheckRoutineVariable(@cuTexRefGetFormat) + NextLine;
	result := result + 'cuTexRefGetFlags: ' + CheckRoutineVariable(@cuTexRefGetFlags) + NextLine;
	result := result + 'cuTexRefCreate: ' + CheckRoutineVariable(@cuTexRefCreate) + NextLine;
	result := result + 'cuTexRefDestroy: ' + CheckRoutineVariable(@cuTexRefDestroy) + NextLine;

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
	result := result + 'cuSurfRefSetArray: ' + CheckRoutineVariable(@cuSurfRefSetArray) + NextLine;
	result := result + 'cuSurfRefGetArray: ' + CheckRoutineVariable(@cuSurfRefGetArray) + NextLine;

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuDeviceCanAccessPeer: ' + CheckRoutineVariable(@cuDeviceCanAccessPeer) + NextLine;
	result := result + 'cuCtxEnablePeerAccess: ' + CheckRoutineVariable(@cuCtxEnablePeerAccess) + NextLine;
	result := result + 'cuCtxDisablePeerAccess: ' + CheckRoutineVariable(@cuCtxDisablePeerAccess) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	result := result + 'cuGraphicsUnregisterResource: ' + CheckRoutineVariable(@cuGraphicsUnregisterResource) + NextLine;
	result := result + 'cuGraphicsSubResourceGetMappedArray: ' + CheckRoutineVariable(@cuGraphicsSubResourceGetMappedArray) + NextLine;

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuGraphicsResourceGetMappedPointer: ' + CheckRoutineVariable(@cuGraphicsResourceGetMappedPointer) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

	result := result + 'cuGraphicsResourceSetMapFlags: ' + CheckRoutineVariable(@cuGraphicsResourceSetMapFlags) + NextLine;
	result := result + 'cuGraphicsMapResources: ' + CheckRoutineVariable(@cuGraphicsMapResources) + NextLine;
	result := result + 'cuGraphicsUnmapResources: ' + CheckRoutineVariable(@cuGraphicsUnmapResources) + NextLine;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// Implemented in unit_cuda_driver_api_open_gl_interoperability_version_xxx.pas

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


// additional:

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuDeviceTotalMem_v2: ' + CheckRoutineVariable(@cuDeviceTotalMem_v2) + NextLine;
	result := result + 'cuCtxCreate_v2: ' + CheckRoutineVariable(@cuCtxCreate_v2) + NextLine;
	result := result + 'cuModuleGetGlobal_v2: ' + CheckRoutineVariable(@cuModuleGetGlobal_v2) + NextLine;
	result := result + 'cuMemGetInfo_v2: ' + CheckRoutineVariable(@cuMemGetInfo_v2) + NextLine;

	result := result + 'cuMemAlloc_v2: ' + CheckRoutineVariable(@cuMemAlloc_v2) + NextLine;
	result := result + 'cuMemAllocPitch_v2: ' + CheckRoutineVariable(@cuMemAllocPitch_v2) + NextLine;
	result := result + 'cuMemFree_v2: ' + CheckRoutineVariable(@cuMemFree_v2) + NextLine;
	result := result + 'cuMemGetAddressRange_v2: ' + CheckRoutineVariable(@cuMemGetAddressRange_v2) + NextLine;
	result := result + 'cuMemAllocHost_v2: ' + CheckRoutineVariable(@cuMemAllocHost_v2) + NextLine;
	result := result + 'cuMemHostGetDevicePointer_v2: ' + CheckRoutineVariable(@cuMemHostGetDevicePointer_v2) + NextLine;
	result := result + 'cuMemcpyHtoD_v2: ' + CheckRoutineVariable(@cuMemcpyHtoD_v2) + NextLine;
	result := result + 'cuMemcpyDtoH_v2: ' + CheckRoutineVariable(@cuMemcpyDtoH_v2) + NextLine;
	result := result + 'cuMemcpyDtoD_v2: ' + CheckRoutineVariable(@cuMemcpyDtoD_v2) + NextLine;
	result := result + 'cuMemcpyDtoA_v2: ' + CheckRoutineVariable(@cuMemcpyDtoA_v2) + NextLine;
	result := result + 'cuMemcpyAtoD_v2: ' + CheckRoutineVariable(@cuMemcpyAtoD_v2) + NextLine;
	result := result + 'cuMemcpyHtoA_v2: ' + CheckRoutineVariable(@cuMemcpyHtoA_v2) + NextLine;
	result := result + 'cuMemcpyAtoH_v2: ' + CheckRoutineVariable(@cuMemcpyAtoH_v2) + NextLine;
	result := result + 'cuMemcpyAtoA_v2: ' + CheckRoutineVariable(@cuMemcpyAtoA_v2) + NextLine;
	result := result + 'cuMemcpyHtoAAsync_v2: ' + CheckRoutineVariable(@cuMemcpyHtoAAsync_v2) + NextLine;
	result := result + 'cuMemcpyAtoHAsync_v2: ' + CheckRoutineVariable(@cuMemcpyAtoHAsync_v2) + NextLine;
	result := result + 'cuMemcpy2D_v2: ' + CheckRoutineVariable(@cuMemcpy2D_v2) + NextLine;
	result := result + 'cuMemcpy2DUnaligned_v2: ' + CheckRoutineVariable(@cuMemcpy2DUnaligned_v2) + NextLine;
	result := result + 'cuMemcpy3D_v2: ' + CheckRoutineVariable(@cuMemcpy3D_v2) + NextLine;
	result := result + 'cuMemcpyHtoDAsync_v2: ' + CheckRoutineVariable(@cuMemcpyHtoDAsync_v2) + NextLine;
	result := result + 'cuMemcpyDtoHAsync_v2: ' + CheckRoutineVariable(@cuMemcpyDtoHAsync_v2) + NextLine;
	result := result + 'cuMemcpyDtoDAsync_v2: ' + CheckRoutineVariable(@cuMemcpyDtoDAsync_v2) + NextLine;
	result := result + 'cuMemcpy2DAsync_v2: ' + CheckRoutineVariable(@cuMemcpy2DAsync_v2) + NextLine;
	result := result + 'cuMemcpy3DAsync_v2: ' + CheckRoutineVariable(@cuMemcpy3DAsync_v2) + NextLine;
	result := result + 'cuMemsetD8_v2: ' + CheckRoutineVariable(@cuMemsetD8_v2) + NextLine;
	result := result + 'cuMemsetD16_v2: ' + CheckRoutineVariable(@cuMemsetD16_v2) + NextLine;
	result := result + 'cuMemsetD32_v2: ' + CheckRoutineVariable(@cuMemsetD32_v2) + NextLine;
	result := result + 'cuMemsetD2D8_v2: ' + CheckRoutineVariable(@cuMemsetD2D8_v2) + NextLine;
	result := result + 'cuMemsetD2D16_v2: ' + CheckRoutineVariable(@cuMemsetD2D16_v2) + NextLine;
	result := result + 'cuMemsetD2D32_v2: ' + CheckRoutineVariable(@cuMemsetD2D32_v2) + NextLine;
	result := result + 'cuArrayCreate_v2: ' + CheckRoutineVariable(@cuArrayCreate_v2) + NextLine;
	result := result + 'cuArrayGetDescriptor_v2: ' + CheckRoutineVariable(@cuArrayGetDescriptor_v2) + NextLine;
	result := result + 'cuArray3DCreate_v2: ' + CheckRoutineVariable(@cuArray3DCreate_v2) + NextLine;
	result := result + 'cuArray3DGetDescriptor_v2: ' + CheckRoutineVariable(@cuArray3DGetDescriptor_v2) + NextLine;
	result := result + 'cuTexRefSetAddress_v2: ' + CheckRoutineVariable(@cuTexRefSetAddress_v2) + NextLine;
	result := result + 'cuTexRefGetAddress_v2: ' + CheckRoutineVariable(@cuTexRefGetAddress_v2) + NextLine;
	result := result + 'cuGraphicsResourceGetMappedPointer_v2: ' + CheckRoutineVariable(@cuGraphicsResourceGetMappedPointer_v2) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuCtxDestroy_v2: ' + CheckRoutineVariable(@cuCtxDestroy_v2) + NextLine;
	result := result + 'cuCtxPopCurrent_v2: ' + CheckRoutineVariable(@cuCtxPopCurrent_v2) + NextLine;
	result := result + 'cuCtxPushCurrent_v2: ' + CheckRoutineVariable(@cuCtxPushCurrent_v2) + NextLine;
	result := result + 'cuStreamDestroy_v2: ' + CheckRoutineVariable(@cuStreamDestroy_v2) + NextLine;
	result := result + 'cuEventDestroy_v2: ' + CheckRoutineVariable(@cuEventDestroy_v2) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	result := result + 'cuTexRefSetAddress2D_v3: ' + CheckRoutineVariable(@cuTexRefSetAddress2D_v3) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4010


end;

function NotEqualPointers( ParaA, ParaB : pointer ) : string;
begin
	if ParaA <> ParaB then
	begin
		result := 'true';
	end else
	begin
		result := 'false'
	end;
end;

function CompareFunctionPointersV1andV2 : string;
begin

// additional:
	result := '';

{$if __CUDA_API_VERSION >= 3020}
	result := result + 'cuDeviceTotalMem_v2 <> cuDeviceTotalMem: ' + 		 NotEqualPointers( @cuDeviceTotalMem_v2, @cuDeviceTotalMem) + NextLine;
	result := result + 'cuCtxCreate_v2 <> cuCtxCreate: ' + 					 NotEqualPointers( @cuCtxCreate_v2, @cuCtxCreate) + NextLine;
	result := result + 'cuModuleGetGlobal_v2 <> cuModuleGetGlobal: ' + 		 NotEqualPointers( @cuModuleGetGlobal_v2, @cuModuleGetGlobal) + NextLine;
	result := result + 'cuMemGetInfo_v2 <> cuMemGetInfo: ' + 				 NotEqualPointers( @cuMemGetInfo_v2, @cuMemGetInfo) + NextLine;
	result := result + 'cuMemAlloc_v2 <> cuMemAlloc: ' + 					 NotEqualPointers( @cuMemAlloc_v2, @cuMemAlloc) + NextLine;
	result := result + 'cuMemAllocPitch_v2 <> cuMemAllocPitch: ' + 			 NotEqualPointers( @cuMemAllocPitch_v2, @cuMemAllocPitch) + NextLine;
	result := result + 'cuMemFree_v2 <> cuMemFree: ' +	 					 NotEqualPointers( @cuMemFree_v2, @cuMemFree) + NextLine;
	result := result + 'cuMemGetAddressRange_v2 <> cuMemGetAddressRange: ' + NotEqualPointers( @cuMemGetAddressRange_v2, @cuMemGetAddressRange) + NextLine;
	result := result + 'cuMemAllocHost_v2 <> cuMemAllocHost: ' + 			 NotEqualPointers( @cuMemAllocHost_v2, @cuMemAllocHost) + NextLine;
	result := result + 'cuMemHostGetDevicePointer_v2 <> cuMemHostGetDevicePointer: ' +	NotEqualPointers(  @cuMemHostGetDevicePointer_v2, @cuMemHostGetDevicePointer) + NextLine;
	result := result + 'cuMemcpyHtoD_v2 <> cuMemcpyHtoD: ' + NotEqualPointers( @cuMemcpyHtoD_v2, @cuMemcpyHtoD) + NextLine;
	result := result + 'cuMemcpyDtoH_v2 <> cuMemcpyDtoH: ' + NotEqualPointers( @cuMemcpyDtoH_v2, @cuMemcpyDtoH) + NextLine;
	result := result + 'cuMemcpyDtoD_v2 <> cuMemcpyDtoD: ' + NotEqualPointers( @cuMemcpyDtoD_v2, @cuMemcpyDtoD) + NextLine;
	result := result + 'cuMemcpyDtoA_v2 <> cuMemcpyDtoA: ' + NotEqualPointers( @cuMemcpyDtoA_v2, @cuMemcpyDtoA) + NextLine;
	result := result + 'cuMemcpyAtoD_v2 <> cuMemcpyAtoD: ' + NotEqualPointers( @cuMemcpyAtoD_v2, @cuMemcpyAtoD) + NextLine;
	result := result + 'cuMemcpyHtoA_v2 <> cuMemcpyHtoA: ' + NotEqualPointers( @cuMemcpyHtoA_v2, @cuMemcpyHtoA) + NextLine;
	result := result + 'cuMemcpyAtoH_v2 <> cuMemcpyAtoH: ' + NotEqualPointers( @cuMemcpyAtoH_v2, @cuMemcpyAtoH) + NextLine;
	result := result + 'cuMemcpyAtoA_v2 <> cuMemcpyAtoA: ' + NotEqualPointers( @cuMemcpyAtoA_v2, @cuMemcpyAtoA) + NextLine;
	result := result + 'cuMemcpyHtoAAsync_v2 <> cuMemcpyHtoAAsync: ' + NotEqualPointers(       @cuMemcpyHtoAAsync_v2, @cuMemcpyHtoAAsync) + NextLine;
	result := result + 'cuMemcpyAtoHAsync_v2 <> cuMemcpyAtoHAsync: ' + NotEqualPointers(       @cuMemcpyAtoHAsync_v2, @cuMemcpyAtoHAsync) + NextLine;
	result := result + 'cuMemcpy2D_v2 <> cuMemcpy2D: ' + NotEqualPointers(                     @cuMemcpy2D_v2, @cuMemcpy2D) + NextLine;
	result := result + 'cuMemcpy2DUnaligned_v2 <> cuMemcpy2DUnaligned: ' + NotEqualPointers(   @cuMemcpy2DUnaligned_v2, @cuMemcpy2DUnaligned) + NextLine;
	result := result + 'cuMemcpy3D_v2 <> cuMemcpy3D: ' + NotEqualPointers(                     @cuMemcpy3D_v2, @cuMemcpy3D) + NextLine;
	result := result + 'cuMemcpyHtoDAsync_v2 <> cuMemcpyHtoDAsync: ' + NotEqualPointers(       @cuMemcpyHtoDAsync_v2, @cuMemcpyHtoDAsync) + NextLine;
	result := result + 'cuMemcpyDtoHAsync_v2 <> cuMemcpyDtoHAsync: ' + NotEqualPointers(       @cuMemcpyDtoHAsync_v2, @cuMemcpyDtoHAsync) + NextLine;
	result := result + 'cuMemcpyDtoDAsync_v2 <> cuMemcpyDtoDAsync: ' + NotEqualPointers(       @cuMemcpyDtoDAsync_v2, @cuMemcpyDtoDAsync) + NextLine;
	result := result + 'cuMemcpy2DAsync_v2 <> cuMemcpy2DAsync: ' + NotEqualPointers(           @cuMemcpy2DAsync_v2, @cuMemcpy2DAsync) + NextLine;
	result := result + 'cuMemcpy3DAsync_v2 <> cuMemcpy3DAsync: ' + NotEqualPointers(           @cuMemcpy3DAsync_v2, @cuMemcpy3DAsync) + NextLine;
	result := result + 'cuMemsetD8_v2 <> cuMemsetD8: ' + NotEqualPointers(                     @cuMemsetD8_v2, @cuMemsetD8) + NextLine;
	result := result + 'cuMemsetD16_v2 <> cuMemsetD16: ' + NotEqualPointers(                   @cuMemsetD16_v2, @cuMemsetD16) + NextLine;
	result := result + 'cuMemsetD32_v2 <> cuMemsetD32: ' + NotEqualPointers(                   @cuMemsetD32_v2, @cuMemsetD32) + NextLine;
	result := result + 'cuMemsetD2D8_v2 <> cuMemsetD2D8: ' + NotEqualPointers(                 @cuMemsetD2D8_v2, @cuMemsetD2D8) + NextLine;
	result := result + 'cuMemsetD2D16_v2 <> cuMemsetD2D16: ' + NotEqualPointers(               @cuMemsetD2D16_v2, @cuMemsetD2D16) + NextLine;
	result := result + 'cuMemsetD2D32_v2 <> cuMemsetD2D32: ' + NotEqualPointers(               @cuMemsetD2D32_v2, @cuMemsetD2D32) + NextLine;
	result := result + 'cuArrayCreate_v2 <> cuArrayCreate: ' + NotEqualPointers(               @cuArrayCreate_v2, @cuArrayCreate) + NextLine;
	result := result + 'cuArrayGetDescriptor_v2 <> cuArrayGetDescriptor: ' + NotEqualPointers(            @cuArrayGetDescriptor_v2, @cuArrayGetDescriptor) + NextLine;
	result := result + 'cuArray3DCreate_v2 <> cuArray3DCreate: ' + NotEqualPointers(                      @cuArray3DCreate_v2, @cuArray3DCreate) + NextLine;
	result := result + 'cuArray3DGetDescriptor_v2 <> cuArray3DGetDescriptor: ' + NotEqualPointers(        @cuArray3DGetDescriptor_v2, @cuArray3DGetDescriptor) + NextLine;
	result := result + 'cuTexRefSetAddress_v2 <> cuTexRefSetAddress: ' + NotEqualPointers(                @cuTexRefSetAddress_v2, @cuTexRefSetAddress) + NextLine;
	result := result + 'cuTexRefGetAddress_v2 <> cuTexRefGetAddress: ' + NotEqualPointers(                @cuTexRefGetAddress_v2, @cuTexRefGetAddress) + NextLine;
	result := result + 'cuGraphicsResourceGetMappedPointer_v2 <> cuGraphicsResourceGetMappedPointer ' + NotEqualPointers( @cuGraphicsResourceGetMappedPointer_v2, @cuGraphicsResourceGetMappedPointer) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	result := result + 'cuCtxDestroy_v2 <> cuCtxDestroy: ' + NotEqualPointers(          @cuCtxDestroy_v2, @cuCtxDestroy ) + NextLine;
	result := result + 'cuCtxPopCurrent_v2 <> cuCtxPopCurrent: ' + NotEqualPointers(    @cuCtxPopCurrent_v2, @cuCtxPopCurrent ) + NextLine;
	result := result + 'cuCtxPushCurrent_v2 <> cuCtxPushCurrent: ' + NotEqualPointers(  @cuCtxPushCurrent_v2, @cuCtxPushCurrent ) + NextLine;
	result := result + 'cuStreamDestroy_v2 <> cuStreamDestroy: ' + NotEqualPointers(    @cuStreamDestroy_v2, @cuStreamDestroy ) + NextLine;
	result := result + 'cuEventDestroy_v2 <> cuEventDestroy: ' + NotEqualPointers(      @cuEventDestroy_v2, @cuEventDestroy ) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	result := result + 'cuTexRefSetAddress2D_v3 <> cuTexRefSetAddress2D: ' + NotEqualPointers(@cuTexRefSetAddress2D_v3, @cuTexRefSetAddress2D ) + NextLine;
{$ifend} // __CUDA_API_VERSION >= 4010


end;

procedure OverwriteOldFunctionPointersWithNewFunctionPointers;
begin
// additional:

{$if __CUDA_API_VERSION >= 3020}
	cuDeviceTotalMem := cuDeviceTotalMem_v2;
	cuCtxCreate := cuCtxCreate_v2;
	cuModuleGetGlobal := cuModuleGetGlobal_v2;
	cuMemGetInfo := cuMemGetInfo_v2;

	cuMemAlloc := cuMemAlloc_v2;
	cuMemAllocPitch := cuMemAllocPitch_v2;
	cuMemFree := cuMemFree_v2;
	cuMemGetAddressRange := cuMemGetAddressRange_v2;
	cuMemAllocHost := cuMemAllocHost_v2;
	cuMemHostGetDevicePointer := cuMemHostGetDevicePointer_v2;
	cuMemcpyHtoD := cuMemcpyHtoD_v2;
	cuMemcpyDtoH := cuMemcpyDtoH_v2;
	cuMemcpyDtoD := cuMemcpyDtoD_v2;
	cuMemcpyDtoA := cuMemcpyDtoA_v2;
	cuMemcpyAtoD := cuMemcpyAtoD_v2;
	cuMemcpyHtoA := cuMemcpyHtoA_v2;
	cuMemcpyAtoH := cuMemcpyAtoH_v2;
	cuMemcpyAtoA := cuMemcpyAtoA_v2;
	cuMemcpyHtoAAsync := cuMemcpyHtoAAsync_v2;
	cuMemcpyAtoHAsync := cuMemcpyAtoHAsync_v2;
	cuMemcpy2D := cuMemcpy2D_v2;
	cuMemcpy2DUnaligned := cuMemcpy2DUnaligned_v2;
	cuMemcpy3D := cuMemcpy3D_v2;
	cuMemcpyHtoDAsync := cuMemcpyHtoDAsync_v2;
	cuMemcpyDtoHAsync := cuMemcpyDtoHAsync_v2;
	cuMemcpyDtoDAsync := cuMemcpyDtoDAsync_v2;
	cuMemcpy2DAsync := cuMemcpy2DAsync_v2;
	cuMemcpy3DAsync := cuMemcpy3DAsync_v2;
	cuMemsetD8 := cuMemsetD8_v2;
	cuMemsetD16 := cuMemsetD16_v2;
	cuMemsetD32 := cuMemsetD32_v2;
	cuMemsetD2D8 := cuMemsetD2D8_v2;
	cuMemsetD2D16 := cuMemsetD2D16_v2;
	cuMemsetD2D32 := cuMemsetD2D32_v2;
	cuArrayCreate := cuArrayCreate_v2;
	cuArrayGetDescriptor := cuArrayGetDescriptor_v2;
	cuArray3DCreate := cuArray3DCreate_v2;
	cuArray3DGetDescriptor := cuArray3DGetDescriptor_v2;
	cuTexRefSetAddress := cuTexRefSetAddress_v2;
	cuTexRefGetAddress := cuTexRefGetAddress_v2;
	cuGraphicsResourceGetMappedPointer := cuGraphicsResourceGetMappedPointer_v2;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	cuCtxDestroy := cuCtxDestroy_v2;
	cuCtxPopCurrent := cuCtxPopCurrent_v2;
	cuCtxPushCurrent := cuCtxPushCurrent_v2;
	cuStreamDestroy := cuStreamDestroy_v2;
	cuEventDestroy := cuEventDestroy_v2;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 4010}
	cuTexRefSetAddress2D := cuTexRefSetAddress2D_v3;
{$ifend} // __CUDA_API_VERSION >= 4010

// unsure what to do with this investigate later ;)
(*
#if !defined(__CUDA_API_VERSION_INTERNAL)
#if defined(__CUDA_API_VERSION) && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010
	#define cuTexRefSetAddress2D                cuTexRefSetAddress2D_v2
#endif /* __CUDA_API_VERSION && __CUDA_API_VERSION >= 3020 && __CUDA_API_VERSION < 4010 */
#endif /* __CUDA_API_VERSION_INTERNAL */
*)


end;

procedure OverwriteOldFunctionRecordsWithNewFunctionRecords;
begin
// additional:

	// 3020
{$if __CUDA_API_VERSION >= 3020}
	SetupFunctionRecord( api_cuDeviceTotalMem, 			@cuDeviceTotalMem_v2,			3020 );
	SetupFunctionRecord( api_cuCtxCreate,				@cuCtxCreate_v2,				3020 );
	SetupFunctionRecord( api_cuModuleGetGlobal,			@cuModuleGetGlobal_v2,			3020 );
	SetupFunctionRecord( api_cuMemGetInfo,				@cuMemGetInfo_v2,				3020 );

	SetupFunctionRecord( api_cuMemAlloc,					@cuMemAlloc_v2,					3020 );
	SetupFunctionRecord( api_cuMemAllocPitch,			@cuMemAllocPitch_v2,			3020 );
	SetupFunctionRecord( api_cuMemFree,					@cuMemFree_v2,					3020 );
	SetupFunctionRecord( api_cuMemGetAddressRange,		@cuMemGetAddressRange_v2,		3020 );
	SetupFunctionRecord( api_cuMemAllocHost,			 	@cuMemAllocHost_v2,			 	3020 );
	SetupFunctionRecord( api_cuMemHostGetDevicePointer,	@cuMemHostGetDevicePointer_v2,	3020 );
	SetupFunctionRecord( api_cuMemcpyHtoD,				@cuMemcpyHtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoH,				@cuMemcpyDtoH_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoD,				@cuMemcpyDtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyDtoA,				@cuMemcpyDtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoD,				@cuMemcpyAtoD_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyHtoA,				@cuMemcpyHtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoH,				@cuMemcpyAtoH_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyAtoA,				@cuMemcpyAtoA_v2,				3020 );
	SetupFunctionRecord( api_cuMemcpyHtoAAsync,			@cuMemcpyHtoAAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyAtoHAsync,			@cuMemcpyAtoHAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy2D,					@cuMemcpy2D_v2,					3020 );
	SetupFunctionRecord( api_cuMemcpy2DUnaligned,		@cuMemcpy2DUnaligned_v2,		3020 );
	SetupFunctionRecord( api_cuMemcpy3D,				 	@cuMemcpy3D_v2,				 	3020 );
	SetupFunctionRecord( api_cuMemcpyHtoDAsync,			@cuMemcpyHtoDAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyDtoHAsync,			@cuMemcpyDtoHAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpyDtoDAsync,			@cuMemcpyDtoDAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy2DAsync,			@cuMemcpy2DAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemcpy3DAsync,			@cuMemcpy3DAsync_v2,			3020 );
	SetupFunctionRecord( api_cuMemsetD8,					@cuMemsetD8_v2,					3020 );
	SetupFunctionRecord( api_cuMemsetD16,				@cuMemsetD16_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD32,				@cuMemsetD32_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D8,				@cuMemsetD2D8_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D16,				@cuMemsetD2D16_v2,				3020 );
	SetupFunctionRecord( api_cuMemsetD2D32,				@cuMemsetD2D32_v2,				3020 );
	SetupFunctionRecord( api_cuArrayCreate,				@cuArrayCreate_v2,				3020 );
	SetupFunctionRecord( api_cuArrayGetDescriptor,		@cuArrayGetDescriptor_v2,		3020 );
	SetupFunctionRecord( api_cuArray3DCreate,			@cuArray3DCreate_v2,			3020 );
	SetupFunctionRecord( api_cuArray3DGetDescriptor,		@cuArray3DGetDescriptor_v2,		3020 );
	SetupFunctionRecord( api_cuTexRefSetAddress,			@cuTexRefSetAddress_v2,			3020 );
	SetupFunctionRecord( api_cuTexRefGetAddress,			@cuTexRefGetAddress_v2,			3020 );
	SetupFunctionRecord( api_cuGraphicsResourceGetMappedPointer, @cuGraphicsResourceGetMappedPointer_v2,	3020 );
{$ifend} // __CUDA_API_VERSION >= 3020

	// 4000
{$if __CUDA_API_VERSION >= 4000}
	SetupFunctionRecord( api_cuCtxDestroy, 		@cuCtxDestroy_v2,		 4000 );
	SetupFunctionRecord( api_cuCtxPopCurrent,	@cuCtxPopCurrent_v2,	 4000 );
	SetupFunctionRecord( api_cuCtxPushCurrent, 	@cuCtxPushCurrent_v2,	 4000 );
	SetupFunctionRecord( api_cuStreamDestroy,	@cuStreamDestroy_v2,	 4000 );
	SetupFunctionRecord( api_cuEventDestroy,		@cuEventDestroy_v2,	 	 4000 );
{$ifend} // __CUDA_API_VERSION >= 4000

	// 4010
{$if __CUDA_API_VERSION >= 4010}
	SetupFunctionRecord( api_cuTexRefSetAddress2D, @cuTexRefSetAddress2D_v3,	 4010 );
{$ifend} // __CUDA_API_VERSION >= 4010
end;

procedure ApplyPostDriverVersion3020Fix;
var
	vCudaErrorCode : CUResult;
	vDriverVersion : integer;
begin
	vCudaErrorCode := cuDriverGetVersion( vDriverVersion );
	if vCudaErrorCode = CUDA_SUCCESS then
	begin
		if vDriverVersion >= 3020 then
		begin
			OverwriteOldFunctionPointersWithNewFunctionPointers;
			OverwriteOldFunctionRecordsWithNewFunctionRecords;
		end;
	end;
end;

// returns true on success, false on failure
function LoadCudaDriverAPILibrary : boolean;
begin
	result := false;

	uCudaDriverAPILibraryHandle := LoadLibrary( uCudaDriverAPILibraryName );

	if pointer(uCudaDriverAPILibraryHandle) <> nil then
	begin
		result := true;
	end;
end;

// return true on success, false on failure
function UnloadCudaDriverAPILibrary : boolean;
begin
	result := false;
	if pointer(uCudaDriverAPILibraryHandle) <> nil then
	begin
		result := FreeLibrary( uCudaDriverAPILibraryHandle );
	end;
end;

function InitializeCudaDriverAPILibrary : boolean;
begin
	result := false;

	pointer(uCudaDriverAPILibraryHandle) := nil;

	ResetCudaDriverAPILibraryRoutineVariables;

	if LoadCudaDriverAPILibrary then
	begin
		result := true;

		GetCudaDriverAPILibraryRoutinesVariables;

		SetupCudaDriverAPIFunctionRecordArray;

		ApplyPostDriverVersion3020Fix;
	end;
end;

function FinalizeCudaDriverAPILibrary : boolean;
begin
	result := false;

	if UnloadCudaDriverAPILibrary then
	begin
		result := true;
	end;
end;

initialization

	uCudaDriverAPILibraryLoaded := false;

	if InitializeCudaDriverAPILibrary then
	begin
		uCudaDriverAPILibraryLoaded := true;

		// for debug/library/function loading inspection
//		writeln( CheckCudaDriverAPILibraryRoutineVariables );

//		writeln( CompareFunctionPointersV1andV2 );
	end;

finalization

	if uCudaDriverAPILibraryLoaded then
	begin
		if FinalizeCudaDriverAPILibrary then
		begin
			uCudaDriverAPILibraryLoaded := false;
		end;
	end;









(*

copy & paste code used for coding the unit implementation


// ===========================
// === CUDA Initialization ===
// ===========================

	TcuInit = function(Flags : longword) : CUresult; stdcall;

// ===============================
// === CUDA Version Management ===
// ===============================

	TcuDriverGetVersion = function (var driverVersion : integer) : CUresult stdcall;

// ==============================
// === CUDA Device Management ===
// ==============================

	TcuDeviceGet = function(var device : CUdevice; ordinal : longword) : CUresult; stdcall;
	TcuDeviceGetCount = function(var count : integer) : CUresult; stdcall;
	TcuDeviceGetName = function(name : PAnsiChar; len : integer; dev : CUdevice) : CUresult; stdcall;
	TcuDeviceComputeCapability = function(var major : integer; var minor : integer; dev : CUdevice) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuDeviceTotalMem = function(var bytes : size_t; dev : CUdevice) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuDeviceGetProperties = function(var prop : CUdevprop; dev : CUdevice) : CUresult; stdcall;
	TcuDeviceGetAttribute = function(var pi : integer; attrib : CUdevice_attribute; dev : CUdevice) : CUresult; stdcall;

// ===============================
// === CUDA Context Management ===
// ===============================

{$if __CUDA_API_VERSION >= 3020}
	TcuCtxCreate = function(var pctx : CUcontext; flags : longword; dev : CUdevice) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	TcuCtxDestroy = function(ctx : CUcontext) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

	TcuCtxAttach = function(var pctx : CUcontext; flags : longword) : CUresult; stdcall;
	TcuCtxDetach = function(ctx : CUcontext) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	TcuCtxPushCurrent = function(ctx : CUcontext) : CUresult; stdcall;
	TcuCtxPopCurrent = function(var pctx : CUcontext) : CUresult; stdcall;
	TcuCtxSetCurrent = function(ctx : CUcontext) : CUresult; stdcall;
	TcuCtxGetCurrent = function(var pctx : CUcontext) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

	TcuCtxGetDevice = function(var device : CUdevice) : CUresult; stdcall;
	TcuCtxSynchronize = function() : CUresult; stdcall;
	TcuCtxSetLimit = function(limit : CUlimit; value : size_t) : CUresult; stdcall;
	TcuCtxGetLimit = function(var pvalue : size_t; limit : CUlimit) : CUresult; stdcall;
	TcuCtxGetCacheConfig = function(var pconfig : CUfunc_cache) : CUresult; stdcall;
	TcuCtxSetCacheConfig = function(config : CUfunc_cache) : CUresult; stdcall;
	TcuCtxGetApiVersion = function(ctx : CUcontext; var version : longword) : CUresult; stdcall;

// ==============================
// === CUDA Module Management ===
// ==============================

	TcuModuleLoad = function(var module : CUmodule; const fname : PAnsiChar) : CUresult; stdcall;
	TcuModuleLoadData = function(var module : CUmodule; const image : pointer) : CUresult; stdcall;
	TcuModuleLoadDataEx = function
	(
		var module : CUmodule;
		const image : pointer;
		numOptions : longword;
		options : CUjit_option_array_pointer;
		optionValues : CUjit_option_value_array_pointer
	) : CUresult; stdcall;
	TcuModuleLoadFatBinary = function(var module : CUmodule; const fatCubin : pointer) : CUresult; stdcall;
	TcuModuleUnload = function(hmod : CUmodule) : CUresult; stdcall;
	TcuModuleGetFunction = function(var hfunc : CUfunction; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuModuleGetGlobal = function(var dptr : CUdeviceptr; var bytes : size_t; hmod : CUmodule; const name : PAnsiChar) : CUresult;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuModuleGetTexRef = function(var pTexRef : CUtexref; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;
	TcuModuleGetSurfRef = function(var pSurfRef : CUsurfref; hmod : CUmodule; const name : PAnsiChar) : CUresult; stdcall;

// ==============================
// === CUDA Memory Management ===
// ==============================

{$if __CUDA_API_VERSION >= 3020}
	TcuMemGetInfo = function(var free : size_t; var total : size_t ) : CUresult; stdcall;
	TcuMemAlloc = function(var dptr : CUdeviceptr; bytesize : size_t) : CUresult; stdcall;
	TcuMemAllocPitch = function
	(
		var dptr : CUdeviceptr;
		var pPitch : size_t;
		WidthInBytes : size_t;
		Height : size_t;
		ElementSizeBytes : longword
	) : CUresult; stdcall;
	TcuMemFree = function(dptr : CUdeviceptr) : CUresult; stdcall;
	TcuMemGetAddressRange = function(var pbase : CUdeviceptr; var psize : size_t; dptr : CUdeviceptr) : CUresult; stdcall;
	TcuMemAllocHost = function( var pp : pointer; bytesize : size_t ) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuMemFreeHost = function(p : pointer) : CUresult; stdcall;
	TcuMemHostAlloc = function(var pp : pointer; bytesize : size_t; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuMemHostGetDevicePointer = function(var pdptr : CUdeviceptr; p : pointer; Flags : longword) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuMemHostGetFlags = function(var pFlags : longword; p : pointer) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	TcuMemHostRegister = function( p : pointer; bytesize : size_t; Flags : longword) : CUresult; stdcall;
	TcuMemHostUnregister = function(p : pointer) : CUresult; stdcall;
	TcuMemcpy = function(dst : CUdeviceptr; src : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyPeer = function
	(
		dstDevice : CUdeviceptr;
		dstContext : CUcontext;
		srcDevice : CUdeviceptr;
		srcContext : CUcontext;
		ByteCount : size_t
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	TcuMemcpyHtoD = function(dstDevice : CUdeviceptr; const srcHost : pointer; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyDtoH = function(dstHost : pointer; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyDtoD = function(dstDevice : CUdeviceptr; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyDtoA = function(dstArray : CUarray; dstOffset : size_t; srcDevice : CUdeviceptr; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyAtoD = function(dstDevice : CUdeviceptr; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyHtoA = function(dstArray : CUarray; dstOffset : size_t; const srcHost : pointer; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyAtoH = function(dstHost : pointer; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpyAtoA = function(dstArray : CUarray; dstOffset : size_t; srcArray : CUarray; srcOffset : size_t; ByteCount : size_t) : CUresult; stdcall;
	TcuMemcpy2D = function(const pCopy : CUDA_MEMCPY2D_POINTER) : CUresult; stdcall;
	TcuMemcpy2DUnaligned = function(const pCopy : CUDA_MEMCPY2D_POINTER) : CUresult; stdcall;
	TcuMemcpy3D = function(const pCopy : CUDA_MEMCPY3D_POINTER) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	TcuMemcpy3DPeer = function(const pCopy : CUDA_MEMCPY3D_PEER_POINTER) : CUresult; stdcall;
	TcuMemcpyAsync = function(dst : CUdeviceptr; src : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemcpyPeerAsync = function
	(
		dstDevice : CUdeviceptr;
		dstContext : CUcontext;
		srcDevice : CUdeviceptr;
		srcContext : CUcontext;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	TcuMemcpyHtoDAsync = function(dstDevice : CUdeviceptr; const srcHost : pointer; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemcpyDtoHAsync = function(dstHost : pointer; srcDevice : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemcpyDtoDAsync = function(dstDevice : CUdeviceptr; srcDevice : CUdeviceptr; ByteCount : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemcpyHtoAAsync = function
	(
		dstArray : CUarray;
		dstOffset : size_t;
		const srcHost : pointer;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
	TcuMemcpyAtoHAsync = function
	(
		dstHost : pointer;
		srcArray : CUarray;
		srcOffset : size_t;
		ByteCount : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
	TcuMemcpy2DAsync = function(const pCopy : CUDA_MEMCPY2D_POINTER; hStream : CUstream) : CUresult; stdcall;
	TcuMemcpy3DAsync = function(const pCopy : CUDA_MEMCPY3D_POINTER; hStream : CUstream) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

{$if __CUDA_API_VERSION >= 4000}
	TcuMemcpy3DPeerAsync = function(const pCopy : CUDA_MEMCPY3D_PEER_POINTER; hStream : CUstream) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

{$if __CUDA_API_VERSION >= 3020}
	TcuMemsetD8 = function(dstDevice : CUdeviceptr; uc : byte; N : size_t) : CUresult; stdcall;
	TcuMemsetD16 = function(dstDevice : CUdeviceptr; us : word; N : size_t) : CUresult; stdcall;
	TcuMemsetD32 = function(dstDevice : CUdeviceptr; ui : longword; N : size_t) : CUresult; stdcall;
	TcuMemsetD2D8 = function(dstDevice : CUdeviceptr; dstPitch : size_t; uc : byte; Width : size_t; Height : size_t) : CUresult; stdcall;
	TcuMemsetD2D16 = function(dstDevice : CUdeviceptr; dstPitch : size_t; us : word; Width : size_t; Height : size_t) : CUresult; stdcall;
	TcuMemsetD2D32 = function(dstDevice : CUdeviceptr; dstPitch : size_t; ui : longword; Width : size_t; Height : size_t) : CUresult; stdcall;
	TcuMemsetD8Async = function(dstDevice : CUdeviceptr; uc : byte; N : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemsetD16Async = function(dstDevice : CUdeviceptr; us : word; N : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemsetD32Async = function(dstDevice : CUdeviceptr; ui : longword; N : size_t; hStream : CUstream) : CUresult; stdcall;
	TcuMemsetD2D8Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		uc : byte;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
	TcuMemsetD2D16Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		us : word;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
	TcuMemsetD2D32Async = function
	(
		dstDevice : CUdeviceptr;
		dstPitch : size_t;
		ui : longword;
		Width : size_t;
		Height : size_t;
		hStream : CUstream
	) : CUresult; stdcall;
	TcuArrayCreate = function(var pHandle : CUarray; const pAllocateArray : CUDA_ARRAY_DESCRIPTOR_POINTER ) : CUresult; stdcall;
	TcuArrayGetDescriptor = function(var pArrayDescriptor : CUDA_ARRAY_DESCRIPTOR; hArray : CUarray) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuArrayDestroy = function(hArray : CUarray) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuArray3DCreate = function(var pHandle : CUarray; const pAllocateArray : CUDA_ARRAY3D_DESCRIPTOR_POINTER ) : CUresult; stdcall;
	TcuArray3DGetDescriptor = function(var pArrayDescriptor : CUDA_ARRAY3D_DESCRIPTOR; hArray : CUarray) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

// ===============================
// === CUDA Unified Addressing ===
// ===============================

{$if __CUDA_API_VERSION >= 4000}
	TcuPointerGetAttribute = function(var data : pointer; attribute : CUpointer_attribute; ptr : CUdeviceptr ) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

// ==============================
// === CUDA Stream Management ===
// ==============================

	TcuStreamCreate = function(var phStream : CUstream; Flags : longword) : CUresult; stdcall;
	TcuStreamWaitEvent = function(hStream : CUstream; hEvent : CUevent; Flags : longword) : CUresult; stdcall;
	TcuStreamQuery = function(hStream : CUstream) : CUresult; stdcall;
	TcuStreamSynchronize = function(hStream : CUstream) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	TcuStreamDestroy = function(hStream : CUstream) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

// =============================
// === CUDA Event Management ===
// =============================

	TcuEventCreate = function(var phEvent : CUevent; Flags : longword) : CUresult; stdcall;
	TcuEventRecord = function(hEvent : CUevent; hStream : CUstream) : CUresult; stdcall;
	TcuEventQuery = function(hEvent : CUevent) : CUresult; stdcall;
	TcuEventSynchronize = function(hEvent : CUevent) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	TcuEventDestroy = function(hEvent : CUevent) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000
	TcuEventElapsedTime = function(var pMilliseconds : float; hStart : CUevent; hEnd : CUevent) : CUresult; stdcall;

// ==============================
// === CUDA Execution Control ===
// ==============================
	TcuFuncGetAttribute = function(var pi : integer; attrib : CUfunction_attribute; hfunc : CUfunction) : CUresult; stdcall;
	TcuFuncSetCacheConfig = function(hfunc : CUfunction; config : CUfunc_cache) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 4000}
	TcuLaunchKernel = function
	(
		f : CUfunction;
		gridDimX : longword;
		gridDimY : longword;
		gridDimZ : longword;
		blockDimX : longword;
		blockDimY : longword;
		blockDimZ : longword;
		sharedMemBytes : longword;
		hStream : CUstream;
//		kernelParams : Ppointer;
//		extra : Ppointer
		kernelParams : CUKernelParamArrayPointer;
		extra : CUKernelParamArrayPointer
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000

	//
	// Execution Control [DEPRECATED]
	//
	// This section describes the deprecated execution control functions of the
	// low-level CUDA driver application programming interface.
	//
	TcuFuncSetBlockShape = function(hfunc : CUfunction; x : integer; y : integer; z : integer) : CUresult; stdcall;
	TcuFuncSetSharedSize = function(hfunc : CUfunction; bytes : longword) : CUresult; stdcall;
	TcuParamSetSize = function(hfunc : CUfunction; numbytes : longword) : CUresult; stdcall;
	TcuParamSeti = function(hfunc : CUfunction; offset : integer; value : longword) : CUresult; stdcall;
	TcuParamSetf = function(hfunc : CUfunction; offset : integer; value : float) : CUresult; stdcall;
	TcuParamSetv = function(hfunc : CUfunction; offset : integer; ptr : pointer; numbytes : longword) : CUresult; stdcall;
	TcuLaunch = function(f : CUfunction) : CUresult; stdcall;
	TcuLaunchGrid = function(f : CUfunction; grid_width : integer; grid_height : integer) : CUresult; stdcall;
	TcuLaunchGridAsync = function(f : CUfunction; grid_width : integer; grid_height : integer; hStream : CUstream) : CUresult; stdcall;
	TcuParamSetTexRef = function(hfunc : CUfunction; texunit : integer; hTexRef : CUtexref) : CUresult; stdcall;

// =========================================
// === CUDA Texture Reference Management ===
// =========================================
	TcuTexRefSetArray = function(hTexRef : CUtexref; hArray : CUarray; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuTexRefSetAddress = function(var ByteOffset : size_t; hTexRef : CUtexref; dptr : CUdeviceptr; bytes : size_t) : CUresult; stdcall;
	TcuTexRefSetAddress2D = function
	(
		hTexRef : CUtexref;
		const desc : CUDA_ARRAY_DESCRIPTOR_POINTER;
		dptr : CUdeviceptr;
		Pitch : size_t
	) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020
	TcuTexRefSetFormat = function(hTexRef : CUtexref; fmt : CUarray_format; NumPackedComponents : integer) : CUresult; stdcall;
	TcuTexRefSetAddressMode = function(hTexRef : CUtexref; dim : integer; am : CUaddress_mode) : CUresult; stdcall;
	TcuTexRefSetFilterMode = function(hTexRef : CUtexref; fm : CUfilter_mode) : CUresult; stdcall;
	TcuTexRefSetFlags = function(hTexRef : CUtexref; Flags : longword) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuTexRefGetAddress = function(var pdptr : CUdeviceptr; hTexRef : CUtexref) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuTexRefGetArray = function(var phArray : CUarray; hTexRef : CUtexref) : CUresult; stdcall;
	TcuTexRefGetAddressMode = function(var pam : CUaddress_mode; hTexRef : CUtexref; dim : integer) : CUresult; stdcall;
	TcuTexRefGetFilterMode = function(var pfm : CUfilter_mode; hTexRef : CUtexref) : CUresult; stdcall;
	TcuTexRefGetFormat = function( var pFormat : CUarray_format; var pNumChannels : integer; hTexRef : CUtexref) : CUresult; stdcall;
	TcuTexRefGetFlags = function(var pFlags : longword; hTexRef : CUtexref) : CUresult; stdcall;
	TcuTexRefCreate = function(var pTexRef : CUtexref) : CUresult; stdcall;
	TcuTexRefDestroy = function(hTexRef : CUtexref) : CUresult; stdcall;

// =========================================
// === CUDA Surface Reference Management ===
// =========================================
	TcuSurfRefSetArray = function(hSurfRef : CUsurfref; hArray : CUarray; Flags : longword) : CUresult; stdcall;
	TcuSurfRefGetArray = function( var phArray : CUarray; hSurfRef : CUsurfref) : CUresult; stdcall;

// =======================================
// === CUDA Peer Context Memory Access ===
// =======================================

{$if __CUDA_API_VERSION >= 4000}
	TcuDeviceCanAccessPeer = function(var canAccessPeer : integer; dev : CUdevice; peerDev : CUdevice) : CUresult; stdcall;
	TcuCtxEnablePeerAccess = function(peerContext : CUcontext; Flags : longword) : CUresult; stdcall;
	TcuCtxDisablePeerAccess = function(peerContext : CUcontext) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 4000


// ======================================
// === CUDA Graphics Interoperability ===
// ======================================

	TcuGraphicsUnregisterResource = function(resource : CUgraphicsResource) : CUresult; stdcall;
	TcuGraphicsSubResourceGetMappedArray = function
	(
		var pArray : CUarray;
		resource : CUgraphicsResource;
		arrayIndex : longword;
		mipLevel : longword
	) : CUresult; stdcall;

{$if __CUDA_API_VERSION >= 3020}
	TcuGraphicsResourceGetMappedPointer = function(var pDevPtr : CUdeviceptr; var pSize : size_t; resource : CUgraphicsResource) : CUresult; stdcall;
{$ifend} // __CUDA_API_VERSION >= 3020

	TcuGraphicsResourceSetMapFlags = function(resource : CUgraphicsResource; flags : longword) : CUresult; stdcall;
	TcuGraphicsMapResources = function(count : longword; resources : CUgraphicsResourceArrayPointer; hStream : CUstream) : CUresult; stdcall;
	TcuGraphicsUnmapResources = function(count : longword; resources : CUgraphicsResourceArrayPointer; hStream : CUstream) : CUresult; stdcall;

// ====================================
// === CUDA OpenGL Interoperability ===
// ====================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ========================================
// === CUDA Direct3D 9 Interoperability ===
// ========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 10 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// =========================================
// === CUDA Direct3D 11 Interoperability ===
// =========================================

// should be moved and implemented in a seperate file/unit like *.h version.

// ===================================
// === CUDA VDPAU Interoperability ===
// ===================================

// should be moved and implemented in a seperate file/unit like *.h version.


*)



end.
