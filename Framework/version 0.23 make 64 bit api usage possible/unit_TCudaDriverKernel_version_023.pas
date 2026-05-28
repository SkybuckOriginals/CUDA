unit unit_TCudaDriverKernel_version_023;

{

version 0.22 created on 12 february 2015

+ Loaded field and property added to kernel to more easily tell if a kernel and it's module were sucessfully loaded ;) :)

}

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverStream_version_023,
	unit_TKernelLaunchParameters_version_023;


// Minimum Enumeration Size of 4 bytes required for C/C++ NVCUDA.DLL driver api library.
{$MINENUMSIZE 4}

type
	TCudaDriverKernelCachePreference =
	(
		CudaDriverKernelCachePreferenceNone = $00,
		CudaDriverKernelCachePreferenceLargerSharedMemorySmallerL1Cache = $01,
		CudaDriverKernelCachePreferenceLargerL1CacheSmallerSharedMemory = $02
	);

	TCudaDriverKernelPTXversion = packed record
	private
		mValue : integer;

		function GetMajor : integer;
		function GetMinor : integer;
	public
		property Value : integer read mValue;
		property Major : integer read GetMajor;
		property Minor : integer read GetMinor;
	end;

	TCudaDriverKernelBinaryVersion = packed record
	private
		mValue : integer;	// after the ptx/kernel is loaded, it will get compiled, then this value will be set to whatever gpu binary/compute capability it compiled too.

		function GetMajor : integer;
		function GetMinor : integer;
	public
		property Value : integer read mValue;
		property Major : integer read GetMajor;
		property Minor : integer read GetMinor;
	end;

	PCudaDriverKernelAttributes = ^TCudaDriverKernelAttributes;
	TCudaDriverKernelAttributes = packed record
	private
		mMaxThreadsPerBlock : integer;
		mSharedMemoryPerBlock : integer;
		mConstantMemoryPerBlock : integer;
		mLocalMemoryPerThread : integer;
		mRegistersPerThread : integer;
		mPTXversion : TCudaDriverKernelPTXversion;
		mBinaryVersion : TCudaDriverKernelBinaryVersion;
	public
		procedure Reset;

		property MaxThreadsPerBlock : integer read mMaxThreadsPerBlock;
		property SharedMemoryPerBlock : integer read mSharedMemoryPerBlock;
		property ConstantMemoryPerBlock : integer read mConstantMemoryPerBlock;
		property LocalMemoryPerThread : integer read mLocalMemoryPerThread;
		property RegistersPerThread : integer read mRegistersPerThread;
		property PTXversion : TCudaDriverKernelPTXversion read mPTXversion;
		property BinaryVersion : TCudaDriverKernelBinaryVersion read mBinaryVersion;
	end;

	TCudaDriverKernel = class(TCudaDriverBase)
	private

	protected
		mHandle : CUFunction;
		mName : AnsiString;
		mAttributes : TCudaDriverKernelAttributes;
		mCachePreference : TCudaDriverKernelCachePreference;
		mLoaded : boolean;

		mParameters : TKernelLaunchParameters;

		mParameterCount : integer;
		mParameter : array of CUKernelParam;

		mDynamicSharedMemoryPerBlock : integer;

		mStream : TCudaDriverStream; // referenace

		function GetAttributesPointer : PCudaDriverKernelAttributes;

		function GetAttribute( var ParaValue : integer; ParaAttribute : CUfunction_attribute ) : boolean;

		procedure SetParameterCount( ParaCount : integer );

		function GetParameter( ParaIndex : integer ) : CUKernelParam;
		procedure SetParameter( ParaIndex : integer; ParaValue : CUKernelParam );
	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function GetAttributes : boolean;

		// Any context-wide preference set via SetCachePreference() will be overridden by this per-kernel
		// setting unless the per-kernel setting is CudaDriverKernelCachePreferenceNone. In
		// that case, the current context-wide setting will be used.
		function SetCachePreference( ParaCachePreference : TCudaDriverKernelCachePreference ) : boolean;

(*
		function Launch
		(
			ParaGridWidth : integer;
			ParaGridHeight : integer;
			ParaGridDepth : integer;
			ParaBlockWidth : integer;
			ParaBlockHeight : integer;
			ParaBlockDepth : integer;
			ParaDynamicSharedMemoryPerBlock : integer;
			ParaStream : TCudaDriverStream;
			ParaKernelParams : CUKernelParamArrayPointer;
			ParaExtra : CUKernelParamArrayPointer
		) : boolean;
*)

		function SetName( ParaDevice : TObject; ParaModule : TObject; ParaFunctionName : AnsiString ) : boolean;

		function Launch : boolean;

		property Handle : CUFunction read mHandle write mHandle;
		property Name : AnsiString read mName write mName;
		property Attributes : PCudaDriverKernelAttributes read GetAttributesPointer;
		property CachePreference : TCudaDriverKernelCachePreference read mCachePreference;

		property ParameterCount : integer read mParameterCount write SetParameterCount;
		property Parameter[ ParaIndex : integer ] : CUKernelParam read GetParameter write SetParameter;

		property Parameters : TKernelLaunchParameters read mParameters;

		property DynamicSharedMemoryPerBlock : integer read mDynamicSharedMemoryPerBlock write mDynamicSharedMemoryPerBlock;
		property Stream : TCudaDriverStream read mStream write mStream;

		property Loaded : boolean read mLoaded;
	end;

implementation

uses
	unit_TCudaDriverDevice_version_023,
	unit_TCudaDriverModule_version_023,
	SysUtils;

{ --- TCudaDriverKernelPTXversion --- }

function TCudaDriverKernelPTXversion.GetMajor : integer;
begin
	result := mValue div 10;
end;

function TCudaDriverKernelPTXversion.GetMinor : integer;
begin
	result := mValue mod 10;
end;

{ --- TCudaDriverKernelBinaryVersion --- }

function TCudaDriverKernelBinaryVersion.GetMajor : integer;
begin
	result := mValue div 10;
end;

function TCudaDriverKernelBinaryVersion.GetMinor : integer;
begin
	result := mValue mod 10;
end;

{ --- TCudaDriverKernelAttributes --- }

procedure TCudaDriverKernelAttributes.Reset;
begin
	mMaxThreadsPerBlock := 0;
	mSharedMemoryPerBlock := 0;
	mConstantMemoryPerBlock := 0;
	mLocalMemoryPerThread := 0;
	mRegistersPerThread := 0;
	mPTXversion.mValue := 0;
	mBinaryVersion.mValue := 0;
end;

{ --- TCudaDriverKernel --- }


constructor TCudaDriverKernel.Create;
begin
	inherited Create;

	mParameters := TKernelLaunchParameters.Create;

	Reset;
end;

destructor TCudaDriverKernel.Destroy;
begin
	mParameters.Free;

	inherited Destroy;
end;

function TCudaDriverKernel.GetAttributesPointer : PCudaDriverKernelAttributes;
begin
	result := @mAttributes;
end;

procedure TCudaDriverKernel.Reset;
begin
	inherited Reset;

	mHandle := nil;
	mName := '';
	mAttributes.Reset;
	mCachePreference := CudaDriverKernelCachePreferenceNone;
	mLoaded := False;
end;

function TCudaDriverKernel.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuFuncGetAttribute );
	result := result and AddCudaAPIDependency( api_cuFuncSetCacheConfig );
	result := result and AddCudaAPIDependency( api_cuModuleGetFunction );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

function TCudaDriverKernel.GetAttribute( var ParaValue : integer; ParaAttribute : CUfunction_attribute ) : boolean;
begin
	result := false;

	mCudaErrorCode := cuFuncGetAttribute( ParaValue, ParaAttribute, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

function TCudaDriverKernel.GetAttributes : boolean;
begin
	result := false;

	if Assigned(cuFuncGetAttribute) then
	begin
		with mAttributes do
		begin
			{$BOOLEVAL ON}
			result := true;

			result := result and GetAttribute( mMaxThreadsPerBlock, CU_FUNC_ATTRIBUTE_MAX_THREADS_PER_BLOCK );
			result := result and GetAttribute( mSharedMemoryPerBlock, CU_FUNC_ATTRIBUTE_SHARED_SIZE_BYTES );
			result := result and GetAttribute( mConstantMemoryPerBlock, CU_FUNC_ATTRIBUTE_CONST_SIZE_BYTES );
			result := result and GetAttribute( mLocalMemoryPerThread, CU_FUNC_ATTRIBUTE_LOCAL_SIZE_BYTES );
			result := result and GetAttribute( mRegistersPerThread, CU_FUNC_ATTRIBUTE_NUM_REGS );
			result := result and GetAttribute( mPTXversion.mValue, CU_FUNC_ATTRIBUTE_PTX_VERSION );
			result := result and GetAttribute( mBinaryVersion.mValue, CU_FUNC_ATTRIBUTE_BINARY_VERSION );
		end;
	end;
end;


function TCudaDriverKernel.SetCachePreference( ParaCachePreference : TCudaDriverKernelCachePreference ) : boolean;
begin
	result := false;

	mCudaErrorCode := cuFuncSetCacheConfig( mHandle, CUfunc_cache(ParaCachePreference) );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		mCachePreference := ParaCachePreference;
		result := true;
	end;
end;


procedure TCudaDriverKernel.SetParameterCount( ParaCount : integer );
var
	vIndex : integer;
begin
	if ParaCount <> mParameterCount then
	begin
		if ParaCount > mParameterCount then
		begin
			SetLength( mParameter, ParaCount );

			for vIndex := mParameterCount to ParaCount-1 do
			begin
				mParameter[vIndex] := nil;
			end;
			mParameterCount := ParaCount;
		end else
		begin
			for vIndex := mParameterCount-1 downto ParaCount do
			begin
				mParameter[vIndex] := nil;
			end;

			SetLength( mParameter, ParaCount );
			mParameterCount := ParaCount;
		end;
	end;

end;

function TCudaDriverKernel.GetParameter( ParaIndex : integer ) : CUKernelParam;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverKernel.GetParameter: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex < mParameterCount, 'TCudaDriverKernel.GetParameter: ParaIndex(' + IntToStr(ParaIndex) + ') < mParameterCount(' + IntToStr(mParameterCount) + ')' );
	result := mParameter[ ParaIndex ];
end;

procedure TCudaDriverKernel.SetParameter( ParaIndex : integer; ParaValue : CUKernelParam );
begin
	Assert( ParaIndex >= 0, 'TCudaDriverKernel.SetParameter: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex < mParameterCount, 'TCudaDriverKernel.SetParameter: ParaIndex(' + IntToStr(ParaIndex) + ') < mParameterCount(' + IntToStr(mParameterCount) + ')' );
	mParameter[ ParaIndex ] := ParaValue;
end;


(*
function TCudaDriverKernel.Launch
(
	ParaGridWidth : integer;
	ParaGridHeight : integer;
	ParaGridDepth : integer;
	ParaBlockWidth : integer;
	ParaBlockHeight : integer;
	ParaBlockDepth : integer;
	ParaDynamicSharedMemoryPerBlock : integer;
	ParaStream : TCudaDriverStream;
	ParaKernelParams : CUKernelParamArrayPointer;
	ParaExtra : CUKernelParamArrayPointer
) : boolean;
var
	vStream : CUstream;
	vCudaError : CUresult;
begin
	result := false;

	vStream := nil;
	if (ParaStream <> nil) then
	begin
		vStream := ParaStream.Handle;
	end;

	vCudaError := cuLaunchKernel
	(
		mHandle,
		ParaGridWidth,
		ParaGridHeight,
		ParaGridDepth,
		ParaBlockWidth,
		ParaBlockHeight,
		ParaBlockDepth,
		ParaDynamicSharedMemoryPerBlock,
		vStream,
		ParaKernelParams,
		ParaExtra
	);

{
		if cuLaunchKernel
		(
			mHandle,
			ParaGridWidth,
			ParaGridHeight,
			ParaGridDepth,
			ParaBlockWidth,
			ParaBlockHeight,
			ParaBlockDepth,
			ParaDynamicSharedMemoryPerBlock,
			vStream,
			ParaKernelParams,
			ParaExtra
		) = CUDA_SUCCESS then
}

	if vCudaError = CUDA_SUCCESS then
	begin
		result := true;
	end else
	begin
		writeln('vCudaError: ', Ord(vCudaError) );
	end;
end;

*)

function TCudaDriverKernel.SetName( ParaDevice : TObject; ParaModule : TObject; ParaFunctionName : AnsiString ) : boolean;
var
	vDevice : TCudaDriverDevice;
	vModule : TCudaDriverModule;
	vFunctionHandle : CUFunction;
begin
	result := false;

	vDevice := TCudaDriverDevice(ParaDevice);
	vModule := TCudaDriverModule(ParaModule);

	if (vDevice <> nil) and (vModule <> nil) then
	begin
		if vModule.Loaded then
		begin
			mCudaErrorCode := cuModuleGetFunction( vFunctionHandle, vModule.Handle, @ParaFunctionName[1] );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				mHandle := vFunctionHandle;
				mName := ParaFunctionName;

				if GetAttributes then
				begin
					// automatically setup kernel max threads per block constraints
					Parameters.MaxThreadsPerBlock := mAttributes.MaxThreadsPerBlock;

					// automatically setup device compute capabilities
					mParameters.ComputeCapabilityMajor := vDevice.ComputeCapability.Major;
					mParameters.ComputeCapabilityMinor := vDevice.ComputeCapability.Minor;

					// automatically setup device constraints
					mParameters.MaxBlockWidth := vDevice.Attributes.MaxBlockDimensionX;
					mParameters.MaxBlockHeight := vDevice.Attributes.MaxBlockDimensionY;
					mParameters.MaxBlockDepth := vDevice.Attributes.MaxBlockDimensionX;

					mParameters.MaxGridWidth := vDevice.Attributes.MaxGridDimensionX;
					mParameters.MaxGridHeight := vDevice.Attributes.MaxGridDimensionY;
					mParameters.MaxGridDepth := vDevice.Attributes.MaxGridDimensionZ;

					mLoaded := True;

					result := true;
				end;
			end;
		end;
	end;
end;

function TCudaDriverKernel.Launch : boolean;
var
	vStream : CUstream;
begin
	result := false;

	vStream := nil;
	if (mStream <> nil) then
	begin
		vStream := mStream.Handle;
	end;

	mCudaErrorCode := cuLaunchKernel
	(
		mHandle,
		mParameters.GridWidth,
		mParameters.GridHeight,
		mParameters.GridDepth,
		mParameters.BlockWidth,
		mParameters.BlockHeight,
		mParameters.BlockDepth,
		mDynamicSharedMemoryPerBlock,
		vStream,
		CUKernelParamArrayPointer(mParameter),
		nil
	);

{
		if cuLaunchKernel
		(
			mHandle,
			ParaGridWidth,
			ParaGridHeight,
			ParaGridDepth,
			ParaBlockWidth,
			ParaBlockHeight,
			ParaBlockDepth,
			ParaDynamicSharedMemoryPerBlock,
			vStream,
			ParaKernelParams,
			ParaExtra
		) = CUDA_SUCCESS then
}

	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;


end.
