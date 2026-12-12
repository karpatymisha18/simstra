////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Стрелки».                                                           //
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

unit InterlockingSwitchListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types;

type

  { TInterlockingSwitchListForm }

  TInterlockingSwitchListForm = class(TForm)
    CloseButton: TButton;
    InfoGroupBox: TGroupBox;
    InfoListBox: TListBox;
    HighLightButton: TButton;
    SwitchListBox: TListBox;
    SwitchListGroupBox: TGroupBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HighLightButtonClick(Sender: TObject);
    procedure SwitchListBoxClick(Sender: TObject);
    procedure SwitchListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
  public
    procedure RefreshList;
  end;

var
  InterlockingSwitchListForm: TInterlockingSwitchListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit, MainModelUnit;

{ TInterlockingSwitchListForm }

procedure TInterlockingSwitchListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInterlockingSwitchListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInterlockingSwitchListForm.FormCreate(Sender: TObject);
begin
  InterlockingSwitchListForm := Self;
  with SwitchListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    Map.SwitchList.FillObjectsList(Items, 11, nil);
  end;
  InfoListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  RefreshList;
end;

procedure TInterlockingSwitchListForm.FormDestroy(Sender: TObject);
begin
  InterlockingSwitchListForm := nil;
end;

procedure TInterlockingSwitchListForm.HighLightButtonClick(Sender: TObject);
begin
  Pult.PultCellList.FindCells(Map.SwitchList.SelectedItem);
end;

procedure TInterlockingSwitchListForm.RefreshList;
var
  S: TSwitch;
begin
  with SwitchListBox do
  begin
    if ItemIndex > -1 then
    begin
      HighLightButton.Enabled := True;
      with Map.SwitchList do
      begin
        SelectItem(SwitchListBox.Items.Objects[ItemIndex] as TFlaggedObject);
        S := SelectedItem;
        with S do
        begin
          FillInfo(InfoListBox.Items);
          // Рисование стрелки, если это когда-нибудь будет реализовано
        end;
      end;
    end;
    Invalidate;
  end;
end;

procedure TInterlockingSwitchListForm.SwitchListBoxClick(Sender: TObject);
begin
  RefreshList;
end;

procedure TInterlockingSwitchListForm.SwitchListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(SwitchListBox, ARect, Index, 11);
end;

end.

