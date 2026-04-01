program ProHarbourFMX;


uses
  System.StartUpCopy,
  FMX.Forms,
  MainFormFMX in 'MainFormFMX.pas' {Login},
  AddUserFormFMX in 'AddUserFormFMX.pas' {Form5},
  firstScreenFMX in 'firstScreenFMX.pas' {Frame1: TFrame},
  UserManagementFrame in 'UserManagementFrame.pas' {UserManagementFrame: TFrame},
  RoleManagementFrame in 'RoleManagementFrame.pas' {RoleManagement: TFrame},
  AddRoleFormFMX in 'AddRoleFormFMX.pas' {AddRoleForm},
  CustomerRowFrame in 'CustomerRowFrame.pas' {CustomerRow: TFrame},
  MasterDataFrame in 'MasterDataFrame.pas' {MasterDataFrame: TFrame},
  RoleManager in 'RoleManager.pas',
  UserSessionFMX in 'UserSessionFMX.pas',
  AuditFrame in 'AuditFrame.pas' {Frame2: TFrame},
  DashboardFrame in 'DashboardFrame.pas' {Frame3: TFrame},
  UserManagementFrame2 in 'UserManagementFrame2.pas' {Frame4: TFrame},
  RoleLayoutFrame in 'RoleLayoutFrame.pas' {Frame5: TFrame},
  UsersLayoutFrame in 'UsersLayoutFrame.pas' {Frame6: TFrame},
  CustomerFrame in 'CustomerFrame.pas' {Frame8: TFrame};

{$R *.res}
begin
  Application.Initialize;
  Application.CreateForm(TLogin, Login);
  //Application.CreateForm(TAddRoleForm, AddRoleForm);
  Application.Run;
end.
