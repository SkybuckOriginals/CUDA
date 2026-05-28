unit unit_TCudaDriverDevice_version_023;

{

TCudaDriverDevice

version 0.01 created on 14 june 2011 by Skybuck Flying


// driver and context cannot be circular therefore I sort of must come to the conclusion
that these are part of each other and must somehow be integrated...
// however to offer some seperate of these concepts it would still be good to
// stuff stuff into it's own classes and just share some methods/code though
// to make it work ! ;) :)

// so from now  on I shall speak of "device contexes" ;) :)

No this would mean loss of funtionality it is possible to have multiple contexes
and switch between them... I could create an array of contexes though ;)

but even then Context[0].Open would need something unless that's done by device
itself; )

mDevice.ContextCount := 3; // open them ;)
mDevice[0].Context[0].Enter

mDevice[0].Context[0].Leave;

nice ! ;) =D So let's try this design ! ;) =D

}

{

version 0.22 created on 7 february 2015 by Skybuck Flying

+ Clock Frequency calculations for properties correctly calculated by splitting
  up calculation. Apperently Delphi does int64 := integer * 1000 wrongly if integer is 4 billion.
  (It would turn negative).
}


interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverContext_version_023,
	unit_TCudaDriverModule_version_023,
	unit_TCudaDriverMemory_version_023;

type
	TCudaDriverDeviceComputeCapability = packed record
	private
		mMajor : integer;
		mMinor : integer;
	public
		property Major : integer read mMajor;
		property Minor : integer read mMinor;
	end;

	PCudaDriverDeviceProperties = ^TCudaDriverDeviceProperties;
	TCudaDriverDeviceProperties = packed record
	private
		mDevProp : CUdevprop;

		function GetMaxBlockDimension( ParaIndex : integer ) : integer; inline;
		function GetMaxGridDimension( ParaIndex : integer ) : integer; inline;
		function GetClockFrequency : int64; inline;
	public

		procedure Reset;

		property MaxThreadsPerBlock : integer read mDevProp.maxThreadsPerBlock;
		property MaxBlockDimension[ ParaIndex : integer ] : integer read GetMaxBlockDimension;
		property MaxGridDimension[ ParaIndex : integer ] : integer read GetMaxGridDimension;
		property MaxSharedMemoryPerBlock : integer read mDevProp.sharedMemPerBlock;
		property MaxConstantMemory : integer read mDevProp.totalConstantMemory;
		property WarpSize : integer read mDevProp.SIMDWidth;
		property MaxMemoryPitch : integer read mDevProp.memPitch;
		property MaxRegistersPerBlock : integer read mDevProp.regsPerBlock;
		property ClockFrequency : int64 read GetClockFrequency;
		property TextureAlignment : integer read mDevProp.textureAlign;
	end;

	PCudaDriverDeviceAttributes = ^TCudaDriverDeviceAttributes;
	TCudaDriverDeviceAttributes = packed record
	private
		mMaxThreadsPerBlock : integer;
		mMaxBlockDimensionX : integer;
		mMaxBlockDimensionY : integer;
		mMaxBlockDimensionZ : integer;
		mMaxGridDimensionX : integer;
		mMaxGridDimensionY : integer;
		mMaxGridDimensionZ : integer;
		mMaxSharedMemoryForBlocksPerMultiProcessor : integer;
		mMaxConstantMemory : integer;
		mMaxWarpSize : integer;
		mMaxMemoryPitch : integer;
		mMaxRegistersForBlocksPerMultiProcessor : integer;
		mClockFrequencyInKhz : integer;
		mTextureAlignment : integer;
		mMemoryCopyAndKernelExecutionOverlap : integer; // deprecated, use mAsynchronousEngineCount
		mMultiProcessorCount : integer;
		mRunTimeLimitForKernels : integer;
		mIntegratedWithHostMemory : integer;
		mCanMapHostMemoryIntoCudaAddressSpace : integer;
		mComputeMode : integer;
		mMaxTexture1DWidth : integer;
		mMaxTexture2DWidth : integer;
		mMaxTexture2DHeight : integer;
		mMaxTexture3DWidth : integer;
		mMaxTexture3DHeight : integer;
		mMaxTexture3DDepth : integer;
		mMaxTexture2DLayeredWidth : integer;
		mMaxTexture2DLayeredHeight : integer;
		mMaxTexture2DLayeredLayers : integer;
		mMaxTexture2DArrayWidth : integer; // deprecated, use mMaxTexture2DLayeredWidth
		mMaxTexture2DArrayHeight : integer; // deprecated, use mMaxTexture2DLayeredHeight
		mMaxTexture2DArraySlices : integer; // deprecated, use mMaxTexture2DLayeredLayers
		mSurfaceAlignment : integer;
		mConcurrentKernels : integer;
		mErrorCorrectingCodesEnabled : integer;
		mPCIBusID : integer;
		mPCIDeviceID : integer;
		mUsingTCCDriver : integer;
		mMemoryClockFrequencyInKhz : integer;
		mGlobalMemoryBusWidthInBits : integer;
		mLevel2CacheSize : integer;
		mMaxResidentThreadsPerMultiProcessor : integer;
		mAsynchronousEngineCount : integer;
		mUnifiedAddressing : integer;
		mMaxTexture1DLayeredWidth : integer;
		mMaxTexture1DLayeredLayers : integer;
		mPCIDomainID : integer;

		function GetClockFrequency : int64; inline;
		function GetUsingTCCDriver : boolean; inline;
		function GetMemoryClockFrequency : int64; inline;
		function GetMemoryCopyAndKernelExecutionOverlap : boolean; inline;
		function GetRunTimeLimitForKernels : boolean; inline;
		function GetIntegratedWithHostMemory : boolean; inline;
		function GetCanMapHostMemoryIntoCudaAddressSpace : boolean; inline;
		function GetConcurrentKernels : boolean; inline;
		function GetErrorCorrectingCodesEnabled : boolean; inline;
		function GetUnifiedAddressing : boolean; inline;
	public
		procedure Reset;

		property MaxThreadsPerBlock : integer read mMaxThreadsPerBlock;
		property MaxBlockDimensionX : integer read mMaxBlockDimensionX;
		property MaxBlockDimensionY : integer read mMaxBlockDimensionY;
		property MaxBlockDimensionZ : integer read mMaxBlockDimensionZ;
		property MaxGridDimensionX : integer read mMaxGridDimensionX;
		property MaxGridDimensionY : integer read mMaxGridDimensionY;
		property MaxGridDimensionZ : integer read mMaxGridDimensionZ;
		property MaxSharedMemoryForBlocksPerMultiProcessor : integer read mMaxSharedMemoryForBlocksPerMultiProcessor;
		property MaxConstantMemory : integer read mMaxConstantMemory;
		property MaxWarpSize : integer read mMaxWarpSize;
		property MaxMemoryPitch : integer read mMaxMemoryPitch;
		property MaxRegistersForBlocksPerMultiProcessor : integer read mMaxRegistersForBlocksPerMultiProcessor;
		property ClockFrequency : int64 read GetClockFrequency;
		property TextureAlignment : integer read mTextureAlignment;
		property MemoryCopyAndKernelExecutionOverlap : boolean read GetMemoryCopyAndKernelExecutionOverlap; // deprecated, use AsynchronousEngineCount
		property MultiProcessorCount : integer read mMultiProcessorCount;
		property RunTimeLimitForKernels : boolean read GetRunTimeLimitForKernels;
		property IntegratedWithHostMemory : boolean read GetIntegratedWithHostMemory;
		property CanMapHostMemoryIntoCudaAddressSpace : boolean read GetCanMapHostMemoryIntoCudaAddressSpace;
		property ComputeMode : integer read mComputeMode;
		property MaxTexture1DWidth : integer read mMaxTexture1DWidth;
		property MaxTexture2DWidth : integer read mMaxTexture2DWidth;
		property MaxTexture2DHeight : integer read mMaxTexture2DHeight;
		property MaxTexture3DWidth : integer read mMaxTexture3DWidth;
		property MaxTexture3DHeight : integer read mMaxTexture3DHeight;
		property MaxTexture3DDepth : integer read mMaxTexture3DDepth;
		property MaxTexture2DLayeredWidth : integer read mMaxTexture2DLayeredWidth;
		property MaxTexture2DLayeredHeight : integer read mMaxTexture2DLayeredHeight;
		property MaxTexture2DLayeredLayers : integer read mMaxTexture2DLayeredLayers;
		property MaxTexture2DArrayWidth : integer read mMaxTexture2DArrayWidth; // deprecated, use mMaxTexture2DLayeredWidth
		property MaxTexture2DArrayHeight : integer read mMaxTexture2DArrayHeight; // deprecated, use mMaxTexture2DLayeredHeight
		property MaxTexture2DArraySlices : integer read mMaxTexture2DArraySlices; // deprecated, use mMaxTexture2DArraySlices
		property SurfaceAlignment : integer read mSurfaceAlignment;
		property ConcurrentKernels : boolean read GetConcurrentKernels;
		property ErrorCorrectingCodesEnabled : boolean read GetErrorCorrectingCodesEnabled;
		property PCIBusID : integer read mPCIBusID;
		property PCIDeviceID : integer read mPCIDeviceID;
		property UsingTCCDriver : boolean read GetUsingTCCDriver;
		property MemoryClockFrequency : int64 read GetMemoryClockFrequency;
		property GlobalMemoryBusWidthInBits : integer read mGlobalMemoryBusWidthInBits;
		property Level2CacheSize : integer read mLevel2CacheSize;
		property MaxResidentThreadsPerMultiProcessor : integer read mMaxResidentThreadsPerMultiProcessor;
		property AsynchronousEngineCount : integer read mAsynchronousEngineCount;
		property UnifiedAddressing : boolean read GetUnifiedAddressing;
		property MaxTexture1DLayeredWidth : integer read mMaxTexture1DLayeredWidth;
		property MaxTexture1DLayeredLayers : integer read mMaxTexture1DLayeredLayers;
		property PCIDomainID : integer read mPCIDomainID;

	end;

	TCudaDriverDevice = class(TCudaDriverBase)
	private

	protected
		mNumber : longword;
		mHandle : CUdevice;
		mName : AnsiString;
		mComputeCapability : TCudaDriverDeviceComputeCapability;
		mMemorySize : NativeUInt;
		mProperties : TCudaDriverDeviceProperties;
		mAttributes : TCudaDriverDeviceAttributes;

		mContextCount : integer;
		mContext : array of TCudaDriverContext;

		mModuleCount : integer;
		mModule : array of TCudaDriverModule;

		mCudaMemoryCount : integer;
		mCudaMemory : array of TCudaDriverMemory; // uses a simplified/simpkications of cuda memory functionality to make it more easy to use and less cuda-api-knowledgede-dependent which is kinda boring if it had to be dependent ;) :) this goes a little bit agains the design but so what other things have been made nore easy and powerfull and automated too ! ;) =D
				// this could actually be a big benefit this could allow all kinds of mappings... users could maybe even derive classes from it and perhaps even use that in future or so or whatever... or lay on top of it ;)
				/// something like Memory[0].Value[5] could be used to index the individual memroy cells ;) :) instead of the more whacky looking memory[0][4] or Pointer(memort) stuff... I think .Value[5] is a much cleaner and easier to understand design ! ;) =D

		function GetPropertiesPointer : PCudaDriverDeviceProperties;
		function GetAttributesPointer : PCudaDriverDeviceAttributes;

		function GetAttribute( var ParaValue : integer; ParaAttribute : CUdevice_attribute ) : boolean;

		procedure SetContextCount( ParaValue : integer );

		function GetContext( ParaIndex : integer ) : TCudaDriverContext;

		procedure SetModuleCount( ParaValue : integer );

		function GetModule( ParaIndex : integer ) : TCudaDriverModule;

		procedure SetCudaMemoryCount( ParaValue : integer );

		function GetCudaMemory( ParaIndex : integer ) : TCudaDriverMemory;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function GetHandle( ParaDeviceNumber : longword ) : boolean;
		function GetName : boolean;
		function GetComputeCapability : boolean;
		function GetMemorySize : boolean;
		function GetProperties : boolean;
		function GetAttributes : boolean;

		property Number : longword read mNumber;
		property Handle : CUDevice read mHandle;
		property Name : AnsiString read mName;
		property ComputeCapability : TCudaDriverDeviceComputeCapability read mComputeCapability;
		property MemorySize : NativeUInt read mMemorySize;
		property Properties : PCudaDriverDeviceProperties read GetPropertiesPointer;
		property Attributes : PCudaDriverDeviceAttributes read GetAttributesPointer;

		property ContextCount : integer read mContextCount write SetContextCount;
		property Context[ ParaIndex : integer ] : TCudaDriverContext read GetContext;

		property ModuleCount : integer read mModuleCount write SetModuleCount;
		property Module[ ParaIndex : integer ] : TCudaDriverModule read GetModule;

		property CudaMemoryCount : integer read mCudaMemoryCount write SetCudaMemoryCount;
		property CudaMemory[ ParaIndex : integer ] : TCudaDriverMemory read GetCudaMemory;

	end;

implementation

uses
	SysUtils;

const
	ConstMaximumNameLength = 1024;

{ --- TCudaDriverDeviceProperties --- }

procedure TCudaDriverDeviceProperties.Reset;
begin
	with mDevProp do
	begin
		maxThreadsPerBlock := 0;
		maxThreadsDim[0] := 0;
		maxThreadsDim[1] := 0;
		maxThreadsDim[2] := 0;

		maxGridSize[0] := 0;
		maxGridSize[1] := 0;
		maxGridSize[2] := 0;

		sharedMemPerBlock := 0;
		totalConstantMemory := 0;
		SIMDWidth := 0;
		memPitch := 0;
		regsPerBlock := 0;
		clockRate := 0;
		textureAlign := 0;
	end;
end;

function TCudaDriverDeviceProperties.GetMaxBlockDimension( ParaIndex : integer ) : integer;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDeviceProperties.GetMaxBlockDimension: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex <= 2, 'TCudaDriverDeviceProperties.GetMaxBlockDimension: ParaIndex(' + IntToStr(ParaIndex) + ') <= 2' );
	result := mDevProp.maxThreadsDim[ ParaIndex ];
end;

function TCudaDriverDeviceProperties.GetMaxGridDimension( ParaIndex : integer ) : integer;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDeviceProperties.GetMaxGridDimension: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex <= 2, 'TCudaDriverDeviceProperties.GetMaxGridDimension: ParaIndex(' + IntToStr(ParaIndex) + ') <= 2' );
	result := mDevProp.maxGridSize[ ParaIndex ];
end;

function TCudaDriverDeviceProperties.GetClockFrequency : int64;
begin
	result := mDevProp.clockRate;
	result := result * 1000;
end;

{ --- TCudaDriverDeviceAttributes --- }

function TCudaDriverDeviceAttributes.GetClockFrequency : int64;
begin
	result := mClockFrequencyInKhz;
	result := result * 1000;
end;

function TCudaDriverDeviceAttributes.GetUsingTCCDriver : boolean;
begin
	result := false;

	if mUsingTCCDriver = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetMemoryClockFrequency : int64;
begin
	result := mMemoryClockFrequencyInKhz;
	result := result * 1000;
end;

function TCudaDriverDeviceAttributes.GetMemoryCopyAndKernelExecutionOverlap : boolean;
begin
	result := false;

	if mMemoryCopyAndKernelExecutionOverlap = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetRunTimeLimitForKernels : boolean;
begin
	result := false;

	if mRunTimeLimitForKernels = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetIntegratedWithHostMemory : boolean;
begin
	result := false;

	if mIntegratedWithHostMemory = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetCanMapHostMemoryIntoCudaAddressSpace : boolean;
begin
	result := false;

	if mCanMapHostMemoryIntoCudaAddressSpace = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetConcurrentKernels : boolean;
begin
	result := false;

	if mConcurrentKernels = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetErrorCorrectingCodesEnabled : boolean;
begin
	result := false;

	if mErrorCorrectingCodesEnabled = 1 then
	begin
		result := true;
	end;
end;

function TCudaDriverDeviceAttributes.GetUnifiedAddressing : boolean;
begin
	result := false;

	if mUnifiedAddressing = 1 then
	begin
		result := true;
	end;
end;

procedure TCudaDriverDeviceAttributes.Reset;
begin
	mMaxThreadsPerBlock := 0;
	mMaxBlockDimensionX := 0;
	mMaxBlockDimensionY := 0;
	mMaxBlockDimensionZ := 0;
	mMaxGridDimensionX := 0;
	mMaxGridDimensionY := 0;
	mMaxGridDimensionZ := 0;
	mMaxSharedMemoryForBlocksPerMultiProcessor := 0;
	mMaxConstantMemory := 0;
	mMaxWarpSize := 0;
	mMaxMemoryPitch := 0;
	mMaxRegistersForBlocksPerMultiProcessor := 0;
	mClockFrequencyInKhz := 0;
	mTextureAlignment := 0;
	mMemoryCopyAndKernelExecutionOverlap := 0;
	mMultiProcessorCount := 0;
	mRunTimeLimitForKernels := 0;
	mIntegratedWithHostMemory := 0;
	mCanMapHostMemoryIntoCudaAddressSpace := 0;
	mComputeMode := 0;
	mMaxTexture1DWidth := 0;
	mMaxTexture2DWidth := 0;
	mMaxTexture2DHeight := 0;
	mMaxTexture3DWidth := 0;
	mMaxTexture3DHeight := 0;
	mMaxTexture3DDepth := 0;
	mMaxTexture2DLayeredWidth := 0;
	mMaxTexture2DLayeredHeight := 0;
	mMaxTexture2DLayeredLayers := 0;
	mMaxTexture2DArrayWidth := 0;
	mMaxTexture2DArrayHeight := 0;
	mMaxTexture2DArraySlices := 0;
	mSurfaceAlignment := 0;
	mConcurrentKernels := 0;
	mErrorCorrectingCodesEnabled := 0;
	mPCIBusID := 0;
	mPCIDeviceID := 0;
	mUsingTCCDriver := 0;
	mMemoryClockFrequencyInKhz := 0;
	mGlobalMemoryBusWidthInBits := 0;
	mLevel2CacheSize := 0;
	mMaxResidentThreadsPerMultiProcessor := 0;
	mAsynchronousEngineCount := 0;
	mUnifiedAddressing := 0;
	mMaxTexture1DLayeredWidth := 0;
	mMaxTexture1DLayeredLayers := 0;
	mPCIDomainID := 0;
end;

{ --- TCudaDriverDevice --- }


constructor TCudaDriverDevice.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverDevice.Destroy;
begin
	mName := '';

	ContextCount := 0;

	inherited Destroy;
end;

function TCudaDriverDevice.GetPropertiesPointer : PCudaDriverDeviceProperties;
begin
	result := @mProperties;
end;

function TCudaDriverDevice.GetAttributesPointer : PCudaDriverDeviceAttributes;
begin
	result := @mAttributes;
end;

procedure TCudaDriverDevice.Reset;
begin
	inherited Reset;

	mNumber := 0;
	mHandle := 0;
	mName := '';
	mComputeCapability.mMajor := 0;
	mComputeCapability.mMinor := 0;
	mMemorySize := 0;
	mProperties.Reset;
	mAttributes.Reset;
	mContext := nil;
end;

function TCudaDriverDevice.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuDeviceGet );
	result := result and AddCudaAPIDependency( api_cuDeviceGetName );
	result := result and AddCudaAPIDependency( api_cuDeviceComputeCapability );
	result := result and AddCudaAPIDependency( api_cuDeviceTotalMem );
	result := result and AddCudaAPIDependency( api_cuDeviceGetProperties );
	result := result and AddCudaAPIDependency( api_cuDeviceGetAttribute );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

// problem found in version 0.21... procedure parameter is never used.
// delphi does not report this... sloppy... going to report this on newsgroup.
// old code:
{
function TCudaDriverDevice.GetHandle( ParaDeviceNumber : longword ) : boolean;
begin
	result := false;

	mCudaErrorCode := cuDeviceGet( mHandle, mNumber );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end
end;
}

// new code
function TCudaDriverDevice.GetHandle( ParaDeviceNumber : longword ) : boolean;
begin
	result := false;

	mNumber := ParaDeviceNumber;
	mCudaErrorCode := cuDeviceGet( mHandle, mNumber );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end
end;

function TCudaDriverDevice.GetName;
var
	vCharacterIndex : integer;
begin
	result := false;

	SetLength( mName, ConstMaximumNameLength );

	mCudaErrorCode := cuDeviceGetName( @mName[1], ConstMaximumNameLength, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		for vCharacterIndex := 1 to ConstMaximumNameLength do
		begin
			if mName[vCharacterIndex] = AnsiChar(0) then
			begin
				SetLength( mName, vCharacterIndex );
				break;
			end;
		end;
		result := true;
	end;
end;

function TCudaDriverDevice.GetComputeCapability : boolean;
begin
	result := false;

	mCudaErrorCode := cuDeviceComputeCapability( mComputeCapability.mMajor, mComputeCapability.mMinor, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

function TCudaDriverDevice.GetMemorySize : boolean;
begin
	result := false;

	mCudaErrorCode := cuDeviceTotalMem( mMemorySize, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

function TCudaDriverDevice.GetProperties : boolean;
begin
	result := false;

	mCudaErrorCode := cuDeviceGetProperties( mProperties.mDevProp, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

function TCudaDriverDevice.GetAttribute( var ParaValue : integer; ParaAttribute : CUdevice_attribute ) : boolean;
begin
	result := false;

	mCudaErrorCode := cuDeviceGetAttribute( ParaValue, ParaAttribute, mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

function TCudaDriverDevice.GetAttributes : boolean;
begin
//	result := false;

	with mAttributes do
	begin
		{$BOOLEVAL ON}
		result := true;

		result := result and GetAttribute( mMaxThreadsPerBlock, CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_BLOCK );
		result := result and GetAttribute( mMaxBlockDimensionX, CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_X );
		result := result and GetAttribute( mMaxBlockDimensionY, CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Y );
		result := result and GetAttribute( mMaxBlockDimensionZ, CU_DEVICE_ATTRIBUTE_MAX_BLOCK_DIM_Z );
		result := result and GetAttribute( mMaxGridDimensionX, CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_X );
		result := result and GetAttribute( mMaxGridDimensionY, CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Y );
		result := result and GetAttribute( mMaxGridDimensionZ, CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_Z );
		result := result and GetAttribute( mMaxSharedMemoryForBlocksPerMultiProcessor, CU_DEVICE_ATTRIBUTE_MAX_SHARED_MEMORY_PER_BLOCK );
		result := result and GetAttribute( mMaxConstantMemory, CU_DEVICE_ATTRIBUTE_TOTAL_CONSTANT_MEMORY );
		result := result and GetAttribute( mMaxWarpSize, CU_DEVICE_ATTRIBUTE_WARP_SIZE );
		result := result and GetAttribute( mMaxMemoryPitch, CU_DEVICE_ATTRIBUTE_MAX_PITCH );
		result := result and GetAttribute( mMaxRegistersForBlocksPerMultiProcessor, CU_DEVICE_ATTRIBUTE_MAX_REGISTERS_PER_BLOCK );
		result := result and GetAttribute( mClockFrequencyInKhz, CU_DEVICE_ATTRIBUTE_CLOCK_RATE );
		result := result and GetAttribute( mTextureAlignment, CU_DEVICE_ATTRIBUTE_TEXTURE_ALIGNMENT );
		result := result and GetAttribute( mMemoryCopyAndKernelExecutionOverlap, CU_DEVICE_ATTRIBUTE_GPU_OVERLAP );
		result := result and GetAttribute( mMultiProcessorCount,CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT );
		result := result and GetAttribute( mRunTimeLimitForKernels, CU_DEVICE_ATTRIBUTE_KERNEL_EXEC_TIMEOUT );
		result := result and GetAttribute( mIntegratedWithHostMemory, CU_DEVICE_ATTRIBUTE_INTEGRATED );
		result := result and GetAttribute( mCanMapHostMemoryIntoCudaAddressSpace, CU_DEVICE_ATTRIBUTE_CAN_MAP_HOST_MEMORY );
		result := result and GetAttribute( mComputeMode, CU_DEVICE_ATTRIBUTE_COMPUTE_MODE );
		result := result and GetAttribute( mMaxTexture1DWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_WIDTH );
		result := result and GetAttribute( mMaxTexture2DWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_WIDTH );
		result := result and GetAttribute( mMaxTexture2DHeight, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_HEIGHT );
		result := result and GetAttribute( mMaxTexture3DWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_WIDTH );
		result := result and GetAttribute( mMaxTexture3DHeight, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_HEIGHT );
		result := result and GetAttribute( mMaxTexture3DDepth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE3D_DEPTH );
		result := result and GetAttribute( mMaxTexture2DLayeredWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_WIDTH );
		result := result and GetAttribute( mMaxTexture2DLayeredHeight, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_HEIGHT );
		result := result and GetAttribute( mMaxTexture2DLayeredLayers, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_LAYERED_LAYERS );
		result := result and GetAttribute( mMaxTexture2DArrayWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_WIDTH );
		result := result and GetAttribute( mMaxTexture2DArrayHeight, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_HEIGHT );
		result := result and GetAttribute( mMaxTexture2DArraySlices, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE2D_ARRAY_NUMSLICES );
		result := result and GetAttribute( mSurfaceAlignment, CU_DEVICE_ATTRIBUTE_SURFACE_ALIGNMENT );
		result := result and GetAttribute( mConcurrentKernels, CU_DEVICE_ATTRIBUTE_CONCURRENT_KERNELS );
		result := result and GetAttribute( mErrorCorrectingCodesEnabled, CU_DEVICE_ATTRIBUTE_ECC_ENABLED );
		result := result and GetAttribute( mPCIBusID, CU_DEVICE_ATTRIBUTE_PCI_BUS_ID );
		result := result and GetAttribute( mPCIDeviceID, CU_DEVICE_ATTRIBUTE_PCI_DEVICE_ID );
		result := result and GetAttribute( mUsingTCCDriver, CU_DEVICE_ATTRIBUTE_TCC_DRIVER );
		result := result and GetAttribute( mMemoryClockFrequencyInKhz, CU_DEVICE_ATTRIBUTE_MEMORY_CLOCK_RATE );
		result := result and GetAttribute( mGlobalMemoryBusWidthInBits, CU_DEVICE_ATTRIBUTE_GLOBAL_MEMORY_BUS_WIDTH );
		result := result and GetAttribute( mLevel2CacheSize, CU_DEVICE_ATTRIBUTE_L2_CACHE_SIZE );
		result := result and GetAttribute( mMaxResidentThreadsPerMultiProcessor, CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_MULTIPROCESSOR );
		result := result and GetAttribute( mAsynchronousEngineCount, CU_DEVICE_ATTRIBUTE_ASYNC_ENGINE_COUNT );
		result := result and GetAttribute( mUnifiedAddressing, CU_DEVICE_ATTRIBUTE_UNIFIED_ADDRESSING );
		result := result and GetAttribute( mMaxTexture1DLayeredWidth, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_WIDTH );
		result := result and GetAttribute( mMaxTexture1DLayeredLayers, CU_DEVICE_ATTRIBUTE_MAXIMUM_TEXTURE1D_LAYERED_LAYERS );
		result := result and GetAttribute( mPCIDomainID, CU_DEVICE_ATTRIBUTE_PCI_DOMAIN_ID );
	end;
end;

function TCudaDriverDevice.GetContext( ParaIndex : integer ) : TCudaDriverContext;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDevice.GetContext: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0');
	Assert( ParaIndex < mContextCount, 'TCudaDriverDevice.GetContext: ParaIndex(' + IntToStr(ParaIndex) + ') < mContextCount(' + IntToStr(mContextCount) + ')');
	result := mContext[ParaIndex];
end;

procedure TCudaDriverDevice.SetContextCount( ParaValue : integer );
var
	vIndex : integer;
begin
	if ParaValue <> mContextCount then
	begin
		if ParaValue > mContextCount then
		begin
			SetLength( mContext, ParaValue );
			for vIndex := mContextCount to ParaValue-1 do
			begin
				mContext[vIndex] := TCudaDriverContext.Create;
			end;
			mContextCount := ParaValue;
		end else
		begin
			for vIndex := mContextCount-1 downto ParaValue do
			begin
				mContext[vIndex].Free;
			end;
			SetLength( mContext, ParaValue );
			mContextCount := ParaValue;
		end;
	end;
end;

function TCudaDriverDevice.GetModule( ParaIndex : integer ) : TCudaDriverModule;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDevice.GetModule: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0');
	Assert( ParaIndex < mModuleCount, 'TCudaDriverDevice.GetModule: ParaIndex(' + IntToStr(ParaIndex) + ') < mModuleCount(' + IntToStr(mModuleCount) + ')');
	result := mModule[ParaIndex];
end;

procedure TCudaDriverDevice.SetModuleCount( ParaValue : integer );
var
	vIndex : integer;
begin
	if ParaValue <> mModuleCount then
	begin
		if ParaValue > mModuleCount then
		begin
			SetLength( mModule, ParaValue );
			for vIndex := mModuleCount to ParaValue-1 do
			begin
				mModule[vIndex] := TCudaDriverModule.Create;
			end;
			mModuleCount := ParaValue;
		end else
		begin
			for vIndex := mModuleCount-1 downto ParaValue do
			begin
				mModule[vIndex].Free;
			end;
			SetLength( mModule, ParaValue );
			mModuleCount := ParaValue;
		end;
	end;
end;

function TCudaDriverDevice.GetCudaMemory( ParaIndex : integer ) : TCudaDriverMemory;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDevice.GetCudaMemory: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0');
	Assert( ParaIndex < mCudaMemoryCount, 'TCudaDriverDevice.GetCudaMemory: ParaIndex(' + IntToStr(ParaIndex) + ') < mCudaMemoryCount(' + IntToStr(mCudaMemoryCount) + ')');
	result := mCudaMemory[ParaIndex];
end;

procedure TCudaDriverDevice.SetCudaMemoryCount( ParaValue : integer );
var
	vIndex : integer;
begin
	if ParaValue <> mCudaMemoryCount then
	begin
		if ParaValue > mCudaMemoryCount then
		begin
			SetLength( mCudaMemory, ParaValue );
			for vIndex := mCudaMemoryCount to ParaValue-1 do
			begin
				// could be a user specified inherited type in the future or so ;) :) for nice dimensionality or layout properties/possibilities ! ;) =D
				mCudaMemory[vIndex] := TCudaDriverMemory.Create;
			end;
			mCudaMemoryCount := ParaValue;
		end else
		begin
			for vIndex := mCudaMemoryCount-1 downto ParaValue do
			begin
				mCudaMemory[vIndex].Free;
			end;
			SetLength( mCudaMemory, ParaValue );
			mCudaMemoryCount := ParaValue;
		end;
	end;
end;

end.
