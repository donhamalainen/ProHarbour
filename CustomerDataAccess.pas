unit CustomerDataAccess;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client,
  System.JSON,
  DatabaseConnection;

type
  TCustomerRecord = record
    id: Integer;
    Name: string;
    ContactPerson: string;
    PhoneNumber: string;
    Email: string;
    status: Boolean;
  end;

type
  TCustomerDataAccess = class
  public
    function CreateCustomer(const Name, ContactPerson, PhoneNumber, Email: String; status: Boolean): TJSONObject;
    function UpdateCustomer(const id: Integer; Name, ContactPerson, PhoneNumber, Email: String; status: Boolean): TJSONObject;
    function GetAllCustomers: TArray<TCustomerRecord>;
    function GetCustomerByID(id: Integer): TFDQuery;
  end;

implementation


function TCustomerDataAccess.CreateCustomer(
  const Name, ContactPerson, PhoneNumber, Email: String; status: Boolean): TJSONObject;
var
  Qry: TFDQuery;
  CustomerID: Integer;
begin
  Result := TJSONObject.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;

    try
      // Tietokanta kysely ja sen parametrit uudelle asiakkaalle. Palauta ID
      Qry.SQL.Text :=
        'INSERT INTO customers (name, contact_person, phone_number, email, status) ' +
        'VALUES (:name, :contact_person, :phone_number, :email, :status) RETURNING id';

      // Sijoitetaan arvot parametreihin
      Qry.ParamByName('name').AsString := Name;
      Qry.ParamByName('contact_person').AsString := ContactPerson;
      Qry.ParamByName('phone_number').AsString := PhoneNumber;
      Qry.ParamByName('email').AsString := Email;
      Qry.ParamByName('status').AsBoolean := status;

      // Avataan tietokanta kysely
      Qry.Open;

      // Talletetaan tietokannan ID
      CustomerID := Qry.FieldByName('id').AsInteger;

      Qry.Connection.Commit;

      Result.AddPair('id', TJSONNumber.Create(CustomerID));
      Result.AddPair('status', 'success');
      Result.AddPair('message', 'Asiakas luotu onnistuneesti');

    except
      on E: Exception do
      begin
        Qry.Connection.Rollback;
        Result.AddPair('status', 'error');
        Result.AddPair('message', E.Message);

        raise Exception.Create('Tietokantavirhe asiakasta tallentaessa: ' + E.Message);
      end;
    end;

  finally
    Qry.Free;
  end;
end;

function TCustomerDataAccess.GetAllCustomers: TArray<TCustomerRecord>;
var
  Qry: TFDQuery;
  List: TList<TCustomerRecord>;
  Customer: TCustomerRecord;
begin
  List := TList<TCustomerRecord>.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.SQL.Text :=
      'SELECT id, name, contact_person, phone_number, email, status ' +
      'FROM customers ' +
      'ORDER BY id';
    Qry.Open;

    while not Qry.Eof do
    begin
      Customer.id := Qry.FieldByName('id').AsInteger;
      Customer.Name := Qry.FieldByName('name').AsString;
      Customer.ContactPerson := Qry.FieldByName('contact_person').AsString;
      Customer.PhoneNumber := Qry.FieldByName('phone_number').AsString;
      Customer.Email := Qry.FieldByName('email').AsString;
      Customer.status := Qry.FieldByName('status').AsBoolean;
      List.Add(Customer);
      Qry.Next;
    end;

    Result := List.ToArray;
  finally
    Qry.Free;
    List.Free;
  end;
end;

function TCustomerDataAccess.GetCustomerByID(id: Integer): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := TDatabaseConnection.GetConnection;
    Result.SQL.Text :=
      'SELECT id, name, contact_person, phone_number, email, status ' +
      'FROM customers ' +
      'WHERE id = :id';
    Result.ParamByName('id').AsInteger := id;
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

function TCustomerDataAccess.UpdateCustomer(
  const id: Integer; Name, ContactPerson, PhoneNumber, Email: String; status: Boolean): TJSONObject;
var
  Qry: TFDQuery;
begin
  Result := TJSONObject.Create;
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := TDatabaseConnection.GetConnection;
    Qry.Connection.StartTransaction;

    try
      // Tietokanta kysely joka päivittää muut kohdat paitsi ID
      // WHERE varmistaa, että päivitetään oikeaa asiakasta id:llä
      Qry.SQL.Text :=
        'UPDATE customers ' +
        'SET name = :name, ' +
        '    contact_person = :contact_person, ' +
        '    phone_number = :phone_number, ' +
        '    email = :email, ' +
        '    status = :status ' +
        'WHERE id = :id';

      // Sijoitetaan arvot parametreihin
      Qry.ParamByName('id').AsInteger := ID;  // Käytetään hakuehtona!
      Qry.ParamByName('name').AsString := Name;
      Qry.ParamByName('contact_person').AsString := ContactPerson;
      Qry.ParamByName('phone_number').AsString := PhoneNumber;
      Qry.ParamByName('email').AsString := Email;
      Qry.ParamByName('status').AsBoolean := status;

      // Suoritetaan tietokanta kysely
      Qry.ExecSQL;

      // Jos RowsAffected on 0 kyseistä ID:tä ollut olemassa
      if Qry.RowsAffected > 0 then
      begin
        Qry.Connection.Commit;
        Result.AddPair('success', TJSONBool.Create(True));
        Result.AddPair('message', 'Tiedot päivitetty ID:lle ' + ID.ToString);
      end
      else
      begin
        Qry.Connection.Rollback;
        Result.AddPair('success', TJSONBool.Create(False));
        Result.AddPair('message', 'Päivitys epäonnistui: ID ' + ID.ToString + ' ei löydy.');
      end;

    except
      on E: Exception do
      begin
        if Qry.Connection.InTransaction then
          Qry.Connection.Rollback;
        Result.AddPair('success', TJSONBool.Create(False));
        Result.AddPair('error', E.Message);
      end;
    end;

  finally
    Qry.Free;
  end;
end;

end.
