unit UserManager;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, DatabaseConnection, FireDAC.Comp.Client;

type
  TUser = class
  public
    ID: Integer;
    Username: string;
    Email: string;
    Role: string;
    Roles: TList<string>;
    Active: Boolean;
    constructor Create;
    destructor Destroy; override;
  end;

  TUserManager = class
  public
    function Login(const AUsername, APassword: string): TUser;
    procedure CreateUser(const AUsername, AEmail, ARole, APassword: string; AActive: Boolean; ACurrentUser: TUser);
    procedure UpdateUser(AUserID: Integer; const AUsername, AEmail, ARole, APassword: string; AActive: Boolean; ACurrentUser: TUser);
    procedure DeleteUser(AUserID: Integer; ACurrentUser: TUser);
    procedure DeactivateUser(AUserID: Integer; ACurrentUser: TUser);
    function GetUserByID(AUserID: Integer): TUser;
    function GetUserPermissions(AUserID: Integer): TArray<string>;
    //function GetAllUsers: TList<TUser>;
    function GetAllUsers: TObjectList<TUser>;
    //function GetAllUsers: TList<TUserRecord>;
    function UserExists(const AUsername, AEmail: string): Boolean;
  end;

implementation

uses
  UserDataAccess, System.Generics.Defaults, AuditManager;

{ TUser }

constructor TUser.Create;
begin
  Roles := TList<string>.Create;
  Active := True;
end;

destructor TUser.Destroy;
begin
  Roles.Free;
  inherited;
end;

{ TUserManager }

function TUserManager.Login(const AUsername, APassword: string): TUser;
var
  DAO: TUserDataAccess;
  UserID: Integer;
begin
  Result := nil;
  DAO := TUserDataAccess.Create;
  try
    UserID := DAO.ValidateUser(AUsername, APassword);
    if UserID > 0 then
    begin
      Result := GetUserByID(UserID);
      TAuditManager.Log('LOGIN', 'System', 0,
                  'Onnistunut kirjautuminen', Result);
    end
    else
    begin
      TAuditManager.LogLoginFailed(AUsername);
    end;
  finally
    DAO.Free;
  end;
end;

function TUserManager.GetUserByID(AUserID: Integer): TUser;
var
  DAO: TUserDataAccess;
  Qry: TFDQuery;
  Role: string;
begin
  Result := nil;
  DAO := TUserDataAccess.Create;
  try
    Qry := DAO.GetUserByID(AUserID);
    try
      if Qry.IsEmpty then
        Exit;

      Result := TUser.Create;
      Result.ID := Qry.FieldByName('id').AsInteger;
      Result.Username := Qry.FieldByName('username').AsString;
      Result.Email := Qry.FieldByName('email').AsString;
      Result.Active := Qry.FieldByName('active').AsBoolean;

      for Role in DAO.GetUserRoles(AUserID) do
      begin
        Result.Roles.Add(Role);

        if Result.Role = '' then
          Result.Role := LowerCase(Role);
      end;
    finally
      Qry.Free;
    end;
  finally
    DAO.Free;
  end;
end;

function TUserManager.GetAllUsers: TObjectList<TUser>;
var
  DAO: TUserDataAccess;
  Records: TArray<TUserRecord>;
  R: TUserRecord;
  U: TUser;
  Role: string;
begin
  Result := TObjectList<TUser>.Create(True);
  DAO := TUserDataAccess.Create;
  try
    Records := DAO.GetAllUsers;

    for R in Records do
    begin
      U := TUser.Create;
      U.ID       := R.ID;
      U.Username := R.Username;
      U.Email    := R.Email;
      U.Active   := R.Active;
      U.Role     := R.Role;  // ← suoraan TUserRecord.Role -kentästä!

      for Role in DAO.GetUserRoles(R.ID) do
        U.Roles.Add(Role);

      Result.Add(U);
    end;
  finally
    DAO.Free;
  end;
end;

function TUserManager.GetUserPermissions(AUserID: Integer): TArray<string>;
var
  DAO: TUserDataAccess;
begin
  DAO := TUserDataAccess.Create;
  try
    Result := DAO.GetUserPermissions(AUserID);
  finally
    DAO.Free;
  end;
end;

procedure TUserManager.CreateUser(
  const AUsername, AEmail, ARole, APassword: string;
  AActive: Boolean;
  ACurrentUser: TUser);
var
  DAO: TUserDataAccess;
begin
  DAO := TUserDataAccess.Create;
  try
    DAO.CreateUser(AUsername, AEmail, ARole, APassword, AActive);

    TAuditManager.Log(
      'CREATE',
      'User',
      0,
      'Uusi kayttaja luotu: ' + AUsername + ' (rooli: ' + ARole + ')',
      ACurrentUser
    );
  finally
    DAO.Free;
  end;
end;

procedure TUserManager.UpdateUser(
  AUserID: Integer;
  const AUsername, AEmail, ARole, APassword: string;
  AActive: Boolean;
  ACurrentUser: TUser);
var
  DAO: TUserDataAccess;
begin
  DAO := TUserDataAccess.Create;
  try
    DAO.UpdateUser(AUserID, AUsername, AEmail, ARole, APassword, AActive);

    TAuditManager.Log(
      'UPDATE',
      'User',
      AUserID,
      'Paivitetty: ' + AUsername + ' (rooli: ' + ARole + ')',
      ACurrentUser
    );
  finally
    DAO.Free;
  end;
end;


procedure TUserManager.DeleteUser(AUserID: Integer; ACurrentUser: TUser);
var
  DAO: TUserDataAccess;
begin
  DAO := TUserDataAccess.Create;
  try
    DAO.DeleteUser(AUserID);
    TAuditManager.Log('DELETE', 'User', AUserID,
                      'Kayttaja poistettu',
                      ACurrentUser);
  finally
    DAO.Free;
  end;
end;

procedure TUserManager.DeactivateUser(AUserID: Integer; ACurrentUser: TUser);
var
  DAO: TUserDataAccess;
begin
  DAO := TUserDataAccess.Create;
  try
    DAO.DeactivateUser(AUserID);
    TAuditManager.Log('UPDATE', 'User', AUserID,
                      'Kayttaja deaktivoitu',
                      ACurrentUser);
  finally
    DAO.Free;
  end;
end;

function TUserManager.UserExists(const AUsername, AEmail: string): Boolean;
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

end.
