unit unit_THostMemory_version_023;

{

THostMemory part of EasyCuda framework ! ;) =D

An easy to use framework version/class for cuda memory.

version 0.12 created on 26 june 2011 by Skybuck Flying

could be further integrated with TMemory in a next vesion ;)


}

interface

uses
	unit_TCudaDriverMemoryManagement_version_023;

type
	THostMemoryPointer = pointer;

	THostMemory = class
	private

	protected
		mHandle : THostMemoryPointer;
		mSize : NativeUInt;

		procedure SetSize( ParaValue : NativeUInt );
	public
		constructor Create;
		destructor Destroy; override;

		property Handle : THostMemoryPointer read mHandle;

		property Size : NativeUInt read mSize write SetSize;
	end;

implementation

uses
	SysUtils;

constructor THostMemory.Create;
begin
	inherited Create;

end;

destructor THostMemory.Destroy;
begin
	Size := 0;

	inherited Destroy;
end;

procedure THostMemory.SetSize( ParaValue : NativeUInt );
begin
	if mSize <> 0 then
	begin
		FreeMem( mHandle, mSize );
		mSize := 0;
	end;

	if ParaValue <> 0 then
	begin
		GetMem( mHandle, ParaValue );
		mSize := ParaValue;
	end;
end;

end.
