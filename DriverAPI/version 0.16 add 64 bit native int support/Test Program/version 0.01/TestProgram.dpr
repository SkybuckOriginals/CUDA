program TestProgram;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  unit_cuda_driver_api_error_messages_version_016 in '..\..\unit_cuda_driver_api_error_messages_version_016.pas',
  unit_cuda_driver_api_version_016 in '..\..\unit_cuda_driver_api_version_016.pas',
  unit_cuda_driver_api_open_gl_interoperability_version_016 in '..\..\unit_cuda_driver_api_open_gl_interoperability_version_016.pas';

begin
	try
		Main;
	except
		on E: Exception do
			Writeln(E.ClassName, ': ', E.Message);
	end;
end.
