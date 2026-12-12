////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Проверка вводной».                                                  //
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

unit GameCheckUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, BasicObjectsUnit;

type

  { TGaneCheckForm }

  TGaneCheckForm = class(TForm)
    SelectAllButton: TButton;
    ItemListCheckGroup: TCheckGroup;
    CloseButton: TButton;
    GameCheckButton: TButton;
    LogGroupBox: TGroupBox;
    ReportListBox: TListBox;
    DeselectAllButton1: TButton;
    procedure CloseButtonClick(Sender: TObject);
    procedure DeselectAllButton1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure GameCheckButtonClick(Sender: TObject);
    procedure SelectAllButtonClick(Sender: TObject);
  private
    const ItemListCount = 25;
    function FlaggedObjectList(I: Integer): TFlaggedObjectList;
    procedure ObjectListCheck(L: TFlaggedObjectList; const S1, S2: String);
    procedure Progress0;
    procedure SelectAll(B: Boolean);
  public

  end;

var
  GaneCheckForm: TGaneCheckForm;

implementation

{$R *.lfm}

uses
  StrUtils, MainUnit, GameUnit, MainModelUnit;

{ TGaneCheckForm }

procedure TGaneCheckForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TGaneCheckForm.DeselectAllButton1Click(Sender: TObject);
begin
  SelectAll(False);
end;

function TGaneCheckForm.FlaggedObjectList(I: Integer): TFlaggedObjectList;
begin
  case I of
  0:
    begin
      Result := MainModel.PowerPanelList;
    end;
  1:
    begin
      Result := MainModel.WorkPlaceList;
    end;
  2:
    begin
      Result := MainModel.WorkerList;
    end;
  3:
    begin
      Result := TrackLayout.TrackNodeList;
    end;
  4:
    begin
      Result := TrackLayout.SubSectionList;
    end;
  5:
    begin
      Result := TrackLayout.TrackList;
    end;
  6:
    begin
      Result := Map.SwitchList;
    end;
  7:
    begin
      Result := MainModel.SwitchGearList;
    end;
  8:
    begin
      Result := MainModel.RelayList;
    end;
  9:
    begin
      Result := TrackLayout.DerailerList;
    end;
  10:
    begin
      Result := TrackLayout.TrackCircuitList;
    end;
  11:
    begin
      Result := MainModel.SectionList;
    end;
  12:
    begin
      Result := MainModel.RouteBlockList;
    end;
  13:
    begin
      Result := MainModel.CodeReceiverList;
    end;
  14:
    begin
      Result := MainModel.SignalDeviceList;
    end;
  15:
    begin
      Result := Map.SignalList;
    end;
  16:
    begin
      Result := MainModel.IndicationGroupList;
    end;
  17:
    begin
      Result := Pult.PultCellList;
    end;
  18:
    begin
      Result := MainModel.SealList;
    end;
  19:
    begin
      Result := Pult.SpriteList;
    end;
  20:
    begin
      Result := MainModel.TimingDeviceList;
    end;
  21:
    begin
      Result := MainModel.ECList;
    end;
  22:
    begin
      Result := MainModel.CrossingList;
    end;
  23:
    begin
      Result := MainModel.TimeTableLineList;
    end;
  24:
    begin
      Result := CargoModel.PlatformList;
    end;
  25:
    begin
      Result := CargoModel.PlatformItemList;
    end else
    begin
      Result := nil;
    end;
  end;
end;

procedure TGaneCheckForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  GaneCheckForm := nil;
  CloseAction := caFree;
  MainForm.GameFree;
end;

procedure TGaneCheckForm.FormCreate(Sender: TObject);
begin
  GaneCheckForm := Self;
  with ReportListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    Items.Add(Format('Загружена вводная %s для сборки %s', [Game.Territory.Caption, Game.ProgramBuild]));
  end;
end;

procedure TGaneCheckForm.GameCheckButtonClick(Sender: TObject);
const
  A1: array [0..ItemListCount] of String = (
    'панелей питания',
    'рабочих мест',
    'смежных работников',
    'узлов путевой модели',
    'субсекций',
    'путей в путевой модели',
    'стрелок',
    'стрелочных приводов',
    'пусковых реле',
    'остряков и крестовин с НПК',
    'рельсовых цепей',
    'секций маршрутов',
    'наборных блоков',
    'кодовых приёмников',
    'светофоров на поле',
    'светофоров на карте',
    'групп индикации',
    'ячеек пульта',
    'пломбируемых кнопок',
    'графики пульта',
    'устройств выдержки времени',
    'постов ЭЦ',
    'переездов',
    'путей станций и перегонов',
    'тарифных пунктов',
    'фронтов');
  A2: array [0..ItemListCount] of String = (
    'Панель питания',
    'Рабочее место',
    'Работник',
    'Узел',
    'Субсекция',
    'Путь',
    'Стрелка',
    'Привод',
    'Пусковое реле',
    'Остряки',
    'Рельсовая цепь',
    'Секция',
    'Блок',
    'Кодовый приёмник',
    'Светофор на поле',
    'Светофор на карте',
    'Группа индикации',
    'Ячейка',
    'Пломбируемая кнопка',
    'Спрайт',
    'Выдержка времени',
    'Пост ЭЦ',
    'Переезд',
    'Путь',
    'Тарифный пункт',
    'Фронт');
var
  I: Integer;
begin
  for I := 0 to ItemListCount do
  begin
     if ItemListCheckGroup.Checked[I] then
     begin
       ObjectListCheck(FlaggedObjectList(I), A1[I], A2[I]);
     end;
  end;
end;

procedure TGaneCheckForm.ObjectListCheck(L: TFlaggedObjectList; const S1, S2: String);
var
  C: Integer;
begin
  with ReportListBox do
  begin
    with Items do
    begin
      BeginUpdate;
      Add(Format('Проверка %s:',[S1]));
    end;
    C := L.CheckAll(Items, S2);
    with Items do
    begin
      if not L.IsEmpty then
      begin
        if C = 0 then
        begin
          Add(Format('Всего записей: %d - Ок!', [L.Count]));
        end else
        begin
          Add(Format('Всего сбойных записей: %d', [C]));
        end;
      end;
      EndUpdate;
    end;
    Progress0;
  end;
end;

procedure TGaneCheckForm.Progress0;
begin
  with ReportListBox do
  begin
    ItemIndex := Count - 1;
  end;
end;

procedure TGaneCheckForm.SelectAll(B: Boolean);
var
  I: Integer;
begin
  for I := 0 to ItemListCount do
  begin
    ItemListCheckGroup.Checked[I] := B;
  end;
end;

procedure TGaneCheckForm.SelectAllButtonClick(Sender: TObject);
begin
  SelectAll(True);
end;

end.

