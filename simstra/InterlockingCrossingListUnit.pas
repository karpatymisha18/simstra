////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Переезды».                                                          //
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

unit InterlockingCrossingListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TInterlockingCrossingListForm }

  TInterlockingCrossingListForm = class(TForm)
    CloseButton: TButton;
    HighLightButton: TButton;
    InfoGroupBox: TGroupBox;
    InfoListBox: TListBox;
    CrossingListBox: TListBox;
    CrossingListGroupBox: TGroupBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure CrossingListBoxClick(Sender: TObject);
    procedure CrossingListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HighLightButtonClick(Sender: TObject);
  private
  public
    procedure RefreshList;
  end;

var
  InterlockingCrossingListForm: TInterlockingCrossingListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TInterlockingCrossingListForm }

procedure TInterlockingCrossingListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInterlockingCrossingListForm.CrossingListBoxClick(Sender: TObject);
begin
  RefreshList;
end;

procedure TInterlockingCrossingListForm.CrossingListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(CrossingListBox, ARect, Index, 13);
end;

procedure TInterlockingCrossingListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInterlockingCrossingListForm.FormCreate(Sender: TObject);
begin
  InterlockingCrossingListForm := Self;
  with CrossingListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    MainModel.CrossingList.FillObjectsList(Items, 13, nil);
  end;
  InfoListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  RefreshList;
end;

procedure TInterlockingCrossingListForm.FormDestroy(Sender: TObject);
begin
  InterlockingCrossingListForm := nil;
end;

procedure TInterlockingCrossingListForm.HighLightButtonClick(Sender: TObject);
begin
  Pult.PultCellList.FindCells(MainModel.CrossingList.SelectedItem);
end;

procedure TInterlockingCrossingListForm.RefreshList;
var
  C: TCrossing;
begin
  with CrossingListBox do
  begin
    if ItemIndex > -1 then
    begin
      HighLightButton.Enabled := True;
      with MainModel.CrossingList do
      begin
        SelectItem(CrossingListBox.Items.Objects[ItemIndex] as TFlaggedObject);
        C := SelectedItem;
        with C do
        begin
          FillInfo(InfoListBox.Items);
          // Рисование переезда
        end;
      end;
    end;
    Invalidate;
  end;
end;

end.

