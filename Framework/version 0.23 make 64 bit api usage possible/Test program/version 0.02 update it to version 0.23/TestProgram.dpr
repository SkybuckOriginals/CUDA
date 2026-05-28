program TestProgram;

{$APPTYPE CONSOLE}

{

version 0.09 created on 21 june 2011 by Skybuck Flying.

It's time to get almost serious about cuda.

It's time to test out it's performance promise over the cpu.

It's time to test out it's memory access performance giving
a large memory array which needs to be traversed.

The memory array will be filled with random values on the host
side which represent indexes into other cells.

This memory will be allocated on cuda side as well and copied to there.

Then the kernels/threads can run all with their own starting index which
is calculated as follows:

InstructionIndex = ThreadIdx.x * 8000; // core size ;)

then each kernel enters a loop to read and write the memory as if it were
self modifieing code like redcode and also to prevent any code illimination ;)

// just like redcode each thread will run 80000 cycles this might be a bit
// much/slow but let's try anyway... in reality this is nothing
// since cpu could probably do it in under one second ! ;) :)

// each instruction will be 6 or 8 bytes... and will have some fields...
// so those fields can be modified... however the ValueA and ValueB
// will be modded 8000 so that they will stay inside...
// the rest of the fields can be modified so to fool the cuda compiler ;)
// and could also be nice to see how much each cell was executed ;)

(*

// let's set thread count to 1024 in total ;)
CoreSize = 8000;

ThreadVolume = 1024;
BlockVolume = 2; // let's start with 2 or so... which would mean 2048 cores or so ;)

ThreadIndex = ThreadIdx.x;
BlockIndex = BlockIdx.x;

FinalIndex = (BlockIndex * ThreadVolume) + ThreadIndex;

InstructionIndex = FinalIndex * CoreSize;

// setup core pointer for easy usage and probably some calculations savings ;)
Core = MemoryBase + ;

for (vIndex = 0; vIndex < 80000; vIndex++)
{
	Instruction = Core[InstructionIndex];

	// modify instruction code to fool cuda compiler.
	Instruction.Code = Instruction.Code + 1;

	// write back instruction as if we are self-modifieing code ;) also to fool
	// cuda compiler that we are doing something usefull ;) and to test out
	// this write performance as well ! ;) :)
	Core[InstructionIndex] = Instruction;

	// let's build in a branch to test serializing as well, could
	// be left out but it's interesting ! ;) based on code... so make
	// code either 0 or 1 with randomizing ! ;) :)
	if (Instruction.Code == 0)
	{
		// go to next instruction via ValueA
		InstructionIndex = Instruction.ValueA;
	}(* else
	{
		// go to next isntruction via ValueB
		InstructionIndex = Instruction.ValueB;
	}
}


// now we need to calculate how many cores we can have based on
// memory. So let's estimate memory at 900 MB which should be a save bet.
// but since we have device properties giving us exact memory usage...
// let's simply use that... we will subtract 1 MB for safety
// and then we will use the rest for cores ! ;) Nice maximing it out ! ;) :)



MemoryAvailable = MemoryAvailable - 1024 * 1024;

CoreCount = MemoryAvailable div (CoreSize * SizeOf(TInstruction));

// then start otherwise too little memory available ;) :)
if CoreCount > 0 then
begin
	MemoryNeeded := CoreCount * (CoreSize * SizeOf(TInstruction));
end;

// ^ allocate memory needed.

// What we further have to do which is kinda interesting is distribute core count
//among dimensions/threads/blocks.

// MaxThreadPerBlock comes into play here...

// So we simply calculate how many Blocks there should be ;) :)

BlockCount = CoreCount div 1024;

// if there is a small remaining block then add that one too ;)
if (mBlockCount mod 1024) > 0 then
begin
	mBlockCount := mBlockCount + 1;
end;

// the rest is easy:

MaxThreadWidth = 1024;
MaxThread

// we determine the depth:
MaxBlockWidth =
MaxBlockHeight =
MaxBlockDepth =

MaxBlockArea = MaxBlockWidth * MaxBlockHeight
MaxBlockVolume = MaxBlockDepth * MaxBlockArea;

if mBlockCount > mBlockVolume then
begin
	// give a warning that block count exceeds the maximum allowed block volume.
	// thus we might not be able to calculate the full solution, but in this case it should be ok ;)
	// however not really if we rely on it... but we won't we will adept like the borg ! LOL ;) :)
	mBlockCount := mBlockVolume;

	// we can now also recalculate the number of cores that are permitted and thus the ammount of memory required ;)
	// this is un unlikely branch taken but still, nice to have in place ;)
	mCoreCount := mBlockCount * mMaxThreadCount;

end;

However I think there was a catch... each multi processor has like 8 cuda cores or something... but that was the old statistic...
Hmmm now I am not so sure anymore how many blocks a single multi processor can handle... maybe it was still 8...
so that would be 48/8 = 6... but it's probably just 32 and 16 threads... so a warp and a half warp...
still interesting to make some additional blocks...

// first determine if we need more block planes

mBlocksRemaining := mBlockCount;






// maybe bugs are still in this algorithm below but they were fixed in the final version/code ;) =D :)



// Problem distribution code  (by Skybuck Flying yours truely ! ;) :))
mProblemSize := ... whatever big you want...;

// Thread dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
mMaxThreadsPerBlock := ... must be set to max thread per block device limitation ...;

// problem dimension spread/distribution code
mMaxThreadWidth := ... whatever you want...;
mMaxThreadHeight := ... whatever you want...;
mMaxThreadDepth := ... whatever you want...;

mMaxThreadArea := mMaxThreadWidth * mMaxThreadHeight;
mMaxThreadVolume := mMaxThreadDepth * mMaxThreadArea; // should be set to max threads per block which device allows.

// thread dimensions must be constrained to mMaxThreadsPerBlock
if mMaxThreadWidth > mMaxThreadsPerBlock then
begin
	// width is already constrained so set the rest to 1 and such.
	mMaxThreadWidth := mMaxThreadsPerBlock;
	mMaxThreadHeight := 1;
	mMaxThreadDepth := 1;
	mMaxThreadArea := mMaxThreadWidth;
	mMaxThreadVolume := mMaxThreadsPerBlock;
end;

if mMaxThreadHeight > mMaxThreadsPerBlock then
begin
	// height is already constrained so set the rest to 1.
	mMaxThreadHeight := mMaxThreadsPerBlock;
	mMaxThreadWidth := 1;
	mMaxThreadDepth := 1;
	mMaxThreadArea := mMaxThreadArea;
	mMaxThreadVolume := mMaxThreadsPerBlock;
end;

if mMaxThreadDepth > mMaxThreadsPerBlock then
begin
	// depth is already constrained so set the rest to 1.
	mMaxThreadDepth := mMaxThreadsPerBlock;
	mMaxThreadWidth := 1;
	mMaxThreadHeight := 1;
	mMaxThreadArea := 1;
	mMaxThreadVolume := mMaxThreadsPerBlock;
end;

if mMaxThreadArea > mMaxThreadsPerBlock then
begin
	// area is too large adjust the height so the area fits.
	mMaxThreadHeight := mMaxThreadsPerBlock div mMaxThreadWidth;

	// constraint the rest too
	mMaxThreadDepth := 1;
	mMaxThreadArea := mMaxThreadHeight * mMaxThreadWidth;
	mMaxThreadVolume := mMaxThreadArea;

	// another more symetrical configuration would have been better
	// but let's respect what the user is trying to do for now ;)
end;

if mMaxThreadVolume > mMaxThreadsPerBlock then
begin
	// volume is too large adjust the depth so the volume fits.
	mMaxThreadDepth := mMaxThreadsPerBlock div mMaxThreadArea;
	mMaxThreadVolume := mMaxThreadDepth * mMaxThreadArea;

	// another more symetrical configuration would have been better
	// but let's respect what the user is trying to do for now ;)
end;

mBlockCount := mProblemSize div mMaxThreadVolume;

if (mBlockCount mod mMaxThreadVolume) > 0 then
begin
	// we need one more block for the partial block
	mBlockCount := mBlockCount + 1;
end;

// Block dimension/distribution code (by Skybuck Flying yours truely ! ;) :))

mMaxBlockWidth := ... should be set to device max block width or less...;
mMaxBlockHeight := ... should be set to device max block height or less ...;
mMaxBlockDepth := ... should be set to device max block depth or less...;

mMaxBlockArea = mMaxBlockWidth * mMaxBlockHeight
mMaxBlockVolume = mMaxBlockDepth * mMaxBlockArea;

if mBlockCount > mMaxBlockVolume then
begin
	// the problem size is too big to solve at once, possible causes:

	// 1. the problem size is too big.
	// 2. the max thread dimensions are too small.
	// 3. the max block dimensions are too small.

	// if partial problem solving is enabled then
	if mPartialProblemSolvingEnabled then
	begin
		// calculate the problem volume we can solve
		mProblemVolume := mMaxBlockVolume * mThreadVolume;

		// subtract it from the problem size and store it in remaining problem size.
		mRemainingProblemSize := mProblemSize - mProblemVolume;

		// adjust problem size to what we can handle
		mProblemSize := mProblemVolume;

		// adjust block count to what we can handle
		mBlockCount := mMaxBlockVolume;
	end else
	begin
		// we cannot solve the problem entirely in one go,
		// partial solving is not enabled, and thus we must abort
		// give a warning message
		abort/return/exit;
	end;
end;

// otherwise we can continue and solve the problem size with enough blocks ;)
mBlocksRemaining := mBlockCount;

// block dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
mBlockDepth := mBlocksRemaining div mMaxBlockArea;

// see if the problem size is so big that we need 3d.
// if we could divide at least once by mMaxBlockArea then this locks Width and Height.
if mBlockDepth >= 1 then
begin
	mBlockWidth := mMaxBlockWidth;
	mBlockHeight := mMaxBlockHeight;

	// if any blocks remaining then we need one more depth
	if mBlocksRemaining > 0 then
	begin
		mBlockDepth := mBlockDepth + 1; // we need one more depth for the partial remaining plane ;)
	end;
end else
begin
	// no depth was possible so set depth to the minimum of 1
	mBlockDepth := 1;

	// see if the problem size is so big that we need 2d.
	mBlockHeight = mBlocksRemaining div mMaxBlockWidth;

	// if we could divide at least once by mMaxBlockWidth then this locks Width.
	if (mBlockHeight >= 1) then
	begin
		mBlockWidth := mMaxBlockWidth;

		// if any blocks remaining then we need one more height
		if mBlocksRemaining > 0 then
		begin
			mBlockHeight := mBlockHeight + 1;
		end;
	end else
	begin
		// no height was possible so set height to the minimum of 1
		mBlockHeight := 1;

		// this leaves mBlocksRemaining as the width,
		// if it's zero then ofcourse we have a problem... there are no blocks ! ;) :)
		// problem is so small it's 1D blocks.
		mBlockWidth := mBlocksRemaining;
	end;
end;


when applieing this code above in host and when in kernel down below then the following has to be done.

Kernels which are outside of the problem size need to be exited, because there will be more kernels
then there are problems.

So for/in each kernel the problem index must be calculated and if it's outside of problem size then the kernel should abort ! ;) :)

mProblemIndex := FinalIndex;

// assuming we start from zero then use following code:
if mProblemIndex < mProblemSize then
begin
	// run kernel



end;

// otherwise simple skip over kernel ;) :)



I spotted a little problem (which is now solved with code in kernel above ;) :) which is actually quite a big problem...

We can't specify to cuda that we don't want these last few (max width - remaining blocks) to run...

Same could be said for depth... it would execute an entire plane which might be half empty... that's kinda weird.

Perhaps we can simply use a little abort kernel/exit to detect this and quite that block soon ;)

This is less than ideal... hmm...

So the easiest solution is probably to calculate a FinalIndex and then to see if it's within ProblemSize

because the threadvolume migh also be too large for final calculation... so ProblemSize is nice description...


*)

{

version 0.18 created on 1 june 2012 by Skybuck Flying/Harald Houppermans

Updating cuda driver api and cuda framework to use cuda driver api version 2

Updated cuda framework to have error checking and error reporting facilities.

}

(*

version 0.02 of test program created on 6 march 2025 by Skybuck Flying/Harald Houppermans

Updating test code to cuda framework version 0.23

+ Renamed variables with prefix to prefix:
Renamed MaxThread to MaxBlock
Renamed MaxBlock to MaxGrid

^ Related to kernel launch parameters.

+ Re-compiled the helloworld.cu to a 64 bit version.

It's necessary to re-compile the *.cu files as follows:

One for the windows 32 bit platform.
One for the windows 64 bit platform.

The cause of it seems to be primarily:
This is because the address size of pointers changes from 32 bit to 64 bit.

Trying to launch a 32 bit kernel, from 64 bit windows platform will lead to launch
errors or copy errors and also vica versa: launch a 64 bit kernel from a 32
bit windows platform.

nvidia cuda toolkit 12.6 was used to re-compile helloworld to a 64 bit version.

Both files are now stored and called:
CUDA\HelloWorld_32bit.ptx
CUDA\HelloWorld_64bit.ptx

The 32 bit version was compiled long ago, I keep it for now to test
nvidia driver api/cuda compatibility with older ptx code, for now it seems
to work, even on my new (Asus) RTX 4070 Ti graphics card with 12 GB VRAM ! =D

helloworld.cu contents are
(notice the extern C trick to prevent kernel name from being mangled):

// adding extern "C" prevents name mangling of the global
extern "C"
{

	__global__ void HelloWorld(char *a, int *b)
	{
		a[threadIdx.x] += b[threadIdx.x];
	}

}

*)

uses
  SysUtils,
  Windows,
  unit_cuda_driver_api_version_016,
  unit_cuda_driver_api_error_messages_version_016,
  unit_cuda_driver_api_open_gl_interoperability_version_016,
  unit_TCudaDriverLibrary_version_023,
  unit_TCudaDriverDevice_version_023,
  unit_TCudaDriverVersionManagement_version_023,
  unit_TCudaDriverDeviceManagement_version_023,
  unit_TCudaDriverContext_version_023,
  unit_TCudaDriverModule_version_023,
  unit_TCudaDriverKernel_version_023,
  unit_TCudaDriverMemoryManagement_version_023,
  unit_TCudaDriverArray_version_023,
  unit_TCudaDriverStream_version_023,
  unit_TCudaUnifiedAddressing_version_023,
  unit_TCudaDriverEvent_version_023,
  unit_TKernelLaunchParameters_version_023;

procedure Main;
var
//	mCudaFramework : TCudaFramework;

	mCudaDriverLibrary : TCudaDriverLibrary;
	mCudaDriverVersionManagement : TCudaDriverVersionManagement;
	mCudaDriverDeviceManagement : TCudaDriverDeviceManagement;
	vDeviceIndex : integer;

	mCudaDriverContext : TCudaDriverContext; // reference only for easy usage.

	mCudaDriverModule : TCudaDriverModule;

	mCudaDriverMemoryManagement : TCudaDriverMemoryManagement;

	mCudaMemoryA : TCudaMemoryPointer;
	mCudaMemoryB : TCudaMemoryPointer;

	mHostMemoryA : array[0..15] of AnsiChar;
	mHostMemoryB : array[0..15] of integer;

	mKernelLaunchParameters : TKernelLaunchParameters;

//	char a[N] = "Hello \0\0\0\0\0\0";
//	int b[N] = {15, 10, 6, 0, -11, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};

begin
	writeln('Test program 0.02 for cuda 4.0 driver api (0.16) and cuda framework (0.23)');
	writeln('version 0.20 created on 3 june 2012 by Skybuck Flying');
	writeln('Delphi XE2, Release, 32-bit Windows');
	writeln('(work in progress)');
	writeln('program started');

	mHostMemoryA[00] := 'H';
	mHostMemoryA[01] := 'e';
	mHostMemoryA[02] := 'l';
	mHostMemoryA[03] := 'l';
	mHostMemoryA[04] := 'o';
	mHostMemoryA[05] := ' ';
	mHostMemoryA[06] := AnsiChar(0);
	mHostMemoryA[07] := AnsiChar(0);
	mHostMemoryA[08] := AnsiChar(0);
	mHostMemoryA[09] := AnsiChar(0);
	mHostMemoryA[10] := AnsiChar(0);
	mHostMemoryA[11] := AnsiChar(0);
	mHostMemoryA[12] := AnsiChar(0);
	mHostMemoryA[13] := AnsiChar(0);
	mHostMemoryA[14] := AnsiChar(0);
	mHostMemoryA[15] := AnsiChar(0);

	mHostMemoryB[00] :=  15;
	mHostMemoryB[01] :=  10;
	mHostMemoryB[02] :=   6;
	mHostMemoryB[03] :=   0;
	mHostMemoryB[04] := -11;
	mHostMemoryB[05] :=   1;
	mHostMemoryB[06] :=   0;
	mHostMemoryB[07] :=   0;
	mHostMemoryB[08] :=   0;
	mHostMemoryB[09] :=   0;
	mHostMemoryB[10] :=   0;
	mHostMemoryB[11] :=   0;
	mHostMemoryB[12] :=   0;
	mHostMemoryB[13] :=   0;
	mHostMemoryB[14] :=   0;
	mHostMemoryB[15] :=   0;

	// but this is not really what I want... I just want a dependency chain... this is a bit weird to do it like this so i dont like it
	// to much dependency on that class ;) so gonna scratch this idea for now I think... though setting parameters in future could
	// be nice... maybe it's overkill... let's wait with it until the need arises otherwise it's over architectured ?! ;) :)
//	mCudaFramework := TCudaFramework.Create;

	// specifieing a framework is optional
	mCudaDriverLibrary := TCudaDriverLibrary.Create;
//	mCudaDriverLibrary.Flags := 0;
//	mCudaDriverLibrary.Initialize;

	mCudaDriverVersionManagement := TCudaDriverVersionManagement.Create;
//	mCudaDriverVersionManagement.GetVersion;

	mCudaDriverDeviceManagement := TCudaDriverDeviceManagement.Create;
//	mCudaDriverDeviceManagement.GetDeviceCount;

	mCudaDriverModule := TCudaDriverModule.Create;

	mCudaDriverMemoryManagement := TCudaDriverMemoryManagement.Create;


	// I could just do it here after all the setup ;)
	// cool ;)
//	mCudaDriverModule.AddDependencies;

	// determine object dependencies or so...

	// or could do it from time to time ;)
	if mCudaDriverLibrary.AddAPIDependencies then
	begin
		writeln('mCudaDriverLibrary.AddAPIDependencies successfull.');
		writeln('mCudaDriverLibrary.MinimumAPIVersion: ', mCudaDriverLibrary.LocalMinimumAPIVersion );

		mCudaDriverLibrary.Flags := 0;
		mCudaDriverLibrary.Initialize;
		if mCudaDriverLibrary.Initialized then
		begin
			writeln('mCudaDriverLibrary.Initialized true.');

			if mCudaDriverVersionManagement.AddAPIDependencies then
			begin
				writeln('mCudaDriverVersionManagement.AddAPIDependencies successfull.');
				writeln('mCudaDriverVersionManagement.MinimumAPIVersion: ', mCudaDriverVersionManagement.LocalMinimumAPIVersion );

				if mCudaDriverVersionManagement.GetVersion then
				begin
					writeln('mCudaDriverVersionManagement.GetVersion successfull.');
					writeln('mCudaDriverVersionManagement.Version: ', mCudaDriverVersionManagement.Version );

					if mCudaDriverDeviceManagement.AddAPIDependencies then
					begin
						writeln('mCudaDriverDeviceManagement.AddAPIDependencies successfull.');
						writeln('mCudaDriverDeviceManagement.MinimumAPIVersion: ', mCudaDriverDeviceManagement.LocalMinimumAPIVersion );

						if mCudaDriverDeviceManagement.LocalMinimumAPIVersion <= mCudaDriverVersionManagement.Version then
						begin
							writeln('mCudaDriverDeviceManagement.MinimumAPIVersion(',mCudaDriverDeviceManagement.LocalMinimumAPIVersion,') <= mCudaDriverVersionManagement.Version(',mCudaDriverVersionManagement.Version,') PASSED');

							if mCudaDriverDeviceManagement.GetDeviceCount then
							begin
								writeln('mCudaDriverDeviceManagement.GetDeviceCount successfull.');
								writeln('mCudaDriverDeviceManagement.DeviceCount: ', mCudaDriverDeviceManagement.DeviceCount );

								if mCudaDriverDeviceManagement.DeviceCount > 0 then
								begin
									for vDeviceIndex := 0 to mCudaDriverDeviceManagement.DeviceCount-1 do
									begin
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Number: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Number );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Handle: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Handle );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Name: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Name );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].ComputeCapability.Major: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].ComputeCapability.Major );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].ComputeCapability.Minor: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].ComputeCapability.Minor );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].MemorySize: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].MemorySize );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxThreadsPerBlock: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxThreadsPerBlock );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxBlockDimension[0]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxBlockDimension[0] );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxBlockDimension[1]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxBlockDimension[1] );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxBlockDimension[2]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxBlockDimension[2] );

										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxGridDimension[0]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxGridDimension[0] );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxGridDimension[1]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxGridDimension[1] );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxGridDimension[2]: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxGridDimension[2] );

										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxSharedMemoryPerBlock: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxSharedMemoryPerBlock );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxConstantMemory: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxConstantMemory );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.WarpSize: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.WarpSize );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxMemoryPitch: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxMemoryPitch );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.MaxRegistersPerBlock: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.MaxRegistersPerBlock );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.ClockFrequency: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.ClockFrequency );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Properties.TextureAlignment: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Properties.TextureAlignment );

										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxThreadsPerBlock: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxThreadsPerBlock );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxBlockDimensionX: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxBlockDimensionX );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxBlockDimensionY: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxBlockDimensionY );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxBlockDimensionZ: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxBlockDimensionZ );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxGridDimensionX: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxGridDimensionX );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxGridDimensionY: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxGridDimensionY );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxGridDimensionZ: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxGridDimensionZ );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxSharedMemoryForBlocksPerMultiProcessor: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxSharedMemoryForBlocksPerMultiProcessor );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxConstantMemory: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxConstantMemory );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxWarpSize: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxWarpSize );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxMemoryPitch: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxMemoryPitch );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxRegistersForBlocksPerMultiProcessor: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxRegistersForBlocksPerMultiProcessor );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.ClockFrequency: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.ClockFrequency );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.TextureAlignment: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.TextureAlignment );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MemoryCopyAndKernelExecutionOverlap: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MemoryCopyAndKernelExecutionOverlap );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MultiProcessorCount: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MultiProcessorCount );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.RunTimeLimitForKernels: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.RunTimeLimitForKernels );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.IntegratedWithHostMemory: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.IntegratedWithHostMemory );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.CanMapHostMemoryIntoCudaAddressSpace: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.CanMapHostMemoryIntoCudaAddressSpace );

										write( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.ComputeMode: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.ComputeMode );
										case mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.ComputeMode of
											0 :	writeln(' (DEFAULT/UNRESTRICTED)');
											1 : writeln(' (EXCLUSIVE/ONLY ONE CUDA CONTEXT AT A TIME');
											2 : writeln(' (PROHIBITED/CANNOT CREATE NEW CUDA CONTEXT');
											3 : writeln(' (EXCLUSIVE_PROCESS/ONLY ONE CUDA CONTEXT PER PROCESS');
										else
											writeln;
										end;

										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture1DWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture1DWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DHeight: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DHeight );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture3DWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture3DWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture3DHeight: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture3DHeight );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture3DDepth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture3DDepth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DLayeredWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DLayeredWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DLayeredHeight: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DLayeredHeight );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DLayeredLayers: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DLayeredLayers );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DArrayWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DArrayWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DArrayHeight: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DArrayHeight );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture2DArraySlices: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture2DArraySlices );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.SurfaceAlignment: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.SurfaceAlignment );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.ConcurrentKernels: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.ConcurrentKernels );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.ErrorCorrectingCodesEnabled: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.ErrorCorrectingCodesEnabled );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.PCIBusID: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.PCIBusID );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.PCIDeviceID: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.PCIDeviceID );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.UsingTCCDriver: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.UsingTCCDriver );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MemoryClockFrequency: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MemoryClockFrequency );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.GlobalMemoryBusWidthInBits: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.GlobalMemoryBusWidthInBits );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.Level2CacheSize: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.Level2CacheSize );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxResidentThreadsPerMultiProcessor: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxResidentThreadsPerMultiProcessor );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.AsynchronousEngineCount: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.AsynchronousEngineCount );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.UnifiedAddressing: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.UnifiedAddressing );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture1DLayeredWidth: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture1DLayeredWidth );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.MaxTexture1DLayeredLayers: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.MaxTexture1DLayeredLayers );
										writeln( 'mCudaDriverDeviceManagement.Device[',vDeviceIndex,'].Attributes.PCIDomainID: ', mCudaDriverDeviceManagement.Device[vDeviceIndex].Attributes.PCIDomainID );

										// create one context per device
										mCudaDriverDeviceManagement.Device[vDeviceIndex].ContextCount := 1;
									end;

									// open device [0].context[0]
									vDeviceIndex := 0;
									mCudaDriverContext := mCudaDriverDeviceManagement.Device[vDeviceIndex].Context[0];
									if mCudaDriverContext.Open( CudaDriverContextSchedulingAutomatic, mCudaDriverDeviceManagement.Device[0] ) then
									begin
										writeln( 'mCudaDriverContext.Open( CudaDriverContextSchedulingAutomatic, mCudaDriverDeviceManagement.Device[0] ) successfull.');

										if mCudaDriverDeviceManagement.Device[vDeviceIndex].Context[0].Enter then
										begin
											writeln('mCudaDriverContext.Enter successfull.');

											writeln( 'mCudaDriverContext.APIVersion: ', mCudaDriverContext.APIVersion );

											writeln( 'mCudaDriverContext.Handle: ', longword(mCudaDriverContext.Handle) );
											writeln( 'mCudaDriverContext.IsOpen: ', mCudaDriverContext.IsOpen );
											writeln( 'mCudaDriverContext.IsCurrent: ', mCudaDriverContext.IsCurrent );
											writeln( 'mCudaDriverContext.IsSameDevice: ', mCudaDriverContext.IsSameDevice );

											writeln( 'mCudaDriverContext.CachePreference: ', Ord(mCudaDriverContext.CachePreference) );

											writeln('assignment test:');
											writeln('mCudaDriverContext.CachePreference := CudaDriverContextCachePreferenceLargerSharedMemorySmallerL1Cache(1)');
											mCudaDriverContext.CachePreference := CudaDriverContextCachePreferenceLargerSharedMemorySmallerL1Cache;

											writeln( 'mCudaDriverContext.CachePreference: ', Ord(mCudaDriverContext.CachePreference) );

											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize]  );
											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize]  );
											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize]  );

											writeln('assignment test:');
											writeln('mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize] := 10100100');
											writeln('mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize] := 20100100');
											writeln('mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize] := 30100100');

											mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize] := 10100100;
											mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize] := 20100100;
											mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize] := 30100100;

											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitStackSize]  );
											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitPrintfFifoSize]  );
											writeln( 'mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize]: ', mCudaDriverContext.ResourceLimit[CudaDriverContextResourceLimitMallocHeapSize]  );

//											if mCudaDriverModule.LoadFile( 'R:\Delphi\Units\GPU\CUDA\Framework\version 0.18 use driver api version 0.12\Test program\version 0.01\Cuda\HelloWorld.ptx' ) then
//											if mCudaDriverModule.LoadFile( 'HelloWorld.ptx' ) then

											// Platform Specific Code:
											{$IFDEF WIN32}
											if mCudaDriverModule.LoadFile( '..\..\CUDA\HelloWorld_32bit.ptx' ) then
											{$ELSEIF WIN64}
											if mCudaDriverModule.LoadFile( '..\..\CUDA\HelloWorld_64bit.ptx' ) then
											{$ELSE}
											ERROR: Unknown/unsupported platform
											{$ENDIF}
											begin
//												writeln('mCudaDriverModule.LoadFile( ''R:\Delphi\Units\GPU\CUDA\Framework\version 0.18 use driver api version 0.12\Test program\version 0.01\Cuda\HelloWorld.ptx'', mCudaDriverContext ) successfull.');
												writeln('mCudaDriverModule.LoadFile( ''HelloWorld.ptx'', mCudaDriverContext ) successfull.');

												mCudaDriverModule.KernelCount := 1;
												mKernelLaunchParameters := mCudaDriverModule.Kernel[0].Parameters;

												if mCudaDriverModule.Kernel[0].SetName
												(
													mCudaDriverDeviceManagement.Device[vDeviceIndex],
													mCudaDriverModule,
													'HelloWorld'
												) then
												begin
													writeln( 'mCudaDriverModule.Kernel[0].SetName( ..., ..., ''HelloWorld'') successfull.');
												end else
												begin
													writeln( 'mCudaDriverModule.Kernel[0].SetName( ..., ..., ''HelloWorld'') failed.');
													if mCudaDriverModule.Kernel[0].IsCudaError then
													begin
														writeln('mCudaDriverModule.Kernel[0].CudaErrorCode: ', Ord(mCudaDriverModule.Kernel[0].CudaErrorCode) );
														writeln('mCudaDriverModule.Kernel[0].CudaErrorString: ', mCudaDriverModule.Kernel[0].CudaErrorString );
														writeln('mCudaDriverModule.Kernel[0].CudaErrorDescription: ', mCudaDriverModule.Kernel[0].CudaErrorDescription );
													end;
												end;

												if mCudaDriverModule.Kernel[0].GetAttributes then
												begin
													writeln('mCudaDriverModule.Kernel[0].GetAttributes successfull.');

													writeln('mCudaDriverModule.Kernel[0].Attributes.MaxThreadsPerBlock: ', mCudaDriverModule.Kernel[0].Attributes.MaxThreadsPerBlock );
													writeln('mCudaDriverModule.Kernel[0].Attributes.SharedMemoryPerBlock: ', mCudaDriverModule.Kernel[0].Attributes.SharedMemoryPerBlock );
													writeln('mCudaDriverModule.Kernel[0].Attributes.ConstantMemoryPerBlock: ', mCudaDriverModule.Kernel[0].Attributes.ConstantMemoryPerBlock );
													writeln('mCudaDriverModule.Kernel[0].Attributes.LocalMemoryPerThread: ', mCudaDriverModule.Kernel[0].Attributes.LocalMemoryPerThread );
													writeln('mCudaDriverModule.Kernel[0].Attributes.RegistersPerThread: ', mCudaDriverModule.Kernel[0].Attributes.RegistersPerThread );
													writeln('mCudaDriverModule.Kernel[0].Attributes.PTXversion.Value: ', mCudaDriverModule.Kernel[0].Attributes.PTXversion.Value );
													writeln('mCudaDriverModule.Kernel[0].Attributes.PTXversion.Major: ', mCudaDriverModule.Kernel[0].Attributes.PTXversion.Major );
													writeln('mCudaDriverModule.Kernel[0].Attributes.PTXversion.Minor: ', mCudaDriverModule.Kernel[0].Attributes.PTXversion.Minor );
													writeln('mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Value: ', mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Value );
													writeln('mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Major: ', mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Major );
													writeln('mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Minor: ', mCudaDriverModule.Kernel[0].Attributes.BinaryVersion.Minor );

													if mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryA, 16 ) then
													begin
														writeln( 'mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryA, 16 ) successfull.');

														if mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryB, 64 ) then
														begin
															writeln( 'mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryB, 64 ) successfull.');

															if mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryA, @mHostMemoryA[0], 16 ) then
															begin
																writeln('mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryA, @mHostMemoryA[0], 16 ) successfull.');

																if mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryB, @mHostMemoryB[0], 64 ) then
																begin
																	writeln('mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryB, @mHostMemoryB[0], 64 ) successfull.');

																	writeln('HostMemoryA: ', mHostMemoryA );

																	mKernelLaunchParameters.ProblemSize := 16;

																	mKernelLaunchParameters.MaxThreadsPerBlock := mCudaDriverModule.Kernel[0].Attributes.MaxThreadsPerBlock;
																	mKernelLaunchParameters.ComputeCapabilityMajor := mCudaDriverDeviceManagement.Device[0].ComputeCapability.Major;
																	mKernelLaunchParameters.ComputeCapabilityMinor := mCudaDriverDeviceManagement.Device[0].ComputeCapability.Minor;

																	mKernelLaunchParameters.MaxBlockWidth := mCudaDriverDeviceManagement.Device[0].Attributes.MaxBlockDimensionX;
																	mKernelLaunchParameters.MaxBlockHeight := mCudaDriverDeviceManagement.Device[0].Attributes.MaxBlockDimensionY;
																	mKernelLaunchParameters.MaxBlockDepth := mCudaDriverDeviceManagement.Device[0].Attributes.MaxBlockDimensionX;

																	mKernelLaunchParameters.MaxGridWidth := mCudaDriverDeviceManagement.Device[0].Attributes.MaxGridDimensionX;
																	mKernelLaunchParameters.MaxGridHeight := mCudaDriverDeviceManagement.Device[0].Attributes.MaxGridDimensionY;
																	mKernelLaunchParameters.MaxGridDepth := mCudaDriverDeviceManagement.Device[0].Attributes.MaxGridDimensionZ;

																	if mKernelLaunchParameters.CalculateOptimalDimensions then
																	begin
																		writeln('mKernelLaunchParameters.CalculateOptimalDimensions successfull.');
																		writeln;
																		writeln('mKernelLaunchParameters.ProblemSize: ', mKernelLaunchParameters.ProblemSize );
																		writeln('mKernelLaunchParameters.RemainingProblemSize: ', mKernelLaunchParameters.RemainingProblemSize );
																		writeln;
																		writeln('mKernelLaunchParameters.MaxResidentThreadsPerMultiProcessor: ', mKernelLaunchParameters.MaxResidentThreadsPerMultiProcessor );
																		writeln('mKernelLaunchParameters.MaxResidentWarpsPerMultiProcessor: ', mKernelLaunchParameters.MaxResidentWarpsPerMultiProcessor );
																		writeln('mKernelLaunchParameters.MaxResidentBlocksPerMultiProcessor: ', mKernelLaunchParameters.MaxResidentBlocksPerMultiProcessor );
																		writeln;
																		writeln('mKernelLaunchParameters.OptimalThreadsPerBlock: ', mKernelLaunchParameters.OptimalThreadsPerBlock );
																		writeln('mKernelLaunchParameters.OptimalWarpsPerBlock: ', mKernelLaunchParameters.OptimalWarpsPerBlock );
																		writeln;
																		writeln('mKernelLaunchParameters.MaxGridWidth: ', mKernelLaunchParameters.MaxGridWidth );
																		writeln('mKernelLaunchParameters.MaxGridHeight: ', mKernelLaunchParameters.MaxGridHeight );
																		writeln('mKernelLaunchParameters.MaxGridDepth: ', mKernelLaunchParameters.MaxGridDepth );
																		writeln;
																		writeln('mKernelLaunchParameters.GridWidth: ', mKernelLaunchParameters.GridWidth );
																		writeln('mKernelLaunchParameters.GridHeight: ', mKernelLaunchParameters.GridHeight );
																		writeln('mKernelLaunchParameters.GridDepth: ', mKernelLaunchParameters.GridDepth );
																		writeln;
																		writeln('mKernelLaunchParameters.MaxBlockWidth: ', mKernelLaunchParameters.MaxBlockWidth );
																		writeln('mKernelLaunchParameters.MaxBlockHeight: ', mKernelLaunchParameters.MaxBlockHeight );
																		writeln('mKernelLaunchParameters.MaxBlockDepth: ', mKernelLaunchParameters.MaxBlockDepth );
																		writeln;
																		writeln('mKernelLaunchParameters.BlockWidth: ', mKernelLaunchParameters.BlockWidth );
																		writeln('mKernelLaunchParameters.BlockHeight: ', mKernelLaunchParameters.BlockHeight );
																		writeln('mKernelLaunchParameters.BlockDepth: ', mKernelLaunchParameters.BlockDepth );
																		writeln;

																		mCudaDriverModule.Kernel[0].ParameterCount := 2;
																		mCudaDriverModule.Kernel[0].Parameter[0] := @mCudaMemoryA;
																		mCudaDriverModule.Kernel[0].Parameter[1] := @mCudaMemoryB;

																		// launch
																		if mCudaDriverModule.Kernel[0].Launch then
																		begin
																			writeln('mCudaDriverModule.Kernel[0].Launch successfull.');
																		end else
																		begin
																			writeln('mCudaDriverModule.Kernel[0].Launch failed.');
																			if mCudaDriverModule.Kernel[0].IsCudaError then
																			begin
																				writeln('mCudaDriverModule.Kernel[0].CudaErrorCode: ', Ord(mCudaDriverModule.Kernel[0].CudaErrorCode) );
																				writeln('mCudaDriverModule.Kernel[0].CudaErrorString: ', mCudaDriverModule.Kernel[0].CudaErrorString );
																				writeln('mCudaDriverModule.Kernel[0].CudaErrorDescription: ', mCudaDriverModule.Kernel[0].CudaErrorDescription );
																			end;
																		end;

																	end else
																	begin
																		writeln('mKernelLaunchParameters.CalculateOptimalDimensions failed.');
																	end;

																	// copy back ;) :)
																	if mCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( @mHostMemoryA[0], mCudaMemoryA, 16 ) then
																	begin
																		writeln('mCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( @mHostMemoryA[0], mCudaMemoryA, 16 ) successfull.');

																		writeln('HostMemoryA: ', mHostMemoryA );
																	end else
																	begin
																		writeln('mCudaDriverMemoryManagement.CopyMemoryFromDeviceToHostSynchronous( @mHostMemoryA[0], mCudaMemoryA, 16 ) failed.');
																	end;
																end else
																begin
																	writeln('mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryB, @mHostMemoryB[0], 64 ) failed.');
																end;

															end else
															begin
																writeln('mCudaDriverMemoryManagement.CopyMemoryFromHostToDeviceSynchronous( mCudaMemoryA, @mHostMemoryA[0], 16 ) failed.');
															end;

															if mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryB ) then
															begin
																writeln('mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryB ) successfull.');
															end else
															begin
																writeln('mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryB ) failed.');
															end;

														end else
														begin
															writeln( 'mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryB, 64 ) failed.');
														end;

														if mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryA ) then
														begin
															writeln('mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryA ) successfull.');
														end else
														begin
															writeln('mCudaDriverMemoryManagement.FreeMemory( mCudaMemoryA ) failed.');
														end;

													end else
													begin
														writeln( 'mCudaDriverMemoryManagement.AllocateMemory( mCudaMemoryA, 16 ) failed.');
													end;

													if mCudaDriverContext.Leave then
													begin
														writeln('mCudaDriverContext.Leave successfull.')
													end else
													begin
														writeln('mCudaDriverContext.Leave failed.');
														if mCudaDriverContext.IsCudaError then
														begin
															writeln('mCudaDriverContext.CudaErrorCode: ', Ord(mCudaDriverContext.CudaErrorCode) );
															writeln('mCudaDriverContext.CudaErrorString: ', mCudaDriverContext.CudaErrorString );
															writeln('mCudaDriverContext.CudaErrorDescription: ', mCudaDriverContext.CudaErrorDescription );
														end;
													end;

												end else
												begin
													writeln('mCudaDriverModule.Kernel[0].GetAttributes failed.');
													if mCudaDriverModule.Kernel[0].IsCudaError then
													begin
														writeln('mCudaDriverModule.Kernel[0].CudaErrorCode: ', Ord(mCudaDriverModule.Kernel[0].CudaErrorCode) );
														writeln('mCudaDriverModule.Kernel[0].CudaErrorString: ', mCudaDriverModule.Kernel[0].CudaErrorString );
														writeln('mCudaDriverModule.Kernel[0].CudaErrorDescription: ', mCudaDriverModule.Kernel[0].CudaErrorDescription );
													end;
												end;

												if mCudaDriverModule.Unload then
												begin
													writeln('mCudaDriverModule.Unload successfull.');
												end else
												begin
													writeln('mCudaDriverModule.Unload failed.');
													if mCudaDriverModule.IsCudaError then
													begin
														writeln('mCudaDriverModule.CudaErrorCode: ', Ord(mCudaDriverModule.CudaErrorCode) );
														writeln('mCudaDriverModule.CudaErrorString: ', mCudaDriverModule.CudaErrorString );
														writeln('mCudaDriverModule.CudaErrorDescription: ', mCudaDriverModule.CudaErrorDescription );
													end;
												end;

											end else
											begin
//												writeln('mCudaDriverModule.LoadFile( ''R:\Delphi\Units\GPU\CUDA\Framework\version 0.18 use driver api version 0.12\Test program\version 0.01\Cuda\HelloWorld.ptx'', mCudaDriverContext ) failed.');
												writeln('mCudaDriverModule.LoadFile( ''HelloWorld.ptx'', mCudaDriverContext ) failed.');
												if mCudaDriverModule.IsCudaError then
												begin
													writeln('mCudaDriverModule.CudaErrorCode: ', Ord(mCudaDriverModule.CudaErrorCode) );
													writeln('mCudaDriverModule.CudaErrorString: ', mCudaDriverModule.CudaErrorString );
													writeln('mCudaDriverModule.CudaErrorDescription: ', mCudaDriverModule.CudaErrorDescription );
												end;
											end;

										end else
										begin
											writeln('mCudaDriverContext.Enter failed.');
											if mCudaDriverContext.IsCudaError then
											begin
												writeln('mCudaDriverContext.CudaErrorCode: ', Ord(mCudaDriverContext.CudaErrorCode) );
												writeln('mCudaDriverContext.CudaErrorString: ', mCudaDriverContext.CudaErrorString );
												writeln('mCudaDriverContext.CudaErrorDescription: ', mCudaDriverContext.CudaErrorDescription );
											end;
										end;

										if mCudaDriverContext.Close then
										begin
											writeln( 'mCudaDriverContext.Close successfull.');
										end else
										begin
											writeln( 'mCudaDriverContext.Close failed.');
											if mCudaDriverContext.IsCudaError then
											begin
												writeln('mCudaDriverContext.CudaErrorCode: ', Ord(mCudaDriverContext.CudaErrorCode) );
												writeln('mCudaDriverContext.CudaErrorString: ', mCudaDriverContext.CudaErrorString );
												writeln('mCudaDriverContext.CudaErrorDescription: ', mCudaDriverContext.CudaErrorDescription );
											end;
										end;

									end else
									begin
										writeln( 'mCudaDriverContext.Open failed.');
										if mCudaDriverContext.IsCudaError then
										begin
											writeln('mCudaDriverContext.CudaErrorCode: ', Ord(mCudaDriverContext.CudaErrorCode) );
											writeln('mCudaDriverContext.CudaErrorString: ', mCudaDriverContext.CudaErrorString );
											writeln('mCudaDriverContext.CudaErrorDescription: ', mCudaDriverContext.CudaErrorDescription );
										end;
									end;
								end else
								begin
									writeln('NO DEVICES !?!' );
								end;
							end else
							begin
								writeln('mCudaDriverDeviceManagement.GetDeviceCount failed.');
								if mCudaDriverDeviceManagement.IsCudaError then
								begin
									writeln('mCudaDriverDeviceManagement.CudaErrorCode: ', Ord(mCudaDriverDeviceManagement.CudaErrorCode) );
									writeln('mCudaDriverDeviceManagement.CudaErrorString: ', mCudaDriverDeviceManagement.CudaErrorString );
									writeln('mCudaDriverDeviceManagement.CudaErrorDescription: ', mCudaDriverDeviceManagement.CudaErrorDescription );
								end;
							end;
						end else
						begin
							writeln('mCudaDriverDeviceManagement.LocalMinimumAPIVersion(',mCudaDriverDeviceManagement.LocalMinimumAPIVersion,') >= mCudaDriverVersionManagement.Version(',mCudaDriverVersionManagement.Version,') DENIED');
						end;
					end else
					begin
						writeln('mCudaDriverDeviceManagement.AddAPIDependencies failed.');
						if mCudaDriverDeviceManagement.IsCudaError then
						begin
							writeln('mCudaDriverDeviceManagement.CudaErrorCode: ', Ord(mCudaDriverDeviceManagement.CudaErrorCode) );
							writeln('mCudaDriverDeviceManagement.CudaErrorString: ', mCudaDriverDeviceManagement.CudaErrorString );
							writeln('mCudaDriverDeviceManagement.CudaErrorDescription: ', mCudaDriverDeviceManagement.CudaErrorDescription );
						end;
					end;
				end else
				begin
					writeln( 'mCudaDriverVersionManagement.GetVersion failed.');
					if mCudaDriverVersionManagement.IsCudaError then
					begin
						writeln('mCudaDriverVersionManagement.CudaErrorCode: ', Ord(mCudaDriverVersionManagement.CudaErrorCode) );
						writeln('mCudaDriverVersionManagement.CudaErrorString: ', mCudaDriverVersionManagement.CudaErrorString );
						writeln('mCudaDriverVersionManagement.CudaErrorDescription: ', mCudaDriverVersionManagement.CudaErrorDescription );
					end;
				end;

			end else
			begin
				writeln('mCudaDriverVersionManagement.AddAPIDependencies failed.');
				if mCudaDriverVersionManagement.IsCudaError then
				begin
					writeln('mCudaDriverVersionManagement.CudaErrorCode: ', Ord(mCudaDriverVersionManagement.CudaErrorCode) );
					writeln('mCudaDriverVersionManagement.CudaErrorString: ', mCudaDriverVersionManagement.CudaErrorString );
					writeln('mCudaDriverVersionManagement.CudaErrorDescription: ', mCudaDriverVersionManagement.CudaErrorDescription );
				end;
			end;

		end else
		begin
			writeln('mCudaDriverLibrary.Initialized false.');
			if mCudaDriverLibrary.IsCudaError then
			begin
				writeln('mCudaDriverLibrary.CudaErrorCode: ', Ord(mCudaDriverLibrary.CudaErrorCode) );
				writeln('mCudaDriverLibrary.CudaErrorString: ', mCudaDriverLibrary.CudaErrorString );
				writeln('mCudaDriverLibrary.CudaErrorDescription: ', mCudaDriverLibrary.CudaErrorDescription );
			end;
		end;

	end else
	begin
		writeln('mCudaDriverLibrary.AddAPIDependencies failed.');
		if mCudaDriverLibrary.IsCudaError then
		begin
			writeln('mCudaDriverLibrary.CudaErrorCode: ', Ord(mCudaDriverLibrary.CudaErrorCode) );
			writeln('mCudaDriverLibrary.CudaErrorString: ', mCudaDriverLibrary.CudaErrorString );
			writeln('mCudaDriverLibrary.CudaErrorDescription: ', mCudaDriverLibrary.CudaErrorDescription );
		end;
	end;

	mCudaDriverMemoryManagement.Free;

	mCudaDriverModule.Free;

	mCudaDriverDeviceManagement.Free;

	mCudaDriverVersionManagement.Free;

	mCudaDriverLibrary.Free;


	writeln('program finished');
end;

begin
	try
		Main;
	except
		on E: Exception do
			Writeln(E.ClassName, ': ', E.Message);
	end;

	if ParamCount = 0 then
	begin
		ReadLn;
	end;
end.
