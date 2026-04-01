unit RoleDataAccess;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client;

type
  TRoleRecord = record
    ID: Integer;
    RoleName: string;
    UserCount: Integer;
  end;

  TRoleDataAccess = class
  public
    function GetAllRoles: TArray<TRoleRecord>;
    procedure CreateRole(const ARoleName: string; const APermissions: TArray<string>);
    procedure UpdateRole(ARoleID: Integer; const ARoleName: string; const APermissions: TArray<string>);
    procedure DeleteRole(ARoleID: Integer);
    function RoleExists(const ARoleName: string): Boolean;
    function GetRoleByID(ARoleID: Integer): TRoleRecord;
    function GetRolePermissions(ARoleID: Integer): TArray<string>;
  end;

implementation

uses
  DatabaseConnection;

function TRoleDataAccess.GetAllRoles: TArray<TRoleRecord>;
var
  Qry: TFDQuery;
  List: TList<TRoleRecord>;
  R: TRoleRecord;
begin
  List := TList<TRoleRecord>.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT r.ID, r.RoleName, COUNT(ur.UserID) AS UserCount ' +
      'FROM Roles r ' +
      'LEFT JOIN UserRoles ur ON ur.RoleID = r.ID ' +
      'GROUP BY r.ID, r.RoleName ' +
      'ORDER BY r.RoleName';
    Qry.Open;

    while not Qry.Eof do
    begin
      R.ID := Qry.FieldByName('ID').AsInteger;
      R.RoleName := Qry.FieldByName('RoleName').AsString;
      R.UserCount := Qry.FieldByName('UserCount').AsInteger;
      List.Add(R);
      Qry.Next;
    end;

    Result := List.ToArray;
  finally
    Qry.Free;
    List.Free;
  end;
end;

procedure TRoleDataAccess.CreateRole(const ARoleName: string; const APermissions: TArray<string>);
var
  Qry: TFDQuery;
  RoleID: Integer;
  PermissionKey: string;
  PermissionID: Integer;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;
    try
      // 1. Lis�� rooli
      Qry.SQL.Text := 'INSERT INTO Roles (RoleName) VALUES (:role)';
      Qry.ParamByName('role').AsString := ARoleName;
      Qry.ExecSQL;

      // 2. Hae uuden roolin ID
      Qry.Close;
      Qry.SQL.Text := 'SELECT ID FROM Roles WHERE RoleName = :role';
      Qry.ParamByName('role').AsString := ARoleName;
      Qry.Open;

      if Qry.IsEmpty then
        raise Exception.Create('Roolin ID:t� ei l�ytynyt luonnin j�lkeen.');

      RoleID := Qry.FieldByName('ID').AsInteger;
      Qry.Close;

      // 3. Lis�� oikeudet rolepermissions-tauluun
      for PermissionKey in APermissions do
      begin
        Qry.SQL.Text := 'SELECT ID FROM Permissions WHERE PermissionKey = :perm';
        Qry.ParamByName('perm').AsString := PermissionKey;
        Qry.Open;

        if Qry.IsEmpty then
          raise Exception.Create('Oikeutta ei l�ytynyt: ' + PermissionKey);

        PermissionID := Qry.FieldByName('ID').AsInteger;
        Qry.Close;

        Qry.SQL.Text :=
          'INSERT INTO RolePermissions (RoleID, PermissionID) VALUES (:roleid, :permissionid)';
        Qry.ParamByName('roleid').AsInteger := RoleID;
        Qry.ParamByName('permissionid').AsInteger := PermissionID;
        Qry.ExecSQL;
      end;

      Qry.Connection.Commit;
    except
      Qry.Connection.Rollback;
      raise;
    end;
  finally
    Qry.Free;
  end;
end;

procedure TRoleDataAccess.UpdateRole(ARoleID: Integer; const ARoleName: string;
  const APermissions: TArray<string>);
var
  Qry: TFDQuery;
  PermissionKey: string;
  PermissionID: Integer;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;
    try
      // 1. P�ivit� roolin nimi
      Qry.SQL.Text := 'UPDATE Roles SET RoleName = :role WHERE ID = :id';
      Qry.ParamByName('role').AsString := ARoleName;
      Qry.ParamByName('id').AsInteger := ARoleID;
      Qry.ExecSQL;

      // 2. Poista vanhat oikeudet
      Qry.Close;
      Qry.SQL.Text := 'DELETE FROM RolePermissions WHERE RoleID = :roleid';
      Qry.ParamByName('roleid').AsInteger := ARoleID;
      Qry.ExecSQL;

      // 3. Lis�� uudet oikeudet
      for PermissionKey in APermissions do
      begin
        Qry.Close;
        Qry.SQL.Text := 'SELECT ID FROM Permissions WHERE PermissionKey = :perm';
        Qry.ParamByName('perm').AsString := PermissionKey;
        Qry.Open;

        if Qry.IsEmpty then
          raise Exception.Create('Oikeutta ei l�ytynyt: ' + PermissionKey);

        PermissionID := Qry.FieldByName('ID').AsInteger;
        Qry.Close;

        Qry.SQL.Text :=
          'INSERT INTO RolePermissions (RoleID, PermissionID) VALUES (:roleid, :permissionid)';
        Qry.ParamByName('roleid').AsInteger := ARoleID;
        Qry.ParamByName('permissionid').AsInteger := PermissionID;
        Qry.ExecSQL;
      end;

      Qry.Connection.Commit;
    except
      Qry.Connection.Rollback;
      raise;
    end;
  finally
    Qry.Free;
  end;
end;

function TRoleDataAccess.GetRolePermissions(ARoleID: Integer): TArray<string>;
var
  Qry: TFDQuery;
  PermList: TList<string>;
begin
  PermList := TList<string>.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT p.PermissionKey ' +
      'FROM RolePermissions rp ' +
      'JOIN Permissions p ON p.ID = rp.PermissionID ' +
      'WHERE rp.RoleID = :roleid ' +
      'ORDER BY p.PermissionKey';
    Qry.ParamByName('roleid').AsInteger := ARoleID;
    Qry.Open;

    while not Qry.Eof do
    begin
      PermList.Add(Qry.FieldByName('PermissionKey').AsString);
      Qry.Next;
    end;

    Result := PermList.ToArray;
  finally
    Qry.Free;
    PermList.Free;
  end;
end;

procedure TRoleDataAccess.DeleteRole(ARoleID: Integer);
var
  Qry: TFDQuery;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;
    try
      // Poista ensin linkitykset
      Qry.SQL.Text := 'DELETE FROM UserRoles WHERE RoleID = :id';
      Qry.ParamByName('id').AsInteger := ARoleID;
      Qry.ExecSQL;

      // Sitten itse rooli
      Qry.SQL.Text := 'DELETE FROM Roles WHERE ID = :id';
      Qry.ParamByName('id').AsInteger := ARoleID;
      Qry.ExecSQL;

      Qry.Connection.Commit;
    except
      Qry.Connection.Rollback;
      raise;
    end;
  finally
    Qry.Free;
  end;
end;

function TRoleDataAccess.RoleExists(const ARoleName: string): Boolean;
var
  Qry: TFDQuery;
begin
  Result := False;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text := 'SELECT ID FROM Roles WHERE RoleName = :role';
    Qry.ParamByName('role').AsString := ARoleName;
    Qry.Open;
    Result := not Qry.IsEmpty;
  finally
    Qry.Free;
  end;
end;

function TRoleDataAccess.GetRoleByID(ARoleID: Integer): TRoleRecord;
var
  Qry: TFDQuery;
begin
  Result.ID := 0;
  Result.RoleName := '';
  Result.UserCount := 0;

  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT r.ID, r.RoleName, COUNT(ur.UserID) AS UserCount ' +
      'FROM Roles r ' +
      'LEFT JOIN UserRoles ur ON ur.RoleID = r.ID ' +
      'WHERE r.ID = :id ' +
      'GROUP BY r.ID, r.RoleName';
    Qry.ParamByName('id').AsInteger := ARoleID;
    Qry.Open;

    if not Qry.IsEmpty then
    begin
      Result.ID := Qry.FieldByName('ID').AsInteger;
      Result.RoleName := Qry.FieldByName('RoleName').AsString;
      Result.UserCount := Qry.FieldByName('UserCount').AsInteger;
    end;
  finally
    Qry.Free;
  end;
end;

end.
