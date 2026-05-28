unit unit_TCudaDriverBase_version_023;

{

TCudaDriverBase class

version 0.18 created on 1 june 2012 by Skybuck Flying/Harald Houppermans

All cuda driver api classes should derive from this base class
to provide basic cuda error checking and error reporting facilities ! ;)

}

interface

uses
	unit_cuda_driver_api_version_016;

type
	TCudaDriverBase = class
	private

	protected

		mCudaErrorCode : CUResult; // I could try and make this a class static variable or so but that could be confusing for multi threading/multiple contexes so let's not do that ;) :)

		mLocalMinimumAPIVersion : integer;

		class var mGlobalMinimumAPIVersion : integer;

		function GetIsCudaError : boolean;

		function GetCudaErrorCode : CUResult; // inline;
		procedure SetCudaErrorCode( ParaErrorCode : CUResult ); // inline;

		function GetCudaErrorString : string;
		function GetCudaErrorDescription : string;

		function GetLocalMinimumAPIVersion : integer;
		function GetGlobalMinimumAPIVersion : integer;

		function AddCudaAPIDependency( ParaFunctionEnum : TCudaDriverAPIFunctionEnum ) : boolean;
	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		property IsCudaError : boolean read GetIsCudaError;
		property CudaErrorCode : CUResult read GetCudaErrorCode write SetCudaErrorCode;
		property CudaErrorString : string read GetCudaErrorString;
		property CudaErrorDescription : string read GetCudaErrorDescription;

		property LocalMinimumAPIVersion : integer read GetLocalMinimumAPIVersion;
		property GlobalMinimumAPIVersion : integer read GetGlobalMinimumAPIVersion;
	end;

implementation

uses
	unit_cuda_driver_api_error_messages_version_016;

constructor TCudaDriverBase.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverBase.Destroy;
begin

	inherited Destroy;
end;

function TCudaDriverBase.GetIsCudaError : boolean;
begin
	result := false;
	if mCudaErrorCode <> NO_CUDA_ERROR then
	begin
		result := true;
	end;
end;

function TCudaDriverBase.GetCudaErrorCode : CUResult;
begin
	result := mCudaErrorCode;
end;

procedure TCudaDriverBase.SetCudaErrorCode( ParaErrorCode : CUResult );
begin
	mCudaErrorCode := ParaErrorCode;
end;

function TCudaDriverBase.GetCudaErrorString : string;
begin
	result := unit_cuda_driver_api_error_messages_version_016.GetCudaErrorString(mCudaErrorCode);
end;

function TCudaDriverBase.GetCudaErrorDescription : string;
begin
	result := unit_cuda_driver_api_error_messages_version_016.GetCudaErrorDescription(mCudaErrorCode);
end;

function TCudaDriverBase.AddCudaAPIDependency( ParaFunctionEnum : TCudaDriverAPIFunctionEnum ) : boolean;
begin
	result := false;
	if GetMinimumCudaAPIVersionForFunctionEnum( ParaFunctionEnum, mLocalMinimumAPIVersion ) then
	begin
		if mLocalMinimumAPIVersion > mGlobalMinimumAPIVersion then
		begin
			mGlobalMinimumAPIVersion := mLocalMinimumAPIVersion;
		end;

		result := true;
	end;
end;

function TCudaDriverBase.GetLocalMinimumAPIVersion : integer;
begin
	result := mLocalMinimumAPIVersion;
end;

function TCudaDriverBase.GetGlobalMinimumAPIVersion : integer;
begin
	result := mGlobalMinimumAPIVersion;
end;

procedure TCudaDriverBase.Reset;
begin
	mCudaErrorCode := NO_CUDA_ERROR;
	mLocalMinimumAPIVersion := 0;
end;

end.
