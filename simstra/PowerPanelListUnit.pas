////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Панели питания».                                                    //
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

unit PowerPanelListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Types, MainModelUnit;

type

  { TPowerPanelListForm }

  TPowerPanelListForm = class(TForm)
    DischargeBatteryButton: TButton;
    CloseButton: TButton;
    ControlGroupBox: TGroupBox;
    Feeder1CheckBox: TCheckBox;
    Feeder2CheckBox: TCheckBox;
    Feeder3CheckBox: TCheckBox;
    RefreshButton: TButton;
    PowerPanelListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure DischargeBatteryButtonClick(Sender: TObject);
    procedure FeederCheckBoxClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PowerPanelListBoxClick(Sender: TObject);
    procedure PowerPanelListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure RefreshButtonClick(Sender: TObject);
  private
    procedure FillObjectsList;
    function PowerPanelSelected: Boolean;
    function SelectedFeeder(C: TCheckBox): TFeeder;
    function SelectedPowerPanel: TPowerPanel;
    procedure SetCheckBoxState(C: TCheckBox);
  public
    procedure RefreshList;
    procedure RefreshPanel;
  end;

var
  PowerPanelListForm: TPowerPanelListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, ConstantsUnit, GameUnit;

{ TPowerPanelListForm }

procedure TPowerPanelListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TPowerPanelListForm.DischargeBatteryButtonClick(Sender: TObject);
begin
  SelectedPowerPanel.DischargeBattery;
end;

procedure TPowerPanelListForm.FeederCheckBoxClick(Sender: TObject);
var
  C: TCheckBox;
  F: TFeeder;
begin
  if not Game.GetStateOr(gaPaused) then
  begin
    C := Sender as TCheckBox;
    F := SelectedFeeder(C);
    if C.Checked then
    begin
      F.SetState(fdTurnOn);
    end else
    begin
      F.SetState(fdTurnOff);
    end;
  end;
end;

procedure TPowerPanelListForm.FillObjectsList;
begin
  MainModel.PowerPanelList.FillObjectsList(PowerPanelListBox.Items, 3, nil);
end;

procedure TPowerPanelListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TPowerPanelListForm.FormCreate(Sender: TObject);
begin
  PowerPanelListForm := Self;
  PowerPanelListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  FillObjectsList;
  PowerPanelListBox.ItemIndex := PowerPanelListBox.Items.IndexOfObject(MainStructure.PowerPanel);
  RefreshPanel;
end;

procedure TPowerPanelListForm.FormDestroy(Sender: TObject);
begin
  PowerPanelListForm := nil;
end;

procedure TPowerPanelListForm.PowerPanelListBoxClick(Sender: TObject);
begin
  RefreshPanel;
end;

procedure TPowerPanelListForm.PowerPanelListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(PowerPanelListBox, ARect, Index, 3);
end;

function TPowerPanelListForm.PowerPanelSelected: Boolean;
begin
  with PowerPanelListBox do
  begin
    Result := (ItemIndex > -1) and Assigned(Items.Objects[ItemIndex]);
  end;
end;

procedure TPowerPanelListForm.RefreshList;
var
  I: Integer;
begin
  with PowerPanelListBox do
  begin
    I := ItemIndex;
    FillObjectsList;
    ItemIndex := I;
  end;
  RefreshPanel;
end;

procedure TPowerPanelListForm.RefreshButtonClick(Sender: TObject);
begin
  RefreshList;
end;

procedure TPowerPanelListForm.RefreshPanel;
var
  B: Boolean;
begin
  B := PowerPanelSelected;
  if B then
  begin
    SetCheckBoxState(Feeder1CheckBox);
    SetCheckBoxState(Feeder2CheckBox);
    SetCheckBoxState(Feeder3CheckBox);
    DischargeBatteryButton.Enabled := (SelectedPowerPanel.HasBattery and (SelectedPowerPanel.PowerState < psAC));
  end;
  ControlGroupBox.Visible := B;
  ControlGroupBox.Enabled := not Game.GetStateOr(gaPaused);
end;

function TPowerPanelListForm.SelectedFeeder(C: TCheckBox): TFeeder;
begin
  Result := SelectedPowerPanel.FeederList[C.TabOrder];
end;

function TPowerPanelListForm.SelectedPowerPanel: TPowerPanel;
begin
  with PowerPanelListBox do
  begin
    Result := Items.Objects[ItemIndex] as TPowerPanel;
  end;
end;

procedure TPowerPanelListForm.SetCheckBoxState(C: TCheckBox);
var
  B: Boolean;
begin
  B := (C.TabOrder < SelectedPowerPanel.FeederList.Count);
  C.Enabled := B;
  if B then
  begin
    C.Checked := SelectedFeeder(C).GetStateOr(fdEnergized);
  end;
end;

end.

