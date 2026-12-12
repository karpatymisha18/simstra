////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Жезлы и ключи-жезлы».                                               //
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

unit InventoryTokenListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types, MainModelUnit;

type

  { TInventoryTokenListForm }

  TInventoryTokenListForm = class(TForm)
    CloseButton: TButton;
    ReturnToInventoryButton: TButton;
    TokenItemListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ReturnToInventoryButtonClick(Sender: TObject);
    procedure TokenItemListBoxClick(Sender: TObject);
    procedure TokenItemListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
    procedure FillObjectsList;
    function SelectedTokenItem: TTokenItem;
    function TokenItemSelected: Boolean;
    procedure UpdateButtons;
  public
    procedure RefreshList;
  end;

var
  InventoryTokenListForm: TInventoryTokenListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit;

{ TInventoryTokenListForm }

procedure TInventoryTokenListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInventoryTokenListForm.FillObjectsList;
begin
  with TokenItemListBox do
  begin
    MainModel.TokenItemList.FillObjectsList(Items, 14, nil);
    ItemIndex := -1;
  end;
end;

procedure TInventoryTokenListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInventoryTokenListForm.FormCreate(Sender: TObject);
begin
  InventoryTokenListForm := Self;
  TokenItemListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  FillObjectsList;
end;

procedure TInventoryTokenListForm.FormDestroy(Sender: TObject);
begin
  InventoryTokenListForm := nil;
end;

procedure TInventoryTokenListForm.RefreshList;
begin
  FillObjectsList;
  UpdateButtons;
end;

procedure TInventoryTokenListForm.ReturnToInventoryButtonClick(Sender: TObject);
begin
  if TokenItemSelected then
  begin
    SelectedTokenItem.ReturnToInventoryStart;
  end;
end;

function TInventoryTokenListForm.SelectedTokenItem: TTokenItem;
begin
  with TokenItemListBox do
  begin
    Result := Items.Objects[ItemIndex] as TTokenItem;
  end;
end;

procedure TInventoryTokenListForm.TokenItemListBoxClick(Sender: TObject);
begin
  UpdateButtons;
end;

procedure TInventoryTokenListForm.TokenItemListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(TokenItemListBox, ARect, Index, 14);
end;

function TInventoryTokenListForm.TokenItemSelected: Boolean;
begin
  with TokenItemListBox do
  begin
    Result := (ItemIndex > -1) and Assigned(Items.Objects[ItemIndex]);
  end;
end;

procedure TInventoryTokenListForm.UpdateButtons;
begin
  ReturnToInventoryButton.Enabled := TokenItemSelected;
end;

end.

