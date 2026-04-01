unit MainFormFMX;

interface

uses
  System.SysUtils, System.Variants, System.Classes,
  FMX.Forms, FMX.Controls, FMX.StdCtrls, FMX.Edit, FMX.Types,
  FMX.Controls.Presentation, FMX.Dialogs,
  REST.Types, REST.Client,
  Data.Bind.Components, Data.Bind.ObjectScope, System.Actions, FMX.ActnList,
  FMX.Objects;

type
  TLogin = class(TForm)
    username_label: TLabel;
    password_label: TLabel;
    password_input: TEdit;
    username_input: TEdit;
    login_button: TButton;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    erpname: TLabel;
    procedure login_buttonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
  public
    procedure ResetLoginView;
  end;

var
  Login: TLogin;

implementation

{$R *.fmx}

uses
  System.JSON,
  UserSessionFMX,
  firstScreenFMX;

procedure TLogin.FormCreate(Sender: TObject);
begin
  RESTClient1.BaseURL := 'http://localhost:8080';
  RESTClient1.ConnectTimeout := 5000;
  RESTClient1.ReadTimeout := 15000;
  password_input.Password := True;

  OnShow := FormShow;
end;

procedure TLogin.FormShow(Sender: TObject);
begin
  ResetLoginView;
end;

procedure TLogin.ResetLoginView;
begin
  username_input.Visible := True;
  password_input.Visible := True;
  username_input.Enabled := True;
  password_input.Enabled := True;

  username_input.ApplyStyleLookup;
  password_input.ApplyStyleLookup;
  username_input.Repaint;
  password_input.Repaint;

  Realign;
  BringToFront;
  username_input.SetFocus;
end;

procedure TLogin.login_buttonClick(Sender: TObject);
var
  JSON: TJSONObject;
  firstScreenInstance: TfirstScreen;
  PermissionsArray: TJSONArray;
  Permissions: TArray<string>;
  I: Integer;
begin
  JSON := nil;

  RESTRequest1.Params.Clear;
  RESTRequest1.Resource := 'login';
  RESTRequest1.Params.AddItem('user', username_input.Text, TRESTRequestParameterKind.pkQUERY);
  RESTRequest1.Params.AddItem('passw', password_input.Text, TRESTRequestParameterKind.pkQUERY);

  try
    RESTRequest1.Execute;
  except
    on E: Exception do
    begin
      ShowMessage('Virhe yhdistettäessä palvelimeen: ' + E.Message);
      Exit;
    end;
  end;

  try
    JSON := TJSONObject.ParseJSONValue(RESTResponse1.Content) as TJSONObject;

    if (JSON <> nil) and JSON.GetValue<Boolean>('success') then
    begin
      TUserSessionFMX.CurrentUsername := JSON.GetValue<string>('username');
      TUserSessionFMX.CurrentUserRole := JSON.GetValue<string>('role');

      PermissionsArray := JSON.GetValue<TJSONArray>('permissions');
      if Assigned(PermissionsArray) then
      begin
        SetLength(Permissions, PermissionsArray.Count);
        for I := 0 to PermissionsArray.Count - 1 do
          Permissions[I] := PermissionsArray.Items[I].Value;

        TUserSessionFMX.SetPermissions(Permissions);
      end
      else
        TUserSessionFMX.SetPermissions([]);

      firstScreenInstance := TfirstScreen.Create(Application);
      Self.Hide;
      firstScreenInstance.Show;

      username_input.Text := '';
      password_input.Text := '';
      username_input.SetFocus;
    end
    else
    begin
      ShowMessage('Väärä käyttäjätunnus tai salasana.');
      password_input.Text := '';
      if username_input.Text <> '' then
        password_input.SetFocus;
    end;
  finally
    JSON.Free;
  end;
end;

end.
