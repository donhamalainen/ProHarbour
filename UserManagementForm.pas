unit UserManagementForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, System.Generics.Collections,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Grids,
  REST.Types, REST.Client, Data.Bind.Components, Data.Bind.ObjectScope, AddUserForm;

type
  TUserManagementForm = class(TForm)
    UserGrid: TStringGrid;
    btnAdd: TButton;
    btnEdit: TButton;
    btnDelete: TButton;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    procedure FormShow(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnEditClick(Sender: TObject);
  private
    procedure LoadUsers;
    procedure ParseUserJSON(const JSON: string);
  public
    SessionToken: string;
  end;

var
  UserManagementFormInstance: TUserManagementForm;

implementation

{$R *.dfm}

uses
  System.JSON,
  UserSession;

procedure TUserManagementForm.FormShow(Sender: TObject);
begin
  // Tarkistetaan onko käyttäjä admin
  if TUserSession.CurrentUserRole <> 'admin' then
  begin
    ShowMessage('Sinulla ei ole oikeuksia käyttäjähallintaan');
    Close;
    Exit;
  end;

  RESTClient1.BaseURL := 'http://localhost:8080';

  LoadUsers;
end;

procedure TUserManagementForm.LoadUsers;
begin
  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'users';
  RESTRequest1.Method := rmGET;
  try
    RESTRequest1.Execute;
    if RESTResponse1.StatusCode = 200 then
      ParseUserJSON(RESTResponse1.Content)
    else
      ShowMessage('Virhe haettaessa käyttäjiä: ' + RESTResponse1.Content);
  except
    on E: Exception do
      ShowMessage('Virhe yhteydessä palvelimeen: ' + E.Message);
  end;
end;

procedure TUserManagementForm.ParseUserJSON(const JSON: string);
var
  JSONArray: TJSONArray;
  JSONValue: TJSONValue;
  i: Integer;
begin
  JSONArray := TJSONObject.ParseJSONValue(JSON) as TJSONArray;
  if not Assigned(JSONArray) then
    Exit;

  try
    UserGrid.RowCount := JSONArray.Count + 1;
    UserGrid.ColCount := 4;
    UserGrid.Cells[0,0] := 'ID';
    UserGrid.Cells[1,0] := 'Käyttäjänimi';
    UserGrid.Cells[2,0] := 'Sähköposti';
    UserGrid.Cells[3,0] := 'Rooli';
    UserGrid.Cells[4,0] := 'Aktiivinen';

    for i := 0 to JSONArray.Count - 1 do
    begin
      JSONValue := JSONArray.Items[i];
      UserGrid.Cells[0, i+1] := JSONValue.GetValue<string>('id', '');
      UserGrid.Cells[1, i+1] := JSONValue.GetValue<string>('username', '');
      UserGrid.Cells[2, i+1] := JSONValue.GetValue<string>('email', '');
      UserGrid.Cells[3, i+1] := JSONValue.GetValue<string>('role', '');
      UserGrid.Cells[4, i+1] := JSONValue.GetValue<string>('active', '');
    end;
  finally
    JSONArray.Free;
  end;
end;

procedure TUserManagementForm.btnAddClick(Sender: TObject);
var
  AddForm: TAddUserForm;
begin
  AddForm := TAddUserForm.Create(Self);
  try
    if AddForm.ShowModal = mrOk then
    begin
      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'users/add';
      RESTRequest1.Method := rmPOST;
      RESTRequest1.AddBody(
        Format('{"username":"%s","email":"%s","password":"%s","role":"%s"}',
          [AddForm.Username, AddForm.Email, AddForm.Password, AddForm.cmbRole.Text]),
        ctAPPLICATION_JSON
      );
      RESTRequest1.Execute;

      ShowMessage(
        'Status: ' + RESTResponse1.StatusCode.ToString + sLineBreak +
        'Content: ' + RESTResponse1.Content
      );

      if RESTResponse1.StatusCode = 201 then
        LoadUsers
      else
        ShowMessage('Käyttäjän lisääminen epäonnistui: ' + RESTResponse1.Content);
    end;
  finally
    AddForm.Free;
  end;
end;

procedure TUserManagementForm.btnDeleteClick(Sender: TObject);
var
  UserID: string;
begin
  // Valitaanko rivi?
  if UserGrid.Row <= 0 then
  begin
    ShowMessage('Valitse poistettava käyttäjä');
    Exit;
  end;

  UserID := UserGrid.Cells[0, UserGrid.Row]; // ID-sarake

  if MessageDlg(
    'Poistetaanko käyttäjä ID ' + UserID + '?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'users/' + UserID;
  RESTRequest1.Method := rmDELETE;

  RESTRequest1.Execute;

  if RESTResponse1.StatusCode = 200 then
    LoadUsers
  else
    ShowMessage(
      'Poisto epäonnistui: ' + RESTResponse1.Content
    );
end;

procedure TUserManagementForm.btnEditClick(Sender: TObject);
var
  EditForm: TAddUserForm;
  UserID: string;
  Role: string;
begin
  if UserGrid.Row <= 0 then
  begin
    ShowMessage('Valitse muokattava käyttäjä');
    Exit;
  end;

  UserID := UserGrid.Cells[0, UserGrid.Row];

  EditForm := TAddUserForm.Create(Self);

  try
    { Vaihdetaan lomakkeen otsikko }
    EditForm.Caption := 'Muokkaa käyttäjää';

    { Täytetään kentät }
    EditForm.edtUsername.Text := UserGrid.Cells[1, UserGrid.Row];
    EditForm.edtEmail.Text := UserGrid.Cells[2, UserGrid.Row];

    { Salasana jätetään tyhjäksi }
    EditForm.edtPassword.Text := '';

    { Haetaan rooli gridistä }
    Role := UserGrid.Cells[3, UserGrid.Row];

    if Role = 'admin' then
      EditForm.cmbRole.ItemIndex := 0
    else
      EditForm.cmbRole.ItemIndex := 1;

    if EditForm.ShowModal = mrOk then
    begin
      RESTRequest1.Params.Clear;
      RESTRequest1.Resource := 'users';
      RESTRequest1.Method := rmPUT;

      RESTRequest1.AddBody(
        Format(
          '{"id":%s,"username":"%s","email":"%s","role":"%s"}',
          [
            UserID,
            EditForm.edtUsername.Text,
            EditForm.edtEmail.Text,
            EditForm.cmbRole.Text
          ]
        ),
        ctAPPLICATION_JSON
      );

      RESTRequest1.Execute;

      ShowMessage(
        'Status: ' + RESTResponse1.StatusCode.ToString + sLineBreak +
        'Content: ' + RESTResponse1.Content
      );

      if RESTResponse1.StatusCode = 200 then
        LoadUsers
      else
        ShowMessage('Muokkaus epäonnistui: ' + RESTResponse1.Content);
    end;

  finally
    EditForm.Free;
  end;
end;

end.
