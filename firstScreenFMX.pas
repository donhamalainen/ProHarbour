unit firstScreenFMX;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.Ani, FMX.Effects, FMX.Filter.Effects, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Objects,
  UserSessionFMX, FMX.Edit;

type
  TFrameClass = class of TFrame;

  TfirstScreen = class(TForm)
    rightSideScrollBox: TVertScrollBox;
    leftSideBackgroundColor: TRectangle;
    nameLogoArea: TLayout;
    userDataArea: TLayout;
    leftSideScrollBox: TVertScrollBox;
    buttonFirstScreen: TRectangle;
    firstScreen_leftside_background: TBrushObject;
    firstScreentButtonLabel: TLabel;
    ColorAnimation1: TColorAnimation;
    firstScreentButtonIcon: TPath;
    ERPNameLabel: TLabel;
    erpLogo: TPath;
    firstScreen_leftside_hover: TBrushObject;
    labels: TLayout;
    secondRow: TLabel;
    logoBackgroundColor: TRectangle;
    buttonUserManagement: TRectangle;
    userManagementButtonLabel: TLabel;
    ColorAnimation2: TColorAnimation;
    userManagementButtonIcon: TPath;
    buttonMasterData: TRectangle;
    masterDataButtonLabel: TLabel;
    ColorAnimation3: TColorAnimation;
    masterDataButtonIcon: TPath;
    buttonParameters: TRectangle;
    parametersButtonLabel: TLabel;
    ColorAnimation4: TColorAnimation;
    parametersButtonIcon: TPath;
    buttonAudit: TRectangle;
    auditButtonLabel: TLabel;
    ColorAnimation5: TColorAnimation;
    auditButtonIcon: TPath;
    buttonSettings: TRectangle;
    settingsButtonLabel: TLabel;
    ColorAnimation6: TColorAnimation;
    settingsButtonIcon: TPath;
    lineTop: TLine;
    lineBottom: TLine;
    rightSideTopSection: TRectangle;
    searchBarStyle: TRectangle;
    searchbar_color: TBrushObject;
    searchBar: TEdit;
    Path1: TPath;

    procedure FormShow(Sender: TObject);
    procedure masterDataButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure UpdateButtonColors;
    procedure MenuButtonClick(Sender: TObject);
    procedure MenuMouseEnter(Sender: TObject);
    procedure MenuMouseLeave(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure buttonUserManagementClick(Sender: TObject);
  private
    FCurrentFrame: TFrame;
    FDashboardLoaded: Boolean;
    ActiveMenu: TRectangle;
    FUserInfoBackground: TRectangle;
    FUserInitialsCircle: TCircle;
    FUserInitialsLabel: TLabel;
    FUserNameLabel: TLabel;
    FUserRoleLabel: TLabel;
    FUserMenuOverlay: TRectangle;
    FUserMenuPanel: TRectangle;
    FUserProfileItem: TRectangle;
    FUserProfileLabel: TLabel;
    FUserLogoutItem: TRectangle;
    FUserLogoutLabel: TLabel;
    procedure ShowUserManagement;
    procedure ShowMasterData;
    procedure ShowDashboard;
    procedure SetActiveButton(Button: TRectangle);
    procedure BuildUserInfoArea;
    procedure BuildUserMenu;
    procedure UpdateUserInfoArea;
    procedure PositionUserMenu;
    procedure ToggleUserMenu;
    procedure HideUserMenu;
    procedure UserCardClick(Sender: TObject);
    procedure UserMenuOverlayClick(Sender: TObject);
    procedure LogoutMenuItemClick(Sender: TObject);
    function BuildUserInitials(const AUsername: string): string;
    function GetDisplayRole(const ARole: string): string;

  public
    function OpenFrame(AFrameClass: TFrameClass): TFrame;
  end;

var
  firstScreen: TfirstScreen;

implementation

{$R *.fmx}

uses
  MainFormFMX,
  UserManagementFrame2,
  MasterDataFrame,
  AuditFrame,
  DashboardFrame;

/// <summary>
/// Suoritetaan ERP järjestelmän avautuessa. Aukaisee alkunäkymään "Dashboard / yleisnäkymän"
/// </summary>
procedure TfirstScreen.FormCreate(Sender: TObject);
begin
  OnResize := FormResize;

  // Aseta buttonUserManagementin OnClick-eventti
  buttonUserManagement.OnClick := buttonUserManagementClick;
  // Muut napin eventit
  buttonFirstScreen.OnClick := MenuButtonClick;
  buttonMasterData.OnClick := MenuButtonClick;
  buttonParameters.OnClick := MenuButtonClick;
  buttonAudit.OnClick := MenuButtonClick;
  buttonSettings.OnClick := MenuButtonClick;

  // Aseta tagit napille
  buttonFirstScreen.Tag := 1;
  buttonUserManagement.Tag := 2;
  buttonMasterData.Tag := 3;
  buttonParameters.Tag := 4;
  buttonAudit.Tag := 5;
  buttonSettings.Tag := 6;
  BuildUserInfoArea;
  BuildUserMenu;
  UpdateUserInfoArea;
  OpenFrame(TFrame3);
end;

procedure TfirstScreen.FormResize(Sender: TObject);
begin
  if Assigned(FUserMenuOverlay) and FUserMenuOverlay.Visible then
    PositionUserMenu;
end;

procedure TfirstScreen.FormShow(Sender: TObject);
begin
  buttonFirstScreen.Visible    := TUserSessionFMX.HasPermission('tab.overview');
  buttonUserManagement.Visible := TUserSessionFMX.HasPermission('tab.users');
  buttonMasterData.Visible     := TUserSessionFMX.HasPermission('tab.masterdata');
  buttonParameters.Visible     := TUserSessionFMX.HasPermission('tab.parameters');
  buttonAudit.Visible          := TUserSessionFMX.HasPermission('tab.audit');
  buttonSettings.Visible       := TUserSessionFMX.HasPermission('tab.settings');

buttonUserManagement.Visible :=
  TUserSessionFMX.HasPermission('tab.users');
buttonAudit.Visible :=
  TUserSessionFMX.HasPermission('tab.audit');
buttonMasterData.Visible :=
  TUserSessionFMX.HasPermission('tab.masterdata');
buttonParameters.Visible :=
  TUserSessionFMX.HasPermission('tab.parameters');
buttonSettings.Visible :=
  TUserSessionFMX.HasPermission('tab.settings');
buttonFirstScreen.Visible :=
  TUserSessionFMX.HasPermission('tab.overview');
  UpdateUserInfoArea;
  FCurrentFrame := nil;
  FDashboardLoaded := False;
end;

procedure TfirstScreen.BuildUserInfoArea;
begin
  if Assigned(FUserInfoBackground) then
    Exit;

  userDataArea.Visible := True;
  userDataArea.Align := TAlignLayout.Bottom;
  userDataArea.Height := 92;
  userDataArea.Padding.Left := 10;
  userDataArea.Padding.Top := 8;
  userDataArea.Padding.Right := 10;
  userDataArea.Padding.Bottom := 10;
  userDataArea.BringToFront;

  FUserInfoBackground := TRectangle.Create(Self);
  FUserInfoBackground.Parent := userDataArea;
  FUserInfoBackground.Align := TAlignLayout.Client;
  FUserInfoBackground.XRadius := 8;
  FUserInfoBackground.YRadius := 8;
  FUserInfoBackground.Stroke.Kind := TBrushKind.None;
  FUserInfoBackground.Fill.Color := leftSideBackgroundColor.Fill.Color;
  FUserInfoBackground.Cursor := crHandPoint;
  FUserInfoBackground.OnClick := UserCardClick;
  FUserInfoBackground.BringToFront;

  FUserInitialsCircle := TCircle.Create(Self);
  FUserInitialsCircle.Parent := FUserInfoBackground;
  FUserInitialsCircle.Align := TAlignLayout.None;
  FUserInitialsCircle.Position.X := 10;
  FUserInitialsCircle.Position.Y := 24;
  FUserInitialsCircle.Width := 30;
  FUserInitialsCircle.Height := 30;
  FUserInitialsCircle.HitTest := False;
  FUserInitialsCircle.Stroke.Kind := TBrushKind.None;
  FUserInitialsCircle.Fill.Color := $FF00BBA7;

  FUserInitialsLabel := TLabel.Create(Self);
  FUserInitialsLabel.Parent := FUserInitialsCircle;
  FUserInitialsLabel.Align := TAlignLayout.Client;
  FUserInitialsLabel.TextSettings.HorzAlign := TTextAlign.Center;
  FUserInitialsLabel.TextSettings.VertAlign := TTextAlign.Center;
  FUserInitialsLabel.StyledSettings := [];
  FUserInitialsLabel.HitTest := False;
  FUserInitialsLabel.TextSettings.Font.Size := 10;
  FUserInitialsLabel.TextSettings.Font.Style := [TFontStyle.fsBold];
  FUserInitialsLabel.TextSettings.FontColor := $FFFFFFFF;

  FUserNameLabel := TLabel.Create(Self);
  FUserNameLabel.Parent := FUserInfoBackground;
  FUserNameLabel.Align := TAlignLayout.None;
  FUserNameLabel.Position.X := 50;
  FUserNameLabel.Position.Y := 21;
  FUserNameLabel.Width := 170;
  FUserNameLabel.Height := 22;
  FUserNameLabel.StyledSettings := [];
  FUserNameLabel.HitTest := False;
  FUserNameLabel.TextSettings.HorzAlign := TTextAlign.Leading;
  FUserNameLabel.TextSettings.Font.Size := 13;
  FUserNameLabel.TextSettings.Font.Style := [TFontStyle.fsBold];
  FUserNameLabel.TextSettings.FontColor := $FFF7F9FB;
  FUserNameLabel.TextSettings.Trimming := TTextTrimming.Character;

  FUserRoleLabel := TLabel.Create(Self);
  FUserRoleLabel.Parent := FUserInfoBackground;
  FUserRoleLabel.Align := TAlignLayout.None;
  FUserRoleLabel.Position.X := 50;
  FUserRoleLabel.Position.Y := 43;
  FUserRoleLabel.Width := 170;
  FUserRoleLabel.Height := 18;
  FUserRoleLabel.StyledSettings := [];
  FUserRoleLabel.HitTest := False;
  FUserRoleLabel.TextSettings.HorzAlign := TTextAlign.Leading;
  FUserRoleLabel.TextSettings.Font.Size := 11;
  FUserRoleLabel.TextSettings.FontColor := $FF9EB1C5;
  FUserRoleLabel.TextSettings.Trimming := TTextTrimming.Character;
end;

procedure TfirstScreen.BuildUserMenu;
begin
  if Assigned(FUserMenuOverlay) then
    Exit;

  FUserMenuOverlay := TRectangle.Create(Self);
  FUserMenuOverlay.Parent := Self;
  FUserMenuOverlay.Align := TAlignLayout.Contents;
  FUserMenuOverlay.Stored := False;
  FUserMenuOverlay.Fill.Kind := TBrushKind.None;
  FUserMenuOverlay.Stroke.Kind := TBrushKind.None;
  FUserMenuOverlay.Visible := False;
  FUserMenuOverlay.HitTest := True;
  FUserMenuOverlay.OnClick := UserMenuOverlayClick;

  FUserMenuPanel := TRectangle.Create(Self);
  FUserMenuPanel.Parent := FUserMenuOverlay;
  FUserMenuPanel.Align := TAlignLayout.None;
  FUserMenuPanel.Width := 170;
  FUserMenuPanel.Height := 74;
  FUserMenuPanel.XRadius := 8;
  FUserMenuPanel.YRadius := 8;
  FUserMenuPanel.Fill.Color := $FF1E3348;
  FUserMenuPanel.Stroke.Color := $FF30495F;
  FUserMenuPanel.Stroke.Thickness := 1;
  FUserMenuPanel.HitTest := True;

  FUserProfileItem := TRectangle.Create(Self);
  FUserProfileItem.Parent := FUserMenuPanel;
  FUserProfileItem.Align := TAlignLayout.Top;
  FUserProfileItem.Height := 36;
  FUserProfileItem.Fill.Kind := TBrushKind.None;
  FUserProfileItem.Stroke.Kind := TBrushKind.None;
  FUserProfileItem.HitTest := False;

  FUserProfileLabel := TLabel.Create(Self);
  FUserProfileLabel.Parent := FUserProfileItem;
  FUserProfileLabel.Align := TAlignLayout.Client;
  FUserProfileLabel.Margins.Left := 12;
  FUserProfileLabel.Text := 'Oma profiili (tulossa)';
  FUserProfileLabel.StyledSettings := [];
  FUserProfileLabel.TextSettings.HorzAlign := TTextAlign.Leading;
  FUserProfileLabel.TextSettings.Font.Size := 11;
  FUserProfileLabel.TextSettings.FontColor := $FF8FA5BB;
  FUserProfileLabel.HitTest := False;

  FUserLogoutItem := TRectangle.Create(Self);
  FUserLogoutItem.Parent := FUserMenuPanel;
  FUserLogoutItem.Align := TAlignLayout.Top;
  FUserLogoutItem.Height := 36;
  FUserLogoutItem.Fill.Kind := TBrushKind.None;
  FUserLogoutItem.Stroke.Kind := TBrushKind.None;
  FUserLogoutItem.Cursor := crHandPoint;
  FUserLogoutItem.OnClick := LogoutMenuItemClick;

  FUserLogoutLabel := TLabel.Create(Self);
  FUserLogoutLabel.Parent := FUserLogoutItem;
  FUserLogoutLabel.Align := TAlignLayout.Client;
  FUserLogoutLabel.Margins.Left := 12;
  FUserLogoutLabel.Text := 'Kirjaudu ulos';
  FUserLogoutLabel.StyledSettings := [];
  FUserLogoutLabel.TextSettings.HorzAlign := TTextAlign.Leading;
  FUserLogoutLabel.TextSettings.Font.Size := 12;
  FUserLogoutLabel.TextSettings.Font.Style := [TFontStyle.fsBold];
  FUserLogoutLabel.TextSettings.FontColor := $FFF2F7FC;
  FUserLogoutLabel.HitTest := False;
end;

procedure TfirstScreen.UserCardClick(Sender: TObject);
begin
  ToggleUserMenu;
end;

procedure TfirstScreen.UserMenuOverlayClick(Sender: TObject);
begin
  HideUserMenu;
end;

procedure TfirstScreen.PositionUserMenu;
var
  PopupPos: TPointF;
  PanelX: Single;
  PanelY: Single;
  MinMargin: Single;
begin
  if not Assigned(FUserMenuOverlay) or not Assigned(FUserInfoBackground) then
    Exit;

  MinMargin := 8;

  // Dropup: avaa valikko oletuksena kortin ylapuolelle.
  PopupPos := FUserMenuOverlay.AbsoluteToLocal(
    FUserInfoBackground.LocalToAbsolute(PointF(0, -FUserMenuPanel.Height - 6))
  );

  PanelX := PopupPos.X;
  PanelY := PopupPos.Y;

  // Pidä valikko näkyvän alueen sisällä.
  if PanelX + FUserMenuPanel.Width > FUserMenuOverlay.Width - MinMargin then
    PanelX := FUserMenuOverlay.Width - FUserMenuPanel.Width - MinMargin;

  if PanelX < MinMargin then
    PanelX := MinMargin;

  if PanelY < MinMargin then
  begin
    PopupPos := FUserMenuOverlay.AbsoluteToLocal(
      FUserInfoBackground.LocalToAbsolute(PointF(0, FUserInfoBackground.Height + 4))
    );
    PanelY := PopupPos.Y;
  end;

  if PanelY + FUserMenuPanel.Height > FUserMenuOverlay.Height - MinMargin then
    PanelY := FUserMenuOverlay.Height - FUserMenuPanel.Height - MinMargin;

  if PanelY < MinMargin then
    PanelY := MinMargin;

  FUserMenuPanel.Position.X := PanelX;
  FUserMenuPanel.Position.Y := PanelY;
end;

procedure TfirstScreen.ToggleUserMenu;
begin
  if not Assigned(FUserMenuOverlay) or not Assigned(FUserInfoBackground) then
    Exit;

  if FUserMenuOverlay.Visible then
  begin
    HideUserMenu;
    Exit;
  end;

  PositionUserMenu;
  FUserMenuOverlay.Visible := True;
  FUserMenuOverlay.BringToFront;
  FUserMenuPanel.BringToFront;
end;

procedure TfirstScreen.HideUserMenu;
begin
  if Assigned(FUserMenuOverlay) then
    FUserMenuOverlay.Visible := False;
end;

procedure TfirstScreen.LogoutMenuItemClick(Sender: TObject);
begin
  HideUserMenu;
  TUserSessionFMX.Clear;

  if Assigned(Login) then
  begin
    Login.username_input.Text := '';
    Login.password_input.Text := '';
    Login.Show;
    Login.ResetLoginView;
    Login.BringToFront;
  end;

  Close;
end;

procedure TfirstScreen.UpdateUserInfoArea;
var
  Username: string;
begin
  if not Assigned(FUserInfoBackground) then
    Exit;

  Username := Trim(TUserSessionFMX.CurrentUsername);
  if Username = '' then
    Username := 'Tuntematon käyttäjä';

  FUserNameLabel.Text := Username;
  FUserRoleLabel.Text := GetDisplayRole(TUserSessionFMX.CurrentUserRole);
  FUserInitialsLabel.Text := BuildUserInitials(Username);
end;

function TfirstScreen.BuildUserInitials(const AUsername: string): string;
var
  Parts: TArray<string>;
  Item: string;
  CleanItem: string;
begin
  Result := '';
  Parts := AUsername.Split([' ']);

  for Item in Parts do
  begin
    CleanItem := Trim(Item);
    if CleanItem <> '' then
    begin
      Result := Result + UpCase(CleanItem[1]);
      if Length(Result) = 2 then
        Break;
    end;
  end;

  if Result = '' then
    Result := '??';
end;

function TfirstScreen.GetDisplayRole(const ARole: string): string;
begin
  if SameText(ARole, 'admin') then
    Exit('Pääkäyttäjä');

  if Trim(ARole) = '' then
    Exit('Rooli puuttuu');

  Result := ARole;
end;

procedure TfirstScreen.FormActivate(Sender: TObject);
begin
  // FDashboardLoaded estää että dashboard avataan uudelleen joka kerta
  // kun ikkuna aktivoituu (esim. alt-tab)
  if FDashboardLoaded then
    Exit;

  FDashboardLoaded := True;

  if TUserSessionFMX.HasPermission('tab.overview') then
  begin
    ShowDashboard;
  end;
end;

procedure TfirstScreen.ShowDashboard;
begin
  SetActiveButton(buttonFirstScreen);
  OpenFrame(TFrame3);
end;

procedure TfirstScreen.ShowUserManagement;
begin
  if not TUserSessionFMX.HasPermission('tab.users') then
  begin
    ShowMessage('Sinulla ei ole oikeuksia tähän.');
    Exit;
  end;

  try
    SetActiveButton(buttonUserManagement);
    OpenFrame(TFrame4);  // TFrame4 = UserManagementFrame2
  except
    on E: Exception do
    begin
      ShowMessage('Virhe avattaessa käyttäjähallintaa: ' + E.Message);
    end;
  end;
end;

procedure TfirstScreen.ShowMasterData;
begin
  if not TUserSessionFMX.HasPermission('tab.masterdata') then
  begin
    ShowMessage('Sinulla ei ole oikeuksia tähän.');
    Exit;
  end;

  SetActiveButton(buttonMasterData);
  OpenFrame(TMasterDataFrame);  // Avaa MasterData-framen
end;

procedure TfirstScreen.masterDataButtonClick(Sender: TObject);
begin
  ShowMasterData;
end;

procedure TfirstScreen.buttonUserManagementClick(Sender: TObject);
begin
  ShowUserManagement;
end;

/// <summary>
/// Päivittää vasemman palkin painikkeiden (TRectangle) taustavärin
/// </summary>
procedure TfirstScreen.UpdateButtonColors;
var
  i: Integer;
begin
  for i := 0 to LeftSideScrollBox.Content.ChildrenCount - 1 do
    if LeftSideScrollBox.Content.Children[i] is TRectangle then
      TRectangle(LeftSideScrollBox.Content.Children[i]).Fill.Color := $FF202F3E;
end;

/// <summary>
/// Asettaa aktiivisen napin värin ja päivittää ActiveMenu-muuttujan
/// </summary>
procedure TfirstScreen.SetActiveButton(Button: TRectangle);
begin
  if not Assigned(Button) then
    Exit;

  // Päivitä kaikkien napojen värit
  UpdateButtonColors;

  // Aseta aktiivinen nappi
  ActiveMenu := Button;
  Button.Fill.Color := $FF00BBA7;
end;

/// <summary>
/// Käsittelee vasemman palkin painikkeiden painamisen.
/// Muuttaa aktiivisen toiminnon painikkeen taustavärin ja kutsuu näkymää (Frame) aukaisevaa metodia
/// </summary>
procedure TfirstScreen.MenuButtonClick(Sender: TObject);
var
  TargetRect: TRectangle;
begin
  if Sender is TRectangle then
  begin
    TargetRect := TRectangle(Sender);

    // Aseta aktiivinen nappi
    SetActiveButton(TargetRect);

    case TargetRect.Tag of
      1: ShowDashboard;               // Yleisnäkymä
      2: ShowUserManagement;          // Käyttäjähallinta
      3: ShowMasterData;              // Päätiedot (MasterData)
      4: ShowMessage('Parametrit - tulossa myöhemmin');  // Parametrit
      5: (OpenFrame(TFrame2) as TFrame2).LoadData;          // Audit
      6: ShowMessage('Asetukset - tulossa myöhemmin');   // Asetukset
    end;
  end;
end;

/// <summary>
/// Aloittaa mouse hover efektin, joka muuttaa painikkeen taustaväriä vaaleammaksi.
/// Ei muuta taustaväriä, jos painike on aktiivinen painike.
/// </summary>
procedure TfirstScreen.MenuMouseEnter(Sender: TObject);
var
  TargetRect: TRectangle;
begin
  if Sender is TRectangle then
  begin
    TargetRect := TRectangle(Sender);
    if TargetRect <> ActiveMenu then
      TargetRect.Fill.Color := $FF2A3F52;
  end;
end;

/// <summary>
/// Lopettaa mouse hover efektin.
/// Ei muuta taustaväriä, jos painike on aktiivinen painike.
/// </summary>
procedure TfirstScreen.MenuMouseLeave(Sender: TObject);
var
  TargetRect: TRectangle;
begin
  if Sender is TRectangle then
  begin
    TargetRect := TRectangle(Sender);
    if TargetRect <> ActiveMenu then
      TargetRect.Fill.Color := $FF202F3E;
  end;
end;

/// <summary>
/// Vapauttaa nykyisen näkymän (Framen) ja avaa uuden tilalle.
/// Palauttaa luodun Framen, jotta tätä kutsuvassa luokassa voidaan hyödyntää sen sisältämiä funktioita.
/// </summary>
function TfirstScreen.OpenFrame(AFrameClass: TFrameClass): TFrame;
begin
  if Assigned(FCurrentFrame) then
  begin
    FCurrentFrame.Free;
    FCurrentFrame := nil;
  end;

  try
    FCurrentFrame := AFrameClass.Create(Self);
    FCurrentFrame.Parent := RightSideScrollBox;
    FCurrentFrame.Align := TAlignLayout.Client;
    Result := FCurrentFrame;
  except
    on E: Exception do
    begin
      raise;
    end;
  end;
end;

end.
