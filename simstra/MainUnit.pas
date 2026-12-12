////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Главное окно программы.                                                   //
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

unit MainUnit;

//{$DEFINE REPLACEID} // Режим замены ID объектов вместо открытия файла (LoadSimulation)

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, Menus, LMessages, laz2_DOM, LazHelpCHM, FileInfo,
  CellBoard, RS232Port, BasicObjectsUnit, GameUnit;

type

  { TMainForm }

  TMainForm = class(TForm)
    CHMHelpDatabase: TCHMHelpDatabase;
    LHelpConnector: TLHelpConnector;
    MainMenu: TMainMenu;
    FileMenuItem: TMenuItem;
    HelpMenuItem: TMenuItem;
    ExitMenuItem: TMenuItem;
    AboutMenuItem: TMenuItem;
    CHMHelpMenuItem: TMenuItem;
    InfoMenuItem: TMenuItem;
    CargoHandlingMenuItem: TMenuItem;
    DangerousGroupMenuItem: TMenuItem;
    CargoGroup2MenuItem: TMenuItem;
    CargoGroup3MenuItem: TMenuItem;
    RS232Port: TRS232Port;
    VehicleNumbersMenuItem: TMenuItem;
    ToolsMenuItem: TMenuItem;
    TimeCalculatorMenuItem: TMenuItem;
    TerritoriesGroupBox: TGroupBox;
    TerritoriesListBox: TListBox;
    DescriptionGroupBox: TGroupBox;
    DescriptionLabel: TLabel;
    DifficultyLabel: TLabel;
    DifficultyImage: TImage;
    StartingRadioGroup: TRadioGroup;
    GameCheckButton: TButton;
    StartButton: TButton;
    EnteringGroupBox: TGroupBox;
    StartingPointsListBox: TListBox;
    GenderRadioGroup: TRadioGroup;
    FirstNameLabel: TLabel;
    SurnameDativeCaseLabel: TLabel;
    SurnameGenitiveCaseLabel: TLabel;
    LastNameLabel: TLabel;
    SurnameLabel: TLabel;
    SimulationOpenDialog: TOpenDialog;
    procedure AboutMenuItemClick(Sender: TObject);
    procedure CargoGroup2MenuItemClick(Sender: TObject);
    procedure CargoGroup3MenuItemClick(Sender: TObject);
    procedure CHMHelpMenuItemClick(Sender: TObject);
    procedure DangerousGroupMenuItemClick(Sender: TObject);
    procedure ExitMenuItemClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure GameCheckButtonClick(Sender: TObject);
    procedure StartButtonClick(Sender: TObject);
    procedure StartingRadioGroupClick(Sender: TObject);
    procedure TerritoriesListBoxClick(Sender: TObject);
    procedure TerritoriesListBoxDrawItem({%H-}Control: TWinControl; Index: Integer; ARect: TRect; {%H-}State: TOwnerDrawState);
    procedure TimeCalculatorMenuItemClick(Sender: TObject);
    procedure VehicleNumbersMenuItemClick(Sender: TObject);
  private
    fProgramVersion: TProgramVersion;
    fStaticData: TStaticData;
    fGame: TGame;
    procedure ApplicationShortCut(var Msg: TLMKey; var Handled: Boolean);
    procedure CreateVisInformBoards;
    function LoadGame(const S: String): Boolean;
    procedure LoadStaticData;
    procedure LoadSimulation(const S: String);
    procedure PrepareDifficultyImage;
    function SelectedTerritory: TTerritory;
    function StartingPoint: TStartingPoint;
    function TerritorySelected: Boolean;
  protected
    SurnameVisInformText: TVisInformBoardText;
    FirstNameVisInformText: TVisInformBoardText;
    LastNameVisInformText: TVisInformBoardText;
    SurnameGenitiveCaseVisInformText: TVisInformBoardText;
    SurnameDativeCaseVisInformText: TVisInformBoardText;
    property StaticData: TStaticData read fStaticData;
    property Game: TGame read fGame;
  public
    function CreateAndShowForm(const Form: TForm; FormClass: TFormClass): Boolean;
    procedure ErrorMessage(const S: String; B: Boolean = True);
    procedure GameFree;
    procedure ShowHelpMainPage;
    function SimstraFileName: String;
    property ProgramVersion: TProgramVersion read fProgramVersion;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

uses
  Lazutf8, LCLType, Laz2_XMLRead, HelpIntfs, Logic, ConstantsUnit, MainModelUnit,
  AboutUnit,
  CargoGroup2ListUnit,
  CargoGroup3ListUnit,
  ControlBoardUnit,
  DangerousGroupListUnit,
  GameCheckUnit,
  TimeCalculatorUnit,
  VehicleNumbersUnit;

{ TMainForm }

procedure TMainForm.AboutMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(AboutForm, TAboutForm);
end;

procedure TMainForm.ApplicationShortCut(var Msg: TLMKey; var Handled: Boolean);
begin
  if (Msg.CharCode = VK_ESCAPE) then
  begin
    Screen.ActiveForm.Close;
    Handled := True;
  end;
end;

procedure TMainForm.CargoGroup2MenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(CargoGroup2ListForm, TCargoGroup2ListForm);
end;

procedure TMainForm.CargoGroup3MenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(CargoGroup3ListForm, TCargoGroup3ListForm);
end;

procedure TMainForm.CHMHelpMenuItemClick(Sender: TObject);
begin
  ShowHelpMainPage;
end;

function TMainForm.CreateAndShowForm(const Form: TForm; FormClass: TFormClass): Boolean;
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

procedure TMainForm.CreateVisInformBoards;
begin
  SurnameVisInformText := TVisInformBoardText.Create(Self, 18, 1);
  with SurnameVisInformText do
  begin
    SetBounds(200, 136, 360, 28);
    WriteText(0, 0, 'Разработчик');
    Parent := EnteringGroupBox;
    OnDataChanged := @StartingRadioGroupClick;
  end;
  FirstNameVisInformText := TVisInformBoardText.Create(Self, 18, 1);
  with FirstNameVisInformText do
  begin
    SetBounds(200, 176, 360, 28);
    WriteText(0, 0, 'Автор');
    Parent := EnteringGroupBox;
    OnDataChanged := @StartingRadioGroupClick;
  end;
  LastNameVisInformText := TVisInformBoardText.Create(Self, 18, 1);
  with LastNameVisInformText do
  begin
    SetBounds(200, 216, 360, 28);
    WriteText(0, 0, 'Программы');
    Parent := EnteringGroupBox;
    OnDataChanged := @StartingRadioGroupClick;
  end;
  SurnameGenitiveCaseVisInformText := TVisInformBoardText.Create(Self, 18, 1);
  with SurnameGenitiveCaseVisInformText do
  begin
    SetBounds(200, 256, 360, 28);
    WriteText(0, 0, 'Разработчика');
    Parent := EnteringGroupBox;
    OnDataChanged := @StartingRadioGroupClick;
  end;
  SurnameDativeCaseVisInformText := TVisInformBoardText.Create(Self, 18, 1);
  with SurnameDativeCaseVisInformText do
  begin
    SetBounds(200, 296, 360, 28);
    WriteText(0, 0, 'Разработчику');
    Parent := EnteringGroupBox;
    OnDataChanged := @StartingRadioGroupClick;
  end;
end;

procedure TMainForm.DangerousGroupMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(DangerousGroupListForm, TDangerousGroupListForm);
end;

procedure TMainForm.ErrorMessage(const S: String; B: Boolean);
begin
  Application.MessageBox(PChar(S), 'Ошибка', MB_OK or MB_ICONERROR);
  if B then
  begin
    Application.Terminate;
  end;
end;

procedure TMainForm.ExitMenuItemClick(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: boolean);
begin
  CanClose := (Application.MessageBox('Вы действительно хотите закрыть программу?', 'Выход', MB_YESNO or MB_ICONQUESTION) = IDYES);
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  with DefaultFormatSettings do
  begin
    ShortMonthNames := RussianShortMonthNames;
    ShortDayNames := RussianShortDayNames;
    DecimalSeparator := '.';
  end;
  fProgramVersion := Default(TProgramVersion);
  with Application do
  begin
    OnShortCut := @ApplicationShortCut;
    ShowHint := True;
    HintPause := 1;
    HintShortPause := 0;
    HintHidePausePerChar := 0;
  end;
  LoadStaticData;
  TerritoriesListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  StartingPointsListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  PrepareDifficultyImage;
  CreateVisInformBoards;
  with Screen.PrimaryMonitor do
  begin
    if (Width < 1920) or (Height < 1080) then
    begin
      Application.MessageBox(PChar('Для корректной работы программы необходимо разрешение экрана 1920x1080 или более!'),
      'Предупреждение', MB_OK or MB_ICONWARNING);
    end;
  end;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fStaticData);
end;

procedure TMainForm.GameCheckButtonClick(Sender: TObject);
begin
  if not Assigned(Game) and LoadGame(Format('%s.xml',[SelectedTerritory.Caption])) then
  begin
    CreateAndShowForm(GaneCheckForm, TGaneCheckForm);
  end;
end;

procedure TMainForm.GameFree;
begin
  Pult.ShowCase.StopTransmit;
  FreeAndNil(fGame);
end;

function TMainForm.LoadGame(const S: String): Boolean;
var
  XML: TXMLDocument;
begin
  Result := False;
  try
    try
      ReadXMLFile(XML, S);
    except
      ErrorMessage('Не удалось загрузить симуляцию!');
    end;
    DeleteCommentsFromXML(XML.FirstChild);
    fGame := TGame.Create(nil);
    ClassRegister.CheckAndLoadObject(Game, XML);
    if Game.ID = SelectedTerritory.ID then
    begin
      if Game.ProgramBuild = StaticData.ProgramBuild then
      begin
        ClassRegister.CalculatePreloadedIDs;
        Result := True;
        Game.AfterGameLoading;
      end else
      begin
        ErrorMessage(Format('Сборка %s пытается загрузить вводную для сборки %s', [StaticData.ProgramBuild, Game.ProgramBuild]),
        False);
        FreeAndNil(fGame);
      end;
    end else
    begin
      ErrorMessage('Нет соответствия ID выбранной территории и загруженного файла');
      FreeAndNil(fGame);
    end;
  finally
    XML.Free;
  end;
end;

{$IFDEF REPLACEID}
procedure TMainForm.LoadSimulation(const S: String);
const
  ICaption = 'Algorithm';
  IStart = -83;
  IEnd = -90;
  IDelta = 22;
var
  L: TStringList;
  I: Integer;
begin
  L := TStringList.Create;
  L.LoadFromFile(S);
  //for I := IStart to IEnd do
  for I := IStart downto IEnd do
  begin
    {L.Text := UTF8StringReplace(L.Text,
    Format('%s ID="%d"', [ICaption, I]), Format('%s ID="%d"', [ICaption, I + IDelta]), [rfReplaceAll]);}
    L.Text := UTF8StringReplace(L.Text,
    Format('%s="%d"', [ICaption, I]), Format('%s="%d"', [ICaption, I + IDelta]), [rfReplaceAll]);
  end;
  L.SaveToFile(Format('%s%s',[S, '.bak']));
  L.Free;
end;
{$ELSE}
procedure TMainForm.LoadSimulation(const S: String);
var
  F: TControlBoardForm;
begin
  if LoadGame(S) then
  begin
    if not Game.HasStartingPoint then
    begin
      Game.Start(StartingPoint);
    end else
    begin
      MainModel.IndicationGroupList.Run;
    end;
    F := TControlBoardForm.Create(Self);
    Hide;
    F.Show;
    Application.UpdateMainForm(F);
  end;
end;
{$ENDIF}

procedure TMainForm.LoadStaticData;
var
  XML: TXMLDocument;
begin
  if GetProgramVersion(fProgramVersion) then
  begin
    try
      try
        ReadXMLFile(XML, Format('%s.xml',[SimstraFileName]));
      except
        ErrorMessage('Не удалось загрузить статические данные!');
      end;
      DeleteCommentsFromXML(XML.FirstChild);
      fStaticData := TStaticData.Create(nil);
      ClassRegister.CheckAndLoadObject(fStaticData, XML);
      StaticData.TerritoryList.FillObjectsList(TerritoriesListBox.Items, 0, nil);
    finally
      XML.Free;
    end;
    if StaticData.GetStateOr(sdInvalidVersion) then
    begin
      ErrorMessage(Format('Сборка %.4d пытается загрузить данные от сборки %s.',
      [ProgramVersion.Build, StaticData.ProgramBuild]));
    end;
  end else
  begin
    ErrorMessage('Не найдено данных о номере сборки!');
  end;
end;

procedure TMainForm.PrepareDifficultyImage;
begin
  with DifficultyImage.Canvas do
  begin
    Brush.Color := TTerritory.DifficultySpriteBackColor;
    Brush.Style := bsSolid;
    FillRect(0, 0, DifficultyImage.Width, DifficultyImage.Height);
  end;
end;

function TMainForm.SelectedTerritory: TTerritory;
begin
  Result := nil;
  with TerritoriesListBox do
  begin
    if (ItemIndex >= 0) and (ItemIndex < Items.Count) then
      Result := Items.Objects[ItemIndex] as TTerritory;
  end;
end;

procedure TMainForm.ShowHelpMainPage;
begin
  ShowHelpOrErrorForKeyword('','help/MainPage.html');
end;

function TMainForm.SimstraFileName: String;
begin
  Result := Application.ExeName;
  {$IFDEF MSWINDOWS}
  Result := UTF8Copy(Result, 1, UTF8Length(Result) - 4)
  {$ENDIF}
end;

procedure TMainForm.StartButtonClick(Sender: TObject);
var
  T: TTerritory;
begin
  T := SelectedTerritory;
  if not Assigned(T) then Exit;

  if StartingRadioGroup.ItemIndex = 0 then
  begin
    with SimulationOpenDialog do
    begin
      InitialDir := T.SimulationDirectoryName;
      if Execute then
        LoadSimulation(FileName);
    end;
  end else
  begin
    LoadSimulation(Format('%s.xml',[T.Caption]));
  end;
end;

function TMainForm.StartingPoint: TStartingPoint;
var
  T: TTerritory;
  I: Integer;
begin
  Result := nil;
  T := SelectedTerritory;
  I := StartingPointsListBox.ItemIndex;
  if Assigned(T) and (I >= 0) and (I < T.StartingPointList.Count) then
    Result := T.StartingPointList[I];
end;

procedure TMainForm.StartingRadioGroupClick(Sender: TObject);
begin
  EnteringGroupBox.Visible := (StartingRadioGroup.ItemIndex = 1);
  StartButton.Enabled := (StartingRadioGroup.ItemIndex = 0) or not (SurnameVisInformText.IsEmptyText or
  FirstNameVisInformText.IsEmptyText or LastNameVisInformText.IsEmptyText or
  SurnameDativeCaseVisInformText.IsEmptyText or SurnameGenitiveCaseVisInformText.IsEmptyText);
end;

procedure TMainForm.TerritoriesListBoxClick(Sender: TObject);
var
  T: TTerritory;
  B: Boolean;
begin
  if TerritorySelected then
  begin
    T := SelectedTerritory;
    with DescriptionGroupBox do
    begin
      Visible := True;
      Caption := T.Caption;
    end;
    DescriptionLabel.Caption := T.Description;
    T.DifficultySprite.Draw(DifficultyImage.Canvas, 8, 8);
    B := (T.TerritoryDesignState > ttdsAbandoned);
    StartingRadioGroup.Visible := B;
    StartButton.Enabled := B;
    GameCheckButton.Enabled := B;
    StartingPointsListBox.Items.Clear;
    StartingPointsListBox.ItemIndex := -1;
    if B then
    begin
      T.StartingPointList.FillObjectsList(StartingPointsListBox.Items, 1, nil);
      if StartingPointsListBox.Items.Count > 0 then
        StartingPointsListBox.ItemIndex := 0;
    end;
    StartButton.Enabled := B and
      ((StartingRadioGroup.ItemIndex = 0) or (StartingPointsListBox.ItemIndex >= 0));
  end;
end;

procedure TMainForm.TerritoriesListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(TerritoriesListBox, ARect, Index, 0);
end;

function TMainForm.TerritorySelected: Boolean;
begin
  Result := (TerritoriesListBox.ItemIndex > -1);
end;

procedure TMainForm.TimeCalculatorMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(TimeCalculatorForm, TTimeCalculatorForm);
end;

procedure TMainForm.VehicleNumbersMenuItemClick(Sender: TObject);
begin
  CreateAndShowForm(VehicleNumbersForm, TVehicleNumbersForm);
end;

end.

