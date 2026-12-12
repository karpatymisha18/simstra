////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Расчёт контрольного знака».                                         //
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

unit VehicleNumbersUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, CellBoard;

type

  { TVehicleNumbersForm }

  TVehicleNumbersForm = class(TForm)
    AutoCorrectCheckBox: TCheckBox;
    CloseButton: TButton;
    Number12Label: TLabel;
    Number6Label: TLabel;
    Number8Label: TLabel;
    procedure AutoCorrectCheckBoxChange(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  protected
    VisInformBoardVehicleNumber8: TVisInformBoardVehicleNumber8;
    VisInformBoardVehicleNumber12: TVisInformBoardVehicleNumber12;
    VisInformBoardCargoCode: TVisInformBoardCargoCode;
  public
  end;

var
  VehicleNumbersForm: TVehicleNumbersForm;

implementation

{$R *.lfm}

{ TVehicleNumbersForm }

procedure TVehicleNumbersForm.AutoCorrectCheckBoxChange(Sender: TObject);
begin
  VisInformBoardVehicleNumber8.AutoCorrect := AutoCorrectCheckBox.Checked;
  VisInformBoardVehicleNumber12.AutoCorrect := AutoCorrectCheckBox.Checked;
  VisInformBoardCargoCode.AutoCorrect := AutoCorrectCheckBox.Checked;
end;

procedure TVehicleNumbersForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TVehicleNumbersForm.FormCreate(Sender: TObject);
begin
  VehicleNumbersForm := Self;
  VisInformBoardVehicleNumber8 := TVisInformBoardVehicleNumber8.Create(Self, 8, 1);
  with VisInformBoardVehicleNumber8 do
  begin
    Parent := Self;
    SetBounds(256, 16, 160, 28);
  end;
  VisInformBoardVehicleNumber12 := TVisInformBoardVehicleNumber12.Create(Self, 12, 1);
  with VisInformBoardVehicleNumber12 do
  begin
    Parent := Self;
    SetBounds(176, 56, 240, 28);
  end;
  VisInformBoardCargoCode := TVisInformBoardCargoCode.Create(Self, 6, 1);
  with VisInformBoardCargoCode do
  begin
    Parent := Self;
    SetBounds(296, 96, 120, 28);
  end;
end;

procedure TVehicleNumbersForm.FormDestroy(Sender: TObject);
begin
  VehicleNumbersForm := nil;
end;

end.

