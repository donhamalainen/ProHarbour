unit AuditDataAccess;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Stan.Param,
  FireDAC.Comp.Client;

type
  TAuditRecord = record
    ID:        Integer;
    EventTime: TDateTime;
    UserID:    Integer;
    Username:  string;
    EventType: string;
    Target:    string;
    Details:   string;
  end;

  TAuditSummary = record
    CreateCount: Integer;
    UpdateCount: Integer;
    DeleteCount: Integer;
    LoginCount:  Integer;
  end;

  TAuditDataAccess = class
  public
    procedure LogEvent(
      AUserID:          Integer;
      const AUsername,
            AEventType,
            ATarget,
            ADetails:   string
    );

    function GetLogs(const AEventTypeFilter: string): TArray<TAuditRecord>;

    function GetSummary: TAuditSummary;
  end;

implementation

uses
  DatabaseConnection;

procedure TAuditDataAccess.LogEvent(
  AUserID:          Integer;
  const AUsername,
        AEventType,
        ATarget,
        ADetails:   string
);
var
  Qry: TFDQuery;
begin
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'INSERT INTO auditlog (userid, username, eventtype, target, details) ' +
      'VALUES (:userid, :username, :eventtype, :target, :details)';
    Qry.ParamByName('userid').AsInteger   := AUserID;
    Qry.ParamByName('username').AsString  := AUsername;
    Qry.ParamByName('eventtype').AsString := AEventType;
    Qry.ParamByName('target').AsString    := ATarget;
    Qry.ParamByName('details').AsString   := ADetails;
    Qry.ExecSQL;
  finally
    Qry.Free;
  end;
end;

function TAuditDataAccess.GetLogs(const AEventTypeFilter: string): TArray<TAuditRecord>;
var
  Qry:  TFDQuery;
  List: TList<TAuditRecord>;
  Rec:  TAuditRecord;
  SQL:  string;
begin
  List := TList<TAuditRecord>.Create;
  Qry  := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;

    SQL :=
      'SELECT id, eventtime, userid, username, eventtype, target, details ' +
      'FROM auditlog ';

    if AEventTypeFilter <> '' then
      SQL := SQL + 'WHERE eventtype = :filter '
    else
      SQL := SQL + 'WHERE 1=1 ';

    SQL := SQL + 'ORDER BY eventtime DESC LIMIT 500';

    Qry.SQL.Text := SQL;
    if AEventTypeFilter <> '' then
      Qry.ParamByName('filter').AsString := AEventTypeFilter;

    Qry.Open;
    while not Qry.Eof do
    begin
      Rec.ID        := Qry.FieldByName('id').AsInteger;
      Rec.EventTime := Qry.FieldByName('eventtime').AsDateTime;
      Rec.UserID    := Qry.FieldByName('userid').AsInteger;
      Rec.Username  := Qry.FieldByName('username').AsString;
      Rec.EventType := Qry.FieldByName('eventtype').AsString;
      Rec.Target    := Qry.FieldByName('target').AsString;
      Rec.Details   := Qry.FieldByName('details').AsString;
      List.Add(Rec);
      Qry.Next;
    end;
    Result := List.ToArray;
  finally
    Qry.Free;
    List.Free;
  end;
end;

function TAuditDataAccess.GetSummary: TAuditSummary;
var
  Qry: TFDQuery;
begin
  Result := Default(TAuditSummary);
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT ' +
      '  COUNT(*) FILTER (WHERE eventtype = ''CREATE'') AS create_count, ' +
      '  COUNT(*) FILTER (WHERE eventtype = ''UPDATE'') AS update_count, ' +
      '  COUNT(*) FILTER (WHERE eventtype = ''DELETE'') AS delete_count, ' +
      '  COUNT(*) FILTER (WHERE eventtype = ''LOGIN'')  AS login_count  ' +
      'FROM auditlog';
    Qry.Open;
    if not Qry.IsEmpty then
    begin
      Result.CreateCount := Qry.FieldByName('create_count').AsInteger;
      Result.UpdateCount := Qry.FieldByName('update_count').AsInteger;
      Result.DeleteCount := Qry.FieldByName('delete_count').AsInteger;
      Result.LoginCount  := Qry.FieldByName('login_count').AsInteger;
    end;
  finally
    Qry.Free;
  end;
end;

end.
