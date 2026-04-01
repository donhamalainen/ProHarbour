unit AddUserForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,Vcl.Dialogs;

type
  TAddUserForm = class(TForm)
    Panel1: TPanel;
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
    procedure FormCreate(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
  public
    Username: string;
    Email: string;
    Password: string;
    Role: string;
  end;

var
  AddUserFormInstance: TAddUserForm;

implementation

{$R *.dfm}

procedure TAddUserForm.FormCreate(Sender: TObject);
begin
  Caption := 'Lisää uusi käyttäjä';

  lblUsername.Caption := 'Käyttäjänimi:';
  lblEmail.Caption := 'Sähköposti:';
  lblPassword.Caption := 'Salasana:';
  lblRole.Caption := 'Rooli:';

  edtPassword.PasswordChar := '*';

  cmbRole.Items.Clear;
  cmbRole.Items.Add('Admin');
  cmbRole.Items.Add('Manager');
  cmbRole.Items.Add('User');
  cmbRole.ItemIndex := 2;

  btnSave.Caption := 'Tallenna';
  btnCancel.Caption := 'Peruuta';
end;

procedure TAddUserForm.btnSaveClick(Sender: TObject);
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
  Email := edtEmail.Text;
  Password := edtPassword.Text;
  Role := cmbRole.Text;

  ModalResult := mrOk;
end;

procedure TAddUserForm.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
