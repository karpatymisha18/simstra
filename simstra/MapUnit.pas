////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Карта участка».                                                     //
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

unit MapUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls, Types;

type

  { TMapForm }

  TMapForm = class(TForm)
    MapImage: TImage;
    StationYardTabControl: TTabControl;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; {%H-}Shift: TShiftState);
    procedure FormMouseWheel(Sender: TObject; {%H-}Shift: TShiftState; WheelDelta: Integer; {%H-}MousePos: TPoint; var {%H-}Handled: Boolean);
    procedure MapImageResize(Sender: TObject);
    procedure StationYardTabControlChange(Sender: TObject);
  private
    procedure PlaceToMonitor;
  public
    procedure DrawMap;
  end;

var
  MapForm: TMapForm;

implementation

{$R *.lfm}

uses
  LCLType, ConstantsUnit, MainModelUnit;

{ TMapForm }

procedure TMapForm.DrawMap;
begin
  Map.DrawSelf(MapImage.Canvas);
end;

procedure TMapForm.FormCreate(Sender: TObject);
begin
  MapForm := Self;
  PlaceToMonitor;
  Map.StationYardTabList.FillObjectsList(StationYardTabControl.Tabs, 2, nil);
end;

procedure TMapForm.FormDestroy(Sender: TObject);
begin
  if Assigned(Map) then
  begin
    Map.MonitorNum := Monitor.MonitorNum;
  end;
  MapForm := nil;
end;

procedure TMapForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  OldKey: Word;
begin
  OldKey := Key;
  Key := VK_UNKNOWN;
  case OldKey of
  VK_LEFT:
    begin
      Map.DoLeft;
    end;
  VK_RIGHT:
    begin
      Map.DoRight;
    end;
    else
    begin
      Key := OldKey;
    end;
  end;
  if Key = VK_UNKNOWN then
  begin
    DrawMap;
  end;
end;

procedure TMapForm.FormMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if WheelDelta > 0 then
  begin
    Map.DoLeft;
  end else
  begin
    Map.DoRight;
  end;
  DrawMap;
end;

procedure TMapForm.MapImageResize(Sender: TObject);
begin
  DrawMap;
end;

procedure TMapForm.PlaceToMonitor;
begin
  BoundsRect := Map.Monitor(Monitor.MonitorNum).WorkareaRect;
end;

procedure TMapForm.StationYardTabControlChange(Sender: TObject);
begin
  Map.GoToYard(StationYardTabControl.TabIndex);
  DrawMap;
end;

end.

