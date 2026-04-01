unit RoleManager;

interface

uses
  System.SysUtils, System.Generics.Collections, RoleDataAccess, AuditManager, UserManager;

type
  TRole = class
  public
    ID: Integer;
    RoleName: string;
    UserCount: Integer;
    Permissions: TArray<string>;
  end;

  TRoleManager = class
  public
    function GetAllRoles: TList<TRole>;
    procedure CreateRole(const ARoleName: string; const APermissions: TArray<string>; ACurrentUser: TUser);
    procedure UpdateRole(ARoleID: Integer; const ARoleName: string; const APermissions: TArray<string>; ACurrentUser: TUser);
    procedure DeleteRole(ARoleID: Integer; ACurrentUser: TUser);
    function RoleExists(const ARoleName: string): Boolean;
  end;

implementation

function TRoleManager.GetAllRoles: TList<TRole>;
var
  DAO: TRoleDataAccess;
  Records: TArray<TRoleRecord>;
  R: TRoleRecord;
  Role: TRole;
begin
  Result := TList<TRole>.Create;
  DAO := TRoleDataAccess.Create;
  try
    Records := DAO.GetAllRoles;
    for R in Records do
    begin
      Role := TRole.Create;
      Role.ID := R.ID;
      Role.RoleName := R.RoleName;
      Role.UserCount := R.UserCount;
      Role.Permissions := DAO.GetRolePermissions(R.ID);
      Result.Add(Role);
    end;
  finally
    DAO.Free;
  end;
end;

procedure TRoleManager.CreateRole(const ARoleName: string; const APermissions: TArray<string>; ACurrentUser: TUser);
var
  DAO: TRoleDataAccess;
begin
  DAO := TRoleDataAccess.Create;
  try
    if DAO.RoleExists(ARoleName) then
      raise Exception.Create('Rooli on jo olemassa.');
    DAO.CreateRole(ARoleName, APermissions);
    TAuditManager.Log('CREATE', 'Role', 0,
                      'Uusi rooli luotu: ' + ARoleName,
                      ACurrentUser);
  finally
    DAO.Free;
  end;
end;

procedure TRoleManager.UpdateRole(ARoleID: Integer; const ARoleName: string;
  const APermissions: TArray<string>; ACurrentUser: TUser);
var
  DAO: TRoleDataAccess;
  RoleRec: TRoleRecord;
begin
  DAO := TRoleDataAccess.Create;
  try
    RoleRec := DAO.GetRoleByID(ARoleID);
    if SameText(RoleRec.RoleName, 'Admin') and not SameText(ARoleName, 'Admin') then
      raise Exception.Create('Admin-roolin nimea ei voi muuttaa.');
    DAO.UpdateRole(ARoleID, ARoleName, APermissions);
    TAuditManager.Log('UPDATE', 'Role', ARoleID,
                      'Rooli paivitetty: ' + ARoleName,
                      ACurrentUser);
  finally
    DAO.Free;
  end;
end;

procedure TRoleManager.DeleteRole(ARoleID: Integer; ACurrentUser: TUser);
var
  DAO: TRoleDataAccess;
  RoleRec: TRoleRecord;
begin
  DAO := TRoleDataAccess.Create;
  try
    RoleRec := DAO.GetRoleByID(ARoleID);
    if SameText(RoleRec.RoleName, 'Admin') then
      raise Exception.Create('Admin-roolia ei voi poistaa.');
    if RoleRec.UserCount > 0 then
      raise Exception.Create('Roolia ei voi poistaa, koska siihen on liitetty kayttajia.');
    DAO.DeleteRole(ARoleID);
    TAuditManager.Log('DELETE', 'Role', ARoleID,
                      'Rooli poistettu: ' + RoleRec.RoleName,
                      ACurrentUser);
  finally
    DAO.Free;
  end;
end;

function TRoleManager.RoleExists(const ARoleName: string): Boolean;
var
  DAO: TRoleDataAccess;
begin
  DAO := TRoleDataAccess.Create;
  try
    Result := DAO.RoleExists(ARoleName);
  finally
    DAO.Free;
  end;
end;

end.
