program TestProgram;

{$APPTYPE CONSOLE}

{$R *.res}

{

This is not the original test program or creation of this idea.

But I re-created it in 2025, the original is probably
somewhere on my drive in some version somewhere, but too lazy to find it
so I re-created it to see what it does.

It does the following:

It stores "Hello" in memory array a, which consists out of ansichars.
It stores some integer values in memory array b, which consists out integers.

When the integer values are subtracted from the memory array a it turns
it into "world!".

So input is:
Hello, plus the integers.

and output is:
world!

}


uses
  System.SysUtils;

var
	mHostMemoryA : array[0..15] of AnsiChar;
	mHostMemoryB : array[0..15] of integer;

//	char a[N] = "Hello \0\0\0\0\0\0";
//	int b[N] = {15, 10, 6, 0, -11, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};

procedure InitializeMemoryForKernel;
begin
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
end;

// my lazy horse shit:
//procedure ExecuteKernel( var ParaA : array of AnsiChar; var ParaB : array of integer );

procedure HelloWorld( ParaA: PAnsiChar; ParaB: array of Integer);
var
	vIndex : integer;
begin
	for vIndex := 0 to 15 do
	begin
		ParaA[vIndex] := AnsiChar( Ord(ParaA[vIndex]) + ParaB[vIndex] );
	end;
end;

procedure Main;
begin
	writeln('program started');

	writeln( 'sizeof(integer): ', sizeof(integer) );

	InitializeMemoryForKernel;

	writeln( mHostMemoryA );

	writeln('Launching');
	HelloWorld( mHostMemoryA, mHostMemoryB );

	writeln( mHostMemoryA );

	writeln('program finished');
end;


begin
  try
	Main;
  except
	on E: Exception do
	  Writeln(E.ClassName, ': ', E.Message);
  end;
  ReadLn;
end.
