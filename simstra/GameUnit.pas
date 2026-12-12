////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль работы со статическими данными и симуляцией.                       //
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

unit GameUnit;

interface

uses
  Classes, Graphics, SysUtils, laz2_DOM, RS232Port, Logic, BGRABitmapTypes, ConstantsUnit, BasicObjectsUnit, ResourceProviderUnit,
  MainModelUnit;

type
  TTerritoryList = class;

  { TWorkerPostFaceSet }

  TWorkerPostFaceSet = class(TFlaggedObject)
  const
    SpriteLineSize = 4;
  strict private
    fSpriteLineID: Integer;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property SpriteLineID: Integer read fSpriteLineID;
  public
    function WorkerFaceSprite(ToLeft, IsFemale: Boolean): TSimstraBitmap; virtual;
  end;

  { TWorkerPostFaceSetList }

  TWorkerPostFaceSetList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TWorkerPostFaceSet;
  public
    property Items[N: Integer]: TWorkerPostFaceSet read GetItems; default;
  end;

  { TWorkerFaceSetList }

  TWorkerFaceSetList = class(TWorkerPostFaceSetList)
  strict protected
    class function NeededItemsCount: Integer; override;
  end;

  { TEra }

  TEra = class(TNamedObject)
  strict private
    fWorkerFaceSetList: TWorkerFaceSetList;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property WorkerFaceSetList: TWorkerFaceSetList read fWorkerFaceSetList;
  end;

  { TEraList }

  TEraList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TEra;
  public
    property Items[N: Integer]: TEra read GetItems; default;
  end;

  { TStartingPoint }

  TStartingPoint = class(TNamedObject)
  strict private
    fStartDateTime: TDateTime;
    fStopDateTime: TDateTime;
    function DurationText: String;
  strict protected
    function StringForList(const V: Integer; O: TFlaggedObject): String; override;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    procedure StartGame; override;
    property StartDateTime: TDateTime read fStartDateTime;
    property StopDateTime: TDateTime read fStopDateTime;
  end;

  { TStartingPointList }

  TStartingPointList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TStartingPoint;
  public
    property Items[N: Integer]: TStartingPoint read GetItems; default;
  end;

  { TTerritory }

  TTerritory = class(TNamedObject)
  const
    TerritoryDesignStateColor: array [0 .. Ord(High(TTerritoryDesignStates))] of TColor = (
    clVisInformDarkGray, clVisInformRed, clVisInformOrange, clVisInformGreen);
  strict private
    fTerritoryDesignState: TTerritoryDesignStates;
    fDifficulty: TDifficulties;
    fEra: Integer;
    fDescription: String;
    fStartingPointList: TStartingPointList;
    function DirectoryName(const S: String): String;
    function GetEra: TEra;
    function GetOwner: TTerritoryList;
  private
    procedure CreateDirectories;
    function ScreenshotDirectoryName: String;
  strict protected
    function ColorForList(const V: Integer): TColor; override;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property Owner: TTerritoryList read GetOwner;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    function DifficultySprite: TSimstraBitmap;
    class function DifficultySpriteBackColor: TColor;
    function SimulationDirectoryName: String;
    property TerritoryDesignState: TTerritoryDesignStates read fTerritoryDesignState;
    property Difficulty: TDifficulties read fDifficulty;
    property Era: TEra read GetEra;
    property Description: String read fDescription;
    property StartingPointList: TStartingPointList read fStartingPointList;
  end;

{ TTerritoryList }

  TTerritoryList = class(TFlaggedObjectList)
  strict private
    fSimulationsDirectory: String;
    fScreenShotsDirectory: String;
    function GetItems(N: Integer): TTerritory;
  protected
    procedure AfterLoading; override;
  public
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property Items[N: Integer]: TTerritory read GetItems; default;
    property SimulationsDirectory: String read fSimulationsDirectory;
    property ScreenShotsDirectory: String read fScreenShotsDirectory;
  end;

  { TSignalDeviceStore }

  TSignalDeviceStore = class(TFlaggedObject)
  strict private
    fSignalDeviceLightConfigList: TSignalDeviceLightConfigList;
    fSignalDeviceHeadList: TSignalDeviceHeadList;
    fSignalDeviceMastList: TSignalDeviceMastList;
    fSignalDeviceConfigList: TSignalDeviceConfigList;
    fRouteIndicatorAspectList: TRouteIndicatorAspectList;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property SignalDeviceLightConfigList: TSignalDeviceLightConfigList read fSignalDeviceLightConfigList;
    property SignalDeviceHeadList: TSignalDeviceHeadList read fSignalDeviceHeadList;
    property SignalDeviceMastList: TSignalDeviceMastList read fSignalDeviceMastList;
    property SignalDeviceConfigList: TSignalDeviceConfigList read fSignalDeviceConfigList;
    property RouteIndicatorAspectList: TRouteIndicatorAspectList read fRouteIndicatorAspectList;
  end;

  { TVehicleStore }

  TVehicleStore = class(TFlaggedObject)
  private
    fVehicleClassList: TVehicleClassList;
    fSpeedPullCurveList: TSpeedPullCurveList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property VehicleClassList: TVehicleClassList read fVehicleClassList;
    property SpeedPullCurveList: TSpeedPullCurveList read fSpeedPullCurveList;
  end;

  { TCHMHelpConfig }

  TCHMHelpConfig = class(TFlaggedObject)
  strict private
    fDataBaseName: String;
    fLHelpPath: String;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property DataBaseName: String read fDataBaseName;
    property LHelpPath: String read fLHelpPath;
  public
  end;

  { TObjectListBoxConfig }

  TObjectListBoxConfig = class(TNamedObject)
  strict private
    fHeight: Integer;
    fFont: TFont;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property Height: Integer read fHeight;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property Font: TFont read fFont;
  end;

  { TShowCaseConfig }

  TShowCaseConfig = class(TNamedObject)
  strict private
    fBaudRate: TRS232EnumBaudRate;
    fByteSize: TRS232EnumByteSize;
    fParity: TRS232EnumParity;
    fStopBits: TRS232EnumStopBits;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property BaudRate: TRS232EnumBaudRate read fBaudRate;
    property ByteSize: TRS232EnumByteSize read fByteSize;
    property Parity: TRS232EnumParity read fParity;
    property StopBits: TRS232EnumStopBits read fStopBits;
  end;

  { TObjectWithProgramBuild }

  TObjectWithProgramBuild = class(TFlaggedObject)
  strict private
    fProgramBuild: String;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property ProgramBuild: String read fProgramBuild;
  end;

  { TStaticData }

  TStaticData = class(TObjectWithProgramBuild)
  const
    DefinedColorBlue = 0;
    DefinedColorWhite = 1;
    DefinedColorRed = 2;
    DefinedColorYellow = 3;
    DefinedColorGreen = 4;
    DefinedColorWarmWhite = 5;
    DefinedColorSetLamp = 0;
    DefinedColorSetLED = 1;
    DefinedColorSetSignalLight = 2;
  strict private
    fCHMHelpConfig: TCHMHelpConfig;
    fObjectListBoxConfig: TObjectListBoxConfig;
    fShowCaseConfig: TShowCaseConfig;
    fSoundProvider: TSoundProvider;
    fSimstraBitmapProvider: TSimstraBitmapProvider;
    fTiledSimstraBitmapProvider: TTiledSimstraBitmapProvider;
    fSpriteConfig: TSpriteConfig;
    fWorkerPostList: TWorkerPostList;
    fWorkerPostFaceSetList: TWorkerPostFaceSetList;
    fEraList: TEraList;
    fTerritoryList: TTerritoryList;
    fSwitchGeometryList: TSwitchGeometryList;
    fSpeedDataList: TSpeedDataList;
    fTrackRoleList: TTrackRoleList;
    fPlatformTypeList: TPlatformTypeList;
    fFlasherRelayList: TFlasherRelayList;
    fCellHintList: TCellHintList;
    fRelayHandleConfigList: TRelayHandleConfigList;
    fAmmeterConfigList: TAmmeterConfigList;
    fCounterConfigList: TCounterConfigList;
    fClickSoundConfigList: TClickSoundConfigList;
    fAggregativeCargoGroupList: TAggregativeCargoGroupList;
    fCargoGroup2List: TCargoGroup2List;
    fCargoGroup3List: TCargoGroup3List;
    fDangerousGroupList: TDangerousGroupList;
    fEmptyCargoList: TEmptyCargoList;
    fSignalDeviceStore: TSignalDeviceStore;
    fVehicleStore: TVehicleStore;
  private
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property CHMHelpConfig: TCHMHelpConfig read fCHMHelpConfig;
    property ObjectListBoxConfig: TObjectListBoxConfig read fObjectListBoxConfig;
    property ShowCaseConfig: TShowCaseConfig read fShowCaseConfig;
    property SoundProvider: TSoundProvider read fSoundProvider;
    property SimstraBitmapProvider: TSimstraBitmapProvider read fSimstraBitmapProvider;
    property TiledSimstraBitmapProvider: TTiledSimstraBitmapProvider read fTiledSimstraBitmapProvider;
    property SpriteConfig: TSpriteConfig read fSpriteConfig;
    property WorkerPostList: TWorkerPostList read fWorkerPostList;
    property WorkerPostFaceSetList: TWorkerPostFaceSetList read fWorkerPostFaceSetList;
    property EraList: TEraList read fEraList;
    property TerritoryList: TTerritoryList read fTerritoryList;
    property SwitchGeometryList: TSwitchGeometryList read fSwitchGeometryList;
    property SpeedDataList: TSpeedDataList read fSpeedDataList;
    property TrackRoleList: TTrackRoleList read fTrackRoleList;
    property PlatformTypeList: TPlatformTypeList read fPlatformTypeList;
    property FlasherRelayList: TFlasherRelayList read fFlasherRelayList;
    property CellHintList: TCellHintList read fCellHintList;
    property RelayHandleConfigList: TRelayHandleConfigList read fRelayHandleConfigList;
    property AmmeterConfigList: TAmmeterConfigList read fAmmeterConfigList;
    property CounterConfigList: TCounterConfigList read fCounterConfigList;
    property ClickSoundConfigList: TClickSoundConfigList read fClickSoundConfigList;
    property AggregativeCargoGroupList: TAggregativeCargoGroupList read fAggregativeCargoGroupList;
    property CargoGroup2List: TCargoGroup2List read fCargoGroup2List;
    property CargoGroup3List: TCargoGroup3List read fCargoGroup3List;
    property DangerousGroupList: TDangerousGroupList read fDangerousGroupList;
    property EmptyCargoList: TEmptyCargoList read fEmptyCargoList;
    property SignalDeviceStore: TSignalDeviceStore read fSignalDeviceStore;
    property VehicleStore: TVehicleStore read fVehicleStore;
  end;

  { TViolation }

  TViolation = class(TNamedObject)
  strict private
    fDateTime: TDateTime;
    fFrame: Int64;
  private
    procedure FillData(const S: String);
  strict protected
    function StringForList(const V: Integer; O: TFlaggedObject): String; override;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property DateTime: TDateTime read fDateTime;
    property Frame: Int64 read fFrame;
  end;

  { TViolationList }

  TViolationList = class(TFlaggedObjectList)
  private
    function GetItems(N: Integer): TViolation;
  protected
    //function EmptyListString(const V: Integer): String; override;
    class function ListLimit: Integer; override;
  public
    procedure AddViolation(const S: String);
    procedure AddViolationFmt(const Msg: String; const Args: array of const);
    function ViolationsCountText: String;
    property Items[N: Integer]: TViolation read GetItems; default;
  end;

  { TCodeDisk }

  TCodeDisk = class(TFlaggedObject)
  public
    function LastBit: Boolean;
    procedure Run; override;
  end;

  { TCodeTransmitter }

  TCodeTransmitter = class(TFlaggedObjectList)
  private
    function GetItems(N: Integer): TCodeDisk;
  public
    function CodeIs(Mask, F: Int64): TCabCodes;
    function LastBit(C: TCabCodes): Boolean;
    procedure Run; override;
    property Items[N: Integer]: TCodeDisk read GetItems; default;
  end;

  { TAstronomy }

  TAstronomy = class(TFlaggedObject)
  strict private
    fLatitude: Double;
    fLongitude: Double;
    fGMT: SmallInt;
    fPultAzimuth: SmallInt;
    fEquationOfTime: Double;
    fSolarAzimuth: Double;
    fSolarAltitude: Double;
    fHorizonBGRAPixel: TBGRAPixel;
    fPultDarknessBGRAPixel: TBGRAPixel;
    procedure CalculateDarkness;
    procedure CalculateEquationOfTime;
    procedure CalculateSolarPosition;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    procedure Run; override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure StartGame; override;
    property Latitude: Double read fLatitude;
    property Longitude: Double read fLongitude;
    property GMT: SmallInt read fGMT;
    property PultAzimuth: SmallInt read fPultAzimuth;
    property EquationOfTime: Double read fEquationOfTime;
    property SolarAzimuth: Double read fSolarAzimuth;
    property SolarAltitude: Double read fSolarAltitude;
    property HorizonBGRAPixel: TBGRAPixel read fHorizonBGRAPixel;
  public
    function DayLight: Boolean;
    property PultDarknessBGRAPixel: TBGRAPixel read fPultDarknessBGRAPixel;
  end;

  { TRoomSpeakerSample }

  TRoomSpeakerSample = class(TFlaggedObject)
  strict private
    fBufferID: Integer;
    fStartTime: TDateTime;
  private
    function Came: Boolean;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property BufferID: Integer read fBufferID;
    property StartTime: TDateTime read fStartTime;
  end;

  { TRoomSpeakerSampleList }

  TRoomSpeakerSampleList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TRoomSpeakerSample;
  private
    function NextSample: Integer;
  public
    property Items[N: Integer]: TRoomSpeakerSample read GetItems; default;
  end;

  { TRoomSpeaker }

  TRoomSpeaker = class(TDoublePointed3dObject)
  strict private
    fNextSample: SmallInt;
    fRoomSpeakerSampleList: TRoomSpeakerSampleList;
    fOpenALSource: TOpenALSource;
    function GetRoomSpeakerSample: TRoomSpeakerSample;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    procedure Run; override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure StartGame; override;
    property NextSample: TRoomSpeakerSample read GetRoomSpeakerSample;
    property RoomSpeakerSampleList: TRoomSpeakerSampleList read fRoomSpeakerSampleList;
    property OpenALSource: TOpenALSource read fOpenALSource;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
  end;

  { TEnvironment }

  TEnvironment = class(TFlaggedObject)
  strict private
    fFrameCounter: Int64;
    fCurrentDateTime: TDateTime;
    fPreviousDateTime: TDateTime;
    fDeltaDateTime: TDateTime;
    fAutoPauseDateTime: TDateTime;
    fConsistLengthNominalUnit: Double;
    fAutoPauseInterval: Word;
    fMapUpdateMod: Word;
    fRoomSpeaker: TRoomSpeaker;
    fAstronomy: TAstronomy;
    fCodeTransmitter: TCodeTransmitter;
    fInventoryStorageList: TInventoryStorageList;
    procedure GameTimeButtonEnabled(B: Boolean);
    procedure IncFrameCounter;
  private
    function AutoPause: Boolean;
    procedure UpdateForms;
  strict protected
    property PreviousDateTime: TDateTime read fPreviousDateTime;
    property MapUpdateMod: Word read fMapUpdateMod;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    procedure Run; override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure StartGame; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure ActualiseList(List: TStrings);
    class function BrakingShoeFritcionCoefficient: Double;
    function Came(D: TDateTime): Boolean;
    function DateTimeStringLong: String;
    function DateTimeStringLongZzz: String;
    function FrameCounterMod(M: Integer): Boolean;
    class function MeterGenitiveCase(N: SmallInt): String;
    class function MinuteGenitiveCase(N: SmallInt): String;
    function RandomTimeIntervalInMinutes(AMin, AMax: Integer): TDateTime;
    function RandomTimeIntervalInSeconds(AMin, AMax: Integer): TDateTime;
    function SideText(B1, B2: Boolean): String;
    procedure StartPause(PauseState: Boolean);
    function TimeIntervalInHours(N: Integer): TDateTime;
    function TimeIntervalInMilliSeconds(N: Integer): TDateTime;
    function TimeIntervalInMinutes(N: Double): TDateTime; overload;
    function TimeIntervalInMinutes(N: Integer): TDateTime; overload;
    function TimeIntervalInSeconds(N: Double): TDateTime; overload;
    function TimeIntervalInSeconds(N: Integer): TDateTime; overload;
    function TimePercentage(TimeStart, TimeEnd: TDateTime): Double; overload;
    function TimePercentage(TimeStart, TimeEnd: TDateTime; Value: Integer): Double; overload;
    function TimeStringLong: String;
    function TimeStringShort: String; overload;
    class function TimeStringShort(D: TDateTime): String; overload;
    procedure UpdateLastAction;
    property FrameCounter: Int64 read fFrameCounter;
    property CurrentDateTime: TDateTime read fCurrentDateTime;
    property DeltaDateTime: TDateTime read fDeltaDateTime;
    property AutoPauseDateTime: TDateTime read fAutoPauseDateTime;
    property ConsistLengthNominalUnit: Double read fConsistLengthNominalUnit;
    property AutoPauseInterval: Word read fAutoPauseInterval write fAutoPauseInterval;
    property RoomSpeaker: TRoomSpeaker read fRoomSpeaker;
    property Astronomy: TAstronomy read fAstronomy;
    property CodeTransmitter: TCodeTransmitter read fCodeTransmitter;
    property InventoryStorageList: TInventoryStorageList read fInventoryStorageList;
  end;

  { TSafetyOffice }

  TSafetyOffice = class(TFlaggedObject)
  strict private
    fViolationList: TViolationList;
    fSwitchReportList: TSwitchReportList;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property ViolationList: TViolationList read fViolationList;
    property SwitchReportList: TSwitchReportList read fSwitchReportList;
  end;

  { TCommunicator }

  TCommunicator = class(TFlaggedObject)
  private
    fLastMessageText: String;
    fMaxLines: SmallInt;
    //procedure Say(S: String; M: TLastMessage);
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    //procedure SayToDialog(W: TWorker; const S: String; L: TLastMessage);
    property LastMessageText: String read fLastMessageText;
    property MaxLines: SmallInt read fMaxLines;
  end;

  { TColoredNoteBook }

  TColoredNoteBook = class(TNamedObject)
  strict private
    fNewColorIndex: SmallInt;
    fCursorPosition: SmallInt;
    fColorList: TColorList;
  private
    procedure FromForm;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    property NewColorIndex: SmallInt read fNewColorIndex write fNewColorIndex;
    property CursorPosition: SmallInt read fCursorPosition write fCursorPosition;
    property ColorList: TColorList read fColorList;
  end;

  { TGame }

  TGame = class(TObjectWithProgramBuild)
  strict private
    fStartingPoint: Integer;
    fEnvironment: TEnvironment;
    fSafetyOffice: TSafetyOffice;
    fMap: TMap;
    fTrackLayout: TTrackLayout;
    fCargoModel: TCargoModel;
    fMainModel: TMainModel;
    //fTaskList: TTaskList;
    fTimeTable: TTimeTable;
    fCommunicator: TCommunicator;
    fColoredNoteBook: TColoredNoteBook;
    fPult: TPult;
    function GameFileName: String;
    function GetTerritory: TTerritory;
    function TimerIsGray: Boolean;
  private
    function StartingPoint: TStartingPoint;
  protected
    procedure AfterLoading; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure AfterGameLoading; override;
    function GameOver: Boolean;
    function HasStartingPoint: Boolean;
    procedure Run; override;
    procedure SaveSimulation;
    function ScreenShotFileName: String;
    procedure Start(S: TStartingPoint);
    function TimerColor: TColor;
    property CargoModel: TCargoModel read fCargoModel;
    property ColoredNoteBook: TColoredNoteBook read fColoredNoteBook;
    property Communicator: TCommunicator read fCommunicator;
    property Environment: TEnvironment read fEnvironment;
    property MainModel: TMainModel read fMainModel;
    property Map: TMap read fMap;
    property Pult: TPult read fPult;
    property SafetyOffice: TSafetyOffice read fSafetyOffice;
    //property TaskList: TTaskList read fTaskList;
    property Territory: TTerritory read GetTerritory;
    property TimeTable: TTimeTable read fTimeTable;
    property TrackLayout: TTrackLayout read fTrackLayout;
  end;

var
  VehicleStore: TVehicleStore = nil;
  SignalDeviceStore: TSignalDeviceStore = nil;
  StaticData: TStaticData = nil;
  Environment: TEnvironment = nil;
  SafetyOffice: TSafetyOffice = nil;
  Game: TGame = nil;

implementation

uses
  LCLType, DateUtils, Forms, Dialogs, Math, LazUTF8, Laz2_XMLRead, Laz2_XMLWrite, LazHelpIntf, MainUnit, {TasksUnit,}
  AutoReturnTimingDeviceListUnit,
  ColoredNoteBookUnit,
  InterlockingCrossingListUnit,
  InterlockingSealsUnit,
  InterlockingSectionListUnit,
  InterlockingSignalDeviceListUnit,
  InterlockingSwitchListUnit,
  LockingConditionListUnit,
  MapUnit,
  OversizedIRJListUnit,
  PowerPanelListUnit,
  TimeCalculatorUnit;

{ TWorkerPostFaceSet }

procedure TWorkerPostFaceSet.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fSpriteLineID := ReadAttributeInteger(Node, 'SpriteLineID');
end;

function TWorkerPostFaceSet.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'SpriteLineID', fSpriteLineID);
end;

function TWorkerPostFaceSet.WorkerFaceSprite(ToLeft, IsFemale: Boolean): TSimstraBitmap;
begin
  Result := SpriteConfig.WorkerFaceTileList[SpriteLineSize * SpriteLineID + IfThen(ToLeft, 1, 0) + IfThen(IsFemale, 2, 0)];
end;

{ TWorkerPostFaceSetList }

function TWorkerPostFaceSetList.GetItems(N: Integer): TWorkerPostFaceSet;
begin
  Result := inherited Items[N] as TWorkerPostFaceSet;
end;

{ TWorkerFaceSetList }

class function TWorkerFaceSetList.NeededItemsCount: Integer;
begin
  Result := StaticData.WorkerPostList.Count;
end;

{ TEra }

constructor TEra.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fWorkerFaceSetList := TWorkerFaceSetList.Create(nil);
  WorkerFaceSetList.AssignItemsFlaggedObjectList(StaticData.WorkerPostFaceSetList);
end;

destructor TEra.Destroy;
begin
  FreeAndNil(fWorkerFaceSetList);
  inherited Destroy;
end;

procedure TEra.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  ClassRegister.CheckAndLoadObject(WorkerFaceSetList, Node);
end;

function TEra.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WorkerFaceSetList.SaveToXML(XML, Result);
end;

{ TEraList }

function TEraList.GetItems(N: Integer): TEra;
begin
  Result := inherited Items[N] as TEra;
end;

{ TStartingPoint }

function TStartingPoint.DurationText: String;
var
  T: TDateTime;
begin
  T := StopDateTime - StartDateTime;
  if T < 1 then
  begin
    Result := WordCase1(HourOf(T), 'час', 6);
  end else
  begin
    Result := WordCase1(Round(T), 'сут', 1);
  end;
end;

procedure TStartingPoint.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fStartDateTime := ReadAttributeFloat(Node, 'StartDateTime');
  fStopDateTime := ReadAttributeFloat(Node, 'StopDateTime');
end;

function TStartingPoint.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeFloat(Result, 'StartDateTime', fStartDateTime);
  WriteAttributeFloat(Result, 'StopDateTime', fStopDateTime);
end;

procedure TStartingPoint.StartGame;
begin
  Game.Start(Self);
end;

function TStartingPoint.StringForList(const V: Integer; O: TFlaggedObject): String;
begin
  case V of
  1:
    begin
      Result := Format('%s - %s (%s)', [FormatDateTime('ddd dd mmm hh:mm', StartDateTime),
      FormatDateTime('ddd dd mmm hh:mm', StopDateTime), DurationText]);
    end;
  else
    begin
      Result := inherited StringForList(V, O);
    end;
  end;
end;

{ TStartingPointList }

function TStartingPointList.GetItems(N: Integer): TStartingPoint;
begin
  Result := inherited Items[N] as TStartingPoint;
end;

{ TTerritory }

constructor TTerritory.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fStartingPointList := TStartingPointList.Create(Self);
end;

function TTerritory.ColorForList(const V: Integer): TColor;
begin
  case V of
  0:
    begin
      Result := TerritoryDesignStateColor[Ord(TerritoryDesignState)];
    end;
  else
    begin
      Result := inherited ColorForList(V);
    end;
  end;
end;

procedure TTerritory.CreateDirectories;
begin
  if TerritoryDesignState > ttdsNotStarted then
  begin
    if not ForceDirectories(SimulationDirectoryName) then
    begin
      ShowMessageFmt('Отсутствует папка для симуляции %s', [Caption]);
    end;
    if not ForceDirectories(ScreenshotDirectoryName) then
    begin
      ShowMessageFmt('Отсутствует папка для снимков пульта для симуляции %s', [Caption]);
    end;
  end;
end;

destructor TTerritory.Destroy;
begin
  FreeAndNil(fStartingPointList);
  inherited Destroy;
end;

function TTerritory.DifficultySprite: TSimstraBitmap;
begin
  Result := SpriteConfig.DifficultyTileList[Ord(Difficulty)];
end;

class function TTerritory.DifficultySpriteBackColor: TColor;
begin
  Result := SpriteConfig.DifficultyTileList[0].GetPixel(0, 0).ToColor;;
end;

function TTerritory.DirectoryName(const S: String): String;
begin
  {$IFDEF MSWINDOWS}
  Result := Format('%s\%s\%s', [ExtractFilePath(Application.ExeName), S, Caption]);
  {$ENDIF}
  {$IFDEF UNIX}
  Result := Format('%s%s/%s', [ExtractFilePath(Application.ExeName), S, Caption]);
  {$ENDIF}
end;

function TTerritory.GetEra: TEra;
begin
  Result := StaticData.EraList[fEra];
end;

function TTerritory.GetOwner: TTerritoryList;
begin
  Result := inherited Owner as TTerritoryList;
end;

procedure TTerritory.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fTerritoryDesignState := TTerritoryDesignStates(ReadAttributeInteger(Node, 'TerritoryDesignState'));
  fDifficulty := TDifficulties(ReadAttributeInteger(Node, 'Difficulty'));
  fEra := ReadAttributeInteger(Node, 'Era', -1);
  fDescription := ReadAttributeString(Node, 'Description');
  ClassRegister.CheckAndLoadObject(StartingPointList, Node);
end;

function TTerritory.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'TerritoryDesignState', Ord(fTerritoryDesignState));
  WriteAttributeInteger(Result, 'Difficulty', Ord(fDifficulty));
  WriteAttributeInteger(Result, 'Era', fEra);
  WriteAttributeString(Result, 'Description', fDescription);
  StartingPointList.SaveToXML(XML, Result);
end;

function TTerritory.ScreenshotDirectoryName: String;
begin
  Result := DirectoryName(Owner.ScreenshotsDirectory);
end;

function TTerritory.SimulationDirectoryName: String;
begin
  Result := DirectoryName(Owner.SimulationsDirectory);
end;

{ TTerritoryList }

procedure TTerritoryList.AfterLoading;
var
  I: Integer;
begin
  inherited AfterLoading;
  for I := 0 to Pred(Count) do
  begin
    Items[I].CreateDirectories;
  end;
end;

function TTerritoryList.GetItems(N: Integer): TTerritory;
begin
  Result := inherited Items[N] as TTerritory;
end;

procedure TTerritoryList.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fSimulationsDirectory := ReadAttributeString(Node, 'SimulationsDirectory');
  fScreenShotsDirectory := ReadAttributeString(Node, 'ScreenShotsDirectory');
end;

function TTerritoryList.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'SimulationsDirectory', fSimulationsDirectory);
  WriteAttributeString(Result, 'ScreenShotsDirectory', fScreenShotsDirectory);
end;

{ TSignalDeviceStore }

constructor TSignalDeviceStore.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  SignalDeviceStore := Self;
  fSignalDeviceLightConfigList := TSignalDeviceLightConfigList.Create(nil);
  fSignalDeviceHeadList := TSignalDeviceHeadList.Create(nil);
  fSignalDeviceMastList := TSignalDeviceMastList.Create(nil);
  fSignalDeviceConfigList := TSignalDeviceConfigList.Create(nil);
  fRouteIndicatorAspectList := TRouteIndicatorAspectList.Create(nil);
end;

destructor TSignalDeviceStore.Destroy;
begin
  FreeAndNil(fRouteIndicatorAspectList);
  FreeAndNil(fSignalDeviceConfigList);
  FreeAndNil(fSignalDeviceMastList);
  FreeAndNil(fSignalDeviceHeadList);
  FreeAndNil(fSignalDeviceLightConfigList);
  SignalDeviceStore := nil;
  inherited Destroy;
end;

procedure TSignalDeviceStore.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  ClassRegister.CheckAndLoadObject(SignalDeviceLightConfigList, Node);
  ClassRegister.CheckAndLoadObject(SignalDeviceHeadList, Node);
  ClassRegister.CheckAndLoadObject(SignalDeviceMastList, Node);
  ClassRegister.CheckAndLoadObject(SignalDeviceConfigList, Node);
  ClassRegister.CheckAndLoadObject(RouteIndicatorAspectList, Node);
end;

function TSignalDeviceStore.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  SignalDeviceLightConfigList.SaveToXML(XML, Result);
  SignalDeviceHeadList.SaveToXML(XML, Result);
  SignalDeviceMastList.SaveToXML(XML, Result);
  SignalDeviceConfigList.SaveToXML(XML, Result);
  RouteIndicatorAspectList.SaveToXML(XML, Result);
end;

{ TVehicleStore }

constructor TVehicleStore.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  VehicleStore := Self;
  fVehicleClassList := TVehicleClassList.Create(nil);
  fSpeedPullCurveList := TSpeedPullCurveList.Create(nil);
end;

destructor TVehicleStore.Destroy;
begin
  FreeAndNil(fSpeedPullCurveList);
  FreeAndNil(fVehicleClassList);
  VehicleStore := nil;
  inherited Destroy;
end;

procedure TVehicleStore.LoadFromXml(Node: TDOMNode);
begin
  Inherited LoadFromXml(Node);
  //ClassRegister.CheckAndLoadObject(VehicleClassList, Node);
  //ClassRegister.CheckAndLoadObject(SpeedPullCurveList, Node);
end;

function TVehicleStore.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  VehicleClassList.SaveToXML(XML, Result);
  SpeedPullCurveList.SaveToXML(XML, Result);
end;

{ TCHMHelpConfig }

procedure TCHMHelpConfig.AfterLoading;
begin
  with MainForm do
  begin
    CHMHelpDatabase.Filename := DataBaseName;
    LHelpConnector.LHelpPath := LHelpPath;
    CHMHelpDatabase.RegisterSelf;
    LHelpConnector.RegisterSelf;
  end;
  CreateLCLHelpSystem;
end;

procedure TCHMHelpConfig.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fDataBaseName := ReadAttributeString(Node, 'DataBaseName');
  fLHelpPath := ReadAttributeString(Node, 'LHelpPath');
end;

function TCHMHelpConfig.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'DataBaseName', fDataBaseName);
  WriteAttributeString(Result, 'LHelpPath', fLHelpPath);
end;

{ TObjectListBoxConfig }

constructor TObjectListBoxConfig.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fFont := TFont.Create;
end;

procedure TObjectListBoxConfig.AfterLoading;
begin
  with Font do
  begin
    Name := Caption;
    Color := clVisInformGreen;
    Height := Self.Height;
    Style := [fsBold];
  end;
  if Screen.Fonts.IndexOf(Caption) = -1 then
  begin
    Application.MessageBox(PChar(Format('В системе не найден шрифт %s, необходимый для отображения списков объектов!',
    [Caption])), 'Предупреждение', MB_OK or MB_ICONWARNING);
  end else
  begin
    if not Font.IsMonoSpace then
    begin
      Application.MessageBox(PChar(Format('Шрифт %s, необходимый для отображения списков объектов, не является моноширинным!',
      [Caption])), 'Предупреждение', MB_OK or MB_ICONWARNING);
    end;
  end;
end;

destructor TObjectListBoxConfig.Destroy;
begin
  FreeAndNil(fFont);
  inherited Destroy;
end;

procedure TObjectListBoxConfig.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fHeight := ReadAttributeInteger(Node, 'Height');
end;

function TObjectListBoxConfig.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'Height', fHeight);
end;

{ TShowCaseConfig }

procedure TShowCaseConfig.AfterLoading;
begin
  with MainForm.RS232Port do
  begin
    BaudRate := Self.BaudRate;
    ByteSize := Self.ByteSize;
    Device := Caption;
    Parity := Self.Parity;
    StopBits := Self.StopBits;
  end;
end;

procedure TShowCaseConfig.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fBaudRate := TRS232EnumBaudRate(ReadAttributeInteger(Node, 'BaudRate'));
  fByteSize := TRS232EnumByteSize(ReadAttributeInteger(Node, 'ByteSize'));
  fParity := TRS232EnumParity(ReadAttributeInteger(Node, 'Parity'));
  fStopBits := TRS232EnumStopBits(ReadAttributeInteger(Node, 'StopBits'));
end;

function TShowCaseConfig.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'BaudRate', Ord(fBaudRate));
  WriteAttributeInteger(Result, 'ByteSize', Ord(fByteSize));
  WriteAttributeInteger(Result, 'Parity', Ord(fParity));
  WriteAttributeInteger(Result, 'StopBits', Ord(fStopBits));
end;

{ TObjectWithProgramBuild }

procedure TObjectWithProgramBuild.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fProgramBuild := ReadAttributeString(Node, 'ProgramBuild');
end;

function TObjectWithProgramBuild.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'ProgramBuild', fProgramBuild);
end;

{ TStaticData }

constructor TStaticData.Create(O: TFlaggedObject);
begin
  Inherited Create(O);
  StaticData := Self;
  fCHMHelpConfig := TCHMHelpConfig.Create(nil);
  fObjectListBoxConfig := TObjectListBoxConfig.Create(nil);
  fShowCaseConfig := TShowCaseConfig.Create(nil);
  fSoundProvider := TSoundProvider.Create(nil);
  fSimstraBitmapProvider := TSimstraBitmapProvider.Create(nil);
  fTiledSimstraBitmapProvider := TTiledSimstraBitmapProvider.Create(nil);
  fSpriteConfig := TSpriteConfig.Create(nil);
  fWorkerPostList := TWorkerPostList.Create(nil);
  fWorkerPostFaceSetList := TWorkerPostFaceSetList.Create(nil);
  fEraList := TEraList.Create(nil);
  fTerritoryList := TTerritoryList.Create(nil);
  fSwitchGeometryList := TSwitchGeometryList.Create(nil);
  fSpeedDataList := TSpeedDataList.Create(nil);
  fTrackRoleList := TTrackRoleList.Create(nil);
  fPlatformTypeList := TPlatformTypeList.Create(nil);
  fFlasherRelayList := TFlasherRelayList.Create(nil);
  fCellHintList := TCellHintList.Create(nil);
  fRelayHandleConfigList := TRelayHandleConfigList.Create(nil);
  fAmmeterConfigList := TAmmeterConfigList.Create(nil);
  fCounterConfigList := TCounterConfigList.Create(nil);
  fClickSoundConfigList := TClickSoundConfigList.Create(nil);
  fAggregativeCargoGroupList := TAggregativeCargoGroupList.Create(nil);
  fCargoGroup2List := TCargoGroup2List.Create(nil);
  fCargoGroup3List := TCargoGroup3List.Create(nil);
  fDangerousGroupList := TDangerousGroupList.Create(nil);
  fEmptyCargoList := TEmptyCargoList.Create(nil);
  fSignalDeviceStore := TSignalDeviceStore.Create(nil);
  fVehicleStore := TVehicleStore.Create(nil);
end;

procedure TStaticData.AfterLoading;
begin
  inherited AfterLoading;
  if StrToInt(ProgramBuild) <> MainForm.ProgramVersion.Build then
  begin
    SetState(sdInvalidVersion);
  end;
end;

destructor TStaticData.Destroy;
begin
  FreeAndNil(fVehicleStore);
  FreeAndNil(fSignalDeviceStore);
  FreeAndNil(fEmptyCargoList);
  FreeAndNil(fDangerousGroupList);
  FreeAndNil(fAggregativeCargoGroupList);
  FreeAndNil(fCargoGroup3List);
  FreeAndNil(fCargoGroup2List);
  FreeAndNil(fClickSoundConfigList);
  FreeAndNil(fCounterConfigList);
  FreeAndNil(fAmmeterConfigList);
  FreeAndNil(fRelayHandleConfigList);
  FreeAndNil(fCellHintList);
  FreeAndNil(fFlasherRelayList);
  FreeAndNil(fPlatformTypeList);
  FreeAndNil(fTrackRoleList);
  FreeAndNil(fSpeedDataList);
  FreeAndNil(fSwitchGeometryList);
  FreeAndNil(fTerritoryList);
  FreeAndNil(fEraList);
  FreeAndNil(fWorkerPostFaceSetList);
  FreeAndNil(fWorkerPostList);
  FreeAndNil(fSpriteConfig);
  FreeAndNil(fTiledSimstraBitmapProvider);
  FreeAndNil(fSimstraBitmapProvider);
  FreeAndNil(fSoundProvider);
  FreeAndNil(fShowCaseConfig);
  FreeAndNil(fObjectListBoxConfig);
  FreeAndNil(fCHMHelpConfig);
  StaticData := nil;
  inherited Destroy;
end;

procedure TStaticData.LoadFromXml(Node: TDOMNode);
begin
  Inherited LoadFromXml(Node);
  ClassRegister.CheckAndLoadObject(CHMHelpConfig, Node);
  ClassRegister.CheckAndLoadObject(ObjectListBoxConfig, Node);
  ClassRegister.CheckAndLoadObject(ShowCaseConfig, Node);
  ClassRegister.CheckAndLoadObject(SoundProvider, Node);
  ClassRegister.CheckAndLoadObject(SimstraBitmapProvider, Node);
  ClassRegister.CheckAndLoadObject(TiledSimstraBitmapProvider, Node);
  ClassRegister.CheckAndLoadObject(SpriteConfig, Node);
  ClassRegister.CheckAndLoadObject(WorkerPostList, Node);
  ClassRegister.CheckAndLoadObject(WorkerPostFaceSetList, Node);
  ClassRegister.CheckAndLoadObject(EraList, Node);
  ClassRegister.CheckAndLoadObject(TerritoryList, Node);
  ClassRegister.CheckAndLoadObject(SwitchGeometryList, Node);
  ClassRegister.CheckAndLoadObject(SpeedDataList, Node);
  ClassRegister.CheckAndLoadObject(TrackRoleList, Node);
  ClassRegister.CheckAndLoadObject(PlatformTypeList, Node);
  ClassRegister.CheckAndLoadObject(FlasherRelayList, Node);
  ClassRegister.CheckAndLoadObject(CellHintList, Node);
  ClassRegister.CheckAndLoadObject(RelayHandleConfigList, Node);
  ClassRegister.CheckAndLoadObject(AmmeterConfigList, Node);
  ClassRegister.CheckAndLoadObject(CounterConfigList, Node);
  ClassRegister.CheckAndLoadObject(ClickSoundConfigList, Node);
  ClassRegister.CheckAndLoadObject(AggregativeCargoGroupList, Node);
  ClassRegister.CheckAndLoadObject(CargoGroup2List, Node);
  ClassRegister.CheckAndLoadObject(CargoGroup3List, Node);
  ClassRegister.CheckAndLoadObject(DangerousGroupList, Node);
  ClassRegister.CheckAndLoadObject(EmptyCargoList, Node);
  ClassRegister.CheckAndLoadObject(SignalDeviceStore, Node);
  ClassRegister.CheckAndLoadObject(VehicleStore, Node);
end;

function TStaticData.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXml(XML, Node);
  CHMHelpConfig.SaveToXML(XML, Result);
  ObjectListBoxConfig.SaveToXML(XML, Result);
  ShowCaseConfig.SaveToXML(XML, Result);
  SoundProvider.SaveToXML(XML, Result);
  SimstraBitmapProvider.SaveToXML(XML, Result);
  TiledSimstraBitmapProvider.SaveToXML(XML, Result);
  SpriteConfig.SaveToXML(XML, Result);
  WorkerPostList.SaveToXML(XML, Result);
  WorkerPostFaceSetList.SaveToXML(XML, Result);
  EraList.SaveToXML(XML, Result);
  TerritoryList.SaveToXML(XML, Result);
  SwitchGeometryList.SaveToXML(XML, Result);
  SpeedDataList.SaveToXML(XML, Result);
  TrackRoleList.SaveToXML(XML, Result);
  PlatformTypeList.SaveToXML(XML, Result);
  FlasherRelayList.SaveToXML(XML, Result);
  CellHintList.SaveToXML(XML, Result);
  RelayHandleConfigList.SaveToXML(XML, Result);
  AmmeterConfigList.SaveToXML(XML, Result);
  CounterConfigList.SaveToXML(XML, Result);
  ClickSoundConfigList.SaveToXML(XML, Result);
  AggregativeCargoGroupList.SaveToXML(XML, Result);
  CargoGroup2List.SaveToXML(XML, Result);
  CargoGroup3List.SaveToXML(XML, Result);
  DangerousGroupList.SaveToXML(XML, Result);
  EmptyCargoList.SaveToXML(XML, Result);
  SignalDeviceStore.SaveToXML(XML, Result);
  VehicleStore.SaveToXML(XML, Result);
end;

{ TViolation }

procedure TViolation.FillData(const S: String);
begin
  Caption := S;
  fDateTime := Environment.CurrentDateTime;
  fFrame := Environment.FrameCounter;
end;

procedure TViolation.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fDateTime := ReadAttributeFloat(Node, 'DateTime');
  fFrame := ReadAttributeInt64(Node, 'Frame');
end;

function TViolation.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXml(XML, Node);
  WriteAttributeFloat(Result, 'DateTime', fDateTime);
  WriteAttributeInt64(Result, 'Frame', fFrame);
end;

function TViolation.StringForList(const V: Integer; O: TFlaggedObject): String;
begin
  Result := '';
  case V of
  0:
    begin
      Result := Format('%6d %s %s', [ID + 1, FormatDateTime('dd.mm.hh mm:ss', DateTime), Caption]);
    end;
  end;
end;

{ TViolationList }

procedure TViolationList.AddViolation(const S: String);
var
  V: TViolation;
begin
  V := TViolation.Create(nil);
  V.FillData(S);
  AddFlaggedObject(V, True);
{  if Assigned(ViolationsDialogForm) then
  begin
    ViolationsDialogForm.FillList;
  end;
  MainForm.BottomStatusBar.Panels[1].Text := ViolationsCountText;}
end;

procedure TViolationList.AddViolationFmt(const Msg: String; const Args: array of const);
begin
  AddViolation(Format(Msg, Args));
end;

{function TViolationList.EmptyListString(const V: Integer): String;
const
  A: array [0..0] of String = (
  'Нет нарушений безопасности движения поездов');
begin
  Result := A[V];
end;}

function TViolationList.GetItems(N: Integer): TViolation;
begin
  Result := inherited Items[N] as TViolation;
end;

class function TViolationList.ListLimit: Integer;
begin
  Result := 10000;
end;

function TViolationList.ViolationsCountText: String;
begin
  Result := Format('Нарушений БДП: %d', [Count]);
end;

{ TCodeDisk }

function TCodeDisk.LastBit: Boolean;
begin
  Result := GetStateOr(cdLowestBit);
end;

procedure TCodeDisk.Run;
begin
  FlagsROR(GetStateOr(cdLowestBit));
end;

{ TCodeTransmitter }

function TCodeTransmitter.CodeIs(Mask, F: Int64): TCabCodes;
var
  I: Integer;
begin
  Result := ccOff;
  if F <> 0 then
  begin
    for I := 0 to Pred(Count) do
    begin
      if (Items[I].Flags and Mask) = (F and Mask) then
      begin
        Result := TCabCodes(I + 1);
        Break;
      end;
    end;
  end;
end;

function TCodeTransmitter.GetItems(N: Integer): TCodeDisk;
begin
  Result := inherited Items[N] as TCodeDisk;
end;

function TCodeTransmitter.LastBit(C: TCabCodes): Boolean;
begin
  Result := False;
  if C in [ccGreen, ccYellow, ccYellowRed] then
  begin
    Result := Items[Ord(C) - 1].LastBit;
  end;
end;

procedure TCodeTransmitter.Run;
begin
  if Environment.GetStateOr(enEvenFrame) then
  begin
    inherited Run;
  end;
end;

{ TAstronomy }

procedure TAstronomy.AfterLoading;
begin
  CalculateDarkness;
end;

procedure TAstronomy.CalculateDarkness;
var
  X: Double;
begin
  X := Abs(Pi + SolarAzimuth - DegToRad(PultAzimuth));
  if X > Pi then
  begin
    X := Abs(X - 2 * Pi);
  end;
  fHorizonBGRAPixel := SpriteConfig.HorizonBGRAPixel(RadToDeg(X), RadToDeg(Pi / 2 - SolarAltitude));
  fPultDarknessBGRAPixel := HorizonBGRAPixel;
  with PultDarknessBGRAPixel do
  begin
    Intensity := Round(Intensity / 2);
    Lightness := Round(Lightness / 2);
    Alpha := 191;
  end;
end;

procedure TAstronomy.CalculateEquationOfTime;
var
  Delta: Integer;
  Lambda, Omega, Alpha, Beta, Gamma: Double;
begin
  Delta := DayOfTheYear(Environment.CurrentDateTime) - 1;
  Lambda := 23.4406 * Pi / 180;
  Omega := 2 * Pi / 365.2564;
  Alpha := Omega * ((Delta + 10) mod 365);
  Beta := Alpha + 0.03340560188317 * Sin(Omega * ((Delta - 2) mod 365));
  Gamma := (Alpha - Arctan(Tan(Beta) / Cos(Lambda))) / Pi;
  fEquationOfTime := 720 * (Gamma - Round(Gamma));
end;

procedure TAstronomy.CalculateSolarPosition;
var
  CD: TDateTime;
  Month12, Year12, MD: Integer;
  T0, S0, UT, NSecS, SG, ST, M, L0, L, X, Y, Eps, Y1, Z1, RA, Decl, Th: Double;
begin
  CD := Environment.CurrentDateTime;
  Month12 := MonthOf(CD);
  Year12 := YearOf(CD);
  if Month12 < 3 then
  begin
    Inc(Month12, 12);
    Dec(Year12);
  end;
  MD := 365 * Year12 - 679004 + (Year12 div 400) - (Year12 div 100) + (Year12 div 4) +
    ((306001 * (Month12 + 1)) div 10000) + DayOf(CD);
  T0 := (MD - 51544.5) / 36525;
  S0 := 24110.54841 + 8640184.812 * T0 + 0.093104 * Sqr(T0) + 0.0000062 * IntPower(T0, 3);
  UT := ((HourOf(CD) + 24 - GMT) mod 24) + MinuteOf(CD) / 60 + SecondOf(CD) / 3600;
  NSecS := UT * 3600 * 366.2422 / 365.2422;
  SG := (S0 + NSecS) / 240; { /3600 * 15; }
  ST := DegToRad(SG + Longitude); { в радианах! }
  M := DegToRad(357.528 + 35999.05 * T0 + 0.04107 * UT); { в радианах! }
  L0 := DegToRad(280.46 + 36000.772 * T0 + 0.04107 * UT); { в радианах! }
  L := L0 + DegToRad((1.915 - 0.0048 * T0) * Sin(M) + 0.02 * Sin(2 * M)); { в радианах! }
  X := Cos(L);
  Y := Sin(L);
  Eps := DegToRad(23.439281);
  Y1 := Y * Cos(Eps);
  Z1 := Y * Sin(Eps);
  RA := ArcTan2(Y1, X);
  Decl := ArcTan(Z1 / Hypot(X, Y1));
  Th := ST - RA;
  fSolarAltitude := Pi / 2 - ArcCos(Sin(DegToRad(Latitude)) * Sin(Decl) + Cos(DegToRad(Latitude)) * Cos(Decl) * Cos(Th));
  fSolarAzimuth := ArcTan2(Sin(Th) * Cos(Decl) * Cos(DegToRad(Latitude)),
  Sin(SolarAltitude) * Sin(DegToRad(Latitude)) - Sin(Decl)); // 0 - юг!
end;

function TAstronomy.DayLight: Boolean;
begin
  Result := SolarAltitude > -0.02; // Сначала переделать картинку
end;

procedure TAstronomy.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fLatitude := ReadAttributeFloat(Node, 'Latitude');
  fLongitude := ReadAttributeFloat(Node, 'Longitude');
  fGMT := ReadAttributeInteger(Node, 'GMT');
  fPultAzimuth := ReadAttributeInteger(Node, 'PultAzimuth');
  fEquationOfTime := ReadAttributeFloat(Node, 'EquationOfTime');
  fSolarAzimuth := ReadAttributeFloat(Node, 'SolarAzimuth');
  fSolarAltitude := ReadAttributeFloat(Node, 'SolarAltitude');
end;

procedure TAstronomy.Run;
begin
  if Environment.GetStateOr(enDateChanged) then
  begin
    CalculateEquationOfTime;
  end;
  CalculateSolarPosition;
  CalculateDarkness;
end;

function TAstronomy.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeFloat(Result, 'Latitude', fLatitude);
  WriteAttributeFloat(Result, 'Longitude', fLongitude);
  WriteAttributeInteger(Result, 'GMT', fGMT);
  WriteAttributeInteger(Result, 'PultAzimuth', fPultAzimuth);
  WriteAttributeFloat(Result, 'EquationOfTime', fEquationOfTime);
  WriteAttributeFloat(Result, 'SolarAzimuth', fSolarAzimuth);
  WriteAttributeFloat(Result, 'SolarAltitude', fSolarAltitude);
end;

procedure TAstronomy.StartGame;
begin
  CalculateEquationOfTime;
  CalculateSolarPosition;
  CalculateDarkness;
end;

{ TRoomSpeakerSample }

function TRoomSpeakerSample.Came: Boolean;
begin
  Result := (TimeOf(Environment.CurrentDateTime) > StartTime);
end;

procedure TRoomSpeakerSample.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fBufferID := ReadAttributeInteger(Node, 'BufferID');
  fStartTime := ReadAttributeFloat(Node, 'StartTime', 0);
end;

function TRoomSpeakerSample.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'BufferID', fBufferID);
  WriteAttributeFloat(Result, 'StartTime', fStartTime);
end;

{ TRoomSpeakerSampleList }

function TRoomSpeakerSampleList.GetItems(N: Integer): TRoomSpeakerSample;
begin
  Result := inherited Items[N] as TRoomSpeakerSample;
end;

function TRoomSpeakerSampleList.NextSample: Integer;
begin
  Result := -1;
  repeat
    Inc(Result);
  until (Result < Count) and not Items[Result].Came;
end;

{ TRoomSpeaker }

constructor TRoomSpeaker.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fRoomSpeakerSampleList := TRoomSpeakerSampleList.Create(nil);
end;

procedure TRoomSpeaker.AfterLoading;
begin
  fOpenALSource := SoundProvider.CreateOpenALSource(RoomSpeakerSampleList.NextSample);
  OpenALSource.SetPosition(Coordinate);
end;

destructor TRoomSpeaker.Destroy;
begin
  SoundProvider.FreeOpenALSource(OpenALSource);
  FreeAndNil(fRoomSpeakerSampleList);
  inherited Destroy;
end;

function TRoomSpeaker.GetRoomSpeakerSample: TRoomSpeakerSample;
begin
  Result := RoomSpeakerSampleList[fNextSample];
end;

procedure TRoomSpeaker.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fNextSample := ReadAttributeInteger(Node, 'NextSample');
  ClassRegister.CheckAndLoadObject(RoomSpeakerSampleList, Node);
end;

procedure TRoomSpeaker.Run;
var
  N: TRoomSpeakerSample;
begin
  N := NextSample;
  if N.Came then
  begin
    OpenALSource.SetBufferByID(N.BufferID);
    OpenALSource.Play;
    RotateInc(fNextSample, 0, Pred(RoomSpeakerSampleList.Count));
  end;
end;

function TRoomSpeaker.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'NextSample', fNextSample);
  RoomSpeakerSampleList.SaveToXML(XML, Result);
end;

procedure TRoomSpeaker.StartGame;
begin
  fNextSample := RoomSpeakerSampleList.NextSample;
end;

{ TEnvironment }

constructor TEnvironment.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  Environment := Self;
  fRoomSpeaker := TRoomSpeaker.Create(nil);
  fAstronomy := TAstronomy.Create(nil);
  fCodeTransmitter := TCodeTransmitter.Create(nil);
  fInventoryStorageList := TInventoryStorageList.Create(nil);
  GameTimeButtonEnabled(True);
end;

procedure TEnvironment.ActualiseList(List: TStrings);
begin
  with List do
  begin
    Clear;
    Add(Format('Актуальность на %s', [TimeStringLong]));
  end;
end;

procedure TEnvironment.AfterLoading;
begin
  inherited AfterLoading;
  UpdateLastAction;
end;

function TEnvironment.AutoPause: Boolean;
begin
  Result := (AutoPauseInterval > 0) and Came(AutoPauseDateTime);
end;

class function TEnvironment.BrakingShoeFritcionCoefficient: Double;
begin
  Result := 0.17;
end;

function TEnvironment.Came(D: TDateTime): Boolean;
begin
  Result := (D > 0) and (D < CurrentDateTime); // Не InRange!
end;

function TEnvironment.DateTimeStringLong: String;
begin
  Result := FormatDateTime(TMLongDateTimeFormat, CurrentDateTime);
end;

function TEnvironment.DateTimeStringLongZzz: String;
begin
  Result := FormatDateTime(TMLongDateTimeFormatZzz, CurrentDateTime);
end;

destructor TEnvironment.Destroy;
begin
  GameTimeButtonEnabled(False);
  FreeAndNil(fInventoryStorageList);
  FreeAndNil(fAstronomy);
  FreeAndNil(fCodeTransmitter);
  FreeAndNil(fRoomSpeaker);
  Environment := nil;
  inherited Destroy;
end;

function TEnvironment.FrameCounterMod(M: Integer): Boolean;
begin
  Result := ((FrameCounter mod M) = 0);
end;

procedure TEnvironment.GameTimeButtonEnabled(B: Boolean);
begin
  if Assigned(TimeCalculatorForm) then
  begin
    TimeCalculatorForm.GameTimeButton.Enabled := B;
  end;
end;

procedure TEnvironment.IncFrameCounter;
begin
  Inc(fFrameCounter);
  InverseState(enEvenFrame);
end;

procedure TEnvironment.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fFrameCounter := ReadAttributeInteger(Node, 'FrameCounter');
  fCurrentDateTime := ReadAttributeFloat(Node, 'CurrentDateTime');
  fConsistLengthNominalUnit := ReadAttributeFloat(Node, 'ConsistLengthNominalUnit');
  fAutoPauseInterval := ReadAttributeInteger(Node, 'AutoPauseInterval');
  fMapUpdateMod := ReadAttributeInteger(Node, 'MapUpdateMod');
  ClassRegister.CheckAndLoadObject(RoomSpeaker, Node);
  ClassRegister.CheckAndLoadObject(Astronomy, Node);
  ClassRegister.CheckAndLoadObject(CodeTransmitter, Node);
  ClassRegister.CheckAndLoadObject(InventoryStorageList, Node);
end;

class function TEnvironment.MeterGenitiveCase(N: SmallInt): String;
begin
  Result := WordCase1(N, 'метр', 6);
end;

class function TEnvironment.MinuteGenitiveCase(N: SmallInt): String;
begin
  Result := WordCase1(N, 'минут', 2);
end;

function TEnvironment.RandomTimeIntervalInMinutes(AMin, AMax: Integer): TDateTime;
begin
  Result := IncMinute(CurrentDateTime, RandomRange(AMin, AMax));
end;

function TEnvironment.RandomTimeIntervalInSeconds(AMin, AMax: Integer): TDateTime;
begin
  Result := IncSecond(CurrentDateTime, RandomRange(AMin, AMax));
end;

procedure TEnvironment.Run;
var
  R, NowDateTime, OldDateTime: TDateTime;
begin
  IncFrameCounter;
  OldDateTime := CurrentDateTime;
  NowDateTime := Now;
  R := EnsureRange(NowDateTime - PreviousDateTime, Interval050MSec, Interval100MSec);
  fCurrentDateTime := CurrentDateTime + R;
  fPreviousDateTime := NowDateTime;
  fDeltaDateTime := R * SecsPerDay; // В секундах
  IfThenState(DateOf(OldDateTime) <> DateOf(CurrentDateTime), enDateChanged);
  IfThenState(HourOf(OldDateTime) <> HourOf(CurrentDateTime), enHourChanged);
  IfThenState(MinuteOf(OldDateTime) <> MinuteOf(CurrentDateTime), enMinuteChanged);
  IfThenState(SecondOf(OldDateTime) <> SecondOf(CurrentDateTime), enSecondChanged);
  IfThenState((SecondOf(OldDateTime) div 5) <> (SecondOf(CurrentDateTime) div 5), enSecond5Changed);
  RoomSpeaker.Run;
  Astronomy.Run;
  CodeTransmitter.Run;
  //WriteLn(Format('%18.14f', [DeltaDateTime]));
end;

function TEnvironment.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'FrameCounter', fFrameCounter);
  WriteAttributeFloat(Result, 'CurrentDateTime', fCurrentDateTime);
  WriteAttributeFloat(Result, 'ConsistLengthNominalUnit', fConsistLengthNominalUnit);
  WriteAttributeInteger(Result, 'AutoPauseInterval', fAutoPauseInterval);
  WriteAttributeInteger(Result, 'MapUpdateMod', fMapUpdateMod);
  RoomSpeaker.SaveToXml(XML, Result);
  Astronomy.SaveToXml(XML, Result);
  CodeTransmitter.SaveToXml(XML, Result);
  InventoryStorageList.SaveToXML(XML, Result);
end;

function TEnvironment.SideText(B1, B2: Boolean): String;
begin
  Result := '';
  //Result := Format('%sо стороны %s', [IfThen(B2, 'С', 'с'), IfThen(B1, RightSideText, LeftSideText)]);
end;

procedure TEnvironment.StartGame;
begin
  fCurrentDateTime := Game.StartingPoint.StartDateTime;
  StartPause(True);
  RoomSpeaker.StartGame;
  Astronomy.StartGame;
end;

procedure TEnvironment.StartPause(PauseState: Boolean);
begin
  if PauseState <> Game.GetStateOr(gaPaused) then
  begin
    Game.IfThenState(PauseState, gaPaused);
    fPreviousDateTime := IfThen(PauseState, 0, Now);
    if not PauseState then
    begin
      UpdateLastAction;
    end;
    if Assigned(PowerPanelListForm) then
    begin
      PowerPanelListForm.RefreshPanel;
    end;
    if Assigned(InterlockingSealsForm) then
    begin
      InterlockingSealsForm.RefreshPanel;
    end;
  end;
end;

function TEnvironment.TimeIntervalInHours(N: Integer): TDateTime;
begin
  Result := IncHour(CurrentDateTime, N);
end;

function TEnvironment.TimeIntervalInMilliSeconds(N: Integer): TDateTime;
begin
  Result := IncMilliSecond(CurrentDateTime, N);
end;

function TEnvironment.TimeIntervalInMinutes(N: Double): TDateTime;
begin
  Result := CurrentDateTime + N / MinsPerDay;
end;

function TEnvironment.TimeIntervalInMinutes(N: Integer): TDateTime;
begin
  Result := IncMinute(CurrentDateTime, N);
end;

function TEnvironment.TimeIntervalInSeconds(N: Double): TDateTime;
begin
  Result := CurrentDateTime + N / SecsPerDay;
end;

function TEnvironment.TimeIntervalInSeconds(N: Integer): TDateTime;
begin
  Result := IncSecond(CurrentDateTime, N);
end;

function TEnvironment.TimePercentage(TimeStart, TimeEnd: TDateTime): Double;
begin
  Result := TimePercentage(TimeStart, TimeEnd, 1);
end;

function TEnvironment.TimePercentage(TimeStart, TimeEnd: TDateTime; Value: Integer): Double;
begin
  Result := Min(StraightLineInterpolation(TimeStart, 0, TimeEnd, Value, CurrentDateTime), Value);
end;

function TEnvironment.TimeStringLong: String;
begin
  Result := FormatDateTime(TMLongTimeFormat, CurrentDateTime);
end;

class function TEnvironment.TimeStringShort(D: TDateTime): String;
begin
  Result := FormatDateTime(TMShortTimeFormat, D);
end;

function TEnvironment.TimeStringShort: String;
begin
  Result := TimeStringShort(CurrentDateTime);
end;

procedure TEnvironment.UpdateForms;
begin
  if FrameCounterMod(5) then
  begin
    if Assigned(InterlockingSwitchListForm) then
    begin
      InterlockingSwitchListForm.RefreshList;
    end;
    if Assigned(InterlockingSignalDeviceListForm) then
    begin
      InterlockingSignalDeviceListForm.RefreshList;
    end;
    if Assigned(InterlockingSectionListForm) then
    begin
      InterlockingSectionListForm.RefreshList;
    end;
    if Assigned(InterlockingCrossingListForm) then
    begin
      InterlockingCrossingListForm.RefreshList;
    end;
    if Assigned(OversizedIRJListForm) then
    begin
      OversizedIRJListForm.RefreshList;
    end;
    if Assigned(AutoReturnTimingDeviceListForm) then
    begin
      AutoReturnTimingDeviceListForm.RefreshList;
    end;
    if Assigned(LockingConditionListForm) then
    begin
      LockingConditionListForm.RefreshList;
    end;
  end;
  if FrameCounterMod(MapUpdateMod) then
  begin
    if Assigned(MapForm) then
    begin
      MapForm.DrawMap;
    end;
  end;
end;

procedure TEnvironment.UpdateLastAction;
begin
  fAutoPauseDateTime := TimeIntervalInMinutes(AutoPauseInterval);
end;

{ TSafetyOffice }

constructor TSafetyOffice.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  SafetyOffice := Self;
  fViolationList := TViolationList.Create(nil);
  fSwitchReportList := TSwitchReportList.Create(nil);
end;

destructor TSafetyOffice.Destroy;
begin
  FreeAndNil(fSwitchReportList);
  FreeAndNil(fViolationList);
  SafetyOffice := nil;
  inherited Destroy;
end;

procedure TSafetyOffice.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  ClassRegister.CheckAndLoadObject(ViolationList, Node);
  ClassRegister.CheckAndLoadObject(SwitchReportList, Node);
end;

function TSafetyOffice.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  ViolationList.SaveToXML(XML, Result);
  SwitchReportList.SaveToXML(XML, Result);
end;

{ TCommunicator }

procedure TCommunicator.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fLastMessageText := ReadAttributeString(Node, 'LastMessageText');
  fMaxLines := ReadAttributeInteger(Node, 'MaxLines');
end;

function TCommunicator.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'LastMessageText', fLastMessageText);
  WriteAttributeInteger(Result, 'MaxLines', fMaxLines);
end;

{procedure TCommunicator.Say(S: String; M: TLastMessage);
begin
  if UTF8Length(S) > 124 then
  begin
    S := Format('%s...', [UTF8Copy(S, 1, 124)]);
  end;
  fLastMessageText := S;
  LastMessage := M;
//  MainForm.BottomStatusBar.Panels[0].Text := S;
end;}

{procedure TCommunicator.SayToDialog(W: TWorker; const S: String; L: TLastMessage);
begin
  if S <> '' then
  begin
    case L of
    lmSelector:
      begin
        if W.GetStateOr(woPowerPanelDCOff) then
        begin
          Exit;
        end;
//        MainForm.CommunicationsDialogForms[0].Say(W, S);
      end;
    lmTrainRadio:
      begin
//        MainForm.CommunicationsDialogForms[1].Say(W, S);
      end;
    lmShuntingRadio:
      begin
//        MainForm.CommunicationsDialogForms[2].Say(W, S);
      end;
    lmFaceToFace:
      begin
//        MainForm.CommunicationsDialogForms[3].Say(W, S);
      end;
    lmLoudSpeaking:
      begin
//        MainForm.CommunicationsDialogForms[4].Say(W, S);
      end;
    end;
    Say(Format('%s %s: %s', [Environment.TimeStringLong, W.PostAndNameShort, S]), L);
  end;
end;}

{ TColoredNoteBook }

constructor TColoredNoteBook.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fColorList := TColorList.Create(nil);
end;

procedure TColoredNoteBook.AfterLoading;
begin
  inherited AfterLoading;
  if Caption = '' then
  begin
    Caption := UTF8StringOfChar(#32, ColorList.Count);
  end;
end;

destructor TColoredNoteBook.Destroy;
begin
  FreeAndNil(fColorList);
  inherited Destroy;
end;

procedure TColoredNoteBook.FromForm;
begin
  if Assigned(ColoredNoteBookForm) then
  begin
    ColoredNoteBookForm.ToObject(Self);
  end;
end;

procedure TColoredNoteBook.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fNewColorIndex := ReadAttributeInteger(Node, 'NewColorIndex');
  fCursorPosition := ReadAttributeInteger(Node, 'CursorPosition');
  ClassRegister.CheckAndLoadObject(ColorList, Node);
end;

function TColoredNoteBook.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'NewColorIndex', fNewColorIndex);
  WriteAttributeInteger(Result, 'CursorPosition', fCursorPosition);
  ColorList.SaveToXML(XML, Result);
end;

{ TGame }

constructor TGame.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  Game := Self;
  fEnvironment := TEnvironment.Create(nil);
  fSafetyOffice := TSafetyOffice.Create(nil);
  fTrackLayout := TTrackLayout.Create(nil);
  fCargoModel := TCargoModel.Create(nil);
  fMainModel := TMainModel.Create(nil);
  //fTaskList := TTaskList.Create;
  fTimeTable := TTimeTable.Create(nil);
  fMap := TMap.Create(nil);
  fCommunicator := TCommunicator.Create(nil);
  fColoredNoteBook := TColoredNoteBook.Create(nil);
  fPult := TPult.Create(nil);
end;

procedure TGame.AfterGameLoading;
begin
  MainModel.AfterGameLoading;
end;

procedure TGame.AfterLoading;
begin
  SetState(gaRecreatePultSprites);
end;

destructor TGame.Destroy;
begin
  FreeAndNil(fPult);
  FreeAndNil(fColoredNoteBook);
  FreeAndNil(fCommunicator);
  FreeAndNil(fMap);
  FreeAndNil(fTimeTable);
  //FreeAndNil(fTaskList);
  FreeAndNil(fTrackLayout);
  FreeAndNil(fMainModel);
  FreeAndNil(fCargoModel);
  FreeAndNil(fSafetyOffice);
  FreeAndNil(fEnvironment);
  Game := nil;
  inherited Destroy;
end;

function TGame.GameFileName: String;
begin
  {$IFDEF MSWINDOWS}
  Result := Format('.\%s\%s\%s.xml', [StaticData.TerritoryList.SimulationsDirectory, Territory.Caption,
  UTF8StringReplace(Environment.DateTimeStringLongZzz, ':', '', [rfReplaceAll])]);
  {$ENDIF}
  {$IFDEF UNIX}
  Result := Format('./%s/%s/%s.xml',[StaticData.TerritoryList.SimulationsDirectory, Territory.Caption,
  Environment.DateTimeStringLongZzz]);
  {$ENDIF}
end;

function TGame.GameOver: Boolean;
begin
  Result := Environment.Came(StartingPoint.StopDateTime);
end;

function TGame.GetTerritory: TTerritory;
begin
  Result := StaticData.TerritoryList[ID];
end;

function TGame.HasStartingPoint: Boolean;
begin
  Result := (fStartingPoint > -1);
end;

procedure TGame.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fStartingPoint := ReadAttributeInteger(Node, 'StartingPoint',  - 1);
  ClassRegister.CheckAndLoadObject(Environment, Node);
  ClassRegister.CheckAndLoadObject(SafetyOffice, Node);
  ClassRegister.CheckAndLoadObject(Map, Node);
  ClassRegister.CheckAndLoadObject(TrackLayout, Node);
  ClassRegister.CheckAndLoadObject(CargoModel, Node);
  ClassRegister.CheckAndLoadObject(MainModel, Node);
  //ClassRegister.CheckAndLoadObject(TaskList, Node);
  //ClassRegister.CheckAndLoadObject(TimeTable, Node);
  //ClassRegister.CheckAndLoadObject(Communicator, Node);
  ClassRegister.CheckAndLoadObject(ColoredNoteBook, Node);
  ClassRegister.CheckAndLoadObject(Pult, Node);
end;

procedure TGame.Run;
begin
  if not TimerIsGray then
  begin
    if Environment.AutoPause then
    begin
      Environment.StartPause(True);
    end;
    if not GetStateOr(gaPaused) then
    begin
      ClearState(gaGameSaved);
      Environment.Run;
      MainModel.Run;
      Pult.Run;
      //TaskList.Run;
      Environment.UpdateForms;
    end;
  end;
end;

procedure TGame.SaveSimulation;
var
  XML: TXMLDocument;
  S: String;
  B: Boolean;
begin
  if not GetStateOr(gaGameSaved) then
  begin
    B := GetStateOr(gaPaused);
    ColoredNoteBook.FromForm;
    SetState(gaGameSaved or gaPaused);
    S := GameFileName;
    XML := TXMLDocument.Create;
    SaveToXML(XML, XML);
    WriteXMLFile(XML, S);
    XML.Free;
    Application.MessageBox(PChar(Format('Симуляция успешно сохранена в файл "%s"', [S])), 'Сообщение', MB_OK or MB_ICONASTERISK);
    ifThenState(B, gaPaused);
  end else
  begin
    Application.MessageBox(PChar('Игровое время не было запущено'), 'Предупреждение', MB_OK or MB_ICONWARNING);
  end;
end;

function TGame.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'StartingPoint', fStartingPoint);
  Environment.SaveToXml(XML, Result);
  SafetyOffice.SaveToXml(XML, Result);
  Map.SaveToXml(XML, Result);
  TrackLayout.SaveToXml(XML, Result);
  CargoModel.SaveToXml(XML, Result);
  MainModel.SaveToXml(XML, Result);
  //TaskList.SaveToXml(XML, Result);
  //TimeTable.SaveToXml(XML, Result);
  //Communicator.SaveToXml(XML, Result);
  ColoredNoteBook.SaveToXML(XML, Result);
  Pult.SaveToXml(XML, Result);
end;

function TGame.ScreenShotFileName: String;
begin
  {$IFDEF MSWINDOWS}
  Result := Format('.\%s\%s\%s.bmp', [StaticData.TerritoryList.ScreenShotsDirectory, Territory.Caption,
  UTF8StringReplace(Environment.DateTimeStringLongZzz, ':', '', [rfReplaceAll])]);
  {$ENDIF}
  {$IFDEF UNIX}
  Result := Format('./%s/%s/%s.bmp', [StaticData.TerritoryList.ScreenShotsDirectory, Territory.Caption,
  Environment.DateTimeStringLongZzz]);
  {$ENDIF}
end;

procedure TGame.Start(S: TStartingPoint);
begin
  fStartingPoint := S.ID;
  Environment.StartGame;
  //S.StartingActions.StartGame;
  MainModel.ClockList.StartGame;
  MainModel.Run;
end;

function TGame.StartingPoint: TStartingPoint;
begin
  Result := Territory.StartingPointList[fStartingPoint];
end;

function TGame.TimerColor: TColor;
begin
  Result := IfStateOr(gaPaused, clVisInformOrange, clVisInformGreen);
  if TimerIsGray then
  begin
    Result := clVisInformDarkGray;
  end;
end;

function TGame.TimerIsGray: Boolean;
begin
  Result := GetStateOr(gaActiveOnly) and not Application.Active;
end;

end.
