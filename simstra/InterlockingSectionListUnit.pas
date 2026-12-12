////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Секции маршрутов».                                                  //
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

unit InterlockingSectionListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TInterlockingSectionListForm }

  TInterlockingSectionListForm = class(TForm)
    HighLightButton: TButton;
    CloseButton: TButton;
    InfoGroupBox: TGroupBox;
    InfoListBox: TListBox;
    SectionListGroupBox: TGroupBox;
    SectionListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HighLightButtonClick(Sender: TObject);
    procedure SectionListBoxClick(Sender: TObject);
    procedure SectionListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
  public
    procedure RefreshList;
  end;

var
  InterlockingSectionListForm: TInterlockingSectionListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TInterlockingSectionListForm }

procedure TInterlockingSectionListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInterlockingSectionListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInterlockingSectionListForm.FormCreate(Sender: TObject);
begin
  InterlockingSectionListForm := Self;
  with SectionListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    MainModel.SectionList.FillObjectsList(Items, 6, nil);
  end;
  InfoListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  RefreshList;
end;

procedure TInterlockingSectionListForm.FormDestroy(Sender: TObject);
begin
  InterlockingSectionListForm := nil;
end;

procedure TInterlockingSectionListForm.HighLightButtonClick(Sender: TObject);
begin
  Pult.PultCellList.FindCells(MainModel.SectionList.SelectedItem);
end;

procedure TInterlockingSectionListForm.RefreshList;
var
  S: TSection;
begin
  with SectionListBox do
  begin
    if ItemIndex > -1 then
    begin
      HighLightButton.Enabled := True;
      with MainModel.SectionList do
      begin
        SelectItem(SectionListBox.Items.Objects[ItemIndex] as TFlaggedObject);
        S := SelectedItem;
        with S do
        begin
          FillInfo(InfoListBox.Items);
          // Рисование секции, если это когда-нибудь будет реализовано
        end;
      end;
    end;
    Invalidate;
  end;
end;

procedure TInterlockingSectionListForm.SectionListBoxClick(Sender: TObject);
begin
  RefreshList;
end;

procedure TInterlockingSectionListForm.SectionListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(SectionListBox, ARect, Index, 6);
end;

end.

