////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Ведомость пломб».                                                   //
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

unit InterlockingSealsUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types, CellBoard, MainModelUnit;

type

  { TInterlockingSealsForm }

  TInterlockingSealsForm = class(TForm)
    BreakSealButton: TButton;
    CloseButton: TButton;
    InfoGroupBox: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    SealListBox: TListBox;
    procedure BreakSealButtonClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure SealListBoxClick(Sender: TObject);
    procedure SealListBoxDblClick(Sender: TObject);
    procedure SealListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
    procedure CreateVisInformBoards;
    function SealSelected: Boolean;
    function SelectedSeal: TSeal;
  protected
    TotalSealsColoredVisInformBoard: TColoredVisInformBoard;
    FactSealsColoredVisInformBoard: TColoredVisInformBoard;
  public
    procedure RefreshList;
    procedure RefreshPanel;
  end;

var
  InterlockingSealsForm: TInterlockingSealsForm;

implementation

{$R *.lfm}

uses
  Math, BasicObjectsUnit, ConstantsUnit, GameUnit;

{ TInterlockingSealsForm }

procedure TInterlockingSealsForm.BreakSealButtonClick(Sender: TObject);
begin
  SelectedSeal.BreakSeal;
end;

procedure TInterlockingSealsForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInterlockingSealsForm.CreateVisInformBoards;
begin
  TotalSealsColoredVisInformBoard := TColoredVisInformBoard.Create(Self, 3, 1);
  with TotalSealsColoredVisInformBoard do
  begin
    SetBounds(360, 8, 60, 28);
    WriteText(0, 0, Format('%.3d', [MainModel.SealList.Count]));
    Parent := InfoGroupBox;
  end;
  FactSealsColoredVisInformBoard := TColoredVisInformBoard.Create(Self, 3, 1);
  with FactSealsColoredVisInformBoard do
  begin
    SetBounds(360, 48, 60, 28);
    Parent := InfoGroupBox;
  end;
end;

procedure TInterlockingSealsForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInterlockingSealsForm.FormCreate(Sender: TObject);
begin
  InterlockingSealsForm := Self;
  SealListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  CreateVisInformBoards;
  RefreshList;
end;

procedure TInterlockingSealsForm.FormDestroy(Sender: TObject);
begin
  InterlockingSealsForm := nil;
end;

procedure TInterlockingSealsForm.RefreshList;
begin
  MainModel.SealList.FillObjectsList(SealListBox.Items, 8, nil);
  RefreshPanel;
end;

procedure TInterlockingSealsForm.RefreshPanel;
var
  B: Boolean;
begin
  B := SealSelected and not Game.GetStateOr(gaPaused);
  BreakSealButton.Enabled := B;
  if B then
  begin
    BreakSealButton.Enabled := SelectedSeal.GetStateOr(slSealed);
  end;
  with FactSealsColoredVisInformBoard do
  begin
    FontColor := IfThen(MainModel.SealList.AllInState(slSealed), clVisInformGreen, clVisInformOrange);
    WriteText(0, 0, Format('%.3d', [MainModel.SealList.StatesOnCount(slSealed)]));
  end;
end;

procedure TInterlockingSealsForm.SealListBoxClick(Sender: TObject);
begin
  RefreshPanel;
end;

procedure TInterlockingSealsForm.SealListBoxDblClick(Sender: TObject);
begin
  if not Game.GetStateOr(gaPaused) then
  begin
    SelectedSeal.BreakSeal;
  end;
end;

procedure TInterlockingSealsForm.SealListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(SealListBox, ARect, Index, 8);
end;

function TInterlockingSealsForm.SealSelected: Boolean;
begin
  with SealListBox do
  begin
    Result := (ItemIndex > -1) and Assigned(Items.Objects[ItemIndex]);
  end;
end;

function TInterlockingSealsForm.SelectedSeal: TSeal;
begin
  with SealListBox do
  begin
    Result := Items.Objects[ItemIndex] as TSeal;
  end;
end;

end.

