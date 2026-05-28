unit unit_TCudaDriverModule_version_023;

{

TCudaDriverModule

version 0.01 created on 16 june 2011 by Skybuck Flying.

Perhaps this unit is a bit over-designed/over-engineerd with all
the context enters and context leaves.

Then again it might be easy to forget that module loading needs to happen
inside a context and that's probably why I did it this way ;)

Perhaps a more efficient version can be made later, and then the old
version stored as "old version" or something and keep it just in case ;) :)

Being able to switch contexts often might also lead to bad programming habits
or styles, but at the same time it also offers some more easy flexibility ;) :)

}

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023,
	unit_TCudaDriverKernel_version_023,
	unit_TCudaDriverMemoryManagement_version_023;

type
	TCudaDriverModule = class(TCudaDriverBase)
	private

	protected
		mHandle : CUmodule;
		mFilename : AnsiString;
		mImage : pointer;
		mFatCubin : pointer;
		mLoaded : boolean;

		// a kernel belongs logically to a module so it should stay here... though this should be changed to an array of kernels
		// which can be resized, so that the user can specify kernelcount and then use multiple kernels with one module that would
		// be nice ! ;) :)
		mKernelCount : integer;
		mKernel : array of TCudaDriverKernel;

		procedure SetKernelCount( ParaCount : integer );
		function GetKernel( ParaIndex : integer ) : TCudaDriverKernel; inline;
	public
		constructor Create;
		destructor Destroy; override;

		procedure Reset;

		function AddAPIDependencies : boolean;

		// option additional features which could be implemented to make using it a bit easier
		// function AllocateImage( ParaSize : longword ) : boolean;
		// property ImageSize : longword read mImageSize;
		// AllocateFatCubin... and so forth.
		// function FreeImage
		// function FreeCubin
		// and auto free when object destroyed if these pointers exist ;)
		// let's of code re-use potential nice ! ;) =D and still lot's of flexibility offered to user ! ;) :) no functionality lost I think ;) :) but practice will have to show if that's really the case ;) :) or that something special might be required ;) :)
		// reset would then also function better I guess... but it's a bit dangerous if the context is not set... but that could be responsibility of user... none the less...
		// this class could keep track of the context that was used by making a copy of the current context... this way the unload can check if the correct context was set... it could even do a push/pop context to unload the module for maximum powerfull ness...
		// but it's a bit risky to do that if the context is being used by some other thread... so that's pushing it... the user should do that him/her self but at least safety checks can be build in which would be real nice ! ;) :)

		function LoadFile( ParaFilename : AnsiString ) : boolean;
		function LoadData( ParaImage : pointer ) : boolean;
		function LoadDataWithOptions
		(
			ParaImage : pointer;
			ParaOptionCount : longword;
			ParaOptionArrayPointer : CUjit_option_array_pointer;
			ParaOptionValueArrayPointer : CUjit_option_value_array_pointer
		) : boolean;
		function LoadFatBinary( ParaFatCubin : pointer ) : boolean;

		function Unload : boolean;




		// let's keep it simple for now ;)
		// but we could return/created a function object here later...
		// or perhaps this function doesn't belong here...
		// perhaps this function should be integrated into TCudaDriverFunction.Get or something...
		// but for now I am sticking with how the driver was architecture in case that's better for some reason ;)
		// or perhaps we should simply store CUFunction in this module ! ;) so that it can later be easy accessed ;)
		// we are getting into trouble here... because delphi already knows the keyword function... so perhaps
		// we should call it a kernel, but for now I will use xFunction just to get around that ;)
		// since a function/kernel is part of a module it makes most sense to embed it into this...
		// so an easy solution is to create something which is called: "SetKernelName" tata ! ;) =D
//		function GetFunction( ParaFunction : CUFunction;

//		function SetKernelName( ParaKernelIndex : integer; ParaFunctionName : AnsiString ) : boolean;

		function GetGlobalVariableBasePointerAndSize
		(
			var ParaGlobalBasePointer : TCudaMemoryPointer;
			var ParaGlobalSize : NativeUInt;
			ParaGlobalName : AnsiString
		) : boolean;

		// perhaps I should first work on TCudaDriverKernel also... because this is starting to get pretty whacky ;)

		// so I am gonna work on that first now, even if it's just a little bit ;)

		property Handle : CUModule read mHandle;
		property Filename : AnsiString read mFilename;
		property Image : pointer read mImage;
		property FatCubin : pointer read mFatCubin; // it's a bit dangerous to store these pointers in case the user deallocates but that's his/her responsibility, these pointers simply offer a convienent way to keep the memory alive, they should be freeed manually though if they are used and no others are used. or Perhaps I/this class could offer allocate and automatic deallocate facilities that would be nice ! ;) :)
		property Loaded : boolean read mLoaded;

		property KernelCount : integer read mKernelCount write SetKernelCount;
		property Kernel[ ParaIndex : integer ] : TCudaDriverKernel read GetKernel;

		// misschien later eens die opties abstract maken met een optie class voor elke optie...
		// dat is nu wat te veel werk ;) dus ik hou het op de basis loaddataex functie en gebruiker
		// moet dat voorlopig maar even zelf regelen enzo, zo erg is dat nou ook weer niet ;) :)
//		property OptionCount : integer read GetOptionCount write SetOptionCount;
//		property OptionType[ ParaIndex : integer ] : TCudaDriverModuleLoadOption read GetLoadOption write SetLoadOption;
//		property OptionValue[ ParaIndex : integer ] : TCudaDriverModuleLoadOptionValue
	end;

implementation

uses
	SysUtils;

constructor TCudaDriverModule.Create;
begin
	inherited Create;

	Reset;

//	mKernel := TCudaDriverKernel.Create;
end;

destructor TCudaDriverModule.Destroy;
var
	vIndex : integer;
begin
//	Unload; // probably not required, the context.destroy will clean it up
	// unloading is also dangerous if the context was already destroyed, error in nt kernel because of critical section object missing ! ;) :)

	for vIndex := 0 to mKernelCount-1 do
	begin
		mKernel[vIndex].Free;
	end;

	mKernel := nil;

	inherited Destroy;
end;

procedure TCudaDriverModule.Reset;
begin
	inherited Reset;

	mHandle := nil;
	mFilename := '';
	mImage := nil;
	mFatCubin := nil;
	mLoaded := false;
	mKernel := nil;
end;

function TCudaDriverModule.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuModuleLoad );
	result := result and AddCudaAPIDependency( api_cuModuleLoadData );
	result := result and AddCudaAPIDependency( api_cuModuleLoadDataEx );
	result := result and AddCudaAPIDependency( api_cuModuleLoadFatBinary );
	result := result and AddCudaAPIDependency( api_cuModuleUnload );
	result := result and AddCudaAPIDependency( api_cuModuleGetGlobal );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

procedure TCudaDriverModule.SetKernelCount( ParaCount : integer );
var
	vIndex : integer;
begin
	if ParaCount <> mKernelCount then
	begin
		if ParaCount > mKernelCount then
		begin
			SetLength( mKernel, ParaCount );

			for vIndex := mKernelCount to ParaCount-1 do
			begin
				mKernel[vIndex] := TCudaDriverKernel.Create;
			end;
			mKernelCount := ParaCount;
		end else
		begin
			for vIndex := mKernelCount-1 downto ParaCount do
			begin
				mKernel[vIndex].Free;
				mKernel[vIndex] := nil;
			end;

			SetLength( mKernel, ParaCount );
			mKernelCount := ParaCount;
		end;
	end;
end;

function TCudaDriverModule.GetKernel( ParaIndex : integer ) : TCudaDriverKernel;
begin
	Assert( ParaIndex >= 0, 'TCudaDriverModule.GetKernel: ParaIndex(' + IntToStr(ParaIndex) + ') >= 0' );
	Assert( ParaIndex < mKernelCount, 'TCudaDriverModule.GetKernel: ParaIndex(' + IntToStr(ParaIndex) + ') < mKernelCount(' + IntToStr(mKernelCount) + ')' );
	result := mKernel[ ParaIndex ];
end;

function TCudaDriverModule.LoadFile( ParaFilename : AnsiString ) : boolean;
begin
	result := false;

	if not mLoaded then
	begin
		mCudaErrorCode := cuModuleLoad( mHandle, @ParaFilename[1] );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mLoaded := true;
			mFilename := ParaFilename;
			result := true;
		end;
	end;
end;

function TCudaDriverModule.LoadData( ParaImage : pointer ) : boolean;
begin
	result := false;

	if not mLoaded then
	begin
		mCudaErrorCode := cuModuleLoadData( mHandle, ParaImage );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mLoaded := true;
			mImage := ParaImage;
			result := true;
		end;
	end;
end;

function TCudaDriverModule.LoadDataWithOptions
(
	ParaImage : pointer;
	ParaOptionCount : longword;
	ParaOptionArrayPointer : CUjit_option_array_pointer;
	ParaOptionValueArrayPointer : CUjit_option_value_array_pointer
) : boolean;
begin
	result := false;

	if not mLoaded then
	begin
		mCudaErrorCode := cuModuleLoadDataEx( mHandle, ParaImage, ParaOptionCount, ParaOptionArrayPointer, ParaOptionValueArrayPointer );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mLoaded := true;
			mImage := ParaImage;
			result := true;
		end;
	end;
end;

function TCudaDriverModule.LoadFatBinary( ParaFatCubin : pointer ) : boolean;
begin
	result := false;

	if not mLoaded then
	begin
		mCudaErrorCode := cuModuleLoadFatBinary( mHandle, ParaFatCubin );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mLoaded := true;
			mFatCubin := ParaFatCubin;
			result := true;
		end;
	end;
end;

function TCudaDriverModule.Unload : boolean;
begin
	result := false;

	if mLoaded then
	begin
		mCudaErrorCode := cuModuleUnload(mHandle);
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mHandle := nil;
			mLoaded := false;
			result := true;
		end;
	end;
end;

{
function TCudaDriverModule.SetKernelName( ParaKernelIndex : integer; ParaFunctionName : AnsiString ) : boolean;
var
	vCudaError : CUresult;
	vFunctionHandle : CUFunction;
begin
	result := false;

	if mLoaded then
	begin
//		if cuModuleGetFunction( vFunctionHandle, mHandle, @ParaFunctionName[1] ) = CUDA_SUCCESS then
		vCudaError := cuModuleGetFunction( vFunctionHandle, mHandle, @ParaFunctionName[1] );
		if vCudaError = CUDA_SUCCESS then
		begin
			Kernel[ParaKernelIndex].Handle := vFunctionHandle;
			Kernel[ParaKernelIndex].Name := ParaFunctionName;
			result := true;
		end else
		begin
			writeln('vCudaError: ', Ord(vCudaError) );
		end;
	end;
end;
}


function TCudaDriverModule.GetGlobalVariableBasePointerAndSize
(
	var ParaGlobalBasePointer : TCudaMemoryPointer;
	var ParaGlobalSize : NativeUInt;
	ParaGlobalName : AnsiString
) : boolean;
begin
	result := false;

	if mLoaded then
	begin
		mCudaErrorCode := cuModuleGetGlobal( ParaGlobalBasePointer, ParaGlobalSize, mHandle, @ParaGlobalName[1] );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

// to be implemented: TcuModuleGetTexRef

// to be implemented: TcuModuleGetSurfRef


end.
