unit UsersLayoutFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Generics.Collections,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Layouts, FMX.Objects, FMX.Controls.Presentation, FMX.Edit,
  FMX.DialogService, FMX.ListBox,
  UserManager,
  UserDataAccess,
  UserSessionFMX;

type
  TFrame6 = class(TFrame)
    usersLayout: TLayout;
    searchBarSection: TLayout;
    searchBarStyle: TRectangle;
    searchBar: TEdit;
    Path1: TPath;
    filterButton: TRectangle;
    filterButtonLabel: TLabel;
    parametersButtonIcon: TPath;
    headerSection: TRectangle;
    userHeader: TLabel;
    roleHeader: TLabel;
    statusHeaderLabel: TLabel;
    controlsHeaderLabel: TLabel;
    userVertScrollBox: TVertScrollBox;

    // Eventit
    procedure filterButtonClick(Sender: TObject);

  private
    FUserManager: TUserManager;
    procedure LoadUsers;
    procedure CreateUserItem(const UserData: TUserRecord);
    procedure OnEditUser(UserId: Integer);
    procedure OnDeleteUser(UserId: Integer);
    procedure EditButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RefreshUsers;
    procedure AddUser;
  end;

implementation

{$R *.fmx}

uses
  AddUserFormFMX;

{ TFrame6 }

constructor TFrame6.Create(AOwner: TComponent);
begin
  inherited;
  FUserManager := TUserManager.Create;
  LoadUsers;
end;

destructor TFrame6.Destroy;
begin
  FUserManager.Free;
  inherited;
end;

procedure TFrame6.RefreshUsers;
begin
  LoadUsers;
end;

procedure TFrame6.LoadUsers;
var
  Users: TObjectList<TUser>;
  U:     TUser;
  Rec:   TUserRecord;
begin
  userVertScrollBox.Content.DeleteChildren;

  Users := FUserManager.GetAllUsers;
  try
    for U in Users do
    begin
      Rec.ID       := U.ID;
      Rec.Username := U.Username;
      Rec.Email    := U.Email;
      Rec.Role     := U.Role;
      Rec.Active   := U.Active;
      CreateUserItem(Rec);
    end;
  finally
    Users.Free;
  end;
end;

procedure TFrame6.EditButtonClick(Sender: TObject);
begin
  if Sender is TButton then
    OnEditUser(TButton(Sender).Tag);
end;

procedure TFrame6.DeleteButtonClick(Sender: TObject);
begin
  if Sender is TButton then
    OnDeleteUser(TButton(Sender).Tag);
end;

procedure TFrame6.CreateUserItem(const UserData: TUserRecord);
var
  RowLayout:      TLayout;
  userNameLabel:  TLabel;
  roleLabel:      TLabel;
  statusLabel:    TLabel;
  editBtn:        TButton;
  deleteBtn:      TButton;
  line:           TLine;
  ControlsLayout: TLayout;
begin
  RowLayout := TLayout.Create(userVertScrollBox);
  RowLayout.Parent := userVertScrollBox;
  RowLayout.Align := TAlignLayout.Top;
  RowLayout.Height := 50;
  RowLayout.Tag := UserData.ID;

  userNameLabel := TLabel.Create(RowLayout);
  userNameLabel.Parent := RowLayout;
  userNameLabel.Position.X := 20;
  userNameLabel.Position.Y := 15;
  userNameLabel.Width := 230;
  userNameLabel.Text := UserData.Username;
  userNameLabel.StyledSettings := [];
  userNameLabel.TextSettings.Font.Size := 14;

  roleLabel := TLabel.Create(RowLayout);
  roleLabel.Parent := RowLayout;
  roleLabel.Position.X := 270;
  roleLabel.Position.Y := 15;
  roleLabel.Width := 130;
  roleLabel.Text := UserData.Role;
  roleLabel.StyledSettings := [];
  roleLabel.TextSettings.Font.Size := 14;

  statusLabel := TLabel.Create(RowLayout);
  statusLabel.Parent := RowLayout;
  statusLabel.Position.X := 440;
  statusLabel.Position.Y := 15;
  statusLabel.Width := 130;
  if UserData.Active then
    statusLabel.Text := 'Aktiivinen'
  else
    statusLabel.Text := 'Ei aktiivinen';
  statusLabel.StyledSettings := [];
  statusLabel.TextSettings.Font.Size := 14;

  ControlsLayout := TLayout.Create(RowLayout);
  ControlsLayout.Parent := RowLayout;
  ControlsLayout.Position.X := 610;
  ControlsLayout.Position.Y := 15;
  ControlsLayout.Width := 160;
  ControlsLayout.Height := 34;

  editBtn := TButton.Create(ControlsLayout);
  editBtn.Parent := ControlsLayout;
  editBtn.Position.X := 0;
  editBtn.Position.Y := 0;
  editBtn.Width := 75;
  editBtn.Height := 34;
  editBtn.Text := 'Muokkaa';
  editBtn.Tag := UserData.ID;
  editBtn.OnClick := EditButtonClick;

  deleteBtn := TButton.Create(ControlsLayout);
  deleteBtn.Parent := ControlsLayout;
  deleteBtn.Position.X := 85;
  deleteBtn.Position.Y := 0;
  deleteBtn.Width := 75;
  deleteBtn.Height := 34;
  deleteBtn.Text := 'Poista';
  deleteBtn.Tag := UserData.ID;
  deleteBtn.OnClick := DeleteButtonClick;

  line := TLine.Create(RowLayout);
  line.Parent := RowLayout;
  line.Position.X := 0;
  line.Position.Y := 49;
  line.Width := RowLayout.Width;
  line.Height := 1;
  line.Stroke.Color := TAlphaColorRec.Lightgray;
  line.Stroke.Thickness := 1;
  line.Align := TAlignLayout.Bottom;
end;

procedure TFrame6.OnEditUser(UserId: Integer);
var
  EditForm: TForm5;
  UserData: TUserRecord;
  I: Integer;
  Users: TObjectList<TUser>;
  Actor: TUser;
  RoleIndex: Integer;

  function FindComboIndexIgnoreCase(ACombo: TComboBox; const AValue: string): Integer;
  var
    J: Integer;
  begin
    Result := -1;
    for J := 0 to ACombo.Items.Count - 1 do
    begin
      if SameText(Trim(ACombo.Items[J]), Trim(AValue)) then
        Exit(J);
    end;
  end;

begin
  Users := FUserManager.GetAllUsers;
  try
    UserData.ID := -1;
    for I := 0 to Users.Count - 1 do
    begin
      if Users[I].ID = UserId then
      begin
        UserData.ID := Users[I].ID;
        UserData.Username := Users[I].Username;
        UserData.Email := Users[I].Email;
        UserData.Role := Users[I].Role;
        UserData.Active := Users[I].Active;
        Break;
      end;
    end;
  finally
    Users.Free;
  end;

  if UserData.ID = -1 then
  begin
    ShowMessage('Käyttäjää ei löydy');
    Exit;
  end;

  EditForm := TForm5.Create(Self);
  try
    EditForm.Caption := 'Muokkaa käyttäjää';
    EditForm.edtUsername.Text := UserData.Username;
    EditForm.edtEmail.Text := UserData.Email;
    EditForm.edtPassword.Text := '';
    EditForm.LoadRolesToCombo;
    EditForm.SetActiveValue(UserData.Active);

    RoleIndex := FindComboIndexIgnoreCase(EditForm.cmbRole, UserData.Role);

    if RoleIndex >= 0 then
      EditForm.cmbRole.ItemIndex := RoleIndex
    else if EditForm.cmbRole.Items.Count > 0 then
      EditForm.cmbRole.ItemIndex := 0;

    if EditForm.ShowModal = mrOk then
    begin
      if Trim(EditForm.edtPassword.Text) = '' then
      begin
        ShowMessage('Anna uusi salasana.');
        Exit;
      end;

      Actor := TUser.Create;
      try
        Actor.Username := TUserSessionFMX.CurrentUsername;
        Actor.Role := TUserSessionFMX.CurrentUserRole;

        try
          FUserManager.UpdateUser(
            UserId,
            EditForm.edtUsername.Text,
            EditForm.edtEmail.Text,
            EditForm.cmbRole.Text,
            EditForm.edtPassword.Text,
            EditForm.IsActiveSelected,
            Actor
          );
          LoadUsers;
        except
          on E: Exception do
            ShowMessage('Virhe päivityksessä: ' + E.Message);
        end;
      finally
        Actor.Free;
      end;
    end;
  finally
    EditForm.Free;
  end;
end;


procedure TFrame6.AddUser;
var
  AddForm: TForm5;
  Actor:   TUser;
begin
  AddForm := TForm5.Create(Self);
  try
    AddForm.Caption := 'Luo uusi käyttäjä';
    AddForm.edtUsername.Text := '';
    AddForm.edtEmail.Text    := '';
    AddForm.edtPassword.Text := '';
    AddForm.LoadRolesToCombo;

    if AddForm.cmbRole.Items.Count > 0 then
      AddForm.cmbRole.ItemIndex := 0;

    if AddForm.ShowModal = mrOk then
    begin
      if Trim(AddForm.edtPassword.Text) = '' then
      begin
        ShowMessage('Anna salasana.');
        Exit;
      end;

      Actor := TUser.Create;
      try
        Actor.Username := TUserSessionFMX.CurrentUsername;
        Actor.Role     := TUserSessionFMX.CurrentUserRole;
        try
          FUserManager.CreateUser(
            AddForm.edtUsername.Text,
            AddForm.edtEmail.Text,
            AddForm.cmbRole.Text,
            AddForm.edtPassword.Text,
            AddForm.IsActiveSelected,
            Actor
          );
          LoadUsers;
        except
          on E: Exception do
            ShowMessage('Käyttäjän lisääminen epäonnistui: ' + E.Message);
        end;
      finally
        Actor.Free;
      end;
    end;
  finally
    AddForm.Free;
  end;
end;

procedure TFrame6.OnDeleteUser(UserId: Integer);
var
  Actor: TUser;
begin
  if MessageDlg('Poistetaanko käyttäjä ID ' + IntToStr(UserId) + '?',
    TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) = mrYes then
  begin
    Actor := TUser.Create;
    try
      Actor.Username := TUserSessionFMX.CurrentUsername;
      Actor.Role     := TUserSessionFMX.CurrentUserRole;
      try
        FUserManager.DeleteUser(UserId, Actor);
        LoadUsers;
      except
        on E: Exception do
          ShowMessage('Poisto epäonnistui: ' + E.Message);
      end;
    finally
      Actor.Free;
    end;
  end;
end;

procedure TFrame6.filterButtonClick(Sender: TObject);
begin
  ShowMessage('Suodatus ei ole käytössä');
end;

end.
