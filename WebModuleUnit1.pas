unit WebModuleUnit1;

interface

uses
  System.SysUtils, System.Classes, Web.HTTPApp, RoleManager, Winapi.Windows;

type
  TWebModule1 = class(TWebModule)
    procedure WebModule1DefaultHandlerAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemLoginAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemGetUsersAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemAddUserAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemDeleteUserAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemUpdateUserAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemGetRolesAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemAddRoleAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemUpdateRoleAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemDeleteRoleAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItemCustomerCreateAction(Sender: TObject;
      Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{$R *.dfm}

uses
  UserManager,
  System.Generics.Collections,
  System.JSON,
  FireDAC.DApt,
  FireDAC.Comp.Client,
  FireDAC.Stan.Pool,
  DatabaseConnection,
  UserDataAccess,
  AuditManager,
  CustomerDataAccess;

// ---------------------------------------------------------------------------
// Apufunktio: rakentaa TUser-olion kayttajanimesta auditointia varten.
// Palauttaa nil jos kayttajaa ei loydy — TAuditManager.Log sallii nilin.
// HUOM: Kutsuja omistaa palautetun olion ja vastaa sen vapauttamisesta.
// ---------------------------------------------------------------------------
function ResolveCurrentUser(const AUsername: string): TUser;
var
  Mgr: TUserManager;
  All: TObjectList<TUser>;
  U:   TUser;
begin
  Result := nil;
  if AUsername = '' then
    Exit;
  Mgr := TUserManager.Create;
  try
    All := Mgr.GetAllUsers;
    try
      for U in All do
        if SameText(U.Username, AUsername) then
        begin
          Result := TUser.Create;
          Result.ID       := U.ID;
          Result.Username := U.Username;
          Result.Role     := U.Role;
          Result.Active   := U.Active;
          Exit;
        end;
    finally
      All.Free;
    end;
  finally
    Mgr.Free;
  end;
end;

// ---------------------------------------------------------------------------

procedure TWebModule1.WebModule1DefaultHandlerAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  Response.Content :=
    '<html>' +
    '<head><title>ProHarbour API Server</title></head>' +
    '<body>ProHarbour Web Server Application</body>' +
    '</html>';
end;

procedure TWebModule1.WebModule1WebActionItemLoginAction(
  Sender: TObject;
  Request: TWebRequest;
  Response: TWebResponse;
  var Handled: Boolean);
var
  UserMgr:         TUserManager;
  User:            TUser;
  JSON:            TJSONObject;
  PermissionsArray: TJSONArray;
  Permissions:     TArray<string>;
  Permission:      string;
begin
  Handled := True;
  JSON    := nil;
  UserMgr := TUserManager.Create;
  try
    User := UserMgr.Login(
      Request.QueryFields.Values['user'],
      Request.QueryFields.Values['passw']
    );

    JSON := TJSONObject.Create;

    if Assigned(User) then
    begin
      JSON.AddPair('success', TJSONBool.Create(True));
      JSON.AddPair('username', User.Username);
      JSON.AddPair('role', User.Role);

      Permissions      := UserMgr.GetUserPermissions(User.ID);
      PermissionsArray := TJSONArray.Create;
      for Permission in Permissions do
        PermissionsArray.Add(Permission);

      JSON.AddPair('permissions', PermissionsArray);
    end
    else
    begin
      JSON.AddPair('success', TJSONBool.Create(False));
    end;

    Response.ContentType := 'application/json';
    Response.Content     := JSON.ToJSON;
  finally
    JSON.Free;
    UserMgr.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemGetUsersAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  UserMgr:    TUserManager;
  Users:      TObjectList<TUser>;
  User:       TUser;
  JSONArray:  TJSONArray;
  JSONObject: TJSONObject;
begin
  Handled := True;
  UserMgr := TUserManager.Create;
  Users   := UserMgr.GetAllUsers;
  try
    JSONArray := TJSONArray.Create;
    try
      for User in Users do
      begin
        JSONObject := TJSONObject.Create;
        JSONObject.AddPair('id',       TJSONNumber.Create(User.ID));
        JSONObject.AddPair('username', User.Username);
        JSONObject.AddPair('email',    User.Email);
        JSONObject.AddPair('role',     User.Role);
        JSONObject.AddPair('active',   TJSONBool.Create(User.Active));
        JSONArray.AddElement(JSONObject);
      end;

      Response.Content     := JSONArray.ToString;
      Response.ContentType := 'application/json';
    finally
      JSONArray.Free;
    end;
  finally
    Users.Free;
    UserMgr.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemDeleteUserAction(
  Sender: TObject;
  Request: TWebRequest;
  Response: TWebResponse;
  var Handled: Boolean);
var
  UserMgr:  TUserManager;
  UserID:   Integer;
  Actor:    TUser;
begin
  Handled := True;

  UserID := StrToIntDef(
    Copy(Request.PathInfo, Length('/users/') + 1, MaxInt),
    -1
  );

  if UserID <= 0 then
  begin
    Response.StatusCode  := 400;
    Response.ContentType := 'application/json';
    Response.Content     := '{"success":false,"error":"Invalid user id"}';
    Exit;
  end;

  Actor := ResolveCurrentUser(Request.QueryFields.Values['currentuser']);
  try
    UserMgr := TUserManager.Create;
    try
      UserMgr.DeleteUser(UserID, Actor);
    finally
      UserMgr.Free;
    end;
  finally
    Actor.Free;
  end;

  Response.StatusCode  := 200;
  Response.ContentType := 'application/json';
  Response.Content     := '{"success":true}';
end;


procedure TWebModule1.WebModule1WebActionItemUpdateUserAction(
  Sender: TObject;
  Request: TWebRequest;
  Response: TWebResponse;
  var Handled: Boolean);

  function GetJSONBoolean(AObj: TJSONObject; const AName: string; ADefault: Boolean): Boolean;
  var
    V: TJSONValue;
  begin
    Result := ADefault;
    V := AObj.GetValue(AName);
    if Assigned(V) then
      Result := SameText(V.Value, 'true');
  end;

var
  UserMgr: TUserManager;
  JSONObj: TJSONObject;
  UserID: Integer;
  Username, Email, Role, Password: string;
  Active: Boolean;
  Actor: TUser;
begin
  Handled := True;
  Actor := nil;
  UserMgr := nil;

  if Request.Method <> 'PUT' then
  begin
    Response.StatusCode := 405;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Method not allowed"}';
    Exit;
  end;

  JSONObj := TJSONObject.ParseJSONValue(Request.Content) as TJSONObject;
  if not Assigned(JSONObj) then
  begin
    Response.StatusCode := 400;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Invalid JSON"}';
    Exit;
  end;

  try
    UserID := JSONObj.GetValue<Integer>('id');
    Username := JSONObj.GetValue<string>('username');
    Email := JSONObj.GetValue<string>('email');
    Role := JSONObj.GetValue<string>('role');
    Password := JSONObj.GetValue<string>('password');
    Active := GetJSONBoolean(JSONObj, 'active', True);

    Actor := ResolveCurrentUser(JSONObj.GetValue<string>('currentuser'));

    UserMgr := TUserManager.Create;
    try
      UserMgr.UpdateUser(UserID, Username, Email, Role, Password, Active, Actor);
    finally
      UserMgr.Free;
    end;

    Response.StatusCode := 200;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":true}';
  finally
    Actor.Free;
    JSONObj.Free;
  end;
end;


procedure TWebModule1.WebModule1WebActionItemAddUserAction(
  Sender: TObject;
  Request: TWebRequest;
  Response: TWebResponse;
  var Handled: Boolean);

  function GetJSONString(AObj: TJSONObject; const AName: string): string;
  var
    V: TJSONValue;
  begin
    Result := '';
    V := AObj.GetValue(AName);
    if Assigned(V) then
      Result := V.Value;
  end;

  function GetJSONBoolean(AObj: TJSONObject; const AName: string; ADefault: Boolean): Boolean;
  var
    V: TJSONValue;
  begin
    Result := ADefault;
    V := AObj.GetValue(AName);
    if Assigned(V) then
      Result := SameText(V.Value, 'true');
  end;

var
  UserMgr: TUserManager;
  JSONObj: TJSONObject;
  Username, Email, Role, Password: string;
  Active: Boolean;
  Actor: TUser;
begin
  Handled := True;
  Actor := nil;
  UserMgr := nil;

  if Request.Method <> 'POST' then
  begin
    Response.StatusCode := 405;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Method not allowed"}';
    Exit;
  end;

  JSONObj := TJSONObject.ParseJSONValue(Request.Content) as TJSONObject;
  if not Assigned(JSONObj) then
  begin
    Response.StatusCode := 400;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Invalid JSON"}';
    Exit;
  end;

  try
    Username := GetJSONString(JSONObj, 'username');
    Email := GetJSONString(JSONObj, 'email');
    Role := GetJSONString(JSONObj, 'role');
    Password := GetJSONString(JSONObj, 'password');
    Active := GetJSONBoolean(JSONObj, 'active', True);

    if (Username = '') or (Email = '') or (Password = '') then
    begin
      Response.StatusCode := 400;
      Response.ContentType := 'application/json';
      Response.Content := '{"success":false,"error":"Missing required fields"}';
      Exit;
    end;

    Actor := ResolveCurrentUser(GetJSONString(JSONObj, 'currentuser'));

    UserMgr := TUserManager.Create;
    try
      if UserMgr.UserExists(Username, Email) then
      begin
        Response.StatusCode := 409;
        Response.ContentType := 'application/json';
        Response.Content := '{"success":false,"error":"Username or email already exists"}';
        Exit;
      end;

      UserMgr.CreateUser(Username, Email, Role, Password, Active, Actor);
    finally
      UserMgr.Free;
    end;

    Response.StatusCode := 201;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":true}';
  finally
    Actor.Free;
    JSONObj.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemGetRolesAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  RoleMgr:          TRoleManager;
  Roles:            TList<TRole>;
  Role:             TRole;
  JSONArray:        TJSONArray;
  JSONObject:       TJSONObject;
  PermissionsArray: TJSONArray;
  Permission:       string;
begin
  Handled := True;

  RoleMgr := TRoleManager.Create;
  try
    Roles := RoleMgr.GetAllRoles;
    try
      JSONArray := TJSONArray.Create;
      try
        for Role in Roles do
        begin
          JSONObject := TJSONObject.Create;
          JSONObject.AddPair('id',        TJSONNumber.Create(Role.ID));
          JSONObject.AddPair('roleName',  Role.RoleName);
          JSONObject.AddPair('userCount', TJSONNumber.Create(Role.UserCount));

          PermissionsArray := TJSONArray.Create;
          for Permission in Role.Permissions do
            PermissionsArray.Add(Permission);
          JSONObject.AddPair('permissions', PermissionsArray);

          JSONArray.AddElement(JSONObject);
        end;

        Response.StatusCode  := 200;
        Response.ContentType := 'application/json';
        Response.Content     := JSONArray.ToJSON;
      finally
        JSONArray.Free;
      end;
    finally
      for Role in Roles do
        Role.Free;
      Roles.Free;
    end;
  finally
    RoleMgr.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemAddRoleAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  RoleMgr: TRoleManager;
  JSONObj: TJSONObject;
  PermissionsArray: TJSONArray;
  Permissions: TArray<string>;
  RoleName: string;
  Actor: TUser;
  I: Integer;
begin
  Handled := True;
  Actor := nil;
  RoleMgr := nil;

  if Request.Method <> 'POST' then
  begin
    Response.StatusCode := 405;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Method not allowed"}';
    Exit;
  end;

  JSONObj := TJSONObject.ParseJSONValue(Request.Content) as TJSONObject;
  if not Assigned(JSONObj) then
  begin
    Response.StatusCode := 400;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":false,"error":"Invalid JSON"}';
    Exit;
  end;

  try
    RoleName := JSONObj.GetValue<string>('roleName');
    PermissionsArray := JSONObj.FindValue('permissions') as TJSONArray;

    if Assigned(PermissionsArray) then
    begin
      SetLength(Permissions, PermissionsArray.Count);
      for I := 0 to PermissionsArray.Count - 1 do
        Permissions[I] := PermissionsArray.Items[I].Value;
    end
    else
      SetLength(Permissions, 0);

    if Assigned(JSONObj.FindValue('currentuser')) then
      Actor := ResolveCurrentUser(JSONObj.GetValue<string>('currentuser'));

    RoleMgr := TRoleManager.Create;
    try
      RoleMgr.CreateRole(RoleName, Permissions, Actor);
    finally
      RoleMgr.Free;
    end;

    Response.StatusCode := 201;
    Response.ContentType := 'application/json';
    Response.Content := '{"success":true}';
  finally
    Actor.Free;
    JSONObj.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemUpdateRoleAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  RoleMgr:          TRoleManager;
  JSONObj:          TJSONObject;
  PermissionsArray: TJSONArray;
  Permissions:      TArray<string>;
  RoleID:           Integer;
  RoleName:         string;
  Actor:            TUser;
  I:                Integer;
begin
  Handled := True;

  if Request.Method <> 'PUT' then
  begin
    Response.StatusCode  := 405;
    Response.ContentType := 'application/json';
    Response.Content     := '{"success":false,"error":"Method not allowed"}';
    Exit;
  end;

  JSONObj := TJSONObject.ParseJSONValue(Request.Content) as TJSONObject;
  if not Assigned(JSONObj) then
  begin
    Response.StatusCode  := 400;
    Response.ContentType := 'application/json';
    Response.Content     := '{"success":false,"error":"Invalid JSON"}';
    Exit;
  end;

  try
    RoleID           := JSONObj.GetValue<Integer>('id');
    RoleName         := JSONObj.GetValue<string>('roleName');
    PermissionsArray := JSONObj.FindValue('permissions') as TJSONArray;

    if Assigned(PermissionsArray) then
    begin
      SetLength(Permissions, PermissionsArray.Count);
      for I := 0 to PermissionsArray.Count - 1 do
        Permissions[I] := PermissionsArray.Items[I].Value;
    end
    else
      SetLength(Permissions, 0);

    Actor := ResolveCurrentUser(JSONObj.GetValue<string>('currentuser'));
    try
      RoleMgr := TRoleManager.Create;
      try
        RoleMgr.UpdateRole(RoleID, RoleName, Permissions, Actor);
      finally
        RoleMgr.Free;
      end;
    finally
      Actor.Free;
    end;

    Response.StatusCode  := 200;
    Response.ContentType := 'application/json';
    Response.Content     := '{"success":true}';
  finally
    JSONObj.Free;
  end;
end;

procedure TWebModule1.WebModule1WebActionItemDeleteRoleAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  RoleMgr: TRoleManager;
  RoleID:  Integer;
  Actor:   TUser;
  S:       string;
begin
  Handled := True;

  S      := Copy(Request.PathInfo, Length('/roles/') + 1, MaxInt);
  RoleID := StrToIntDef(S, -1);

  if RoleID <= 0 then
  begin
    Response.StatusCode  := 400;
    Response.ContentType := 'application/json';
    Response.Content     := '{"success":false,"error":"Invalid role id"}';
    Exit;
  end;

  Actor := ResolveCurrentUser(Request.QueryFields.Values['currentuser']);
  try
    RoleMgr := TRoleManager.Create;
    try
      RoleMgr.DeleteRole(RoleID, Actor);
    finally
      RoleMgr.Free;
    end;
  finally
    Actor.Free;
  end;

  Response.StatusCode  := 200;
  Response.ContentType := 'application/json';
  Response.Content     := '{"success":true}';
end;

procedure TWebModule1.WebModule1WebActionItemCustomerCreateAction(Sender: TObject;
  Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  LRequestJSON:  TJSONObject;
  LResponseJSON: TJSONObject;
  LDataAccess:   TCustomerDataAccess;
  Actor:         TUser;
  CustomerID:    Integer;

begin
  OutputDebugString(PChar('*** CUSTOMER CREATE HIT ***'));
  OutputDebugString(PChar('PATH: '   + Request.PathInfo));
  OutputDebugString(PChar('METHOD: ' + Request.Method));

  LRequestJSON := TJSONObject.ParseJSONValue(Request.Content) as TJSONObject;

  if not Assigned(LRequestJSON) then
  begin
    Response.StatusCode  := 400;
    Response.ContentType := 'application/json';
    Response.Content     := '{"error":"Virheellinen JSON-data"}';
    Handled := True;
    Exit;
  end;

  LDataAccess := TCustomerDataAccess.Create;
  Actor := ResolveCurrentUser(LRequestJSON.GetValue<string>('currentuser'));
  try
    try
      LResponseJSON := LDataAccess.CreateCustomer(
        LRequestJSON.GetValue<string>('name'),
        LRequestJSON.GetValue<string>('contact_person'),
        LRequestJSON.GetValue<string>('phone_number'),
        LRequestJSON.GetValue<string>('email'),
        LRequestJSON.GetValue<Boolean>('status')
      );

      CustomerID := LResponseJSON.GetValue<Integer>('id');  // <- lisätään

      TAuditManager.Log(                                    // <- lisätään
        'CREATE',
        'Customer',
        CustomerID,
        'Uusi asiakas luotu: ' + LRequestJSON.GetValue<string>('name'),
        Actor
      );

      Response.Content     := LResponseJSON.ToJSON;
      Response.StatusCode  := 201;
      Response.ContentType := 'application/json';
      LResponseJSON.Free;
    except
      on E: Exception do
      begin
        Response.StatusCode  := 500;
        Response.ContentType := 'application/json';
        Response.Content     := '{"status":"error","message":"' + E.Message + '"}';
      end;
    end;
  finally
    Actor.Free;         // <- lisätään
    LDataAccess.Free;
    LRequestJSON.Free;
    Handled := True;
  end;
end;

end.
