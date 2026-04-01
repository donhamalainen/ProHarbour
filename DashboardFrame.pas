unit DashboardFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.Objects;

type
  TFrame3 = class(TFrame)
    firstSection: TLayout;
    Yleisnäkymä: TLabel;
    Label1: TLabel;
    Rectangle1: TRectangle;
    Toiminnot: TLabel;
    tapahtuma: TLabel;
    Rectangle2: TRectangle;
    Rectangle3: TRectangle;
    Asiakkaat: TLabel;
    luku: TLabel;
    Rectangle4: TRectangle;
    tuotteet: TLabel;
    Label5: TLabel;
    Rectangle5: TRectangle;
    Label6: TLabel;
    Label7: TLabel;
    Layout1: TLayout;
    Label4: TLabel;
    Label8: TLabel;
    Circle1: TCircle;
    Layout2: TLayout;
    Label2: TLabel;
    Label3: TLabel;
    Circle2: TCircle;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

implementation

{$R *.fmx}

end.


