unit UserManagementFrame;

interface

uses
  System.SysUtils, System.Variants, System.Classes, System.Generics.Collections,
  System.UITypes,
  FMX.Forms, FMX.Controls, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Grid, FMX.Grid.Style, FMX.ScrollBox,
  FMX.Types, FMX.Dialogs, FMX.Layouts,
  REST.Types, REST.Client, Data.Bind.Components, Data.Bind.ObjectScope,
  System.Rtti, FMX.DialogService;

type
  TUserManagementFrame = class(TFrame)
    Layout1: TLayout;
    UserGrid: TGrid;
    colID: TStringColumn;
    colUsername: TStringColumn;
    colEmail: TStringColumn;
    colRole: TStringColumn;
    colActive: TStringColumn;
    btnAdd: TButton;
    btnEdit: TButton;
    btnDelete: TButton;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    procedure btnAddClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnEditClick(Sender: TObject);
    procedure btnRoleManagementClick(Sender: TObject);
    procedure UserGridGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
  private
    FGridData: TArray<TArray<string>>;
    procedure LoadUsers;
    procedure ParseUserJSON(const JSON: string);
    function GetCellValue(ACol, ARow: Integer): string;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadData;
  end;

implementation

{$R *.fmx}

uses
  System.JSON,
  UserSessionFMX,
  AddUserFormFMX,
  RoleManagementFrame,
  firstScreenFMX;

constructor TUserManagementFrame.Create(AOwner: TComponent);
begin
  inherited;

  // Linkit� REST-komponentit heti alussa
  RESTRequest1.Client := RESTClient1;
  RESTRequest1.Response := RESTResponse1;
  RESTClient1.BaseURL := 'http://localhost:8080';
  RESTClient1.ConnectTimeout := 5000;
  RESTClient1.ReadTimeout := 15000;

  UserGrid.OnGetValue := UserGridGetValue;

  colID.Header := 'ID';
  colUsername.Header := 'Käyttäjänimi';
  colEmail.Header := 'Sähköposti';
  colRole.Header := 'Rooli';
  colActive.Header := 'Aktiivinen';
end;

procedure TUserManagementFrame.LoadData;
begin
  Visible := True;
  BringToFront;

  Layout1.Visible := True;
  UserGrid.Visible := True;
  btnAdd.Visible := True;
  btnEdit.Visible := True;
  btnDelete.Visible := True;

  LoadUsers;
end;

procedure TUserManagementFrame.LoadUsers;
begin
  // Varmista linkitys (vaikka tehty jo konstruktorissa)
  if not Assigned(RESTRequest1.Client) then
    RESTRequest1.Client := RESTClient1;
  if not Assigned(RESTRequest1.Response) then
    RESTRequest1.Response := RESTResponse1;

  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'users';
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
    ParseUserJSON(RESTResponse1.Content)
  else
    ShowMessage('Virhe haettaessa käyttäjiä  (' +
      IntToStr(RESTResponse1.StatusCode) + '): ' +
      RESTResponse1.Content);
end;

procedure TUserManagementFrame.ParseUserJSON(const JSON: string);
var
  JSONArray: TJSONArray;
  JSONValue: TJSONValue;
  i: Integer;
begin
  JSONArray := TJSONObject.ParseJSONValue(JSON) as TJSONArray;
  if not Assigned(JSONArray) then
  begin
    ShowMessage('Palvelin ei palauttanut käyttäjälistaa taulukkona.' + sLineBreak + JSON);
    Exit;
  end;

  try
    SetLength(FGridData, JSONArray.Count);

    for i := 0 to JSONArray.Count - 1 do
    begin
      JSONValue := JSONArray.Items[i];
      SetLength(FGridData[i], 5);
      FGridData[i][0] := JSONValue.GetValue<string>('id', '');
      FGridData[i][1] := JSONValue.GetValue<string>('username', '');
      FGridData[i][2] := JSONValue.GetValue<string>('email', '');
      FGridData[i][3] := JSONValue.GetValue<string>('role', '');
      FGridData[i][4] := JSONValue.GetValue<string>('active', '');
    end;

    UserGrid.BeginUpdate;
    try
      UserGrid.RowCount := Length(FGridData);
      UserGrid.Repaint;
    finally
      UserGrid.EndUpdate;
    end;
  finally
    JSONArray.Free;
  end;
end;

procedure TUserManagementFrame.UserGridGetValue(Sender: TObject;
  const ACol, ARow: Integer; var Value: TValue);
begin
  if (ARow < Length(FGridData)) and (ACol < Length(FGridData[ARow])) then
    Value := FGridData[ARow][ACol]
  else
    Value := '';
end;

function TUserManagementFrame.GetCellValue(ACol, ARow: Integer): string;
begin
  if (ARow < Length(FGridData)) and (ACol < Length(FGridData[ARow])) then
    Result := FGridData[ARow][ACol]
  else
    Result := '';
end;

procedure TUserManagementFrame.btnAddClick(Sender: TObject);
var
  AddForm: TForm5;
begin
  AddForm := TForm5.Create(Self);
  try
    if AddForm.ShowModal = mrOk then
    begin
      // Varmista linkitys
      if not Assigned(RESTRequest1.Client) then
        RESTRequest1.Client := RESTClient1;
      if not Assigned(RESTRequest1.Response) then
        RESTRequest1.Response := RESTResponse1;

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'users/add';
      RESTRequest1.Method := rmPOST;
      RESTRequest1.AddBody(
        Format('{"username":"%s","email":"%s","password":"%s","role":"%s"}',
          [AddForm.Username, AddForm.Email, AddForm.Password, AddForm.cmbRole.Text]),
        ctAPPLICATION_JSON
      );
      RESTRequest1.Execute;

      if RESTResponse1.StatusCode = 201 then
        LoadUsers
      else
        ShowMessage('Käyttäjän lisääminen epäonnistui: ' + RESTResponse1.Content);
    end;
  finally
    AddForm.Free;
  end;
end;

procedure TUserManagementFrame.btnDeleteClick(Sender: TObject);
var
  UserID: string;
  SelRow: Integer;
begin
  SelRow := UserGrid.Row;

  if SelRow < 0 then
  begin
    ShowMessage('Valitse poistettava käyttäjä');
    Exit;
  end;

  UserID := GetCellValue(0, SelRow);

  TDialogService.MessageDialog(
    'Poistetaanko käyttäjä ID ' + UserID + '?',
    TMsgDlgType.mtConfirmation,
    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
    TMsgDlgBtn.mbNo,
    0,
    procedure(const AResult: TModalResult)
    begin
      if AResult <> mrYes then
        Exit;

      // Varmista linkitys
      if not Assigned(RESTRequest1.Client) then
        RESTRequest1.Client := RESTClient1;
      if not Assigned(RESTRequest1.Response) then
        RESTRequest1.Response := RESTResponse1;

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'users/' + UserID;
      RESTRequest1.Method := rmDELETE;
      RESTRequest1.Execute;

      if RESTResponse1.StatusCode = 200 then
        LoadUsers
      else
        ShowMessage('Poisto epäonnistui: ' + RESTResponse1.Content);
    end
  );
end;

procedure TUserManagementFrame.btnEditClick(Sender: TObject);
var
  EditForm: TForm5;
  UserID, Role: string;
  SelRow: Integer;
begin
  SelRow := UserGrid.Row;

  if SelRow < 0 then
  begin
    ShowMessage('Valitse muokattava käyttäjä');
    Exit;
  end;

  UserID := GetCellValue(0, SelRow);

  EditForm := TForm5.Create(Self);
  try
    EditForm.Caption := 'Muokkaa käyttäjää';
    EditForm.edtUsername.Text := GetCellValue(1, SelRow);
    EditForm.edtEmail.Text    := GetCellValue(2, SelRow);
    EditForm.edtPassword.Text := '';

    EditForm.LoadRolesToCombo;

    if EditForm.cmbRole.Items.IndexOf(Role) >= 0 then
      EditForm.cmbRole.ItemIndex := EditForm.cmbRole.Items.IndexOf(Role)
    else
      EditForm.cmbRole.ItemIndex := 0;

    if EditForm.ShowModal = mrOk then
    begin
      // Varmista linkitys
      if not Assigned(RESTRequest1.Client) then
        RESTRequest1.Client := RESTClient1;
      if not Assigned(RESTRequest1.Response) then
        RESTRequest1.Response := RESTResponse1;

      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'users';
      RESTRequest1.Method := rmPUT;
      RESTRequest1.AddBody(
        Format(
          '{"id":%s,"username":"%s","email":"%s","role":"%s"}',
          [UserID, EditForm.edtUsername.Text, EditForm.edtEmail.Text, EditForm.cmbRole.Text]
        ),
        ctAPPLICATION_JSON
      );
      RESTRequest1.Execute;

      if RESTResponse1.StatusCode = 200 then
        LoadUsers
      else
        ShowMessage('Muokkaus epäonnistui: ' + RESTResponse1.Content);
    end;
  finally
    EditForm.Free;
  end;
end;

procedure TUserManagementFrame.btnRoleManagementClick(Sender: TObject);
var
  RoleFrame: TFrame;
begin
  RoleFrame := nil;

  if not TUserSessionFMX.HasPermission('tab.users') then
  begin
    ShowMessage('Sinulla ei ole oikeuksia roolien hallintaan.');
    Exit;
  end;

  if (Self.Owner is TfirstScreen) then
  begin
    RoleFrame := TfirstScreen(Self.Owner).OpenFrame(TRoleManagement);
  end;

  if Assigned(RoleFrame) then
    TRoleManagement(RoleFrame).LoadData;

   //TFirstScreenFMX(Self.Owner).OpenFrame(TRoleManagement);
  (*Self.Visible := False;

  RoleFrame := TRoleManagement.Create(Self.Parent);
  try
    RoleFrame.Parent := Self.Parent;
    RoleFrame.Align := TAlignLayout.Client;
    RoleFrame.Visible := True;
    RoleFrame.BringToFront;
    RoleFrame.LoadData;
  except
    RoleFrame.Free;
    Self.Visible := True;
    raise;
  end; *)
end;

end.

