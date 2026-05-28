unit unit_TCudaDriverContext_version_023;

{

Contexts zijn hocus pocus en kennen op stacks geplaats worden
eraf gehaald worden, blijven drijven... enzovoorts...

dus of het verstandig is om dit hierin te stoppen.. nouja
zolang ze blijven bestaan zal het wel mee vallen.... maar...

het kan ook op een thread zitten dus lijkt me niet verstandig om zomaar
een context te poppen in onze eigen context...

maarja als er nog geen context is dan kun je hem zo wel gebruiken...

beetje raar.

Ik denk dat het een soort "passing mechanisme is die stack" dat
hebben we misschien niet echt nodig... maarja aan de andere kant...
als meerdere client een library willen gebruiken, en ze hebben hun eigen
threads om iets te verwerken wat dan he... maar sharen is er dan ook niet
meer bij tenzij de library zichzelf popt en een ander het weer laat pushen ?!?
of juist anders om!? maar dan kan er maar een gebruiken... maar dat is misschien
zowiezo het geval... hmmm raar...

Het lijkt erop dat elke thread maar een active context mag hebben
en omgekeerd een context mag maar een actieve thread hebben.

Echter kunnen wel copieen op de stacks bijgehouden worden maar dat is niet
zo interessant.

contexts kunnen dus ook floating dat betekent dat ze door niets gebruikt worden.

Dat lijkt me wel interessant om dat bij te houden ofzo.

Verder lijkt het me interessant om bij te houden:

Floating yes/no
Active yes/no

StackCount   <- geeft aan hoe vaak deze context is gekopieerd op een stack.

Dit benodigt dan wel management functies die steeds checken wat er nou precies
eraf gehaald wordt en dan dus die contexts aanpast ;)


Dit doet me denken aan critical sections.


Dus als ik straks ga programmeren dan moet ik iets doen van:


if mCudaDriverContext.Enter then
begin

	// cuda calls.

	Op deze manier wordt de thread gekoppelt aan die context.

	if not mCudaDriverContext.Leave then Error ;);
end;


Daar buiten kan hij eventueel terug vallen op andere contexten waaraan
hij zat verbonden ;)




}

interface

uses
	unit_cuda_driver_api_version_016,

{$if Defined(CUDA_OPENGL_INTEROP)}
	unit_cuda_driver_api_open_gl_interoperability_version_016,
{$ifend}
	unit_TCudaDriverBase_version_023,
//	unit_TCudaDriverDevice_version_012,
	SyncObjs;

// Minimum Enumeration Size of 4 bytes required for C/C++ NVCUDA.DLL driver api library.
{$MINENUMSIZE 4}

const
//type
//	TCudaDriverContextScheduling =
//	(
		CudaDriverContextSchedulingAutomatic = $00;
		CudaDriverContextSchedulingSpinning = $01;
		CudaDriverContextSchedulingYield = $02;
		CudaDriverContextSchedulingBlocking = $04;
		CudaDriverContextSchedulingMask = $07; // and-mask for lower 3 bits
//	);

//	TCudaDriverContextOptions =
//	(
		CudaDriverContextOptionMappedPinnedAllocations = $08;
		CudaDriverContextOptionKeepLocalMemoryAllocationsAfterLaunch = $10;
		CudaDriverContextOptionMask = $1f; // and-mask for lower 5 bits, includes scheduling bits.
//	);

type
	TCudaDriverContextCachePreference =
	(
		CudaDriverContextCachePreferenceNone = $00,
		CudaDriverContextCachePreferenceLargerSharedMemorySmallerL1Cache = $01,
		CudaDriverContextCachePreferenceLargerL1CacheSmallerSharedMemory = $02
	);

	TCudaDriverContextResourceLimit =
	(
		CudaDriverContextResourceLimitStackSize = $00,
		CudaDriverContextResourceLimitPrintfFifoSize = $01,
		CudaDriverContextResourceLimitMallocHeapSize = $02
	);

	TCudaDriverContextResourceLimitSize = NativeUInt;

//	TCudaDriverDevice = Tobject;

	TCudaDriverContext = class(TCudaDriverBase)
	private

	protected
		mOpen : boolean;
		mHandle : CUcontext;
		mDeviceReference : TObject;
		mAPIVersion : longword;
		mCriticalSection : TCriticalSection;
		mInsideCriticalSection : boolean;

		function GetIsCurrent : boolean;
		function GetIsSameDevice : boolean;

		procedure SetCachePreferenceProperty( ParaCachePreference : TCudaDriverContextCachePreference );
		function GetCachePreferenceProperty : TCudaDriverContextCachePreference;

		procedure SetResourceLimitProperty( ParaResourceLimit : TCudaDriverContextResourceLimit; ParaValue : TCudaDriverContextResourceLimitSize );
		function GetResourceLimitProperty( ParaResourceLimit : TCudaDriverContextResourceLimit ) : TCudaDriverContextResourceLimitSize;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function Open( ParaFlags : longword; ParaCudaDriverDevice : TObject; ParaOpenGL : boolean = false ) : boolean;
		function Close : boolean;

		function Enter : boolean;
		function Leave : boolean;

		function Synchronize : boolean;

		function SetCachePreference( ParaCachePreference : TCudaDriverContextCachePreference ) : boolean;
		function GetCachePreference( var ParaCachePreference : TCudaDriverContextCachePreference ) : boolean;

		function SetResourceLimit( ParaResourceLimit : TCudaDriverContextResourceLimit; ParaValue : TCudaDriverContextResourceLimitSize ) : boolean;
		function GetResourceLimit( ParaResourceLimit : TCudaDriverContextResourceLimit; var ParaValue : TCudaDriverContextResourceLimitSize ) : boolean;

		property Handle : CUContext read mHandle;
		property IsOpen : boolean read mOpen;
		property IsCurrent : boolean read GetIsCurrent;
		property IsSameDevice : boolean read GetIsSameDevice; // can be used to check if context is still using the same device as it was created/opened with, could be handy for debugging purposes.
		property Device : TObject read mDeviceReference;
		property APIVersion : longword read mAPIVersion;

		property CachePreference : TCudaDriverContextCachePreference read GetCachePreferenceProperty write SetCachePreferenceProperty;
		property ResourceLimit[ ParaResourceLimit : TCudaDriverContextResourceLimit ] : TCudaDriverContextResourceLimitSize read GetResourceLimitProperty write SetResourceLimitProperty;
	end;

implementation

uses
	unit_TCudaDriverDevice_version_023;

constructor TCudaDriverContext.Create;
begin
	inherited Create;

	mCriticalSection := TCriticalSection.Create;

	mCriticalSection.Enter;

	Reset;

	mCriticalSection.Leave;
end;

destructor TCudaDriverContext.Destroy;
begin

	mCriticalSection.Enter;

	if mOpen then
	begin
		Close;
	end;

	mCriticalSection.Leave;

	mCriticalSection.Free;

	inherited Destroy;
end;

procedure TCudaDriverContext.Reset;
begin
	inherited Reset;

	mOpen := false;
	mHandle := nil;
	mDeviceReference := nil;
end;

function TCudaDriverContext.AddAPIDependencies : boolean;
begin
	mCriticalSection.Enter;

	result := true   and AddCudaAPIDependency( api_cuCtxCreate );
	result := result and AddCudaAPIDependency( api_cuCtxPopCurrent );
	result := result and AddCudaAPIDependency( api_cuCtxGetApiVersion );
	result := result and AddCudaAPIDependency( api_cuCtxDestroy );
	result := result and AddCudaAPIDependency( api_cuCtxGetCurrent );
	result := result and AddCudaAPIDependency( api_cuCtxGetDevice );
	result := result and AddCudaAPIDependency( api_cuCtxSetCacheConfig );
	result := result and AddCudaAPIDependency( api_cuCtxGetCacheConfig );
	result := result and AddCudaAPIDependency( api_cuCtxSetLimit );
	result := result and AddCudaAPIDependency( api_cuCtxGetLimit );
	result := result and AddCudaAPIDependency( api_cuCtxPushCurrent );
	result := result and AddCudaAPIDependency( api_cuCtxPopCurrent );
	result := result and AddCudaAPIDependency( api_cuCtxSynchronize );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.Open( ParaFlags : longword; ParaCudaDriverDevice : TObject; ParaOpenGL : boolean = false ) : boolean;
var
	vPreviousContext : CUContext;
begin
	mCriticalSection.Enter;

	result := false;

	if not mOpen then
	begin
		{$if Defined(CUDA_OPENGL_INTEROP)}
		if ParaOpenGL then
		begin
			mCudaErrorCode := cuGLCtxCreate( mHandle, ParaFlags, TCudaDriverDevice(ParaCudaDriverDevice).Handle );
		end else
		{$ifend}
		begin
			mCudaErrorCode := cuCtxCreate( mHandle, ParaFlags, TCudaDriverDevice(ParaCudaDriverDevice).Handle );
		end;
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mDeviceReference := ParaCudaDriverDevice;
			// restore any previous cuda context that was active, this will make the newly created context not active
			// which is the desired behaviour I want... users will have to explicitly enter or leave cuda contexts after they have been created ;)
			mCudaErrorCode := cuCtxPopCurrent(vPreviousContext);
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				mOpen := true;
				result := true;

				mCudaErrorCode := cuCtxGetApiVersion( mHandle, mAPIVersion );
				if mCudaErrorCode = CUDA_SUCCESS then
				begin

				end;
			end;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.Close : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxDestroy( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := false;
			result := true;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetIsCurrent : boolean;
var
	vCurrentContext : CUContext;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxGetCurrent( vCurrentContext );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			if vCurrentContext = mHandle then
			begin
				result := true;
			end;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetIsSameDevice : boolean;
var
	vCurrentDevice : CUDevice;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxGetDevice( vCurrentDevice );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			if vCurrentDevice = TCudaDriverDevice(mDeviceReference).Handle then
			begin
				result := true;
			end;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.SetCachePreference( ParaCachePreference : TCudaDriverContextCachePreference ) : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxSetCacheConfig( CUfunc_cache(ParaCachePreference) );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetCachePreference( var ParaCachePreference : TCudaDriverContextCachePreference ) : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxGetCacheConfig( CUfunc_cache(ParaCachePreference) );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;

	mCriticalSection.Leave;

end;

procedure TCudaDriverContext.SetCachePreferenceProperty( ParaCachePreference : TCudaDriverContextCachePreference );
begin
	mCriticalSection.Enter;

	SetCachePreference( ParaCachePreference );

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetCachePreferenceProperty : TCudaDriverContextCachePreference;
begin
	mCriticalSection.Enter;

	GetCachePreference( result );

	mCriticalSection.Leave;
end;


function TCudaDriverContext.SetResourceLimit( ParaResourceLimit : TCudaDriverContextResourceLimit; ParaValue : TCudaDriverContextResourceLimitSize ) : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxSetLimit( CUlimit(ParaResourceLimit), ParaValue );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetResourceLimit( ParaResourceLimit : TCudaDriverContextResourceLimit; var ParaValue : TCudaDriverContextResourceLimitSize ) : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxGetLimit( ParaValue, CUlimit(ParaResourceLimit) );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;

	mCriticalSection.Leave;
end;

procedure TCudaDriverContext.SetResourceLimitProperty( ParaResourceLimit : TCudaDriverContextResourceLimit; ParaValue : TCudaDriverContextResourceLimitSize );
begin
	mCriticalSection.Enter;

	SetResourceLimit( ParaResourceLimit, ParaValue );

	mCriticalSection.Leave;
end;

function TCudaDriverContext.GetResourceLimitProperty( ParaResourceLimit : TCudaDriverContextResourceLimit ) : TCudaDriverContextResourceLimitSize;
begin
	mCriticalSection.Enter;

	GetResourceLimit( ParaResourceLimit, result );

	mCriticalSection.Leave;
end;

function TCudaDriverContext.Enter : boolean;
begin
	mCriticalSection.Enter;

	result := false;
	mInsideCriticalSection := true;

	if mOpen then
	begin
		if not IsCurrent then
		begin
			mCudaErrorCode := cuCtxPushCurrent( mHandle );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				result := true;
			end;
		end else
		begin
			result := true;
		end;
	end;

	if not result then
	begin
		mInsideCriticalSection := false;
		mCriticalSection.Leave;
	end;
end;

function TCudaDriverContext.Leave : boolean;
begin
	result := false;

	if mOpen then
	begin
		if IsCurrent then
		begin
			mCudaErrorCode := cuCtxPopCurrent( mHandle );

			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				result := true;
			end;
		end else
		begin
			result := true;
		end;
	end;

	if mInsideCriticalSection then
	begin
		mInsideCriticalSection := false;
		mCriticalSection.Leave;
	end;
end;

function TCudaDriverContext.Synchronize : boolean;
begin
	mCriticalSection.Enter;

	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuCtxSynchronize();
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;

	mCriticalSection.Leave;
end;


// the memory copy functions should probably be implemented here in a context.

// if there are context to context copy functions then they could
// be made class functions. or simply a CopyTo function could be good too ;)

// on the other hand that might make this unit way too big...

// so perhaps better to do it in another unit called TCudaDriverMemoryManagement
// perhaps special stuff could be done as well like tracking per cuda context or so ;) :)
// to spot memory leaks or whatever ;) :)
// but for now I am keeping it simple ;)

end.
