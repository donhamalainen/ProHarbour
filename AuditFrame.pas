unit AuditFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Objects, FMX.Layouts, FMX.Edit, FMX.Controls.Presentation, FMX.ListBox,
  AuditDataAccess;

type
  TFrame2 = class(TFrame)
    auditSection: TRectangle;
    auditLayout: TLayout;
    searchBarSection: TLayout;
    searchBarStyle: TRectangle;
    searchBar: TEdit;
    Path1: TPath;
    headerSection: TRectangle;
    timeStampLabel: TLabel;
    userLabel: TLabel;
    crudLabel: TLabel;
    targetLabel: TLabel;
    infoLabel: TLabel;
    customerVertScrollBox: TVertScrollBox;
    firstSection: TLayout;
    auditLabel: TLabel;
    headerLabel: TLabel;
    descriptionLabel: TLabel;
    dropDownMenu: TComboBox;
    dropDownSection: TLayout;
    overViewLayout: TLayout;
    addButton: TRectangle;
    createView: TRectangle;
    Label1: TLabel;
    Label2: TLabel;
    updateView: TRectangle;
    Label3: TLabel;
    Label4: TLabel;
    deletedView: TRectangle;
    Label5: TLabel;
    Label6: TLabel;
    loginView: TRectangle;
    Label7: TLabel;
    Label8: TLabel;
    procedure dropDownMenuChange(Sender: TObject);
    procedure searchBarChangeTracking(Sender: TObject);
  private
    // Kaikki haetut rivit muistissa - hakusuodatus ei tee uutta kantakyselya
    FAllLogs: TArray<TAuditRecord>;

    // Tyhjentaa scrollboxin ja piirtaa ALogs-taulukon rivit
    procedure RenderRows(const ALogs: TArray<TAuditRecord>);

    // Paivittaa summary-korttien luvut kannasta
    procedure RefreshSummary;

    // Palauttaa valitun dropdown-valinnan eventtype-suodattimena
    // Palauttaa '', jos valittu 'Kaikki tapahtumat'
    function SelectedEventTypeFilter: string;
  public
    // Kutsutaan kun frame tulee nakyviin.
    // Hakee summary-luvut korteille ja kaikki rivit scrollboxiin.
    procedure LoadData;
  end;

implementation

{$R *.fmx}

uses
  System.DateUtils;

// ---------------------------------------------------------------------------
// Apufunktio: luo CRUD-badge (vari kertoo toiminnon)
// ---------------------------------------------------------------------------
function MakeBadge(const AEventType: string; AParent: TControl): TRectangle;
var
  Rect:  TRectangle;
  Lbl:   TLabel;
  Color: TAlphaColor;
begin
  if      SameText(AEventType, 'CREATE') then Color := $FF2ECC71  // vihrea
  else if SameText(AEventType, 'UPDATE') then Color := $FF3498DB  // sininen
  else if SameText(AEventType, 'DELETE') then Color := $FFE74C3C  // punainen
  else if SameText(AEventType, 'LOGIN')  then Color := $FF9B59B6  // violetti
  else                                        Color := $FF95A5A6; // harmaa

  Rect := TRectangle.Create(AParent);
  Rect.Parent      := AParent;
  Rect.Width       := 70;
  Rect.Height      := 22;
  Rect.Position.X  := 0;
  Rect.Position.Y  := 9;
  Rect.XRadius     := 4;
  Rect.YRadius     := 4;
  Rect.Fill.Color  := Color;
  Rect.Stroke.Kind := TBrushKind.None;

  Lbl := TLabel.Create(Rect);
  Lbl.Parent    := Rect;
  Lbl.Align     := TAlignLayout.Client;
  Lbl.Text      := UpperCase(AEventType);
  Lbl.StyledSettings := Lbl.StyledSettings - [TStyledSetting.FontColor];
  Lbl.TextSettings.HorzAlign  := TTextAlign.Center;
  Lbl.TextSettings.Font.Size  := 11;
  Lbl.TextSettings.FontColor  := TAlphaColorRec.White;

  Result := Rect;
end;

// ---------------------------------------------------------------------------
// Apufunktio: lisaa yksi rivi scrollboxiin
// ---------------------------------------------------------------------------
procedure AddRow(AParent: TVertScrollBox; const ARec: TAuditRecord);
var
  Row:     TLayout;
  Badge:   TRectangle;
  Divider: TLine;

  // Luo yksinkertainen tekstilabel riville
  function MakeLabel(X, Width: Single; const AText: string): TLabel;
  begin
    Result := TLabel.Create(Row);
    Result.Parent           := Row;
    Result.Position.X       := X;
    Result.Position.Y       := 12;
    Result.Width            := Width;
    Result.Height           := 18;
    Result.TextSettings.Font.Size := 13;
    Result.Text             := AText;
  end;

begin
  Row := TLayout.Create(AParent);
  Row.Parent         := AParent;
  Row.Align          := TAlignLayout.Top;
  Row.Height         := 40;
  Row.Margins.Bottom := 1;

  // Sarakkeet - leveydet vastaavat headerSection-labelien sijainteja
  MakeLabel(20,  200, FormatDateTime('yyyy-mm-dd hh:nn:ss', ARec.EventTime));
  MakeLabel(240, 140, ARec.Username);

  // Toiminto-badge sarakkeen kohdalla
  Badge            := MakeBadge(ARec.EventType, Row);
  Badge.Position.X := 400;

  MakeLabel(570, 110, ARec.Target);
  MakeLabel(690, 270, ARec.Details);
  // Alaviiva-erotin
  Divider := TLine.Create(Row);
  Divider.Parent       := Row;
  Divider.Align        := TAlignLayout.Bottom;
  Divider.Height       := 1;
  Divider.Stroke.Color := $FFE8E8E8;
end;

// ---------------------------------------------------------------------------

procedure TFrame2.RefreshSummary;
var
  DAO:     TAuditDataAccess;
  Summary: TAuditSummary;
begin
  DAO := TAuditDataAccess.Create;
  try
    Summary := DAO.GetSummary;
    Label2.Text := Summary.CreateCount.ToString;
    Label4.Text := Summary.UpdateCount.ToString;
    Label6.Text := Summary.DeleteCount.ToString;
    Label8.Text := Summary.LoginCount.ToString;
  finally
    DAO.Free;
  end;
end;

procedure TFrame2.LoadData;
var
  DAO: TAuditDataAccess;
begin
  DAO := TAuditDataAccess.Create;
  try
    FAllLogs := DAO.GetLogs('');
  finally
    DAO.Free;
  end;

  RefreshSummary;

  // ForceQueue varmistaa etta RenderRows ajetaan vasta kun UI on valmis
  TThread.ForceQueue(nil, procedure
  begin
    RenderRows(FAllLogs);
  end);
end;

procedure TFrame2.RenderRows(const ALogs: TArray<TAuditRecord>);
var
  I:        Integer;
  Search:   string;
  Rec:      TAuditRecord;
  Filtered: TArray<TAuditRecord>;
  Count:    Integer;
begin
  // Tyhjenna scrollbox
  customerVertScrollBox.BeginUpdate;
  try
    while customerVertScrollBox.Content.ChildrenCount > 0 do
      customerVertScrollBox.Content.Children[0].Free;
  finally
    customerVertScrollBox.EndUpdate;
  end;

  // In-memory hakusuodatus - ei uutta kantakyselya
  Search := LowerCase(Trim(searchBar.Text));
  Count  := 0;
  SetLength(Filtered, Length(ALogs));

  for I := 0 to High(ALogs) do
  begin
    Rec := ALogs[I];
    if (Search = '') or
       (Pos(Search, LowerCase(Rec.Username))  > 0) or
       (Pos(Search, LowerCase(Rec.EventType)) > 0) or
       (Pos(Search, LowerCase(Rec.Details))   > 0)
    then
    begin
      Filtered[Count] := Rec;
      Inc(Count);
    end;
  end;
  SetLength(Filtered, Count);

  for I := 0 to High(Filtered) do
    AddRow(customerVertScrollBox, Filtered[I]);
end;

function TFrame2.SelectedEventTypeFilter: string;
begin
  case dropDownMenu.ItemIndex of
    1: Result := 'CREATE';
    2: Result := 'UPDATE';
    3: Result := 'DELETE';
    4: Result := 'LOGIN';
  else
    Result := '';
  end;
end;

procedure TFrame2.dropDownMenuChange(Sender: TObject);
var
  DAO: TAuditDataAccess;
begin
  // Dropdown muuttui - hae uudet rivit kannasta valitulla suodattimella
  DAO := TAuditDataAccess.Create;
  try
    FAllLogs := DAO.GetLogs(SelectedEventTypeFilter);
  finally
    DAO.Free;
  end;
  RefreshSummary;
  RenderRows(FAllLogs);
end;

procedure TFrame2.searchBarChangeTracking(Sender: TObject);
begin
  // Hakukentta muuttui - suodata muistissa olevat rivit, ei kantakyselya
  RenderRows(FAllLogs);
end;

end.
