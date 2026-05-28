unit unit_TCudaDriverStream_version_023;

{

TCudaDriverStream

version 0.01 created on 20 june 2011 by Skybuck Flying

}

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverEvent_version_023;

type
	TCudaDriverStream = class(TCudaDriverBase)
	private

	protected
		mHandle : CUstream;
		mOpen : boolean;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function Open : boolean;
		function Close : boolean;

		// The stream and the event must have been created in the same context for this function to work.
		function RecordEvent( ParaEvent : TCudaDriverEvent ) : boolean;

		function WaitForEvent( ParaEvent : TCudaDriverEvent ) : boolean;
		function IsDone : boolean;

		// this function can block if CudaDriverContextSchedulingBlocking was specified when the context was created.
		function WaitForDone : boolean;

		// different property names for the same thing so you can choose which one you like best ! ;) :)
		// ok disabled for now. let's not confffuuuusssseee things for now ;) :)
//		property IsReady : boolean read IsDone;
//		property HasCompleted : boolean read IsDone;

		property Handle : CUstream read mHandle;
		property IsOpen : boolean read mOpen;
	end;

implementation

constructor TCudaDriverStream.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverStream.Destroy;
begin

	inherited Destroy;
end;

procedure TCudaDriverStream.Reset;
begin
	inherited Reset;

	mHandle := nil;
	mOpen := false;
end;

function TCudaDriverStream.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuStreamCreate );
	result := result and AddCudaAPIDependency( api_cuStreamDestroy );
	result := result and AddCudaAPIDependency( api_cuEventRecord );
	result := result and AddCudaAPIDependency( api_cuStreamWaitEvent );
	result := result and AddCudaAPIDependency( api_cuStreamQuery );
	result := result and AddCudaAPIDependency( api_cuStreamSynchronize );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

function TCudaDriverStream.Open : boolean;
begin
	result := false;

	if not mOpen then
	begin
		mCudaErrorCode := cuStreamCreate( mHandle, 0 );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := true;
			result := true;
		end;
	end;
end;

function TCudaDriverStream.Close : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuStreamDestroy( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := false;
			result := true;
		end;
	end;
end;

// The stream and the event must have been created in the same context for this function to work.
function TCudaDriverStream.RecordEvent( ParaEvent : TCudaDriverEvent ) : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuEventRecord( ParaEvent.Handle, mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

function TCudaDriverStream.WaitForEvent( ParaEvent : TCudaDriverEvent ) : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuStreamWaitEvent( mHandle, ParaEvent.Handle, 0 );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

function TCudaDriverStream.IsDone : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuStreamQuery( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

// this function can block if CudaDriverContextSchedulingBlocking was specified when the context was created.
function TCudaDriverStream.WaitForDone : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuStreamSynchronize( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;


end.
