////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Вычислитель времени».                                               //
//                                                                            //
//  copyright © 2011-2024 Timas S. Adamaitis <trainmania@yandex.ru>           //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Данная программа является свободным программным обеспечением. Вы вправе   //
//  распространять её и/или модифицировать в соответствии с условиями версии  //
//  3 либо более поздней версии Стандартной Общественной Лицензии GNU,        //
//  опубликованной Free Software Foundation.                                  //
//                                                                            //
//  Я создаю и распространяю эту программу в надежде на то, что она будет     //
//  вам полезной, однако НЕ ПРЕДОСТАВЛЯЮ НА НЕЁ НИКАКИХ ГАРАНТИЙ, в том       //
//  числе ГАРАНТИИ ТОВАРНОГО СОСТОЯНИЯ ПРИ ПРОДАЖЕ и ПРИГОДНОСТИ ДЛЯ          //
//  ИСПОЛЬЗОВАНИЯ В КОНКРЕТНЫХ ЦЕЛЯХ. Для получения более подробной           //
//  информации ознакомьтесь со Стандартной Общественной Лицензией GNU.        //
//                                                                            //
//  Копия Стандартной Общественной Лицензии GNU доступна в Интернете по       //
//  адресу: <http://www.gnu.org/copyleft/gpl.html>. Вы также можете получить  //
//  экземпляр в Free Software Foundation, Inc., 51 Franklin Street - Fifth    //
//  Floor, Boston, MA 02110-1335, USA.                                        //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

unit TimeCalculatorUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, CellBoard;

type

  { TTimeCalculatorForm }

  TTimeCalculatorForm = class(TForm)
    ActionRadioGroup: TRadioGroup;
    CloseButton: TButton;
    ResultGroupBox: TGroupBox;
    RealTimeButton: TButton;
    GameTimeButton: TButton;
    TimeGroupBox: TGroupBox;
    procedure ActionRadioGroupClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure GameTimeButtonClick(Sender: TObject);
    procedure RealTimeButtonClick(Sender: TObject);
  private
  protected
    Time1VisInformBoardTime: TVisInformBoardTime;
    Time2VisInformBoardTime: TVisInformBoardTime;
    ResultTimeVisInformBoardTime: TVisInformBoardTime;
  public

  end;

var
  TimeCalculatorForm: TTimeCalculatorForm;

implementation

{$R *.lfm}

uses
  DateUtils, GameUnit;

{ TTimeCalculatorForm }

procedure TTimeCalculatorForm.ActionRadioGroupClick(Sender: TObject);
begin
  if ActionRadioGroup.ItemIndex = 0 then
  begin
    ResultTimeVisInformBoardTime.Time := TimeOf(Time1VisInformBoardTime.Time + Time2VisInformBoardTime.Time);
  end else
  begin
    ResultTimeVisInformBoardTime.Time := TimeOf(1 + Time1VisInformBoardTime.Time - Time2VisInformBoardTime.Time);
  end;
end;

procedure TTimeCalculatorForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TTimeCalculatorForm.FormCreate(Sender: TObject);
begin
  TimeCalculatorForm := Self;
  Time1VisInformBoardTime := TVisInformBoardTime.Create(Self, 4, 1);
  with Time1VisInformBoardTime do
  begin
    Parent := TimeGroupBox;
    SetBounds(8, 8, 80, 28);
    OnDataChanged := @ActionRadioGroupClick;
  end;
  Time2VisInformBoardTime := TVisInformBoardTime.Create(Self, 4, 1);
  with Time2VisInformBoardTime do
  begin
    Parent := TimeGroupBox;
    SetBounds(8, 48, 80, 28);
    OnDataChanged := @ActionRadioGroupClick;
  end;
  ResultTimeVisInformBoardTime := TVisInformBoardTime.Create(Self, 4, 1);
  with ResultTimeVisInformBoardTime do
  begin
    Parent := ResultGroupBox;
    SetBounds(8, 8, 80, 28);
    TabStop := False;
  end;
  GameTimeButton.Enabled := Assigned(Environment);
end;

procedure TTimeCalculatorForm.FormDestroy(Sender: TObject);
begin
  TimeCalculatorForm := nil;
end;

procedure TTimeCalculatorForm.GameTimeButtonClick(Sender: TObject);
begin
  Time1VisInformBoardTime.Time := TimeOf(Environment.CurrentDateTime);
end;

procedure TTimeCalculatorForm.RealTimeButtonClick(Sender: TObject);
begin
  Time1VisInformBoardTime.Time := TimeOf(Now);
end;

end.

