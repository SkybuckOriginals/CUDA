unit unit_TCudaMemoryGeneric_version_023;

{

TCudaMemory based on TMemory ;) :)

version 0.01 created on 3 july 2011 by Skybuck Flying

TCudaMemory_version_015 integrated into it...
so this should now be TCudaMemory_version_016 ! ;) :) ok.

}

interface

uses
	unit_TDynamicIndex_version_009,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverMemoryManagement_version_023,
	unit_THostMemory_version_023;

	// this class could also be done a bit differently for error handling and boolean returns
	// and such... but for now gonna let it be ! ;)
type
	TCudaMemory<GenericType> = class(TCudaDriverBase)
	private

	protected
		mHandle : TCudaMemoryPointer;
		mCount : integer;
		mSize : integer;

		procedure SetSize( ParaSize : integer );
		procedure SetCount( ParaCount : integer );

		function GetElement( ParaIndex : TDynamicIndex ) : GenericType;
		procedure SetElement( ParaIndex : TDynamicIndex; ParaValue : GenericType );

	public
		constructor Create;
		destructor Destroy; override;

		property Count : integer read mCount write SetCount;
		property Size : integer read mSize write SetSize;

		// accesses cuda memory individually directly
		property Element[ ParaIndex : TDynamicIndex ] : GenericType read GetElement write SetElement; default;

		/// bulk transfer from host to device or vice versa
		procedure CopyFrom( ParaHostMemory : THostMemory );
		procedure CopyTo( ParaHostMemory : THostMemory );

	end;

implementation

uses
	SysUtils;

constructor TCudaMemory<GenericType>.Create;
begin
	inherited Create;

end;

destructor TCudaMemory<GenericType>.Destroy;
begin
	Size := 0;

	inherited Destroy;
end;

procedure TCudaMemory<GenericType>.SetSize( ParaSize : integer );
begin
	if mSize <> 0 then
	begin
		if TCudaDriverMemoryManagement.FreeMemory( mHandle ) then
		begin
			mCount := 0;
			mSize := 0;
		end else
		begin
			raise Exception.Create('TCudaMemory.SetSize: FreeMemory failed.');
		end;
	end;

	if ParaSize <> 0 then
	begin
		if TCudaDriverMemoryManagement.AllocateMemory( mHandle, ParaSize ) then
		begin
			mCount := ParaSize div SizeOf(GenericType);
		end else
		begin
			raise Exception.Create('TCudaMemory.SetSize: AllocateMemory( ' + IntToStr(ParaSize) + ' ) failed.');
		end;
	end;
end;

procedure TCudaMemory<GenericType>.SetCount( ParaCount : integer );
var
	vSize : integer;
begin
	vSize := ParaCount * SizeOf(GenericType);
	SetSize( vSize );
end;

function TCudaMemory<GenericType>.GetElement( ParaIndex : TDynamicIndex ) : GenericType;
var
	vCudaPointer : TCudaMemoryPointer;
begin
	vCudaPointer := longword(mHandle) + (longword(ParaIndex.Value) * longword(SizeOf(GenericType)));

	if not TCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( @result, vCudaPointer, SizeOf(GenericType) ) then
	begin
		raise Exception.Create('TCudaMemory.CopyTo failed.');
	end;
end;

procedure TCudaMemory<GenericType>.SetElement( ParaIndex : TDynamicIndex; ParaValue : GenericType );
var
	vCudaPointer : TCudaMemoryPointer;
begin
	vCudaPointer := longword(mHandle) + (longword(ParaIndex.Value) * longword(SizeOf(GenericType)));

	if not TCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( vCudaPointer, @ParaValue, SizeOf(GenericType) ) then
	begin
		raise Exception.Create('TCudaMemory.SetElement failed.');
	end;
end;

procedure TCudaMemory<GenericType>.CopyFrom( ParaHostMemory : THostMemory );
begin
	Assert( mSize >= ParaHostMemory.Size, 'TCudaMemory.CopyFrom: mSize(' + IntToStr(mSize) + ' >= ParaHostMemory.Size(' + IntToStr(ParaHostMemory.Size) + ')' );

	if not TCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mHandle, ParaHostMemory.Handle, ParaHostMemory.Size ) then
	begin
		raise Exception.Create('TCudaMemory.CopyFrom failed.');
	end;
end;

procedure TCudaMemory<GenericType>.CopyTo( ParaHostMemory : THostMemory );
begin
	Assert( ParaHostMemory.Size >= mSize, 'TCudaMemory.CopyFrom: ParaHostMemory.Size(' + IntToStr(ParaHostMemory.Size) + ' >= mSize(' + IntToStr(mSize) + ')' );

	if not TCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( ParaHostMemory.Handle, mHandle, mSize ) then
	begin
		raise Exception.Create('TCudaMemory.CopyTo failed.');
	end;
end;

end.

