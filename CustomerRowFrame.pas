unit CustomerRowFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Objects, FMX.Controls.Presentation, System.JSON,
  CustomerDataAccess, FMX.Layouts,
  UserManager,
  AuditManager,
  UserSessionFMX;

type
  TCustomerRow = class(TFrame)
    Rectangle1: TRectangle;
    lblContactPerson: TLabel;
    lblCustomerName: TLabel;
    lblStatus: TLabel;
    editButton: TButton;
    lblEmail: TLabel;
    lblPhoneNumber: TLabel;
    layoutStatus: TLayout;
    statusBadge: TRectangle;
    layoutContact: TLayout;
    procedure editButtonClick(Sender: TObject);
  private
    FID: Integer;
    procedure AddStatusBadge(const status: boolean);
  public
    status: boolean;
    procedure Setup(const ID: Integer; Name, ContactPerson, PhoneNumber, Email: String; status: Boolean);
    property ID: Integer read FID write FID;
    function getID(): Integer;
  end;

implementation

uses
  MasterDataFrame,
  CustomerFrame;

{$R *.fmx}

function TCustomerRow.getID(): Integer;
begin
  result := FID;
end;

procedure TCustomerRow.editButtonClick(Sender: TObject);
var
  Current: TFmxObject;
  OverLay : TRectangle;
  CustomerFrame: TFrame8;
  CustomerDataAccess : TCustomerDataAccess;
  MasterDataFrame : TMasterDataFrame;
begin
  // Etsit‰‰n MasterDataFrame himmennyst‰ varten
  Current := Self;
  MasterDataFrame := nil;
  while Assigned(Current) do
  begin
    if Current is TMasterDataFrame then
    begin
      MasterDataFrame := TMasterDataFrame(Current);
      Break;
    end;
    Current := Current.Parent;
  end;

  // Varmistus, jos ei lˆytynyt MasterDataFrame
  if not Assigned(MasterDataFrame) then Exit;

  // Himmennys MasterDataFrame p‰‰lle
  Overlay := MasterDataFrame.CreateOverlay;

  // Luodaan asiakkaan muokkausn‰kym‰ himmennyksen p‰‰lle
  CustomerFrame := TFrame8.Create(Self);
  CustomerFrame.Name := '';
  CustomerFrame.Parent := Overlay;
  CustomerFrame.Align := TAlignLayout.Center;

  // Lis‰ˆ‰ otsikon muokkaa.. muokkausn‰kym‰‰n
  CustomerFrame.SetupFrame(Sender);

  // Lis‰t‰‰n tiedot muokkausn‰kym‰‰n
  CustomerFrame.EditButtonClick(Self);

  // Peruuta painikkeen toiminallisuus. Sulkee himmennyksen ja p‰ivitt‰‰ MasterData n‰kym‰n
  CustomerFrame.OnCancel :=
    procedure(Sender: TObject)
    begin
      Overlay.DisposeOf;
      MasterDataFrame.LoadCustomers;
    end;

  CustomerFrame.OnSave :=
  procedure (Sender: TObject; const Name, ContactPerson, PhoneNumber, Email: String; status: Boolean)
  var
    LResult:    TJSONObject;
    Actor:      TUser;
    LID:        TJSONValue;
  begin
    LResult := CustomerDataAccess.UpdateCustomer(FID, Name, ContactPerson, PhoneNumber, Email, status);

      //        TODO: audit logiikka!

    Overlay.Free;
    MasterDataFrame.LoadCustomers;
    LResult.Free;
  end;

end;

procedure TCustomerRow.Setup(const ID: Integer; Name, ContactPerson, PhoneNumber, Email: String; status: Boolean);
begin
  FID := ID;
  lblCustomerName.Text := Name;
  lblContactPerson.Text := ContactPerson;
  lblEmail.Text := Email;
  lblPhoneNumber.Text := PhoneNumber;
  Self.status := status;
  AddStatusBadge(status);
end;

procedure TCustomerRow.AddStatusBadge(const status: boolean);
var
  Color: TAlphaColor;
begin
  if status = true then
  begin
    statusBadge.Fill.Kind := TBrushKind.Solid;
    statusBadge.Fill.Color := $FF2ECC71;  // vihre‰
    lblStatus.Text := 'Aktiivinen';
  end
  else
  begin
    statusBadge.Fill.Kind := TBrushKind.Solid;
    statusBadge.Fill.Color := $FF95A5A6; // harmaa
    lblStatus.Text := 'Ei aktiivinen';
  end;

end;

end.
