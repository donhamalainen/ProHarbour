unit UserSessionFMX;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  TUserSessionFMX = class
  private
    class var FCurrentUsername: string;
    class var FCurrentUserRole: string;
    class var FPermissions: TList<string>;
  public
    class constructor Create;
    class destructor Destroy;

    class procedure Clear;
    class procedure SetPermissions(const APermissions: TArray<string>);
    class function HasPermission(const APermission: string): Boolean;

    class property CurrentUsername: string read FCurrentUsername write FCurrentUsername;
    class property CurrentUserRole: string read FCurrentUserRole write FCurrentUserRole;
  end;

implementation

class constructor TUserSessionFMX.Create;
begin
  FPermissions := TList<string>.Create;
end;

class destructor TUserSessionFMX.Destroy;
begin
  FPermissions.Free;
end;

class procedure TUserSessionFMX.Clear;
begin
  FCurrentUsername := '';
  FCurrentUserRole := '';
  FPermissions.Clear;
end;

class procedure TUserSessionFMX.SetPermissions(const APermissions: TArray<string>);
var
  Permission: string;
begin
  FPermissions.Clear;

  for Permission in APermissions do
  begin
    if Trim(Permission) <> '' then
      FPermissions.Add(Permission);
  end;
end;

class function TUserSessionFMX.HasPermission(const APermission: string): Boolean;
var
  Permission: string;
begin
  Result := False;

  for Permission in FPermissions do
  begin
    if SameText(Permission, APermission) then
      Exit(True);
  end;
end;

end.
