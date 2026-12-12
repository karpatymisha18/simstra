////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Аппарат управления».                                                //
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

unit ControlBoardUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, Menus, ExtCtrls, StdCtrls, Buttons, CellBoard;

type

  { TControlBoardForm }

  TControlBoardForm = class(TForm)
    MainMenu: TMainMenu;
    FileMenuItem: TMenuItem;
    InfoMenuItem: TMenuItem;
    ColoredNoteBookMenuItem: TMenuItem;
    HelpMenuItem: TMenuItem;
    AboutMenuItem: TMenuItem;
    HooliganismMenuItem: TMenuItem;
    InterlockingMenuItem: TMenuItem;
    CHMHelpMenuItem: TMenuItem;
    CrossingsMenuItem: TMenuItem;
    InventoryMenuItem: TMenuItem;
    LowVoltage2OffMenuItem: TMenuItem;
    LowVoltage2OnMenuItem: TMenuItem;
    AutoReturnTimingDeviceMenuItem: TMenuItem;
    DevelopmentMenuItem: TMenuItem;
    LockingConditionMenuItem: TMenuItem;
    CargoHandlingMenuItem: TMenuItem;
    DangerousGroupMenuItem: TMenuItem;
    CargoGroup2MenuItem: TMenuItem;
    CargoGroup3MenuItem: TMenuItem;
    OpenDialog: TOpenDialog;
    ParseDraftMenuItem: TMenuItem;
    PultBankExportMenuItem: TMenuItem;
    OversizeIRJsMenuItem: TMenuItem;
    PlatformItemsMenuItem: TMenuItem;
    PowerPanelsMenuItem: TMenuItem;
    PowerMenuItem: TMenuItem;
    ShowCaseMenuItem: TMenuItem;
    SwitchesMenuItem: TMenuItem;
    StationTracksMenuItem: TMenuItem;
    SealsMenuItem: TMenuItem;
    SignalDevicesMenuItem: TMenuItem;
    SectionsMenuItem: TMenuItem;
    TokensMenuItem: TMenuItem;
    NeighbouringTracksMenuItem: TMenuItem;
    StationActMenuItem: TMenuItem;
    ScreenshotMenuItem: TMenuItem;
    PauseSpeedButton: TSpeedButton;
    FactWorkDiagramSpeedButton: TSpeedButton;
    NormTimeTableSpeedButton: TSpeedButton;
    MapSpeedButton: TSpeedButton;
    StartSpeedButton: TSpeedButton;
    TimeCalculatorMenuItem: TMenuItem;
    VehicleNumbersMenuItem: TMenuItem;
    ToolsMenuItem: TMenuItem;
    SaveMenuItem: TMenuItem;
    ExitMenuItem: TMenuItem;
    PultBoardScrollBar: TScrollBar;
    ToolPanel: TPanel;
    ControlBoardStatusBar: TStatusBar;
    procedure AboutMenuItemClick(Sender: TObject);
    procedure AutoReturnTimingDeviceMenuItemClick(Sender: TObject);
    procedure CargoGroup2MenuItemClick(Sender: TObject);
    procedure CargoGroup3MenuItemClick(Sender: TObject);
    procedure CHMHelpMenuItemClick(Sender: TObject);
    procedure ColoredNoteBookMenuItemClick(Sender: TObject);
    procedure CrossingsMenuItemClick(Sender: TObject);
    procedure DangerousGroupMenuItemClick(Sender: TObject);
    procedure ExitMenuItemClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormResize(Sender: TObject);
    procedure LockingConditionMenuItemClick(Sender: TObject);
    procedure LowVoltage2OffMenuItemClick(Sender: TObject);
    procedure LowVoltage2OnMenuItemClick(Sender: TObject);
    procedure MapSpeedButtonClick(Sender: TObject);
    procedure NeighbouringTracksMenuItemClick(Sender: TObject);
    procedure OversizeIRJsMenuItemClick(Sender: TObject);
    procedure ParseDraftMenuItemClick(Sender: TObject);
    procedure PauseSpeedButtonClick(Sender: TObject);
    procedure PlatformItemsMenuItemClick(Sender: TObject);
    procedure PowerPanelsMenuItemClick(Sender: TObject);
    procedure PultBankExportMenuItemClick(Sender: TObject);
    procedure SaveMenuItemClick(Sender: TObject);
    procedure ScreenshotMenuItemClick(Sender: TObject);
    procedure SealsMenuItemClick(Sender: TObject);
    procedure SectionsMenuItemClick(Sender: TObject);
    procedure ShowCaseMenuItemClick(Sender: TObject);
    procedure SignalDevicesMenuItemClick(Sender: TObject);
    procedure StartSpeedButtonClick(Sender: TObject);
    procedure StationTracksMenuItemClick(Sender: TObject);
    procedure SwitchesMenuItemClick(Sender: TObject);
    procedure TimeCalculatorMenuItemClick(Sender: TObject);
    procedure TokensMenuItemClick(Sender: TObject);
    procedure VehicleNumbersMenuItemClick(Sender: TObject);
  private
    function CreateAndShowForm(const Form: TForm; FormClass: TFormClass): Boolean;
    procedure CreateVisInformBoards;
    class procedure LowVoltage2(B: Boolean);
    function ParsePultDraft(List: TStrings): Integer;
    procedure PultDateTimeVisInformBoardClick(Sender: TObject);
    class function TerritoryCaption: String;
  protected
    PultDateTimeVisInformBoard: TPultDateTimeVisInformBoard;
    PultBoard: TPultBoard;
  public
  end;

var
  ControlBoardForm: TControlBoardForm;

implementation

{$R *.lfm}

uses
  LCLType, MainUnit, ConstantsUnit, BasicObjectsUnit, GameUnit, MainModelUnit,
  AboutUnit,
  AutoReturnTimingDeviceListUnit,
  CargoGroup2ListUnit,
  CargoGroup3ListUnit,
  ColoredNoteBookUnit,
  DangerousGroupListUnit,
  InterlockingCrossingListUnit,
  InterlockingSealsUnit,
  InterlockingSectionListUnit,
  InterlockingSignalDeviceListUnit,
  InterlockingSwitchListUnit,
  InventoryTokenListUnit,
  LockingConditionListUnit,
  MapUnit,
  NeighbouringTrackUnit,
  OversizedIRJListUnit,
  PlatformItemListUnit,
  PowerPanelListUnit,
  StationTrackListUnit,
  TimeCalculatorUnit,
  VehicleNumbersUnit;

{ TControlBoardForm }

procedure TControlBoardForm.AboutMenuItemClick(Sender: TObject);
begin
  MainForm.CreateAndShowForm(AboutForm, TAboutForm);
end;

procedure TControlBoardForm.AutoReturnTimingDeviceMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(AutoReturnTimingDeviceListForm, TAutoReturnTimingDeviceListForm);
  Pult.DetaliseListCaption(AutoReturnTimingDeviceListForm);
end;

procedure TControlBoardForm.CargoGroup2MenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(CargoGroup2ListForm, TCargoGroup2ListForm);
end;

procedure TControlBoardForm.CargoGroup3MenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(CargoGroup3ListForm, TCargoGroup3ListForm);
end;

procedure TControlBoardForm.CHMHelpMenuItemClick(Sender: TObject);
begin
  MainForm.ShowHelpMainPage;
end;

procedure TControlBoardForm.ColoredNoteBookMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(ColoredNoteBookForm, TColoredNoteBookForm);
end;

function TControlBoardForm.CreateAndShowForm(const Form: TForm; FormClass: TFormClass): Boolean;
var
  F: TForm;
begin
  F := Form;
  Result := Assigned(F);
  if not Result then
  begin
    F := FormClass.Create(Self);
  end;
  F.Show;
end;

procedure TControlBoardForm.CreateVisInformBoards;
begin
  PultBoard := TPultBoard.Create(Self, Pult.Width, Pult.Height);
  with PultBoard do
  begin
    SetBounds(ToolPanel.Height, 0, Pult.Width * CellWidth, Pult.Height * CellHeight);
    Align := alClient;
    Parent := Self;
  end;
  PultDateTimeVisInformBoard := TPultDateTimeVisInformBoard.Create(Self, 18, 1);
  with PultDateTimeVisInformBoard do
  begin
    FontColor := clVisInformOrange;
    SetBounds(ToolPanel.Width - 368, 8, 360, 28);
    WriteText(0, 0, Environment.DateTimeStringLong);
    Anchors := [akTop, akRight];
    Parent := ToolPanel;
    OnClick := @PultDateTimeVisInformBoardClick;
  end;
end;

procedure TControlBoardForm.CrossingsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(InterlockingCrossingListForm, TInterlockingCrossingListForm);
  Pult.DetaliseListCaption(InterlockingCrossingListForm);
end;

procedure TControlBoardForm.DangerousGroupMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(DangerousGroupListForm, TDangerousGroupListForm);
end;

procedure TControlBoardForm.ExitMenuItemClick(Sender: TObject);
begin
  Close;
end;

procedure TControlBoardForm.FormActivate(Sender: TObject);
begin
  if Game.ColoredNoteBook.GetStateAnd(cnbAutoOpen or cnbLoaded) then
  begin
    ColoredNoteBookForm.BringToFront;
    Game.ColoredNoteBook.ClearState(cnbLoaded);
  end;
end;

procedure TControlBoardForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TControlBoardForm.FormCloseQuery(Sender: TObject; var CanClose: boolean);
begin
  CanClose := (Application.MessageBox('Вы действительно хотите покинуть симуляцию?', 'Выход', MB_YESNO or MB_ICONQUESTION) = IDYES);
  if CanClose and Game.GetStateOr(gaAutoSaveOnExit) then
  begin
    Game.SaveSimulation;
  end;
end;

procedure TControlBoardForm.FormCreate(Sender: TObject);
var
  M: TMonitor;
begin
  M := Screen.PrimaryMonitor;
  ControlBoardForm := Self;
  Constraints.MaxWidth := M.Width;
  CreateVisInformBoards;
  PultBoard.ScrollBar := PultBoardScrollBar;
  if M.Width > (Pult.Width * PultBoard.CellWidth) then
  begin
    Left := M.Left + ((M.Width - PultBoard.Width) shr 1);
  end else
  begin
    Left := M.Left;
  end;
  Top := -80 + M.Top + ((M.Height - PultBoard.Height) shr 1);
  if Game.ColoredNoteBook.GetStateOr(cnbAutoOpen) then
  begin
    Game.ColoredNoteBook.SetState(cnbLoaded);
    CreateAndShowForm(ColoredNoteBookForm, TColoredNoteBookForm);
  end;
end;

procedure TControlBoardForm.FormDestroy(Sender: TObject);
begin
  Application.UpdateMainForm(MainForm);
  with MainForm do
  begin
    GameFree;
    Show;
  end;
  ControlBoardForm := nil;
  Screen.Cursor := crDefault;
end;

procedure TControlBoardForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  with PultBoard do
  begin
    case Key of
    VK_END:
      begin
        DoEnd;
      end;
    VK_HOME:
      begin
        DoHome;
      end;
    VK_LEFT:
      begin
        DoLeft;
      end;
    VK_RIGHT:
      begin
        DoRight;
      end;
    VK_1 .. VK_9:
      begin
        DoPoint(Key - $31); // '1' .. '9' >> 0 .. 8
      end;
    end;
  end;
end;

procedure TControlBoardForm.FormResize(Sender: TObject);
begin
  PultBoard.ResizeForm;
end;

procedure TControlBoardForm.LockingConditionMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(LockingConditionListForm, TLockingConditionListForm);
  Pult.DetaliseListCaption(LockingConditionListForm);
end;

class procedure TControlBoardForm.LowVoltage2(B: Boolean);
begin
  if not Game.GetStateOr(gaPaused) then
  begin
    if not MainStructure.LowVoltage2Command(B) then
    begin
      ShowMessageFmt('Управление режимом ДСН во вводной %s недоступно.',[TerritoryCaption]);
    end;
  end;
end;

procedure TControlBoardForm.LowVoltage2OffMenuItemClick(Sender: TObject);
begin
  LowVoltage2(False);
end;

procedure TControlBoardForm.LowVoltage2OnMenuItemClick(Sender: TObject);
begin
  LowVoltage2(True);
end;

procedure TControlBoardForm.MapSpeedButtonClick(Sender: TObject);
begin
  CreateAndShowForm(MapForm, TMapForm);
end;

procedure TControlBoardForm.NeighbouringTracksMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(NeighbouringTrackForm, TNeighbouringTrackForm);
  Pult.DetaliseListCaption(NeighbouringTrackForm);
end;

procedure TControlBoardForm.OversizeIRJsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(OversizedIRJListForm, TOversizedIRJListForm);
  Pult.DetaliseListCaption(OversizedIRJListForm);
end;

procedure TControlBoardForm.ParseDraftMenuItemClick(Sender: TObject);
var
  C: Integer;
  List: TStringList;
  S: String;
begin
  try
    List := TStringList.Create;
    C := ParsePultDraft(List);
    if C > 0 then
    begin
      S := Format('Черновик пульта для вводной %s.xml', [TerritoryCaption]);
      List.SaveToFile(S);
      Application.MessageBox(PChar(Format('В файл "%s" сохранено %d ячеек', [S, C])), 'Сообщение',
      MB_OK or MB_ICONASTERISK);
    end;
  finally
    List.Free;
  end;
end;

function TControlBoardForm.ParsePultDraft(List: TStrings): Integer;
var
  B: TSimstraBitmap;
begin
  with OpenDialog do
  begin
    InitialDir := ExtractFilePath(MainForm.SimstraFileName);
    if Execute then
    begin
      try
        B := TSimstraBitmap.Create(FileName);
        Result := PultBoard.ParsePultDraft(List, B);
      finally
        B.Free;
      end;
    end;
  end;
end;

procedure TControlBoardForm.PauseSpeedButtonClick(Sender: TObject);
begin
  Environment.StartPause(True);
end;

procedure TControlBoardForm.PlatformItemsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(PlatformItemListForm, TPlatformItemListForm);
end;

procedure TControlBoardForm.PowerPanelsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(PowerPanelListForm, TPowerPanelListForm);
end;

procedure TControlBoardForm.PultBankExportMenuItemClick(Sender: TObject);
var
  S: String;
begin
  S := Format('Спрайты пульта для вводной %s.bmp', [TerritoryCaption]);
  if PultBoard.ExportPultBank(S) then
  begin
    Application.MessageBox(PChar(Format('Спрайты пульта успешно сохранены в файл "%s"', [S])), 'Сообщение',
    MB_OK or MB_ICONASTERISK);
  end;
end;

procedure TControlBoardForm.PultDateTimeVisInformBoardClick(Sender: TObject);
begin
  if Game.GetStateOr(gaPaused) then
  begin
    with StartSpeedButton do
    begin
      Click;
      Down := True;
    end;
  end else
  begin
    with PauseSpeedButton do
    begin
      Click;
      Down := True;
    end;
  end;
end;

procedure TControlBoardForm.SaveMenuItemClick(Sender: TObject);
begin
  Pult.ScrollBarPosition := PultBoardScrollBar.Position;
  Game.SaveSimulation;
end;

procedure TControlBoardForm.ScreenshotMenuItemClick(Sender: TObject);
var
  S: String;
begin
  S := Game.ScreenShotFileName;
  if PultBoard.SaveScreenShot(S) then
  begin
    Application.MessageBox(PChar(Format('Снимок пульта успешно сохранён в файл "%s"', [S])), 'Сообщение', MB_OK or MB_ICONASTERISK);
  end;
end;

procedure TControlBoardForm.SealsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(InterlockingSealsForm, TInterlockingSealsForm);
end;

procedure TControlBoardForm.SectionsMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(InterlockingSectionListForm, TInterlockingSectionListForm);
  Pult.DetaliseListCaption(InterlockingSectionListForm);
end;

procedure TControlBoardForm.ShowCaseMenuItemClick(Sender: TObject);
begin
  if ShowCaseMenuItem.Checked then
  begin
    Pult.ShowCase.StartTransmit;
  end else
  begin
    Pult.ShowCase.StopTransmit;
  end;
end;

procedure TControlBoardForm.SignalDevicesMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(InterlockingSignalDeviceListForm, TInterlockingSignalDeviceListForm);
  Pult.DetaliseListCaption(InterlockingSignalDeviceListForm);
end;

procedure TControlBoardForm.StartSpeedButtonClick(Sender: TObject);
begin
  Environment.StartPause(False);
end;

procedure TControlBoardForm.StationTracksMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(StationTrackListForm, TStationTrackListForm);
end;

procedure TControlBoardForm.SwitchesMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(InterlockingSwitchListForm, TInterlockingSwitchListForm);
  Pult.DetaliseListCaption(InterlockingSwitchListForm);
end;

class function TControlBoardForm.TerritoryCaption: String;
begin
  Result := Game.Territory.Caption;
end;

procedure TControlBoardForm.TimeCalculatorMenuItemClick(Sender: TObject);
begin
  MainForm.CreateAndShowForm(TimeCalculatorForm, TTimeCalculatorForm);
end;

procedure TControlBoardForm.TokensMenuItemClick(Sender: TObject);
begin
  MainForm.CreateAndShowForm(InventoryTokenListForm, TInventoryTokenListForm);
end;

procedure TControlBoardForm.VehicleNumbersMenuItemClick(Sender: TObject);
begin
  MainForm.CreateAndShowForm(VehicleNumbersForm, TVehicleNumbersForm);
end;

end.

