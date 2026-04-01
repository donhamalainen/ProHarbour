unit UserManagementFrame2;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Objects, FMX.Layouts, FMX.Edit, FMX.Ani, FMX.Controls.Presentation,
  RoleLayoutFrame, UsersLayoutFrame;

type
  TFrame4 = class(TFrame)
    firstSection: TLayout;
    userManagementLabel: TLabel;
    userManagementDataSection: TRectangle;
    header: TRectangle;
    leftSideLayout: TLayout;
    headerLabel: TLabel;
    descriptionLabel: TLabel;
    addButton: TRectangle;
    addButtonLabel: TLabel;
    //FloatAnimation1: TFloatAnimation;
    activeModeSection: TRectangle;
    usersButton: TRectangle;        { Muutettu TLayout -> TRectangle }
    usersLabel: TLabel;
    customerActiveLine: TLine;
    rolesButton: TRectangle;        { Muutettu TLayout -> TRectangle }
    roleLabel: TLabel;
    productActiveLine: TLine;
    firstScreen_leftside_hover: TBrushObject;

    // Eventit
    procedure addButtonClick(Sender: TObject);
    procedure addButtonLabelClick(Sender: TObject);
    procedure usersButtonClick(Sender: TObject);
    procedure usersLabelClick(Sender: TObject);
    procedure rolesButtonClick(Sender: TObject);
    procedure roleLabelClick(Sender: TObject);
    procedure activeModeSectionClick(Sender: TObject);  { Lis‰tty testausta varten }

    // Mouse-tapahtumat debuggausta varten
    procedure rolesButtonMouseEnter(Sender: TObject);
    procedure rolesButtonMouseLeave(Sender: TObject);

  private
    { Private declarations }
    FUsersFrame: TFrame6;
    FRolesFrame: TFrame5;
    FCurrentView: string;
    procedure ShowUsersView;
    procedure ShowRolesView;
    procedure ClearContainer;
    procedure SetupFrames;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RefreshCurrentView;
  end;

implementation

{$R *.fmx}

constructor TFrame4.Create(AOwner: TComponent);
begin
  inherited;

  // Alustetaan muuttujat
  FCurrentView := 'users';

  // Alustetaan framet nil-arvoon
  FUsersFrame := nil;
  FRolesFrame := nil;

  // Luodaan framet
  SetupFrames;
end;

procedure TFrame4.SetupFrames;
begin
  // Varmistetaan, ett‰ userManagementDataSection on olemassa
  if not Assigned(userManagementDataSection) then
    Exit;

  // Luodaan framet vain kerran
  if not Assigned(FUsersFrame) then
  begin
    FUsersFrame := TFrame6.Create(Self);
    FUsersFrame.Parent := userManagementDataSection;
    FUsersFrame.Align := TAlignLayout.Client;
    FUsersFrame.Visible := True;
  end;

  if not Assigned(FRolesFrame) then
  begin
    FRolesFrame := TFrame5.Create(Self);
    FRolesFrame.Parent := userManagementDataSection;
    FRolesFrame.Align := TAlignLayout.Client;
    FRolesFrame.Visible := False;
  end;

  // Varmistetaan, ett‰ framet ovat oikeassa j‰rjestyksess‰
  FRolesFrame.BringToFront;
  FUsersFrame.BringToFront;

  // Varmistetaan, ett‰ napit ovat p‰‰llimm‰isin‰
  if Assigned(usersButton) then
    usersButton.BringToFront;
  if Assigned(rolesButton) then
    rolesButton.BringToFront;

  // Asetetaan oikea n‰kym‰
  if FCurrentView = 'users' then
    FUsersFrame.Visible := True
  else
    FRolesFrame.Visible := True;

  // P‰ivitet‰‰n UI
  ShowUsersView;
end;

destructor TFrame4.Destroy;
begin
  FUsersFrame.Free;
  FRolesFrame.Free;
  inherited;
end;

procedure TFrame4.ClearContainer;
begin
  if Assigned(FUsersFrame) then
    FUsersFrame.Visible := False;
  if Assigned(FRolesFrame) then
    FRolesFrame.Visible := False;
end;

procedure TFrame4.ShowUsersView;
begin
  ClearContainer;

  if Assigned(FUsersFrame) then
  begin
    FUsersFrame.Visible := True;
    FUsersFrame.BringToFront;
    FUsersFrame.RefreshUsers;
  end;

  // P‰ivit‰ UI - aktiivinen viiva ja v‰rit
  if Assigned(customerActiveLine) then
    customerActiveLine.Visible := True;
  if Assigned(productActiveLine) then
    productActiveLine.Visible := False;
  if Assigned(usersLabel) then
  begin
    usersLabel.TextSettings.FontColor := TAlphaColorRec.Teal;
    usersLabel.FontColor := TAlphaColorRec.Teal;
  end;
  if Assigned(roleLabel) then
  begin
    roleLabel.TextSettings.FontColor := TAlphaColorRec.Black;
    roleLabel.FontColor := TAlphaColorRec.Black;
  end;

  FCurrentView := 'users';
end;

procedure TFrame4.ShowRolesView;
begin
  ClearContainer;

  if Assigned(FRolesFrame) then
  begin
    FRolesFrame.Visible := True;
    FRolesFrame.BringToFront;
    FRolesFrame.LoadData;
  end;

  // P‰ivit‰ UI - aktiivinen viiva ja v‰rit
  if Assigned(customerActiveLine) then
    customerActiveLine.Visible := False;
  if Assigned(productActiveLine) then
    productActiveLine.Visible := True;
  if Assigned(usersLabel) then
  begin
    usersLabel.TextSettings.FontColor := TAlphaColorRec.Black;
    usersLabel.FontColor := TAlphaColorRec.Black;
  end;
  if Assigned(roleLabel) then
  begin
    roleLabel.TextSettings.FontColor := TAlphaColorRec.Teal;
    roleLabel.FontColor := TAlphaColorRec.Teal;
  end;

  FCurrentView := 'roles';
end;

procedure TFrame4.RefreshCurrentView;
begin
  if FCurrentView = 'users' then
    ShowUsersView
  else if FCurrentView = 'roles' then
    ShowRolesView;
end;

// Klikataan "K‰ytt‰j‰t" layoutia
procedure TFrame4.usersButtonClick(Sender: TObject);
begin
  if FCurrentView <> 'users' then
  begin
    ShowUsersView;
  end;
end;

// Klikataan "Roolit" layoutia
procedure TFrame4.rolesButtonClick(Sender: TObject);
begin

  if FCurrentView <> 'roles' then
  begin
    ShowRolesView;
  end;
end;

// Klikataan "K‰ytt‰j‰t" teksti‰
procedure TFrame4.usersLabelClick(Sender: TObject);
begin
  usersButtonClick(Sender);
end;

// Klikataan "Roolit" teksti‰
procedure TFrame4.roleLabelClick(Sender: TObject);
begin
  rolesButtonClick(Sender);
end;

// Testataan, toimiiko activeModeSectionin klikkaus
procedure TFrame4.activeModeSectionClick(Sender: TObject);
begin
  ShowMessage('activeModeSection clicked');
end;

// Mouse enter -tapahtumat debuggausta varten
procedure TFrame4.rolesButtonMouseEnter(Sender: TObject);
begin
  // Testi: muuta l‰pin‰kyvyytt‰ n‰hd‰ksesi tunnistaako hiiren
  if Assigned(rolesButton) then
    rolesButton.Opacity := 0.8;
end;

procedure TFrame4.rolesButtonMouseLeave(Sender: TObject);
begin
  if Assigned(rolesButton) then
    rolesButton.Opacity := 1;
end;

// Luo uusi k‰ytt‰j‰ -nappi
procedure TFrame4.addButtonClick(Sender: TObject);
begin
  if FCurrentView = 'users' then
  begin
    if Assigned(FUsersFrame) then
      FUsersFrame.AddUser;
  end
  else if FCurrentView = 'roles' then
  begin
    if Assigned(FRolesFrame) then
      FRolesFrame.addRoleClick(Sender);
  end;
end;

procedure TFrame4.addButtonLabelClick(Sender: TObject);
begin
  addButtonClick(Sender);
end;

end.
