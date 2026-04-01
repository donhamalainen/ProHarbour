unit AddRoleFormFMX;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.UITypes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.StdCtrls, FMX.Edit,
  FMX.Controls.Presentation, FMX.Layouts, FMX.Dialogs;

type
  TAddRoleForm = class(TForm)
    LayoutMain: TLayout;
    lblRoleName: TLabel;
    edtRoleName: TEdit;
    cbOverview: TCheckBox;
    cbUsers: TCheckBox;
    cbMasterData: TCheckBox;
    cbParameters: TCheckBox;
    cbAudit: TCheckBox;
    cbSettings: TCheckBox;
    btnSave: TButton;
    btnCancel: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
  private
    FPermissions: TArray<string>;
    FIsEditMode: Boolean;
    FOriginalRoleName: string;
    FRoleName: string;
    procedure BuildPermissions;
    procedure LoadPermissionsToUI(const APermissions: TArray<string>);
  public
    property RoleName: string read FRoleName;
    property Permissions: TArray<string> read FPermissions;

    procedure LoadRoleData(const ARoleName: string; const APermissions: TArray<string>);
    function GetSelectedPermissions: TArray<string>;
    function IsEditMode: Boolean;
  end;

implementation

{$R *.fmx}

uses
  System.StrUtils;

procedure TAddRoleForm.FormCreate(Sender: TObject);
begin
  Caption := 'Luo uusi rooli';

  lblRoleName.Text := 'Roolin nimi:';

  cbOverview.Text := 'Yleisnäkymä';
  cbUsers.Text := 'Käyttäjähallinta';
  cbMasterData.Text := 'Master data';
  cbParameters.Text := 'Parametrit';
  cbAudit.Text := 'Auditointi';
  cbSettings.Text := 'Asetukset';

  btnSave.Text := 'Tallenna';
  btnCancel.Text := 'Peruuta';

  FIsEditMode := False;
  FOriginalRoleName := '';
  FRoleName := '';
end;

procedure TAddRoleForm.BuildPermissions;
var
  List: TList<string>;
begin
  List := TList<string>.Create;
  try
    if cbOverview.IsChecked then
      List.Add('tab.overview');
    if cbUsers.IsChecked then
      List.Add('tab.users');
    if cbMasterData.IsChecked then
      List.Add('tab.masterdata');
    if cbParameters.IsChecked then
      List.Add('tab.parameters');
    if cbAudit.IsChecked then
      List.Add('tab.audit');
    if cbSettings.IsChecked then
      List.Add('tab.settings');

    FPermissions := List.ToArray;
  finally
    List.Free;
  end;
end;

procedure TAddRoleForm.LoadPermissionsToUI(const APermissions: TArray<string>);
var
  P: string;
begin
  cbOverview.IsChecked := False;
  cbUsers.IsChecked := False;
  cbMasterData.IsChecked := False;
  cbParameters.IsChecked := False;
  cbAudit.IsChecked := False;
  cbSettings.IsChecked := False;

  for P in APermissions do
  begin
    if SameText(P, 'tab.overview') then
      cbOverview.IsChecked := True
    else if SameText(P, 'tab.users') then
      cbUsers.IsChecked := True
    else if SameText(P, 'tab.masterdata') then
      cbMasterData.IsChecked := True
    else if SameText(P, 'tab.parameters') then
      cbParameters.IsChecked := True
    else if SameText(P, 'tab.audit') then
      cbAudit.IsChecked := True
    else if SameText(P, 'tab.settings') then
      cbSettings.IsChecked := True;
  end;
end;

procedure TAddRoleForm.LoadRoleData(const ARoleName: string; const APermissions: TArray<string>);
begin
  FOriginalRoleName := ARoleName;
  FRoleName := ARoleName;
  edtRoleName.Text := ARoleName;

  LoadPermissionsToUI(APermissions);

  FIsEditMode := True;
  Caption := 'Muokkaa roolia: ' + ARoleName;

end;

function TAddRoleForm.GetSelectedPermissions: TArray<string>;
begin
  BuildPermissions;
  Result := FPermissions;
end;

function TAddRoleForm.IsEditMode: Boolean;
begin
  Result := FIsEditMode;
end;

procedure TAddRoleForm.btnSaveClick(Sender: TObject);
begin  if Trim(edtRoleName.Text) = '' then
  begin
    ShowMessage('Roolin nimi on pakollinen.');
    edtRoleName.SetFocus;
    Exit;
  end;

  FRoleName := Trim(edtRoleName.Text);
  BuildPermissions;

  ModalResult := mrOk;
end;

procedure TAddRoleForm.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
