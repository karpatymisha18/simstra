////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Пассажирские и грузовые устройства».                                //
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

unit PlatformItemListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TPlatformItemListForm }

  TPlatformItemListForm = class(TForm)
    CloseButton: TButton;
    PlatformItemListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PlatformItemListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private

  public

  end;

var
  PlatformItemListForm: TPlatformItemListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TPlatformItemListForm }

procedure TPlatformItemListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TPlatformItemListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TPlatformItemListForm.FormCreate(Sender: TObject);
begin
  PlatformItemListForm := Self;
  with PlatformItemListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    CargoModel.PlatformItemList.FillObjectsList(Items, 12, nil);
  end;
end;

procedure TPlatformItemListForm.FormDestroy(Sender: TObject);
begin
  PlatformItemListForm := nil;
end;

procedure TPlatformItemListForm.PlatformItemListBoxDrawItem( Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(PlatformItemListBox, ARect, Index, 12);
end;

end.

