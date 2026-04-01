unit AuditManager;

interface

uses
  System.SysUtils,
  AuditDataAccess,
  UserManager;  // TUser

type
  TAuditManager = class
  public
  class procedure Log(
  const AEventType, ATargetType: string;
  ATargetID: Integer;
  const ADetails: string;
  ACurrentUser: TUser
);

    class procedure LogLoginFailed(const AAttemptedUsername: string);
  end;

implementation

class procedure TAuditManager.Log(
  const AEventType,
        ATargetType: string;
  ATargetID:         Integer;
  const ADetails:    string;
  ACurrentUser:      TUser
);
var
  DAO:      TAuditDataAccess;
  UserID:   Integer;
  Username: string;
  Target:   string;
  Details:  string;
begin
  if Assigned(ACurrentUser) then
  begin
    UserID   := ACurrentUser.ID;
    Username := ACurrentUser.Username;
  end
  else
  begin
    UserID   := 0;
    Username := 'System';
  end;

  // Details muodostuu nyt pelkästä ADetails-parametrista
  Details := ADetails;

// Target muodostuu ATargetType + mahdollinen ID
  if ATargetID > 0 then
    Target := ATargetType + '/' + ATargetID.ToString
  else
    Target := ATargetType;

  DAO := TAuditDataAccess.Create;
  try
    DAO.LogEvent(UserID, Username, UpperCase(AEventType), Target, Details);
  finally
    DAO.Free;
  end;
end;

class procedure TAuditManager.LogLoginFailed(const AAttemptedUsername: string);
var
  DAO: TAuditDataAccess;
begin
  DAO := TAuditDataAccess.Create;
  try
    DAO.LogEvent(0, AAttemptedUsername, 'LOGIN', 'System',
             'Epaonnistunut kirjautumisyritys');;
  finally
    DAO.Free;
  end;
end;

end.
