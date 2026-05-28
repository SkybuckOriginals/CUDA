unit unit_TCudaDriverLibrary_version_023;

{

TCudaDriverLibrary class/object

Handles initialization of the cuda driver api library.

Can also be used to query if the library was initialized.

version 0.01 created on 13 june 2011 by Skybuck Flying

}

interface

uses
	unit_TCudaDriverBase_version_023;

type
	TCudaDriverLibrary = class(TCudaDriverBase)
	private

	protected
		mFlags : longword;
		mInitialized : boolean;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function Initialize : boolean;

		property Flags : longword read mFlags write mFlags;
		property Initialized : boolean read mInitialized;
	end;

implementation

uses
	unit_cuda_driver_api_version_016;

constructor TCudaDriverLibrary.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverLibrary.Destroy;
begin

	inherited Destroy;
end;

procedure TCudaDriverLibrary.Reset;
begin
	inherited Reset;

	mFlags := 0;
	mInitialized := false;
end;

function TCudaDriverLibrary.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuInit );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

function TCudaDriverLibrary.Initialize : boolean;
begin
	if not mInitialized then
	begin
		if uCudaDriverAPILibraryLoaded then
		begin
			mCudaErrorCode := cuInit( mFlags );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				mInitialized := true;
			end;
		end;
	end;
	result := mInitialized;
end;



end.
