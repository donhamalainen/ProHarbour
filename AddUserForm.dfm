object AddUserForm: TAddUserForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Lis'#195#164#195#164' uusi k'#195#164'ytt'#195#164'j'#195#164
  ClientHeight = 280
  ClientWidth = 400
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 400
    Height = 280
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object lblUsername: TLabel
      Left = 20
      Top = 20
      Width = 84
      Height = 13
      Caption = 'K'#195#164'ytt'#195#164'j'#195#164'nimi:'
    end
    object lblEmail: TLabel
      Left = 20
      Top = 70
      Width = 70
      Height = 13
      Caption = 'S'#195#164'hk'#195#182'posti:'
    end
    object lblPassword: TLabel
      Left = 20
      Top = 120
      Width = 47
      Height = 13
      Caption = 'Salasana:'
    end
    object lblRole: TLabel
      Left = 20
      Top = 170
      Width = 27
      Height = 13
      Caption = 'Rooli:'
    end
    object edtUsername: TEdit
      Left = 20
      Top = 40
      Width = 360
      Height = 21
      TabOrder = 0
    end
    object edtEmail: TEdit
      Left = 20
      Top = 90
      Width = 360
      Height = 21
      TabOrder = 1
    end
    object edtPassword: TEdit
      Left = 20
      Top = 140
      Width = 360
      Height = 21
      PasswordChar = '*'
      TabOrder = 2
    end
    object cmbRole: TComboBox
      Left = 20
      Top = 190
      Width = 360
      Height = 21
      Style = csDropDownList
      TabOrder = 3
    end
    object btnSave: TButton
      Left = 180
      Top = 230
      Width = 100
      Height = 25
      Caption = 'Tallenna'
      TabOrder = 4
      OnClick = btnSaveClick
    end
    object btnCancel: TButton
      Left = 290
      Top = 230
      Width = 90
      Height = 25
      Caption = 'Peruuta'
      TabOrder = 5
      OnClick = btnCancelClick
    end
  end
end
