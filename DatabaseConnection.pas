unit DatabaseConnection;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf,
  FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.PG,
  FireDAC.Phys.PGDef,
  FireDAC.FMXUI.Wait,
  FireDAC.Comp.Client,
  FireDAC.Comp.UI,
  FireDAC.DApt,
  Data.DB;

type
  TDatabaseConnection = class
  private
    class var FConnection: TFDConnection;
    class var FDriverLink: TFDPhysPgDriverLink;
    class var FHost: string;
    class var FDatabase: string;
    class var FPort: Integer;
    class var FUsername: string;
    class var FPassword: string;
    class procedure SetupDriverLink;
    class function GetConnectionInternal: TFDConnection;
  public
    class function GetConnection: TFDConnection;
    class procedure Initialize(const AHost: string; APort: Integer;
      const ADatabase, AUsername, APassword: string);
    class procedure Finalize;
    class function TestConnection: Boolean;
  end;

implementation

class procedure TDatabaseConnection.SetupDriverLink;
begin
  if not Assigned(FDriverLink) then
  begin
    FDriverLink := TFDPhysPgDriverLink.Create(nil);
  end;
end;

class procedure TDatabaseConnection.Initialize(const AHost: string; APort: Integer;
  const ADatabase, AUsername, APassword: string);
begin
  FHost     := AHost;
  FPort     := APort;
  FDatabase := ADatabase;
  FUsername := AUsername;
  FPassword := APassword;

  if Assigned(FConnection) then
    Finalize;

  SetupDriverLink;

  FConnection := TFDConnection.Create(nil);
  FConnection.DriverName := 'PG';

  FConnection.Params.Values['Server']    := FHost;
  FConnection.Params.Values['Port']      := FPort.ToString;
  FConnection.Params.Values['Database']  := FDatabase;
  FConnection.Params.Values['User_Name'] := FUsername;
  FConnection.Params.Values['Password']  := FPassword;
  FConnection.Params.Values['CharacterSet'] := 'UTF8';
  FConnection.Params.Values['LoginTimeout'] := '5';
  FConnection.ResourceOptions.CmdExecTimeout := 15000;

  FConnection.LoginPrompt := False;
end;

class function TDatabaseConnection.GetConnection: TFDConnection;
begin
  Result := GetConnectionInternal;
end;

class function TDatabaseConnection.GetConnectionInternal: TFDConnection;
const
  USE_REMOTE_DB = false;
  REMOTE_HOST = '192.168.22.33';
  REMOTE_PORT = 5432;
  REMOTE_DB = 'postgres';
  REMOTE_USER = 'postgres';
  REMOTE_PASS = 'qprojects';
  LOCAL_HOST = 'localhost';
  LOCAL_PORT = 5433;
  LOCAL_DB = 'ProHarbourDB_Yhteinen';
  LOCAL_USER = 'postgres';
  LOCAL_PASS = 'tapio';
begin
  if not Assigned(FConnection) then
    if USE_REMOTE_DB then
      Initialize(REMOTE_HOST, REMOTE_PORT, REMOTE_DB, REMOTE_USER, REMOTE_PASS)
    else
      Initialize(LOCAL_HOST, LOCAL_PORT, LOCAL_DB, LOCAL_USER, LOCAL_PASS);

  if not FConnection.Connected then
  begin
    try
      FConnection.Connected := True;
    except
      on E: Exception do
        raise Exception.Create(
          Format('Yhteyden avaus epäonnistui (%s:%d): %s', [FHost, FPort, E.Message])
        );
    end;
  end;

  Result := FConnection;
end;

class procedure TDatabaseConnection.Finalize;
begin
  if Assigned(FConnection) then
  begin
    if FConnection.Connected then
      FConnection.Connected := False;
    FreeAndNil(FConnection);
  end;

  if Assigned(FDriverLink) then
    FreeAndNil(FDriverLink);
end;

class function TDatabaseConnection.TestConnection: Boolean;
begin
  Result := False;
  try
    if Assigned(FConnection) and FConnection.Connected then
      Result := True
    else if Assigned(FConnection) then
    begin
      FConnection.Connected := True;
      Result := True;
    end;
  except
  end;
end;

end.
