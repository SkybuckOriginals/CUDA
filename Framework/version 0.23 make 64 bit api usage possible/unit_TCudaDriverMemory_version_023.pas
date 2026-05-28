unit unit_TCudaDriverMemory_version_023;

{

TCudaMemory part of EasyCuda framework ! ;) =D

An easy to use framework version/class for cuda memory.

version 0.12 created on 26 june 2011 by Skybuck Flying



}

{

version 0.16 created on 11 july 2011 by Skybuck Flying

Moved to cuda driver api framework and renamed to TCudaDriverMemory

for basic cuda memory support, but there are now more advanced
classes available but I am gonna let it in for some basic "raw" support ;) :)

}

interface

uses
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverMemoryManagement_version_023,
	unit_THostMemory_version_023;

type
	TCudaDriverMemory = class(TCudaDriverBase)
	private

	protected
		mHandle : TCudaMemoryPointer;
		mSize : NativeUInt;

		procedure SetSize( ParaValue : NativeUInt );
	public
		constructor Create;
		destructor Destroy; override;

		procedure CopyFrom( ParaHostMemory : THostMemory );
		procedure CopyTo( ParaHostMemory : THostMemory );

		property Handle : TCudaMemoryPointer read mHandle;

		property Size : NativeUInt read mSize write SetSize;
	end;

implementation

uses
	SysUtils;

// this class could now be done different with proper cuda error reporting and boolean checking or so...
// but for now these exceptions seem nice too ;) so gonna leave it the way it is for now ;)
// until I can properly test modifications or so ;)
constructor TCudaDriverMemory.Create;
begin
	inherited Create;

end;

destructor TCudaDriverMemory.Destroy;
begin
	Size := 0;

	inherited Destroy;
end;

procedure TCudaDriverMemory.SetSize( ParaValue : NativeUInt );
begin
	if mSize <> 0 then
	begin
		if TCudaDriverMemoryManagement.FreeMemory( mHandle ) then
		begin
			mSize := 0;
		end else
		begin
			raise Exception.Create('TCudaDriverMemory.SetSize: FreeMemory failed.');
		end;
	end;

	if ParaValue <> 0 then
	begin
		if TCudaDriverMemoryManagement.AllocateMemory( mHandle, ParaValue ) then
		begin
			mSize := ParaValue;
		end else
		begin
			raise Exception.Create('TCudaDriverMemory.SetSize: AllocateMemory( ' + IntToStr(ParaValue) + ' ) failed.');
		end;
	end;
end;

procedure TCudaDriverMemory.CopyFrom( ParaHostMemory : THostMemory );
begin
	Assert( mSize >= ParaHostMemory.Size, 'TCudaDriverMemory.CopyFrom: mSize(' + IntToStr(mSize) + ' >= ParaHostMemory.Size(' + IntToStr(ParaHostMemory.Size) + ')' );

	if not TCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mHandle, ParaHostMemory.Handle, ParaHostMemory.Size ) then
	begin
		raise Exception.Create('TCudaDriverMemory.CopyFrom failed.');
	end;
end;

procedure TCudaDriverMemory.CopyTo( ParaHostMemory : THostMemory );
begin
	Assert( ParaHostMemory.Size >= mSize, 'TCudaDriverMemory.CopyFrom: ParaHostMemory.Size(' + IntToStr(ParaHostMemory.Size) + ' >= mSize(' + IntToStr(mSize) + ')' );

	if not TCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( ParaHostMemory.Handle, mHandle, mSize ) then
	begin
		raise Exception.Create('TCudaDriverMemory.CopyTo failed.');
	end;
end;

end.
