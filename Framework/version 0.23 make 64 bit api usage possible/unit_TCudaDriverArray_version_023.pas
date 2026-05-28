unit unit_TCudaDriverArray_version_023;

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023;

// Minimum Enumeration Size of 4 bytes required for C/C++ NVCUDA.DLL driver api library.
{$MINENUMSIZE 4}

// set to longword just in case ;)
const
	CudaDriverArrayLayered : longword = $01;
	CudaDriverArraySurfaceBinding : longword = $02;

type
	TCudaDriverArrayElementType =
	(
		CudaDriverArrayTypeByte = $01,
		CudaDriverArrayTypeWord = $02,
		CudaDriverArrayTypeLongword = $03,

		CudaDriverArrayTypeShortint = $08,
		CudaDriverArrayTypeSmallint = $09,
		CudaDriverArrayTypeInteger = $0a,

		CudaDriverArrayTypeHalf = $10,
		CudaDriverArrayTypeSingle = $20
	);

	TCudaDriverArray = class(TCudaDriverBase)
	private

	protected
		mHandle : CUarray;
		mDescriptor2D : CUDA_ARRAY_DESCRIPTOR;
		mDescriptor3D : CUDA_ARRAY3D_DESCRIPTOR;
		mOpen : boolean;
		m3D : boolean;

		function GetWidth : NativeUInt;
		function GetHeight : NativeUInt;
		function GetDepth : NativeUInt;
		function GetElementType : TCudaDriverArrayElementType;
		function GetChannelCount : longword;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		// if depth is 0 it will create a 2d array otherwise a 3d array.
		function Open
		(
			ParaWidth : NativeUInt;
			ParaHeight : NativeUInt;
			ParaDepth : NativeUInt;
			ParaElementType : TCudaDriverArrayElementType;
			ParaChannelCount : longword;
			ParaFlags : longword
		) : boolean;

		function Close : boolean;

		function GetDescriptor : boolean;

		property Handle : CUArray read mHandle;

		property Width : NativeUInt read GetWidth;
		property Height : NativeUInt read GetHeight;
		property Depth : NativeUInt read GetDepth;
		property ElementType : TCudaDriverArrayElementType read GetElementType;
		property ChannelCount : longword read GetChannelCount;
		property IsOpen : boolean read mOpen;
		property Is3D : boolean read m3D;
	end;

implementation

constructor TCudaDriverArray.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverArray.Destroy;
begin

	inherited Destroy;
end;

// maybe it doesn't make much sense to do this... because if the object only uses
// a part of the api it could still have functioned ! ;)
// so perhaps another approach is to try and avoid executing procedures
// if an api is not present but this could lead to bugs in the app... hmmm...
// it's going to get too tricky to try and code around missing apis...
// my framework is pretty good the way it is... so I am gonna go with all or nothing
// per object ;) :)
// if I want older special backwards compatible stuff then I ll have to find another
// way to do that... maybe special code in classes and add dependencies and/or
// special branches or special classes etc ;) :)

procedure TCudaDriverArray.Reset;
begin
	inherited Reset;

	mHandle := nil;

	mDescriptor2D.Width := 0;
	mDescriptor2D.Height := 0;
	longword(mDescriptor2D.Format) := 0;
	mDescriptor2D.NumChannels := 0;

	mDescriptor3D.Width := 0;
	mDescriptor3D.Height := 0;
	mDescriptor3D.Depth := 0;
	longword(mDescriptor3D.Format) := 0;
	mDescriptor3D.NumChannels := 0;
	mDescriptor3D.Flags := 0;

	mOpen := false;
	m3D := false;
end;

function TCudaDriverArray.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuArrayCreate );
	result := result and AddCudaAPIDependency( api_cuArray3DCreate );
	result := result and AddCudaAPIDependency( api_cuArrayDestroy );
	result := result and AddCudaAPIDependency( api_cuArray3DGetDescriptor );
	result := result and AddCudaAPIDependency( api_cuArrayGetDescriptor );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

function TCudaDriverArray.GetWidth : NativeUInt;
begin
	if m3D then
	begin
		result := mDescriptor3D.Width;
	end else
	begin
		result := mDescriptor2D.Width;
	end;
end;

function TCudaDriverArray.GetHeight : NativeUInt;
begin
	if m3D then
	begin
		result := mDescriptor3D.Height;
	end else
	begin
		result := mDescriptor2D.Height;
	end;
end;

function TCudaDriverArray.GetDepth : NativeUInt;
begin
	if m3D then
	begin
		result := mDescriptor3D.Depth;
	end else
	begin
		result := 0;
	end;
end;

function TCudaDriverArray.GetElementType : TCudaDriverArrayElementType;
begin
	if m3D then
	begin
		result := TCudaDriverArrayElementType(mDescriptor3D.Format);
	end else
	begin
		result := TCudaDriverArrayElementType(mDescriptor2D.Format);
	end;
end;

function TCudaDriverArray.GetChannelCount : longword;
begin
	if m3D then
	begin
		result := mDescriptor3D.NumChannels;
	end else
	begin
		result := mDescriptor2D.NumChannels;
	end;
end;

function TCudaDriverArray.Open
(
	ParaWidth : NativeUInt;
	ParaHeight : NativeUInt;
	ParaDepth : NativeUInt;
	ParaElementType : TCudaDriverArrayElementType;
	ParaChannelCount : longword;
	ParaFlags : longword
) : boolean;
begin
	result := false;

	if not mOpen then
	begin
		if (ParaChannelCount=1) or (ParaChannelCount=2) or (ParaChannelCount=4) then
		begin
			if ParaDepth = 0 then
			begin
				mDescriptor2D.Width := ParaWidth;
				mDescriptor2D.Height := ParaHeight;
				mDescriptor2D.Format := CUarray_format(ParaElementType);
				mDescriptor2D.NumChannels := ParaChannelCount;

				mCudaErrorCode := cuArrayCreate( mHandle, @mDescriptor2D );
				if mCudaErrorCode = CUDA_SUCCESS then
				begin
					m3D := false;
					mOpen := true;
					result := true;
				end;
			end else
			begin
				mDescriptor3D.Width := ParaWidth;
				mDescriptor3D.Height := ParaHeight;
				mDescriptor3D.Depth := ParaDepth;
				mDescriptor3D.Format := CUarray_format(ParaElementType);
				mDescriptor3D.NumChannels := ParaChannelCount;
				mDescriptor3D.Flags := ParaFlags;

				mCudaErrorCode := cuArray3DCreate( mHandle, @mDescriptor3D );
				if mCudaErrorCode = CUDA_SUCCESS then
				begin
					m3D := true;
					mOpen := true;
					result := true;
				end;
			end;
		end;
	end;
end;

function TCudaDriverArray.Close : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuArrayDestroy( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := false;
			result := true;
		end;
	end;
end;

function TCudaDriverArray.GetDescriptor : boolean;
begin
	result := false;

	if m3D then
	begin
		mCudaErrorCode := cuArray3DGetDescriptor( mDescriptor3D, mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end else
	begin
		mCudaErrorCode := cuArrayGetDescriptor( mDescriptor2D, mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;



end.
