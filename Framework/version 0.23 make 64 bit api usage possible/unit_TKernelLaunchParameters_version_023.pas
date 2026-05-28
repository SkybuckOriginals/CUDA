unit unit_TKernelLaunchParameters_version_023;

{

TKernalLaunchParameters

version 21 june 2011 by Skybuck Flying.

This unit/class and algorithm was invented by me on this date above.

This class/unit could be integrated with the TCudaDriverKernel.

However I don't want to cloud that unit yet... and I don't know
yet if I am going to like this unit but the chance that I will
is high.

Also it could always be delegated or passes to it or even
parameters used seperately so not really a big deal
to keep it seperate... this way everything stays nice and cleanly
seperated ! ;) :)

This unit is also of a somewhat more generic nature and not tight into
the driver... it doesn't need the driver api... so it make
sense to not put TCudaDriver in front of it's name...
just to illustrate that somewhat ! ;) :)

This makese the code/algorithm also nicely re-useable so it hopefully
doesn't get lost in the test programs/examples or so ! ;) =D

And I could even sell this code to the interested or maybe even make
a dll for them ! ;) =D but that's probably easily reverse engineerable
if it's just this... unless it's code in script pascal byte code ! ;) =D
But then that would make it a little bit slow... not so nice ! ;) =D

}

{

version 0.17 created on 21 july 2011 by Skybuck Flying

CalculateOptimalDimensions has been optimized for a single multi processor.

}

{

version 0.22 ccreated on 6 february 2015 by Skybuck Flying

+ ProblemSize and RemainingProblemSize increased to int64.
+ DivMod64 added.
+ Compute capability 5.x added.
-

}

interface

type
	TKernelLaunchParameters = class
	private

	protected
		mProblemSize : int64;

		mRemainingProblemSize : int64;

		// should be set to max threads per block device limitation.
		mMaxThreadsPerBlock : int64;

		// should be set to device compute capability
		mComputeCapabilityMajor : int64;
		mComputeCapabilityMinor : int64;

		// these will be set by determine capabilities.
		// should be set to max resident threads per multi processor.
		mMaxResidentThreadsPerMultiProcessor : int64;

		// should be set to max resident warps per multi processor.
		mMaxResidentWarpsPerMultiProcessor : int64;

		// should be set to max resident block per multi processor.
		mMaxResidentBlocksPerMultiProcessor : int64;

		// these can be set to constrain the optimal solution.
		mMaxBlockWidth : int64;
		mMaxBlockHeight : int64;
		mMaxBlockDepth : int64;

		// optimal threads per block
		mOptimalThreadsPerBlock : int64;
		mOptimalWarpsPerBlock : int64;

		// special case for just one block:
		mBlockWidth : int64;
		mBlockHeight : int64;
		mBlockDepth : int64;

		// these should be set to device max block/grid dimensions or less
		mMaxGridWidth : int64;
		mMaxGridHeight : int64;
		mMaxGridDepth : int64;

		mGridWidth : int64;
		mGridHeight : int64;
		mGridDepth : int64;

		// the ammount of problems which ultimately gets send to the gpu
		// gpu/kernel is responsible for cutting it down to just number
		// of elements that it wants inside the kernel.
		// so this is number of threads spawned ! ;)
		mProblemVolume : int64;

		procedure DetermineCapabilities;

	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function CalculateOptimalDimensions : boolean;

		property ProblemSize : int64 read mProblemSize write mProblemSize;

		// this property truely indicates what the remaining problem size is, so problem size - solved problem size.
		property RemainingProblemSize : int64 read mRemainingProblemSize write mRemainingProblemSize;

		// should be set to max threads per block device limitation.
		property MaxThreadsPerBlock : int64 read mMaxThreadsPerBlock write mMaxThreadsPerBlock;

		// should be set to device compute capability
		property ComputeCapabilityMajor : int64 read mComputeCapabilityMajor write mComputeCapabilityMajor;
		property ComputeCapabilityMinor : int64 read mComputeCapabilityMinor write mComputeCapabilityMinor;

		/// all of these will be determined, all that user needs to do is set compute capability ;)
		// should be set to max resident threads per multi processor.
		property MaxResidentThreadsPerMultiProcessor : int64 read mMaxResidentThreadsPerMultiProcessor write mMaxResidentThreadsPerMultiProcessor;

		// should be set to max resident warps per multi processor.
		property MaxResidentWarpsPerMultiProcessor : int64 read mMaxResidentWarpsPerMultiProcessor write mMaxResidentWarpsPerMultiProcessor;

		// should be set to max resident blocks per multi processor.
		property MaxResidentBlocksPerMultiProcessor : int64 read mMaxResidentBlocksPerMultiProcessor write mMaxResidentBlocksPerMultiProcessor;

		// will be calculated, but do not use these in kernels, instead use the calculated thread and block variables below, they are more constrained to the problem size.
		property OptimalThreadsPerBlock : int64 read mOptimalThreadsPerblock write mOptimalThreadsPerblock;
		property OptimalWarpsPerBlock : int64 read mOptimalWarpsPerBlock write mOptimalWarpsPerBlock;

		// these can be set to constrain the optimal solution.
		// these will be adjusted if necessary.
		property MaxBlockWidth : int64 read mMaxBlockWidth write mMaxBlockWidth;
		property MaxBlockHeight : int64 read mMaxBlockHeight write mMaxBlockHeight;
		property MaxBlockDepth : int64 read mMaxBlockDepth write mMaxBlockDepth;

		// these should be set to device max block/grid dimensions or less
		property MaxGridWidth : int64 read mMaxGridWidth write mMaxGridWidth;
		property MaxGridHeight : int64 read mMaxGridHeight write mMaxGridHeight;
		property MaxGridDepth : int64 read mMaxGridDepth write mMaxGridDepth;

		// these are the calculated optimal dimensions.
		property BlockWidth : int64 read mBlockWidth write mBlockWidth;
		property BlockHeight : int64 read mBlockHeight write mBlockHeight;
		property BlockDepth : int64 read mBlockDepth write mBlockDepth;

		property GridWidth : int64 read mGridWidth write mGridWidth;
		property GridHeight : int64 read mGridHeight write mGridHeight;
		property GridDepth : int64 read mGridDepth write mGridDepth;

		// this is the calculated problem volume (also number of threads spawned usually).
		property ProblemVolume : int64 read mProblemVolume write mProblemVolume;
	end;

implementation

constructor TKernelLaunchParameters.Create;
begin
	inherited Create;

	Reset;
end;

destructor TKernelLaunchParameters.Destroy;
begin

	inherited Destroy;
end;

procedure TKernelLaunchParameters.Reset;
begin
	mProblemSize := 0;
	mRemainingProblemSize := 0;

	// should be set to max threads per block device limitation.
	mMaxThreadsPerBlock := 0;

	// constraints, can either be device or user constrained:
	mMaxBlockWidth := 0;
	mMaxBlockHeight := 0;
	mMaxBlockDepth := 0;

	mMaxGridWidth := 0;
	mMaxGridHeight := 0;
	mMaxGridDepth := 0;

	// optimal/calculated/output solution variables:
	mBlockWidth := 0;
	mBlockHeight := 0;
	mBlockDepth := 0;

	mGridWidth := 0;
	mGridHeight := 0;
	mGridDepth := 0;
end;

{
function ToInt64( ParaValue : integer ) : int64; inline;
begin
	result := ParaValue;
end;
}

// version 0.01 fokked.
(*

function TKernelLaunchParameters.CalculateOptimalDimensions : boolean;
begin
	result := false;

	// there should be at least 1 problem ! ;) :)
	if mProblemSize < 1 then exit;

{
	// Problem distribution code  (by Skybuck Flying yours truely ! ;) :))
	mProblemSize := ... whatever big you want...;

	// Thread dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
	mMaxThreadsPerBlock := ... must be set to max thread per block device limitation ...;

	// problem dimension spread/distribution code
	mMaxBlockWidth := ... whatever you want...;
	mMaxBlockHeight := ... whatever you want...;
	mMaxBlockDepth := ... whatever you want...;
}

	// there should be at least 1 thread and 1 block dimension
	if mMaxBlockWidth < 1 then exit;
	if mMaxBlockHeight < 1 then exit;
	if mMaxBlockDepth < 1 then exit;

	if mMaxGridWidth < 1 then exit;
	if mMaxGridHeight < 1 then exit;
	if mMaxGridDepth < 1 then exit;

	mMaxThreadArea := ToInt64(mMaxBlockWidth) * ToInt64(mMaxBlockHeight);
	mMaxThreadVolume := ToInt64(mMaxBlockDepth) * mMaxThreadArea; // should be set to max threads per block which device allows.

	// thread dimensions must be constrained to mMaxThreadsPerBlock
	if mMaxBlockWidth > mMaxThreadsPerBlock then
	begin
		// width is already constrained so set the rest to 1 and such.
		mMaxBlockWidth := mMaxThreadsPerBlock;
		mMaxBlockHeight := 1;
		mMaxBlockDepth := 1;
		mMaxThreadArea := mMaxBlockWidth;
		mMaxThreadVolume := mMaxThreadsPerBlock;
	end;

	if mMaxBlockHeight > mMaxThreadsPerBlock then
	begin
		// height is already constrained so set the rest to 1.
		mMaxBlockHeight := mMaxThreadsPerBlock;
		mMaxBlockWidth := 1;
		mMaxBlockDepth := 1;
		mMaxThreadArea := mMaxThreadArea;
		mMaxThreadVolume := mMaxThreadsPerBlock;
	end;

	if mMaxBlockDepth > mMaxThreadsPerBlock then
	begin
		// depth is already constrained so set the rest to 1.
		mMaxBlockDepth := mMaxThreadsPerBlock;
		mMaxBlockWidth := 1;
		mMaxBlockHeight := 1;
		mMaxThreadArea := 1;
		mMaxThreadVolume := mMaxThreadsPerBlock;
	end;

	if mMaxThreadArea > mMaxThreadsPerBlock then
	begin

		// how to actually adjust thread width and thread height leave that up to the rest of the code
		// just make sure thread area doesn't exceed the max thread per block limit
		mMaxThreadArea := mMaxThreadsPerBlock;

{
		// area is too large adjust the height so the area fits.
		mMaxBlockHeight := mMaxThreadsPerBlock div mMaxBlockWidth;

		// constraint the rest too
		mMaxBlockDepth := 1;
		mMaxThreadArea := ToInt64(mMaxBlockHeight) * mMaxBlockWidth;
		mMaxThreadVolume := mMaxThreadArea;
}
		// another more symetrical configuration would have been better
		// but let's respect what the user is trying to do for now ;)
	end;

	if mMaxThreadVolume > mMaxThreadsPerBlock then
	begin
		// how to actually adjust thread width and thread height and thread depth leave that up to the rest of the code
		// just make sure thread volume doesn't exceed the max thread per block limit
		mMaxThreadVolume := mMaxThreadsPerBlock;

{
		// volume is too large adjust the depth so the volume fits.
		mMaxBlockDepth := mMaxThreadsPerBlock div mMaxThreadArea;
		mMaxThreadVolume := ToInt64(mMaxBlockDepth) * mMaxThreadArea;
}
		// another more symetrical configuration would have been better
		// but let's respect what the user is trying to do for now ;)
	end;

	// for now assume these are the thread dimensions that will be used, especially
	// if more blocks exist ;)
	mThreadCount := mMaxThreadVolume;
	mBlockWidth := mMaxBlockWidth;
	mBlockHeight := mMaxBlockHeight;
	mBlockDepth := mMaxBlockDepth;
	mThreadArea := mMaxThreadArea;
	mThreadVolume := mMaxThreadVolume;

	mBlockCount := mProblemSize div mMaxThreadVolume;
	// otherwise we can continue and solve the problem size with enough blocks ;)
	mRemainingProblemSize := mProblemSize mod mMaxThreadVolume;

	if mRemainingProblemSize > 0 then
	begin
		// we need one more block for the partial block
		mBlockCount := mBlockCount + 1;
	end;

	// Block dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
{
	mMaxGridWidth := ... should be set to device max block width or less...;
	mMaxGridHeight := ... should be set to device max block height or less ...;
	mMaxGridDepth := ... should be set to device max block depth or less...;
}

	mMaxBlockArea := ToInt64(mMaxGridWidth) * ToInt64(mMaxGridHeight);
	mMaxBlockVolume := ToInt64(mMaxGridDepth) * mMaxBlockArea;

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
			mProblemVolume := mMaxBlockVolume * mMaxThreadVolume;

			// subtract it from the problem size and store it in remaining problem size.
			mRemainingProblemSize := mProblemSize - mProblemVolume;

			// adjust problem size to what we can handle
			mProblemSize := mProblemVolume;

			// adjust block count to what we can handle
			mBlockCount := mMaxBlockVolume;
			mBlocksRemaining := 0;
		end else
		begin
			// we cannot solve the problem entirely in one go,
			// partial solving is not enabled, and thus we must abort
			// give a warning message
	//		abort/return/exit;
			exit;
		end;
	end;


	// block dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
	mGridDepth := mBlockCount div mMaxBlockArea;
	mBlocksRemaining := mBlockCount mod mMaxBlockArea;

	// see if the problem size is so big that we need 3d.
	// if we could divide at least once by mMaxBlockArea then this locks Width and Height.
	if mGridDepth >= 1 then
	begin
		mGridWidth := mMaxGridWidth;
		mGridHeight := mMaxGridHeight;

		// if any blocks remaining then we need one more depth
		if mBlocksRemaining > 0 then
		begin
			mGridDepth := mGridDepth + 1; // we need one more depth for the partial remaining plane ;)
		end;
	end else
	begin
		// no depth was possible so set depth to the minimum of 1
		mGridDepth := 1;

		// see if the problem size is so big that we need 2d.
		mGridHeight := mBlocksRemaining div mMaxGridWidth;
		mBlocksRemaining := mBlocksRemaining mod mMaxGridWidth;

		// if we could divide at least once by mMaxGridWidth then this locks Width.
		if (mGridHeight >= 1) then
		begin
			mGridWidth := mMaxGridWidth;

			// if any blocks remaining then we need one more height
			if mBlocksRemaining > 0 then
			begin
				mGridHeight := mGridHeight + 1;
			end;
		end else
		begin
			// no height was possible so set height to the minimum of 1
			mGridHeight := 1;

			// problem is so small it's 1D blocks.
			// this leaves mBlocksRemaining as the width,
			mGridWidth := mBlocksRemaining;
			mBlocksRemaining := 0;
		end;
	end;

	// if block count is just one then constrain MaxThreads further to problem size ! ;)
	if mBlockCount = 1 then
	begin
		mThreadCount := mProblemSize;

		if mThreadCount > mMaxThreadVolume then
		begin
			// the problem size is too big to solve by a single thread volume, possible causes:

			// 1. the problem size is too big.
			// 2. the max thread dimensions are too small.

			// if partial problem solving is enabled then
			if mPartialProblemSolvingEnabled then
			begin
				// calculate the problem volume we can solve
				mProblemVolume := mMaxThreadVolume;

				// subtract it from the problem size and store it in remaining problem size.
				mRemainingProblemSize := mProblemSize - mProblemVolume;

				// adjust problem size to what we can handle
				mProblemSize := mProblemVolume;

				// adjust thread count to what we can handle
				mThreadCount := mMaxBlockVolume;
				mThreadsRemaining := 0;
			end else
			begin
				// we cannot solve the problem entirely in one go,
				// partial solving is not enabled, and thus we must abort
				// give a warning message
		//		abort/return/exit;
				exit;
			end;
		end;

		// Thread dimension/distribution code (by Skybuck Flying yours truely ! ;) :))
		mBlockDepth := mThreadCount div mMaxThreadArea;
		mThreadsRemaining := mThreadCount mod mMaxThreadArea;

		// see if the problem size is so big that we need 3d.
		// if we could divide at least once by mMaxThreadArea then this locks Width and Height.
		if mBlockDepth >= 1 then
		begin
			mBlockWidth := mMaxBlockWidth;
			mBlockHeight := mMaxBlockHeight;

			// if any Threads remaining then we need one more depth
			if mThreadsRemaining > 0 then
			begin
				mBlockDepth := mBlockDepth + 1; // we need one more depth for the partial remaining plane ;)
			end;
		end else
		begin
			// no depth was possible so set depth to the minimum of 1
			mBlockDepth := 1;

			// see if the problem size is so big that we need 2d.
			mBlockHeight := mThreadsRemaining div mMaxBlockWidth;
			mThreadsRemaining := mThreadsRemaining mod mMaxBlockWidth;

			// if we could divide at least once by mMaxBlockWidth then this locks Width.
			if (mBlockHeight >= 1) then
			begin
				mBlockWidth := mMaxBlockWidth;

				// if any Threads remaining then we need one more height
				if mThreadsRemaining > 0 then
				begin
					mBlockHeight := mBlockHeight + 1;
				end;
			end else
			begin
				// no height was possible so set height to the minimum of 1
				mBlockHeight := 1;

				// problem is so small it's 1D Threads.
				// this leaves mThreadsRemaining as the width,
				mBlockWidth := mThreadsRemaining;
				mThreadsRemaining := 0;
			end;
		end;
	end;

	mThreadArea := ToInt64(mBlockWidth) * ToInt64(mBlockHeight);
	mThreadVolume := ToInt64(mBlockDepth) * mThreadArea;

	mBlockArea := ToInt64(mGridWidth) * ToInt64(mGridHeight);
	mBlockVolume := ToInt64(mGridDepth) * mBlockArea;

	mProblemVolume := mBlockVolume * mMaxThreadVolume;

	result := true;
{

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
}

end;

*)

(*

// new algorithme:

// general idea: first constraint the thread size

// use that to calculate blocks needed

// then constraint those further ;)


	// start assumption that problem size is at least 1 so set everything to one ;)
	mBlockWidth := 1;
	mBlockHeight := 1;
	mBlockDepth := 1;

	mGridWidth := 1;
	mGridHeight := 1;
	mGridDepth := 1;

	// first setup thread volume

	// this in itself is already a problem... there are different combinations possible

	// like 32x32x4 or whatever x whatever x whatever... these dimensions are constrained...
	// but the question is... which setup would perform best...
	// this is somewhat of a difficult typical... because it also involves warp size...
	// but perhaps the system will make everything linear anyway...











	mProblemDimension := mProblemSize;

	mBlockWidth := mProblemDimension;

	// constraint 1: max thread width
	if mBlockWidth > mMaxBlockWidth then
	begin
		mBlockWidth := mMaxBlockWidth;
	end;

	// constraint 2: max threads per block
	if mBlockWidth > mMaxThreadsPerBlock then
	begin
		mBlockWidth := mMaxThreadsPerBlock;
	end;

	mProblemDimension := mProblemDimension div mBlockWidth;

	if mProblemDimension > 1 then
	begin
		mBlockHeight := mProblemDimension;

		// constraint 1: max thread height
		if mBlockHeight > mMaxBlockHeight then
		begin
			mBlockHeight := mMaxBlockHeight;
		end;

		// constraint 2: max threads per block
		if (mBlockWidth * mBlockHeight) > mMaxThreadsPerBlock then
		begin
			mBlockHeight := mMaxThreadsPerBlock div mBlockWidth;
		end;

		mProblemDimension := mProblemDimension div mBlockHeight;

		if mProblemDimension > 1 then
		begin
			mBlockDepth := mProblemDimension;

			// constraint 1: max thread height
			if mBlockDepth > mMaxBlockDepth then
			begin
				mBlockDepth := mMaxBlockDepth;
			end;

			// constraint 2: max threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mMaxThreadsPerBlock then
			begin
				mBlockDepth := mMaxThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			mProblemDimension := mProblemDimension div mBlockDepth;

			if mProblemDimension > 1 then
			begin
				mGridWidth := mProblemDimension;

				// constraint 1: max block width
				if mGridWidth > mMaxGridWidth then
				begin
					mGridWidth := mMaxGridWidth;
				end;

				mProblemDimension := mProblemDimension div mGridWidth;

				if mProblemDimension > 1 then
				begin
					mGridHeight := mProblemDimension;

					// constraint 1: max block height
					if mGridHeight > mMaxGridHeight then
					begin
						mGridHeight := mMaxGridHeight;
					end;

					mProblemDimension := mProblemDimension div mGridHeight;

					if mProblemDimension > 1 then
					begin
						mGridDepth := mProblemDimension;

						// constraint 1: max block height
						if mGridDepth > mMaxGridDepth then
						begin
							mGridDepth := mMaxGridDepth;
						end;

						mProblemDimension := mProblemDimension div mGridDepth;
					end;
				end;
			end;
		end;
	end;

	mProblemVolume := mBlockWidth * mBlockHeight * mBlockDepth * mGridWidth * mGridHeight * mGridDepth;

	if mProblemSize > mProblemVolume then
	begin
		mRemainingProblemSize := mProblemSize - mProblemVolume;
	end else
	begin
		mRemainingProblemSize := 0;
	end;



*)

// version 0.02 very good but can still be more optimal
(*

procedure DivMod32(const Dividend: integer; const Divisor: integer; out result: integer; out remainder: integer);
begin
	result := Dividend div Divisor;
	remainder := Dividend mod Divisor;
end;

function TKernelLaunchParameters.CalculateOptimalDimensions : boolean;
var
	vProblemDimension : integer;
	vProblemRemaining : integer;
	vProblemVolume : int64;
begin
	result := false;

	// there should be at least 1 problem.
	if mProblemSize < 1 then exit;

	// there should be at least 1 thread and 1 block dimension
	if mMaxBlockWidth < 1 then exit;
	if mMaxBlockHeight < 1 then exit;
	if mMaxBlockDepth < 1 then exit;

	if mMaxGridWidth < 1 then exit;
	if mMaxGridHeight < 1 then exit;
	if mMaxGridDepth < 1 then exit;


	// start assumption that problem size is at least 1 so set everything to one ;)
	mBlockWidth := 1;
	mBlockHeight := 1;
	mBlockDepth := 1;

	mGridWidth := 1;
	mGridHeight := 1;
	mGridDepth := 1;

	vProblemDimension := mProblemSize;

	mBlockWidth := vProblemDimension;

	// constraint 1: max thread width
	if mBlockWidth > mMaxBlockWidth then
	begin
		mBlockWidth := mMaxBlockWidth;
	end;

	// constraint 2: max threads per block
	if mBlockWidth > mMaxThreadsPerBlock then
	begin
		mBlockWidth := mMaxThreadsPerBlock;
	end;

	DivMod32( vProblemDimension, mBlockWidth, vProblemDimension, vProblemRemaining );

	if vProblemRemaining > 0 then
	begin
		vProblemDimension := vProblemDimension + 1;
	end;

	if vProblemDimension > 1 then
	begin
		mBlockHeight := vProblemDimension;

		// constraint 1: max thread height
		if mBlockHeight > mMaxBlockHeight then
		begin
			mBlockHeight := mMaxBlockHeight;
		end;

		// constraint 2: max threads per block
		if (mBlockWidth * mBlockHeight) > mMaxThreadsPerBlock then
		begin
			mBlockHeight := mMaxThreadsPerBlock div mBlockWidth;
		end;

		DivMod32( vProblemDimension, mBlockHeight, vProblemDimension, vProblemRemaining );

		if vProblemRemaining > 0 then
		begin
			vProblemDimension := vProblemDimension + 1;
		end;

		if vProblemDimension > 1 then
		begin
			mBlockDepth := vProblemDimension;

			// constraint 1: max thread height
			if mBlockDepth > mMaxBlockDepth then
			begin
				mBlockDepth := mMaxBlockDepth;
			end;

			// constraint 2: max threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mMaxThreadsPerBlock then
			begin
				mBlockDepth := mMaxThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			DivMod32( vProblemDimension, mBlockDepth, vProblemDimension, vProblemRemaining );

			if vProblemRemaining > 0 then
			begin
				vProblemDimension := vProblemDimension + 1;
			end;

			if vProblemDimension > 1 then
			begin
				mGridWidth := vProblemDimension;

				// constraint 1: max block width
				if mGridWidth > mMaxGridWidth then
				begin
					mGridWidth := mMaxGridWidth;
				end;

				DivMod32( vProblemDimension, mGridWidth, vProblemDimension, vProblemRemaining );

				if vProblemRemaining > 0 then
				begin
					vProblemDimension := vProblemDimension + 1;
				end;

				if vProblemDimension > 1 then
				begin
					mGridHeight := vProblemDimension;

					// constraint 1: max block height
					if mGridHeight > mMaxGridHeight then
					begin
						mGridHeight := mMaxGridHeight;
					end;

					DivMod32( vProblemDimension, mGridHeight, vProblemDimension, vProblemRemaining );

					if vProblemRemaining > 0 then
					begin
						vProblemDimension := vProblemDimension + 1;
					end;

					if vProblemDimension > 1 then
					begin
						mGridDepth := vProblemDimension;

						// constraint 1: max block height
						if mGridDepth > mMaxGridDepth then
						begin
							mGridDepth := mMaxGridDepth;
						end;
{
						DivMod32( vProblemDimension, mGridDepth, vProblemDimension, vProblemRemaining );

						if vProblemRemaining > 0 then
						begin
							vProblemDimension := vProblemDimension + 1;
						end;
}
					end;
				end;
			end;
		end;
	end;

	vProblemVolume := mBlockWidth * mBlockHeight * mBlockDepth * mGridWidth * mGridHeight * mGridDepth;

	if mProblemSize > vProblemVolume then
	begin
		mRemainingProblemSize := mProblemSize - vProblemVolume;
	end else
	begin
		mRemainingProblemSize := 0;
	end;

	result := true;
end;

*)


// version 0.03 include residency constraints for multi processor.

procedure DivMod32(const Dividend: integer; const Divisor: integer; out result: integer; out remainder: integer);
begin
	result := Dividend div Divisor;
	remainder := Dividend mod Divisor;
end;

procedure DivMod64(const Dividend: int64; const Divisor: int64; out result: int64; out remainder: int64);
begin
	result := Dividend div Divisor;
	remainder := Dividend mod Divisor;
end;

procedure TKernelLaunchParameters.DetermineCapabilities;
begin
	// starts with compute 1.0
	mMaxResidentBlocksPerMultiProcessor := 8;

	// starts with compute 1.0
	mMaxResidentWarpsPerMultiProcessor := 24;

	// starts with compute 1.0
	mMaxResidentThreadsPerMultiProcessor := 768;

	// higher compute capabilities have higher constraints.

	// compute capability 1.2 and 1.3:
	if (mComputeCapabilityMajor = 1) and (mComputeCapabilityMinor >= 2) then
	begin
		mMaxResidentWarpsPerMultiProcessor := 32;
		mMaxResidentThreadsPerMultiProcessor := 1024;
	end else
	// compute capability 2.x
	if (mComputeCapabilityMajor = 2) and (mComputeCapabilityMinor >= 0) then
	begin
		mMaxResidentWarpsPerMultiProcessor := 48;
		mMaxResidentThreadsPerMultiProcessor := 1536;
	end else
	// compute capability 3.x
	if (mComputeCapabilityMajor = 3) and (mComputeCapabilityMinor >= 0) then
	begin
		mMaxResidentBlocksPerMultiProcessor := 16;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;
	end else
	// compute capability 5.x
	if (mComputeCapabilityMajor = 5) and (mComputeCapabilityMinor >= 0) then
	begin
		mMaxResidentBlocksPerMultiProcessor := 32;
		mMaxResidentWarpsPerMultiProcessor := 64;
		mMaxResidentThreadsPerMultiProcessor := 2048;
	end;
end;

// this code is not 64 bit safe, it will produce overflows/range check errors
// so let's try and somehow fix it in a new version down below
(*
// 32 bit version mostly
function TKernelLaunchParameters.CalculateOptimalDimensions : boolean;
var
	vProblemDimension : int64;
	vProblemRemaining : int64;
	vProblemVolume : int64;
begin
	result := false;

	// there should be at least 1 problem.
	if mProblemSize < 1 then exit;

	// there should be at least 1 thread and 1 block dimension
	if mMaxBlockWidth < 1 then exit;
	if mMaxBlockHeight < 1 then exit;
	if mMaxBlockDepth < 1 then exit;

	if mMaxGridWidth < 1 then exit;
	if mMaxGridHeight < 1 then exit;
	if mMaxGridDepth < 1 then exit;


	// start assumption that problem size is at least 1 so set everything to one ;)
	mBlockWidth := 1;
	mBlockHeight := 1;
	mBlockDepth := 1;

	mGridWidth := 1;
	mGridHeight := 1;
	mGridDepth := 1;

	DetermineCapabilities;

	// calculate optimal warps per block
	mOptimalWarpsPerBlock := mMaxResidentWarpsPerMultiProcessor div mMaxResidentBlocksPerMultiProcessor;
	mOptimalThreadsPerBlock := mMaxResidentThreadsPerMultiProcessor div mOptimalWarpsPerBlock;

	vProblemDimension := mProblemSize;

	mBlockWidth := vProblemDimension;

	// constraint 1: optimal threads per block
	if mBlockWidth > mOptimalThreadsPerBlock then
	begin
		mBlockWidth := mOptimalThreadsPerBlock;
	end;

	// constraint 2: max thread width
	if mBlockWidth > mMaxBlockWidth then
	begin
		mBlockWidth := mMaxBlockWidth;
	end;

	// constraint 3: max threads per block
	if mBlockWidth > mMaxThreadsPerBlock then
	begin
		mBlockWidth := mMaxThreadsPerBlock;
	end;

	DivMod64( vProblemDimension, mBlockWidth, vProblemDimension, vProblemRemaining );

	if vProblemRemaining > 0 then
	begin
		vProblemDimension := vProblemDimension + 1;
	end;

	if vProblemDimension > 1 then
	begin
		mBlockHeight := vProblemDimension;

		// constraint 1: optimal threads per block
		if (mBlockWidth * mBlockHeight) > mOptimalThreadsPerBlock then
		begin
			mBlockHeight := mOptimalThreadsPerBlock div mBlockWidth;
		end;

		// constraint 2: max thread height
		if mBlockHeight > mMaxBlockHeight then
		begin
			mBlockHeight := mMaxBlockHeight;
		end;

		// constraint 3: max threads per block
		if (mBlockWidth * mBlockHeight) > mMaxThreadsPerBlock then
		begin
			mBlockHeight := mMaxThreadsPerBlock div mBlockWidth;
		end;

		DivMod64( vProblemDimension, mBlockHeight, vProblemDimension, vProblemRemaining );

		if vProblemRemaining > 0 then
		begin
			vProblemDimension := vProblemDimension + 1;
		end;

		if vProblemDimension > 1 then
		begin
			mBlockDepth := vProblemDimension;

			// constraint 1: optimal threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mOptimalThreadsPerBlock then
			begin
				mBlockDepth := mOptimalThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			// constraint 2: max thread height
			if mBlockDepth > mMaxBlockDepth then
			begin
				mBlockDepth := mMaxBlockDepth;
			end;

			// constraint 3: max threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mMaxThreadsPerBlock then
			begin
				mBlockDepth := mMaxThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			DivMod64( vProblemDimension, mBlockDepth, vProblemDimension, vProblemRemaining );

			if vProblemRemaining > 0 then
			begin
				vProblemDimension := vProblemDimension + 1;
			end;

			if vProblemDimension > 1 then
			begin
				mGridWidth := vProblemDimension;

				// constraint 1: max block width
				if mGridWidth > mMaxGridWidth then
				begin
					mGridWidth := mMaxGridWidth;
				end;

				DivMod64( vProblemDimension, mGridWidth, vProblemDimension, vProblemRemaining );

				if vProblemRemaining > 0 then
				begin
					vProblemDimension := vProblemDimension + 1;
				end;

				if vProblemDimension > 1 then
				begin
					mGridHeight := vProblemDimension;

					// constraint 1: max block height
					if mGridHeight > mMaxGridHeight then
					begin
						mGridHeight := mMaxGridHeight;
					end;

					DivMod64( vProblemDimension, mGridHeight, vProblemDimension, vProblemRemaining );

					if vProblemRemaining > 0 then
					begin
						vProblemDimension := vProblemDimension + 1;
					end;

					if vProblemDimension > 1 then
					begin
						mGridDepth := vProblemDimension;

						// constraint 1: max block height
						if mGridDepth > mMaxGridDepth then
						begin
							mGridDepth := mMaxGridDepth;
						end;
{
						DivMod64( vProblemDimension, mGridDepth, vProblemDimension, vProblemRemaining );

						if vProblemRemaining > 0 then
						begin
							vProblemDimension := vProblemDimension + 1;
						end;
}
					end;
				end;
			end;
		end;
	end;

	vProblemVolume := mBlockWidth * mBlockHeight * mBlockDepth * mGridWidth * mGridHeight * mGridDepth;

	if mProblemSize > vProblemVolume then
	begin
		mRemainingProblemSize := mProblemSize - vProblemVolume;
	end else
	begin
		mRemainingProblemSize := 0;
	end;

	result := true;
end;
*)

// it should still produce 32 bit integers/longwords for final result like mBlockWidth
// to be compatible with cuda launch api and such...
// however internally int64 will have to be used.
// this is kinda akward. Perhaps it's better to do the calculations in 64 bit...
// and solve the 32 bit requirement at the very last... when cuda launch api is called
// 32 bit constraint is probably already in place because of max dimensions and such.
// so for now I am going to choose a simple solution and simply use int64 everywhere
// to hopefully solve this problem, yeah it's also better that way to keep the code clean
// I think... or what I could also do which is kinda interesting is maybe use a generic
// and then generate a 32 bit version and a 64 bit version.
// but for now I will simply switch to 64 bit to be on the safe side hopefully ! ;)
function TKernelLaunchParameters.CalculateOptimalDimensions : boolean;
var
	vProblemDimension : int64;
	vProblemRemaining : int64;
begin
	result := false;

	// there should be at least 1 problem.
	if mProblemSize < 1 then exit;

	// there should be at least 1 thread and 1 block dimension
	if mMaxBlockWidth < 1 then exit;
	if mMaxBlockHeight < 1 then exit;
	if mMaxBlockDepth < 1 then exit;

	if mMaxGridWidth < 1 then exit;
	if mMaxGridHeight < 1 then exit;
	if mMaxGridDepth < 1 then exit;

	// start assumption that problem size is at least 1 so set everything to one ;)
	mBlockWidth := 1;
	mBlockHeight := 1;
	mBlockDepth := 1;

	mGridWidth := 1;
	mGridHeight := 1;
	mGridDepth := 1;

	DetermineCapabilities;

	// calculate optimal warps per block
	mOptimalWarpsPerBlock := mMaxResidentWarpsPerMultiProcessor div mMaxResidentBlocksPerMultiProcessor;
	mOptimalThreadsPerBlock := mMaxResidentThreadsPerMultiProcessor div mOptimalWarpsPerBlock;

	vProblemDimension := mProblemSize;

	mBlockWidth := vProblemDimension;

	// constraint 1: optimal threads per block
	if mBlockWidth > mOptimalThreadsPerBlock then
	begin
		mBlockWidth := mOptimalThreadsPerBlock;
	end;

	// constraint 2: max thread width
	if mBlockWidth > mMaxBlockWidth then
	begin
		mBlockWidth := mMaxBlockWidth;
	end;

	// constraint 3: max threads per block
	if mBlockWidth > mMaxThreadsPerBlock then
	begin
		mBlockWidth := mMaxThreadsPerBlock;
	end;

	DivMod64( vProblemDimension, mBlockWidth, vProblemDimension, vProblemRemaining );

	if vProblemRemaining > 0 then
	begin
		vProblemDimension := vProblemDimension + 1;
	end;

	if vProblemDimension > 1 then
	begin
		mBlockHeight := vProblemDimension;

		// constraint 1: optimal threads per block
		if (mBlockWidth * mBlockHeight) > mOptimalThreadsPerBlock then
		begin
			mBlockHeight := mOptimalThreadsPerBlock div mBlockWidth;
		end;

		// constraint 2: max thread height
		if mBlockHeight > mMaxBlockHeight then
		begin
			mBlockHeight := mMaxBlockHeight;
		end;

		// constraint 3: max threads per block
		if (mBlockWidth * mBlockHeight) > mMaxThreadsPerBlock then
		begin
			mBlockHeight := mMaxThreadsPerBlock div mBlockWidth;
		end;

		DivMod64( vProblemDimension, mBlockHeight, vProblemDimension, vProblemRemaining );

		if vProblemRemaining > 0 then
		begin
			vProblemDimension := vProblemDimension + 1;
		end;

		if vProblemDimension > 1 then
		begin
			mBlockDepth := vProblemDimension;

			// constraint 1: optimal threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mOptimalThreadsPerBlock then
			begin
				mBlockDepth := mOptimalThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			// constraint 2: max thread height
			if mBlockDepth > mMaxBlockDepth then
			begin
				mBlockDepth := mMaxBlockDepth;
			end;

			// constraint 3: max threads per block
			if (mBlockWidth * mBlockHeight * mBlockDepth) > mMaxThreadsPerBlock then
			begin
				mBlockDepth := mMaxThreadsPerBlock div (mBlockWidth * mBlockHeight);
			end;

			DivMod64( vProblemDimension, mBlockDepth, vProblemDimension, vProblemRemaining );

			if vProblemRemaining > 0 then
			begin
				vProblemDimension := vProblemDimension + 1;
			end;

			if vProblemDimension > 1 then
			begin
				mGridWidth := vProblemDimension;

				// constraint 1: max block width
				if mGridWidth > mMaxGridWidth then
				begin
					mGridWidth := mMaxGridWidth;
				end;

				DivMod64( vProblemDimension, mGridWidth, vProblemDimension, vProblemRemaining );

				if vProblemRemaining > 0 then
				begin
					vProblemDimension := vProblemDimension + 1;
				end;

				if vProblemDimension > 1 then
				begin
					mGridHeight := vProblemDimension;

					// constraint 1: max block height
					if mGridHeight > mMaxGridHeight then
					begin
						mGridHeight := mMaxGridHeight;
					end;

					DivMod64( vProblemDimension, mGridHeight, vProblemDimension, vProblemRemaining );

					if vProblemRemaining > 0 then
					begin
						vProblemDimension := vProblemDimension + 1;
					end;

					if vProblemDimension > 1 then
					begin
						mGridDepth := vProblemDimension;

						// constraint 1: max block height
						if mGridDepth > mMaxGridDepth then
						begin
							mGridDepth := mMaxGridDepth;
						end;
{
						DivMod64( vProblemDimension, mGridDepth, vProblemDimension, vProblemRemaining );

						if vProblemRemaining > 0 then
						begin
							vProblemDimension := vProblemDimension + 1;
						end;
}
					end;
				end;
			end;
		end;
	end;

	mProblemVolume := mBlockWidth * mBlockHeight * mBlockDepth * mGridWidth * mGridHeight * mGridDepth;

	if mProblemSize > mProblemVolume then
	begin
		mRemainingProblemSize := mProblemSize - mProblemVolume;
	end else
	begin
		mRemainingProblemSize := 0;
	end;

	result := true;
end;


end.


