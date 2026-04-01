unit UserDataAccess;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,  // <-- TÄMÄ PUUTTUI
  Data.DB,
  FireDAC.Comp.Client,
  System.JSON;

type
  TUserRecord = record
    ID: Integer;
    Username: string;
    Email: string;
    Role: string;
    Active: Boolean;
  end;

type
  TUserDataAccess = class
  public
    function ValidateUser(const AUsername, APassword: string): Integer;
    //function GetUserRoles(AUserID: Integer): TStringList;
    function GetUserRoles(AUserID: Integer): TArray<string>;
    procedure CreateUser(const AUsername, AEmail, ARole, APassword: string; AActive: Boolean);
    procedure UpdateUser(AUserID: Integer; const AUsername, AEmail, ARole, APassword: string; AActive: Boolean);
    procedure DeleteUser(AUserID: Integer);
    procedure DeactivateUser(AUserID: Integer);
    function GetUserPermissions(AUserID: Integer): TArray<string>;
    function Exists(const AUsername, AEmail: string): Boolean;
    function GetUserByID(AUserID: Integer): TFDQuery;
    function GetAllUsers: TArray<TUserRecord>;
  end;

implementation

uses
  DatabaseConnection;

function TUserDataAccess.ValidateUser(const AUsername, APassword: string): Integer;
var
  Qry: TFDQuery;
begin
  Result := -1;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text := 'SELECT ID FROM Users WHERE Username = :user AND ' +
                    'PasswordHash = digest(:pass, ''sha256'') AND Active = true';
    Qry.ParamByName('user').AsString := AUsername;
    Qry.ParamByName('pass').AsString := APassword;
    Qry.Open;

    if not Qry.IsEmpty then
      Result := Qry.FieldByName('ID').AsInteger;
  finally
    Qry.Free;
  end;
end;

function TUserDataAccess.GetUserRoles(AUserID: Integer): TArray<string>;
var
  Qry: TFDQuery;
  List: TList<string>;
begin
  List := TList<string>.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT r.RoleName FROM Roles r ' +
      'JOIN UserRoles ur ON r.ID = ur.RoleID ' +
      'WHERE ur.UserID = :userid';
    Qry.ParamByName('userid').AsInteger := AUserID;
    Qry.Open;

    while not Qry.Eof do
    begin
      List.Add(Qry.FieldByName('RoleName').AsString);
      Qry.Next;
    end;

    Result := List.ToArray;
  finally
    Qry.Free;
    List.Free;
  end;
end;

procedure TUserDataAccess.CreateUser(
  const AUsername, AEmail, ARole, APassword: string; AActive: Boolean);
var
  Qry: TFDQuery;
  RoleID: Integer;
  UserID: Integer;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;
    try
      Qry.SQL.Text :=
        'INSERT INTO Users (Username, Email, PasswordHash, Active) ' +
        'VALUES (:user, :email, digest(:pass, ''sha256''), :active)' +
        'RETURNING ID';
      Qry.ParamByName('user').AsString := AUsername;
      Qry.ParamByName('email').AsString := AEmail;
      Qry.ParamByName('pass').AsString := APassword;
      Qry.ParamByName('active').AsBoolean := AActive;
      Qry.Open;

      UserID := Qry.FieldByName('ID').AsInteger;
      Qry.Close;

      Qry.SQL.Text := 'SELECT ID FROM Roles WHERE RoleName = :role';
      Qry.ParamByName('role').AsString := ARole;
      Qry.Open;

      if Qry.IsEmpty then
        raise Exception.Create('Roolia ei löytynyt: ' + ARole);

      RoleID := Qry.FieldByName('ID').AsInteger;
      Qry.Close;

      Qry.SQL.Text :=
        'INSERT INTO UserRoles (UserID, RoleID) VALUES (:userid, :roleid)';
      Qry.ParamByName('userid').AsInteger := UserID;
      Qry.ParamByName('roleid').AsInteger := RoleID;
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

function TUserDataAccess.Exists(const AUsername, AEmail: string): Boolean;
var
  Qry: TFDQuery;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text := 'SELECT ID FROM Users WHERE Username = :user OR Email = :email';
    Qry.ParamByName('user').AsString := AUsername;
    Qry.ParamByName('email').AsString := AEmail;
    Qry.Open;
    Result := not Qry.IsEmpty;
  finally
    Qry.Free;
  end;
end;


procedure TUserDataAccess.UpdateUser(
  AUserID: Integer;
  const AUsername, AEmail, ARole, APassword: string;
  AActive: Boolean);
var
  Qry: TFDQuery;
  RoleID: Integer;
  CurrentRoleName: string;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;
    try
      // Estä admin-roolin deaktivointi
      Qry.SQL.Text :=
        'SELECT r.RoleName ' +
        'FROM UserRoles ur ' +
        'JOIN Roles r ON r.ID = ur.RoleID ' +
        'WHERE ur.UserID = :userid';
      Qry.ParamByName('userid').AsInteger := AUserID;
      Qry.Open;

      if not Qry.IsEmpty then
        CurrentRoleName := Qry.FieldByName('RoleName').AsString
      else
        CurrentRoleName := '';

      Qry.Close;

      if SameText(CurrentRoleName, 'Admin') and (not AActive) then
        raise Exception.Create('Admin-käyttäjää ei voi asettaa ei-aktiiviseksi.');

      // Päivitä perustiedot + aktiivisuus + salasana
      Qry.SQL.Text :=
        'UPDATE Users ' +
        'SET Username = :user, ' +
        '    Email = :email, ' +
        '    PasswordHash = digest(:pass, ''sha256''), ' +
        '    Active = :active ' +
        'WHERE ID = :id';
      Qry.ParamByName('user').AsString := AUsername;
      Qry.ParamByName('email').AsString := AEmail;
      Qry.ParamByName('pass').AsString := APassword;
      Qry.ParamByName('active').AsBoolean := AActive;
      Qry.ParamByName('id').AsInteger := AUserID;
      Qry.ExecSQL;

      Qry.SQL.Text := 'SELECT ID FROM Roles WHERE RoleName = :role';
      Qry.ParamByName('role').AsString := ARole;
      Qry.Open;

      if Qry.IsEmpty then
        raise Exception.Create('Roolia ei löytynyt: ' + ARole);

      RoleID := Qry.FieldByName('ID').AsInteger;
      Qry.Close;

      Qry.SQL.Text := 'DELETE FROM UserRoles WHERE UserID = :userid';
      Qry.ParamByName('userid').AsInteger := AUserID;
      Qry.ExecSQL;

      Qry.SQL.Text :=
        'INSERT INTO UserRoles (UserID, RoleID) VALUES (:userid, :roleid)';
      Qry.ParamByName('userid').AsInteger := AUserID;
      Qry.ParamByName('roleid').AsInteger := RoleID;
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

procedure TUserDataAccess.DeleteUser(AUserID: Integer);
var
  Qry: TFDQuery;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;

    // Poista ensin roolit (viiteavain)
    Qry.SQL.Text := 'DELETE FROM UserRoles WHERE UserID = :id';
    Qry.ParamByName('id').AsInteger := AUserID;
    Qry.ExecSQL;

    // Sitten itse käyttäjä
    Qry.SQL.Text := 'DELETE FROM Users WHERE ID = :id';
    Qry.ParamByName('id').AsInteger := AUserID;
    Qry.ExecSQL;
  finally
    Qry.Free;
  end;
end;

procedure TUserDataAccess.DeactivateUser(AUserID: Integer);
var
  Qry: TFDQuery;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text := 'UPDATE Users SET Active = false WHERE ID = :id';
    Qry.ParamByName('id').AsInteger := AUserID;
    Qry.ExecSQL;
  finally
    Qry.Free;
  end;
end;

function TUserDataAccess.GetUserByID(AUserID: Integer): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := TDatabaseConnection.GetConnection;
    Result.SQL.Text :=
      'SELECT id, username, email, active ' +
      'FROM users ' +
      'WHERE id = :id';
    Result.ParamByName('id').AsInteger := AUserID;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

function TUserDataAccess.GetUserPermissions(AUserID: Integer): TArray<string>;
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
      'FROM UserRoles ur ' +
      'JOIN RolePermissions rp ON rp.RoleID = ur.RoleID ' +
      'JOIN Permissions p ON p.ID = rp.PermissionID ' +
      'WHERE ur.UserID = :userid ' +
      'ORDER BY p.PermissionKey';
    Qry.ParamByName('userid').AsInteger := AUserID;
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

function TUserDataAccess.GetAllUsers: TArray<TUserRecord>;
var
  Qry: TFDQuery;
  List: TList<TUserRecord>;
  User: TUserRecord;
begin
  List := TList<TUserRecord>.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT u.ID, u.Username, u.Email, u.Active, ' +
      '  COALESCE(r.RoleName, '''') AS role ' +
      'FROM Users u ' +
      'LEFT JOIN UserRoles ur ON ur.UserID = u.ID ' +
      'LEFT JOIN Roles r ON r.ID = ur.RoleID ' +
      'ORDER BY u.Username';
    Qry.Open;

    while not Qry.Eof do
    begin
      User.ID := Qry.FieldByName('ID').AsInteger;
      User.Username := Qry.FieldByName('Username').AsString;
      User.Email := Qry.FieldByName('Email').AsString;
      User.Role := Qry.FieldByName('role').AsString;
      User.Active := Qry.FieldByName('Active').AsBoolean;
      List.Add(User);
      Qry.Next;
    end;

    Result := List.ToArray;
  finally
    Qry.Free;
    List.Free;
  end;
end;

end.
