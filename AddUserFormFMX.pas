unit AddUserFormFMX;

interface

uses
  System.SysUtils, System.Classes, System.JSON,
  FMX.Forms, FMX.Controls, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Edit, FMX.Layouts, FMX.ListBox,
  FMX.Types, FMX.Dialogs, System.UITypes, REST.Types,
  REST.Client, Data.Bind.Components, Data.Bind.ObjectScope;

type
  TForm5 = class(TForm)
    Panel1: TLayout;
    lblUsername: TLabel;
    lblEmail: TLabel;
    lblPassword: TLabel;
    lblRole: TLabel;
    edtUsername: TEdit;
    edtEmail: TEdit;
    edtPassword: TEdit;
    cmbRole: TComboBox;
    btnSave: TButton;
    btnCancel: TButton;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    cmbActive: TComboBox;
    lblActive: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure LoadRolesToCombo;
    function IsActiveSelected: Boolean;
    procedure SetActiveValue(AActive: Boolean);
  public
    Username: string;
    Email: string;
    Password: string;
    Role: string;
  end;

var
  Form5: TForm5;

implementation

{$R *.fmx}

procedure TForm5.FormCreate(Sender: TObject);
begin
  Caption := 'Lisää uusi käyttäjä';

  lblUsername.Text := 'Käyttäjänimi:';
  lblEmail.Text    := 'Sähköposti:';
  lblPassword.Text := 'Salasana:';
  lblRole.Text     := 'Rooli:';

  edtPassword.Password := True;  // FMX: PasswordChar -> Password = True

  LoadRolesToCombo;

  cmbActive.Items.Clear;
  cmbActive.Items.Add('Aktiivinen');
  cmbActive.Items.Add('Ei-aktiivinen');
  cmbActive.ItemIndex := 0;

  btnSave.Text   := 'Tallenna';
  btnCancel.Text := 'Peruuta';
end;


procedure TForm5.FormShow(Sender: TObject);
begin
  LoadRolesToCombo;
end;

function TForm5.IsActiveSelected: Boolean;
begin
  Result := cmbActive.ItemIndex = 0;
end;

procedure TForm5.SetActiveValue(AActive: Boolean);
begin
  if AActive then
    cmbActive.ItemIndex := 0
  else
    cmbActive.ItemIndex := 1;
end;

procedure TForm5.btnSaveClick(Sender: TObject);
begin
  if Trim(edtUsername.Text) = '' then
  begin
    ShowMessage('Käyttäjänimi on pakollinen!');
    edtUsername.SetFocus;
    Exit;
  end;

  if Trim(edtEmail.Text) = '' then
  begin
    ShowMessage('Sähköposti on pakollinen!');
    edtEmail.SetFocus;
    Exit;
  end;

  if Trim(edtPassword.Text) = '' then
  begin
    ShowMessage('Salasana on pakollinen!');
    edtPassword.SetFocus;
    Exit;
  end;

  Username := edtUsername.Text;
  Email    := edtEmail.Text;
  Password := edtPassword.Text;
  Role     := cmbRole.Items[cmbRole.ItemIndex];  // FMX: .Text -> .Items[ItemIndex]

  ModalResult := mrOk;
end;

procedure TForm5.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TForm5.LoadRolesToCombo;
var
  JSONArray: TJSONArray;
  JSONValue: TJSONValue;
  I: Integer;
begin
  cmbRole.Items.Clear;

  RESTClient1.BaseURL := 'http://localhost:8080';
  RESTClient1.ConnectTimeout := 5000;
  RESTClient1.ReadTimeout := 15000;
  RESTRequest1.Client := RESTClient1;
  RESTRequest1.Response := RESTResponse1;

  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'roles';
  RESTRequest1.Method := rmGET;

  try
    RESTRequest1.Execute;
  except
    on E: Exception do
    begin
      ShowMessage('Virhe haettaessa rooleja: ' + E.Message);
      Exit;
    end;
  end;

  if RESTResponse1.StatusCode <> 200 then
  begin
    ShowMessage('Roolien haku epäonnistui: ' + RESTResponse1.Content);
    Exit;
  end;

  JSONArray := TJSONObject.ParseJSONValue(RESTResponse1.Content) as TJSONArray;
  if not Assigned(JSONArray) then
  begin
    ShowMessage('Palvelin ei palauttanut rooleja taulukkona.');
    Exit;
  end;

  try
    for I := 0 to JSONArray.Count - 1 do
    begin
      JSONValue := JSONArray.Items[I];
      cmbRole.Items.Add(JSONValue.GetValue<string>('roleName', ''));
    end;

    if cmbRole.Items.Count > 0 then
      cmbRole.ItemIndex := 0;
  finally
    JSONArray.Free;
  end;
end;

end.
