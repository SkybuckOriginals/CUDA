unit cancelled_framework_idea;

interface

type
	// a nice wrapper would be nice to hide implementation details ! ;) :)
	TCudaFramework = class
	private

	protected

	public
		constructor Create;
		destructor Destroy; override;

		procedure Add( ParaCudaObject : TCudaBase );
		procedure Remove( ParaCudaObject : TCudaBase );

		procedure DetermineDependencies;
	end;

implementation

procedure TCudaFramework.DetermineDependencies;
begin


end;

end.
