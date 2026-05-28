unit unit_TCudaDriverDeviceManagement_version_023;

{

TCudaDriverDeviceManagement

version 0.01 created on 14 june 2011 by Skybuck Flying

}

interface

uses
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverDevice_version_023;

type
	TCudaDriverDeviceManagement = class(TCudaDriverBase)
	private

	protected
		mDeviceCount : integer;

		mDevice : array of TCudaDriverDevice;

		function CreateDeviceArray : boolean;
		procedure DestroyDeviceArray;

		function GetDeviceReference( ParaIndex : integer ) : TCudaDriverDevice;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		function GetDeviceCount : boolean;

		property DeviceCount : integer read mDeviceCount;

		property Device[ ParaIndex : integer ] : TCudaDriverDevice read GetDeviceReference;
	end;

implementation

uses
	unit_cuda_driver_api_version_016,
	SysUtils;

constructor TCudaDriverDeviceManagement.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverDeviceManagement.Destroy;
begin

	DestroyDeviceArray;

	inherited Destroy;
end;

procedure TCudaDriverDeviceManagement.Reset;
begin
	inherited Reset;

	mDeviceCount := 0;
end;

function TCudaDriverDeviceManagement.AddAPIDependencies : boolean;
begin
	result := true and AddCudaAPIDependency( api_cuDeviceGetCount );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

// version 1, simply destroy and re-create device array
// perhaps in a future version 2 this could be resized instead to save
// some settings or so, but perhaps it's best to destroy and re-create
// anyway in case hardware changed or so... but that's kinda unlikely...
// unless it's something strange and virtual or so ;) :)
function TCudaDriverDeviceManagement.GetDeviceCount : boolean;
begin
	result := false;

	DestroyDeviceArray;

	mCudaErrorCode := cuDeviceGetCount( mDeviceCount );

	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;

		if mDeviceCount > 0 then
		begin
			result := result and CreateDeviceArray;
		end;
	end;
end;

procedure TCudaDriverDeviceManagement.DestroyDeviceArray;
var
	vDeviceIndex : integer;
begin
	if mDeviceCount > 0 then
	begin
		for vDeviceIndex := 0 to mDeviceCount-1 do
		begin
			if mDevice[vDeviceIndex] <> nil then
			begin
				mDevice[vDeviceIndex].Free;
				mDevice[vDeviceIndex] := nil;
			end;
		end;

		mDevice := nil;
	end;
end;

function TCudaDriverDeviceManagement.CreateDeviceArray : boolean;
var
	vDeviceIndex : integer;
begin
	result := false;

	if mDeviceCount > 0 then
	begin
		SetLength( mDevice, mDeviceCount );

		for vDeviceIndex := 0 to mDeviceCount-1 do
		begin
			mDevice[vDeviceIndex] := nil;
		end;

		result := true;

		for vDeviceIndex := 0 to mDeviceCount-1 do
		begin
			mDevice[vDeviceIndex] := TCudaDriverDevice.Create;
			{$BOOLEVAL ON}
			result := result and mDevice[vDeviceIndex].GetHandle( vDeviceIndex );
			result := result and mDevice[vDeviceIndex].GetName;
			result := result and mDevice[vDeviceIndex].GetComputeCapability;
			result := result and mDevice[vDeviceIndex].GetMemorySize;
			result := result and mDevice[vDeviceIndex].GetProperties;
			result := result and mDevice[vDeviceIndex].GetAttributes;
		end;
	end;
end;

function TCudaDriverDeviceManagement.GetDeviceReference( ParaIndex : integer ) : TCudaDriverDevice;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverDeviceManagement.GetDeviceReference: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex < mDeviceCount, 'TCudaDriverDeviceManagement.GetDeviceReference: ParaIndex(' + IntToStr(ParaIndex) + ') < mDeviceCount(' + IntToStr(mDeviceCount) + ')' );
	result := mDevice[ ParaIndex ];
end;

end.
