unit unit_TCudaDriverGraphicsResourceOpenGL_version_023;

interface

uses
	unit_cuda_driver_api_version_016,
	unit_cuda_driver_api_open_gl_interoperability_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverStream_version_023,
	unit_TInteropBufferObject_version_001; // coupled in an independant way, that's cool, this unit will simply stay the same for a long time most likely ;)
//	unit_TGLBufferObject_version_020; // decoupled for now.

type
	TCudaDriverGraphicsResourceOpenGL = class(TCudaDriverBase)
	private

	protected
		mHandle : CUgraphicsResource;
		mRegistered : boolean;
		mMapped : boolean;

		mRemotePointer : Cudeviceptr;
		mRemoteSize : NativeUInt;
	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

//		function RegisterBufferObject( ParaBufferObject : TGLBufferObject; ParaFlags : CUgraphicsRegisterFlags ) : boolean;
		function RegisterBufferObject( ParaBufferObject : TInteropBufferObject; ParaFlags : CUgraphicsRegisterFlags ) : boolean; // decouple it
		function Unregister : boolean;

		function Map( ParaStream : TCudaDriverStream ) : boolean;
		function Unmap( ParaStream : TCudaDriverStream ) : boolean;

		function GetRemotePointerAndRemoteSize : boolean;

		property IsRegistered : boolean read mRegistered;
		property IsMapped : boolean read mMapped;

		property RemotePointer : CUdeviceptr read mRemotePointer;
		property RemoteSize : NativeUInt read mRemoteSize;
	end;

implementation

//uses
//	unit_cuda_driver_api_open_gl_interoperability_version_016;

constructor TCudaDriverGraphicsResourceOpenGL.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverGraphicsResourceOpenGL.Destroy;
begin

	inherited Destroy;
end;

procedure TCudaDriverGraphicsResourceOpenGL.Reset;
begin
	inherited Reset;

	mHandle := nil;
	mRegistered := false;
	mMapped := false;
end;

function TCudaDriverGraphicsResourceOpenGL.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuGraphicsGLRegisterBuffer );
	result := result and AddCudaAPIDependency( api_cuGraphicsUnregisterResource );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

//function TCudaDriverGraphicsResourceOpenGL.RegisterBufferObject( ParaBufferObject : TGLBufferObject; ParaFlags : CUgraphicsRegisterFlags ) : boolean;
// decouple it from GLBufferObject so cuda is not tied in to a specific opengl unit version.
function TCudaDriverGraphicsResourceOpenGL.RegisterBufferObject( ParaBufferObject : TInteropBufferObject; ParaFlags : CUgraphicsRegisterFlags ) : boolean;
begin
	result := false;

	// a programmer should make sure that it's not registered already, so he must manually unregister it ;) this enforces correct programming ;) :) by not doing anything automatically :)
	if not mRegistered then
	begin
		mCudaErrorCode := cuGraphicsGLRegisterBuffer( mHandle, ParaBufferObject.Handle, ParaFlags );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mRegistered := true;
			result := true;
		end;
	end;
end;

function TCudaDriverGraphicsResourceOpenGL.Unregister : boolean;
begin
	result := false;

	// if a resource was registered then
	if mRegistered then
	begin
		// unregister it
		mCudaErrorCode := cuGraphicsUnregisterResource( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mRegistered := false;
			result := true;
		end;
	end;
end;

// I could make it so that it remembers to which stream it was mapped, but for now I am gonna leave
// it the way it is because I am not yet sure if I need that functionality ;) :)
// and leaving a dangling stream reference might be a bit dangerous so I rather avoid adding that if not necessary ;) :)
function TCudaDriverGraphicsResourceOpenGL.Map( ParaStream : TCudaDriverStream ) : boolean;
begin
	result := false;

	// a resource must be registered first.
	if mRegistered then
	begin
		// a resource must not already be mapped I think ;) so let it be a failure if the programmer tries to double map for now ;)
		if not mMapped then
		begin
			mCudaErrorCode := cuGraphicsMapResources( 1, @mHandle, ParaStream.Handle );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				mMapped := true;
				result := true;
			end;
		end;
	end;
end;

function TCudaDriverGraphicsResourceOpenGL.Unmap( ParaStream : TCudaDriverStream ) : boolean;
begin
	result := false;

	// a resource must be registered first.
	if mRegistered then
	begin
		// a resource must be mapped.
		if mMapped then
		begin
			mCudaErrorCode := cuGraphicsUnmapResources( 1, @mHandle, ParaStream.Handle );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				mMapped := false;
				result := true;
			end;
		end;
	end;
end;

function TCudaDriverGraphicsResourceOpenGL.GetRemotePointerAndRemoteSize : boolean;
begin
	result := false;

	if mRegistered then
	begin
		if mMapped then
		begin
			mCudaErrorCode := cuGraphicsResourceGetMappedPointer( mRemotePointer, mRemoteSize, mHandle );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				result := true;
			end;
		end;
	end
end;

end.


	// to be implemented/added ;)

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



