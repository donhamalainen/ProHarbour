unit MasterDataFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.Objects, FMX.Ani, FMX.Edit,
  REST.Types, REST.Client, Data.Bind.Components, System.JSON,
  Data.Bind.ObjectScope,
  CustomerRowFrame,
  CustomerFrame,
  CustomerDataAccess,
  AuditManager,
  UserManager,
  UserSessionFMX;

type
  TMasterDataFrame = class(TFrame)
    firstSection: TLayout;
    masterDataLabel: TLabel;
    masterDataSection: TRectangle;
    descriptionLabel: TLabel;
    headerLabel: TLabel;
    header: TRectangle;
    leftSideLayout: TLayout;
    addButton: TRectangle;
    firstScreen_leftside_hover: TBrushObject;
    addButtonLabel: TLabel;
    customersLayout: TLayout;
    activeModeSection: TRectangle;
    customersButton: TLayout;
    customersLabel: TLabel;
    customerActiveLine: TLine;
    productButton: TLayout;
    productLabel: TLabel;
    productActiveLine: TLine;
    supplierButton: TLayout;
    supplierLabel: TLabel;
    supplierActiveLine: TLine;
    searchBarSection: TLayout;
    searchBarStyle: TRectangle;
    searchBar: TEdit;
    Path1: TPath;
    filterButton: TRectangle;
    filterButtonLabel: TLabel;
    parametersButtonIcon: TPath;
    headerSection: TRectangle;
    customerVertScrollBox: TVertScrollBox;
    customerHeaderLabel: TLabel;
    contactPersonHeaderLabel: TLabel;
    contactHeaderLabel: TLabel;
    statusHeaderLabel: TLabel;
    controlsHeaderLabel: TLabel;
    RectAnimation1: TRectAnimation;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    productLayout: TLayout;
    productSearchBarSection: TLayout;
    productSearchBarStyle: TRectangle;
    productSearchBar: TEdit;
    Path2: TPath;
    productFilterButton: TRectangle;
    productFilterButtonLabel: TLabel;
    Path3: TPath;
    headerSectionProduct: TRectangle;
    productNameHeader: TLabel;
    productCategoryHeader: TLabel;
    priceHeader: TLabel;
    unitHeader: TLabel;
    productControlHeader: TLabel;
    productVertScrollBox: TVertScrollBox;
    supplierLayout: TLayout;
    supplierSearchBarSection: TLayout;
    supplierSearchBarStyle: TRectangle;
    supplierSearchBar: TEdit;
    Path4: TPath;
    supplierFilterButton: TRectangle;
    supplierFilterButtonLabel: TLabel;
    Path5: TPath;
    headerSectionSupplier: TRectangle;
    supplierNameHeader: TLabel;
    supplierTypeHeader: TLabel;
    supplierContactHeader: TLabel;
    supplierCountryHeader: TLabel;
    supplierControlsHeader: TLabel;
    supplierVertScrollBox: TVertScrollBox;
    procedure addButtonClick(Sender: TObject);
    procedure activeModeClick(Sender: TObject);
  private
    CustomerDataAccess: TCustomerDataAccess;
    procedure CreateUserCustomerRow(const Customerdata: TCustomerRecord);
  public
    procedure LoadCustomers;
    procedure LoadData;
    constructor Create(AOwner: TComponent); override;
    function CreateOverlay: TRectangle;
  end;

implementation

{$R *.fmx}

constructor TMasterDataFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  LoadCustomers;
end;

procedure TMasterDataFrame.addButtonClick(Sender: TObject);
var
  CustomerFrame: TFrame8;
  Overlay: TRectangle;
begin
  Overlay := CreateOverlay();

  CustomerFrame := TFrame8.Create(Self);
  CustomerFrame.Name := '';
  CustomerFrame.Parent := Overlay;

  CustomerFrame.Align := TAlignLayout.Center;

  CustomerFrame.SetupFrame(Sender);

 CustomerFrame.OnSave :=
  procedure (Sender: TObject; const Name, ContactPerson, PhoneNumber, Email: String; status: Boolean)
  var
    LResult:    TJSONObject;
    CustomerID: Integer;
    Actor:      TUser;
    LID:        TJSONValue;
  begin
    LResult := CustomerDataAccess.CreateCustomer(Name, ContactPerson, PhoneNumber, Email, status);
    try
      CustomerID := 0;
      LID := LResult.FindValue('id');
      if Assigned(LID) then
        CustomerID := LID.Value.ToInteger;

      CustomerFrame.setID(CustomerID);

      // Rakennetaan Actor session tiedoista - ei ylimaaraaista kantakyselya
      Actor := TUser.Create;
      try
        Actor.Username := TUserSessionFMX.CurrentUsername;
        Actor.Role     := TUserSessionFMX.CurrentUserRole;
        TAuditManager.Log('CREATE', 'Customer', CustomerID,
                          'Uusi asiakas luotu: ' + Name, Actor);
      finally
        Actor.Free;
      end;
    finally
      LResult.Free;
    end;

    customerVertScrollBox.RealignContent;
    Overlay.DisposeOf;
    LoadCustomers;
  end;

  CustomerFrame.OnCancel :=
    procedure(Sender: TObject)
    begin
      customerVertScrollBox.RealignContent;
      Overlay.DisposeOf;
      LoadCustomers;
    end;


end;

procedure TMasterDataFrame.loadData;
begin
  Visible := True;
  BringToFront;

  firstSection.visible := True;
  masterDataLabel.visible := True;
end;

procedure TMasterDataFrame.LoadCustomers;
var
  Customers: TArray<TCustomerRecord>;
  i: Integer;
begin
  // Estää piirtämisen päivityksen ajaksi
  customerVertScrollBox.BeginUpdate;
  try
    // Tyhjennä scrollbox vanhat merkinnät
    customerVertScrollBox.Content.DeleteChildren;

    // Hae data
    Customers := CustomerDataAccess.GetAllCustomers;

    // Luo käyttöliittymärivit
    for i := 0 to Length(Customers) - 1 do
    begin
      CreateUserCustomerRow(Customers[i]);
    end;
  finally
    customerVertScrollBox.EndUpdate;
  end;
end;

procedure TMasterDataFrame.CreateUserCustomerRow(const Customerdata: TCustomerRecord);
  var
    NewRow: TCustomerRow;
  begin
    // Luodaan uusi instanssi CustomerRow ja laitetaan scrollBox sisään
    NewRow := TCustomerRow.Create(self);
    NewRow.Name := '';  // ilman tätä Uusi painike valittaa, että saman niminen löytyy jo
    NewRow.Parent := customerVertScrollBox;

    // Asettelu instanssille
    NewRow.Align := TAlignLayout.Top;
    NewRow.Margins.Bottom := 5;

    NewRow.Setup(Customerdata.id,
      Customerdata.Name,
      Customerdata.ContactPerson,
      Customerdata.PhoneNumber,
      Customerdata.Email,
      Customerdata.Status);
  end;

function TMasterDataFrame.CreateOverlay: TRectangle;
var
  Overlay: TRectangle;
begin
  Overlay := Trectangle.Create(Self);
  Overlay.Parent := Self;
  Overlay.Align := TAlignLayout.Contents;
  Overlay.Fill.Color := $88000000;
  Overlay.Stroke.Kind := TBrushKind.None;

  Result := Overlay;
end;

procedure TMasterDataFrame.activeModeClick(Sender: TObject);
begin
  if Sender = customersButton then
  begin
    // Muut näkymät pois näkyvistä
    productLayout.Visible := false;
    supplierLayout.Visible := false;

    // Napin näkymä näkyväksi
    customersLayout.Visible := true;

    // Napin värien vaihto turkoosiin
    customersLabel.FontColor := $FF00BBA7;
    customerActiveLine.Visible := True;

    // Muiden nappien värien vaihto mustaksi
    productLabel.FontColor := TAlphaColors.Black;
    productActiveLine.Visible := false;
    supplierLabel.FontColor := TAlphaColors.Black;
    supplierActiveLine.Visible := false;

    // Ladataan asiakkkaat scrollboxiin
    LoadCustomers;
  end
  else if Sender = productButton then
  begin
    // Muut näkymät pois näkyvistä
    customersLayout.Visible := false;
    supplierLayout.Visible := false;


    // Napin näkymä näkyväksi
    productLayout.Visible := true;

    // Napin värien vaihto turkoosiin
    productLabel.FontColor := $FF00BBA7;
    productActiveLine.Visible := True;

    // Muiden nappien värien vaihto mustaksi
    customersLabel.FontColor := TAlphaColors.Black;
    customerActiveLine.Visible := False;
    supplierLabel.FontColor := TAlphaColors.Black;
    supplierActiveLine.Visible := false;

    // TODO: Ladataan tuotteet scrollboxiin

  end
  else if Sender = supplierButton then
  begin
      // Muut näkymät pois näkyvistä
    customersLayout.Visible := false;
    productLayout.Visible := false;


    // Napin näkymä näkyväksi
    supplierLayout.Visible := true;

    // Napin värien vaihto turkoosiin
    supplierLabel.FontColor := $FF00BBA7;
    supplierActiveLine.Visible := True;

    // Muiden nappien värien vaihto mustaksi
    customersLabel.FontColor := TAlphaColors.Black;
    customerActiveLine.Visible := False;
    productLabel.FontColor := TAlphaColors.Black;
    productActiveLine.Visible := false;

    // TODO: Ladataan toimittajat scrollboxiin

  end;




end;
end.
