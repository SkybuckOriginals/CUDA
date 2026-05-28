unit unit_TCudaDriverMemoryManagement_version_023;

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverContext_version_023,
	unit_TCudaDriverArray_version_023,
	unit_TCudaDriverStream_version_023;


type
	TCudaMemoryPointer = CUdeviceptr;

// this class could also be different maybe, but for now gonna let it be ;)
	TCudaDriverMemoryManagement = class(TCudaDriverBase)
	private

	protected

	public
		constructor Create;
		destructor Destroy; override;

		class function GetMemoryInformation( var ParaMemoryFree : NativeUInt; var ParaMemoryTotal : NativeUInt ) : boolean;

		class function AllocateMemory( var ParaCudaMemoryPointer : TCudaMemoryPointer; ParaSize : NativeUInt ) : boolean;
		class function AllocatePitchedMemory
		(
			var ParaCudaMemoryPointer : TCudaMemoryPointer;
			var ParaPitch : NativeUInt;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt;
			ParaElementSize : longword
		) : boolean;

		class function FreeMemory( ParaCudaMemoryPointer : TCudaMemoryPointer ) : boolean;

		class function GetCudaBasePointer( var ParaCudaBasePointer : TCudaMemoryPointer; ParaSize : NativeUInt; ParaCudaMemoryPointer : TCudaMemoryPointer ) : boolean;

		// higher copy/memory performance, but takes up system memory.
		class function AllocatePageLockedHostMemory( var ParaPointer : pointer; ParaSize : NativeUInt ) : boolean;
		class function FreePageLockedHostMemory( ParaPointer : pointer ) : boolean;

		// CU_CTX_MAP_HOST flag must have been specified for certain options when context was created.
		// must also be freed with FreePageLockedHostMemory
		class function AllocatePageLockedHostMemoryWithOptions( var ParaPointer : pointer; ParaSize : NativeUInt; ParaOptions : longword ) : boolean;

		// CU_MEMALLOCHOST_DEVICEMAP must have been specified in a call to AllocatePageLockedHostMemoryWithOptions.
		class function GetPinnedMemoryMappedCudaPointer( var ParaCudaMemoryPointer : TCudaMemoryPointer; ParaPointer : pointer; ParaOptions : longword = 0 ) : boolean;

		// The pointer must reside in an allocation performed by one of the two AllocatePageLockedHostMemory class functions.
		class function GetPinnedOptionsForPointer( var ParaOptions : longword; ParaPointer : pointer ) : boolean;

		// see cuda documentation how to use this class function, there are many requirements/restrictions, like 4 KB alignment for pointer and size.
		// also creation flags in context creation.
		class function PageLockHostMemory( ParaPointer : pointer; ParaSize : NativeUInt; ParaOptions : longword ) : boolean;
		class function PageUnLockHostMemory( ParaPointer : pointer ) : boolean;

		// This class function is only allowed in contexts which support unified addressing.
		class function CopyMemoryUnifiedSynchronous( ParaDestination : TCudaMemoryPointer; ParaSource : TCudaMemoryPointer; ParaSize : NativeUInt ) : boolean;

		class function CopyMemoryBetweenTwoContextsSynchronous
		(
			ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
			ParaDestinationContext : TCudaDriverContext;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceContext : TCudaDriverContext;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromHostToDeviceSynchronous
		(
			ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceHostMemoryPointer : pointer;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromDeviceToHostSynchronous
		(
			ParaDestinationHostMemoryPointer : pointer;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromDeviceToDeviceAsynchronous
		(
			ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt
		) : boolean;


		class function CopyMemoryFromDeviceToCuda1DArray
		(
			ParaDestCuda1DArray : TCudaDriverArray;
			ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt
		) : boolean;

		// dest cuda memory pointer must be aligned with the cuda array elements.
		class function CopyMemoryFrom1DArrayToDevice
		(
			ParaDestCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceCuda1DArray : TCudaDriverArray;
			ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromHostToCuda1DArray
		(
			ParaDestCuda1DArray : TCudaDriverArray;
			ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
			ParaSourceHostPointer : pointer;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromCuda1DArrayToHost
		(
			ParaDestHostPointer : pointer;
			ParaSourceCuda1DArray : TCudaDriverArray;
			ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
			ParaBytes : NativeUInt
		) : boolean;

		class function CopyMemoryFromCuda1DArraytoCuda1DArray
		(
			ParaDestCuda1DArray : TCudaDriverArray;
			ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
			ParaSourceCuda1DArray : TCudaDriverArray;
			ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
			ParaBytes : NativeUInt
		) : boolean;

		// see documentation for 2d copy parameter structure
		class function Copy2DMemory( ParaCopyParameters : CUDA_MEMCPY2D_POINTER ) : boolean;

		// see documentation for 2d copy parameter structure
		class function Copy2DMemoryUnaligned( ParaCopyParameters : CUDA_MEMCPY2D_POINTER ) : boolean;

		// see documentation for 3d copy parameter structure
		class function Copy3DMemory( ParaCopyParameters : CUDA_MEMCPY3D_POINTER ) : boolean;

		// see documentation for 3d copy parameter structure for peers.
		class function Copy3DMemoryBetweenTwoContextsSynchronous
		(
			ParaCopyParameters : CUDA_MEMCPY3D_PEER_POINTER
		) : boolean;

		class function CopyMemoryAsynchronousUnifiedOptionalStream
		(
			ParaDestCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function CopyMemoryBetweenTwoContextsAsynchronous
		(
			ParaDestCudaMemoryPointer : TCudaMemoryPointer;
			ParaDestContext : TCudaDriverContext;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceContext : TCudaDriverContext;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function CopyPageLockedMemoryFromHostToDeviceAsynchronousOptionalStream
		(
			ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceHostMemoryPointer : pointer;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function CopyPageLockedMemoryFromDeviceToHostAsynchronousOptionalStream
		(
			ParaDestinationHostMemoryPointer : pointer;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;


		class function CopyMemoryFromDeviceToDeviceAsynchronousOptionalStream
		(
			ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
			ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function CopyPagedLockedMemoryFromHostToCuda1DArrayAsynchronousOptionalStream
		(
			ParaDestCuda1DArray : TCudaDriverArray;
			ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
			ParaSourceHostPointer : pointer;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function CopyPageLockedMemoryFromCuda1DArrayToHostAsynchronousOptionalStream
		(
			ParaDestHostPointer : pointer;
			ParaSourceCuda1DArray : TCudaDriverArray;
			ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
			ParaBytes : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		// see documentation for 2d copy parameter structure
		class function CopyPackedLock2DMemoryAsynchronousOptionalStream
		(
			ParaCopyParameters : CUDA_MEMCPY2D_POINTER;
			ParaStream : TCudaDriverStream
		) : boolean;

		// see documentation for 3d copy parameter structure
		class function CopyPageLocked3DMemoryAsynchronousOptionalStream
		(
			ParaCopyParameters : CUDA_MEMCPY3D_POINTER;
			ParaStream : TCudaDriverStream
		) : boolean;

		// see documentation for 3d copy parameter structure for peers.
		class function Copy3DMemoryBetweenTwoContextsAsynchronous
		(
			ParaCopyParameters : CUDA_MEMCPY3D_PEER_POINTER;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function FillMemoryWithBytes
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : byte;
			ParaElementCount : NativeUInt
		) : boolean;

		class function FillMemoryWithWords
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : word;
			ParaElementCount : NativeUInt
		) : boolean;

		class function FillMemoryWithLongwords
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : longword;
			ParaElementCount : NativeUInt
		) : boolean;

		// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
		class function Fill2DMemoryWithBytes
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : byte;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt
		) : boolean;

		// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
		class function Fill2DMemoryWithWords
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : word;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt
		) : boolean;

		class function Fill2DMemoryWithLongwords
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : longword;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt
		) : boolean;

		class function FillMemoryWithBytesAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : byte;
			ParaElementCount : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function FillMemoryWithWordsAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : word;
			ParaElementCount : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function FillMemoryWithLongwordsAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaElementValue : longword;
			ParaElementCount : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function Fill2DMemoryWithBytesAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : byte;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function Fill2DMemoryWithWordsAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : word;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;

		class function Fill2DMemoryWithLongwordsAsynchronousOptionalStream
		(
			ParaCudaMemoryPointer : TCudaMemoryPointer;
			ParaPitchInBytes : NativeUInt;
			ParaElementValue : longword;
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt;
			ParaStream : TCudaDriverStream
		) : boolean;




	end;


implementation

constructor TCudaDriverMemoryManagement.Create;
begin
	inherited Create;

end;

destructor TCudaDriverMemoryManagement.Destroy;
begin

	inherited Destroy;
end;

class function TCudaDriverMemoryManagement.GetMemoryInformation( var ParaMemoryFree : NativeUInt; var ParaMemoryTotal : NativeUInt ) : boolean;
begin
	result := false;

	if cuMemGetInfo( ParaMemoryFree, ParaMemoryTotal ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.AllocateMemory( var ParaCudaMemoryPointer : TCudaMemoryPointer; ParaSize : NativeUInt ) : boolean;
begin
	result := false;

	if cuMemAlloc( ParaCudaMemoryPointer, ParaSize ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.AllocatePitchedMemory
(
	var ParaCudaMemoryPointer : TCudaMemoryPointer;
	var ParaPitch : NativeUInt;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt;
	ParaElementSize : longword
) : boolean;
begin
	result := false;

	if (ParaElementSize = 4) or (ParaElementSize = 8) or (ParaElementSize = 16) then
	begin
		if cuMemAllocPitch( ParaCudaMemoryPointer, ParaPitch, ParaWidth, ParaHeight, ParaElementSize ) = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

class function TCudaDriverMemoryManagement.FreeMemory( ParaCudaMemoryPointer : TCudaMemoryPointer ) : boolean;
begin
	result := false;

	if cuMemFree( ParaCudaMemoryPointer ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.GetCudaBasePointer( var ParaCudaBasePointer : TCudaMemoryPointer; ParaSize : NativeUInt; ParaCudaMemoryPointer : TCudaMemoryPointer ) : boolean;
begin
	result := false;

	if cuMemGetAddressRange( ParaCudaBasePointer, ParaSize, ParaCudaMemoryPointer ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.AllocatePageLockedHostMemory( var ParaPointer : pointer; ParaSize : NativeUInt ) : boolean;
begin
	result := false;

	if cuMemAllocHost( ParaPointer, ParaSize ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FreePageLockedHostMemory( ParaPointer : pointer ) : boolean;
begin
	result := false;

	if cuMemFreeHost( ParaPointer ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// CU_CTX_MAP_HOST flag must have been specified for certain options when context was created.
class function TCudaDriverMemoryManagement.AllocatePageLockedHostMemoryWithOptions( var ParaPointer : pointer; ParaSize : NativeUInt; ParaOptions : longword ) : boolean;
begin
	result := false;

	if cuMemHostAlloc( ParaPointer, ParaSize, ParaOptions ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// CU_MEMALLOCHOST_DEVICEMAP must have been specified in a call to AllocatePageLockedHostMemoryWithOptions.
class function TCudaDriverMemoryManagement.GetPinnedMemoryMappedCudaPointer( var ParaCudaMemoryPointer : TCudaMemoryPointer; ParaPointer : pointer; ParaOptions : longword = 0 ) : boolean;
begin
	result := false;

	if cuMemHostGetDevicePointer( ParaCudaMemoryPointer, ParaPointer, ParaOptions ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.GetPinnedOptionsForPointer( var ParaOptions : longword; ParaPointer : pointer ) : boolean;
begin
	result := false;

	if cuMemHostGetFlags( ParaOptions, ParaPointer ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see cuda documentation how to use this class function, there are many requirements/restrictions, like 4 KB alignment for pointer and size.
// also creation flags in context creation.
class function TCudaDriverMemoryManagement.PageLockHostMemory( ParaPointer : pointer; ParaSize : NativeUInt; ParaOptions : longword ) : boolean;
begin
	result := false;

	if cuMemHostRegister( ParaPointer, ParaSize, ParaOptions ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.PageUnLockHostMemory( ParaPointer : pointer ) : boolean;
begin
	result := false;

	if cuMemHostUnregister( ParaPointer ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function is only allowed in contexts which support unified addressing.
class function TCudaDriverMemoryManagement.CopyMemoryUnifiedSynchronous( ParaDestination : TCudaMemoryPointer; ParaSource : TCudaMemoryPointer; ParaSize : NativeUInt ) : boolean;
begin
	result := false;

	if cuMemcpy( ParaDestination, ParaSource, ParaSize ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryBetweenTwoContextsSynchronous
(
	ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
	ParaDestinationContext : TCudaDriverContext;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceContext : TCudaDriverContext;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyPeer
	(
		ParaDestinationCudaMemoryPointer,
		ParaDestinationContext.Handle,
		ParaSourceCudaMemoryPointer,
		ParaSourceContext.Handle,
		ParaBytes
	)  = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous
(
	ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceHostMemoryPointer : pointer;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyHtoD( ParaDestinationCudaMemoryPointer, ParaSourceHostMemoryPointer, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous
(
	ParaDestinationHostMemoryPointer : pointer;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyDtoH( ParaDestinationHostMemoryPointer, ParaSourceCudaMemoryPointer, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromDeviceToDeviceAsynchronous
(
	ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyDtoD( ParaDestinationCudaMemoryPointer, ParaSourceCudaMemoryPointer, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromDeviceToCuda1DArray
(
	ParaDestCuda1DArray : TCudaDriverArray;
	ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyDtoA( ParaDestCuda1DArray.Handle, ParaDestCuda1DArrayOffsetInBytes, ParaSourceCudaMemoryPointer, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// dest cuda memory pointer must be aligned with the cuda array elements.
class function TCudaDriverMemoryManagement.CopyMemoryFrom1DArrayToDevice
(
	ParaDestCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceCuda1DArray : TCudaDriverArray;
	ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyAtoD( ParaDestCudaMemoryPointer, ParaSourceCuda1DArray.Handle, ParaSourceCuda1DArrayOffsetInBytes, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromHostToCuda1DArray
(
	ParaDestCuda1DArray : TCudaDriverArray;
	ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
	ParaSourceHostPointer : pointer;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyHtoA(ParaDestCuda1DArray.Handle, ParaDestCuda1DArrayOffsetInBytes, ParaSourceHostPointer, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromCuda1DArrayToHost
(
	ParaDestHostPointer : pointer;
	ParaSourceCuda1DArray : TCudaDriverArray;
	ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyAtoH( ParaDestHostPointer, ParaSourceCuda1DArray.Handle, ParaSourceCuda1DArrayOffsetInBytes, ParaBytes ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromCuda1DArraytoCuda1DArray
(
	ParaDestCuda1DArray : TCudaDriverArray;
	ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
	ParaSourceCuda1DArray : TCudaDriverArray;
	ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
	ParaBytes : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemcpyAtoA
	(
		ParaDestCuda1DArray.Handle,
		ParaDestCuda1DArrayOffsetInBytes,
		ParaSourceCuda1DArray.Handle,
		ParaSourceCuda1DArrayOffsetInBytes,
		ParaBytes
	) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 2d copy parameter structure
class function TCudaDriverMemoryManagement.Copy2DMemory( ParaCopyParameters : CUDA_MEMCPY2D_POINTER ) : boolean;
begin
	result := false;

	if cuMemcpy2D( ParaCopyParameters ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 2d copy parameter structure
class function TCudaDriverMemoryManagement.Copy2DMemoryUnaligned( ParaCopyParameters : CUDA_MEMCPY2D_POINTER ) : boolean;
begin
	result := false;

	if cuMemcpy2DUnaligned( ParaCopyParameters ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 3d copy parameter structure
class function TCudaDriverMemoryManagement.Copy3DMemory( ParaCopyParameters : CUDA_MEMCPY3D_POINTER ) : boolean;
begin
	result := false;

	if cuMemcpy3D( ParaCopyParameters ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 3d copy parameter structure for peers.
class function TCudaDriverMemoryManagement.Copy3DMemoryBetweenTwoContextsSynchronous
(
	ParaCopyParameters : CUDA_MEMCPY3D_PEER_POINTER
) : boolean;
begin
	result := false;

	if cuMemcpy3DPeer( ParaCopyParameters ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryAsynchronousUnifiedOptionalStream
(
	ParaDestCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyAsync( ParaDestCudaMemoryPointer, ParaSourceCudaMemoryPointer, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryBetweenTwoContextsAsynchronous
(
	ParaDestCudaMemoryPointer : TCudaMemoryPointer;
	ParaDestContext : TCudaDriverContext;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceContext : TCudaDriverContext;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
begin
	result := false;

	if cuMemcpyPeerAsync
	(
		ParaDestCudaMemoryPointer,
		ParaDestContext.Handle,
		ParaSourceCudaMemoryPointer,
		ParaSourceContext.Handle,
		ParaBytes,
		ParaStream.Handle
	)  = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyPageLockedMemoryFromHostToDeviceAsynchronousOptionalStream
(
	ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceHostMemoryPointer : pointer;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyHtoDAsync( ParaDestinationCudaMemoryPointer, ParaSourceHostMemoryPointer, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyPageLockedMemoryFromDeviceToHostAsynchronousOptionalStream
(
	ParaDestinationHostMemoryPointer : pointer;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyDtoHAsync( ParaDestinationHostMemoryPointer, ParaSourceCudaMemoryPointer, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyMemoryFromDeviceToDeviceAsynchronousOptionalStream
(
	ParaDestinationCudaMemoryPointer : TCudaMemoryPointer;
	ParaSourceCudaMemoryPointer : TCudaMemoryPointer;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyDtoDAsync( ParaDestinationCudaMemoryPointer, ParaSourceCudaMemoryPointer, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyPagedLockedMemoryFromHostToCuda1DArrayAsynchronousOptionalStream
(
	ParaDestCuda1DArray : TCudaDriverArray;
	ParaDestCuda1DArrayOffsetInBytes : NativeUInt;
	ParaSourceHostPointer : pointer;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyHtoAAsync(ParaDestCuda1DArray.Handle, ParaDestCuda1DArrayOffsetInBytes, ParaSourceHostPointer, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.CopyPageLockedMemoryFromCuda1DArrayToHostAsynchronousOptionalStream
(
	ParaDestHostPointer : pointer;
	ParaSourceCuda1DArray : TCudaDriverArray;
	ParaSourceCuda1DArrayOffsetInBytes : NativeUInt;
	ParaBytes : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpyAtoHAsync( ParaDestHostPointer, ParaSourceCuda1DArray.Handle, ParaSourceCuda1DArrayOffsetInBytes, ParaBytes, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 2d copy parameter structure
class function TCudaDriverMemoryManagement.CopyPackedLock2DMemoryAsynchronousOptionalStream
(
	ParaCopyParameters : CUDA_MEMCPY2D_POINTER;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpy2DAsync( ParaCopyParameters, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 3d copy parameter structure
class function TCudaDriverMemoryManagement.CopyPageLocked3DMemoryAsynchronousOptionalStream
(
	ParaCopyParameters : CUDA_MEMCPY3D_POINTER;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemcpy3DAsync( ParaCopyParameters, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// see documentation for 3d copy parameter structure for peers.
class function TCudaDriverMemoryManagement.Copy3DMemoryBetweenTwoContextsAsynchronous
(
	ParaCopyParameters : CUDA_MEMCPY3D_PEER_POINTER;
	ParaStream : TCudaDriverStream
) : boolean;
begin
	result := false;

	if cuMemcpy3DPeerAsync( ParaCopyParameters, ParaStream.Handle ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithBytes
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : byte;
	ParaElementCount : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD8( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithWords
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : word;
	ParaElementCount : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD16( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithLongwords
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : longword;
	ParaElementCount : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD32( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithBytes
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : byte;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD2D8( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithWords
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : word;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD2D16( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithLongwords
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : longword;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt
) : boolean;
begin
	result := false;

	if cuMemsetD2D32( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithBytesAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : byte;
	ParaElementCount : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD8Async( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithWordsAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : word;
	ParaElementCount : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD16Async( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

class function TCudaDriverMemoryManagement.FillMemoryWithLongwordsAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaElementValue : longword;
	ParaElementCount : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD32Async( ParaCudaMemoryPointer, ParaElementValue, ParaElementCount, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;


// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithBytesAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : byte;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD2D8Async( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithWordsAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : word;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD2D16Async( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// This class function performs fastest when the pitch is one that has been passed back by AllocatePitchedMemory().
class function TCudaDriverMemoryManagement.Fill2DMemoryWithLongwordsAsynchronousOptionalStream
(
	ParaCudaMemoryPointer : TCudaMemoryPointer;
	ParaPitchInBytes : NativeUInt;
	ParaElementValue : longword;
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt;
	ParaStream : TCudaDriverStream
) : boolean;
var
	vStream : TCudaDriverStream;
begin
	result := false;

	vStream := nil;
	if ParaStream <> nil then
	begin
		vStream := ParaStream.Handle;
	end;

	if cuMemsetD2D32Async( ParaCudaMemoryPointer, ParaPitchInBytes, ParaElementValue, ParaWidth, ParaHeight, vStream ) = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// cuArrayCreate implemented in TCudaDriverArray
// cuArrayGetDescriptor implemented in TCudaDriverArray
// cuArrayDestroy implemented in TCudaDriverArray
// cuArray3DCreate implemented in TCudaDriverArray
// cuArray3DGetDescriptor implemented in TCudaDriverArray


end.
