unit RoleLayoutFrame;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Generics.Collections, System.UITypes,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Layouts, FMX.Objects, FMX.Controls.Presentation, FMX.ScrollBox,
  REST.Types, REST.Client, Data.Bind.Components, Data.Bind.ObjectScope,
  AddRoleFormFMX, UserSessionFMX;

type
  TRoleItem = record
    ID: Integer;
    RoleName: string;
    UserCount: Integer;
    Permissions: TArray<string>;
  end;

  TFrame5 = class(TFrame)
    mainLayout: TLayout;
    headerSection: TLayout;
    titleLabel: TLabel;
    addRoleButton: TRectangle;
    addRoleLabel: TLabel;
    rolesScrollBox: TVertScrollBox;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    procedure addRoleClick(Sender: TObject);
  private
    FRoles: TArray<TRoleItem>;
    procedure LoadRoles;
    procedure ParseRoleJSON(const JSON: string);
    procedure RenderRoles;
    procedure ClearRoleCards;
    procedure CreateRoleCard(const ARole: TRoleItem; ATop: Single);
    procedure EditRoleClick(Sender: TObject);
    procedure DeleteRoleClick(Sender: TObject);
    function BuildPermissionsJSON(const APermissions: TArray<string>): string;
    function PermissionsToFinnishText(const APermissions: TArray<string>): string;
    function GetRolePermissionsByID(ARoleID: Integer): TArray<string>;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadData;
  end;

implementation

{$R *.fmx}

constructor TFrame5.Create(AOwner: TComponent);
begin
  inherited;

  RESTRequest1.Client := RESTClient1;
  RESTRequest1.Response := RESTResponse1;
  RESTClient1.BaseURL := 'http://localhost:8080';
  RESTClient1.ConnectTimeout := 5000;
  RESTClient1.ReadTimeout := 15000;
end;

procedure TFrame5.LoadData;
begin
  Visible := True;
  BringToFront;
  LoadRoles;
end;

procedure TFrame5.LoadRoles;
begin
  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'roles';
  RESTRequest1.Method := rmGET;

  try
    RESTRequest1.Execute;
  except
    on E: Exception do
    begin
      ShowMessage('Virhe yhteydessä palvelimeen: ' + E.Message);
      Exit;
    end;
  end;

  if RESTResponse1.StatusCode = 200 then
    ParseRoleJSON(RESTResponse1.Content)
  else
    ShowMessage('Virhe haettaessa rooleja (' +
      IntToStr(RESTResponse1.StatusCode) + '): ' + RESTResponse1.Content);
end;

procedure TFrame5.ParseRoleJSON(const JSON: string);
var
  JSONArray: TJSONArray;
  JSONValue: TJSONValue;
  PermissionsArray: TJSONArray;
  I, J: Integer;
begin
  JSONArray := TJSONObject.ParseJSONValue(JSON) as TJSONArray;
  if not Assigned(JSONArray) then
  begin
    ShowMessage('Palvelin ei palauttanut rooleja taulukkona.' + sLineBreak + JSON);
    Exit;
  end;

  try
    SetLength(FRoles, JSONArray.Count);

    for I := 0 to JSONArray.Count - 1 do
    begin
      JSONValue := JSONArray.Items[I];
      FRoles[I].ID := JSONValue.GetValue<Integer>('id', 0);
      FRoles[I].RoleName := JSONValue.GetValue<string>('roleName', '');
      FRoles[I].UserCount := JSONValue.GetValue<Integer>('userCount', 0);

      PermissionsArray := JSONValue.GetValue<TJSONArray>('permissions');
      if Assigned(PermissionsArray) then
      begin
        SetLength(FRoles[I].Permissions, PermissionsArray.Count);
        for J := 0 to PermissionsArray.Count - 1 do
          FRoles[I].Permissions[J] := PermissionsArray.Items[J].Value;
      end
      else
        SetLength(FRoles[I].Permissions, 0);
    end;

    RenderRoles;
  finally
    JSONArray.Free;
  end;
end;

procedure TFrame5.ClearRoleCards;
var
  I: Integer;
begin
  for I := rolesScrollBox.Content.ControlsCount - 1 downto 0 do
    rolesScrollBox.Content.Controls[I].Free;
end;

procedure TFrame5.RenderRoles;
var
  I: Integer;
  TopPos: Single;
begin
  ClearRoleCards;

  TopPos := 8;

  for I := 0 to High(FRoles) do
  begin
    CreateRoleCard(FRoles[I], TopPos);
    TopPos := TopPos + 170;
  end;
end;

procedure TFrame5.CreateRoleCard(const ARole: TRoleItem; ATop: Single);
var
  Card: TRectangle;
  RoleNameLbl: TLabel;
  UserCountLbl: TLabel;
  RightsLbl: TLabel;
  EditBtn: TRectangle;
  EditLbl: TLabel;
  DeleteBtn: TRectangle;
  DeleteLbl: TLabel;
begin
  Card := TRectangle.Create(Self);
  Card.Parent := rolesScrollBox;
  Card.Align := TAlignLayout.None;
  Card.Position.X := 10;
  Card.Position.Y := ATop;
  Card.Width := rolesScrollBox.Width - 20;
  Card.Height := 150;
  Card.XRadius := 12;
  Card.YRadius := 12;
  Card.Fill.Color := $FFF7F9FB;
  Card.Stroke.Color := $FFD9E2EC;
  Card.Tag := ARole.ID;
  Card.TagString := ARole.RoleName;

  RoleNameLbl := TLabel.Create(Card);
  RoleNameLbl.Parent := Card;
  RoleNameLbl.Position.X := 16;
  RoleNameLbl.Position.Y := 12;
  RoleNameLbl.Text := ARole.RoleName;
  RoleNameLbl.TextSettings.Font.Size := 18;
  RoleNameLbl.TextSettings.Font.Style := [TFontStyle.fsBold];

  UserCountLbl := TLabel.Create(Card);
  UserCountLbl.Parent := Card;
  UserCountLbl.Position.X := 16;
  UserCountLbl.Position.Y := 44;
  UserCountLbl.Width := 180;
  UserCountLbl.Text := 'Käyttäjiä: ' + ARole.UserCount.ToString;

  RightsLbl := TLabel.Create(Card);
  RightsLbl.Parent := Card;
  RightsLbl.Position.X := 16;
  RightsLbl.Position.Y := 70;
  RightsLbl.Width := Card.Width - 32;
  RightsLbl.Height := 32;
  RightsLbl.WordWrap := True;
  RightsLbl.Text := PermissionsToFinnishText(ARole.Permissions);

  EditBtn := TRectangle.Create(Card);
  EditBtn.Parent := Card;
  EditBtn.Position.X := Card.Width - 220;
  EditBtn.Position.Y := 108;
  EditBtn.Width := 90;
  EditBtn.Height := 30;
  EditBtn.XRadius := 8;
  EditBtn.YRadius := 8;
  EditBtn.Fill.Color := $FF00BBA7;
  EditBtn.Stroke.Kind := TBrushKind.None;
  EditBtn.Tag := ARole.ID;
  EditBtn.TagString := ARole.RoleName;
  EditBtn.OnClick := EditRoleClick;

  EditLbl := TLabel.Create(EditBtn);
  EditLbl.Parent := EditBtn;
  EditLbl.Align := TAlignLayout.Client;
  EditLbl.Text := 'Muokkaa';
  EditLbl.TextSettings.HorzAlign := TTextAlign.Center;
  EditLbl.TextSettings.VertAlign := TTextAlign.Center;
  EditLbl.HitTest := False;

  DeleteBtn := TRectangle.Create(Card);
  DeleteBtn.Parent := Card;
  DeleteBtn.Position.X := Card.Width - 115;
  DeleteBtn.Position.Y := 108;
  DeleteBtn.Width := 90;
  DeleteBtn.Height := 30;
  DeleteBtn.XRadius := 8;
  DeleteBtn.YRadius := 8;
  DeleteBtn.Fill.Color := $FFE57373;
  DeleteBtn.Stroke.Kind := TBrushKind.None;
  DeleteBtn.Tag := ARole.ID;
  DeleteBtn.TagString := ARole.RoleName;
  DeleteBtn.OnClick := DeleteRoleClick;

  DeleteLbl := TLabel.Create(DeleteBtn);
  DeleteLbl.Parent := DeleteBtn;
  DeleteLbl.Align := TAlignLayout.Client;
  DeleteLbl.Text := 'Poista';
  DeleteLbl.TextSettings.HorzAlign := TTextAlign.Center;
  DeleteLbl.TextSettings.VertAlign := TTextAlign.Center;
  DeleteLbl.HitTest := False;
end;

function TFrame5.PermissionsToFinnishText(const APermissions: TArray<string>): string;
var
  S: string;
  List: TStringList;
begin
  List := TStringList.Create;
  try
    for S in APermissions do
    begin
      if SameText(S, 'tab.overview') then
        List.Add('Yleisnäkymä')
      else if SameText(S, 'tab.users') then
        List.Add('Käyttäjähallinta')
      else if SameText(S, 'tab.masterdata') then
        List.Add('Master data')
      else if SameText(S, 'tab.parameters') then
        List.Add('Parametrit')
      else if SameText(S, 'tab.audit') then
        List.Add('Auditointi')
      else if SameText(S, 'tab.settings') then
        List.Add('Asetukset')
      else
        List.Add(S);
    end;

    Result := List.CommaText;
    Result := StringReplace(Result, ',', ', ', [rfReplaceAll]);
  finally
    List.Free;
  end;
end;

function TFrame5.BuildPermissionsJSON(const APermissions: TArray<string>): string;
var
  I: Integer;
begin
  Result := '[';
  for I := 0 to High(APermissions) do
  begin
    if I > 0 then
      Result := Result + ',';
    Result := Result + '"' + APermissions[I] + '"';
  end;
  Result := Result + ']';
end;

procedure TFrame5.addRoleClick(Sender: TObject);
var
  RoleForm: TAddRoleForm;
  PermissionsJSON: string;
begin
  RoleForm := TAddRoleForm.Create(Self);
  try
    RoleForm.Caption := 'Luo rooli';

    if RoleForm.ShowModal = mrOk then
    begin
      PermissionsJSON := BuildPermissionsJSON(RoleForm.Permissions);

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'roles';
      RESTRequest1.Method := rmPOST;
      RESTRequest1.AddBody(
        Format('{"roleName":"%s","permissions":%s,"currentuser":"%s"}',
          [RoleForm.RoleName, PermissionsJSON, TUserSessionFMX.CurrentUsername]),
        ctAPPLICATION_JSON
      );
      RESTRequest1.Execute;

      if RESTResponse1.StatusCode = 201 then
        LoadRoles
      else
        ShowMessage('Roolin luonti epäonnistui: ' + RESTResponse1.Content);
    end;
  finally
    RoleForm.Free;
  end;
end;

procedure TFrame5.EditRoleClick(Sender: TObject);
var
  RoleForm: TAddRoleForm;
  RoleID: Integer;
  RoleName: string;
  PermissionsJSON: string;
  CurrentPermissions: TArray<string>;
begin
  if not (Sender is TRectangle) then
    Exit;

  RoleID := TRectangle(Sender).Tag;
  RoleName := TRectangle(Sender).TagString;

  CurrentPermissions := GetRolePermissionsByID(RoleID);

  RoleForm := TAddRoleForm.Create(Self);
  try
    RoleForm.Caption := 'Muokkaa roolia';
    RoleForm.LoadRoleData(RoleName, CurrentPermissions);

    if RoleForm.ShowModal = mrOk then
    begin
      PermissionsJSON := BuildPermissionsJSON(RoleForm.Permissions);

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'roles';
      RESTRequest1.Method := rmPUT;
      RESTRequest1.AddBody(
        Format(
          '{"id":%d,"roleName":"%s","permissions":%s,"currentuser":"%s"}',
          [RoleID, RoleForm.RoleName, PermissionsJSON, TUserSessionFMX.CurrentUsername]
        ),
        ctAPPLICATION_JSON
      );

      RESTRequest1.Execute;

      if RESTResponse1.StatusCode = 200 then
        LoadRoles
      else
        ShowMessage('Roolin muokkaus epäonnistui: ' + RESTResponse1.Content);
    end;
  finally
    RoleForm.Free;
  end;
end;

function TFrame5.GetRolePermissionsByID(ARoleID: Integer): TArray<string>;
var
  I: Integer;
begin
  SetLength(Result, 0);

  for I := 0 to High(FRoles) do
  begin
    if FRoles[I].ID = ARoleID then
      Exit(FRoles[I].Permissions);
  end;
end;

procedure TFrame5.DeleteRoleClick(Sender: TObject);
var
  RoleID: Integer;
  RoleName: string;
begin
  if not (Sender is TRectangle) then
    Exit;

  RoleID := TRectangle(Sender).Tag;
  RoleName := TRectangle(Sender).TagString;

  if SameText(RoleName, 'Admin') then
  begin
    ShowMessage('Admin-roolia ei voi poistaa.');
    Exit;
  end;

  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'roles/' + RoleID.ToString;
  RESTRequest1.Method := rmDELETE;
  RESTRequest1.AddBody(
    Format('{"currentuser":"%s"}', [TUserSessionFMX.CurrentUsername]),
    ctAPPLICATION_JSON
  );

  try
    RESTRequest1.Execute;
    if RESTResponse1.StatusCode = 200 then
      LoadRoles
    else
      ShowMessage('Roolin poisto epäonnistui: ' + RESTResponse1.Content);
  except
    on E: Exception do
      ShowMessage('Virhe poistossa: ' + E.Message);
  end;
end;

end.
