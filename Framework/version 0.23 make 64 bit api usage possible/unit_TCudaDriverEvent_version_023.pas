unit unit_TCudaDriverEvent_version_023;

{

TCudaDriverEvent

version 0.01 created on 20 june 2011 by Skybuck Flying

Idea's for logging functionality for all cuda driver objects:

Either:

1. Use a LastCudaError property to return some information.
The only problem with this is that if a method uses multiple functions
then the previous one might be lost... so perhaps also use a PreviousCudaError
or so... but if it's three then would need one again so that's a bit stupid
but usually only two or so... so this might still work in practice ;)

2. another idea is to automate any error logging to string lists or so...
but this would require lot's of debugging code and gets a bit nasty...
the mLastCudaError approach ain't so bad really... it could also be called
mLastCudaAPIfunctionError or something to indicate it was a function api error
or something or mLastCudaAPIError but looks a bit weird... so mLastCudaError
is pretty nice ;) :) though there might also be a special GetLastCudaError
technique but ok ;) <- perhaps that's even better...

For asynchronous functions this return error wouldn't be any good.

A better technique would be to use cuSynchronize and use it's return code.

The question is now can this also be used for Synchronous functions ?!?

So that there is one api call to always get the last error code
a function produced... ??

Added benefit seems to be that this is per context or so which would be quite nice ;) :)

Hmm not sure yet... so waiting on answer, also I could experiment with it and see
what happens ;) :)


Later a new framework could be created which would be called:

TEasyCuda ! ;) =D LOL.

Here all these loose objects could come together to form a nice automated framework
for noobies ! Or for people don't wanting to do everything manually, so nice
automation support ! ;) =D or I could simply call it:

TAutomatedCuda ! ;) =D LOLOL. hihihihihhi ;) =D

Pretty good/cool/serious idea baby ! ;) =D

By TEasyCuda is shorter and sounds kinda nice.... has a nice ring to it ;)

Anyway I better solution I thought of was to include a little default parameter in all the create
constructors which would be called: ParaAutomate which would default be false.

If it was set to true the framework would execute extra code to automate all of it ! ;) :)
and also clean stuff up automatically where possible ;) :)

Perhaps also special constructors which would use properties to initialize certain things
so the user might more easily use those to specify how to create certain objects ;) :)
this would be pretty cool... and flexible/powerfull and an easy to use framework all-in-one !
A much better design me thinks ! and all objects nicely compatible too... that would be really cool/nice ! ;) =D
But ofcourse be carefull don't add to much automation ?! ;) :) It should remain flexible/powerfull ! ;) :)
Especially with the contexes in case anybody wants to create some kind of special context or so ;) :) which might not
yet be bound to a device or be switched or whatever ;) :) so simply calling default constructor with automate=false would allow
that ;) :)

I could even give away a little dcu file... plus a header so people can "own" it ;) :)
but why would I do a silly thing like that huh ?! ;) :)

Well just to get people interested... and maybe they produce something usefull...

But at the same time... they would also learn my "great" architecture which is the real
value in such a framework but ok ! ;) :)

Later perhaps I could start selling some products or license keys ! ;) :)

It could be a demo ! ;) =D

Or a free version which means it can be used for personal use... but for
commercial products a license must be acquired ! ;) =D

There should be an easy way for me to tell if there is a product out there
that is secretly using my dcu without me paying for it... so the best
option seems to build in some "phone home capability" which contacts my
webserver to see if there are any products out there...

This is pretty smart... the developer might disable it on his machine
but not the user's machines unless some install does it...
He could also try to fuck up the dcu but that's where some encryption magic
and such come into play ;) :)
And ofcourse some other cuda initializations mixed into it so he can't simply
disabled it... disabling the initialization all together would then cripple
the dcu. All the dcu does is record who's phoning home however...
there could also be a two way communication so that my server
can decide if the application may run or not ! ;) :)

If too many users running the same application identifier or so... then
they get a warning that the application is not using a licensed version
of Skybuck's Easy Cuda Framework and that they should contact the developer
of the application to notify him that he really should buy a license otherwise
his applications won't work.

This trigger kicks in after 10 or so... so the developer won't know until it's
to late... or maybe even randomly... like 123 orso... or 1026 so the software
becomes popular and then suddenly he's fucked ! ;) =D

And then he better buy a license from me... so I put it into the server
and then his app can work again... or he can also buy a very expensive
license so this server communication is no longer required...
but these licenses are going to be very expensive so that when they get shared
they get a major ass fuck too LOL ! ;) =D

Perhaps even enough money to sue with lawyer ! LOL ;) =D

So even cheaply licensed apps could have this communication going on
so I can see what's populair and what's not ;) :)

This can me help determine prices ! ;) =D

Another nice one could be royalties...

Per sold app he needs to pay me royalties otherwise his app is going
to die/be disabled ! ;) =D

User gets message: "royalies not payed, cuda framework disabled" ! ;) =D

And if connection failure with server then no message but after 10 days of
not quiering or so:

"Connection failure with cuda framework licensing server, this application
will be disabled in 20 days, unless successfull connection is made".

And then:

"30 day connection failure with licensing server, cuda framework disabled ! ;)" :)

}

interface

uses
	unit_cuda_driver_api_version_016,
	unit_TCudaDriverBase_version_023;

// Minimum Enumeration Size of 4 bytes required for C/C++ NVCUDA.DLL driver api library.
{$MINENUMSIZE 4}

const
//type
//	TCudaDriverEventOption =
//	(
		CudaDriverEventOptionDefault = 0; // Default event flag
		CudaDriverEventOptionBlocking = 1; // Event uses blocking synchronization
		CudaDriverEventOptionTimingDisabled = 2;  // Event will not record timing data
//	);

type
	TCudaDriverEvent = class(TCudaDriverBase)
	private

	protected
		mHandle : CUevent;
		mOpen : boolean;
		mFlags : longword;

		procedure SetBlocking( ParaValue : boolean );
		function GetBlocking : boolean;

		procedure SetTimingDisabled( ParaValue : boolean );
		function GetTimingDisabled : boolean;

	public
		constructor Create;
		destructor Destroy; override;

        procedure Reset;

		function AddAPIDependencies : boolean;

		function Open( ParaBlocking : boolean; ParaTimingDisabled : boolean ) : boolean;
		function Close : boolean;

		function HasHappened : boolean;

		// this function can block if CudaDriverContextSchedulingBlocking was specified when the context was created, otherwise
		// the cpu will start spinning on a loop consuming lot's of cpu time.
		function WaitFor : boolean;

		// Computes the elapsed time between this even and another events (in milliseconds with a resolution of around 0.5 microseconds).
		function Interval( var ParaMilliseconds : single; ParaEndEvent : TCudaDriverEvent ) : boolean;

		property Handle : CUevent read mHandle;

		property IsOpen : boolean read mOpen;

		// perhaps properties and storage for:
		//  IsBlocking and HasTimingDisabled... ;) :)
		property IsBlocking : boolean read GetBlocking;
		property HasTimingDisabled : boolean read GetTimingDisabled;

	end;

implementation

constructor TCudaDriverEvent.Create;
begin
	inherited Create;

	Reset;
end;

destructor TCudaDriverEvent.Destroy;
begin

	inherited Destroy;
end;

procedure TCudaDriverEvent.Reset;
begin
	inherited Reset;

	mHandle := nil;
	mOpen := false;
	mFlags := 0;
end;

function TCudaDriverEvent.AddAPIDependencies : boolean;
begin
	result := true   and AddCudaAPIDependency( api_cuEventCreate );
	result := result and AddCudaAPIDependency( api_cuEventDestroy );
	result := result and AddCudaAPIDependency( api_cuEventQuery );
	result := result and AddCudaAPIDependency( api_cuEventSynchronize );
	result := result and AddCudaAPIDependency( api_cuEventElapsedTime );

	if not result then
	begin
		mCudaErrorCode := CUDA_ERROR_API_FUNCTION_MISSING;
	end;
end;

procedure TCudaDriverEvent.SetBlocking( ParaValue : boolean );
begin
	if ParaValue then
	begin
		mFlags := mFlags or CudaDriverEventOptionBlocking;
	end else
	begin
		mFlags := mFlags and (not CudaDriverEventOptionBlocking);
	end;
end;

function TCudaDriverEvent.GetBlocking : boolean;
begin
	result := false;

	if (mFlags and CudaDriverEventOptionBlocking) = CudaDriverEventOptionBlocking then
	begin
		result := true;
	end;
end;

procedure TCudaDriverEvent.SetTimingDisabled( ParaValue : boolean );
begin
	if ParaValue then
	begin
		mFlags := mFlags or CudaDriverEventOptionTimingDisabled;
	end else
	begin
		mFlags := mFlags and (not CudaDriverEventOptionTimingDisabled);
	end;
end;

function TCudaDriverEvent.GetTimingDisabled : boolean;
begin
	result := false;

	if (mFlags and CudaDriverEventOptionTimingDisabled) = CudaDriverEventOptionTimingDisabled then
	begin
		result := true;
	end;
end;

//function TCudaDriverEvent.Open( ParaFlags : longword ) : boolean;
// might as well replace it with something more friendly ;) :)
function TCudaDriverEvent.Open( ParaBlocking : boolean; ParaTimingDisabled : boolean ) : boolean;
begin
	result := false;

	if not mOpen then
	begin
		SetBlocking( ParaBlocking );
		SetTimingDisabled( ParaTimingDisabled );

		mCudaErrorCode := cuEventCreate( mHandle, mFlags  );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := true;
			result := true;
		end;
	end;
end;

function TCudaDriverEvent.Close : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuEventDestroy( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			mOpen := false;
			result := true;
		end;
	end;
end;

(*
// moved to stream unit to prevent circular reference ;)
// The stream and the event must have been created in the same context for this function to work.
function TCudaDriverEvent.RecordIt( ParaStream : TCudaDriverStream ) : boolean;
var
	vStream : CUstream;
begin
	result := false;

	if mOpen then
	begin
		if Assigned(cuEventRecord) then
		begin
			vStream := nil;
			if ParaStream <> nil then
			begin
				vStream := ParaStream.Handle;
			end;

			if cuEventRecord( mHandle, vStream ) = CUDA_SUCCESS then
			begin
				result := true;
			end;
		end;
	end;
end;
*)


function TCudaDriverEvent.HasHappened : boolean;
begin
	result := false;

	if mOpen then
	begin
		mCudaErrorCode := cuEventQuery( mHandle );
		if mCudaErrorCode = CUDA_SUCCESS then
		begin
			result := true;
		end;
	end;
end;

// this function can block if CudaDriverContextSchedulingBlocking was specified when the context was created, otherwise
// the cpu will start spinning on a loop consuming lot's of cpu time.
function TCudaDriverEvent.WaitFor : boolean;
begin
	result := false;

	mCudaErrorCode := cuEventSynchronize( mHandle );
	if mCudaErrorCode = CUDA_SUCCESS then
	begin
		result := true;
	end;
end;

// Computes the elapsed time between this even and another events (in milliseconds with a resolution of around 0.5 microseconds).
function TCudaDriverEvent.Interval( var ParaMilliseconds : single; ParaEndEvent : TCudaDriverEvent ) : boolean;
begin
	result := false;

	if mOpen then
	begin
		if ParaEndEvent.IsOpen then
		begin
			mCudaErrorCode := cuEventElapsedTime( ParaMilliseconds, mHandle, ParaEndEvent.Handle );
			if mCudaErrorCode = CUDA_SUCCESS then
			begin
				result := true;
			end;
		end;
	end;
end;




end.


