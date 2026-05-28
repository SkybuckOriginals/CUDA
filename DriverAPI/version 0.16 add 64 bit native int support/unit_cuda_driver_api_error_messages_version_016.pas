unit unit_cuda_driver_api_error_messages_version_016;

{

cuda driver api error messages

version 0.12 created on 1 june 2012 by Skybuck Flying/Harald Houppermans

Extra unit by Skybuck for programs to use to display error strings
or error descriptions for more information for user if something
goes wrong than just an error number ;) :)

Because looking up error codes on google or in file was starting to annoy
me somewhat ;) :) So this can be done better by the program itself ! ;) :)
(If it wants too ! ;) :)

By keeping the unit seperated the unit can be ignored if the arrays
and error codes become out of sync/inconsistent and no time to fix it ;)
then just leave unit out ;) :)

Also cuts back on cuda api lines of text somewhat for easier scrolling
and less confusion hopefully and keeps it more pure to the original ;) :)
which is important and also if anybody ever does a re-translation
then at least this unit will keep existing and can be easily used/updated ! ;) :)
and thus remains somewhat independant ! ;) :)

^^^ smiley overload lol yup typically me ! ;) :) ^^^ =DDD

Oh well yeah, I have so much fun coding this stuff, even with a hernia ? to be
confirmed by MRI scanner within a month hmmm.... ! ;) :)

Hmm interesting this unit is going to be a bit more complex and a bit more
robust then I initialized thought because of error code ranges being
fragmented, interesting delphi language limitation lol ;) :) and also
security/crash risk with new/out of range error codes but now solved by
using safe functions to get the error string or error description ;)

}

interface

uses
	unit_cuda_driver_api_version_016;

// special/custom cuda error codes by me/Skybuck for ease of use ;)
// custom error codes by Skybuck
//const
//	NO_CUDA_ERROR = 8888; // this one will be defined in driver api for easy of use ;)
//	CUDA_ERROR_UNDEFINED = X; // any number that is not defined.

function GetCudaErrorString( ParaCudaErrorCode : CUresult ) : string;
function GetCudaErrorDescription( ParaCudaErrorCode : CUresult ) : string;

implementation

// ===============================
// === Cuda Error String ===
// ===============================

const
	ConstCudaErrorUndefinedString = 'CUDA_ERROR_UNDEFINED';
	ConstCudaErrorUndefinedDescription = 'The api call returned a new api error code unknown to this software.';

const
	// delphi language problem, solved by inserting strings CUDA_ERROR_UNDEFINED
	ConstCudaErrorString0to8 : array[0..8] of string =
	(
		'CUDA_SUCCESS', //                          	= 0,
		'CUDA_ERROR_INVALID_VALUE', //             		= 1,
		'CUDA_ERROR_OUT_OF_MEMORY', //             		= 2,
		'CUDA_ERROR_NOT_INITIALIZED', //           		= 3,
		'CUDA_ERROR_DEINITIALIZED', //             		= 4,
		'CUDA_ERROR_PROFILER_DISABLED', // 	       		= 5,
		'CUDA_ERROR_PROFILER_NOT_INITIALIZED', //       = 6,
		'CUDA_ERROR_PROFILER_ALREADY_STARTED', //       = 7,
		'CUDA_ERROR_PROFILER_ALREADY_STOPPED'  //       = 8,
	);

	ConstCudaErrorString100to101 : array[100..101] of string =
	(
		'CUDA_ERROR_NO_DEVICE', //                      = 100,
		'CUDA_ERROR_INVALID_DEVICE'  //                 = 101,
	);

	ConstCudaErrorString200to202 : array[200..202] of string =
	(
		'CUDA_ERROR_INVALID_IMAGE', //                  = 200,
		'CUDA_ERROR_INVALID_CONTEXT', //                = 201,
		'CUDA_ERROR_CONTEXT_ALREADY_CURRENT'  //        = 202,
	);

	ConstCudaErrorString205to216 : array[205..216] of string =
	(
		'CUDA_ERROR_MAP_FAILED', //                     = 205,
		'CUDA_ERROR_UNMAP_FAILED', //                   = 206,
		'CUDA_ERROR_ARRAY_IS_MAPPED', //                = 207,
		'CUDA_ERROR_ALREADY_MAPPED', //                 = 208,
		'CUDA_ERROR_NO_BINARY_FOR_GPU', //              = 209,
		'CUDA_ERROR_ALREADY_ACQUIRED', //               = 210,
		'CUDA_ERROR_NOT_MAPPED', //                     = 211,
		'CUDA_ERROR_NOT_MAPPED_AS_ARRAY', //            = 212,
		'CUDA_ERROR_NOT_MAPPED_AS_POINTER', //          = 213,
		'CUDA_ERROR_ECC_UNCORRECTABLE', //              = 214,
		'CUDA_ERROR_UNSUPPORTED_LIMIT', //              = 215,
		'CUDA_ERROR_CONTEXT_ALREADY_IN_USE'  //         = 216,
	);

	ConstCudaErrorString300to304 : array[300..304] of string =
	(
		'CUDA_ERROR_INVALID_SOURCE', //                 = 300,
		'CUDA_ERROR_FILE_NOT_FOUND', //                 = 301,
		'CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND', // = 302,
		'CUDA_ERROR_SHARED_OBJECT_INIT_FAILED', //      = 303,
		'CUDA_ERROR_OPERATING_SYSTEM' //                = 304,
	);

	ConstCudaErrorString400to400 : array[400..400] of string =
	(
		'CUDA_ERROR_INVALID_HANDLE' //                  = 400,
	);

	ConstCudaErrorString500to500 : array[500..500] of string =
	(

		'CUDA_ERROR_NOT_FOUND'  //                      = 500,
	);

	ConstCudaErrorString600to600 : array[600..600] of string =
	(
		'CUDA_ERROR_NOT_READY'  //                      = 600,
	);

	ConstCudaErrorString700to705 : array[700..705] of string =
	(

		'CUDA_ERROR_LAUNCH_FAILED', //                  = 700,
		'CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES', //        = 701,
		'CUDA_ERROR_LAUNCH_TIMEOUT', //                 = 702,
		'CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING', //  = 703,
		'CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED', //	= 704,
		'CUDA_ERROR_PEER_ACCESS_NOT_ENABLED'  //		= 705,
	);

	ConstCudaErrorString708to709 : array[708..709] of string =
	(
		'CUDA_ERROR_PRIMARY_CONTEXT_ACTIVE', //         = 708,
		'CUDA_ERROR_CONTEXT_IS_DESTROYED'  //           = 709,
	);

	ConstCudaErrorString999to999 : array[999..999] of string =
	(
		'CUDA_ERROR_UNKNOWN'  //                        = 999
	);

	// custom cuda error by skybuck
	ConstCudaErrorString8888to8889 : array[8888..8889] of string =
	(
		'NO_CUDA_ERROR',  //                        	= 8888
		'CUDA_ERROR_API_FUNCTION_MISSING' //       		= 8889
	);

// ==============================
// === Cuda Error Description ===
// ==============================

Const
	ConstCudaErrorDescription0to8 : array[0..8] of string =
	(
		'The API call returned with no errors. In the case of query calls, this ' +
		'can also mean that the operation being queried is complete (see ' +
		'cuEventQuery() and cuStreamQuery()).',
		// CUDA_SUCCESS                              = 0,

		//
		'This indicates that one or more of the parameters passed to the API call ' +
		'is not within an acceptable range of values.',
		//
		// CUDA_ERROR_INVALID_VALUE                  = 1,

		//
		'The API call failed because it was unable to allocate enough memory to ' +
		'perform the requested operation.',
		//
		// CUDA_ERROR_OUT_OF_MEMORY                  = 2,

		//
		'This indicates that the CUDA driver has not been initialized with ' +
		'cuInit() or that initialization has failed.',
		//
		// CUDA_ERROR_NOT_INITIALIZED                = 3,

		//
		'This indicates that the CUDA driver is in the process of shutting down.',
		//
		// CUDA_ERROR_DEINITIALIZED                  = 4,

		//
		'This indicates profiling APIs are called while application is running ' +
		'in visual profiler mode.',
		//
		// CUDA_ERROR_PROFILER_DISABLED			     = 5,

		//
		'This indicates profiling has not been initialized for this context. ' +
		'Call cuProfilerInitialize() to resolve this.',
		//
		// CUDA_ERROR_PROFILER_NOT_INITIALIZED       = 6,

		//
		'This indicates profiler has already been started and probably ' +
		'cuProfilerStart() is incorrectly called.',
		//
		// CUDA_ERROR_PROFILER_ALREADY_STARTED       = 7,

		//
		'This indicates profiler has already been stopped and probably ' +
		'cuProfilerStop() is incorrectly called.'
		//
		// CUDA_ERROR_PROFILER_ALREADY_STOPPED       = 8,
	);

	ConstCudaErrorDescription100to101 : array[100..101] of string =
	(
		//
		'This indicates that no CUDA-capable devices were detected by the installed ' +
		'CUDA driver.',
		//
		// CUDA_ERROR_NO_DEVICE                      = 100,

		//
		'This indicates that the device ordinal supplied by the user does not ' +
		'correspond to a valid CUDA device.'
		//
		// CUDA_ERROR_INVALID_DEVICE                 = 101,
	);

	ConstCudaErrorDescription200to202 : array[200..202] of string =
	(

		//
		'This indicates that the device kernel image is invalid. This can also ' +
		'indicate an invalid CUDA module.',
		//
		// CUDA_ERROR_INVALID_IMAGE                  = 200,

		//
		'This most frequently indicates that there is no context bound to the ' +
		'current thread. This can also be returned if the context passed to an ' +
		'API call is not a valid handle (such as a context that has had ' +
		'cuCtxDestroy() invoked on it). This can also be returned if a user ' +
		'mixes different API versions (i.e. 3010 context with 3020 API calls). ' +
		'See cuCtxGetApiVersion() for more details.',
		//
		// CUDA_ERROR_INVALID_CONTEXT                = 201,

		//
		'This indicated that the context being supplied as a parameter to the ' +
		'API call was already the active context. ' +
		'\deprecated ' +
		'This error return is deprecated as of CUDA 3.2. It is no longer an ' +
		'error to attempt to push the active context via cuCtxPushCurrent().'
		//
		// CUDA_ERROR_CONTEXT_ALREADY_CURRENT        = 202,
	);

	ConstCudaErrorDescription205to216 : array[205..216] of string =
	(
		//
		'This indicates that a map or register operation has failed.',
		//
		// CUDA_ERROR_MAP_FAILED                     = 205,

		//
		'This indicates that an unmap or unregister operation has failed.',
		//
		// CUDA_ERROR_UNMAP_FAILED                   = 206,

		//
		'This indicates that the specified array is currently mapped and thus ' +
		'cannot be destroyed.',
		//
		// CUDA_ERROR_ARRAY_IS_MAPPED                = 207,

		//
		'This indicates that the resource is already mapped.',
		//
		// CUDA_ERROR_ALREADY_MAPPED                 = 208,

		//
		'This indicates that there is no kernel image available that is suitable ' +
		'for the device. This can occur when a user specifies code generation ' +
		'options for a particular CUDA source file that do not include the ' +
		'corresponding device configuration.',
		//
		// CUDA_ERROR_NO_BINARY_FOR_GPU              = 209,

		//
		'This indicates that a resource has already been acquired.',
		//
		// CUDA_ERROR_ALREADY_ACQUIRED               = 210,

		//
		'This indicates that a resource is not mapped.',
		//
		// CUDA_ERROR_NOT_MAPPED                     = 211,

		//
		'This indicates that a mapped resource is not available for access as an ' +
		'array.',
		//
		// CUDA_ERROR_NOT_MAPPED_AS_ARRAY            = 212,

		//
		'This indicates that a mapped resource is not available for access as a ' +
		'pointer.',
		//
		// CUDA_ERROR_NOT_MAPPED_AS_POINTER          = 213,

		//
		'This indicates that an uncorrectable ECC error was detected during ' +
		'execution.',
		//
		// CUDA_ERROR_ECC_UNCORRECTABLE              = 214,

		//
		'This indicates that the CUlimit passed to the API call is not ' +
		'supported by the active device.',
		//
		// CUDA_ERROR_UNSUPPORTED_LIMIT              = 215,

		//
		'This indicates that the CUcontext passed to the API call can ' +
		'only be bound to a single CPU thread at a time but is already ' +
		'bound to a CPU thread.'
		//
		// CUDA_ERROR_CONTEXT_ALREADY_IN_USE         = 216,
	);

	ConstCudaErrorDescription300to304 : array[300..304] of string =
	(
		//
		'This indicates that the device kernel source is invalid.',
		//
		// CUDA_ERROR_INVALID_SOURCE                 = 300,

		//
		'This indicates that the file specified was not found.',
		//
		// CUDA_ERROR_FILE_NOT_FOUND                 = 301,

		//
		'This indicates that a link to a shared object failed to resolve.',
		//
		// CUDA_ERROR_SHARED_OBJECT_SYMBOL_NOT_FOUND = 302,

		//
		'This indicates that initialization of a shared object failed.',
		//
		// CUDA_ERROR_SHARED_OBJECT_INIT_FAILED      = 303,

		//
		'This indicates that an OS call failed. '
		//
		// CUDA_ERROR_OPERATING_SYSTEM               = 304,
	);

	ConstCudaErrorDescription400to400 : array[400..400] of string =
	(
		//
		'This indicates that a resource handle passed to the API call was not ' +
		'valid. Resource handles are opaque types like CUstream and CUevent.'
		//
		// CUDA_ERROR_INVALID_HANDLE                 = 400,
	);

	ConstCudaErrorDescription500to500 : array[500..500] of string =
	(

		//
		'This indicates that a named symbol was not found. Examples of symbols ' +
		'are global/constant variable names, texture names, and surface names.'
		//
		// CUDA_ERROR_NOT_FOUND                      = 500,
	);

	ConstCudaErrorDescription600to600 : array[600..600] of string =
	(

		//
		'This indicates that asynchronous operations issued previously have not ' +
		'completed yet. This result is not actually an error, but must be indicated ' +
		'differently than // CUDA_SUCCESS (which indicates completion). Calls that ' +
		'may return this value include cuEventQuery() and cuStreamQuery().'
		//
		// CUDA_ERROR_NOT_READY                      = 600,
	);

	ConstCudaErrorDescription700to705 : array[700..705] of string =
	(
		//
		'An exception occurred on the device while executing a kernel. Common ' +
		'causes include dereferencing an invalid device pointer and accessing ' +
		'out of bounds shared memory. The context cannot be used, so it must ' +
		'be destroyed (and a new one should be created). All existing device ' +
		'memory allocations from this context are invalid and must be ' +
		'reconstructed if the program is to continue using CUDA.',
		//
		// CUDA_ERROR_LAUNCH_FAILED                  = 700,

		//
		'This indicates that a launch did not occur because it did not have ' +
		'appropriate resources. This error usually indicates that the user has ' +
		'attempted to pass too many arguments to the device kernel, or the ' +
		'kernel launch specifies too many threads for the kernel''s register ' +
		'count. Passing arguments of the wrong size (i.e. a 64-bit pointer ' +
		'when a 32-bit int is expected) is equivalent to passing too many ' +
		'arguments and can also result in this error.',
		//
		// CUDA_ERROR_LAUNCH_OUT_OF_RESOURCES        = 701,

		//
		'This indicates that the device kernel took too long to execute. This can ' +
		'only occur if timeouts are enabled - see the device attribute ' +
		'CU_DEVICE_ATTRIBUTE_KERNEL_EXEC_TIMEOUT for more information. The ' +
		'context cannot be used (and must be destroyed similar to ' +
		'// CUDA_ERROR_LAUNCH_FAILED). All existing device memory allocations from ' +
		'this context are invalid and must be reconstructed if the program is to ' +
		'continue using CUDA.',
		//
		// CUDA_ERROR_LAUNCH_TIMEOUT                 = 702,

		//
		'This error indicates a kernel launch that uses an incompatible texturing ' +
		'mode.',
		//
		// CUDA_ERROR_LAUNCH_INCOMPATIBLE_TEXTURING  = 703,

		//
		'This error indicates that a call to cuCtxEnablePeerAccess() is ' +
		'trying to re-enable peer access to a context which has already ' +
		'had peer access to it enabled.',
		//
		// CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED = 704,

		//
		'This error indicates that cuCtxDisablePeerAccess() is ' +
		'trying to disable peer access which has not been enabled yet ' +
		'via cuCtxEnablePeerAccess().'
		//
		// CUDA_ERROR_PEER_ACCESS_NOT_ENABLED    = 705,
	);

	ConstCudaErrorDescription708to709 : array[708..709] of string =
	(
		//
		'This error indicates that the primary context for the specified device ' +
		'has already been initialized.',
		//
		// CUDA_ERROR_PRIMARY_CONTEXT_ACTIVE         = 708,

		//
		'This error indicates that the context current to the calling thread ' +
		'has been destroyed using cuCtxDestroy, or is a primary context which ' +
		'has not yet been initialized.'
		//
		// CUDA_ERROR_CONTEXT_IS_DESTROYED           = 709,
	);

	ConstCudaErrorDescription999to999 : array[999..999] of string =
	(
		//
		'This indicates that an unknown internal error has occurred.'
		//
		// CUDA_ERROR_UNKNOWN                        = 999
	);

	// custom error by Skybuck
	ConstCudaErrorDescription8888to8889 : array[8888..8889] of string =
	(
		//
		'No cuda error code is present so it''s most likely a non-cuda error/problem.',
		//
		// NO_CUDA_ERROR                        = 8888

		//
		'This indicates a cuda api function is missing in the driver/dll.'
		//
		// CUDA_ERROR_API_FUNCTION_MISSING      = 8889
	);

// ================================
// === function implementations ===
// ================================

// helper function

function GetStringElement( ParaInteger : integer; const ParaStringArray : array of string; var ParaString : string ) : boolean;
begin
	result := false;

	if	(ParaInteger >= Low(ParaStringArray)) and
		(ParaInteger <= High(ParaStringArray)) then
	begin
		ParaString := ParaStringArray[ParaInteger];
		result := true;
	end;
end;

function GetCudaErrorString( ParaCudaErrorCode : CUresult ) : string;
var
	vErrorString : string;
begin
	pointer(vErrorString) := nil;

	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString0to8)), ConstCudaErrorString0to8, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString100to101)), ConstCudaErrorString100to101, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString200to202)), ConstCudaErrorString200to202, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString205to216)), ConstCudaErrorString205to216, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString300to304)), ConstCudaErrorString300to304, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString400to400)), ConstCudaErrorString400to400, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString500to500)), ConstCudaErrorString500to500, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString600to600)), ConstCudaErrorString600to600, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString700to705)), ConstCudaErrorString700to705, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString708to709)), ConstCudaErrorString708to709, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString999to999)), ConstCudaErrorString999to999, vErrorString ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorString8888to8889)), ConstCudaErrorString8888to8889, vErrorString ) then
	begin
		vErrorString := ConstCudaErrorUndefinedString;
	end;

	result := vErrorString;
end;

function GetCudaErrorDescription( ParaCudaErrorCode : CUresult ) : string;
var
	vErrorDescription : string;
begin
	pointer(vErrorDescription) := nil;

	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription0to8)), ConstCudaErrorDescription0to8, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription100to101)), ConstCudaErrorDescription100to101, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription200to202)), ConstCudaErrorDescription200to202, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription205to216)), ConstCudaErrorDescription205to216, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription300to304)), ConstCudaErrorDescription300to304, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription400to400)), ConstCudaErrorDescription400to400, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription500to500)), ConstCudaErrorDescription500to500, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription600to600)), ConstCudaErrorDescription600to600, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription700to705)), ConstCudaErrorDescription700to705, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription708to709)), ConstCudaErrorDescription708to709, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription999to999)), ConstCudaErrorDescription999to999, vErrorDescription ) then
	if not GetStringElement( Ord(ParaCudaErrorCode) - Ord(Low(ConstCudaErrorDescription8888to8889)), ConstCudaErrorDescription8888to8889, vErrorDescription ) then
	begin
		vErrorDescription := ConstCudaErrorUndefinedDescription;
	end;

	result := vErrorDescription;
end;

end.
