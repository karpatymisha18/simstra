////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Прилегающие перегоны».                                              //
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

unit NeighbouringTrackUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types, MainModelUnit;

type

  { TNeighbouringTrackForm }

  TNeighbouringTrackForm = class(TForm)
    HighLightButton: TButton;
    CloseButton: TButton;
    NeighbouringYardListBox: TListBox;
    NeighbouringTrackListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HighLightButtonClick(Sender: TObject);
    procedure NeighbouringTrackListBoxClick(Sender: TObject);
    procedure NeighbouringTrackListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure NeighbouringYardListBoxClick(Sender: TObject);
    procedure NeighbouringYardListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
    function SelectedTrackLine: TTrackLine;
    function SelectedTrackYard: TTrackYard;
    function TrackLineSelected: Boolean;
    function TrackYardSelected: Boolean;
  public
  end;

var
  NeighbouringTrackForm: TNeighbouringTrackForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, GameUnit;

{ TNeighbouringTrackForm }

procedure TNeighbouringTrackForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TNeighbouringTrackForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TNeighbouringTrackForm.FormCreate(Sender: TObject);
begin
  NeighbouringTrackForm := Self;
  with NeighbouringYardListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    MainModel.YardList.FillObjectsList(Items, 4, nil);
  end;
  NeighbouringTrackListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
end;

procedure TNeighbouringTrackForm.FormDestroy(Sender: TObject);
begin
  NeighbouringTrackForm := nil;
end;

procedure TNeighbouringTrackForm.HighLightButtonClick(Sender: TObject);
begin
  Pult.PultCellList.FindCells(SelectedTrackLine);
end;

procedure TNeighbouringTrackForm.NeighbouringTrackListBoxClick(Sender: TObject);
begin
  HighLightButton.Enabled := TrackLineSelected;
end;

procedure TNeighbouringTrackForm.NeighbouringTrackListBoxDrawItem( Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(NeighbouringTrackListBox, ARect, Index, 5);
end;

procedure TNeighbouringTrackForm.NeighbouringYardListBoxClick(Sender: TObject);
begin
  with NeighbouringTrackListBox do
  begin
    Clear;
    if TrackYardSelected then
    begin
      SelectedTrackYard.TimeTableLineList.FillObjectsList(Items, 5, nil);
      ItemIndex := 0;
    end;
  end;
  HighLightButton.Enabled := False;
end;

procedure TNeighbouringTrackForm.NeighbouringYardListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(NeighbouringYardListBox, ARect, Index, 4);
end;

function TNeighbouringTrackForm.SelectedTrackLine: TTrackLine;
begin
  with NeighbouringTrackListBox do
  begin
    Result := Items.Objects[ItemIndex] as TTrackLine;
  end;
end;

function TNeighbouringTrackForm.SelectedTrackYard: TTrackYard;
begin
  with NeighbouringYardListBox do
  begin
    Result := Items.Objects[ItemIndex] as TTrackYard;
  end;
end;

function TNeighbouringTrackForm.TrackLineSelected: Boolean;
begin
  with NeighbouringTrackListBox do
  begin
    Result := Assigned(Items.Objects[ItemIndex]);
  end;
end;

function TNeighbouringTrackForm.TrackYardSelected: Boolean;
begin
  with NeighbouringYardListBox do
  begin
    Result := Assigned(Items.Objects[ItemIndex]);
  end;
end;

end.

