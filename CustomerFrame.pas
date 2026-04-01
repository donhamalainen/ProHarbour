unit CustomerFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Objects, FMX.Edit, FMX.ListBox, FMX.Layouts,
  CustomerRowFrame;

type
  TOnSaveCustomer = reference to procedure(Sender:TObject; const Name, ContactPerson, PhoneNumber, Email: String; status: Boolean);
  TOnCancel = reference to procedure(Sender: TObject);

  TFrame8 = class(TFrame)
    backgroundColor: TRectangle;
    headerLabel: TLabel;
    nameHeader: TLabel;
    nameEdit: TEdit;
    saveButton: TButton;
    cancelButton: TButton;
    contantPersonHeader: TLabel;
    contactPersonEdit: TEdit;
    contactsLabel: TLabel;
    phoneNumberEdit: TEdit;
    phoneNumberLabel: TLabel;
    emailHeader: TLabel;
    emailEdit: TEdit;
    statusHeader: TLabel;
    buttons: TLayout;
    status: TCheckBox;
    Layout1: TLayout;

    procedure cancelButtonClick(Sender: TObject);
    procedure saveButtonClick(Sender: TObject);
  private
    FOnSave: TOnSaveCustomer;
    FOnCancel: TOnCancel;
    FID: Integer;
  public
    procedure SetupFrame(ASender: TObject);
    property OnSave: TOnSaveCustomer read FOnSave write FOnSave;
    property OnCancel: TOnCancel read FOnCancel write FOnCancel;
    procedure EditButtonClick(Customer: TCustomerRow);
    function getID(): Integer;
    procedure setID(const id: Integer);
  end;

implementation

{$R *.fmx}


function TFrame8.getID(): Integer;
begin
  result := FID;
end;

procedure TFrame8.setID(const id: Integer);
begin
  FID := id;
end;

procedure TFrame8.cancelButtonClick(Sender: TObject);
begin
  if Assigned(FOnCancel) then
    FOnCancel(Self);
end;


procedure TFrame8.saveButtonClick(Sender: TObject);
begin
    if Assigned(FOnSave) then
    FOnSave(Self,
      nameEdit.Text,
      contactPersonEdit.Text,
      phoneNumberEdit.Text,
      emailEdit.Text,
      status.IsChecked);
end;

procedure TFrame8.SetupFrame(ASender: TObject);
begin
  if ASender is TRectangle then
  begin
    if TRectangle(ASender).Name = 'addButton' then
      headerLabel.Text := 'Luo uusi asiakas'
    else if TRectangle(ASender).Name = 'modifyCustomer' then
      headerLabel.Text := 'Muokkaa olemassa olevaa asiakasta:';
  end;

  if ASender is TButton then
  begin
    if TButton(ASender).Name = 'editButton' then
      headerLabel.Text := 'Muokkaa olemassa olevaa asiakasta:';
  end;
end;

procedure TFrame8.EditButtonClick(Customer: TCustomerRow);
begin
  FID := Customer.getID;
  nameEdit.Text := Customer.lblCustomerName.Text;
  contactPersonEdit.Text := Customer.lblContactPerson.Text;
  emailEdit.Text := Customer.lblEmail.Text;
  phoneNumberEdit.Text := Customer.lblPhoneNumber.Text;
  status.IsChecked := Customer.status;
end;

end.
