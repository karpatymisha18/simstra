////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль работы с задачами.                                                 //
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

unit TasksUnit;

interface

uses
  Classes, GameUnit, ConstantsUnit, MainModelUnit{,
  SelfClosingSimpleBasicDialogUnit,
  FlaggedObjectsListDialogUnit,
  CrankHandleSwitchingDialogUnit,
  DummySwitchDialogUnit,
  InterlockingRepairDialogUnit,
  OpenGateDialogUnit,
  PadlocksDialogUnit,
  ReverseAutoblockDialogUnit,
  SelectTrackDialogUnit,
  ShuntingStartDialogUnit,
  SimpleQuestionDialogUnit,
  SwitchDialogUnit,
  SwitchQuestionDialogUnit};

type
  TTaskClass = class of TTask;

  TDialogIdentifierObject = class;

  TDialogIdentifier = record
    DialogIdentifierObject: TDialogIdentifierObject;
    WorkerPosts: TByteSet;
    StealthByStep: SmallInt;
    TaskClass: TTaskClass;
//    TaskDialog: TSelfClosingSimpleBasicDialogFormClass;
    TaskCaption: String;
    HintText: String;
    TaskDialogText: String;
    TimeMin: Smallint;
    TimeMax: Smallint;
  end;

  TDialogIdentifierObject = class(TObject)
  private
    fIdentifier: SmallInt;
    function GetIdentifier: TDialogIdentifier;
    procedure SetIdentifier(N: SmallInt);
  public
    property ID: SmallInt read fIdentifier;
    property Identifier: TDialogIdentifier read GetIdentifier;
  end;

{ -- }

  TWorkerPost12Task = class(TPedestrainTask)
  private
    function Crossing: TCrossing;
    procedure SayFromNeighborStation(const S: String);
  end;

{ 2 }

  TChangeAbonentTask = class(TWorkTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ -- }

  TMainPowerPanelTask = class(TPedestrainTask)
  private
    function GetTaskPowerPanel: TPowerPanel;
    procedure GoToMainPowerPanel(S: String);
  protected
    property TaskPowerPanel: TPowerPanel read GetTaskPowerPanel;
  end;

{ 3 }

  TVentilationTask = class(TMainPowerPanelTask)
  private
    function GetTaskPowerPanel: TPowerPanelWithBattery;
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    property TaskPowerPanel: TPowerPanelWithBattery read GetTaskPowerPanel;
  end;

{ -- }

  TDieselTask = class(TMainPowerPanelTask)
  private
    function GetTaskPowerPanel: TPowerPanelWithDiesel;
  protected
    property TaskPowerPanel: TPowerPanelWithDiesel read GetTaskPowerPanel;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 4 }

  TDieselStartTask = class(TDieselTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 5 }

  TDieselStartReportTask = class(TDieselTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 6 }

  TDieselStopTask = class(TDieselTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 7 }

  TDieselRefillFuelTask = class(TDieselTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 8 }

  TRepairClockTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ -- }

  TTrackLineTask = class(TWorkTask)
  private
    function GetMyTrackLineEnd: TTrackLineEnd;
    function GetNeighbourTrackLineEnd: TTrackLineEnd;
    function GetTaskTrackLine: TTrackLine;
    function NeighbourStationName: String;
    function TrackName: String;
  protected
    property TaskTrackLine: TTrackLine read GetTaskTrackLine;
    property MyTrackLineEnd: TTrackLineEnd read GetMyTrackLineEnd;
    property NeighbourTrackLineEnd: TTrackLineEnd read GetNeighbourTrackLineEnd;
  end;

{ -- }

  TNeighbourStationTask = class(TTrackLineTask)
  private
    function GetWorker: TNeighbour;
    procedure SetWorker(const Value: TNeighbour);
  protected
    function DoStep: Boolean; override;
    property Worker: TNeighbour read GetWorker write SetWorker;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
    function TaskLabelCaption: String; override;
  end;

{ -- }

  TSemiAutoBlockTask = class(TNeighbourStationTask)
  private
    function GetMyTrackLineEnd: TSemiAutoblockLineEnd;
    function GetNeighbourTrackLineEnd: TSemiAutoblockLineEnd;
    procedure SayFreeStateText;
    property MyTrackLineEnd: TSemiAutoblockLineEnd read GetMyTrackLineEnd;
    property NeighbourTrackLineEnd: TSemiAutoblockLineEnd read GetNeighbourTrackLineEnd;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 9 }

  TAssentGivingTask = class(TSemiAutoBlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 10 }

  TAssentCancellationTask = class(TSemiAutoBlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 11 }

  TAssentUsingTask = class(TSemiAutoBlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 12 }

  TArrivalGivingTask = class(TSemiAutoBlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 13 }

  TCrossingBarrierOnTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 14 }

  TCrossingBarrierOffTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 15 }

  TCrossingCloseGateTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 16 }

  TCrossingOpenGateTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ -- }

  TSwitchWorkingTask = class(TPedestrainTask)
  private
{    function IsEPMTypeActual(T: TEPMTypes): Boolean; }
{    function IsEPMTypeActualText(T: TEPMTypes): String; }
  protected
    procedure AfterResultText; override;
    procedure BeforeDeleting; override;
    procedure GoToNearestSwitch(AMin, AMax: Integer);
    procedure LeaveSwitch;
    procedure FindNearestSwitch; virtual; abstract;
    function MaintainedSwitch: TSwitch;
    class function MaintainedSwitchID: SmallInt; virtual; abstract;
    function SayOrAdd: Boolean; override;
    function SearchNearestSwitchID: Integer;
    class function SwitchDataSize: SmallInt; virtual; abstract;
  public
    procedure FillObjectList(List: TStrings); override;
  end;

{ 17 }

  TCrankHandleSwitchingTask = class(TSwitchWorkingTask)
  private
    function HasAllPadlocks: Boolean;
    function HasAllPadlocksText: String;
    function List: String;
    function MaintainedSwitchState: TSwitchStates;
    function PadlocksOnSwitchesCount: SmallInt;
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    function DoStep: Boolean; override;
    procedure FindNearestSwitch; override;
    function FirstPhrase: String; override;
    class function MaintainedSwitchID: SmallInt; override;
    class function SwitchDataSize: SmallInt; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 18 }

  TGoToBaseTask = class(TPedestrainTask)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ -- }

  TSwitchWalkingTask = class(TSwitchWorkingTask)
  private
    function List: String;
  protected
    procedure FindNearestSwitch; override;
    class function MaintainedSwitchID: SmallInt; override;
    class function SwitchDataSize: SmallInt; override;
  end;

{ 19 }

  TCrankHandleCloseTask = class(TSwitchWalkingTask)
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 20 }

  TGoToSwitchTask = class(TPedestrainTask)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 21 }

  TGoToSignalDeviceTask = class(TPedestrainTask)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 22 }

  TGoToPostTask = class(TPedestrainTask)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 23 }

  TGiveCrankHandleTask = class(TWorkTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 24 }

  TReturnCrankHandleTask = class(TWorkTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 25 }

  TCrankHandlesSetSealsTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
  end;

{ -- }

  TPadlockTask = class(TWorkTask)
  protected
    function CurrentInventory: TInventoryStorage;
  end;

{ 26 }

  TGivePadlocksTask = class(TPadlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 27 }

  TReturnPadlocksTask = class(TPadlockTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 28 }

  TPadlockRemoveTask = class(TSwitchWalkingTask)
  private
    function HasAllPadlocks: Boolean;
    function HasAllPadlocksText: String;
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 29 }

  TLocalAreaOnTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 30 }

  TLocalAreaOffTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 31 }

  TDummySwitchOnTask = class(TWorkTask)
  protected
    procedure AnswerNo; override;
    function AnswerPhraseYes: String; override;
    procedure AnswerYes; override;
    procedure Call; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 32 }

  TDummySwitchOffTask = class(TWorkTask)
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    procedure Call; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 33 }

  TClampSetTask = class(TSwitchWalkingTask)
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 34 }

  TClampRemoveTask = class(TSwitchWalkingTask)
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 35* }

  TRedResetTask = class(TCrewTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 36 }

  TQuerySwitchStateTask = class(TSwitchWalkingTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ -- }

  TMainPowerPanelOnOffTask = class(TMainPowerPanelTask)
  protected
    procedure AfterResultText; override;
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 37 }

  TMainPowerPanelOffTask = class(TMainPowerPanelOnOffTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 38 }

  TMainPowerPanelOnTask = class(TMainPowerPanelOnOffTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ -- }

  TECTask = class(TPedestrainTask)
  protected
    function CanBreak: Boolean; override;
    function TaskEC: TEC; virtual;
  end;

{ -- }

  TFastECTask = class(TECTask)
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 39 }

  TFastIRTask = class(TFastECTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 40 }

  TFastCancellationTask = class(TFastECTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 41 }

  TSemiAutoblockRepairTask = class(TPedestrainTask)
  private
    function GetMyTrackLineEnd: TTrackLineEnd;
    function GetNeighbourTrackLineEnd: TTrackLineEnd;
    function GetTaskTrackLine: TTrackLine;
    function GetWorker: TPedestrain;
    function NeighbourStationName: String;
    procedure SetWorker(const Value: TPedestrain);
    function TrackName: String;
  protected
    procedure AnswerNo; override;
    function AnswerPhraseNo: String; override;
    function AnswerPhraseYes: String; override;
    procedure AnswerYes; override;
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    procedure Call; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
    property Worker: TPedestrain read GetWorker write SetWorker;
    property TaskTrackLine: TTrackLine read GetTaskTrackLine;
    property MyTrackLineEnd: TTrackLineEnd read GetMyTrackLineEnd;
    property NeighbourTrackLineEnd: TTrackLineEnd read GetNeighbourTrackLineEnd;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 42 }

  TQueryStationVoltageTask = class(TNeighbourStationTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 43 }

  TQuerySemiAutoblockStateTask = class(TSemiAutoBlockTask)
  protected
    function FirstPhrase: String; override;
  end;

{ -- }

  TAutoblockTask = class(TNeighbourStationTask)
  private
    function AuxiliaryModeText: String;
    function GetMyTrackLineEnd: TAutoblockLineEnd;
    function GetNeighbourTrackLineEnd: TAutoblockLineEnd;
    property MyTrackLineEnd: TAutoblockLineEnd read GetMyTrackLineEnd;
    property NeighbourTrackLineEnd: TAutoblockLineEnd read GetNeighbourTrackLineEnd;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 44 }

  TQueryAutoblockStateTask = class(TAutoblockTask)
  protected
    function FirstPhrase: String; override;
  end;

{ -- }

  TTokenTask = class(TNeighbourStationTask)
  private
  protected
    function GetMyTrackLineEnd: TTokenLineEnd;
    function GetNeighbourTrackLineEnd: TTokenLineEnd;
    property MyTrackLineEnd: TTokenLineEnd read GetMyTrackLineEnd;
    property NeighbourTrackLineEnd: TTokenLineEnd read GetNeighbourTrackLineEnd;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 45 }

  TSendCurrentTask = class(TTokenTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 46 }

  TSayDepotAndTimeTask = class(TCrewTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ -- }

  TMainCrewTask = class(TCrewTask)
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 47 }

  TStopVehicleTask = class(TMainCrewTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 48 }

  TRepairAmmeterTask = class(TPedestrainTask)
  protected
    procedure AnswerNo; override;
    procedure AnswerYes; override;
    procedure Call; override;
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 49 }

  TCutoutsRepairTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 50 }

  TCrewHandOverTask = class(TMainCrewTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    procedure FillObjectList(List: TStrings); override;
  end;

{ 51* }

  TCrewHandOver2Task = class(TCrewTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 52* }

  TSayCrashedVehiclesCountTask = class(TCrewTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 53 }

  TShuntingStartTask = class(TMainCrewTask)
  private
{    function Reversed: Boolean; }
    function RouteEndText: String;
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 54 }

  TSayDistancrToSignalTask = class(TMainCrewTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 55* }

  TStayOnWaySideTask = class(TWorkTask)
  protected
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ -- }

  TGateTask = class(TWorkTask)
  private
    function Gate: TGate;
  end;

{ 56 }

  TOpenGateTask = class(TGateTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 57* }

  TCloseGateTask = class(TGateTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 58* }

  TRepairGateTask = class(TGateTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 59 }

  TQueryCrossingVoltageTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 60* }

  TReportCrossingVoltageOff2Task = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 61* }

  TReportCrossingVoltageOff1Task = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 62* }

  TCrossingAccidentTask = class(TWorkerPost12Task)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function DoStep: Boolean; override;
  end;

{ 63* }

  TSayCrossingCollisionTask = class(TWorkTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 64* }

  TSayCrossingCollisionPoliceTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 65* }

  TCrossingManualCloseGateTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 66* }

  TCrossingManualOpenGateTask = class(TWorkerPost12Task)
  protected
    function DoStep: Boolean; override;
  end;

{ 67* }

  TEntryOnDutyTask = class(TWorkTask)
  private
    procedure SayText;
  protected
    function DoStep: Boolean; override;
  end;

{ 68 }

  THandRadioTestTask = class(TWorkTask)
  protected
    procedure AnswerNo; override;
    function AnswerPhraseYes: String; override;
    function AnswerPhraseNo: String; override;
    procedure AnswerYes; override;
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    procedure Call; override;
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 69* }

  TCrossingRedShieldSetTask = class(TWorkerPost12Task)
  protected
    procedure BeforeStarting; override;
    function DoStep: Boolean; override;
  end;

{ 70* }

  TCrossingRedShieldRemoveTask = class(TWorkerPost12Task)
  protected
    procedure BeforeStarting; override;
    function DoStep: Boolean; override;
  end;

{ -- }

  TTrackBarrierTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function TimeTableLine: TTimeTableLine;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 71 }

  TBarrierSetTask = class(TTrackBarrierTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    procedure FillObjectList(List: TStrings); override;
  end;

{ 72 }

  TBarrierClearTask = class(TTrackBarrierTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    procedure FillObjectList(List: TStrings); override;
  end;

{ 73* }

  TBarrierSetReportTask = class(TTrackBarrierTask)
  protected
    procedure BeforeDeleting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 74* }

  TEmergencyBrakingSayTask = class(TWorkTask)
  protected
    procedure BeforeStarting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 75* }

  TBackToBaseTask = class(TPedestrainTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ -- }

  TRadioChannelTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
  end;

{ 76* }

  TCloseRadioChannelTask = class(TRadioChannelTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 77* }

  TSend900HzTask = class(TRadioChannelTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 78* }

  TGoToPostAndSayTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 79* }

  TGoToBaseAndSayTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
  end;

{ -- }

  TLocalAreaTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
{    function StationTrackEnd: TStationTrackEnd; }
{    function SwitchStates(N: Integer): TSwitchState; }
  end;

{ 80* }

  TLocalAreaExcludeTask = class(TLocalAreaTask)
  protected
    procedure BeforeDeleting; override;
    procedure BeforeStarting; override;
    function DoStep: Boolean; override;
  end;

{ 81* }

  TLocalAreaOneSwitchTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 82* }

  TLocalAreaSwitchesOutTask = class(TWorkTask)
  private
    procedure SetSwitchesOut;
  protected
    function DoStep: Boolean; override;
  end;

{ 83* }

  TLocalAreaExcludeOrTask = class(TLocalAreaTask)
  private
{    procedure SayCanNot(S: TSwitchState); }
  protected
    function DoStep: Boolean; override;
  end;

{ 84 }

  TLocalAreaExclude2Task = class(TLocalAreaTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 85* }

  {TECSwitchesOffTask = class(TECTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;}

{ 86* }

  {TRegionSwitchesUnlockTask = class(TWorkTask)
  private
    function SectionGroup: TSectionGroup;
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;}

{ 87* }

  TECIRTask = class(TECTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ -- }

  TRelayTask = class(TECTask)
  private
    function TaskRelay: TRelayWithMotor;
  protected
    function TaskEC: TEC; override;
  end;

{ 88* }

  {TSwitchSwitchingTask = class(TRelayTask)
  private
    function TaskMotor: TMotor;
  protected
    procedure BeforeDeleting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;}

{ 89* }

  {TSwitchesOffSoundTask = class(TWorkTask)
  private
    function PowerPanel: TPowerPanelWithSwitches;
  protected
    procedure BeforeDeleting; override;
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;}

{ 90 }

  TUnblockCounterTask = class(TPedestrainTask)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
    procedure FillObjectList(List: TStrings); override;
  end;

{ 91* }

  TClickCounterTask = class(TWorkTask)
  protected
    function DoStep: Boolean; override;
  end;

{ 92* }

  TECCancellationTask = class(TECTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 93* }

  TSectionUnlockingTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 94* }

  TAbonentCallTask = class(TWorkTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ -- }

  TAutoblock2Task = class(TAutoblockTask)
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

{ 95 }

  TReverseAutoblockTask = class(TAutoblock2Task)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 96 }

  TReverseAutoblockQueryTask = class(TAutoblock2Task)
  protected
    function DoStep: Boolean; override;
    function FirstPhrase: String; override;
  end;

{ 97* }

  TCornerRouteUnlockTask = class(TWorkTask)
  private
    function TaskSignalDevice: TStationSignalDevice;
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;

{ 98* }

  {TRelayAutoReturnTask = class(TRelayTask)
  protected
    function CanBreak: Boolean; override;
    function DoStep: Boolean; override;
  end;}

{ 99 }

  TSetSealsTask = class(TPedestrainTask)
  private
    procedure ScanSeals;
  protected
    function DoStep: Boolean; override;
  public
    class function ActualForWorker(W: TWorker): Boolean; override;
  end;

const
  MaxDialogs = 99;

var
  DialogIdentifiers: array[0..MaxDialogs] of TDialogIdentifier = (
  { 0 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TSimpleSayTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: '%s, ответьте дежурному по станции.'; TimeMin: 1; TimeMax: 1),
  { 1 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TSimpleSayTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 2; TimeMax: 3),
  { 2 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TChangeAbonentTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Позовите коллегу';
    HintText: 'Позовите Вашего коллегу.';
    TaskDialogText: '%s, позовите указанного коллегу.';
    TimeMin: 2; TimeMax: 5),
  { 3 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TVentilationTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 4 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TDieselStartTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Запустите двигатель ДГА';
    HintText: 'Запустите двигатель ДГА (резервной электростанции).';
    TaskDialogText: '%s, запустите двигатель ДГА (резервной электростанции).';
    TimeMin: 5; TimeMax: 8),
  { 5 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TDieselStartReportTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 2; TimeMax: 3),
  { 6 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TDieselStopTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Остановите двигатель ДГА';
    HintText: 'Остановите двигатель ДГА (резервной электростанции).';
    TaskDialogText: '%s, остановите двигатель ДГА (резервной электростанции).';
    TimeMin: 5; TimeMax: 9),
  { 7 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TDieselRefillFuelTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Пополните топливо в баке ДГА';
    HintText: 'Пополните топливо в баке ДГА (резервной электростанции).';
    TaskDialogText: '%s, пополните запас топлива в баке ДГА (резервной электростанции).';
    TimeMin: 6; TimeMax: 8),
  { 8 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [18]; StealthByStep: 32767; TaskClass: TRepairClockTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Исправьте вторичные часы на пульте';
    HintText: 'Отремонтируйте вторичные часы на пульте.';
    TaskDialogText: '%s, вторичные часы на пульте показывают неточное время.';
    TimeMin: 5; TimeMax: 10),
  { 9 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TAssentGivingTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Дайте согласие на отправление поезда';
    HintText: 'Дайте согласие на отправление поезда от меня к Вам.';
    TaskDialogText: '%s, дайте согласие на отправление поезда к Вам по указанному пути перегона %s.';
    TimeMin: 3; TimeMax: 7),
  { 10 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TAssentCancellationTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Отмените согласие на отправление поезда';
    HintText: 'Отмените согласине на отправление поезда от меня к Вам.';
    TaskDialogText: '%s, отмените согласие на отправление поезда к Вам по указанному пути перегона %s.';
    TimeMin: 2; TimeMax: 6),
  { 11 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TAssentUsingTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Используйте согласие на отправление поезда';
    HintText: 'Используйте согласине на отправление поезда от Вас ко мне'#13'для проверки действия полуавтоматической блокировки.';
    TaskDialogText: '%s, используйте данное Вам согласие на отправление поезда по указанному пути перегона %s.';
    TimeMin: 6; TimeMax: 13),
  { 12 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TArrivalGivingTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Дайте прибытие поезда';
    HintText: 'Дайте аппаратное подтверждение прибытия поезда.';
    TaskDialogText: '%s, дайте прибытие поезда по выбранному пути перегона %s.';
    TimeMin: 4; TimeMax: 6),
  { 13 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [12]; StealthByStep: 0; TaskClass: TCrossingBarrierOnTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Включите заградительную сигнализацию';
    HintText: 'Включите заградительную сигнализацию на переезде.';
    TaskDialogText: '%s, включите заградительную сигнализацию на переезде.';
    TimeMin: 6; TimeMax: 8),
  { 14 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [12]; StealthByStep: 0; TaskClass: TCrossingBarrierOffTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Отключите заградительную сигнализацию';
    HintText: 'Отключите заградительную сигнализацию на переезде.';
    TaskDialogText: '%s, отключите заградительную сигнализацию на переезде.';
    TimeMin: 6; TimeMax: 8),
  { 15 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [12]; StealthByStep: 32767; TaskClass: TCrossingCloseGateTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Закройте переезд';
    HintText: 'Прекратите движение автотрванспорта и закройте переезд.';
    TaskDialogText: '%s, прекратите пропуск автогужевого транспорта и закройте переезд.';
    TimeMin: 6; TimeMax: 8),
  { 16 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [12]; StealthByStep: 32767; TaskClass: TCrossingOpenGateTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Откройте переезд';
    HintText: 'Откройте переезд для пропуска автогужевого транспорта.';
    TaskDialogText: '%s, откройте переезд для пропуска автогужевого транспорта.';
    TimeMin: 6; TimeMax: 8),
  { 17 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 32767; TaskClass: TCrankHandleSwitchingTask; {TaskDialog: TCrankHandleSwitchingDialogForm;}
    TaskCaption: 'Переведите и заприте стрелки';
    HintText: 'Переведите стрелки с помощью курбельной рукоятки'#13'и заприте их на закладку и навесной замок';
    TaskDialogText: '%s, переведите указаннын стрелки курбелем в требуемое положение и заприте их на закладку и навесной замок.';
    TimeMin: 2; TimeMax: 5),
  { 18 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 4, 9, 18, 19, 21, 24, 27, 28, 34]; StealthByStep: 0; TaskClass: TGoToBaseTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Вернитесь на рабочее место';
    HintText: 'Вернитесь на своё рабочее место.';
    TaskDialogText: '%s, новых заданий нет. Можете вернуться на своё рабочее место.';
    TimeMin: 2; TimeMax: 6),
  { 19 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TCrankHandleCloseTask; {TaskDialog: TSwitchDialogForm;}
    TaskCaption: 'Поднимите курбельные заслонки';
    HintText: 'Поднимите курбельные заслонки указанных стрелок.';
    TaskDialogText: '%s, поднимите курбельные заслонки указанных стрелок.';
    TimeMin: 2; TimeMax: 5),
  { 20 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 4, 9, 24]; StealthByStep: 0; TaskClass: TGoToSwitchTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Выйдите к указанной стрелке';
    HintText: 'Выйдите на поле к указанной стрелке и ждите дальнейших указаний.';
    TaskDialogText: '%s, выйдите на поле к указанной стрелке и ждите дальнейших указаний.';
    TimeMin: 2; TimeMax: 6),
  { 21 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 0; TaskClass: TGoToSignalDeviceTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Выйдите к указанному светофору';
    HintText: 'Выйдите на поле к указанному светофору и ждите дальнейших указаний.';
    TaskDialogText: '%s, выйдите на поле к указанному светофору и ждите дальнейших указаний.';
    TimeMin: 2; TimeMax: 6),
  { 22 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 4, 9, 18, 19, 24, 27, 28, 34]; StealthByStep: 0; TaskClass: TGoToPostTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Зайдите к дежурному по станции';
    HintText: 'Зайдите к дежурному по станции.';
    TaskDialogText: '%s, зайдите к дежурному по станции.';
    TimeMin: 2; TimeMax: 5),
  { 23 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 0; TaskClass: TGiveCrankHandleTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Получите курбельную рукоятку';
    HintText: 'Получите курбельную рукоятку для перевода стрелок.';
    TaskDialogText: '%s, получите курбельную рукоятку для перевода стрелок.';
    TimeMin: 2; TimeMax: 3),
  { 24 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 0; TaskClass: TReturnCrankHandleTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Возвратите курбельную рукоятку';
    HintText: 'Возвратите курбельную рукоятку на место.';
    TaskDialogText: '%s, возвратите курбельную рукоятку на место.';
    TimeMin: 2; TimeMax: 3),
  { 25 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TCrankHandlesSetSealsTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Опломбируйте курбельные рукоятки';
    HintText: 'Навесьте недостающие пломбы на курбельные рукоятки.';
    TaskDialogText: '%s, опломбируйте курбельные рукоятки.';
    TimeMin: 6; TimeMax: 10),
  { 26 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 32767; TaskClass: TGivePadlocksTask; {TaskDialog: TPadlocksDialogForm;}
    TaskCaption: 'Возьмите навесные замки';
    HintText: 'Возьмите навесные замки для запирания стрелок.';
    TaskDialogText: '%s, возьмите из инвентаря указанное количество навесных замков.';
    TimeMin: 2; TimeMax: 4),
  { 27 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 32767; TaskClass: TReturnPadlocksTask; {TaskDialog: TPadlocksDialogForm;}
    TaskCaption: 'Возвратите навесные замки';
    HintText: 'Возвратите навесные замки, использовавшиеся для запирания стрелок.';
    TaskDialogText: '%s, возвратите в инвентарь указанное количество навесных замков.';
    TimeMin: 3; TimeMax: 9),
  { 28 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 32767; TaskClass: TPadlockRemoveTask; {TaskDialog: TSwitchDialogForm;}
    TaskCaption: 'Снимите навесные замки со стрелок';
    HintText: 'Снимите закладки и навесные замки с указанных стрелок.';
    TaskDialogText: '%s, снимите закладки и навесные замки с указанных стрелок.';
    TimeMin: 2; TimeMax: 5),
  { 29 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [24]; StealthByStep: 32767; TaskClass: TLocalAreaOnTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Возьмите стрелки на местное управление';
    HintText: 'Возьмите стрелки на местное управление по указанному варианту.';
    TaskDialogText: '%s, возьмите стрелки на местное управление по указаному варианту.';
    TimeMin: 2; TimeMax: 6),
  { 30 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [24]; StealthByStep: 32767; TaskClass: TLocalAreaOffTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Возвратите стрелки на центральное управление';
    HintText: 'Возвратите стрелки на центральное правление.';
    TaskDialogText: '%s, возвратите стрелки на центральное управление.';
    TimeMin: 2; TimeMax: 3),
  { 31 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TDummySwitchOnTask; {TaskDialog: TDummySwitchDialogForm;}
    TaskCaption: 'Выключите стрелку из централизации';
    HintText: 'Выключите указанную стрелку из централизации.';
    TaskDialogText: '%s, выключите указанную стрелку из централизации.';
    TimeMin: 2; TimeMax: 6),
  { 32 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TDummySwitchOffTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Включите стрелку в централизацию';
    HintText: 'Включите указанную стрелку в централизацию.';
    TaskDialogText: '%s, включите указанную стрелку в централизацию.';
    TimeMin: 2; TimeMax: 6),
  { 33 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [4]; StealthByStep: 32767; TaskClass: TClampSetTask; {TaskDialog: TSwitchDialogForm;}
    TaskCaption: 'Закрепите остряки стрелок типовой скобой';
    HintText: 'Закрепите остряки указанных стрелок типовой скобой.';
    TaskDialogText: '%s, закрепите типовой скобой остряки указанных стрелок.';
    TimeMin: 2; TimeMax: 5),
  { 34 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [4]; StealthByStep: 32767; TaskClass: TClampRemoveTask; {TaskDialog: TSwitchDialogForm;}
    TaskCaption: 'Снимите типовую скобу с остряков стрелок';
    HintText: 'Снимите закрепление типовой скобой с указанных стрелок.';
    TaskDialogText: '%s, снимите закрепление типовой скобой с указанных стрелок.';
    TimeMin: 2; TimeMax: 5),
  { 35 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TRedResetTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 36 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 19, 24, 27]; StealthByStep: 32767; TaskClass: TQuerySwitchStateTask; {TaskDialog: TSwitchDialogForm;}
    TaskCaption: 'Доложите фактическое положение стрелок';
    HintText: 'Доложите фактическое положение указанных стрелок.';
    TaskDialogText: '%s, проверьте и доложите фактическое положение остряков указанных стрелок.';
    TimeMin: 2; TimeMax: 5),
  { 37 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 9, 34]; StealthByStep: 32767; TaskClass: TMainPowerPanelOffTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Отключите электропитание устройств СЦБ';
    HintText: 'Отключите электропитание устройств СЦБ на щите ввода питания.';
    TaskDialogText: '%s, отключите электропитание устройств СЦБ на щите ввода питания.';
    TimeMin: 2; TimeMax: 3),
  { 38 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 9, 34]; StealthByStep: 32767; TaskClass: TMainPowerPanelOnTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Включите электропитание устройств СЦБ';
    HintText: 'Включите электропитание устройств СЦБ на щите ввода питания.';
    TaskDialogText: '%s, включите электропитание устройств СЦБ на щите ввода питания.';
    TimeMin: 2; TimeMax: 3),
  { 39 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 1; TaskClass: TFastIRTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Сбросьте искусственное размыкание секций';
    HintText: 'Сбросьте искусственное размыкание секций для указанного поста ЭЦ.';
    TaskDialogText: '%s, сбросьте искусственное размыкание секций в релейной указанного поста ЭЦ.';
    TimeMin: 5; TimeMax: 9),
  { 40 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 1; TaskClass: TFastCancellationTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Сбросьте отмену маршрута';
    HintText: 'Сбросьте отмену маршрута для указанного поста ЭЦ.';
    TaskDialogText: '%s, сбросьте отмену маршрута в релейной указанного поста ЭЦ.';
    TimeMin: 5; TimeMax: 9),
  { 41 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TSemiAutoblockRepairTask; {TaskDialog: TInterlockingRepairDialogForm;}
    TaskCaption: 'Восстановите действие полуавтоматической блокировки';
    HintText: 'Восстановите действие полуавтоматической блокировки'#13'на выбранном перегоне.';
    TaskDialogText: '%s, восстановите действие полуавтоматической блокировки на указанном пути перегона.';
    TimeMin: 5; TimeMax: 9),
  { 42 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TQueryStationVoltageTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Сообщите о наличии электропитания СЦБ';
    HintText: 'Сообщите о наличии электропитания СЦБ вашей станции.';
    TaskDialogText: '%s, в каком режиме осуществляется электропитание устройств СЦБ на вашей станции?';
    TimeMin: 2; TimeMax: 5),
  { 43 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TQuerySemiAutoblockStateTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Сообщите состояние контрольных приборов ПАБ';
    HintText: 'Сообщите состояние контрольных приборов'#13'полуавтоматической блокировки.';
    TaskDialogText: '%s, сообщите состояние контрольных приборов полуавтоматической блокировки на выбранном пути перегона %s.';
    TimeMin: 2; TimeMax: 5),
  { 44 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TQueryAutoblockStateTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Сообщите состояние контрольных приборов автоблокировки';
    HintText: 'Сообщите состояние контрольных приборов'#13'автоматической блокировки.';
    TaskDialogText: '%s, сообщите состояние контрольных приборов автоматической блокировки на выбранном пути перегона %s.';
    TimeMin: 2; TimeMax: 5),
  { 45 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TSendCurrentTask; {TaskDialog: TSelectTrackDialogForm;}
    TaskCaption: 'Разрешите изъять жезл из аппарата';
    HintText: 'Дайте токовую посылку для изъятия жезла из жезлового аппарата';
    TaskDialogText: '%s, разрешите изъять жезл из аппарата.';
    TimeMin: 2; TimeMax: 5),
  { 46 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [20]; StealthByStep: 32767; TaskClass: TSayDepotAndTimeTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Сообщите время явки бригады';
    HintText: 'Сообщите время явки и депо приписки бригады';
    TaskDialogText: '%s, сообщите время явки и депо приписки бригады.';
    TimeMin: 2; TimeMax: 5),
  { 47 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [20]; StealthByStep: 32767; TaskClass: TStopVehicleTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Немедленно остановитесь';
    HintText: 'Немедленно остановите движущийся подвижной состав';
    TaskDialogText: '%s, немедленно остановитесь!';
    TimeMin: 2; TimeMax: 5),
  { 48 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TRepairAmmeterTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Исправьте амперметр на пульте';
    HintText: 'Замените амперметр указанного поста ЭЦ.';
    TaskDialogText: '%s, замените неисправный амперметр указанного поста ЭЦ.';
    TimeMin: 5; TimeMax: 9),
  { 49 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TCutoutsRepairTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Восстановите сгоревшие предохранители';
    HintText: 'Восстановите сгоревшие предохранители.';
    TaskDialogText: '%s, сработала сигнализация контроля целостности предохранителей. Восстановите сгоревшие предохранители.';
    TimeMin: 5; TimeMax: 9),
  { 50 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [20]; StealthByStep: 32767; TaskClass: TCrewHandOverTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Передайте управление другой бригаде';
    HintText: 'Передайте управление составом другой бригаде.';
    TaskDialogText: '%s, передайте управление составом выбранной бригаде.';
    TimeMin: 2; TimeMax: 5),
  { 51 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TCrewHandOver2Task; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 5),
  { 52 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TSayCrashedVehiclesCountTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 5),
  { 53 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [20]; StealthByStep: 32767; TaskClass: TShuntingStartTask; {TaskDialog: TShuntingStartDialogForm;}
    TaskCaption: 'Начните маневровые передвижения по сигналам светофоров';
    HintText: 'Приступите к маневровым передвижениям по сигналам светофоров';
    TaskDialogText: '%s, произведите маневровые передвижения по сигналам светофоров согласно указанию: ';
    TimeMin: 4; TimeMax: 5),
  { 54 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [20]; StealthByStep: 32767; TaskClass: TSayDistancrToSignalTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Уточните местоположение состава';
    HintText: 'Уточните местоположение состава на пути';
    TaskDialogText: '%s, уточните местоположение состава на пути.';
    TimeMin: 4; TimeMax: 5),
  { 55 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TStayOnWaySideTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 56 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [4, 6, 8, 14, 26]; StealthByStep: 32767; TaskClass: TOpenGateTask; {TaskDialog: TOpenGateDialogForm;}
    TaskCaption: 'Откройте ворота для производства манёвров';
    HintText: 'Откройте ворота для производства маневровой работы.';
    TaskDialogText: '%s, откройте ворота по указанному пути для производства маневровой работы в течение указанного времени.';
    TimeMin: 2; TimeMax: 6),
  { 57 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TCloseGateTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 10),
  { 58 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TRepairGateTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 10),
  { 59 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [12]; StealthByStep: -1; TaskClass: TQueryCrossingVoltageTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Сообщите о наличии электропитания на переезде';
    HintText: 'Сообщите о наличии электропитания переездных устройств.';
    TaskDialogText: '%s, в каком режиме осуществляется электропитание переездных устройств?';
    TimeMin: 2; TimeMax: 5),
  { 60 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TReportCrossingVoltageOff2Task; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 12),
  { 61 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TReportCrossingVoltageOff1Task; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 15; TimeMax: 20),
  { 62 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TCrossingAccidentTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 60),
  { 63 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TSayCrossingCollisionTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 64 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TSayCrossingCollisionPoliceTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 20),
  { 65 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 3; TaskClass: TCrossingManualCloseGateTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 8),
  { 66 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 3; TaskClass: TCrossingManualOpenGateTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 8),
  { 67 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 0; TaskClass: TEntryOnDutyTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 68 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [1, 4, 9, 19, 24, 27]; StealthByStep: 32767; TaskClass: THandRadioTestTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Проверьте работоспособность носимой радиостанции';
    HintText: 'Проверьте работоспособность носимой радиостанции.';
    TaskDialogText: '%s, проверьте работоспособность вашей носимой радиостанции.';
    TimeMin: 5; TimeMax: 8),
  { 69 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 7; TaskClass: TCrossingRedShieldSetTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 2; TimeMax: 3),
  { 70 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 7; TaskClass: TCrossingRedShieldRemoveTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 2; TimeMax: 3),
  { 71 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [3]; StealthByStep: 32767; TaskClass: TBarrierSetTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Установите централизованное ограждение на путь';
    HintText: 'Установите централизованное ограждение на путь'#13'для технического обслуживания подвижного состава.';
    TaskDialogText: '%s, установите централизованное ограждение указанного пути.';
    TimeMin: 2; TimeMax: 6),
  { 72 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [3]; StealthByStep: 32767; TaskClass: TBarrierClearTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Снимите централизованное ограждение с пути';
    HintText: 'Снимите централизованое ограждение с пути по окончании'#13'технического обслуживания подвижного состава.';
    TaskDialogText: '%s, снимите централизованное ограждение с указанного пути.';
    TimeMin: 2; TimeMax: 6),
  { 73 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TBarrierSetReportTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 10),
  { 74 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TEmergencyBrakingSayTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 5; TimeMax: 10),
  { 75 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TBackToBaseTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 76 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TCloseRadioChannelTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 29; TimeMax: 31),
  { 77 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TSend900HzTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 78 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TGoToPostAndSayTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 79 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: 32767; TaskClass: TGoToBaseAndSayTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 80 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TLocalAreaExcludeTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 3; TimeMax: 6),
  { 81 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TLocalAreaOneSwitchTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 82 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TLocalAreaSwitchesOutTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 83 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TLocalAreaExcludeOrTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 84 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [24]; StealthByStep: 32767; TaskClass: TLocalAreaExclude2Task; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Исключите путь из местного управления';
    HintText: 'Исключите путь из местного управления';
    TaskDialogText: '%s, исключите указанный путь из местного управления.';
    TimeMin: 2; TimeMax: 5),
  { 85 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: nil; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 86 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: nil; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 87 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TECIRTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 88 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: nil; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 89 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: nil; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 90 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [9, 34]; StealthByStep: 32767; TaskClass: TUnblockCounterTask; {TaskDialog: TFlaggedObjectsListDialogForm;}
    TaskCaption: 'Восстановите работоспособность счётчика';
    HintText: 'Восстановите работоспособность счётчика числа нажатий кнопки';
    TaskDialogText: '%s, восстановите работоспособность указанного счётчика числа нажатий кнопки.'; TimeMin: 5; TimeMax: 9),
  { 91 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TClickCounterTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 1; TimeMax: 1),
  { 92 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TECCancellationTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 93 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TSectionUnlockingTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 94 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TAbonentCallTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 2; TimeMax: 5),
  { 95 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TReverseAutoblockTask; {TaskDialog: TReverseAutoblockDialogForm;}
    TaskCaption: 'Смените направление автоблокировки';
    HintText: 'Установите направление автоблокировки для движения'#13'поездов от Вас ко мне.';
    TaskDialogText: '%s, смените направление автоблокировки на указанном пути перегона %s.';
    TimeMin: 2; TimeMax: 6),
  { 96 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [0]; StealthByStep: 32767; TaskClass: TReverseAutoblockQueryTask; {TaskDialog: TReverseAutoblockDialogForm;}
    TaskCaption: 'Дайте согласие на разворот автоблокировки';
    HintText: 'Дайте согласие на разворот автоблокировки'#13'для движения поездов от меня к Вам';
    TaskDialogText: '%s, дайте согласие на смену направления автоблокировки на указанном пути перегона %s.';
    TimeMin: 4; TimeMax: 6),
  { 97 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: TCornerRouteUnlockTask; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 98 }
    (DialogIdentifierObject: nil;
    WorkerPosts: []; StealthByStep: -1; TaskClass: nil; {TaskDialog: nil;} TaskCaption: '';
    HintText: ''; TaskDialogText: ''; TimeMin: 0; TimeMax: 0),
  { 99 }
    (DialogIdentifierObject: nil;
    WorkerPosts: [34]; StealthByStep: 32767; TaskClass: TSetSealsTask; {TaskDialog: TSelfClosingSimpleBasicDialogForm;}
    TaskCaption: 'Опломбируйте кнопки на аппарате управления';
    HintText: 'Навесьте недостающие пломбы на кнопки аппарата управления.';
    TaskDialogText: '%s, опломбируйте кнопки на аппарате управления.';
    TimeMin: 6; TimeMax: 10));

type
  QuestionIdentifier = packed record
//    QuestionDialog: TSimpleQuestionDialogFormClass;
    QuestionDialogText: String;
  end;

const
  MaxQuestions = 8;

  QuestionIdentifiers: array[0..MaxQuestions] of QuestionIdentifier = (
{ 0 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'амперметр поста %s показывает ток при переводе стрелок'),
{ 1 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'проверка радиосвязи. Меня слышно'),
{ 2 }
  ({QuestionDialog: TSwitchQuestionDialogForm;}
  QuestionDialogText: 'какая стрелка потеряла контроль'),
{ 3 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'макет, установленный на стрелке %s, действует исправно'),
{ 4 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'фактическое положение стрелки %s соответствует контролируемому положению'),
{ 5 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'стрелка %s переводится и даёт контроль в обоих положениях'),
{ 6 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'дежурный по станции %s получил данное Вами согласие на отправление'),
{ 7 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'узнайте, исправно ли электропитание устройства СЦБ станции %s'),
{ 8 }
  ({QuestionDialog: TSimpleQuestionDialogForm;}
  QuestionDialogText: 'узнайте, полуавтоматическая блокировка на станции %s также показывает путевое отправление'));

implementation

uses
  SysUtils, StrUtils, Math, Logic, ResourceProviderUnit;

{ Other }

procedure CreateIdentifiers;
var
  I: Integer;
begin
  for I := 0 to MaxDialogs do
  begin
    with DialogIdentifiers[I] do
    begin
      DialogIdentifierObject := TDialogIdentifierObject.Create;
      DialogIdentifierObject.SetIdentifier(I);
    end;
  end;
end;

procedure FreeIdentifiers;
var
  I: Integer;
begin
  for I := 0 to MaxDialogs do
  begin
    DialogIdentifiers[I].DialogIdentifierObject.Free;
  end;
end;

{ TDialogIdentifierObject }

function TDialogIdentifierObject.GetIdentifier: TDialogIdentifier;
begin
  Result := DialogIdentifiers[fIdentifier];
end;

procedure TDialogIdentifierObject.SetIdentifier(N: SmallInt);
begin
  fIdentifier := N;
end;

{ TWorkerPost12Task }

function TWorkerPost12Task.Crossing: TCrossing;
begin
  //Result := Pult.CrossingByWorker(Worker);
end;

procedure TWorkerPost12Task.SayFromNeighborStation(const S: String);
begin
  with Crossing do
  begin
{    if Yard.HasWorker and Yard.Worker.IsAbonent then
    begin
      AddSimpleSayTask(Format(S, [Myself.Post, Caption, Yard.Worker.PostText]), Yard.Worker, lmSelector);
    end; }
  end;
end;

{ TChangeAbonentTask }

class function TChangeAbonentTask.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := (MainStructure.Myself.WorkPlace <> W.WorkPlace) and (W.WorkPlace.WorkerList.Count > 1);
end;

function TChangeAbonentTask.DoStep: Boolean;
begin
  if Coworker(0).OnWorkPlace then
  begin
    Worker.WorkPlace.ChangeWorkerOnSelector(Coworker(0));
  end else
  begin
    SayToDialogFmt('%s сейчас нет на рабочем месте.', [Coworker(0).NameShortInGenitiveCase]);
  end;
  Result := True;
end;

procedure TChangeAbonentTask.FillObjectList(List: TStrings);
begin
  MainModel.WorkerList.FillObjectsList(List, 0, Worker);
end;

function TChangeAbonentTask.FirstPhrase: String;
begin
  Result := Format('%s, позовите Вашего коллегу %s.', [Worker.PostAndNameShort, Coworker(0).NameShortInGenitiveCase]);
end;

{ TMainPowerPanelTask }

function TMainPowerPanelTask.GetTaskPowerPanel: TPowerPanel;
begin
  Result := MainStructure.PowerPanel;
end;

procedure TMainPowerPanelTask.GoToMainPowerPanel(S: String);
begin
  CommandOk(S);
  Worker.GoToPoint(MainStructure.FeederPanel.Coordinate);
  GotoNextStep(1, 2);
end;

{ TVentilationTask }

procedure TVentilationTask.BeforeDeleting;
begin
  TaskPowerPanel.Battery.ClearState(baVentilation);
  inherited BeforeDeleting;
end;

procedure TVentilationTask.BeforeStarting;
begin
  TaskPowerPanel.Battery.SetState(baVentilation);
end;

function TVentilationTask.CanBreak: Boolean;
begin
  Result := (TaskPowerPanel.PowerState<psAC);
end;

function TVentilationTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if not TaskPowerPanel.Battery.ForcedCharging then
      begin
        GotoNextStep(1180, 1220);
      end;
    end;
  1:
    begin
      Result := True;
    end;
  end;
end;

function TVentilationTask.GetTaskPowerPanel: TPowerPanelWithBattery;
begin
  Result := inherited TaskPowerPanel as TPowerPanelWithBattery;
end;

{ TDieselTask }

class function TDieselTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainStructure.PowerPanel is TPowerPanelWithDiesel;
end;

function TDieselTask.GetTaskPowerPanel: TPowerPanelWithDiesel;
begin
  Result := inherited TaskPowerPanel as TPowerPanelWithDiesel;
end;

{ TDieselStartTask }

class function TDieselStartTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := inherited ActualForWorker(W) and not (MainStructure.PowerPanel as TPowerPanelWithDiesel).Diesel.GetStateOr(diStarted);
end;

function TDieselStartTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToMainPowerPanel('запустить двигатель ДГА (резервной электростанции).');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      if TaskPowerPanel.Diesel.GetStateOr(diStarted) then
      begin
        SayToDialog('Двигатель ДГА (резервной электростанции) уже запущен.');
        Result := True;
      end else
      begin
        TaskPowerPanel.StartDiesel;
        GotoNextStep(9, 10);
      end;
    end;
  3:
    begin
      if TaskPowerPanel.Diesel.GetStateOr(diStarted) then
      begin
        SayToDialog('Двигатель ДГА (резервной электростанции) запущен.');
        AddTask(5, LastMessage);
      end else
      begin
        SayToDialog('Двигатель ДГА (резервной электростанции) не запущен.');
      end;
      Result := True;
    end;
  end;
end;

{ TDieselStartReportTask }

function TDieselStartReportTask.CanBreak: Boolean;
begin
  Result := not Worker.OnPoint(MainStructure.FeederPanel.Coordinate) or not TaskPowerPanel.Diesel.GetStateOr(diStarted);
end;

function TDieselStartReportTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if not TaskPowerPanel.Diesel.GetStateOr(diPreparing) then
      begin
        GotoNextStep(5, 10);
      end;
    end;
  1:
    begin
      if not TaskPowerPanel.GetStateOr(ppDieselActive) then
      begin
        SayToDialog('ДГА (резервная электростанция) готова к подключению нагрузки.');
        Result := True;
      end;
    end;
  end;
end;

{ TDieselStopTask }

class function TDieselStopTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := inherited ActualForWorker(W) and (MainStructure.PowerPanel as TPowerPanelWithDiesel).Diesel.GetStateOr(diStarted);
end;

function TDieselStopTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToMainPowerPanel('остановить двигатель ДГА (резервной электростанции).');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      with TaskPowerPanel.Diesel do
      begin
        if GetStateOr(diStarted) then
        begin
          SetState(diStop);
          GotoNextStep(2, 4);
        end else
        begin
          SayToDialog('Двигатель ДГА (резервной электростанции) не был запущен.');
          Result := True;
        end;
      end;
    end;
  3:
    begin
      SayToDialog('Двигатель ДГА (резервной электростанции) остановлен.');
      Result := True;
    end;
  end;
end;

{ TDieselRefillFuelTask }

function TDieselRefillFuelTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToMainPowerPanel('пополнить запас топлива в баке ДГА (резервной электростанции).');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      with TaskPowerPanel.Diesel do
      begin
        if Few then
        begin
          RefillFuel;
          GotoNextStep(35, 65);
        end else
        begin
          SayToDialog('Топливный бак ДГА (резервной электростанции) полон.');
          Result := True;
        end;
      end;
    end;
  3:
    begin
      SayToDialog('Запас топливна в баке ДГА (резервной электростанции) пополнен до максимума.');
      Result := True;
    end;
  end;
end;

{ TRepairClockTask }

class function TRepairClockTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainModel.ClockList[0].ClassType = TSecondaryClock;
end;

function TRepairClockTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnMyWorkPlace(5, 9, 'вторичные часы показывают неточное время.');
    end;
  1:
    begin
      if Worker.OnMyWorkPlace then
      begin
        if MainModel.ClockList[0].IsActual then
        begin
          SayToDialogFmt('%s, вторичные часы показывают точное время.', [Myself.PostAndNameShort]);
          Result := True;
        end else
        begin
          if MainStructure.PowerPanel.PowerState = psAC then
          begin
            if MainModel.ClockList[0].GetStateOr(ckDamaged) then
            begin
              SayToDialog('Приступаю к ремонту вторичных часов.');
              GotoNextStep(350, 580);
            end else
            begin
              SayToDialog('Вторичные часы исправны. Необходимо выставить точное время.');
              GoToStep(3, 5, 8);
            end;
          end else
          begin
            SayToDialogFmt('%s, вторичные часы не могут работать при отсутствии электропитания.', [Myself.PostAndNameShort]);
            Result := True;
          end;
        end;
      end;
    end;
  2:
    begin
      SayToDialog('Вторичные часы отремонтированы. Выставляю точное время.');
      GotoNextStep(10, 15);
    end;
  3:
    begin
      if not Environment.GetStateOr(enMinuteChanged) and Environment.GetStateOr(enSecondChanged) then
      begin
        with MainModel.ClockList[0] do
        begin
          MinuteImpulse;
          if IsActual then
          begin
            ClearState(ckDamaged);
            GotoNextStep(2, 5);
          end;
        end;
      end;
    end;
  4:
    begin
      SayToDialogFmt('%s, вторичные часы исправны и показывают точное время', [Myself.PostAndNameShort]);
      Result := True;
    end;
  end;
end;

{ TTrackLineTask }

function TTrackLineTask.GetMyTrackLineEnd: TTrackLineEnd;
begin
  Result := TaskTrackLine.TrackLineEndByYard(MainStructure.Yard);
end;

function TTrackLineTask.GetNeighbourTrackLineEnd: TTrackLineEnd;
begin
  Result := MyTrackLineEnd.OppositeEnd;
end;

function TTrackLineTask.GetTaskTrackLine: TTrackLine;
begin
  Result := TimeTableLine(0) as TTrackLine;
end;

function TTrackLineTask.NeighbourStationName: String;
begin
  Result := NeighbourTrackLineEnd.StationYard.Caption;
end;

function TTrackLineTask.TrackName: String;
begin
  Result := TaskTrackLine.TrackName;
end;

{ TNeighbourStationTask }

class function TNeighbourStationTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := (W is TNeighbour);
end;

function TNeighbourStationTask.DoStep: Boolean;
begin
  with Worker.WorkPlace.StationYard do
  begin
    if PowerPanel.PowerState>psNone then
    begin
      SayToDialog(NeighbourTrackLineEnd.InterlockingStateText);
    end else
    begin
      SayToDialogFmt('Устройства СЦБ станции %s обесточены.', [NeighbourStationName]);
    end;
  end;
  Result := True
end;

procedure TNeighbourStationTask.FillObjectList(List: TStrings);
begin
  MainModel.TimeTableLineList.FillObjectsList(List, 0, Worker.WorkPlace.AdjoiningTrackYard);
end;

function TNeighbourStationTask.GetWorker: TNeighbour;
begin
  Result := inherited Worker as TNeighbour;
end;

procedure TNeighbourStationTask.SetWorker(const Value: TNeighbour);
begin
  inherited Worker := Value;
end;

function TNeighbourStationTask.TaskLabelCaption: String;
begin
  Result := Format(DialogIdentifiers[ID].TaskDialogText,
  [UpperCaseFirst(Worker.PostAndNameShort), Worker.WorkPlace.AdjoiningTrackYard.Caption]);
end;

{ TSemiAutoBlockTask }

class function TSemiAutoBlockTask.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := inherited ActualForWorker(W) and ((W as TNeighbour).WorkPlace.AdjoiningTrackYard.YardType = yaSemiAutoBlock);
end;

function TSemiAutoBlockTask.GetMyTrackLineEnd: TSemiAutoblockLineEnd;
begin
  Result := inherited MyTrackLineEnd as TSemiAutoblockLineEnd;
end;

function TSemiAutoBlockTask.GetNeighbourTrackLineEnd: TSemiAutoblockLineEnd;
begin
  Result := inherited NeighbourTrackLineEnd as TSemiAutoblockLineEnd;
end;

procedure TSemiAutoBlockTask.SayFreeStateText;
begin
  SayToDialog(GetNeighbourTrackLineEnd.FreeStateText);
end;

{ TAssentGivingTask }

function TAssentGivingTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := True;
      with NeighbourTrackLineEnd do
      begin
        if GetStateOr(tleAssentReceived) then
        begin
          SayToDialogFmt('%s, Вами ранее было дано согласие на отправление %sчётного поезда.', [Myself.WorkerPost, OddOrEven]);
        end else
        begin
          if GetStateOr(tleAssent) then
          begin
            SayToDialogFmt('Согласие на отправление %sчётного поезда на перегон %s уже дано.', [MyTrackLineEnd.OddOrEven, TrackName]);
          end else
          begin
            if GetStateOr(tleArrival) then
            begin
              SayToDialogFmt('Не могу дать аппаратное согласие, так как по контрольным приборам перегон %s занят %sчётным поездом.',
              [TrackName, MyTrackLineEnd.OddOrEven]);
            end else
            begin
              if GetStateOr(tleAssentUsed) then
              begin
                SayToDialogFmt('Не могу дать аппаратное согласие, так как по контрольным приборам перегон %s занят %sчётным поездом.',
                [TrackName, OddOrEven]);
              end else
              begin
                AssentGiveStart;
                GotoNextStep(2, 4);
                Result := False;
              end;
            end;
          end;
        end;
      end;
    end;
  1:
    begin
      SayToDialogFmt('Аппаратное согласие на отправление %sчётного поезда на перегон %s дано.', [MyTrackLineEnd.OddOrEven, TrackName]);
      Result := True;
    end;
  end;
end;

function TAssentGivingTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, дайте согласие на отправление %sчётного поезда на перегон %s.',
  [NeighbourStationName, MyTrackLineEnd.OddOrEven, TrackName]);
end;

{ TAssentCancellationTask }

function TAssentCancellationTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := True;
      with NeighbourTrackLineEnd do
      begin
        if GetStateOr(tleAssentReceived) then
        begin
          SayToDialogFmt('%s, Вами ранее было дано согласие на отправление %sчётного поезда.', [Myself.WorkerPost, OddOrEven]);
        end else
        begin
          if GetStateOr(tleArrival) then
          begin
            SayToDialogFmt('%s, согласие на отправление %sчётного поезда на перегон %s уже использовано Вами.',
            [Myself.WorkerPost, MyTrackLineEnd.OddOrEven, TrackName]);
          end else
          begin
            if GetStateOr(tleAssentUsed) then
            begin
              SayToDialogFmt('Не могу отменить аппаратное согласие, так как по контрольным приборам перегон %s занят %sчётным поездом.',
              [TrackName, OddOrEven]);
            end else
            begin
              if GetStateOr(tleAssent) then
              begin
                AssentCancellationStart;
                GotoNextStep(2, 4);
                Result := False;
              end else
              begin
                SayFreeStateText;
              end;
            end;
          end;
        end;
      end;
    end;
  1:
    begin
      SayToDialogFmt('Аппаратное согласие на отправление %sчётного поезда на перегон %s отменено.', [MyTrackLineEnd.OddOrEven, TrackName]);
      Result := True;
    end;
  end;
end;

function TAssentCancellationTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, отмените согласие на отправление %sчётного поезда на перегон %s.',
  [NeighbourStationName, MyTrackLineEnd.OddOrEven, TrackName]);
end;

{ TAssentUsingTask }

function TAssentUsingTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := True;
      with NeighbourTrackLineEnd do
      begin
        if GetStateOr(tleAssent) then
        begin
          SayToDialogFmt('%s, мной ранее было дано согласие на отправление %sчётного поезда на перегон %s.',
          [Myself.WorkerPost, MyTrackLineEnd.OddOrEven, TrackName]);
        end else
        begin
          if GetStateOr(tleArrival) then
          begin
            SayToDialogFmt('%s, %s', [Myself.WorkerPost, MyTrackLineEnd.OccupiedStateText]);
          end else
          begin
            if GetStateOr(tleAssentUsed) then
            begin
              SayToDialogFmt('%s, %s', [Myself.WorkerPost, OccupiedStateText]);
            end else
            begin
              if GetStateOr(tleAssentReceived) then
              begin
                AssentUseStart(True);
                GotoNextStep(5, 11);
                Result := False;
              end else
              begin
                SayFreeStateText;
              end;
            end;
          end;
        end;
      end;
    end;
  1:
    begin
      NeighbourTrackLineEnd.ClearState(tleSignalCleared);
      GotoNextStep(2, 4);
    end;
  2:
    begin
      SayToDialogFmt('Согласие на отправление %sчётного поезда на перегон %s использовано.', [NeighbourTrackLineEnd.OddOrEven, TrackName]);
      Result := True;
    end;
  end;
end;

function TAssentUsingTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, используйте данное Вам согласие на отправление %sчётного поезда по перегону %s для проверки действия полуавтоматической блокировки.',
  [NeighbourStationName, NeighbourTrackLineEnd.OddOrEven, TrackName]);
end;

{ TArrivalGivingTask }

function TArrivalGivingTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := True;
      with NeighbourTrackLineEnd do
      begin
        if GetStateOr(tleAssent) then
        begin
          SayToDialogFmt('%s, я не имею контроля отправления %sчётного поезда на перегон %s.',
          [Myself.WorkerPost, MyTrackLineEnd.OddOrEven, TrackName]);
        end else
        begin
          if GetStateOr(tleAssentUsed) then
          begin
            SayToDialogFmt('%s, %s', [Myself.WorkerPost, OccupiedStateText]);
          end else
          begin
            if GetStateOr(tleAssentReceived) then
            begin
              SayToDialogFmt('%s, Вами ранее было дано согласие на отправление %sчётного поезда на перегон %s.',
              [Myself.WorkerPost, OddOrEven, TrackName]);
            end else
            begin
              if GetStateOr(tleArrival) then
              begin
                SetState(tleArrivalFixed);
                ArrivalGiveStart;
                GotoNextStep(1, 2);
                Result := False;
              end else
              begin
                SayFreeStateText;
              end;
            end;
          end;
        end;
      end;
    end;
  1:
    begin
      if NeighbourTrackLineEnd.GetStateOr(tleArrival) then
      begin
        SayToDialogFmt('%s, аппаратная дача прибытия %sчётного поезда с перегона %s не проходит.',
        [Myself.WorkerPost, MyTrackLineEnd.OddOrEven, TrackName]);
      end else
      begin
        SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s разомкнута.', [TrackName]);
      end;
      Result := True;
    end;
  end;
end;

function TArrivalGivingTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, дайте аппаратное прибытие %sчётного поезда с перегона %s для размыкания полуавтоматической блокировки.',
  [NeighbourStationName, NeighbourTrackLineEnd.OddOrEven, TrackName]);
end;

{ TCrossingBarrierOnTask }

class function TCrossingBarrierOnTask.ActualForWorker(W: TWorker): Boolean;
begin
  {with Pult.CrossingByWorker(W) do
  begin
    Result := IsNear and not GetStateOr(crBarrier or crAccidentTask);
  end;}
end;

function TCrossingBarrierOnTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
        if PowerPanel.PowerState = psAC then
        begin
          if GetStateOr(crBarrier) then
          begin
            SayToDialogFmt('Заградительная сигнализация на переезде %s уже включена.', [Caption]);
            Result := True;
          end else
          begin
            //BarrierSet(True);
            GotoNextStep(2, 4);
          end;
        end else
        begin
          SayToDialogFmt('Не могу включить заградительную сигнализацию, так как на переезде %s отсутствует электроснабжение.', [Caption]);
          Result := True;
        end;
      end;
    1:
      begin
        SayToDialogFmt('Заградительная сигнализация на переезде %s включена.', [Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TCrossingBarrierOffTask }

class function TCrossingBarrierOffTask.ActualForWorker(W: TWorker): Boolean;
begin
  {with Pult.CrossingByWorker(W) do
  begin
    Result := IsNear and GetStateOr(crBarrier) and not GetStateOr(crAccidentTask)
  end;}
end;

function TCrossingBarrierOffTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
        if PowerPanel.PowerState = psAC then
        begin
          if GetStateOr(crBarrier) then
          begin
            if GetStateOr(crAccidentTask) then
            begin
              SayToDialogFmt('%s, я не имею права отключать заградительную сигнализацию на переезде %s, так как он заблокирован'+
              ' автогужевым транспортным средством.', [Myself.WorkerPost, Caption]);
              Result := True;
            end else
            begin
              //BarrierClear(True);
              GotoNextStep(2, 4);
            end;
          end else
          begin
            SayToDialogFmt('Заградительная сигнализация на переезде %s не была включена.', [Caption]);
            Result := True;
          end;
        end else
        begin
          SayToDialogFmt('Не могу отключить заградительную сигнализацию, так как на переезде %s отсутствует электроснабжение.', [Caption]);
          Result := True;
        end;
      end;
    1:
      begin
        SayToDialogFmt('Заградительная сигнализация на переезде %s отключена.', [Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TCrossingCloseGateTask }

class function TCrossingCloseGateTask.ActualForWorker(W: TWorker): Boolean;
begin
  {with Pult.CrossingByWorker(W) do
  begin
    Result := IsNear and not GetStateOr(crClosed or crAccidentTask or crBeamClosed);
  end;}
end;

function TCrossingCloseGateTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
        if PowerPanel.PowerState = psAC then
        begin
          CommandOk(Format('закрыть переезд %s для движения автогужевого транспорта.', [Caption]));
          //CloseClick(crButton2Pressed);
          GoToStepWithAttempts(1, 4, 4, 14, 5);
        end else
        begin
          SayToDialogFmt('%s, по причине отсутствия электропитания перееззда %s закрываю горизонтально-поворотные шлагбаумы.',
          [Myself.WorkerPost, Caption]);
          AddTask(65, lmSelector);
          Result := True;
        end;
      end;
    1:
      begin
        if Attempt then
        begin
          if GetStateOr(crClosed) then
          begin
            SayToDialogFmt('Переезд %s для движения автогужевого транспорта закрыт.', [Caption]);
            Result := True;
          end;
        end else
        begin
          Result := True;
        end;
      end;
    end;
  end;
end;

{ TCrossingOpenGateTask }

class function TCrossingOpenGateTask.ActualForWorker(W: TWorker): Boolean;
begin
  {with Pult.CrossingByWorker(W) do
  begin
    Result := IsNear and GetStateOr(crClosed or crBeamClosed) and not GetStateOr(crAccidentTask);
  end;}
end;

function TCrossingOpenGateTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
        if GetStateOr(crClosed) then
        begin
          {if HasVehicleOnCrossing then
          begin
            SayToDialogFmt('%s, я не имею права открыть переезд %s, так как он занят подвижным составом.', [Myself.WorkerPost, Caption]);
            Result := True;
          end else
          begin
            if GetStateOr(crAccidentTask) then
            begin
              SayToDialogFmt('%s, я не имею права открыть переезд %s, так как он заблокирован автогужевым транспортным средством.',
              [Myself.WorkerPost, Caption]);
              Result := True;
            end else
            begin
              if ApproachCount>0 then
              begin
                SayToDialogFmt('Переезд %s замкнут участком приближения.', [Caption]);
                Result := True;
              end else
              begin
                CommandOk(Format('открыть переезд %s для движения автогужевого транспорта.', [Caption]));
                OpenClick(False);
                GotoNextStep(5, 7);
              end;
            end;
          end;}
        end else
        begin
          if GetStateOr(crBeamClosed) then
          begin
            CommandOk(Format('открыть горизонтально-поворотные шлагбаумы переезда %s для движения автогужевого транспорта.', [Caption]));
          end;
          GotoNextStep(1, 2);
        end;
      end;
    1:
      begin
        if GetStateOr(crBeamClosed) then
        begin
          AddTask(66, lmSelector);
        end else
        begin
          if not GetStateOr(crClosed) then
          begin
            SayToDialogFmt('Переезд %s для движения автогужевого транспорта открыт.', [Caption]);
          end;
        end;
        Result := True;
      end;
    end;
  end;
end;

{ TSwitchWorkingTask }

procedure TSwitchWorkingTask.AfterResultText;
var
  I: Integer;
begin
  I := 78;  {Потом удалить!}
  if Assigned(LoudSpeakingTalk) then
  begin
{    I := }
  end else
  begin
    I := IfThen(Worker.DistanceToWorkPlace<Worker.DistanceToMe, 79, 78);
  end;
  AddTask(I, lmFaceToFace).Data.Add(ResultText);
  inherited AfterResultText;
end;

procedure TSwitchWorkingTask.BeforeDeleting;
var
  I: Integer;
begin
  I := MaintainedSwitchID;
  while I<Data.Count do
  begin
{    Switch(I).ClearState(swCrankHandleTask); }
    Inc(I, SwitchDataSize);
  end;
  inherited BeforeDeleting;
end;

procedure TSwitchWorkingTask.FillObjectList(List: TStrings);
begin
{  Pult.FillSwitchList2(List, swCrankHandleTask); }
end;

procedure TSwitchWorkingTask.GoToNearestSwitch(AMin, AMax: Integer);
begin
  if GetStateOr(taPairedSwitchNeeded) then
  begin
{    Data[MaintainedSwitchID] := IntToStr(MaintainedSwitch.Paired.ID); }
  end else
  begin
    FindNearestSwitch;
  end;
{  IfThenState(MaintainedSwitch.HasPaired and not GetStateOr(taPairedSwitchNeeded), taPairedSwitchNeeded); }
{  Worker.GoToPoint(MaintainedSwitch.Coordinate); }
  GotoNextStep(AMin, AMax);
end;

{function TSwitchWorkingTask.IsEPMTypeActual(T: TEPMTypes): Boolean;
var
  I: Integer;
begin
  I := MaintainedSwitchID;
  repeat
    Result := (Switch(I).EPMType = T);
    Inc(I, SwitchDataSize);
  until (not Result) or (I = Data.Count);
end; }

{function TSwitchWorkingTask.IsEPMTypeActualText(T: TEPMTypes): String;
var
  I: Integer;
begin
  Result := '';
  I := MaintainedSwitchID;
  repeat
    with Switch(I) do
    begin
      if EPMType<>T then
      begin
        if Result = '' then
        begin
          Result := Caption;
        end else
        begin
          Result := Format('%s, %s', [Result, Caption]);
        end;
      end;
    end;
    Inc(I, SwitchDataSize);
  until I = Data.Count;
end; }

procedure TSwitchWorkingTask.LeaveSwitch;
begin
{  MaintainedSwitch.ClearState(swCrankHandleTask); }
  if not GetStateOr(taPairedSwitchNeeded) then
  begin
    DeleteData(MaintainedSwitchID, SwitchDataSize);
  end;
end;

function TSwitchWorkingTask.MaintainedSwitch: TSwitch;
begin
  Result := Switch(MaintainedSwitchID);
end;

function TSwitchWorkingTask.SayOrAdd: Boolean;
begin
  Result := not GetStateOr(taPairedSwitchNeeded);
end;

function TSwitchWorkingTask.SearchNearestSwitchID: Integer;
var
  L, LMin: Double;
  I: Integer;
begin
  I := MaintainedSwitchID;
  Result := I;
  LMin := 0;
  repeat
{    L := Worker.DistanceTo(Switch(I).Coordinate); }
    if (I = MaintainedSwitchID) or (L<LMin) then
    begin
      LMin := L;
      Result := I;
    end;
    Inc(I, SwitchDataSize);
  until I>Data.Count-1;
end;

{ TCrankHandleSwitchingTask }

class function TCrankHandleSwitchingTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := W.HasCrankHandle and (W.PadlocksCount>0);
end;

procedure TCrankHandleSwitchingTask.AnswerNo;
begin
  Inherited AnswerNo;
  case Step of
  2:
    begin
      GoToStep(9, 1, 2);
    end;
  end;
end;

procedure TCrankHandleSwitchingTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(1, 2);
end;

function TCrankHandleSwitchingTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if (Worker.PadlocksCount+PadlocksOnSwitchesCount<NumberData(2)) then
      begin
        SayToDialogFmt('%s, не могу выполнить Ваше задание, так как мне выдано только %s.',
        [Myself.PostAndNameShort, TPadlock.CountGenitiveCaseStr(Worker.PadlocksCount)]);
        Result := True;
      end else
      begin
        if HasAllPadlocks then
        begin
          CommandOk(Format('перевести следующие стрелки в требуемое положение:  %s;  и запереть их на закладку и навесной замок.', [List]));
          GotoNextStep(1, 2);
        end else
        begin
          SayToDialogFmt('Не могу выполнить Ваше задание, так как у меня нет ключей от следующих стрелок:  %s.', [HasAllPadlocksText]);
          Result := True;
        end;
      end;
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
      WaitWalking;
    end;
  3:
    begin
      with MaintainedSwitch do
      begin
{        if GetStateOr(swTrailed) then
        begin
          SayOrAddToResultText(Format('Движение поездов по стрелке %s и её перевод невозможен, так как имеется последствия взреза.', [Caption]));
          GoToStep(7, 1, 2);
        end else
        begin
          if GetStateOr(swClamp) then
          begin
            SayOrAddToResultText(Format('Стрелку %s перевести в заданное положение невозможно, так как её прижатый остряк закреплён типовой скобой.',
            [Caption]));
            GoToStep(7, 1, 2);
          end else
          begin
            if OccupiedByVehicle then
            begin
              SayOrAddToResultText(Format('Стрелку %s перевести невозможно, так как её остряки заняты подвижным составом.', [Caption]));
              GoToStep(7, 1, 2);
            end else
            begin
{              FlapDown; }
              if SwitchBlades1.BladesState = MaintainedSwitchState then
              begin
                GoToStep(6, 1, 2);
              end else
              begin
                if HasPadlock then
                begin
                  PadlockRemove(Worker);
                  GotoNextStep(4, 5);
                end else
                begin
                  GotoNextStep(1, 2);
                end;
              end;
            end;
          end;
        end; }
      end;
    end;
  4:
    begin
      with MaintainedSwitch do
      begin
{        StartManual(MaintainedSwitchState); }
{        if EPMType = pmElectrical then
        begin
          GotoNextStep(7, 9);
        end else
        begin
          GoToStep(6, 1, 2);
        end; }
      end;
    end;
  5:
    begin
{      MaintainedSwitch.StopManual; }
      GotoNextStep(3, 6);
    end;
  6:
    begin
      with MaintainedSwitch do
      begin
{        PadlockSet(Worker); }
        GotoNextStep(5, 8);
        //SayOrAddToResultText(FullInfo(False, Self.Worker));
      end;
    end;
  7:
    begin
      LeaveSwitch;
      if Data.Count = MaintainedSwitchID then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;

procedure TCrankHandleSwitchingTask.FindNearestSwitch;
var
  M: Integer;
begin
  if BooleanData(0) then
  begin
    M := SearchNearestSwitchID;
    if M<>MaintainedSwitchID then
    begin
      Data.Insert(MaintainedSwitchID, Data[M]);
      Data.Insert(MaintainedSwitchID+1, Data[M+2]);
      DeleteData(M+2, 2);
    end;
  end;
end;

function TCrankHandleSwitchingTask.FirstPhrase: String;
begin
  Result := Format('%s, переведите указанные стрелки курбелем в требуемое положение:  %s;  и заприте их на закладку и навесной замок.', [Worker.PostAndNameShort, List]);
end;

function TCrankHandleSwitchingTask.HasAllPadlocks: Boolean;
var
  I: Integer;
begin
  I := MaintainedSwitchID;
  repeat
    with Switch(I) do
    begin
{      Result := (not HasPadlock) or (Padlock.KeyOwner = Self.Worker)}
    end;
    Inc(I, SwitchDataSize);
  until (not Result) or (I = Data.Count);
end;

function TCrankHandleSwitchingTask.HasAllPadlocksText: String;
var
  I: Integer;
begin
  Result := '';
  I := MaintainedSwitchID;
  repeat
    with Switch(I) do
    begin
{      if HasPadlock and (Padlock.KeyOwner<>Self.Worker) then
      begin
        if Result = '' then
        begin
          Result := Caption;
        end else
        begin
          Result := Format('%s, %s', [Result, Caption]);
        end;
      end; }
    end;
    Inc(I, SwitchDataSize);
  until I = Data.Count;
end;

function TCrankHandleSwitchingTask.List: String;
var
  I: Integer;
begin
  Result := '';
  I := MaintainedSwitchID;
  repeat
{    Result := Format('%s, %s в %s', [Result, Switch(I).FullCaption, SwitchStateText(I+1)]); }
    Inc(I, SwitchDataSize);
  until I = Data.Count;
  Delete(Result, 1, 2);
end;

class function TCrankHandleSwitchingTask.MaintainedSwitchID: SmallInt;
begin
  Result := 3;
end;

function TCrankHandleSwitchingTask.MaintainedSwitchState: TSwitchStates;
begin
  Result := SwitchStates(MaintainedSwitchID);
end;

function TCrankHandleSwitchingTask.PadlocksOnSwitchesCount: SmallInt;
var
  I: Integer;
begin
  Result := 0;
  I := MaintainedSwitchID;
  repeat
{    if Switch(I).HasPadlock then
    begin
      Inc(Result);
    end; }
    Inc(I, SwitchDataSize);
  until I = Data.Count;
end;

class function TCrankHandleSwitchingTask.SwitchDataSize: SmallInt;
begin
  Result := 2;
end;

{ TGoToBaseTask }

class function TGoToBaseTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := not W.OnWorkPlace and not W.GetStateOr(woGoToBase);
end;

procedure TGoToBaseTask.BeforeDeleting;
begin
  with Worker do
  begin
    ClearState(woGoToBase);
    if WithMe then
    begin
      ClearState(woGoToPost);
    end;
  end;
  inherited BeforeDeleting;
end;

procedure TGoToBaseTask.BeforeStarting;
begin
  with Worker do
  begin
    SetState(woGoToBase);
    if WithMe then
    begin
      SetState(woGoToPost);
    end;
  end;
end;

function TGoToBaseTask.CanBreak: Boolean;
begin
  with Worker do
  begin
    Result := (Step>0) and not PointsEqual(DestinationPoint, WorkPlace.BasePoint);
  end;
end;

function TGoToBaseTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if Worker.OnWorkPlace then
      begin
        SayToDialog('Я нахожусь на рабочем месте.');
        Result := True;
      end else
      begin
        CommandOk('возвращаюсь на рабочее место.');
        Worker.GoToWorkPlace;
        GotoNextStep(1, 2);
      end;
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialogFmt('Я вернул%s на рабочее место.', [Worker.MaleOrFemale(0)]);
      Result := True;
    end;
  end;
end;

{ TSwitchWalkingTask }

procedure TSwitchWalkingTask.FindNearestSwitch;
var
  M: Integer;
begin
  if BooleanData(0) then
  begin
    M := SearchNearestSwitchID;
    if M<>MaintainedSwitchID then
    begin
      Data.Insert(MaintainedSwitchID, Data[M]);
      DeleteData(M+1, 1);
    end;
  end;
end;

function TSwitchWalkingTask.List: String;
var
  I: Integer;
begin
  Result := '';
  for I := MaintainedSwitchID to Data.Count-1 do
  begin
    //Result := Format('%s, %s', [Result, Switch(I).FullCaption]);
  end;
  Delete(Result, 1, 2);
end;

class function TSwitchWalkingTask.MaintainedSwitchID: SmallInt;
begin
  Result := 2;
end;

class function TSwitchWalkingTask.SwitchDataSize: SmallInt;
begin
  Result := 1;
end;

{ TCrankHandleCloseTask }

procedure TCrankHandleCloseTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(6, 1, 2);
end;

procedure TCrankHandleCloseTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(1, 2);
end;

function TCrankHandleCloseTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with MaintainedSwitch do
      begin
{        if IsEPMTypeActual(pmElectrical) then
        begin
          CommandOk(Format('поднять курбельные заслонки в электроприводах следующих стрелок:  %s.', [List]));
          GotoNextStep(1, 2);
        end else
        begin
          SayToDialogFmt('Не могу выполнить Ваше задание, так как следующие стрелки не имеют электроприводов:  %s.',
          [IsEPMTypeActualText(pmElectrical)]));
          Result := True;
        end; }
      end;
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
      WaitWalking;
    end;
  3:
    begin
      with MaintainedSwitch do
      begin
{        if GetStateOr(swCrankHandle) then
        begin
          GotoNextStep(3, 6);
        end else
        begin
          SayOrAddToResultText(Format('Курбельная заслонка на стрелке %s не была опущена.', [Caption]));
          GoToStep(6, 1, 2);
        end; }
      end;
    end;
  4:
    begin
{      MaintainedSwitch.FlapUp; }
      GotoNextStep(3, 6);
    end;
  5:
    begin
      SayOrAddToResultText(Format('Курбельная заслонка на стрелке %s поднята.', [MaintainedSwitch.Caption]));
      GotoNextStep(1, 2);
    end;
  6:
    begin
      LeaveSwitch;
      if Data.Count = 2 then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;


function TCrankHandleCloseTask.FirstPhrase: String;
begin
  Result := Format('%s, поднимите курбельные заслонки в электроприводах указанных стрелок:  %s.', [Worker.PostAndNameShort, List])
end;

{ TGoToSwitchTask }

class function TGoToSwitchTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := not W.GetStateOr(woGoToSwitch);
end;

procedure TGoToSwitchTask.BeforeDeleting;
begin
  Worker.ClearState(woGoToSwitch);
  inherited BeforeDeleting;
end;

procedure TGoToSwitchTask.BeforeStarting;
begin
  Worker.SetState(woGoToSwitch);
end;

function TGoToSwitchTask.CanBreak: Boolean;
begin
  Result := (Step > 0) and not PointsEqual(Worker.DestinationPoint, SwitchGear(0).Derailer1.TrackNode.Coordinate);
end;

function TGoToSwitchTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with SwitchGear(0) do
      begin
        if Self.Worker.IsRadioOk then
        begin
          CommandOk(Format('выйти к стрелке %s и ждать дальнейших указаний.', [Caption]));
          Self.Worker.GoToPoint(Derailer1.TrackNode.Coordinate);
          GotoNextStep(1, 2);
        end else
        begin
          SayToDialogFmt('%s, находясь на стрелке %s, я не смогу связаться я вами для получения дальнейших указаний.',
          [Myself.FirstLastName, Caption]);
          Result := True;
        end;
      end;
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialogFmt('Я приш%s на стрелку %s. Жду дальнейших указаний.', [Worker.MaleOrFemale(1), SwitchGear(0).Caption]);
      AddTask(55, LastMessage);
      Result := True;
    end;
  end;
end;

procedure TGoToSwitchTask.FillObjectList(List: TStrings);
begin
  MainModel.SwitchGearList.FillObjectsList(List, 0, nil);
end;

function TGoToSwitchTask.FirstPhrase: String;
begin
  Result := Format('%s, выйдите на поле к стрелке %s и ждите дальнейших указаний.', [Worker.PostAndNameShort, SwitchGear(0).Caption])
end;

{ TGoToSignalDeviceTask }

class function TGoToSignalDeviceTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := not W.GetStateOr(woGoToSignalDevice);
end;

procedure TGoToSignalDeviceTask.BeforeDeleting;
begin
  Worker.ClearState(woGoToSignalDevice);
  inherited BeforeDeleting;
end;

procedure TGoToSignalDeviceTask.BeforeStarting;
begin
  Worker.SetState(woGoToSignalDevice);
end;

function TGoToSignalDeviceTask.CanBreak: Boolean;
begin
  Result := (Step>0) and not PointsEqual(Worker.DestinationPoint, SignalDevice(0).TrackNode.Coordinate);
end;

function TGoToSignalDeviceTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with SignalDevice(0) do
      begin
        if Worker.IsRadioOk then
        begin
          CommandOk(Format('выйти к светофору %s и ждать дальнейших указаний.', [Caption]));
          Worker.GoToPoint(TrackNode.Coordinate);
          GotoNextStep(1, 2);
        end else
        begin
          SayToDialogFmt('%s, находясь у светофора %s, я не смогу связаться я вами для получения дальнейших указаний.',
          [Myself.FirstLastName, Caption]);
          Result := True;
        end;
      end;
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialogFmt('Я приш%s к светофору %s. Жду дальнейших указаний.', [Worker.MaleOrFemale(1), SignalDevice(0).Caption]);
      AddTask(55, LastMessage);
      Result := True;
    end;
  end;
end;

procedure TGoToSignalDeviceTask.FillObjectList(List: TStrings);
begin
  MainModel.SignalDeviceList.FillObjectsList(List, 1, nil);
end;

function TGoToSignalDeviceTask.FirstPhrase: String;
begin
  Result := Format('%s, выйдите на поле к светофору %s и ждите дальнейших указаний.', [Worker.PostAndNameShort, SignalDevice(0).Caption]);
end;

{ TGoToPostTask }

class function TGoToPostTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := not W.OnMyWorkPlace and not W.GetStateOr(woGoToPost);
end;

procedure TGoToPostTask.BeforeDeleting;
begin
  with Worker do
  begin
    ClearState(woGoToPost);
    if WithMe then
    begin
      ClearState(woGoToBase);
    end;
  end;
  inherited BeforeDeleting;
end;

procedure TGoToPostTask.BeforeStarting;
begin
  with Worker do
  begin
    SetState(woGoToPost);
    if WithMe then
    begin
      SetState(woGoToBase);
    end;
  end;
end;

function TGoToPostTask.CanBreak: Boolean;
begin
  Result := (Step>0) and not PointsEqual(Worker.DestinationPoint, MySelf.WorkPlace.BasePoint);
end;

function TGoToPostTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if Worker.OnMyWorkPlace then
      begin
        SayToDialog('Я уже нахожусь в помещении дежурного по станции.');
        Result := True;
      end else
      begin
        CommandOk('зайти в помещение дежурного по станции.');
        Worker.GoToMyWorkPlace;
        GotoNextStep(1, 2);
      end;
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialogFmt('Я прибыл%s по вашему распоряжению.', [Worker.MaleOrFemale(2)]);
      Result := True;
    end;
  end;
end;

{ ReceiveCrankHandleTask }

class function TGiveCrankHandleTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := not W.HasCrankHandle and W.OnInventory(itCrankHandles); }
end;

function TGiveCrankHandleTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      //Pult.GiveCrankHandle(Worker);
      GotoNextStep(1, 2);
    end;
  1:
    begin
      with MainModel.CrankHandleList do
      begin
        SayToDialogFmt('Я взял%s курбельную рукоятку № %s.', [Worker.MaleOrFemale(2), Items[IndexOfByWorker(Worker)].Caption]);
      end;
      Result := True;
    end;
  end;
end;

{ ReturnCrankHandleTask }

class function TReturnCrankHandleTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := W.HasCrankHandle and W.OnInventory(itCrankHandles); }
end;

function TReturnCrankHandleTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with MainModel.CrankHandleList, Items[IndexOfByWorker(Worker)] do
      begin
        ReturnToInventory;
        Data.Add(Caption);
      end;
      GotoNextStep(1, 2);
    end;
  1:
    begin
      SayToDialogFmt('Я возвратил%s курбельную рукоятку № %s.', [Worker.MaleOrFemale(2), Data[0]]);
      Result := True;
    end;
  end;
end;

{ TCrankHandlesSetSealsTask }

function TCrankHandlesSetSealsTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnMyWorkPlace(4, 10, 'опломбировать курбельные рукоятки.');
    end;
  1:
    begin
{      if Worker.OnPost then
      begin
        if Pult.NonSealedCrankHandlesCount = 0 then
        begin
          SayToDialog('Все пломбы на курбельных рукоятках находятся на своих местах.');
          Result := True;
        end else
        begin
          SayToDialog('Приступаю к опломбированию курбельных рукояток.');
          GotoNextStep(15, 20);
        end;
      end; }
    end;
  2:
    begin
      with Pult do
      begin
        //SetSealToCrankHandle;
        {if NonSealedCrankHandlesCount = 0 then
        begin
          GotoNextStep(2, 3);
        end else
        begin
          RepeatStep(15, 20);
        end;}
      end;
    end;
  3:
    begin
      SayToDialog('Опломбирование курбельных рукояток завершено.');
      Result := True;
    end;
  end;
end;

{ TPadlockTask }

function TPadlockTask.CurrentInventory: TInventoryStorage;
begin
  Result := Environment.InventoryStorageList.ByWorkerOnInventory(Worker, itPadlocks) as TInventoryStorage;
  if not Assigned(Result) then
  begin
    Result := Environment.InventoryStorageList.ByWorkerOnInventory(Myself, itPadlocks) as TInventoryStorage;
  end;
end;

{ TGivePadlocksTask }

function TGivePadlocksTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      if Worker.OnInventory(itPadlocks) then
      begin
        with CurrentInventory do
        begin
          if AvaiableItemsCount = 0 then
          begin
            SayToDialogFmt('%s, не могу выполнить ваше задание, так как в инвентаре %s навесных замков нет.', [Myself.Post, Caption]));
            Result := True;
          end else
          begin
            if AvaiableItemsCount<NumberData(0) then
            begin
              SayToDialogFmt('%s, не могу выполнить ваше задание, так как в инвентаре %s имеется всего %s.',
              [Myself.Post, Caption, TPadlock.CountGenitiveCaseStr(AvaiableItemsCount)]));
              Result := True;
            end else
            begin
              CommandOk(Format('взять в инвентаре %s %s.', [Caption, TPadlock.CountGenitiveCaseStr(NumberData(0))]));
              AddData(0);
              GotoNextStep(5, 8);
            end;
          end;
        end;
      end else
      begin
        SayToDialogFmt('%s, не могу выполнить ваше задание, так как нахожусь на поле.', [Myself.Post]));
        Result := True;
      end; }
    end;
  1:
    begin
      if CurrentInventory.AvaiableItemsCount = 0 then
      begin
        GotoNextStep(1, 2);
      end else
      begin
        //Pult.GivePadlock(Worker, CurrentInventory);
        IncData(1);
        if NumberData(0) = NumberData(1) then
        begin
          GotoNextStep(5, 8);
        end else
        begin
          RepeatStep(2, 5);
        end;
      end;
    end;
  2:
    begin
      if NumberData(0)<>NumberData(1) then
      begin
        SayToDialogFmt('Из указанных %s мною получено только %s.',
        [WordCase1(NumberData(0), 'штук', 5), TPadlock.CountGenitiveCaseStr(NumberData(1))]);
      end else
      begin
        SayToDialogFmt('Из инвентаря %s мною взято %s.', [CurrentInventory.Caption, TPadLock.CountGenitiveCaseStr(NumberData(0))]);
      end;
      Result := True;
    end;
  end;
end;

function TGivePadlocksTask.FirstPhrase: String;
begin
  Result := Format('%s, возьмите %s.', [Worker.PostAndNameShort, TPadLock.CountGenitiveCaseStr(NumberData(0))]);
end;

{ TReturnPadlocksTask }

class function TReturnPadlocksTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := (W.PadlocksCount>0);
end;

function TReturnPadlocksTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with Worker do
      begin
        if PadlocksCount = 0 then
        begin
          SayToDialog('Не могу выполнить Ваше задание, так как мною не были получены навесные замки.');
          Result := True;
        end else
        begin
{          if OnInventory(itPadlocks) then
          begin
            if PadlocksCount(CurrentInventory) = 0 then
            begin
              SayToDialogFmt('%s, у меня на руках нет навесных замков из инвентаря %s.', [Myself.Post, CurrentInventory.Caption]));
              Result := True;
            end else
            begin
              If NumberData(0)>PadlocksCount(CurrentInventory) then
              begin
                SayToDialogFmt('Не могу выполнить Ваше задание, так как из инвентаря %s мной было взято только %s.',
                [CurrentInventory.Caption, TPadLock.CountGenitiveCaseStr(PadlocksCount(CurrentInventory))]));
                Result := True;
              end else
              begin
                CommandOk(Format('возвратить в инвентарь %s %s.', [CurrentInventory.Caption, TPadLock.CountGenitiveCaseStr(NumberData(0))]));
                DuplicateData(0);
                GotoNextStep(5, 8);
              end;
            end;
          end else
          begin
            SayToDialogFmt('%s, не могу выполнить ваше задание, так как нахожусь на поле.', [Myself.Post]));
            Result := True;
          end; }
        end;
      end;
    end;
  1:
    begin
      //Pult.ReturnPadlock(Worker, CurrentInventory);
      DecData(0);
      if NumberData(0) = 0 then
      begin
        GotoNextStep(5, 8);
      end else
      begin
        RepeatStep(1, 2);
      end;
    end;
  2:
    begin
      SayToDialogFmt('%s, в инвентарь %s мною возвращено %s.%s',
      [Myself.WorkerPost, CurrentInventory.Caption, TPadLock.CountGenitiveCaseStr(NumberData(1)),
      IfThen(Worker.PadlocksCount>0, Format(' У меня осталось %s.', [TPadLock.CountGenitiveCaseStr(Worker.PadlocksCount)]), '')]);
      Result := True;
    end;
  end;
end;

function TReturnPadlocksTask.FirstPhrase: String;
begin
  Result := Format('%s, возвратите %s.', [Worker.PostAndNameShort, TPadLock.CountGenitiveCaseStr(NumberData(0))]);
end;

{ TPadlockRemoveTask }

procedure TPadlockRemoveTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(6, 1, 2);
end;

procedure TPadlockRemoveTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(1, 2);
end;

function TPadlockRemoveTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if HasAllPadlocks then
      begin
        CommandOk(Format('снять закладки и навесные замки на стрелках:  %s.', [List]));
        GotoNextStep(1, 2);
      end else
      begin
        SayToDialogFmt('Не могу выполнить Ваше задание, так как у меня нет ключей от следующих стрелок:  %s.', [HasAllPadlocksText]);
        Result := True;
      end;
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
      WaitWalking;
    end;
  3:
    begin
      with MaintainedSwitch do
      begin
{        if HasPadlock then
        begin
          GotoNextStep(3, 6);
        end else
        begin
          SayOrAddToResultText(Format('Стрелка %s не была заперта на закладку и навесной замок.', [Caption]));
          GoToStep(6, 1, 2);
        end; }
      end;
    end;
  4:
    begin
{      MaintainedSwitch.PadlockRemove(Worker); }
      GotoNextStep(3, 6);
    end;
  5:
    begin
      //SayOrAddToResultText(MaintainedSwitch.FullInfo(True, Worker));
      GotoNextStep(1, 2);
    end;
  6:
    begin
      LeaveSwitch;
      if Data.Count = 2 then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;

function TPadlockRemoveTask.FirstPhrase: String;
begin
  Result := Format('%s, снимите закладки и навесные замки с указанных стрелок:  %s.', [Worker.PostAndNameShort, List])
end;

function TPadlockRemoveTask.HasAllPadlocks: Boolean;
var
  I: Integer;
begin
  I := MaintainedSwitchID;
  repeat
    with Switch(I) do
    begin
{      Result := (HasPadlock and (Padlock.KeyOwner = Self.Worker))}
    end;
    Inc(I, SwitchDataSize);
  until (not Result) or (I = Data.Count);
end;

function TPadlockRemoveTask.HasAllPadlocksText: String;
var
  I: Integer;
begin
  Result := '';
  I := MaintainedSwitchID;
  repeat
    with Switch(I) do
    begin
{      if (not HasPadlock) or (Padlock.KeyOwner<>Self.Worker) then
      begin
        if Result = '' then
        begin
          Result := Caption;
        end else
        begin
          Result := Format('%s, %s', [Result, Caption]);
        end;
      end; }
    end;
    Inc(I, SwitchDataSize);
  until I = Data.Count;
end;

{ TLocalAreaOnTask }

class function TLocalAreaOnTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := W.OnBase and W.HasSwitchTower; }
end;

function TLocalAreaOnTask.CanBreak: Boolean;
begin
  Result := MainStructure.PowerPanel.PowerState<psAC;
end;

function TLocalAreaOnTask.DoStep: Boolean;
var
  L: TLocalArea;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('взять стрелки на местное управление по варианту %s.', [LocalArea(0).Caption]));
      GotoNextStep(2, 5);
    end;
  1:
    begin
      L := LocalArea(0);
      while L.HasPreviousLocalArea and L.PreviousLocalArea.GetStateOr(laButton2NotPressed) do
      begin
        L := L.PreviousLocalArea;
      end;
      L.Perception;
      if L = LocalArea(0) then
      begin
        GotoNextStep(3, 5);
      end else
      begin
        RepeatStep(2, 3);
      end;
    end;
  2:
    begin
      SayToDialogFmt('Я принял%s местное управление стрелками по варианту %s.', [Worker.MaleOrFemale(2), LocalArea(0).Caption]);
      Result := True;
    end;
  end;
end;

procedure TLocalAreaOnTask.FillObjectList(List: TStrings);
begin
  with MainModel.SwitchTowerList do
  begin
{    Items[IndexOfByWorker(W)].FillLocalAreas(List, laButton2NotPressed); }
  end;
end;

function TLocalAreaOnTask.FirstPhrase: String;
begin
  Result := Format('%s, возьмите стрелки на местное управление по варианту %s.', [Worker.PostAndNameShort, LocalArea(0).Caption]);
end;

{ TLocalAreaOffTask }

class function TLocalAreaOffTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := W.OnBase and W.HasSwitchTower; }
end;

function TLocalAreaOffTask.CanBreak: Boolean;
begin
  Result := MainStructure.PowerPanel.PowerState<psAC;
end;

function TLocalAreaOffTask.DoStep: Boolean;
var
  L: TLocalArea;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('возвратите стрелки на центральное управление по варианту %s.', [LocalArea(0).Caption]));
      GotoNextStep(2, 5);
    end;
  1:
    begin
      L := LocalArea(0);
      while L.HasNextLocalArea and L.NextLocalArea.GetStateOr(laButton2Pressed) do
      begin
        L := L.NextLocalArea;
      end;
      if L.HasPreviousLocalArea then
      begin
        AddTaskAndWait(-1, 82).AddObjectID(L);
      end else
      begin
        L.Perception;
      end;
      if L = LocalArea(0) then
      begin
        GotoNextStep(3, 5);
      end else
      begin
        RepeatStep(2, 3);
      end;
    end;
  2:
    begin
      SayToDialogFmt('Я возвратил%s управление стрелками по варианту %s.', [Worker.MaleOrFemale(2), LocalArea(0).Caption]);
      Result := True;
    end;
  end;
end;

procedure TLocalAreaOffTask.FillObjectList(List: TStrings);
begin
  with MainModel.SwitchTowerList do
  begin
{    Items[IndexOfByWorker(W)].FillLocalAreas(List, laButton2Pressed); }
  end;
end;

function TLocalAreaOffTask.FirstPhrase: String;
begin
  Result := Format('%s, возвратите стрелки на центральное управление по варианту %s.', [Worker.PostAndNameShort, LocalArea(0).Caption]);
end;

{ TDummySwitchOnTask }

class function TDummySwitchOnTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainStructure.PowerPanel.PowerState = psAC;
end;

procedure TDummySwitchOnTask.AnswerNo;
begin
  inherited AnswerNo;
  GotoNextStep(3, 5);
end;

function TDummySwitchOnTask.AnswerPhraseYes: String;
begin
  case Step of
  2:
    begin
      //Result := Format('%s, потеряла контроль стрелка %s.', [Worker.FirstLastName, Switch(2).FullCaption]);
    end;
  9:
    begin
      Result := inherited AnswerPhraseYes;
    end;
  end;
end;

procedure TDummySwitchOnTask.AnswerYes;
begin
  inherited AnswerYes;
  case Step Of
  2:
    begin
      GotoNextStep(3, 5);
    end;
  9:
    begin
{      Worker.GoToPost; }
      GoToStep(12, 1, 2);
    end;
  end;
End;

procedure TDummySwitchOnTask.Call;
begin
  inherited Call;
  case Step of
  2:
    begin
      PutQuestion(2);
    end;
  9:
    begin
      //PutQuestion(3, Format(QuestionIdentifiers[3].QuestionDialogText, [Switch(0).FullCaption]));
    end;
  end;
end;

function TDummySwitchOnTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with Switch(0) do
      begin
{        if EPMType = pmElectrical then
        begin
          Result := CheckWorkerOnBase(20, 35, Format('выключить из централизации стрелку %s %s.', [FullCaption,
          SignallingMethod(BooleanData(1))]));
        end else
        begin
          SayToDialogFmt('Стрелку %s выключить из централизации невозможно, так как она не оборудована электроприводом.', [FullCaption]));
          Result := True;
        end; }
      end;
    end;
  1:
    begin
{      if Worker.OnBase then
      begin
        with Switch(0) do
        begin
          if GetStateOr(swNonCircuit) then
          begin
            SayToDialogFmt('Стрелка %s уже выключена из централизации %s.', [FullCaption, SignallingMethod(GetStateOr(swDummy))]));
            Result := True;
          end else
          begin
            if BooleanData(1) and Pult.DummySwitch.SwitchAssigned then
            begin
              SayToDialogFmt('Не могу выключить из централизации стрелку %s %s, так как макет установлен на стрелку %s.',
              [FullCaption, SignallingMethod(True), Pult.DummySwitch.Switch.FullCaption]));
              Result := True;
            end else
            begin
              Region.SetState(rnDummySetting);
              CircuitOff;
              GotoNextStep(5, 7);
            end;
          end;
        end;
      end; }
    end;
  2:
    begin
      CallMe;
    end;
  3:
    begin
{      if (Switch(0) = Switch(2)) or (Switch(0).HasPaired and (Switch(0).Paired = Switch(2))) then
      begin
        GoToStep(6, 3, 5);
      end else
      begin
        CommandOk(Format('ошибочно потеряла контроль стрелка %s. Ждите появления контроля её положения.',
        [Switch(2).FullCaption]));
        GotoNextStep(25, 45);
      end; }
    end;
  4:
    begin
{      Switch(0).CircuitOn; }
      GotoNextStep(10, 19);
    end;
  5:
    begin
      {SayToDialogFmt('Контроль положения стрелка %s восстановлен. Продолжаю выключать из централизации стрелку %s.',
      [Switch(2).FullCaption, Switch(0).FullCaption]);}
      DeleteData(2, 1);
      GoToStep(1, 3, 6);
    end;
  6:
    begin
      with Switch(0) do
      begin
        if BooleanData(1) then
        begin
          {SayToDialogFmt('Стрелка %s выключена из централизации. Приступаю к установке макета.', [FullCaption]);
          GotoNextStep(30, 55);}
        end else
        begin
{          SayToDialogFmt('Стрелка %s выключена из централизации %s.', [FullCaption, TSwitch.SignallingMethod(False)])); }
{          Region.ClearState(rnDummySetting); }
          Result := True;
        end;
      end;
    end;
  7:
    begin
{      Pult.DummySwitch.Attach(Switch(0)); }
      GotoNextStep(5, 11);
    end;
  8:
    begin
      //SayToDialogFmt('%s, убедитесь в исправном действии макета, установленного на стрелку %s.', [Myself.PostAndNameShort, Switch(0).FullCaption]);
      GotoNextStep(40, 50);
    end;
  9:
    begin
      CallMe;
    end;
  10:
    begin
      //CommandOk(Format('макет на стрелке %s работает некорректно. Дождитесь устранения неисправности макета.', [Switch(0).FullCaption]));
      GotoNextStep(5, 12);
    end;
  11:
    begin
{      Pult.DummySwitch.Detach; }
      GoToStep(7, 55, 85);
    end;
  12:
    begin
{      if Worker.OnPost then
      begin
        Switch(0).SetState2(swLampsEjected);
        GotoNextStep(5, 8);
      end; }
    end;
  13:
    begin
      with Switch(0) do
      begin
{        SayToDialogFmt('Стрелка %s выключена из централизации %s. Действие макета проверено.',
        [FullCaption, SignallingMethod(True)])); }
{        Region.ClearState(rnDummySetting); }
      end;
      Result := True;
    end;
  end;
end;

procedure TDummySwitchOnTask.FillObjectList(List: TStrings);
begin
{  Pult.FillSwitchList2(List, swCrankHandleTask); }
end;

function TDummySwitchOnTask.FirstPhrase: String;
begin
{  Result := Format('%s, выключите стрелку %s из централизации %s.', [Worker.PostAndNameShort, Switch(0).FullCaption,
  Switch(0).SignallingMethod(BooleanData(1))]); }
end;

{ TDummySwitchOffTask }

class function TDummySwitchOffTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := (MainStructure.PowerPanel.PowerState = psAC) and (Pult.SwitchesOffCount>0); }
end;

procedure TDummySwitchOffTask.AnswerNo;
begin
  inherited AnswerNo;
  case Step of
  6, 11:
    begin
      GotoNextStep(2, 4);
    end;
  end;
end;

procedure TDummySwitchOffTask.AnswerYes;
begin
  inherited AnswerYes;
  case Step of
  6:
    begin
      GoToStep(9, 5, 7);
    end;
  11:
    begin
      GoToStep(14, 2, 4);
    end;
  end;
end;

procedure TDummySwitchOffTask.Call;
begin
  inherited Call;
  case Step of
  6:
    begin
      //PutQuestion(4, Format(QuestionIdentifiers[4].QuestionDialogText, [Switch(0).FullCaption]));
    end;
  11:
    begin
      //PutQuestion(5, Format(QuestionIdentifiers[5].QuestionDialogText, [Switch(0).FullCaption]));
    end;
  end;
end;

function TDummySwitchOffTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with Switch(0) do
      begin
{        if EPMType = pmElectrical then
        begin
          Result := CheckWorkerOnBase(20, 35, Format('включить в централизацию стрелку %s.', [FullCaption]));
        end else
        begin
          SayToDialogFmt('Стрелка %s не оборудована электроприводом и не может быть выключенной из централизации.', [FullCaption]));
          Result := True;
        end; }
      end;
    end;
  1:
    begin
{      if Worker.OnBase then
      begin
        with Switch(0) do
        begin
          if GetStateOr(swNonCircuit) then
          begin
            Region.SetState(rnDummySetting);
            GotoNextStep(5, 7);
          end else
          begin
            SayToDialogFmt('Стрелка %s не была выключена из централизации.', [FullCaption]));
            Result := True;
          end;
        end;
      end; }
    end;
  2:
    begin
      with Switch(0) do
      begin
{        if GetStateOr(swDummy) then
        begin
          Pult.DummySwitch.Detach;
          Self.Worker.GoToPost;
          GotoNextStep(6, 8);
        end else
        begin
          GoToStep(4, 35, 45);
        end; }
      end;
    end;
  3:
    begin
{      if Worker.OnPost then
      begin
        Switch(0).ClearState2(swLampsEjected);
        Worker.GoToBase;
        GotoNextStep(40, 55);
      end; }
    end;
  4:
    begin
{      if Worker.OnBase then
      begin
        Switch(0).CircuitOn;
        GotoNextStep(4, 6);
      end; }
    end;
  5:
    begin
      {SayToDialogFmt('%s, проверьте соответствие фактического положения стрелки %s показаниям контрольных приборов.',
      [Myself.WorkerPost, Switch(0).FullCaption]);}
      GotoNextStep(20, 25);
    end;
  6:
    begin
      CallMe;
    end;
  7:
    begin
      //CommandOk(Format('из-за ошибочных действий фактическое положение стрелки %s не соответствует контролируемому.', [Switch(0).FullCaption]));
      GotoNextStep(10, 25);
    end;
  8:
    begin
{      Switch(0).CircuitOff; }
      GoToStep(4, 50, 65);
    end;
  9:
    begin
      with Switch(0) do
      begin
{        SetState2(swDummySettingThis); }
{        FlapUp; }
      end;
      GotoNextStep(10, 12);
    end;
  10:
    begin
      {SayToDialogFmt('%s, проверьте наличие контроля стрелки %s в обоих положениях и правильность направления её перевода.',
      [Myself.WorkerPost, Switch(0).FullCaption]);}
      GotoNextStep(20, 25);
    end;
  11:
    begin
      CallMe;
    end;
  12:
    begin
{      Switch(0).CircuitOff; }
      GotoNextStep(50, 70);
    end;
  13:
    begin
{      Switch(0).CircuitOn; }
      GoToStep(10, 15, 20);
    end;
  14:
    begin
      with Switch(0) do
      begin
{        ClearState2(swDummySettingThis); }
        {SayToDialogFmt('Стрелка %s включена в централизацию. Контроль на аппарате управления соответствует фактическому положению остряков. Стрелка проверена, работает нормально.',
        [FullCaption]);}
{        Region.ClearState(rnDummySetting); }
      end;
      Result := True;
    end;
  end;
end;

procedure TDummySwitchOffTask.FillObjectList(List: TStrings);
begin
{  Pult.FillSwitchList2(List, swCrankHandleTask); }
end;

function TDummySwitchOffTask.FirstPhrase: String;
begin
  //Result := Format('%s, включите стрелку %s в централизацию.', [Worker.PostAndNameShort, Switch(0).FullCaption]);
end;

{ TClampSetTask }

procedure TClampSetTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(6, 1, 2);
end;

procedure TClampSetTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(1, 2);
end;

function TClampSetTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('закрепить типовой скобой остряки стрелок:  %s.', [List]));
      GotoNextStep(1, 2);
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
      WaitWalking;
    end;
  3:
    begin
      with MaintainedSwitch do
      begin
{        if GetStateOr(swClamp) then
        begin
          SayOrAddToResultText(Format('Остряки стрелки %s уже закреплены типовой скобой.', [Caption]));
          GoToStep(6, 1, 2);
        end else
        begin
          GotoNextStep(15, 18);
        end; }
      end;
    end;
  4:
    begin
      with MaintainedSwitch do
      begin
{        if SwitchBlades1.BladesState = ssNothing then
        begin
          SayOrAddToResultText(Format('Не могу закрепить остряки стрелки %s типовой скобой, так как они не находятся в крайнем положении.', [Caption]));
          GoToStep(6, 1, 2);
        end else
        begin
          SetState(swClamp);
          GotoNextStep(3, 6);
        end; }
      end;
    end;
  5:
    begin
      with MaintainedSwitch do
      begin
{        SayOrAddToResultText(Format('Остряки стрелки %s закреплены типовой скобой %s.', [Caption, SwitchBlades1.BladesStateText])); }
        GotoNextStep(1, 2);
      end;
    end;
  6:
    begin
      LeaveSwitch;
      if Data.Count = 2 then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;

function TClampSetTask.FirstPhrase: String;
begin
  Result := Format('%s, закрепите типовой скобой остряки указанных стрелок:  %s.', [Worker.PostAndNameShort, List])
end;

{ TClampRemoveTask }

procedure TClampRemoveTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(6, 1, 2);
end;

procedure TClampRemoveTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(1, 2);
end;

function TClampRemoveTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('снять типовую скобу со стрелок:  %s.', [List]));
      GotoNextStep(1, 2);
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
      WaitWalking;
    end;
  3:
    begin
      with MaintainedSwitch do
      begin
{        if GetStateOr(swClamp) then
        begin
          GotoNextStep(15, 18);
        end else
        begin
          SayOrAddToResultText(Format('Остряки стрелки %s не были закреплены типовой скобой.', [Caption]));
          GoToStep(6, 1, 2);
        end; }
      end;
    end;
  4:
    begin
      with MaintainedSwitch do
      begin
{        if MotorState = ssNothing then
        begin
          MaintainedSwitch.ClearState(swClamp);
          GotoNextStep(3, 6);
        end else
        begin
          SayOrAddToResultText(Format('Не могу снять типовую скобу со стрелки %s, так как её электродвигатель работает на фрикцию.', [Caption]));
          GoToStep(6, 1, 2);
        end; }
      end;
    end;
  5:
    begin
      SayOrAddToResultText(Format('Закрепление типовой скобой со стрелки %s снято.', [MaintainedSwitch.Caption]));
      GotoNextStep(1, 2);
    end;
  6:
    begin
      LeaveSwitch;
      if Data.Count = 2 then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;

function TClampRemoveTask.FirstPhrase: String;
begin
  Result := Format('%s, снимите закрепление типовой скобой с указанных стрелок:  %s.', [Worker.PostAndNameShort, List])
end;

{ TRedResetTask }

function TRedResetTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GotoNextStep(1, 5);
    end;
  1:
    begin
      //TaskCrew.VehicleEnd.Cab.ResetRedCode;
      Result := True;
    end;
  end;
end;

{ TQuerySwitchStateTask }

function TQuerySwitchStateTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('проверить и доложить фактическое положение остряков следующих стрелок:  %s.', [List]));
      GotoNextStep(1, 2);
    end;
  1:
    begin
      GoToNearestSwitch(5, 7);
    end;
  2:
    begin
{      if Worker.OnDestination then
      begin
        SayOrAddToResultText(MaintainedSwitch.FullInfo(True, Worker));
        GotoNextStep(3, 6);
      end; }
    end;
  3:
    begin
      LeaveSwitch;
      if Data.Count = 2 then
      begin
        Result := True;
        StayOnWayside(1);
      end else
      begin
        GoToStep(1, 1, 2);
      end;
    end;
  end;
end;

function TQuerySwitchStateTask.FirstPhrase: String;
begin
  Result := Format('%s, проверьте и доложите фактическое положение остряков указанных стрелок:  %s.', [Worker.PostAndNameShort, List])
end;

{ TMainPowerPanelOnOffTask }

class function TMainPowerPanelOnOffTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := not MainStructure.FeederPanel.GetStateOr(fpPowerOnOffTask);
end;

procedure TMainPowerPanelOnOffTask.AfterResultText;
begin
  AddTask(78, lmFaceToFace).Data.Add(ResultText);
  inherited AfterResultText;
end;

procedure TMainPowerPanelOnOffTask.BeforeDeleting;
begin
  MainStructure.FeederPanel.ClearState(fpPowerOnOffTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
  inherited BeforeDeleting;
end;

procedure TMainPowerPanelOnOffTask.BeforeStarting;
begin
  MainStructure.FeederPanel.SetState(fpPowerOnOffTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
end;

{ TMainPowerPanelOffTask }

class function TMainPowerPanelOffTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := inherited ActualForWorker(W) and not MainStructure.PowerPanel.GetStateOr(ppVoltageOffManually);
end;

function TMainPowerPanelOffTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToMainPowerPanel('отключить электропитание устройств СЦБ на щите ввода питания.');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      if MainStructure.PowerPanel.GetStateOr(ppVoltageOffManually) then
      begin
        SayOrAddToResultText('Электропитание устройств СЦБ станции было отключено ранее.');
      end else
      begin
        MainStructure.FeederPanel.TurnOnOff;
        SayOrAddToResultText('Электропитание устройств СЦБ станции отключено.');
      end;
      Result := True;
    end;
  end;
end;

{ TMainPowerPanelOnTask }

class function TMainPowerPanelOnTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := inherited ActualForWorker(W) and MainStructure.PowerPanel.GetStateOr(ppVoltageOffManually);
end;

function TMainPowerPanelOnTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToMainPowerPanel('включить электропитание устройств СЦБ на щите ввода питания.');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      if MainStructure.PowerPanel.GetStateOr(ppVoltageOffManually) then
      begin
        MainStructure.FeederPanel.TurnOnOff;
        SayOrAddToResultText('Электропитание устройств СЦБ станции включено.');
      end else
      begin
        SayOrAddToResultText('Электропитание устройств СЦБ станции было включено ранее.');
      end;
      Result := True;
    end;
  end;
end;

{ TECTask }

function TECTask.CanBreak: Boolean;
begin
  Result := TaskEC.PowerPanel.PowerState<psAC;
end;

function TECTask.TaskEC: TEC;
begin
  Result := EC(0);
end;

{ TFastECTask }

class function TFastECTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainStructure.PowerPanel.PowerState>psNone;
end;

procedure TFastECTask.FillObjectList(List: TStrings);
begin
  MainModel.ECList.FillObjectsList(List, 0, nil);
end;

{ TFastIRTask }

function TFastIRTask.CanBreak: Boolean;
begin
  //Result := inherited CanBreak or not TaskEC.GetStateOr(ecIRTask);
end;

function TFastIRTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnWorkPlace(15, 20, Format('сбросить искусственное размыкание секций в релейной %s.', [TaskEC.Caption]));
    end;
  1:
    begin
      if Worker.OnWorkPlace then
      begin
        with TaskEC do
        begin
          {if GetStateOr(ecIRTask) then
          begin
            FastIR;
            GotoNextStep(2, 3);
          end else
          begin
            SayToDialogFmt('Искусственное размыкание секций в релейной %s не запущено.', [Caption]);
            Result := True;
          end;}
        end;
      end;
    end;
  2:
    begin
      SayToDialogFmt('Искусственное размыкание секций в релейной %s сброшено.', [TaskEC.Caption]);
      Result := True;
    end;
  end;
end;

function TFastIRTask.FirstPhrase: String;
begin
  Result := Format('%s, сбросьте искусственное размыкание секций в релейной %s.', [Worker.PostAndNameShort, TaskEC.Caption]);
end;

{ TFastCancellationTask }

function TFastCancellationTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnWorkPlace(15, 20, Format('сбросить отмену маршрута в релейной %s.', [TaskEC.Caption]));
    end;
  1:
    begin
      if Worker.OnWorkPlace then
      begin
        with TaskEC do
        begin
          {if GetStateOr(ecCancellingAll) then
          begin
            UpdateState(ecCancellingAll, ecCancellingFast);
            GotoNextStep(2, 3);
          end else
          begin
            SayToDialogFmt('Отмена маршрута в релейной %s не запущена.', [Caption]);
            Result := True;
          end;}
        end;
      end;
    end;
  2:
    begin
      SayToDialogFmt('Отмена маршрута в релейной %s сброшена.', [TaskEC.Caption]);
      Result := True;
    end;
  end;
end;

function TFastCancellationTask.FirstPhrase: String;
begin
  Result := Format('%s, сбросьте отмену маршрута в релейной %s.', [Worker.PostAndNameShort, TaskEC.Caption]);
end;

{ TSemiAutoblockRepairTask }

class function TSemiAutoblockRepairTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := Pult.GetStateOr(ptSemiAutoBlockRepair) and not Pult.GetStateOr(ptSemiAutoBlockRepairTask);
end;

procedure TSemiAutoblockRepairTask.AnswerNo;
begin
  inherited AnswerNo;
  case Step of
  3:
    begin
      GoToStep(5, 3, 5);
    end;
  5:
    begin
      GotoNextStep(15, 20);
    end;
  7:
    begin
      GoToStep(11, 3, 5);
    end;
  end;
end;

function TSemiAutoblockRepairTask.AnswerPhraseNo:  String;
begin
  case Step of
  3, 7:
    begin
      Result := inherited AnswerPhraseNo;
    end;
  5:
    begin
      Result := Format('Устройства СЦБ станции %s обесточены.', [NeighbourStationName]);
    end;
  end;
end;

function TSemiAutoblockRepairTask.AnswerPhraseYes: String;
begin
  case Step of
  3, 7:
    begin
      Result := inherited AnswerPhraseYes;
    end;
  5:
    begin
      Result := Format('Да, устройства СЦБ станции %s включены и работают.', [NeighbourStationName]);
    end;
  end;
end;

procedure TSemiAutoblockRepairTask.AnswerYes;
begin
  inherited AnswerYes;
  case Step of
  3, 7:
    begin
      GotoNextStep(3, 4);
    end;
  5:
    begin
      GoToStep(11, 3, 5);
    end;
  end;
end;

procedure TSemiAutoblockRepairTask.BeforeDeleting;
begin
  Pult.ClearState(ptSemiAutoBlockRepairTask);
  inherited BeforeDeleting;
end;

procedure TSemiAutoblockRepairTask.BeforeStarting;
begin
  Pult.SetState(ptSemiAutoBlockRepairTask);
end;

procedure TSemiAutoblockRepairTask.Call;
begin
  inherited Call;
  case Step of
  3:
    begin
      PutQuestion(6, Format(QuestionIdentifiers[6].QuestionDialogText, [NeighbourStationName]));
    end;
  5:
    begin
      PutQuestion(7, Format(QuestionIdentifiers[7].QuestionDialogText, [NeighbourStationName]));
    end;
  7:
    begin
      PutQuestion(8, Format(QuestionIdentifiers[8].QuestionDialogText, [NeighbourStationName]));
    end;
  end;
end;

function TSemiAutoblockRepairTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnMyWorkPlace(5, 9, Format('полуавтоматическая блокировка на перегоне %s неисправна.', [TimeTableLine(0).TrackName]));
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      Result := True;
      if MainStructure.PowerPanel.PowerState>psNone then
      begin
        if MyTrackLineEnd.GetStateOr(tleAssentReceived) then
        begin
          SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s исправна. Имеется согласие на отправление поезда на станцию %s.',
          [TrackName, NeighbourStationName]);
        end else
        begin
          if MyTrackLineEnd.GetStateOr(tleArrival) then
          begin
            SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s исправна. При отсутствии поездов разомкните блокировку с помощью кнопки искуственной фиксации прибытия.',
            [TrackName]);
          end else
          begin
            if MyTrackLineEnd.GetStateOr(tleAssentUsed) then
            begin
              if MyTrackLineEnd.HasDepartureRoute then
              begin
                SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s исправна. Дождитесь прибытия поезда на станцию %s.',
                [TrackName, NeighbourStationName]);
              end else
              begin
                SayToDialogFmt('Узнайте у дежурного по станции %s, полуавтоматическая блокировка также показывает путевое отправление?',
                [NeighbourStationName]);
                GoToStep(7, 15, 20);
                Result := False;
              end;
            end else
            begin
              SayToDialogFmt('Дайте согласие на отправление поезда со станции %s и узнайте, получено ли согласие соседней станцией.',
              [NeighbourStationName]);
              GotoNextStep(15, 20);
              Result := False;
            end;
          end;
        end;
      end else
      begin
        SayToDialog('На станции отсутствует батарейное электропитание. Работа полуавтоматической блокировки невозможна.');
      end;
    end;
  3:
    begin
      CallMe;
    end;
  4:
    begin
      SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s исправна.', [TrackName]);
      Result := True;
    end;
  5:
    begin
      CallMe;
    end;
  6:
    begin
      SayToDialogFmt('Полуавтоматическая блокировка на перегоне %s не может работать, когда устройства СЦБ станции %s обесточены.',
      [TrackName, NeighbourStationName]);
      Result := True;
    end;
  7:
    begin
      CallMe;
    end;
  8:
    begin
      SayToDialog('Сейчас я сброшу путевое отправление.');
      GotoNextStep(25, 30);
    end;
  9:
    begin
      with MyTrackLineEnd do
      begin
        if GetStateOr(tleAssentUsed) and not HasDepartureRoute then
        begin
          ClearState(tleAssentUsed);
          GotoNextStep(3, 5);
        end else
        begin
          SayToDialogFmt('Не удалось сбросить путевое отправление на перегоне %s.', [TrackName]);
          Result := True;
        end;
      end;
    end;
  10:
    begin
      SayToDialogFmt('Дайте согласие на станцию %s, а затем — искусственное прибытие поезда для размыкания полуавтоматической блокировки на перегоне %s.',
      [NeighbourStationName, TrackName]);
      Result := True;
    end;
  11:
    begin
      SayToDialogFmt('Размыкать полуавтоматическую блокировку на перегоне %s небезопасно. Дождитесь прибытия поезда на станцию %s',
      [TrackName, NeighbourStationName]);
      Result := True;
    end;
  12:
    begin
      SayToDialogFmt('Неисправна линейная цепь полуавтоматической блокировки на перегоне %s.', [TrackName]);
      Result := True;
    end;
  end;
end;

procedure TSemiAutoblockRepairTask.FillObjectList(List: TStrings);
begin
  MainModel.TimeTableLineList.FillObjectsList(List, 4, nil);
end;

function TSemiAutoblockRepairTask.FirstPhrase: String;
begin
  Result := Format('%s, восстановите действие полуавтоматической блокировки на перегоне %s.',
  [Worker.PostAndNameShort, TimeTableLine(0).TrackName]);
end;

function TSemiAutoblockRepairTask.GetMyTrackLineEnd: TTrackLineEnd;
begin
  Result := TaskTrackLine.TrackLineEndByYard(MainStructure.Yard);
end;

function TSemiAutoblockRepairTask.GetNeighbourTrackLineEnd: TTrackLineEnd;
begin
  Result := MyTrackLineEnd.OppositeEnd;
end;

function TSemiAutoblockRepairTask.GetTaskTrackLine: TTrackLine;
begin
  Result := TimeTableLine(0) as TTrackLine;
end;

function TSemiAutoblockRepairTask.GetWorker: TPedestrain;
begin
  Result := inherited Worker as TPedestrain;
end;

function TSemiAutoblockRepairTask.NeighbourStationName: String;
begin
  Result := NeighbourTrackLineEnd.StationYard.Caption;
end;

procedure TSemiAutoblockRepairTask.SetWorker(const Value: TPedestrain);
begin
  inherited Worker := Value;
end;

function TSemiAutoblockRepairTask.TrackName: String;
begin
  Result := TaskTrackLine.Caption;
end;

{ TQueryStationVoltageTask }

function TQueryStationVoltageTask.DoStep: Boolean;
begin
  with Worker.WorkPlace.StationYard do
  begin
    SayToDialogFmt('Электропитание устройств СЦБ станции %s осуществляется от %s.', [Caption, PowerPanel.PowerStateText]);
  end;
  Result := True;
end;

{ TQuerySemiAutoblockStateTask }

function TQuerySemiAutoblockStateTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, сообщите состояние контрольных приборов полуавтоматической блокировки на перегоне %s.',
  [NeighbourStationName, TrackName]);
end;

{ TAutoblockTask }

class function TAutoblockTask.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := inherited ActualForWorker(W) and ((W as TNeighbour).WorkPlace.AdjoiningTrackYard.YardType in [yaAutoBlock1, yaAutoBlock2, yaCabSignal]);
end;

function TAutoblockTask.AuxiliaryModeText: String;
begin
  Result := IfThen(BooleanData(1), ' с помощью кнопки вспомогательного режима', '');
end;

function TAutoblockTask.GetMyTrackLineEnd: TAutoblockLineEnd;
begin
  Result := inherited MyTrackLineEnd as TAutoblockLineEnd;
end;

function TAutoblockTask.GetNeighbourTrackLineEnd: TAutoblockLineEnd;
begin
  Result := inherited NeighbourTrackLineEnd as TAutoblockLineEnd;
end;

{ TQueryAutoblockStateTask }

function TQueryAutoblockStateTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, сообщите состояние контрольных приборов автоматической блокировки на перегоне %s.',
  [NeighbourStationName, TrackName]);
end;

{ TTokenTask }

class function TTokenTask.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := inherited ActualForWorker(W) and ((W as TNeighbour).WorkPlace.AdjoiningTrackYard.YardType = yaToken);
end;

function TTokenTask.GetMyTrackLineEnd: TTokenLineEnd;
begin
  Result := inherited MyTrackLineEnd as TTokenLineEnd;
end;

function TTokenTask.GetNeighbourTrackLineEnd: TTokenLineEnd;
begin
  Result := inherited NeighbourTrackLineEnd as TTokenLineEnd;
end;

{ TSendCurrentTask }

function TSendCurrentTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      CommandOk(Format('разрешаю изъять жезл из жезлового аппарата перегона %s. Следите за стрелкой амперметра.', [TrackName]));
      GotoNextStep(3, 8);
    end;
  1:
    begin
      if TimeTable.GetStateOr(tlLineBroken) then
      begin
        SayToDialogFmt('%s, я по амперметру не вижу индикации прохождения тока. Возможно, имеется обрыв линейного провода',
        [Myself.PostAndNameShort]);
      end else
      begin
        NeighbourTrackLineEnd.AssentGiveStart;
        GotoNextStep(15, 20);
      end;
    end;
  2:
    begin
      NeighbourTrackLineEnd.AssentCancellationStart;
      Result := True;
    end;
  end;
end;

function TSendCurrentTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, разрешите изъять из аппарата жезл перегона %s.', [NeighbourStationName, TrackName]);
end;

{ TSayDepotAndTimeTask }

class function TSayDepotAndTimeTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := True;
end;

function TSayDepotAndTimeTask.DoStep: Boolean;
begin
  SayToDialog(TaskCrew.SayNamesAndDepot);
  Result := True;
end;

{ TMainCrewTask }

class function TMainCrewTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := W.Crew.IsMain; }
end;

{ TStopVehicleTask }

function TStopVehicleTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      with TaskConsist do
      begin
        if Stopped then
        begin
          SayToDialogFmt('%s, состав %s уже стоит.', [Myself.WorkerPost, Caption]);
          Result := True;
        end  else
        begin
          SayToDialogFmt('%s, понятно. Применяю экстренное торможение.', [Myself.WorkerPost]);
          TaskCrew.EmergencyBraking('');
          Result := True;
        end;
      end;
    end;
  end;
end;

{ TRepairAmmeterTask }

class function TRepairAmmeterTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := Pult.GetStateOr(ptHasSwitchAmmeters);
end;

procedure TRepairAmmeterTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(7, 1, 2);
end;

procedure TRepairAmmeterTask.AnswerYes;
begin
  inherited AnswerYes;
  GotoNextStep(5, 8);
end;

procedure TRepairAmmeterTask.Call;
begin
  inherited Call;
  PutQuestion(0, Format(QuestionIdentifiers[0].QuestionDialogText, [Myself.WorkerPost, EC(0).Caption]));
end;

function TRepairAmmeterTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnMyWorkPlace(15, 20, Format('заменить неисправный амперметр на посту %s.', [EC(0).Caption]));
    end;
  1:
    begin
{      if Worker.OnPost then
      begin
        SayToDialog('Приступаю к проверке амперметра.');
        GotoNextStep(40, 75);
      end; }
    end;
  2:
    begin
      {if Ammeter(0).GetStateOr(amBroken) then
      begin
        SayToDialogFmt('Амперметр поста %s неисправен. Приступаю к замене.', [EC(0).Caption]);
        Ammeter(0).SetState(amRemoved);
        GotoNextStep(180, 350);
      end else
      begin
        SayToDialogFmt('%s, амперметр поста %s исправен.', [Myself.Post, EC(0).Caption]);
        Result := True;
      end;}
    end;
  3:
    begin
      //Ammeter(0).ClearState(amRemoved or amBroken);
      GotoNextStep(1, 3);
    end;
  4:
    begin
      SayToDialogFmt('%s, переведите любую стрелку на посту %s и проверьте показание амперметра.', [Myself.WorkerPost, EC(0).Caption]);
      GotoNextStep(25, 30);
    end;
  5:
    begin
      CallMe;
    end;
  6:
    begin
      SayToDialogFmt('Амперметр поста %s исправен.', [EC(0).Caption]);
      Result := True;
    end;
  7:
    begin
      SayToDialogFmt('Продолжаю ремонт амперметра поста %s.', [EC(0).Caption]);
      GoToStep(4, 200, 400);
    end;
  end;
end;

procedure TRepairAmmeterTask.FillObjectList(List: TStrings);
begin
{  Pult.PowerPanel.FillECsList(List); }
end;

function TRepairAmmeterTask.FirstPhrase: String;
begin
  Result := Format('%s, замените неисправный амперметр поста %s.', [Worker.PostAndNameShort, EC(0).Caption]);
end;

{ TCutoutsRepairTask }

class function TCutoutsRepairTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainStructure.PowerPanel is TPowerPanelWithSwitches;
end;

function TCutoutsRepairTask.DoStep: Boolean;
var
  I, J: Integer;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnWorkPlace(35, 40, 'появился контроль перегорания предохранителей.');
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      if MainStructure.PowerPanel.GetStateOr(ppCutouts) then
      begin
        SayToDialogFmt('%s, в цепях электропитания стрелок перегорел%s %s. Приступаю к замене.',
        [Myself.PostAndNameShort, OneOrMany((MainStructure.PowerPanel as TPowerPanelWithSwitches).BrokenCutoutsCount, '', 'и'),
        (MainStructure.PowerPanel as TPowerPanelWithSwitches).CutoutsCountGenitiveCaseStr]);
        GotoNextStep(10, 15);
      end else
      begin
        SayToDialogFmt('%s, все предохранители в цепях электропитания стрелок целы.', [Myself.PostAndNameShort]);
        Result := True;
      end;
    end;
  3:
    begin
      if MainStructure.PowerPanel.GetStateOr(ppCutouts) then
      begin
        MainModel.PowerBranchList.RestoreCutouts;
        RepeatStep(10, 15);
      end else
      begin
        GotoNextStep(7, 12);
      end;
    end;
  4:
    begin
      if MainStructure.PowerPanel.GetStateOr(ppCutouts) then
      begin
        GoToStep(3, 10, 15);
      end else
      begin
        SayToDialogFmt('%s, все предохранители в цепях электропитания стрелок восстановлены.', [Myself.PostAndNameShort]);
        Result := True;
      end;
    end;
  end;
end;

{ TCrewHandOverTask }

function TCrewHandOverTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if TaskConsist.Stopped then
      begin
        with Crew(0) do
        begin
          if OnVehicle and (Consist = TaskConsist) then
          begin
            CommandOk(Format('передать управление машинисту %s.', [Driver.NameShortInDativeCase]));
            TaskCrew.VehicleEnd.ClearState(veEPVOn);
            Vehicle.SetState(vhAuxiliaryBrakeApplied);
            Consist.MainCrew := nil;
            GotoNextStep(80, 80);
            AddTask(51, Driver, LastMessage);
            Consist.UpdateLastViewedConsist;
          end;
        end;
      end else
      begin
        SayToDialogFmt('%s, передача управления возможна только на стоянке.', [Myself.WorkerPost]);
        Result := True;
      end;
    end;
  1:
    begin
      with Crew(0) do
      begin
        if Vehicle<>TaskCrew.Vehicle then
        begin
          TaskCrew.Vehicle.ClearState(vhAuxiliaryBrakeApplied);
        end;
      end;
      Result := True;
    end;
  end;
end;

procedure TCrewHandOverTask.FillObjectList(List: TStrings);
begin
{  VehicleModel.Crews.FillObjectsList(List, 0, W.Crew, 0); }
end;

function TCrewHandOverTask.FirstPhrase: String;
begin
  Result := Format('%s, передайте управление составом машинисту %s на %s.',
  [Worker.PostAndNameShort, Crew(0).Driver.NameShortInDativeCase, Crew(0).Vehicle.VehicleLivery.ClassAndCaption]);
end;

{ TCrewHandOver2Task }

function TCrewHandOver2Task.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GotoNextStep(80, 80);
    end;
  1:
    begin
      TaskConsist.MainCrew := TaskCrew;
      TaskCrew.VehicleEnd.SetState(veEPVOn);
      SayToDialogFmt('%s, управление составом принял %s на %s.',
      [Myself.WorkerPost, TaskCrew.Driver.PostAndNameShort, TaskCrew.Vehicle.VehicleLivery.ClassAndCaption]);
      TaskConsist.UpdateLastViewedConsist;
      Result := True;
      AddTask(35, lmNone);
    end;
  end;
end;

{ TSayCrashedVehiclesCountTask }

function TSayCrashedVehiclesCountTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if TaskCrew.HasDriverAssistant then
      begin
        AddData(TaskConsist.VehicleList.CrashedVehiclesCount);
        AddPoint(TaskConsist.RearConsistEnd.GlobalPosition);
        AddPoint(TaskConsist.FrontConsistEnd.GlobalPosition);
        GotoNextStep(1, 1);
      end else
      begin
        SayToDialog('Наблюдаю сход подвижного состава. Точное количество сошедших подвижных единиц визуально установить невозможно. Габарит не нарушен.');
        Result := True;
      end;
    end;
  1:
    begin
{      TaskCrew.DriverAssistant.GoToPoint(DoublePointData(1)); }
      DeleteData(1, 2);
      GotoNextStep(1, 1);
    end;
  2:
    begin
{      if TaskCrew.DriverAssistant.OnDestination then
      begin
        if Data.Count = 1 then
        begin
          GotoNextStep(5, 10);
        end else
        begin
          GoToStep(1, 5, 10);
        end;
      end; }
    end;
  3:
    begin
{      TaskCrew.DriverAssistant.GoToBase; }
      GotoNextStep(1, 1);
    end;
  4:
    begin
{      if TaskCrew.DriverAssistant.OnDestination then
      begin
        GotoNextStep(5, 10);
      end; }
    end;
  5:
    begin
      SayToDialogFmt('%s, при осмотре состава %s выявлен сход %s. Габарит не нарушен.', [Myself.WorkerPost, TaskConsist.Caption,
      TVehicle.CountGenitiveCase(NumberData(0))]);
      Result := True;
    end;
  end;
end;

{ TShuntingStartTask }

function TShuntingStartTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if TaskCrew.IsMain then
      begin
        if {Reversed or }TaskConsist.Stopped then
        begin
          //TaskConsist.PathWay.LoadFromStringList(Data, 10);
          if TaskConsist.PathWay.DistanceToStop<MinDistanceToSignalM then
          begin
            SayToDialogFmt('%s, Вы задали слишком короткую длину маневрового передвижения.',
            [Myself.PostAndNameShort, RouteEndText]);
            Result := True;
          end else
          begin
            if TaskConsist.PathWay.DistanceToStop<0 then
            begin
              SayToDialogFmt('%s, не могу выполнить Вашу команду, так как расстояние до сигнала %s менее, чем %s.',
              [Myself.WorkerPost, RouteEndText, Environment.MeterGenitiveCase(NumberData(7))]);
              Result := True;
            end else
            begin
              if TaskConsist.PathWay.Remainder<0 then
              begin
                SayToDialogFmt('%s, не могу оставить до %s %s свободного места.',
                [Myself.WorkerPost, RouteEndText, Environment.MeterGenitiveCase(NumberData(7))]);
                Result := True;
              end else
              begin
                CommandOk(Data[0]);
                GotoNextStep(5, 8);
              end;
            end;
          end;
          if Result then
          begin
            TaskConsist.PathWay.Clear;
          end;
        end else
        begin
{          SayToDialogFmt('%s, не могу выполнить Вашу команду, так как состав %s движется в противопожном направлении.',
          [Myself.Post, TaskConsist.Caption])); }
          SayToDialogFmt('%s, не могу выполнить Вашу команду, так как алгоритм восприятия и оценки правильности команды во время движения ещё не готов.',
          [Myself.WorkerPost]);
          Result := True;
        end;
      end else
      begin
        SayToDialogFmt('%s, не могу выполнить Вашу команду, так как составом %s управляет другая бригада.',
        [Myself.WorkerPost, TaskConsist.Caption]);
        Result := True;
      end;
    end;
  1:
    begin
      TaskConsist.VehicleList.ReverseCabSignals(BooleanData(2));
      GotoNextStep(12, 15);
    end;
  2:
    begin
      TaskCrew.SetState(IfThen(BooleanData(2), crDirectionCab1, crDirectionCab2));
      Result := True;
    end;
  end;
end;

function TShuntingStartTask.FirstPhrase: String;
begin
  Result := Format('Машинист %s %s, разрешаю %s', [TaskCrew.Vehicle.VehicleLivery.ClassAndCaption, Worker.NameShort, Data[0]]);
end;

{function TShuntingStartTask.Reversed: Boolean;
begin
  Result := TaskCrew.GetState(crCab2) xor BooleanData(2);
end; }

function TShuntingStartTask.RouteEndText: String;
begin
  if HasObjectID(6) then
  begin
    Result := Format('сигнала %s', [SignalDevice(6).Caption]);
  end else
  begin
    if HasObjectID(1) then
    begin
      Result := Format('сигнала %s', [SignalDevice(1).Caption]);
    end else
    begin
      Result := TrackNode(5).EndShuntingRouteText;
    end;
  end;
end;

{ TSayDistancrToSignalTask }

function TSayDistancrToSignalTask.DoStep: Boolean;
begin
  case Step of
  0:
    begin
      if TaskCrew.OnVehicle then
      begin
        SayToDialog(TaskCrew.SayDistanceToNearest);
      end else
      begin
        SayToDialogFmt('%s, бригада:  %s находится вне подвижного состава.', [Myself.WorkerPost, TaskCrew.SayNames]);
      end;
    end;
  end;
  Result := True;
end;

{ TStayOnWaySideTask }

procedure TStayOnWaySideTask.BeforeStarting;
begin
  AddPoint(Worker.CurrentPoint);
end;

function TStayOnWaySideTask.CanBreak: Boolean;
begin
{  Result := not Worker.OnPoint(DoublePointData(0)); }
end;

function TStayOnWaySideTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToNextStep(550, 650);
    end;
  1:
    begin
      SayToDialogFmt('%s, я не дождал%s ваших указаний. Возвращаюсь на рабочее место.', [Myself.FirstLastName, Worker.MaleOrFemale(0)]);
{      Worker.GoToBase; }
      Result := True;
    end;
  end;
end;

{ TGateTask }

function TGateTask.Gate: TGate;
begin
  Result := inherited Gate(0);
end;

{ TOpenGateTask }

class function TOpenGateTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := (MainModel.GateList.IndexOfByWorker(W) > -1);
end;

function TOpenGateTask.DoStep: Boolean;
begin
  Result := False;
  with Gate do
  begin
    case Step of
    0:
      begin
        if GetStateOr(gaBroken) then
        begin
          SayToDialogFmt('%s, ворота по пути %s повреждены подвижным составом. Движение невозможно до окончания ремонта ворот.',
          [Myself.WorkerPost, Caption]);
          Result := True;
        end else
        begin
          ClearState(gaClosing);
          if GetStateOr(gaClosed) then
          begin
            CommandOk(Format('открыть ворота по пути %s для производства маневровой работы в течение %s.',
            [Caption, Environment.MinuteGenitiveCase(NumberData(1))]));
            GotoNextStep(35, 45);
          end else
          begin
            SayToDialogFmt('%s, ворота по пути %s уже открыты. Время на маневровую работу изменено.', [Myself.WorkerPost, Caption]);
            Open(NumberData(1));
            Result := True;
          end;
        end;
      end;
    1:
      begin
        if GetStateOr(gaBroken) then
        begin
          Result := True;
        end else
        begin
          Open(NumberData(1));
          GotoNextStep(5, 10);
        end;
      end;
    2:
      begin
        SayToDialogFmt('%s, ворота по пути %s открыты для производства маневровой работы.', [Myself.WorkerPost, Caption]);
        Result := True;
      end;
    end;
  end;
end;

procedure TOpenGateTask.FillObjectList(List: TStrings);
begin
  MainModel.GateList.FillObjectsList(List, 0, Worker);
end;

function TOpenGateTask.FirstPhrase: String;
begin
  Result := Format('%s, откройте ворота по пути %s для производства маневровой работы в течение %s.',
  [Worker.PostAndNameShort, Gate.Caption, Environment.MinuteGenitiveCase(NumberData(1))]);
end;

{ TCloseGateTask }

function TCloseGateTask.DoStep: Boolean;
begin
  Result := False;
  with Gate do
  begin
    case Step of
    0:
      begin
        SetState(gaClosing);
        GotoNextStep(5, 10);
      end;
    1:
      begin
        if GetStateOr(gaClosing) then
        begin
          if Close then
          begin
            GotoNextStep(5, 10);
          end else
          begin
            RepeatStep(120, 150);
          end;
        end;
      end;
    2:
      begin
        if GetStateOr(gaClosing) then
        begin
          ClearState(gaClosing);
          SayToDialogFmt('%s, ворота по пути %s закрыты.', [Myself.WorkerPost, Caption]);
          Result := True;
        end;
      end;
    end;
  end;
end;

{ TRepairGateTask }

function TRepairGateTask.DoStep: Boolean;
begin
  Result := False;
  with Gate do
  begin
    case Step of
    0:
      begin
        SayToDialogFmt('%s, обнаружено поврежение подвижным составом ворот по пути %s. Во время проведения ремонтных работ движение через ворота невозможно.',
        [Myself.WorkerPost, Caption]);
        GotoNextStep(600, 5400);
      end;
    1:
      begin
        GotoNextStep(1800, 10800);
        SayToDialogFmt('%s, на воротах по пути %s будут выполняться ремонтные работы. Примерное время окончания работ:  %s.',
        [Myself.WorkerPost, Caption, RandGActualDateTimeShort(20)]);
      end;
    2:
      begin
        if GetStateOr(gaBroken2) then
        begin
          ClearState(gaBroken2);
          RepeatStep(3600, 5400);
        end else
        begin
          UpdateState(GaBroken, gaClosed);
          GotoNextStep(5, 10);
        end;
      end;
    3:
      begin
        SayToDialogFmt('%s, поврежение ворот по пути %s устранено. Ворота закрыты.', [Myself.WorkerPost, Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TQueryCrossingVoltageTask }

function TQueryCrossingVoltageTask.DoStep: Boolean;
begin
  with Crossing do
  begin
    SayToDialogFmt('Электропитание переезда %s осуществляется от %s.', [Caption, PowerPanel.PowerStateText]);
  end;
  Result := True;
end;

{ TReportCrossingVoltageOff2Task }

function TReportCrossingVoltageOff2Task.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    if PowerPanel.FeederList.OutageCounterSumm = NumberData(0) then
    begin
      case Step of
      0:
        begin
          if PowerPanel.PowerState = psAC then
          begin
{            if PowerPanel.Feeder1.GetStateOr(fdEnergized) then
            begin
              if not PowerPanel.Feeder2.GetStateOr(fdEnergized) then
              begin
                SayToDialogFmt('На переезде %s произошла потеря электропитания от резервного источника. Основной источник исправен.', [Caption]));
              end;
            end else
            begin
              if PowerPanel.Feeder2.GetStateOr(fdEnergized) then
              begin
                SayToDialogFmt('На переезде %s произошла потеря электропитания от основого источника. Резервный источник исправен.', [Caption]));
              end;
            end; }
          end else
          begin
            SayToDialogFmt('На переезде %s произошла потеря электропитания от основого и резервного источников.', [Caption]);
          end;
          GotoNextStep(1, 1);
        end;
      1:
        begin
          if GetStateOr(crAccidentTask) and not GetStateOr(crRedShields) then
          begin
{            if Worker.OnBase and (PowerPanel.PowerState = psAC) then
            begin
              AddTask(69, Worker, lmSelector);
              GotoNextStep(30, 45);
            end; }
          end else
          begin
            GotoNextStep(30, 45);
          end;
        end;
      2:
        begin
{          if Worker.OnBase then
          begin
            if PowerPanel.AllFeeders then
            begin
              SayToDialogFmt('На переезде %s восстановлено электропитание от основого и резервного источников.', [Caption]));
              ClearState(crTaskPowerOff);
              Result := True;
            end else
            begin
              RepeatStep(15, 45);
            end;
          end; }
        end;
      end;
    end else
    begin
      AddTask(60, lmSelector).AddData(PowerPanel.FeederList.OutageCounterSumm);
      Result := True;
    end;
  end;
end;

{ TReportCrossingVoltageOff1Task }

function TReportCrossingVoltageOff1Task.DoStep: Boolean;
begin
  with Crossing do
  begin
    if PowerPanel.AllFeeders then
    begin
      SayToDialogFmt('На переезде %s происходила кратковременная потеря электропитания.', [Caption]);
    end else
    begin
      AddTask(60, lmSelector).AddData(ID).AddData(PowerPanel.FeederList.OutageCounterSumm);
    end;
  end;
  Result := True;
end;

{ TCrossingAccidentTask }

procedure TCrossingAccidentTask.BeforeDeleting;
begin
  Crossing.ClearState(crAccidentTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
  inherited BeforeDeleting;
end;

procedure TCrossingAccidentTask.BeforeStarting;
begin
  Crossing.SetState(crAccidentTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
end;

function TCrossingAccidentTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
        TrackNode(1).SetState(tnCrossingAccident);
        //BarrierSet(True);
        GotoNextStep(3, 5);
      end;
    1:
      begin
{        if Worker.IsAbonent then
        begin
          SayToDialogFmt('Переезд %s заблокирован автогужевым транспортом.%s',
          [Caption, AccidentSectionsText(' Отсутствует габарит для движения поездов по')]));
        end else
        begin
          SayFromNeighborStation('%s, переезд %s, расположенный в пределах станции%s, заблокирован автогужевым транспортом.');
        end; }
        GotoNextStep(3, 5);
      end;
    2:
      begin
{        if Worker.OnBase and (PowerPanel.PowerState<psAC) then
        begin
          AddTask(69, Worker, lmSelector);
        end; }
        GoToStepWithAttempts(3, 10, 12, RandomRange(50, 1000), 1);
      end;
    3:
      begin
{        if Worker.OnBase then
        begin
          if HasCollisions then
          begin
            ClearAttemptCounter;
          end;
          if not Attempt then
          begin
            GotoNextStep(3, 5);
          end;
        end; }
      end;
    4:
      begin
        {if not HasCollisions then
        begin
          ClearAccident;
          BarrierClear(True);
          GotoNextStep(5, 9);
        end;}
      end;
    5:
      begin
{        if Worker.OnBase and GetStateOr(crRedShields) then
        begin
          AddTask(70, Worker, lmSelector);
        end; }
        GotoNextStep(10, 12);
      end;
    6:
      begin
{        if Worker.OnBase then
        begin
          if Worker.IsAbonent then
          begin
            SayToDialogFmt('Переезд %s от автогужевого транспорта освобождён.', [Caption]));
            Result := True;
          end else
          begin
            SayFromNeighborStation('%s, переезд %s, расположенный в пределах станции%s, от автогужевого транспорта освобождён.');
          end;
        end; }
      end;
    end;
  end;
end;

{ TSayCrossingCollisionTask }

function TSayCrossingCollisionTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      //Crossing(0).IncCollisionsCount;
      with TaskConsist do
      begin
        SetState(cnCrossingCollision);
        TaskCrew.EmergencyBraking(Format('совершил столкновение с автогужевым транспортом на переезде %s. Будьте бдительны!',
        [Crossing(0).Caption]));
        //AddTask(64, Crossing(0).Worker, lmSelector).AddObjectID(Crossing(0));
        GotoNextStep(1200, Trunc(SpeedKmH)*100);
      end;
    end;
  1:
    begin
      ClearState(cnCrossingCollision);
      SayToDialogFmt('%s, оформление документов на дорожно-транспортное происшествие закончено. %s может продолжить движение.',
      [Myself.PostAndNameShort, TaskConsist.CaptionOrTrainNumber]);
      //Crossing(0).DecCollisionsCount;
      Result := True;
    end;
  end;
end;

{ TSayCrossingCollisionPoliceTask }

function TSayCrossingCollisionPoliceTask.DoStep: Boolean;
begin
  with Crossing do
  begin
{    if Worker.IsAbonent then
    begin
      CloseClick(crButton2Pressed);
      SayToDialogFmt('%s, на переезде %s произошло дорожно-транспортное происшествие. Вызываю ГАИ для оформления документов.',
      [Myself.PostAndNameShort, Caption]));
    end else
    begin
      SayFromNeighborStation('%s, переезде %s, расположенном в пределах станции%s, произошло дорожно-транспортное происшествие.');
    end; }
  end;
  Result := True;
end;

{ TCrossingManualCloseGateTask }

function TCrossingManualCloseGateTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
{        Worker.GoToPoint(SideA.Coordinate); }
        GoToNextStep(1, 1);
      end;
    1:
      begin
        {with CrossingSideA do
        begin
          if WorkerOnSide then
          begin
            SetState(csBeamClosed);
{            Worker.GoToPoint(SideB.Coordinate); }
            GoToNextStep(1, 1);
          end;
        end;}
      end;
    2:
      begin
        {with CrossingSideB do
        begin
          if WorkerOnSide then
          begin
            SetState(csBeamClosed);
{            Worker.GoToBase; }
            GoToNextStep(1, 1);
          end;
        end;}
      end;
    3:
      begin
{        if Worker.OnBase then
        begin
          SetState(crBeamClosed);
          GoToNextStep(2, 4);
        end; }
      end;
    4:
      begin
        SayToDialogFmt('На переезде %s закрыты горизонтально-поворотные шлагбаумы.', [Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TCrossingManualOpenGateTask }

function TCrossingManualOpenGateTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
{        Worker.GoToPoint(SideA.Coordinate); }
        GoToNextStep(1, 1);
      end;
    1:
      begin
        {with CrossingSideA do
        begin
          if WorkerOnSide then
          begin
            ClearState(csBeamClosed);
{            Worker.GoToPoint(SideB.Coordinate); }
            GoToNextStep(1, 1);
          end;
        end;}
      end;
    2:
      begin
        {with CrossingSideB do
        begin
          if WorkerOnSide then
          begin
            ClearState(csBeamClosed);
{            Worker.GoToBase; }
            GoToNextStep(1, 1);
          end;
        end;}
      end;
    3:
      begin
{        if Worker.OnBase then
        begin
          SetState(crBeamClosed);
          GoToNextStep(2, 4);
        end; }
      end;
    4:
      begin
        SayToDialogFmt('Горизонтально-поворотные шлагбаумы на переезде %s открыты.', [Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TEntryOnDutyTask }

function TEntryOnDutyTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      Game.Communicator.Talks.EntryOnDuty;
      GoToStepWithAttempts(1, 1, 1, 4, 2);
    end;
  1:
    begin
      LastMessage := Succ(LastMessage);
      SayText;
      if not Attempt then
      begin
        Result := True;
      end;
    end;
  end;
end;

procedure TEntryOnDutyTask.SayText;
begin
  AnswerToDialog(Format('В %s дежурство принял ДСП %s. Дежурство сдал ДСП %s.', [Environment.TimeStringShort, Worker.Surname, Data[0]]));
end;

{ THandRadioTestTask }

class function THandRadioTestTask.ActualForWorker(W: TWorker): Boolean;
begin
{  Result := W.OnPost and W.GetStateOr(woHasRadio); }
end;

procedure THandRadioTestTask.AnswerNo;
begin
  inherited AnswerNo;
  GoToStep(3, 3, 5);
end;

function THandRadioTestTask.AnswerPhraseNo: String;
begin
  Result := Format('%s, я не слышу вас по радиосвязи.', [Worker.FirstLastName]);
end;

function THandRadioTestTask.AnswerPhraseYes: String;
begin
  Result := Format('%s, я хорошо слышу вас по радиосвязи.', [Worker.FirstLastName]);
end;

procedure THandRadioTestTask.AnswerYes;
begin
  inherited AnswerYes;
  GoToNextStep(3, 5);
end;

procedure THandRadioTestTask.BeforeDeleting;
begin
  Worker.ClearState(woCheckRadio);
{  if not Worker.IsRadioOk then
  begin
    AddSimpleSayTask(Format('%s, я не слышу вас по радиосвязи.', [Myself.FirstLastName]), lmFaceToFace);
  end; }
  inherited BeforeDeleting;
end;

procedure THandRadioTestTask.BeforeStarting;
begin
  Worker.SetState(woCheckRadio);
end;

procedure THandRadioTestTask.Call;
begin
  inherited Call;
  PutQuestion(1);
end;

function THandRadioTestTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      if Worker.IsRadioOk then
      begin
        SayToDialogFmt('%s, слышу вас хорошо. Посылаю вызов.', [Myself.FirstLastName]));
        GoToNextStep(3, 5);
      end else
      begin
        Result := True;
      end; }
    end;
  1:
    begin
      CallMe;
    end;
  2:
    begin
      SayToDialogFmt('%s, понятно. Носимая радиостанция исправна.', [Myself.FirstLastName]);
      Result := True;
    end;
  3:
    begin
      SayToDialogFmt('%s, понятно. Вы меня не слышите. Носимая радиостанция неисправна.', [Myself.FirstLastName]);
      Result := True;
    end;
  end;
end;

{ TCrossingRedShieldSetTask }

procedure TCrossingRedShieldSetTask.BeforeStarting;
begin
  Crossing.SetState(crRedShields);
  AddData(Pred(Crossing.CrossingTrackList.Count));
  DuplicateData(0);
end;

function TCrossingRedShieldSetTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
{        Worker.GoToPoint(CrossingTracks[NumberData(0)].NextTrackNode1.Coordinate); }
        GoToNextStep(1, 1);
      end;
    1:
      begin
        WaitWalking;
      end;
    2:
      begin
        with CrossingTrackList[NumberData(0)] do
        begin
          if Owner.GetStateOr(crAccidentAll) or TrackNode.GetStateOr(tnCrossingAccident) then
          begin
            with NextTrackNode1 do
            begin
              if not OccupiedByVehicle then
              begin
                SetState(tnRedShield or tnRedShieldNotBroken);
              end;
            end;
          end;
        end;
        Loop(0, 0);
      end;
    3:
      begin
{        Worker.GoToPoint(CrossingTracks[NumberData(1)].NextTrackNode2.Coordinate); }
        GoToNextStep(1, 1);
      end;
    4:
      begin
        WaitWalking;
      end;
    5:
      begin
        with CrossingTrackList[NumberData(1)] do
        begin
          if Owner.GetStateOr(crAccidentAll) or TrackNode.GetStateOr(tnCrossingAccident) then
          begin
            with NextTrackNode2 do
            begin
              if not OccupiedByVehicle then
              begin
                SetState(tnRedShield or tnRedShieldNotBroken);
              end;
            end;
          end;
        end;
        Loop(1, 3);
      end;
    6:
      begin
{        Worker.GoToBase; }
        GoToNextStep(1, 1);
      end;
    7:
      begin
        WaitWalking;
      end;
    8:
      begin
        SayToDialogFmt('%s, место препятствия на переезде %s ограждено переносными красными сигналами.', [Myself.FirstLastName, Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TCrossingRedShieldRemoveTask }

procedure TCrossingRedShieldRemoveTask.BeforeStarting;
begin
  AddData(Pred(Crossing.CrossingTrackList.Count));
  DuplicateData(0);
end;

function TCrossingRedShieldRemoveTask.DoStep: Boolean;
begin
  Result := False;
  with Crossing do
  begin
    case Step of
    0:
      begin
{        Worker.GoToPoint(CrossingTracks[NumberData(0)].NextTrackNode1.Coordinate); }
        GoToNextStep(1, 1);
      end;
    1:
      begin
        WaitWalking;
      end;
    2:
      begin
        CrossingTrackList[NumberData(0)].NextTrackNode1.ClearState(tnRedShield or tnRedShieldNotBroken);
        Loop(0, 0);
      end;
    3:
      begin
{        Worker.GoToPoint(CrossingTracks[NumberData(1)].NextTrackNode2.Coordinate); }
        GoToNextStep(1, 1);
      end;
    4:
      begin
        WaitWalking;
      end;
    5:
      begin
        CrossingTrackList[NumberData(1)].NextTrackNode2.ClearState(tnRedShield or tnRedShieldNotBroken);
        Loop(1, 3);
      end;
    6:
      begin
{        Worker.GoToBase; }
        GoToNextStep(1, 1);
      end;
    7:
      begin
        WaitWalking;
      end;
    8:
      begin
        ClearState(crRedShields);
        SayToDialogFmt('%s, переносные красные сигналы на переезде %s сняты.', [Myself.FirstLastName, Caption]);
        Result := True;
      end;
    end;
  end;
end;

{ TTrackBarrierTask }

class function TTrackBarrierTask.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := MainModel.ServicePoint.GetStateOr(spHasBarriers);
end;

function TTrackBarrierTask.CanBreak: Boolean;
begin
{  Result := not TimeTableLine.Yard.EC.PowerPanel.HasACVoltage; }
end;

function TTrackBarrierTask.TimeTableLine: TTimeTableLine;
begin
  Result := inherited TimeTableLine(0);
end;

{ TBarrierSetTask }

function TBarrierSetTask.DoStep: Boolean;
begin
  Result := False;
  with TimeTableLine do
  begin
    case Step of
    0:
      begin
        if GetStateOr(tlBarrier1) then
        begin
          SayToDialogFmt('%s путь уже ограждён.', [Caption]);
          Result := True;
        end else
        begin
          if GetStateOr(tlBarrier2) then
          begin
            SayToDialogFmt('Запрос на ограждение %s пути уже дан.', [Caption]);
            Result := True;
          end else
          begin
            SafeGuardQuery;
            GotoNextStep(3, 7);
          end;
        end;
      end;
    1:
      begin
        AddTask(73, lmSelector).AddData(ID);
        Result := True;
      end;
    end;
  end;
end;

procedure TBarrierSetTask.FillObjectList(List: TStrings);
begin
{  VehicleModel.ServicePoint.FillTimeTableLinesList(List, tlHasSafeGuard or tlBarrierNot2); }
end;

function TBarrierSetTask.FirstPhrase: String;
begin
  Result := Format('Оператор ПТОВ, оградите %s путь.', [TimeTableLine.Caption]);
end;

{ TBarrierClearTask }

function TBarrierClearTask.DoStep: Boolean;
begin
  Result := False;
  with TimeTableLine do
  begin
    case Step of
    0:
      begin
        if GetStateOr(tlBarrier1) then
        begin
          SafeGuardClear;
          GoToNextStep(1, 3);
        end else
        begin
          if GetStateOr(tlBarrier2) then
          begin
            ClearState(tlBarrier2);
          end else
          begin
            SayToDialogFmt('%s путь не был ограждён!', [Caption]);
          end;
          Result := True;
        end;
      end;
    1:
      begin
        SayToDialogFmt('Ограждение с %s пути снято.', [Caption]);
        Result := True;
      end;
    end;
  end;
end;

procedure TBarrierClearTask.FillObjectList(List: TStrings);
begin
{  VehicleModel.ServicePoint.FillTimeTableLinesList(List, tlHasSafeGuard or tlBarrier2); }
end;

function TBarrierClearTask.FirstPhrase: String;
begin
  Result := Format('Оператор ПТОВ, снимите ограждение с %s пути.', [TimeTableLine.Caption]);
end;

{ TBarrierSetReportTask }

procedure TBarrierSetReportTask.BeforeDeleting;
begin
  with TimeTableLine do
  begin
    if not GetStateOr(tlBarrier2) then
    begin
      AddSimpleSayTask(Format('Запрос на ограждение %s пути отменён.', [Caption]), LastMessage);
    end;
  end;
  inherited BeforeDeleting;
end;

function TBarrierSetReportTask.CanBreak: Boolean;
begin
  Result := inherited CanBreak or not TimeTableLine.GetStateOr(tlBarrier2);
end;

function TBarrierSetReportTask.DoStep: Boolean;
begin
  Result := False;
  with TimeTableLine do
  begin
    case Step of
    0:
      begin
        if GetStateOr(tlBarrier1) then
        begin
          SayToDialogFmt('%s путь ограждён.', [Caption]);
          Result := True;
        end else
        begin
          if Chance(100) then
          begin
            SayToDialogFmt('%s, не забудьте подтвердить ограждение %s пути.', [Myself.PostAndNameShort, Caption]);
          end;
          RepeatStep(5, 9);
        end;
      end;
    end;
  end;
end;

{ TEmergencyBrakingSayTask }

procedure TEmergencyBrakingSayTask.BeforeStarting;
begin
  AddData(TaskCrew.Consist.SpeedKmH);
end;

function TEmergencyBrakingSayTask.CanBreak: Boolean;
begin
  Result := not TaskCrew.IsMain;
end;

function TEmergencyBrakingSayTask.DoStep: Boolean;
begin
  Result := False;
  with TaskConsist do
  begin
    case Step of
    0:
      begin
        if Stopped then
        begin
          GoToNextStep(5, 7);
        end;
      end;
    1:
      begin
        SayToDialogFmt('Внимание, внимание! Слушайте все! Я, %s, на скорости %.0f км/ч %s', [CaptionAndDriverNameShort, FloatData(0), Data[1]]);
        if VehicleList.HasCrashedVehicles then
        begin
          AddTask(52, Worker, lmNone);
        end;
        Result := True;
      end;
    end;
  end;
end;

{ TBackToBaseTask }

function TBackToBaseTask.CanBreak: Boolean;
begin
  Result := Worker.Busied;
end;

function TBackToBaseTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToNextStep(580, 620);
    end;
  1:
    begin
      SayToDialogFmt('%s, я возвращаюсь на рабочее место.', [Myself.PostAndNameShort]);
      GoToNextStep(5, 9);
    end;
  2:
    begin
      Worker.GoToWorkPlace;
      Result := True;
    end;
  end;
end;

{ TRadioChannelTask }

function TRadioChannelTask.CanBreak: Boolean;
begin
  Result := (NumberData(0)<>TrainRadio.Channel);
end;

{ TCloseRadioChannelTask }

function TCloseRadioChannelTask.DoStep: Boolean;
begin
  TrainRadio.CloseChannel;
  Result := True;
end;

{ TSend900HzTask }

function TSend900HzTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      GoToStepWithAttempts(1, 0, 0, NumberData(1), 0);
    end;
  1:
    begin
      if not Attempt then
      begin
        //SoundProvider.SoundManager[41].Play;
        Result := True;
      end;
    end;
  end;
end;

{ TGoToPostAndSayTask }

function TGoToPostAndSayTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      Worker.GoToPost; }
      GoToNextStep(1, 1);
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialog(Data[0]);
      Result := True;
    end;
  end;
end;

{ TGoToBaseAndSayTask }

function TGoToBaseAndSayTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      Worker.GoToBase; }
      GoToNextStep(1, 1);
    end;
  1:
    begin
      WaitWalking;
    end;
  2:
    begin
      SayToDialog(Data[0]);
      Result := True;
    end;
  end;
end;

{ TLocalAreaTask }

function TLocalAreaTask.CanBreak: Boolean;
begin
{  Result := not Worker.OnBase or (Pult.PowerPanel.PowerState<psAC); }
end;

{function TLocalAreaTask.StationTrackEnd: TStationTrackEnd;
begin
  Result := TimeTableLine(0).StationTrackEndBySwitchTower(SwitchTowerByWorker);
end; }

{function TLocalAreaTask.SwitchStates(N: Integer): TSwitchState;
begin
  Result := PreventionSwitchList.SwitchStates[N];
end; }

{ TLocalAreaExcludeTask }

procedure TLocalAreaExcludeTask.BeforeDeleting;
begin
  SwitchTowerByWorker.ClearState(stExcludeTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
  inherited BeforeDeleting;
end;

procedure TLocalAreaExcludeTask.BeforeStarting;
begin
  SwitchTowerByWorker.SetState(stExcludeTask);
  Game.Communicator.Talks.UpdateTaskLists(ID);
end;

function TLocalAreaExcludeTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      if Worker.OnBase then
      begin
        GoToNextStep(2, 5);
      end else
      begin
        Result := True;
      end; }
    end;
  1:
    begin
      AddTaskAndWait(2, 83).AddObjectID(TimeTableLine(0));
    end;
  2:
    begin
      GoToNextStep(2, 3);
    end;
  3:
    begin
{      if StationTrackEnd.GetStateOr(steBarrierPermitted) then
      begin
        SayToDialogFmt('%s путь исключён из местного управления.', [TimeTableLine(0).Caption]));
      end; }
      Result := True;
    end;
  end;
end;

{ TLocalAreaOneSwitchTask }

function TLocalAreaOneSwitchTask.CanBreak: Boolean;
begin
  with Switch(0) do
  begin
{    Result := inherited CanBreak or not (GetStateOr(swCanSwitchingByLocalArea) or Section.LocalArea.Activated); }
  end;
{ TODO :  При таком варианте условия не пойдёт стрелка, разделяющая варианты, когда старший вариант уже неактивен!  Обозначить как ошибку 0454-1}
end;

function TLocalAreaOneSwitchTask.DoStep: Boolean;
begin
  Result := False;
  with Switch(0) do
  begin
    case Step of
    0:
      begin
{        GoToStepWithAttempts(1, 1, 1, LocalArea.SwitchTower.SwitchingAttemptCount, 1); }
      end;
    1:
      begin
        {if OccupiedByVehicle then
        begin
          Result := not Attempt;
          if Result then
          begin
            SayToDialogFmt('%s, не могу перевести стрелку %s, так как её остряки заняты подвижным составом.',
            [Myself.PostAndNameShort, Caption]);
          end;
        end else
        begin
{          LocalAreaSetHandle(SwitchStates(0), True); }
{          GoToStepWithAttempts(2, 1, 1, LocalArea.SwitchTower.SwitchingAttemptCount, 1); }
        end;}
      end;
    2:
      begin
{        if InState(SwitchStates(0)) then
        begin
          Result := True;
        end else
        begin
          Result := not Attempt;
          if Result then
          begin
            SayToDialogFmt('%s, не могу установить стрелку %s по направлению %s.',
            [Myself.PostAndNameShort, Caption, SwitchBlades1.BladesStateText2(SwitchStates(0))]));
          end;
        end; }
      end;
    end;
  end;
end;

{ TLocalAreaSwitchesOutTask }

function TLocalAreaSwitchesOutTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      SetSwitchesOut;
      GotoNextStep(5, 5);
    end;
  1:
    begin
      with LocalArea(0) do
      begin
{        if PreviousLocalArea.SwitchList.HasControl then
        begin
          Perception;
        end; }
      end;
      Result := True;
    end;
  end;
end;

procedure TLocalAreaSwitchesOutTask.SetSwitchesOut;
var
  I: Integer;
{  S: TSwitchState; }
begin
{  with LocalArea(0), SwitchList do
  begin
    for I := 0 to SwitchStatesCount-1 do
    begin
      with SwitchStates[I] do
      begin
        S := PreviousLocalArea.SwitchList.FindSwitchGetState(Switch);
        if Assigned(S) then
        begin
          AddTaskAndWait(-1, 81).AddSwitchState(S);
        end;
      end;
    end;
  end; }
end;

{ TLocalAreaExcludeOrTask }

function TLocalAreaExcludeOrTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      if SwitchStates(0).Switch.GetStateOr(swLockedAsPrevention) then
      begin
        if PreventionSwitchList.SwitchStatesCount = 1 then
        begin
          SayCanNot(SwitchStates(0));
          Result := True;
        end else
        begin
          if SwitchStates(1).Switch.GetStateOr(swLockedAsPrevention) then
          begin
            SayCanNot(SwitchStates(1));
            Result := True;
          end else
          begin
            AddTaskAndWait(1, 81).AddSwitchState(SwitchStates(1));
          end;
        end;
      end else
      begin
        AddTaskAndWait(1, 81).AddSwitchState(SwitchStates(0));
      end; }
    end;
  1:
    begin
{      if SwitchStates(0).InState then
      begin
        SwitchStates(0).Switch.SetState2(swLockedAsPrevention);
        StationTrackEnd.ExcludeFromLocalArea;
      end else
      begin
        if SwitchStates(1).InState then
        begin
          SwitchStates(1).Switch.SetState2(swLockedAsPrevention);
          SwitchStates(0).Switch.ClearState2(swLockedAsPrevention);
          StationTrackEnd.ExcludeFromLocalArea;
        end
      end; }
      Result := True;
    end;
  end;
end;

{procedure TLocalAreaExcludeOrTask.SayCanNot(S: TSwitchState);
begin
  SayToDialogFmt('Не могу исключить %s путь из местного управления, так как стрелка %s ограждает соседний путь.',
  [TimeTableLine(0).Caption, S.Switch.Caption]));
end; }

{ TLocalAreaExclude2Task }

class function TLocalAreaExclude2Task.ActualForWorker(W: TWorker): Boolean;
begin
  Result := False;
{  Result := W.OnBase and W.HasSwitchTower; }
{  if Result then
  begin
    with MainModel.SwitchTowers do
    begin
      with Items[IndexOfByWorker(W)] do
      begin
        Result := (HasLocalArea and not GetStateOr(stExcludeTask));
      end;
    end;
  end; }
end;

function TLocalAreaExclude2Task.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
{      if StationTrackEnd.GetStateOr(steBarrierRequested) then
      begin
        if StationTrackEnd.GetStateOr(steBarrierPermitted) then
        begin
          SayToDialogFmt('%s путь уже исключён из местного управления.', [TimeTableLine(0).Caption]));
          Result := True;
        end else
        begin
          if StationTrackEnd.LocalArea.Activated then
          begin
            AddTaskAndWait(1, 80).AddObjectID(TimeTableLine(0));
          end else
          begin
            SayToDialogFmt('Не могу исключить %s пути из местного управления.', [TimeTableLine(0).Caption]));
            Result := True;
          end;
        end;
      end else
      begin
        SayToDialogFmt('Не имею аппаратного запроса на исключение %s пути из местного управления.', [TimeTableLine(0).Caption]));
        Result := True;
      end; }
    end;
  1:
    begin
      Result := True;
    end;
  end;
end;

procedure TLocalAreaExclude2Task.FillObjectList(List: TStrings);
begin
  with MainModel.SwitchTowerList do
  begin
{    Items[IndexOfByWorker(W)].FillLocalAreaTracks(List); }
  end;
end;

function TLocalAreaExclude2Task.FirstPhrase: String;
begin
  Result := Format('%s, исключите %s путь из местного управления.', [Worker.PostAndNameShort, TimeTableLine(0).Caption]);
end;

{ TECIRTask }

function TECIRTask.CanBreak: Boolean;
begin
  //Result := inherited CanBreak or not TaskEC.GetStateOr(ecIRTask);
end;

function TECIRTask.DoStep: Boolean;
begin
  //TaskEC.GroupER;
  Result := True;
end;

{ TRelayTask }

function TRelayTask.TaskEC: TEC;
begin
  Result := TaskRelay.PowerBranch.EC;
end;

function TRelayTask.TaskRelay: TRelayWithMotor;
begin
  Result := Relay(0) as TRelayWithMotor;
end;

{ TUnblockCounterTask }

class function TUnblockCounterTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := MainModel.CounterList.HasOverflowed;
end;

function TUnblockCounterTask.DoStep: Boolean;
var
  I: Integer;
begin
  Result := False;
  with Counter(0) do
  begin
    case Step of
    0:
      begin
        Result := CheckWorkerOnMyWorkPlace(5, 9, Format('восстановить работу счётчика кнопки %s.', [Caption]));
      end;
    1:
      begin
        WaitWalking;
      end;
    2:
      begin
        SayToDialogFmt('%s, во время восстановления работы счётчика не пользуйтесь кнопкой %s.', [Myself.PostAndNameShort, Caption]);
        SetState(cnRepaired);
        GotoNextStep(3, 5);
      end;
    3:
      begin
        AddTaskAndWait(4, 91).AddData(ID).AddData(1000);
      end;
    4:
      begin
        GotoNextStep(8, 10);
      end;
    5:
      begin
        Repair;
        GotoNextStep(3, 7);
      end;
    6:
      begin
        AddTaskAndWait(7, 91).AddData(ID).AddData(3);
      end;
    7:
      begin
        ClearState(cnRepaired);
        GotoNextStep(3, 5);
      end;
    8:
      begin
        SayToDialogFmt('%s, работа счётчика числа нажатий кнопки %s восстановлена. Установлено показание:  %.4d.',
        [Myself.PostAndNameShort, Caption, CounterValue]);
        Result := True;
      end;
    end;
  end;
end;

procedure TUnblockCounterTask.FillObjectList(List: TStrings);
begin
  MainModel.CounterList.FillObjectsList(List, 0, nil);
end;

function TUnblockCounterTask.FirstPhrase: String;
begin
  Result := Format('%s, восстановите работоспособность счётчика кнопки %s.', [Worker.PostAndNameShort, Counter(0).Caption]);
end;

{ TClickCounterTask }

function TClickCounterTask.DoStep: Boolean;
begin
  Result := False;
  with Counter(0) do
  begin
    if GetStateOr(cnRepairClicked) then
    begin
      ClickUp;
      if CounterValue = NumberData(1) then
      begin
        Result := True;
      end else
      begin
        RepeatStep(1, 1);
      end;
    end else
    begin
      ClickDown;
    end;
  end;
end;

{ TECCancellationTask }

function TECCancellationTask.CanBreak: Boolean;
begin
  //Result := inherited CanBreak or not TaskEC.GetStateOr(ecCancellingAll);
end;

function TECCancellationTask.DoStep: Boolean;
begin
  //TaskEC.ClearState(ecCancellingAll);
  Result := True;
end;

{ TSectionUnlockingTask }

function TSectionUnlockingTask.CanBreak: Boolean;
begin
  with Section(0) do
  begin
    //Result := Occupied or GetStateOr(seRelayKSR);
  end;
end;

function TSectionUnlockingTask.DoStep: Boolean;
begin
  //Section(0).UnlockRoute3;
  Result := True;
end;

{ TAbonentCallTask }

function TAbonentCallTask.CanBreak: Boolean;
begin
  Result := not Worker.OnWorkPlace or not Worker.WorkPlace.GetStateOr(wpRingOut);
end;

function TAbonentCallTask.DoStep: Boolean;
begin
  Telephone.AddWorker(Worker);
  Result := True;
end;

{ TAutoblock2Task }

class function TAutoblock2Task.ActualForWorker(W: TWorker): Boolean;
begin
  //Result := inherited ActualForWorker(W) and ((W as TNeighbour).WorkPlace.AdjoiningTrackYard.YardType = yaAutoBlock2);
end;

{ TReverseAutoblockTask }

function TReverseAutoblockTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if MyTrackLineEnd.GetStateOr(tleDeparture) then
      begin
        if BooleanData(1) then
        begin
          SayToDialogFmt('%s, нажмите и удерживайте кнопку «Вспомогательный приём», соответствующую перегону %s, до прохождения смены направления.',
          [Myself.WorkerPost, TrackName]);
          GoToStepWithAttempts(3, 3, 6, 3, 2);
        end else
        begin
          if MyTrackLineEnd.TrackOccupied(True) then
          begin
            SayToDialogFmt('Перегон %s показывает занятость. Необходимо использовать вспомогательный режим смены направления.', [TrackName]);
            Result := True;
          end else
          begin
            if TaskTrackLine.GetStateOr(tlAssentNotNeeded) or MyTrackLineEnd.GetStateOr(tleAssent) then
            begin
              NeighbourTrackLineEnd.AssentUseStart(False);
              GotoNextStep(3, 5);
            end else
            begin
              SayToDialogFmt('%s, подтвердите смену направления автоблокировки нажатием кнопки.', [Myself.WorkerPost]);
              GoToStepWithAttempts(2, 2, 3, 5, 2);
            end;
          end;
        end;
      end else
      begin
        if NeighbourTrackLineEnd.GetStateOr(tleDeparture) then
        begin
          SayToDialogFmt('Автоблокировка на перегоне %s уже установлена для движения %sчётных поездов.',
          [TrackName, NeighbourTrackLineEnd.OddOrEven]);
        end else
        begin
          SayToDialogFmt('Автоблокировка на перегоне %s не может быть развёрнута', [TrackName]);
        end;
        Result := True;
      end;
    end;
  1:
    begin
      if NeighbourTrackLineEnd.GetStateOr(tleDeparture) then
      begin
        SayToDialogFmt('Направление автоблокировки на перегоне %s изменено на %sчётное.',
        [TrackName, NeighbourTrackLineEnd.OddOrEven]);
      end else
      begin
        SayToDialogFmt('Смена направления автоблокировки на перегоне %s не прошла.', [TrackName]);
      end;
      Result := True;
    end;
  2:
    begin
      if MyTrackLineEnd.GetStateOr(tleAssent) then
      begin
        NeighbourTrackLineEnd.AssentUseStart(False);
        GoToStep(1, 3, 5);
      end else
      begin
        if not Attempt then
        begin
          GoToStep(1, 1, 2);
        end;
      end;
    end;
  3:
    begin
      if MyTrackLineEnd.GetStateOr(tleAuxiliaryArrival) and not NeighbourTrackLineEnd.TrackOccupied(False) then
      begin
        NeighbourTrackLineEnd.AssentUseStart(True);
        GoToStep(1, 3, 5);
      end else
      begin
        if not Attempt then
        begin
          GoToStep(1, 1, 2);
        end;
      end;
    end;
  end;
end;

function TReverseAutoblockTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, разверните автоблокировку на перегоне %s%s.', [NeighbourStationName, TrackName, AuxiliaryModeText]);
end;

{ TReverseAutoblockQueryTask }

function TReverseAutoblockQueryTask.DoStep: Boolean;
begin
  Result := False;
  case Step of
  0:
    begin
      if NeighbourTrackLineEnd.GetStateOr(tleDeparture) then
      begin
        if BooleanData(1) then
        begin
          SayToDialogFmt('%s, нажмите кнопку «Вспомогательнон отправление», соответствующую перегону %s.', [Myself.WorkerPost, TrackName]);
          GoToStepWithAttempts(3, 3, 6, 3, 2);
        end else
        begin
          if TaskTrackLine.GetStateOr(tlAssentNotNeeded) then
          begin
            SayToDialogFmt('Разрешаю развернуть автоблокировку на перегоне %s. Дача аппаратного согласия для этого не требуется.',
            [TrackName]);
            Result := True;
          end else
          begin
            if NeighbourTrackLineEnd.TrackOccupied(False) then
            begin
              SayToDialogFmt('Перегон %s показывает занятость. Необходимо использовать вспомогательный режим смены направления.',
              [TrackName]);
              Result := True;
            end else
            begin
              SayToDialogFmt('Разрешаю сменить направление автоблокировки на перегоне %s на %sчётное. Даю аппаратное согласие.',
              [TrackName, NeighbourTrackLineEnd.OddOrEven]);
              NeighbourTrackLineEnd.AssentGiveStart;
              GotoNextStep(6, 9);
            end;
          end;
        end;
      end else
      begin
        if MyTrackLineEnd.GetStateOr(tleDeparture) then
        begin
          SayToDialogFmt('Автоблокировка на перегоне %s уже установлена для движения %sчётных поездов.',
          [TrackName, MyTrackLineEnd.OddOrEven]);
        end else
        begin
          SayToDialogFmt('Автоблокировка на перегоне %s не может быть развёрнута', [TrackName]);
        end;
        Result := True;
      end;
    end;
  1:
    begin
      NeighbourTrackLineEnd.AssentCancellationStart;
      GotoNextStep(2, 4);
    end;
  2:
    begin
      if MyTrackLineEnd.GetStateOr(tleDeparture) then
      begin
        SayToDialogFmt('Направление автоблокировки на перегоне %s изменено на %sчётное.', [TrackName, MyTrackLineEnd.OddOrEven]);
      end else
      begin
        SayToDialogFmt('Смена направления автоблокировки на перегоне %s не прошла.', [TrackName]);
      end;
      Result := True;
    end;
  3:
    begin
      NeighbourTrackLineEnd.SetState(tleAuxiliaryArrival);
      GotoNextStep(6, 8);
    end;
  4:
    begin
      NeighbourTrackLineEnd.ClearState(tleAuxiliaryArrival);
      GoToStep(2, 3, 3);
    end;
  end;
end;

function TReverseAutoblockQueryTask.FirstPhrase: String;
begin
  Result := Format('Дежурный по станции %s, дайте согласие на разворот автоблокировки на перегоне %s%s.',
  [NeighbourStationName, TrackName, AuxiliaryModeText]);
end;

{ TCornerRouteUnlockTask }

function TCornerRouteUnlockTask.CanBreak: Boolean;
begin
  //Result := TaskSignalDevice.SectionFrom.Occupied;
end;

function TCornerRouteUnlockTask.DoStep: Boolean;
begin
  //TaskSignalDevice.SectionFrom.IRRoute;
  Result := True;
end;

function TCornerRouteUnlockTask.TaskSignalDevice: TStationSignalDevice;
begin
  Result := SignalDevice(0) as TStationSignalDevice;
end;

{ TSetSealsTask }

class function TSetSealsTask.ActualForWorker(W: TWorker): Boolean;
begin
  Result := (MainModel.SealList.StatesOffCount(slSealed)>0);
end;

function TSetSealsTask.DoStep: Boolean;
var
  D: Integer;
begin
  Result := False;
  case Step of
  0:
    begin
      Result := CheckWorkerOnMyWorkPlace(5, 9, 'опломбировать кнопки на аппарате управления.');
    end;
  1:
    begin
      if Worker.OnMyWorkPlace then
      begin
        ScanSeals;
        GotoNextStep(15, 20);
      end;
    end;
  2:
    begin
      SayToDialogFmt('На аппарате управления отсутствует %s. Приступаю к опломбированию.', [Tseal.CountInGenitiveCaseStr(Data.Count)]);
      GotoNextStep(10, 15);
    end;
  3:
    begin
      Seal(0).SetSeal;
      DeleteData(0, 1);
      if Data.Count = 0 then
      begin
        GotoNextStep(5, 8);
      end else
      begin
        RepeatStep(15, 20);
      end;
    end;
  4:
    begin
      D := MainModel.SealList.StatesOffCount(slSealed);
      SayToDialogFmt('Опломбирование кнопок на аппарате управления закончено.%s', [IfThen(D>0,
      Format(' По причине использования в настоящий момент не %s %s.', [WordCase0(D, 'опломбирован', 9), WordCase1Str(D, 'кноп', 10, True)]))]);
      Result := True;
    end;
  end;
end;

procedure TSetSealsTask.ScanSeals;
var
  I: Integer;
begin
  {for I := 0 to Pred(MainModel.SealList.Count) do
  begin
    with MainModel.Seals[I] do
    begin
      if not GetStateOr(slSealed) then
      begin
        AddData(ID);
      end;
    end;
  end;}
end;

initialization

begin
  CreateIdentifiers;
end;

finalization

begin
  FreeIdentifiers;
end;

end.
