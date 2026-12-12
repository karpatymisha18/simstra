////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Стрелки с автовозвратом».                                           //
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

unit AutoReturnTimingDeviceListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TAutoReturnTimingDeviceListForm }

  TAutoReturnTimingDeviceListForm = class(TForm)
    AutoReturnTimingDeviceListBox: TListBox;
    CloseButton: TButton;
    procedure AutoReturnTimingDeviceListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
  public
    procedure RefreshList;
  end;

var
  AutoReturnTimingDeviceListForm: TAutoReturnTimingDeviceListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TAutoReturnTimingDeviceListForm }

procedure TAutoReturnTimingDeviceListForm.AutoReturnTimingDeviceListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(AutoReturnTimingDeviceListBox, ARect, Index, 16);
end;

procedure TAutoReturnTimingDeviceListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TAutoReturnTimingDeviceListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TAutoReturnTimingDeviceListForm.FormCreate(Sender: TObject);
begin
  AutoReturnTimingDeviceListForm := Self;
  with AutoReturnTimingDeviceListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    MainModel.TimingDeviceList.FillObjectsList(Items, 16, nil);
  end;
end;

procedure TAutoReturnTimingDeviceListForm.FormDestroy(Sender: TObject);
begin
  AutoReturnTimingDeviceListForm := nil;
end;

procedure TAutoReturnTimingDeviceListForm.RefreshList;
begin
  AutoReturnTimingDeviceListBox.Invalidate;
end;

end.

