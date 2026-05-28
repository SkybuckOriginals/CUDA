unit unit_TCudaDriverVersionManagement_version_023;

{

TCudaDriverVersionManagement

version 0.01 created on 13 june 2011 by Skybuck Flying

}

interface

uses
	unit_TCudaDriverBase_version_023;

type
	TCudaDriverVersionManagement = class(TCudaDriverBase)
	private

	protected
		mVersion : integer;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function GetVersion : boolean;

		property Version : integer read mVersion;
	end;

implementation

uses
	unit_cuda_driver_api_version_016;

constructor TCudaDriverVersionManagement.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverVersionManagement.Destroy;
begin

	inherited Destroy;
end;

procedure TCudaDriverVersionManagement.Reset;
begin
	inherited Reset;

	mVersion := 0;
end;

function TCudaDriverVersionManagement.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuDriverGetVersion );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

function TCudaDriverVersionManagement.GetVersion : boolean;
begin
	result := false;
	mCudaErrorCode := cuDriverGetVersion( mVersion );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

end.
