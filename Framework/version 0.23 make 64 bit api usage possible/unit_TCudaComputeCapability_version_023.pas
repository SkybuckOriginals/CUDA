unit unit_TCudaComputeCapability_version_023;

{

version 0.22 created on 9 or 10 february 2015 by Skybuck Flying/Harald Houppermans

Nice idea if I say so myself... this allows transcending compute capability specifications to enable "trial and error" approach
for kernel launches.

It could allow also other things to be done with this information, perhaps in future more optimal calculations or so ;) :)

}

interface

const
	ConstCudaComputeCapabilityMinMajorVersion = 1;
	ConstCudaComputeCapabilityMaxMajorVersion = 5;

	ConstCudaComputeCapabilityMinMinorVersion = 0;
	ConstCudaComputeCapabilityMaxMinorVersion = 9;

	ConstCudaComputeCapabilityHighestVersionMajor = 5;
	ConstCudaComputeCapabilityHighestVersionMinor = 2;

type
	TCudaComputeCapabilitySpecification = class
	private
		mVersionMajor : int64;
		mVersionMinor : int64;

		mMaxBlockDimensionality : int64;
		mMaxBlockDimensionX : int64;
		mMaxBlockDimensionY : int64;
		mMaxBlockDimensionZ : int64;

		mMaxGridDimensionality : int64;
		mMaxGridDimensionX : int64;
		mMaxGridDimensionY : int64;
		mMaxGridDimensionZ : int64;

		mMaxThreadsPerBlock : int64;

		mMaxWarpSize : int64;

		mMaxResidentBlocksPerMultiProcessor : int64;
		mMaxResidentWarpsPerMultiProcessor : int64;
		mMaxResidentThreadsPerMultiProcessor : int64;

		mRegisters32BitPerMultiProcessor : int64;
		mMaxRegisters32BitPerThread : int64;

		mMaxSharedMemoryPerMultiProcessor : int64;
		mMaxSharedMemoryPerThreadBlock : int64;

		mSharedMemoryBanks : int64;

		mLocalMemoryPerThread : int64;
		mConstantMemorySize : int64;

		mMaxInstructionsPerKernel : int64;

		mLower : TCudaComputeCapabilitySpecification; // links to lower compute capability.
	protected

	public
		// not all specifications included, but only the ones that are really interesting for now
		// some of the missing ones I don't even understand what they mean, so for now it's ok ;)

		constructor Create;
		destructor Destroy; override;

		property VersionMajor : int64 read mVersionMajor;
		property VersionMinor : int64 read mVersionMinor;

		property MaxGridDimensionality : int64 read mMaxGridDimensionality;
		property MaxGridDimensionX : int64 read mMaxGridDimensionX;
		property MaxGridDimensionY : int64 read mMaxGridDimensionY;
		property MaxGridDimensionZ : int64 read mMaxGridDimensionZ;

		property MaxBlockDimensionality : int64 read mMaxBlockDimensionality;
		property MaxBlockDimensionX : int64 read mMaxBlockDimensionX;
		property MaxBlockDimensionY : int64 read mMaxBlockDimensionY;
		property MaxBlockDimensionZ : int64 read mMaxBlockDimensionZ;

		property MaxThreadsPerBlock : int64 read mMaxThreadsPerBlock;

		property MaxWarpSize : int64 read mMaxWarpSize;

		property MaxResidentBlocksPerMultiProcessor : int64 read mMaxResidentBlocksPerMultiProcessor;
		property MaxResidentWarpsPerMultiProcessor : int64 read mMaxResidentWarpsPerMultiProcessor;
		property MaxResidentThreadsPerMultiProcessor : int64 read mMaxResidentThreadsPerMultiProcessor;

		property Registers32BitPerMultiProcessor : int64 read mRegisters32BitPerMultiProcessor;
		property MaxRegisters32BitPerThread : int64 read mMaxRegisters32BitPerThread;

		property MaxSharedMemoryPerMultiProcessor : int64 read mMaxSharedMemoryPerMultiProcessor;
		property MaxSharedMemoryPerThreadBlock : int64 read mMaxSharedMemoryPerThreadBlock;

		property SharedMemoryBanks : int64 read mSharedMemoryBanks;

		property LocalMemoryPerThread : int64 read mLocalMemoryPerThread;
		property ConstantMemorySize : int64 read mConstantMemorySize;

		property MaxInstructionsPerKernel : int64 read mMaxInstructionsPerKernel;

		property Lower : TCudaComputeCapabilitySpecification read mLower; // links to lower compute capability.
	end;

var
	CudaComputeCapabilitySpecification : array
	[
		ConstCudaComputeCapabilityMinMajorVersion..ConstCudaComputeCapabilityMaxMajorVersion,
		ConstCudaComputeCapabilityMinMinorVersion..ConstCudaComputeCapabilityMaxMinorVersion
	] of TCudaComputeCapabilitySpecification;

implementation

constructor TCudaComputeCapabilitySpecification.Create;
begin
	inherited Create;

end;

destructor TCudaComputeCapabilitySpecification.Destroy;
begin

	inherited Destroy;
end;

procedure ClearArrayReferences;
var
	vMajor : integer;
	vMinor : integer;
begin
	for vMajor := ConstCudaComputeCapabilityMinMajorVersion to ConstCudaComputeCapabilityMaxMajorVersion do
	begin
		for vMinor := ConstCudaComputeCapabilityMinMinorVersion to ConstCudaComputeCapabilityMaxMinorVersion do
		begin
			CudaComputeCapabilitySpecification[vMajor,vMinor] := nil;
		end;
	end;
end;

// it's kind of dangerous to leave intermediate minor versions out... so I think it's best to duplicate
// the intermediate ones... that seems most safe ! ;) then again we are falsifieing the specs if we do that...
// hmmm... dilemma ;) well perhaps we can build a special function that finds the best spec if we can't find
// our intitial spec... in case futher versions cannot be found.. ok interesting... we could assume one of them lower
// ones ;) or just 1.0... hmmm... might be bad but ok. better to assume then a higher one.
procedure CreateSpecifications;
begin

	// 1.x specifications

	// create cuda compute specification 1.0
	CudaComputeCapabilitySpecification[1,0] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[1,0] do
	begin
		mVersionMajor := 1;
		mVersionMinor := 0;

		mMaxGridDimensionality := 2;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 512;
		mMaxBlockDimensionY := 512;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 512;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 24;
		mMaxResidentThreadsPerMultiProcessor := 768;

		mRegisters32BitPerMultiProcessor := 8 * 1024;
		mMaxRegisters32BitPerThread := 128; // not sure for 1.0 ?

		mMaxSharedMemoryPerMultiProcessor := 16 * 1024;
		mMaxSharedMemoryPerThreadBlock := 16 * 1024;

		mSharedMemoryBanks := 16;

		mLocalMemoryPerThread := 16 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 2 * 1000 * 1000;

		mLower := nil;
	end;

(*
	// create cuda compute specification 1.1 (same as 1.0)
	CudaComputeCapabilitySpecification[1,1] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[1,1] do
	begin
		mMaxGridDimensionality := 2;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 512;
		mMaxBlockDimensionY := 512;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 512;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 24;
		mMaxResidentThreadsPerMultiProcessor := 768;

		mRegisters32BitPerMultiProcessor := 8 * 1024;
		mMaxRegisters32BitPerThread := 128;

		mMaxSharedMemoryPerMultiProcessor := 16 * 1024;
		mMaxSharedMemoryPerThreadBlock := 16 * 1024;

		mSharedMemoryBanks := 16;

		mLocalMemoryPerThread := 16 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 2 * 1000 * 1000;

		mLower := mCudaComputeCapabilitySpecification[1,0]
	end;
*)

	// create cuda compute specification 1.2
	CudaComputeCapabilitySpecification[1,2] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[1,2] do
	begin
		mVersionMajor := 1;
		mVersionMinor := 2;

		mMaxGridDimensionality := 2;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 512;
		mMaxBlockDimensionY := 512;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 512;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 32;
		mMaxResidentThreadsPerMultiProcessor := 1024;

		mRegisters32BitPerMultiProcessor := 16 * 1024;
		mMaxRegisters32BitPerThread := 128;

		mMaxSharedMemoryPerMultiProcessor := 16 * 1024;
		mMaxSharedMemoryPerThreadBlock := 16 * 1024;

		mSharedMemoryBanks := 16;

		mLocalMemoryPerThread := 16 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 2 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[1,0];
	end;

(*
	// create cuda compute specification 1.3 (same as 1.2)
	CudaComputeCapabilitySpecification[1,3] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[1,3] do
	begin
		mMaxGridDimensionality := 2;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 512;
		mMaxBlockDimensionY := 512;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 512;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 32;
		mMaxResidentThreadsPerMultiProcessor := 1024;

		mRegisters32BitPerMultiProcessor := 16 * 1024;
		mMaxRegisters32BitPerThread := 128;

		mMaxSharedMemoryPerMultiProcessor := 16 * 1024;
		mMaxSharedMemoryPerThreadBlock := 16 * 1024;

		mSharedMemoryBanks := 16;

		mLocalMemoryPerThread := 16 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 2 * 1000 * 1000;
	end;
*)

	// 2.x specifications (all the same so duplicate them or so ;) but for now let s keep it real... just 2.0 and 2.1.
	// create cuda compute specification 2.0
	CudaComputeCapabilitySpecification[2,0] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[2,0] do
	begin
		mVersionMajor := 2;
		mVersionMinor := 0;

		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 48;
		mMaxResidentThreadsPerMultiProcessor := 1536;

		mRegisters32BitPerMultiProcessor := 32 * 1024;
		mMaxRegisters32BitPerThread := 63;

		mMaxSharedMemoryPerMultiProcessor := 48 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[1,2];
	end;

	// create cuda compute specification 2.1 (same as 2.0)
(*
	CudaComputeCapabilitySpecification[2,1] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[2,1] do
	begin
		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 65535;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 8;
		mMaxResidentWarpsPerMultiProcessor := 48;
		mMaxResidentThreadsPerMultiProcessor := 1536;

		mRegisters32BitPerMultiProcessor := 32 * 1024;
		mMaxRegisters32BitPerThread := 63;

		mMaxSharedMemoryPerMultiProcessor := 48 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;
	end;
*)

	// 3.x specifications

	// create cuda compute specification 3.0
	CudaComputeCapabilitySpecification[3,0] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[3,0] do
	begin
		mVersionMajor := 3;
		mVersionMinor := 0;

		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 2147483647;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 16;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;

		mRegisters32BitPerMultiProcessor := 64 * 1024;
		mMaxRegisters32BitPerThread := 63;

		mMaxSharedMemoryPerMultiProcessor := 48 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[2,0];
	end;

	// create cuda compute specification 3.5
	CudaComputeCapabilitySpecification[3,5] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[3,5] do
	begin
		mVersionMajor := 3;
		mVersionMinor := 5;

		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 2147483647;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 16;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;

		mRegisters32BitPerMultiProcessor := 64 * 1024;
		mMaxRegisters32BitPerThread := 255;

		mMaxSharedMemoryPerMultiProcessor := 48 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[3,0];
	end;

	// 4.x specifications are apperently missing lol... kinda funny.

	// 5.x specifications

	// create cuda compute specification 5.0
	CudaComputeCapabilitySpecification[5,0] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[5,0] do
	begin
		mVersionMajor := 5;
		mVersionMinor := 0;

		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 2147483647;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 32;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;

		mRegisters32BitPerMultiProcessor := 64 * 1024;
		mMaxRegisters32BitPerThread := 255;

		mMaxSharedMemoryPerMultiProcessor := 64 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[3,5];
	end;

	// create cuda compute specification 5.2
	CudaComputeCapabilitySpecification[5,2] := TCudaComputeCapabilitySpecification.Create;
	with CudaComputeCapabilitySpecification[5,2] do
	begin
		mVersionMajor := 5;
		mVersionMinor := 2;

		mMaxGridDimensionality := 3;
		mMaxGridDimensionX := 2147483647;
		mMaxGridDimensionY := 65535;
		mMaxGridDimensionZ := 65535;

		mMaxBlockDimensionality := 3;
		mMaxBlockDimensionX := 1024;
		mMaxBlockDimensionY := 1024;
		mMaxBlockDimensionZ := 64;

		mMaxThreadsPerBlock := 1024;

		mMaxWarpSize := 32;

		mMaxResidentBlocksPerMultiProcessor := 32;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;

		mRegisters32BitPerMultiProcessor := 64 * 1024;
		mMaxRegisters32BitPerThread := 255;

		mMaxSharedMemoryPerMultiProcessor := 96 * 1024;
		mMaxSharedMemoryPerThreadBlock := 48 * 1024;

		mSharedMemoryBanks := 32;

		mLocalMemoryPerThread := 512 * 1024;
		mConstantMemorySize := 64 * 1024;

		mMaxInstructionsPerKernel := 512 * 1000 * 1000;

		mLower := CudaComputeCapabilitySpecification[5,0];
	end;
end;

procedure DownReferenceSpecifications; // if a specification is missing then reference towards the lower one.
var
	vMajor : integer;
	vMinor : integer;
	vLower : TCudaComputeCapabilitySpecification;
begin
	vLower := CudaComputeCapabilitySpecification[ConstCudaComputeCapabilityHighestVersionMajor,ConstCudaComputeCapabilityHighestVersionMinor]; // set it to highest compute capability version.
	for vMajor := ConstCudaComputeCapabilityMaxMajorVersion downto ConstCudaComputeCapabilityMinMajorVersion do
	begin
		for vMinor := ConstCudaComputeCapabilityMaxMinorVersion downto ConstCudaComputeCapabilityMinMinorVersion do
		begin
			if CudaComputeCapabilitySpecification[vMajor,vMinor] = nil then
			begin
				// set it to lower
				CudaComputeCapabilitySpecification[vMajor,vMinor] := vLower;
			end else
			begin
				// update lower
				vLower := CudaComputeCapabilitySpecification[vMajor,vMinor].mLower;
			end;
		end;
	end;
end;

// must be destroyed individually, since array contains multiple references to same object.
// could still be automated, but why bother eh ? ;) this will do just nicely.
procedure DestroySpecifications;
begin
	CudaComputeCapabilitySpecification[1,0].Free;

	// destrpy cuda compute specification 1.2
	CudaComputeCapabilitySpecification[1,2].Free;

	// 2.x specifications (all the same so duplicate them or so ;) but for now let s keep it real... just 2.0 and 2.1.

	// destroy cuda compute specification 2.0
	CudaComputeCapabilitySpecification[2,0].Free;

	// 3.x specifications

	// destroy cuda compute specification 3.0
	CudaComputeCapabilitySpecification[3,0].Free;

	// destroy cuda compute specification 3.5
	CudaComputeCapabilitySpecification[3,5].Free;

	// 4.x specifications are apperently missing lol... kinda funny.

	// 5.x specifications

	// destroy cuda compute specification 5.0
	CudaComputeCapabilitySpecification[5,0].Free;

	// create cuda compute specification 5.2
	CudaComputeCapabilitySpecification[5,2].Free;
end;


initialization

	ClearArrayReferences;

	CreateSpecifications;

	DownReferenceSpecifications;

finalization

	DestroySpecifications;

	ClearArrayReferences;


end.
