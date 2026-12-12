////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Классы опасности».                                                  //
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

unit DangerousGroupListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TDangerousGroupListForm }

  TDangerousGroupListForm = class(TForm)
    CloseButton: TButton;
    DangerousGroupListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure DangerousGroupListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
  public
  end;

var
  DangerousGroupListForm: TDangerousGroupListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TDangerousGroupListForm }

procedure TDangerousGroupListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TDangerousGroupListForm.DangerousGroupListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(DangerousGroupListBox, ARect, Index, 18);
end;

procedure TDangerousGroupListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TDangerousGroupListForm.FormCreate(Sender: TObject);
begin
  DangerousGroupListForm := Self;
  with DangerousGroupListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    StaticData.DangerousGroupList.FillObjectsList(Items, 18, nil);
  end;
end;

procedure TDangerousGroupListForm.FormDestroy(Sender: TObject);
begin
  DangerousGroupListForm := nil;
end;

end.

