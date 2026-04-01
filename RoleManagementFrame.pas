unit RoleManagementFrame;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.Rtti,
  System.UITypes,FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls, FMX.Grid, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Dialogs,
  REST.Types, REST.Client, Data.Bind.Components, Data.Bind.ObjectScope,
  FMX.Grid.Style, FMX.ScrollBox, AddRoleFormFMX;

type
  TRoleManagement = class(TFrame)
    Layout1: TLayout;
    btnAddRole: TButton;
    btnEditRole: TButton;
    btnDeleteRole: TButton;
    RoleGrid: TGrid;
    ColRoleName: TStringColumn;
    ColUserCount: TStringColumn;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    procedure btnAddRoleClick(Sender: TObject);
    procedure btnEditRoleClick(Sender: TObject);
    procedure btnDeleteRoleClick(Sender: TObject);
    procedure RoleGridGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
  private
    FGridData: TArray<TArray<string>>;
    procedure LoadRoles;
    procedure ParseRoleJSON(const JSON: string);
    function GetCellValue(ACol, ARow: Integer): string;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadData;
  end;

implementation

{$R *.fmx}

uses
  System.JSON, UserSessionFMX;

constructor TRoleManagement.Create(AOwner: TComponent);
begin
  inherited;

  RESTRequest1.Client := RESTClient1;
  RESTRequest1.Response := RESTResponse1;
  RESTClient1.BaseURL := 'http://localhost:8080';
  RESTClient1.ConnectTimeout := 5000;
  RESTClient1.ReadTimeout := 15000;

  RoleGrid.OnGetValue := RoleGridGetValue;

  colRoleName.Header := 'Rooli';
  colUserCount.Header := 'Käyttäjien määrä';
end;

procedure TRoleManagement.LoadData;
begin
  Visible := True;
  BringToFront;

  Layout1.Visible := True;
  RoleGrid.Visible := True;
  btnAddRole.Visible := True;
  btnEditRole.Visible := True;
  btnDeleteRole.Visible := True;

  LoadRoles;
end;

procedure TRoleManagement.LoadRoles;
begin
  if not Assigned(RESTRequest1.Client) then
    RESTRequest1.Client := RESTClient1;
  if not Assigned(RESTRequest1.Response) then
    RESTRequest1.Response := RESTResponse1;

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

  ShowMessage(
    'Status: ' + IntToStr(RESTResponse1.StatusCode) + sLineBreak +
    'Content: ' + RESTResponse1.Content
  );

  if RESTResponse1.StatusCode = 200 then
    ParseRoleJSON(RESTResponse1.Content)
  else
    ShowMessage('Virhe haettaessa rooleja (' +
      IntToStr(RESTResponse1.StatusCode) + '): ' +
      RESTResponse1.Content);
end;

procedure TRoleManagement.ParseRoleJSON(const JSON: string);
var
  JSONArray: TJSONArray;
  JSONValue: TJSONValue;
  i: Integer;
begin
  JSONArray := TJSONObject.ParseJSONValue(JSON) as TJSONArray;
  if not Assigned(JSONArray) then
  begin
    ShowMessage('Palvelin ei palauttanut rooleja taulukkona.' + sLineBreak + JSON);
    Exit;
  end;

  try
    SetLength(FGridData, JSONArray.Count);

    for i := 0 to JSONArray.Count - 1 do
    begin
      JSONValue := JSONArray.Items[i];
      SetLength(FGridData[i], 2);
      FGridData[i][0] := JSONValue.GetValue<string>('roleName', '');
      FGridData[i][1] := JSONValue.GetValue<string>('userCount', '0');
    end;

    RoleGrid.BeginUpdate;
    try
      RoleGrid.RowCount := Length(FGridData);
      RoleGrid.Repaint;
    finally
      RoleGrid.EndUpdate;
    end;
  finally
    JSONArray.Free;
  end;
end;

procedure TRoleManagement.RoleGridGetValue(Sender: TObject; const ACol,
  ARow: Integer; var Value: TValue);
begin
  if (ARow < Length(FGridData)) and (ACol < Length(FGridData[ARow])) then
    Value := FGridData[ARow][ACol]
  else
    Value := '';
end;

function TRoleManagement.GetCellValue(ACol, ARow: Integer): string;
begin
  if (ARow < Length(FGridData)) and (ACol < Length(FGridData[ARow])) then
    Result := FGridData[ARow][ACol]
  else
    Result := '';
end;

procedure TRoleManagement.btnAddRoleClick(Sender: TObject);
var
  RoleForm: TAddRoleForm;
  PermissionsJSON: string;
  P: string;
  I: Integer;
begin
  RoleForm := TAddRoleForm.Create(Self);
  try
    RoleForm.Caption := 'Luo rooli';

    if RoleForm.ShowModal = mrOk then
    begin
      PermissionsJSON := '[';
      for I := 0 to High(RoleForm.Permissions) do
      begin
        if I > 0 then
          PermissionsJSON := PermissionsJSON + ',';
        PermissionsJSON := PermissionsJSON + '"' + RoleForm.Permissions[I] + '"';
      end;
      PermissionsJSON := PermissionsJSON + ']';

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'roles';
      RESTRequest1.Method := rmPOST;
      RESTRequest1.AddBody(
        Format(
          '{"roleName":"%s","permissions":%s}',
          [RoleForm.RoleName, PermissionsJSON]
        ),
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


procedure TRoleManagement.btnEditRoleClick(Sender: TObject);
var
  RoleForm: TAddRoleForm;
  PermissionsJSON: string;
  RoleID: string;
  RoleName: string;
  I: Integer;
begin
  if RoleGrid.Row < 0 then
  begin
    ShowMessage('Valitse muokattava rooli.');
    Exit;
  end;

  RoleID := GetCellValue(0, RoleGrid.Row);     // ID
  RoleName := GetCellValue(1, RoleGrid.Row);   // RoleName

  RoleForm := TAddRoleForm.Create(Self);
  try
    RoleForm.Caption := 'Muokkaa roolia';
    RoleForm.edtRoleName.Text := RoleName;

    // Jos sinulla ei vielä ole backendistä oikeuksien hakua roolille,
    // tämä kohta voidaan jättää myöhemmin täydennettäväksi.
    // Tässä vaiheessa formi aukeaa tyhjin checkboxein,
    // ellei niitä ladata erikseen.

    if RoleForm.ShowModal = mrOk then
    begin
      PermissionsJSON := '[';
      for I := 0 to High(RoleForm.Permissions) do
      begin
        if I > 0 then
          PermissionsJSON := PermissionsJSON + ',';
        PermissionsJSON := PermissionsJSON + '"' + RoleForm.Permissions[I] + '"';
      end;
      PermissionsJSON := PermissionsJSON + ']';

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'roles';
      RESTRequest1.Method := rmPUT;
      RESTRequest1.AddBody(
        Format(
          '{"id":%s,"roleName":"%s","permissions":%s}',
          [RoleID, RoleForm.RoleName, PermissionsJSON]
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


procedure TRoleManagement.btnDeleteRoleClick(Sender: TObject);
var
  SelRow: Integer;
  RoleName: string;
begin
  SelRow := RoleGrid.Row;

  if SelRow < 0 then
  begin
    ShowMessage('Valitse poistettava rooli.');
    Exit;
  end;

  RoleName := GetCellValue(0, SelRow);

  if SameText(RoleName, 'Admin') then
  begin
    ShowMessage('Admin-roolia ei voi poistaa.');
    Exit;
  end;

  ShowMessage('Tähän tehdään roolin poisto: ' + RoleName);
end;

end.
