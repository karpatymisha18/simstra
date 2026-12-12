////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль работы с клеточным интерфейсом.                                    //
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

unit CellBoard;

interface

uses
  Types, Classes, Graphics, Controls, StdCtrls, Contnrs, FPTimer, LCLType, Logic, BasicObjectsUnit, ResourceProviderUnit,
  GameUnit, MainModelUnit;

type
  TBoard = class;
  TLayedBoard = class;

  { TBoardCellBody }

  TBoardCellBody = class(TObject)
  strict private
    fBoard: TBoard;
    fOffset: TPoint;
    fState: SmallInt;
    fPhase: SmallInt;
  private
    procedure Flip;
    procedure SetData( O: TPoint; S, P: SmallInt);
    procedure SetData0;
    function TileID(State, Phase: Integer): Integer;
  protected
    procedure DrawCell(SolidSimstraBitmap, {%H-}AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect); virtual;
    property Board: TBoard read fBoard;
    property OffSet: TPoint read fOffSet;
    property State: SmallInt read fState;
    property Phase: SmallInt read fPhase write fPhase;
  public
    constructor Create(ABoard: TBoard);
  end;

  { TCellBackground }

  TCellBackground = class(TBoardCellBody)
  strict private
    fBackColor: TColor;
  protected
    procedure DrawCell(SolidSimstraBitmap, AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect); override;
    property BackColor: TColor read fBackColor write fBackColor;
  public
    constructor Create(ABoard: TBoard);
  end;

  { TBoardCell }

  TBoardCell = class(TBoardCellBody)
  strict private
    fAura: SmallInt;
  private
    procedure SetPhaseAndAura(P, A: SmallInt);
  protected
    procedure DrawCell(SolidSimstraBitmap, AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect); override;
    property Aura: SmallInt read fAura;
  public
    constructor Create(ABoard: TBoard);
  end;

  { TBoard }

  TBoard = class(TCustomControl)
  strict private
    fColCount: Integer;
    fRowCount: Integer;
    fFrame: TSimstraBitmap;
    fFrameBack: TSimstraBitmap;
    fFrameAura: TSimstraBitmap;
    fHasBorder: Boolean;
    fUpdateBackNeeded: Boolean;
    fBackColor: TColor;
    fTimerCounter: Cardinal;
    fFrameCounter: Cardinal;
    fPreviousCellPosition: TPoint;
    fCells: array of TCellBackground;
    procedure CreateFrames(X, Y: Integer);
    function GetBackgroundCells(X, Y: Integer): TCellBackground;
    function InCells(P: TPoint): Boolean;
    procedure SetBackColor(AValue: TColor);
    procedure SetHasBorder(AValue: Boolean);
    procedure SetPreviousCellPosition(AValue: TPoint);
  private
    function BoardCellPos(AX, AY: Integer): TPoint;
    function BoardCellOffset(AX, AY: Integer): TPoint;
    function InBoard(P: TPoint): Boolean; overload;
    function InBoard(X, Y: Integer): Boolean; overload;
    function OrdCellToPoint(N: Integer): TPoint;
    function PointToOrdCell(AX, AY: Integer): Integer;
  strict protected
    function BoardHint: String; virtual;
    procedure CreateCells; virtual;
    procedure CreateLayers; virtual; abstract;
    procedure DestroyCells; virtual;
    procedure DrawFrame; virtual;
    procedure DrawFrameBack; virtual;
    procedure DrawFrameBackground; virtual;
    procedure InitCellBackground({%H-}C: TCellBackground); virtual;
    procedure LeaveBoard; virtual;
    procedure PreviousCellPositionChanged; virtual;
    procedure ResizeArray; virtual;
    function ScrolledX: Integer; virtual;
  protected
    procedure CalculatePreferredSize(var PreferredWidth, PreferredHeight: integer; {%H-}WithThemeSpace: Boolean); override;
    procedure DoExit; override;
    procedure MouseLeave; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure Paint; override;
    class function TileList: TSimstraBitmapTileList; virtual; abstract;
    procedure Timer; virtual;
    property TimerCounter: Cardinal read fTimerCounter;
    property Frame: TSimstraBitmap read fFrame;
    property FrameBack: TSimstraBitmap read fFrameBack;
    property FrameAura: TSimstraBitmap read fFrameAura;
    property UpdateBackNeeded: Boolean read fUpdateBackNeeded write fUpdateBackNeeded;
    property PreviousCellPosition: TPoint read fPreviousCellPosition write SetPreviousCellPosition;
  public
    constructor Create(TheOwner: TComponent); override; overload;
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); virtual; overload;
    destructor Destroy; override;
    class function CellHeight: Integer;
    function CellsCount: Integer;
    class function CellWidth: Integer;
    procedure InvalidateBoard;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    property BackgroundCells[X, Y: Integer]: TCellBackground read GetBackgroundCells;
    property ColCount: Integer read fColCount;
    property RowCount: Integer read fRowCount;
    property HasBorder: Boolean read fHasBorder write SetHasBorder default False;
    property BackColor: TColor read fBackColor write SetBackColor default clBtnFace;
    property FrameCounter: Cardinal read fFrameCounter;
  end;

  { TBoardLayer }

  TBoardLayer = class(TObject)
  strict private
    fID: Integer;
    fLayedBoard: TLayedBoard;
    fBoardCells: array of TBoardCell;
    function GetBoardCells(X, Y: Integer): TBoardCell;
  private
    procedure CreateCells;
    procedure DestroyCells;
    procedure DrawLayer;
    procedure ResizeArray;
  strict protected
    property ID: Integer read fID;
  public
    constructor Create(ABoard: TLayedBoard; I: Integer);
    destructor Destroy; override;
    property LayedBoard: TLayedBoard read fLayedBoard;
    property BoardCells[X, Y: Integer]: TBoardCell read GetBoardCells; default;
  end;

  { TLayedBoard }

  TLayedBoard = class(TBoard)
  strict private
    fBoardLayers: array of TBoardLayer;
    function GetBoardLayers(N: Integer): TBoardLayer;
    function GetBoardLayersCount: Integer;
  strict protected
    procedure CreateCells; override;
    procedure CreateLayers; override;
    function CreateLayersCount: Integer; virtual;
    procedure DestroyCells; override;
    procedure DrawFrame; override;
    procedure ResizeArray; override;
  protected
    procedure DrawAura({%H-}I: Integer; {%H-}CellRect: TRect); virtual;
  public
    destructor Destroy; override;
    property BoardLayersCount: Integer read GetBoardLayersCount;
    property BoardLayers[N: Integer]: TBoardLayer read GetBoardLayers;
  end;

  { TPultBoard }

  TPultBoard = class(TLayedBoard)
  strict private
    fPreviousBoardPosition: TPoint;
    fScrollBar: TScrollBar;
    fFlashLight: TSimstraBitmap;
    function CurrentCell: TPultCell;
    procedure DrawFlashLight;
    class procedure DrawWatermark(SimstraBitmap: TSimstraBitmap);
    class function FlashLightMaskSimstraBitmap: TSimstraBitmap;
    function HasCurrentCell: Boolean;
    function HasPultCell(X, Y: Integer): Boolean;
    function HasScrollBar: Boolean;
    function MouseDistance(P: TPoint): TPoint;
    procedure PreparePultLamps;
    procedure SetScrollBar(AValue: TScrollBar);
    function ViewingAngle: Double;
  strict protected
    function BoardHint: String; override;
    procedure CreateCells; override;
    function CreateLayersCount: Integer; override;
    procedure DrawFrame; override;
    procedure DrawFrameBack; override;
    procedure DrawFrameBackground; override;
    procedure InitCellBackground(C: TCellBackground); override;
    procedure LeaveBoard; override;
    procedure PreviousCellPositionChanged; override;
    function ScrolledX: Integer; override;
  protected
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    class function TileList: TSimstraBitmapTileList; override;
    procedure Timer; override;
    property PreviousBoardPosition: TPoint read fPreviousBoardPosition;
    property FlashLight: TSimstraBitmap read fFlashLight;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    destructor Destroy; override;
    procedure DoEnd;
    procedure DoHome;
    procedure DoLeft;
    procedure DoPoint(N: Integer);
    procedure DoRight;
    class function ExportPultBank(const S: String): Boolean;
    function ParsePultDraft(List: TStrings; B: TSimstraBitmap): Integer;
    procedure ResizeForm;
    function SaveScreenShot(const S: String): Boolean;
    property ScrollBar: TScrollBar read fScrollBar write SetScrollBar;
  end;

  { TTextBoard }

  TTextBoard = class(TLayedBoard)
  strict private
    fBoardString: String;
  private
    function CharID(N: Integer): Integer;
    class function CyrillizeString(const S: String): String;
    procedure DoReturn(N: Integer);
    procedure FromNumber(N: Int64);
    procedure FromTime(T: TDateTime);
    function IsEndSpace(N: Integer): Boolean;
    function IsSpaces(N, C: Integer): Boolean;
    function LineEndPos(N: Integer): Integer;
    function LineStartPos(N: Integer): Integer;
    function SpacesToDelete(N: Integer; DoForward: Boolean = True): Integer;
  strict protected
    procedure CreateCells; override;
    procedure DeleteText(N, C: Integer); virtual;
    procedure InsertSpaces(N, C: Integer); virtual;
    class function SpaceChar: String; virtual;
    class function UpperCaseString(const S: String): String; virtual;
  protected
    procedure DoDelete(N: Integer); virtual;
    procedure InsDel(InsChar: String; InsPos, DelPos: Integer); virtual;
    class function LegalCharacters: String; virtual;
    property BoardString: String read fBoardString;
  public
    procedure ClearBoard; virtual;
    procedure ClearLine(N: Integer); virtual;
    procedure DeleteLine(N: Integer); virtual;
    function IsEmptyText: Boolean; virtual;
    procedure WriteLine(N: Integer; const S: String); virtual;
    function WriteText(X, Y: Integer; const S: String): Integer; virtual;
  end;

  { TPragotronBoard }

  TPragotronBoard = class(TTextBoard)
  const
    FlipChance = 10;
  strict private
    function IsCellCorrect(N: Integer): Boolean;
  strict protected
    procedure CreateCells; override;
    class function UpperCaseString(const S: String): String; override;
  protected
    class function TileList: TSimstraBitmapTileList; override;
    procedure Timer; override;
  end;

  { TVisInformBoard }

  TVisInformBoard = class(TTextBoard)
  strict protected
    function CharColor({%H-}N: Integer): TColor; virtual;
    procedure CreateCells; override;
  protected
    procedure DrawAura(I: Integer; CellRect: TRect); override;
    class function LegalCharacters: String; override;
    class function TileList: TSimstraBitmapTileList; override;
  end;

  { TColoredVisInformBoard }

  TColoredVisInformBoard = class(TVisInformBoard)
  strict private
    fFontColor: TColor;
    fCursorColor: TColor;
    fCellColors: TColorDynArray;
    function GetCellColors(N: Integer): TColor;
    class procedure RecolorArray(A: TColorDynArray; C: TColor);
    procedure SetFontColor(AValue: TColor);
  private
    procedure InsertColors(N, C: Integer);
  strict protected
    function CharColor(N: Integer): TColor; override;
    procedure DeleteText(N, C: Integer); override;
    procedure FromObject(N: TColoredNoteBook); virtual;
    procedure InsertSpaces(N, C: Integer); override;
    procedure ResizeArray; override;
    procedure ToObject(N: TColoredNoteBook); virtual;
  protected
    procedure InsDel(InsChar: String; InsPos, DelPos: Integer); override;
    procedure Recolor(N1, N2: Integer); overload;
    property CellColors[N: Integer]: TColor read GetCellColors;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    destructor Destroy; override;
    procedure ClearBoard; override;
    procedure ClearLine(N: Integer); override;
    procedure Recolor(P: TPoint; N: Integer); overload;
    function WriteText(X, Y: Integer; const S: String): Integer; override;
    property FontColor: TColor read fFontColor write SetFontColor;
    property CursorColor: TColor read fCursorColor write fCursorColor;
  end;

  { TPultDateTimeVisInformBoard }

  TPultDateTimeVisInformBoard = class(TColoredVisInformBoard)
  protected
    procedure Timer; override;
  end;

  { TVisInformBoardText }

  TVisInformBoardText = class(TColoredVisInformBoard)
  strict private
    fCursorPos: SmallInt;
    fInsertMode: Boolean;
    fOnDataChanged: TNotifyEvent;
    procedure DoDown;
    procedure DoEnd;
    procedure DoHome;
    procedure DoLeft;
    procedure DoRight;
    procedure DoUp;
  strict protected
    procedure ResizeArray; override;
  protected
    procedure DataChanged; virtual;
    procedure DoDelete(N: Integer); override;
    procedure DrawAura(I: Integer; CellRect: TRect); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    property CursorPos: SmallInt read fCursorPos;
    property InsertMode: Boolean read fInsertMode write fInsertMode;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    procedure ClearBoard; override;
    procedure FromObject(N: TColoredNoteBook); override;
    procedure ToObject(N: TColoredNoteBook); override;
    property TabOrder;
    property TabStop;
    property OnDataChanged: TNotifyEvent read fOnDataChanged write fOnDataChanged;
  end;

  { TVisInformBoardDigital }

  TVisInformBoardDigital = class(TVisInformBoardText)
  strict private
    fInvalidNumberColor: TColor;
    procedure ClickDigit(B: Boolean);
  strict protected
    procedure DrawFrame; override;
    function IsClickStopped: Boolean; virtual;
    class function SpaceChar: String; override;
  protected
    function DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    function DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    function IsDigitalValid: Boolean; virtual;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    property InvalisNumberColor: TColor read fInvalidNumberColor write fInvalidNumberColor;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    procedure ClearLine({%H-}N: Integer); override;
    procedure DeleteLine({%H-}N: Integer); override;
    procedure WriteLine({%H-}N: Integer; const {%H-}S: String); override;
    function WriteText({%H-}X, {%H-}Y: Integer; const {%H-}S: String): Integer; override;
  end;

  { TVisInformBoardNumber }

  TVisInformBoardNumber = class(TVisInformBoardDigital)
  private
    function DefaultMaxValue: Int64;
    function GetNumber: Int64;
    procedure SetNumber(AValue: Int64);
  public
    property Number: Int64 read GetNumber write SetNumber;
  end;

  { TVisInformBoardRangedNumber }

  TVisInformBoardRangedNumber = class(TVisInformBoardNumber)
  strict private
    fMinValue: Int64;
    fMaxValue: Int64;
  private
    procedure SetMinMax;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    property MinValue: Int64 read fMinValue write fMinValue;
    property MaxValue: Int64 read fMaxValue write fMaxValue;
  end;

  { TVisInformBoardVNumberWithCheckDigit }

  TVisInformBoardVNumberWithCheckDigit = class(TVisInformBoardNumber)
  strict private
    fAutoCorrect: Boolean;
    procedure SetAutoCorrect(AValue: Boolean);
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    property AutoCorrect: Boolean read fAutoCorrect write SetAutoCorrect default True;
  end;

  { TVisInformBoardCargoCode }

  TVisInformBoardCargoCode = class(TVisInformBoardVNumberWithCheckDigit)
  protected
    procedure DataChanged; override;
    function IsDigitalValid: Boolean; override;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
  end;

  { TVisInformBoardVehicleNumber }

  TVisInformBoardVehicleNumber = class(TVisInformBoardVNumberWithCheckDigit)
  protected
    procedure DataChanged; override;
    function IsDigitalValid: Boolean; override;
  end;

  { TVisInformBoardVehicleNumber8 }

  TVisInformBoardVehicleNumber8 = class(TVisInformBoardVehicleNumber)
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
  end;

  { TVisInformBoardVehicleNumber12 }

  TVisInformBoardVehicleNumber12 = class(TVisInformBoardVehicleNumber)
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
  end;

  { TVisInformBoardTime }

  TVisInformBoardTime = class(TVisInformBoardDigital)
  strict private
    function GetTime: TDateTime;
    function Hour: Integer;
    function Minute: Integer;
    procedure SetTime(AValue: TDateTime);
  strict protected
    function IsClickStopped: Boolean; override;
  protected
    procedure DataChanged; override;
    procedure DoDelete({%H-}N: Integer); override;
    function IsDigitalValid: Boolean; override;
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
  public
    constructor Create(TheOwner: TComponent; AColCount, ARowCount: Integer); override;
    property Time: TDateTime read GetTime write SetTime;
  end;

implementation

uses
  SysUtils, Forms, Math, LazUTF8, BGRABitmapTypes, ConstantsUnit;

type

  { TCellBoardCommonTimer }

  TCellBoardCommonTimer = class(TFPCustomTimer)
  strict private
    fObjectList: TObjectList;
  private
    procedure CommonTimer(Sender: TObject);
  public
    constructor Create(TheOwner: TComponent); override;
    destructor Destroy; override;
    property ObjectList: TObjectList read fObjectList;
  end;

var
  CellBoardCommonTimer: TCellBoardCommonTimer = nil;

const
  VisInformDotCharset : array[0 .. 131, 0 .. 6] of Byte = (
  (0, 0, 0, 0, 0, 0, 0), // Пробел
  (14, 17, 25, 21, 19, 17, 14), // 0
  (4, 6, 4, 4, 4, 4, 14), // 1
  (14, 17, 16, 8, 4, 2, 31), // 2
  (31, 16, 8, 12, 16, 17, 14), // 3
  (8, 12, 10, 9, 31, 8, 8), // 4
  (31, 1, 15, 16, 16, 17, 14), // 5
  (14, 1, 1, 15, 17, 17, 14), // 6
  (31, 16, 8, 4, 2, 1, 1), // 7
  (14, 17, 17, 14, 17, 17, 14), // 8
  (14, 17, 17, 30, 16, 16, 14), // 9
  (4, 10, 17, 17, 31, 17, 17), // А
  (31, 1, 1, 15, 17, 17, 15), // Б
  (15, 17, 17, 15, 17, 17, 15), // В
  (31, 1, 1, 1, 1, 1, 1), // Г
  (30, 18, 18, 18, 18, 31, 17), // Д
  (31, 1, 1, 31, 1, 1, 31), // Е
  (10, 0, 31, 1, 31, 1, 31), // Ё
  (21, 21, 14, 4, 14, 21, 21), // Ж
  (14, 17, 16, 12, 16, 17, 14), // З
  (17, 17, 25, 21, 19, 17, 17), // И
  (21, 17, 25, 21, 19, 17, 17), // Й
  (17, 9, 5, 3, 5, 9, 17), // К
  (28, 18, 18, 18, 18, 18, 17), // Л
  (17, 27, 21, 17, 17, 17, 17), // М
  (17, 17, 17, 31, 17, 17, 17), // Н
  (14, 17, 17, 17, 17, 17, 14), // О
  (31, 17, 17, 17, 17, 17, 17), // П
  (15, 17, 17, 15, 1, 1, 1), // Р
  (14, 17, 1, 1, 1, 17, 14), // С
  (31, 4, 4, 4, 4, 4, 4), // Т
  (17, 17, 17, 30, 16, 16, 15), // У
  (4, 14, 21, 21, 21, 14, 4), // Ф
  (17, 17, 10, 4, 10, 17, 17), // Х
  (9, 9, 9, 9, 9, 31, 16), // Ц
  (17, 17, 17, 30, 16, 16, 16), // Ч
  (21, 21, 21, 21, 21, 21, 31), // Ш
  (21, 21, 21, 21, 21, 31, 16), // Щ
  (3, 2, 2, 14, 18, 18, 14), // Ъ
  (17, 17, 17, 23, 25, 25, 23), // Ы
  (1, 1, 1, 15, 17, 17, 15), // Ь
  (14, 17, 17, 28, 17, 17, 14), // Э
  (9, 21, 21, 23, 21, 21, 9), // Ю
  (30, 17, 17, 30, 20, 18, 17), // Я
  (15, 17, 17, 17, 17, 17, 15), // D
  (31, 1, 1, 15, 1, 1, 1), // F
  (14, 17, 1, 1, 25, 17, 14), // G
  (14, 4, 4, 4, 4, 4, 14), // I
  (16, 16, 16, 16, 16, 17, 14), // J
  (1, 1, 1, 1, 1, 1, 31), // L
  (17, 17, 19, 21, 25, 17, 17), // N
  (14, 17, 17, 17, 21, 25, 14), // Q
  (15, 17, 17, 15, 5, 9, 15), // R
  (14, 17, 1, 14, 16, 17, 14), // S
  (17, 17, 17, 17, 17, 17, 14), // U
  (17, 17, 17, 17, 17, 10, 4), // V
  (21, 21, 21, 21, 21, 21, 10), // W
  (17, 17, 10, 4, 4, 4, 4), // Y
  (31, 16, 8, 4, 2, 1, 31), // Z
  (4, 4, 4, 4, 4, 0, 4), // !
  (4, 4, 0, 0, 0, 0, 0), // '
  (25, 9, 9, 11, 13, 9, 9), // №
  (0, 0, 4, 4, 0, 4, 4), // :
  (3, 19, 8, 4, 2, 25, 24), // %
  (0, 0, 4, 4, 0, 4, 2), // ;
  (8, 4, 4, 4, 4, 4, 8), // (
  (2, 4, 4, 4, 4, 4, 2), // )
  (0, 21, 14, 31, 14, 21, 0), // *
  (0, 4, 4, 31, 4, 4, 0), // +
  (0, 0, 0, 0, 0, 2, 1), // ,
  (0, 0, 0, 31, 0, 0, 0), // -
  (0, 0, 0, 0, 0, 2, 2), // .
  (0, 16, 8, 4, 2, 1, 0), // /
  (14, 17, 16, 8, 4, 0, 4), // ?
  (0, 8, 4, 2, 4, 8, 0), // <
  (0, 2, 4, 8, 4, 2, 0), // >
  (0, 0, 31, 0, 31, 0, 0), // =
  (0, 20, 10, 5, 10, 20, 0), // «
  (0, 5, 10, 20, 10, 5, 0), // »
  (14, 17, 29, 21, 29, 1, 30), // @
  (0, 0, 14, 16, 30, 17, 30), // а
  (14, 1, 15, 17, 17, 17, 14), // б
  (0, 0, 15, 17, 15, 17, 15), // в
  (0, 0, 31, 1, 1, 1, 1), // г
  (0, 0, 30, 18, 18, 31, 17), // д
  (0, 0, 14, 17, 31, 1, 14), // е
  (10, 0, 14, 17, 31, 1, 14), // ё
  (0, 0, 21, 21, 31, 21, 21), // ж
  (0, 0, 15, 16, 12, 16, 15), // з
  (0, 0, 17, 25, 21, 19, 17), // и
  (14, 0, 17, 25, 21, 19, 17), // й
  (0, 0, 17, 9, 7, 9, 17), // к
  (0, 0, 28, 18, 18, 18, 17), // л
  (0, 0, 17, 27, 21, 17, 17), // м
  (0, 0, 17, 17, 31, 17, 17), // н
  (0, 0, 14, 17, 17, 17, 14), // о
  (0, 0, 31, 17, 17, 17, 17), // п
  (0, 0, 15, 17, 15, 1, 1), // р
  (0, 0, 30, 1, 1, 1, 30), // с
  (0, 0, 31, 4, 4, 4, 4), // т
  (0, 0, 17, 17, 30, 16, 15), // у
  (0, 0, 4, 31, 21, 31, 4), // ф
  (0, 0, 17, 10, 4, 10, 17), // х
  (0, 0, 9, 9, 9, 31, 16), // ц
  (0, 0, 17, 17, 30, 16, 16), // ч
  (0, 0, 21, 21, 21, 21, 31), // ш
  (0, 0, 21, 21, 21, 31, 16), // щ
  (0, 0, 3, 2, 14, 18, 14), // ъ
  (0, 0, 17, 17, 23, 25, 23), // ы
  (0, 0, 1, 1, 15, 17, 15), // ь
  (0, 0, 15, 16, 28, 16, 15), // э
  (0, 0, 9, 21, 23, 21, 9), // ю
  (0, 0, 30, 17, 30, 18, 17), // я
  (1, 1, 15, 17, 17, 17, 15), // b
  (16, 16, 30, 17, 17, 17, 30), // d
  (12, 4, 14, 4, 4, 4, 2), // f
  (0, 0, 14, 17, 30, 16, 30), // g
  (1, 1, 15, 17, 17, 17, 17), // h
  (4, 0, 6, 4, 4, 4, 14), // i
  (4, 0, 6, 4, 4, 4, 3), // j
  (1, 1, 17, 9, 7, 9, 17), // k
  (6, 4, 4, 4, 4, 4, 8), // l
  (0, 0, 11, 21, 21, 21, 21), // m
  (0, 0, 13, 19, 17, 17, 17), // n
  (0, 0, 22, 25, 17, 30, 16), // q
  (0, 0, 13, 19, 1, 1, 1), // r
  (0, 0, 30, 1, 14, 16, 15), // s
  (4, 4, 14, 4, 4, 4, 8), // t
  (0, 0, 17, 17, 17, 25, 22), // u
  (0, 0, 17, 17, 17, 10, 4), // v
  (0, 0, 21, 21, 21, 21, 10), // w
  (0, 0, 31, 8, 4, 2, 31)); // z

{ TBoardCellBody }

constructor TBoardCellBody.Create(ABoard: TBoard);
begin
  inherited Create;
  fBoard := ABoard;
  fState := -1;
  fPhase := -1;
end;

procedure TBoardCellBody.DrawCell(SolidSimstraBitmap, AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect);
var
  Rect: TRect;
begin
  if (State > -1) and (Phase > -1) then
  begin
    Rect := CellRect;
    Rect.Offset(OffSet.X, Offset.Y);
    SolidSimstraBitmap.PutImage(Rect.Left, Rect.Top, Board.TileList[TileID(State, Phase)], dmSetExceptTransparent);
  end;
end;

procedure TBoardCellBody.Flip;
begin
  with Board.TileList do
  begin
    if RotateInc(fPhase, 0, TilesCountX - 1) then
    begin
      RotateInc(fState, 0, TilesCountY - 1);
    end;
  end;
end;

procedure TBoardCellBody.SetData(O: TPoint; S, P: SmallInt);
begin
  fOffset := O;
  fState := S;
  fPhase := IfThen(S > -1, P, -1);
end;

procedure TBoardCellBody.SetData0;
begin
  SetData(TPoint.Zero, 0, 0);
end;

function TBoardCellBody.TileID(State, Phase: Integer): Integer;
begin
  Result := Phase + State * Board.TileList.TilesCountX;
end;

{ TCellBackground }

constructor TCellBackground.Create(ABoard: TBoard);
begin
  inherited Create(ABoard);
  fBackColor := clNone;
end;

procedure TCellBackground.DrawCell(SolidSimstraBitmap, AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect);
begin
  if BackColor <> clNone then
  begin
    if Board.HasBorder then
    begin
      SolidSimstraBitmap.Brick(CellRect, BackColor, PultCellIntensity);
    end;
  end;
  inherited DrawCell(SolidSimstraBitmap, AuraSimstraBitmap, CellRect);
end;

{ TBoardCell }

constructor TBoardCell.Create(ABoard: TBoard);
begin
  inherited Create(ABoard);
  fAura := -1;
end;

procedure TBoardCell.DrawCell(SolidSimstraBitmap, AuraSimstraBitmap: TSimstraBitmap; const CellRect: TRect);
var
  Rect: TRect;
begin
  if (State > -1) and (Aura > -1) then
  begin
    Rect := CellRect;
    Rect.Offset(OffSet.X, Offset.Y);
    AuraSimstraBitmap.PutImage(Rect.Left, Rect.Top, Board.TileList[TileID(State, Aura)], dmLinearBlend);
  end;
  inherited DrawCell(SolidSimstraBitmap, AuraSimstraBitmap, CellRect);
end;

procedure TBoardCell.SetPhaseAndAura(P, A: SmallInt);
begin
  Phase := P;
  fAura := A;
end;

{ TBoard }

constructor TBoard.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  ControlStyle := [csCaptureMouse, csClickEvents, csOpaque, csFixedWidth, csFixedHeight];
  CellBoardCommonTimer.ObjectList.Add(Self);
  PreviousCellPosition := Point(-1, -1);
  DoubleBuffered := True;
end;

constructor TBoard.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  Create(TheOwner);
  fColCount := AColCount;
  fRowCount := ARowCount;
  fFrame := TSimstraBitmap.Create(CellWidth * ColCount, CellHeight * RowCount);
  fFrameBack := TSimstraBitmap.Create(Frame.Width, Frame.Height);
  fFrameAura := TSimstraBitmap.Create(Frame.Width, Frame.Height);
  SetBounds(Left, Top, Frame.Width, Frame.Height);
  CreateLayers;
  ResizeArray;
  CreateCells;
  UpdateBackNeeded := True;
  InvalidateBoard;
  with Constraints do
  begin
    MaxWidth := Frame.Width;
    MaxHeight := Frame.Height;
    MinWidth := Frame.Width;
    MinHeight := Frame.Height;
  end;
end;

function TBoard.BoardCellPos(AX, AY: Integer): TPoint;
begin
  with Result do
  begin
    X := (-ScrolledX + AX) div CellWidth;
    Y := AY div CellHeight;
  end;
end;

function TBoard.BoardHint: String;
begin
  Result := '';
end;

procedure TBoard.CalculatePreferredSize(var PreferredWidth, PreferredHeight: integer; WithThemeSpace: Boolean);
begin
  PreferredWidth := Frame.Width;
  PreferredHeight := Frame.Height;
end;

class function TBoard.CellHeight: Integer;
begin
  Result := TileList[0].Height;
end;

function TBoard.BoardCellOffset(AX, AY: Integer): TPoint;
begin
  with Result do
  begin
    X := AX mod CellWidth;
    Y := AY mod CellHeight;
  end;
end;

function TBoard.CellsCount: Integer;
begin
  Result := ColCount * RowCount;
end;

class function TBoard.CellWidth: Integer;
begin
  Result := TileList[0].Width;
end;

procedure TBoard.CreateCells;
var
  I: Integer;
begin
  for I := 0 to High(fCells) do
  begin
    fCells[I] := TCellBackground.Create(Self);
    InitCellBackground(fCells[I]);
  end;
end;

procedure TBoard.CreateFrames(X, Y: Integer);
begin
  if Assigned(FrameBack)
  then
  begin
    FreeAndNil(fFrameBack);
  end;
  fFrameBack := TSimstraBitmap.Create(X, Y);
  if Assigned(Frame)
  then
  begin
    FreeAndNil(fFrame);
  end;
  fFrame := TSimstraBitmap.Create(X, Y);
  if Assigned(FrameAura)
  then
  begin
    FreeAndNil(fFrameAura);
  end;
  fFrameAura := TSimstraBitmap.Create(X, Y);
end;

destructor TBoard.Destroy;
begin
  CellBoardCommonTimer.ObjectList.Remove(Self);
  DestroyCells;
  SetLength(fCells, 0);
  FreeAndNil(fFrame);
  FreeAndNil(fFrameBack);
  inherited Destroy;
end;

procedure TBoard.DestroyCells;
var
  I: Integer;
begin
  for I := 0 to High(fCells) do
  begin
    FreeAndNil(fCells[I]);
  end;
end;

procedure TBoard.DoExit;
begin
  inherited DoExit;
  LeaveBoard;
end;

procedure TBoard.DrawFrame;
begin
  Inc(fFrameCounter);
  if UpdateBackNeeded then
  begin
    DrawFrameBack;
  end;
  Frame.PutImage(0, 0, FrameBack, dmSet);
  FrameAura.Fill(BGRAPixelTransparent);
end;

procedure TBoard.DrawFrameBack;
var
  I: Integer;
  CellRect: TRect;
begin
  DrawFrameBackground;
  CellRect := Rect(0, 0, CellWidth, CellHeight);
  with FrameBack do
  begin
    for I := 0 to High(fCells) do
    begin
      fCells[I].DrawCell(FrameBack, nil, CellRect);
      CellRect.Offset(CellWidth, 0);
      if CellRect.Left = Width then
      begin
        CellRect.Offset(-Width, CellHeight);
      end;
    end;
  end;
  UpdateBackNeeded := False;
end;

procedure TBoard.DrawFrameBackground;
begin
  FrameBack.Fill(ColorToBGRA(BackColor));
end;

function TBoard.GetBackgroundCells(X, Y: Integer): TCellBackground;
begin
  Result := fCells[PointToOrdCell(X, Y)];
end;

function TBoard.InBoard(X, Y: Integer): Boolean;
begin
  Result := InRect(X, Y, Width - 1, Height - 1);
end;

function TBoard.InBoard(P: TPoint): Boolean;
begin
  with P do
  begin
    Result := InBoard(X, Y);
  end;
end;

function TBoard.InCells(P: TPoint): Boolean;
begin
  with P do
  begin
    Result := InRect(X, Y, ColCount, RowCount);
  end;
end;

procedure TBoard.InitCellBackground(C: TCellBackground);
begin
end;

procedure TBoard.InvalidateBoard;
begin
  Invalidate;
end;

procedure TBoard.LeaveBoard;
begin
  PreviousCellPosition := Point(-1, -1);
  Hint := '';
end;

procedure TBoard.MouseLeave;
begin
  inherited MouseLeave;
  LeaveBoard;
end;

procedure TBoard.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  PreviousCellPosition := BoardCellPos(X, Y);
end;

function TBoard.OrdCellToPoint(N: Integer): TPoint;
begin
  with Result do
  begin
    X := N mod ColCount;
    Y := N div ColCount;
  end;
end;

procedure TBoard.Paint;
begin
  Frame.Draw(Canvas, ScrolledX, 0);
  inherited Paint;
end;

function TBoard.PointToOrdCell(AX, AY: Integer): Integer;
begin
  Result := AX + AY * ColCount;
end;

procedure TBoard.PreviousCellPositionChanged;
begin
  Application.CancelHint;
  if not InvalidPoint(PreviousCellPosition) then
  begin
    Hint := BoardHint;
    Application.ActivateHint(Mouse.CursorPos);
  end;
end;

procedure TBoard.ResizeArray;
begin
  SetLength(fCells, CellsCount);
end;

function TBoard.ScrolledX: Integer;
begin
  Result := 0;
end;

procedure TBoard.SetBackColor(AValue: TColor);
begin
  if fBackColor <> AValue then
  begin
    fBackColor := AValue;
  end;
end;

procedure TBoard.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  AWidth := Frame.Width;
  AHeight := Frame.Height;
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
end;

procedure TBoard.SetHasBorder(AValue: Boolean);
begin
  if fHasBorder <> AValue then
  begin
    fHasBorder := AValue;
  end;
end;

procedure TBoard.SetPreviousCellPosition(AValue: TPoint);
var
  OldPreviousCellPosition: TPoint;
begin
  OldPreviousCellPosition := PreviousCellPosition;
  if fPreviousCellPosition <> AValue then
  begin
    fPreviousCellPosition := AValue;
    if not InCells(PreviousCellPosition) then
    begin
      fPreviousCellPosition := Point(-1, -1);
    end;
  end;
  if PreviousCellPosition <> OldPreviousCellPosition then
  begin
    PreviousCellPositionChanged;
  end;
end;

procedure TBoard.Timer;
begin
  Inc(fTimerCounter);
  DrawFrame;
  Frame.PutImage(0, 0, FrameAura, dmLinearBlend);
  InvalidateBoard;
end;

{ TBoardLayer }

constructor TBoardLayer.Create(ABoard: TLayedBoard; I: Integer);
begin
  inherited Create;
  fLayedBoard := ABoard;
  fID := I;
end;

procedure TBoardLayer.CreateCells;
var
  I: Integer;
begin
  for I := 0 to High(fBoardCells) do
  begin
    fBoardCells[I] := TBoardCell.Create(LayedBoard);
  end;
end;

destructor TBoardLayer.Destroy;
begin
  SetLength(fBoardCells, 0);
  inherited Destroy;
end;

procedure TBoardLayer.DestroyCells;
var
  I: Integer;
begin
  for I := 0 to High(fBoardCells) do
  begin
    FreeAndNil(fBoardCells[I]);
  end;
end;

procedure TBoardLayer.DrawLayer;
var
  I: Integer;
  CellRect: TRect;
begin
  CellRect := Rect(0, 0, LayedBoard.CellWidth, LayedBoard.CellHeight);
  for I := 0 to High(fBoardCells) do
  begin
    fBoardCells[I].DrawCell(LayedBoard.Frame, LayedBoard.FrameAura, CellRect);
    LayedBoard.DrawAura(I, CellRect);
    CellRect.Offset(LayedBoard.CellWidth, 0);
    if CellRect.Left = LayedBoard.FrameBack.Width then
    begin
      CellRect.Offset(-LayedBoard.FrameBack.Width, LayedBoard.CellHeight);
    end;
  end;
end;

function TBoardLayer.GetBoardCells(X, Y: Integer): TBoardCell;
begin
  Result := fBoardCells[LayedBoard.PointToOrdCell(X, Y)];
end;

procedure TBoardLayer.ResizeArray;
begin
  SetLength(fBoardCells, LayedBoard.CellsCount);
end;

{ TLayedBoard }

procedure TLayedBoard.CreateCells;
var
  I: Integer;
begin
  inherited CreateCells;
  for I := 0 to High(fBoardLayers) do
  begin
    BoardLayers[I].CreateCells;
  end;
end;

procedure TLayedBoard.CreateLayers;
var
  I: Integer;
begin
  SetLength(fBoardLayers, CreateLayersCount);
  for I := 0 to High(fBoardLayers) do
  begin
    fBoardLayers[I] := TBoardLayer.Create(Self, I);
  end;
end;

function TLayedBoard.CreateLayersCount: Integer;
begin
  Result := 1;
end;

destructor TLayedBoard.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(fBoardLayers) do
  begin
    FreeAndNil(fBoardLayers[I]);
  end;
  SetLength(fBoardLayers, 0);
  inherited Destroy;
end;

procedure TLayedBoard.DestroyCells;
var
  I: Integer;
begin
  for I := 0 to High(fBoardLayers) do
  begin
    BoardLayers[I].DestroyCells;
  end;
  inherited DestroyCells;
end;

procedure TLayedBoard.DrawAura(I: Integer; CellRect: TRect);
begin
end;

procedure TLayedBoard.DrawFrame;
var
  I: Integer;
begin
  inherited DrawFrame;
  for I := 0 to High(fBoardLayers) do
  begin
    BoardLayers[I].DrawLayer;
  end;
end;

function TLayedBoard.GetBoardLayers(N: Integer): TBoardLayer;
begin
  Result := fBoardLayers[N];
end;

function TLayedBoard.GetBoardLayersCount: Integer;
begin
  Result := Length(fBoardLayers);
end;

procedure TLayedBoard.ResizeArray;
var
  I: Integer;
begin
  inherited ResizeArray;
  for I := 0 to High(fBoardLayers) do
  begin
    BoardLayers[I].ResizeArray;
  end;
end;

{ TPultBoard }

constructor TPultBoard.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, AColCount, ARowCount);
  fPreviousBoardPosition := Point(-1, -1);
  with FlashLightMaskSimstraBitmap do
  begin
    fFlashLight := TSimstraBitmap.Create(Width, Height);
  end;
end;

function TPultBoard.BoardHint: String;
begin
  if HasCurrentCell and not Environment.GetStateOr(enUseFlashLight) then
  begin
    Result := CurrentCell.CellHintFull;
  end else
  begin
    Result := inherited BoardHint;
  end;
end;

procedure TPultBoard.CreateCells;
var
  I, J: Integer;
  Col, Row: Integer;
begin
  ShowHint := True;
  HasBorder := Pult.GetStateOr(ptShowGrid);
  if not Pult.GetStateOr(ptShowGrid or ptRandomColors) then
  begin
    BackColor := Pult.BasicColor;
  end;
  inherited CreateCells;
  if CellsCount = Pult.Width * Pult.Height then
  begin
    for I := Pred(CellsCount) downto 0 do
    begin
      Col := I mod ColCount;
      Row := I div ColCount;
      if HasPultCell(Col, Row) then
      begin
        with Pult[Col, Row] do
        begin
          for J := Pred(BoardLayersCount) downto 0 do
          begin
            with SubBlockLayerList[J] do
            begin
              BoardLayers[J][Col, Row].SetData(Position, SubBlock, 0);
            end;
          end;
          with SubBlockLayerList[4] do
          begin
            BackgroundCells[Col, Row].SetData(Position, SubBlock, SolidPhase);
          end;
        end;
      end;
    end;
  end;
end;

function TPultBoard.CreateLayersCount: Integer;
begin
  Result := 4;
end;

function TPultBoard.CurrentCell: TPultCell;
begin
  with PreviousCellPosition do
  begin
    Result := Pult[X, Y];
  end;
end;

destructor TPultBoard.Destroy;
begin
  FreeAndNil(fFlashLight);
  inherited Destroy;
end;

procedure TPultBoard.DoEnd;
begin
  if HasScrollBar then
  begin
    ScrollBar.Position := ScrollBar.Max;
  end;
end;

procedure TPultBoard.DoHome;
begin
  if HasScrollBar then
  begin
    ScrollBar.Position := ScrollBar.Min;
  end;
end;

procedure TPultBoard.DoLeft;
begin
  if HasScrollBar then
  begin
    ScrollBar.Position := ScrollBar.Position - 120;
  end;
end;

function TPultBoard.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  if HasScrollBar then
  begin
    ScrollBar.Position := ScrollBar.Position - WheelDelta;
  end;
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
end;

procedure TPultBoard.DoPoint(N: Integer);
begin
  if N < Pult.PultPointList.Count then
  begin
    ScrollBar.Position := Pult.PultPointList[N].CenterX * CellWidth - ((Width - CellWidth - ScrollBar.Max) shr 1);
  end;
end;

procedure TPultBoard.DoRight;
begin
  if HasScrollBar then
  begin
    ScrollBar.Position := ScrollBar.Position + 120;
  end;
end;

procedure TPultBoard.DrawFlashLight;
var
  R: TRect;
  B: TSimstraBitmap;
begin
  B := FlashLightMaskSimstraBitmap;
  R := Bounds(PreviousBoardPosition.X, PreviousBoardPosition.Y, B.Width, B.Height);
  R.Offset(-460 - ScrolledX, -380);
  FlashLight.PutImage(-R.Left, -R.Top, Frame, dmSet);
  Frame.Blend(Environment.Astronomy.PultDarknessBGRAPixel, boHardLight, True);
  if Focused and InBoard(PreviousBoardPosition) then
  begin
    FlashLight.Blend(SpriteConfig.DefinedBGRAPixel(StaticData.DefinedColorWhite, StaticData.DefinedColorSetLamp), boSoftLight, True);
    FlashLight.ApplyMask(B, 65535);
    Frame.PutImage(R.Left, R.Top, FlashLight, dmLinearBlend);
  end;
end;

procedure TPultBoard.DrawFrame;
begin
  inherited DrawFrame;
  MainModel.DrawFrame(Frame, FrameAura);
  if Environment.GetStateOr(enUseFlashLight) then
  begin
    DrawFlashLight;
  end;
end;

procedure TPultBoard.DrawFrameBack;
begin
  inherited DrawFrameBack;
  Pult.DrawBackGround(FrameBack);
end;

procedure TPultBoard.DrawFrameBackground;
begin
  if Pult.GetStateOr(ptRandomColors) and not Pult.GetStateOr(ptShowGrid) then
  begin
    FrameBack.InplaceSpottyBlurred;
  end else
  begin
    inherited DrawFrameBackground;
  end;
end;

class procedure TPultBoard.DrawWatermark(SimstraBitmap: TSimstraBitmap);
const
  TextStepX = 16;
  TextStepY = 10;
var
  X, Y: Integer;
  P: TBGRAPixel;
begin
  P.FromRGB(255, 255, 255, 31);
  Y := (TextStepY shr 1) * CellHeight;
  repeat
    X := (TextStepX shr 1) * CellWidth;
    repeat
      SimstraBitmap.TextOutAngle(X, Y, 300, 'Симстра', P, taCenter);
      Inc(X, TextStepX * CellWidth);
    until X > SimstraBitmap.Width;
    Inc(Y, TextStepY * CellHeight);
  until Y > SimstraBitmap.Height;
  SimstraBitmap.TextOutAngle(CellWidth, CellHeight shl 2, 300, Format('Сборка %s', [Game.ProgramBuild]), P);
end;

class function TPultBoard.ExportPultBank(const S: String): Boolean;
var
  B: TSimstraBitmap;
begin
  Result := True;
  try
    B := TSimstraBitmap.Create(TileList.TilesCountX * CellWidth, TileList.TilesCountY * CellHeight);
    try
      TileList.ExportTiles(B, CellWidth, CellHeight);
      B.SaveToFile(S);
    except
      Result := False;
    end;
  finally
    B.Free;
  end;
end;

class function TPultBoard.FlashLightMaskSimstraBitmap: TSimstraBitmap;
begin
  Result := SpriteConfig.FlashLightMaskSprite;
end;

function TPultBoard.HasCurrentCell: Boolean;
begin
  with PreviousCellPosition do
  begin
    Result := HasPultCell(X, Y);
  end;
end;

function TPultBoard.HasPultCell(X, Y: Integer): Boolean;
begin
  Result := InBoard(X, Y) and Assigned(Pult[X, Y]);
end;

function TPultBoard.HasScrollBar: Boolean;
begin
  Result := Assigned(fScrollBar) and ScrollBar.Enabled;
end;

procedure TPultBoard.InitCellBackground(C: TCellBackground);
begin
  if HasBorder then
  begin
    if Pult.GetStateOr(ptRandomColors) then
    begin
      Pult.Refresh;
    end;
    C.BackColor := Pult.BlurredColor;
  end;
end;

procedure TPultBoard.LeaveBoard;
begin
  inherited LeaveBoard;
  fPreviousBoardPosition := Point(-1, -1);
  MainModel.BannerList.DeSelectItem;
  Pult.ClickUp;
end;

function TPultBoard.MouseDistance(P: TPoint): TPoint;
begin
  Result := P - PreviousBoardPosition;
end;

procedure TPultBoard.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  Pult.PultCellList.DeactivateFinder;
  if not Game.GetStateOr(gaPaused) then
  begin
    case Button of
    mbLeft:
      begin
        if Shift = [ssLeft] then
        begin
          if (not MainModel.BannerList.SelectBanner(X, Y)) and HasCurrentCell then
          begin
            CurrentCell.ClickLeft(TSwitchStates((-ScrolledX + X) mod CellWidth div (CellWidth shr 1)), True);
          end;
        end;
      end;
    mbRight:
      begin
        if Shift = [ssRight] then
        begin
          if MainModel.BannerList.SelectBanner(X, Y) then
          begin
            with MainModel.BannerList do
            begin
              SelectedItem.MoveToBase;
              DeSelectItem;
            end;
          end else
          begin
            if HasCurrentCell then
            begin
              CurrentCell.ClickRight;
            end;
          end;
        end;
      end;
    mbMiddle:
      begin
        if (Shift = [ssMiddle]) and HasCurrentCell then
        begin
          CurrentCell.ClickMiddle;
        end;
      end;
    end;
  end;
end;

procedure TPultBoard.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  with MainModel.BannerList do
  begin
    if HasSelectedItem then
    begin
      SelectedItem.MoveRel(MouseDistance(Point(X, Y)), Frame.Width, Frame.Height);
    end;
  end;
  fPreviousBoardPosition := Point(X, Y);
end;

procedure TPultBoard.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  MainModel.BannerList.DeSelectItem;
  Pult.ClickUp;
end;

function TPultBoard.ParsePultDraft(List: TStrings; B: TSimstraBitmap): Integer;
const
  MinPY: Integer = 74;
  WantedColor: TColor = $010101;
  PultCellDraftArray: array[0 .. 8] of String = (
  '      <PultCell Flags="$0000" X="%d" Y="%d" Section1="">',
  '        <SubBlockLayerList>',
  '          <SubBlockLayer01 ID="0" X="" Y="" SubBlock="" IndicationGroup=""/>',
  '          <SubBlockLayer01 ID="1"/>',
  '          <SubBlockLayer2 ID="2"/>',
  '          <SubBlockLayer3 ID="3"/>',
  '          <SubBlockLayer ID="4" X="0" Y="0" SubBlock="%d" Phase="%d"/>',
  '        </SubBlockLayerList>',
  '      </PultCell>');
var
  BX, BY, PX, PY, X, Y, I: Integer;
  P: TSimstraBitmap;
begin
  List.Add('      <!-- Сгенерировано автоматически -->');
  Result := 0;
  for BY := 0 to Pred(B.Height div CellHeight) do
  begin
    for BX := 0 to Pred(B.Width div CellWidth) do
    begin
      I := 0;
      for Y := 0 to Pred(CellHeight) do
      begin
        for X := 0 to Pred(CellWidth) do
        begin
          if B.GetPixel(BX * CellWidth + X, BY * CellHeight + Y).ToColor = WantedColor then
          begin
            Inc(I);
          end;
        end;
      end;
      if I > 0 then
      begin
        for PY := MinPY to Pred(TileList.TilesCountY) do
        begin
          for PX := 0 to Pred(TileList.TilesCountX) do
          begin
            I := 0;
            P := TileList[PX + PY * TileList.TilesCountX];
            for Y := 0 to Pred(CellHeight) do
            begin
              for X := 0 to Pred(CellWidth) do
              begin
                if (B.GetPixel(BX * CellWidth + X, BY * CellHeight + Y).ToColor = WantedColor) =
                (P.GetPixel(X, Y).ToColor = WantedColor) then
                begin
                  Inc(I);
                end;
              end;
            end;
            if I = CellWidth * CellHeight then
            begin
              for I := 0 to High(PultCellDraftArray) do
              begin
                case I of
                0:
                  begin
                    List.Add(Format(PultCellDraftArray[I], [BX, BY]));
                  end;
                6:
                  begin
                    List.Add(Format(PultCellDraftArray[I], [PY, PX]));
                  end;
                else
                  begin
                    List.Add(PultCellDraftArray[I]);
                  end;
                end;
              end;
              Inc(Result);
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure TPultBoard.PreparePultLamps;
begin
  TileList.PreparePultLamps;
end;

procedure TPultBoard.PreviousCellPositionChanged;
begin
  Screen.Cursor := crDefault;
  inherited PreviousCellPositionChanged;
  Pult.ClickUp;
  if HasCurrentCell and (CurrentCell.Algorithm > 0) then
  begin
    Screen.Cursor := crHandPoint;
  end;
end;

procedure TPultBoard.ResizeForm;
begin
  if ScrollBar.Width < Frame.Width then
  begin
    ScrollBar.SetParams(Pult.ScrollBarPosition, 0, Frame.Width - ScrollBar.Width, 0);
  end else
  begin
    ScrollBar.Enabled := False;
  end;
end;

function TPultBoard.SaveScreenShot(const S: String): Boolean;
var
  B: TSimstraBitmap;
begin
  Pult.CameraOpenALSource.Play;
  Result := True;
  try
    B := TSimstraBitmap.Create(Frame);
    DrawWatermark(B);
    B.SaveToFile(S);
    B.Free;
  except
    Result := False;
  end;
end;

function TPultBoard.ScrolledX: Integer;
begin
  if HasScrollBar then
  begin
    Result := -ScrollBar.Position;
  end else
  begin
    Result := inherited ScrolledX;
  end;
end;

procedure TPultBoard.SetScrollBar(AValue: TScrollBar);
begin
  if fScrollBar <> AValue then
  begin
    fScrollBar := AValue;
  end;
end;

class function TPultBoard.TileList: TSimstraBitmapTileList;
begin
  Result := SpriteConfig.PultBankTileList;
end;

procedure TPultBoard.Timer;
var
  I, X, Y: Integer;
begin
  if Assigned(Game) then
  begin
    if Game.GetStateOr(gaRecreatePultSprites) then
    begin
      PreparePultLamps;
      Game.ClearState(gaRecreatePultSprites)
    end;
    Game.Run;
    for Y := Pred(RowCount) downto 0 do
    begin
      for X := Pred(ColCount) downto 0 do
      begin
        if HasPultCell(X, Y) then
        begin
          for I := Pred(BoardLayersCount) downto 0 do
          begin
            with Pult[X, Y].SubBlockLayerList[I] do
            begin
              BoardLayers[I][X, Y].SetPhaseAndAura(SolidPhase, AuraPhase);
            end;
          end;
        end;
      end;
    end;
    inherited Timer;
    SoundProvider.SetListenerAngle(ViewingAngle);
  end;
end;

function TPultBoard.ViewingAngle: Double;
begin
  Result := 0;
  if HasScrollBar then
  begin
    Result := Pult.AngleToPultCell(Round(((ScrollBar.Width shr 1) + ScrollBar.Position) / CellWidth));
  end;
end;

{ TTextBoard }

function TTextBoard.CharID(N: Integer): Integer; // Аргумент и результат с нуля!
begin
  Result := UTF8PosInLetters(BoardString, N + 1, LegalCharacters) - 1;
end;

procedure TTextBoard.ClearBoard;
begin
  fBoardString := UTF8StringOfChar(SpaceChar, CellsCount);
end;

procedure TTextBoard.ClearLine(N: Integer);
begin
  WriteLine(N, UTF8StringOfChar(SpaceChar, ColCount));
end;

procedure TTextBoard.CreateCells;
begin
  inherited CreateCells;
  ClearBoard;
end;

class function TTextBoard.CyrillizeString(const S: String): String;
const
  CyrillicCharacters: String = 'АВСЕНКМОРТХасеорху';
  LatinCharacters: String = 'ABCEHKMOPTXaceopxy';
var
  I, N: Integer;
begin
  Result := UpperCaseString(S);
  for I := 1 to UTF8Length(LatinCharacters) do
  begin
    N := UTF8PosInLetters(LatinCharacters, I, Result);
    if N > 0 then
    begin
      Result := UTF8StringReplace(Result, UTF8Copy(LatinCharacters, I, 1), UTF8Copy(CyrillicCharacters, I, 1), [rfReplaceAll]);
    end;
  end;
  for I := 1 to UTF8Length(Result) do
  begin
    N := UTF8PosInLetters(Result, I, LegalCharacters);
    if N = 0 then
    begin
      Result := UTF8StringReplace(Result, UTF8Copy(Result, I, 1), SpaceChar, [rfReplaceAll]);
    end;
  end;
end;

procedure TTextBoard.DeleteLine(N: Integer);
begin
  DeleteText(N * ColCount, ColCount);
end;

procedure TTextBoard.DeleteText(N, C: Integer); // N с нуля!
begin
  UTF8Delete(fBoardString, 1 + N, C);
  fBoardString := UTF8AddCharR(SpaceChar, BoardString, CellsCount);
end;

procedure TTextBoard.DoDelete(N: Integer); // N с нуля!
begin
  with OrdCellToPoint(N) do
  begin
    if IsSpaces(N, ColCount - X) then
    begin
      if X = 0 then
      begin
        DeleteLine(Y);
      end else
      begin
        if 1 + Y < RowCount then
        begin
          if IsSpaces((1 + Y) * ColCount, ColCount) then
          begin
            DeleteLine(1 + Y);
          end else
          begin
            DeleteText(N, SpacesToDelete(N));
          end;
        end;
      end;
    end else
    begin
      InsDel(SpaceChar, PointToOrdCell(ColCount, Y), N);
    end;
  end;
end;

procedure TTextBoard.DoReturn(N: Integer);
begin
  InsertSpaces(N, ColCount - OrdCellToPoint(N).X);
end;

procedure TTextBoard.FromNumber(N: Int64);
begin
  fBoardString := Format(Format('%%.%dd', [ColCount]), [N]);
end;

procedure TTextBoard.FromTime(T: TDateTime);
begin
  DateTimeToString(fBoardString, 'hhmm', T);
end;

procedure TTextBoard.InsDel(InsChar: String; InsPos, DelPos: Integer);
begin
  UTF8Insert(InsChar, fBoardString, 1 + InsPos);
  UTF8Delete(fBoardString, 1 + DelPos, 1);
end;

procedure TTextBoard.InsertSpaces(N, C: Integer);
begin
  UTF8Insert(UTF8StringOfChar(SpaceChar, C), fBoardString, 1 + N);
  UTF8Delete(fBoardString, 1 + CellsCount, C);
end;

function TTextBoard.IsEmptyText: Boolean;
begin
  Result := (BoardString = UTF8StringOfChar(#32, CellsCount));
end;

function TTextBoard.IsEndSpace(N: Integer): Boolean;
begin
  Result := IsSpaces(LineEndPos(N), 1);
end;

function TTextBoard.IsSpaces(N, C: Integer): Boolean;
begin
  Result := (UTF8Copy(BoardString, 1 + N, C) = UTF8StringOfChar(#32, C));
end;

class function TTextBoard.LegalCharacters: String;
begin
  Result := ' 0123456789АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯDFGIJLNQRSUVWYZ!''№:%;()*+,-./?<>=«»@';
end;

function TTextBoard.LineEndPos(N: Integer): Integer;
begin
  Result := -1 + ColCount * ((N div ColCount) + 1);
end;

function TTextBoard.LineStartPos(N: Integer): Integer;
begin
  Result := ColCount * (N div ColCount);
end;

class function TTextBoard.SpaceChar: String;
begin
  Result := #32;
end;

function TTextBoard.SpacesToDelete(N: Integer; DoForward: Boolean): Integer;
begin
  Result := 1 + N;
  while UTF8Copy(BoardString, Result, 1) = #32 do
  begin
    if DoForward then
    begin
      Inc(Result);
    end else
    begin
      Dec(Result);
    end;
  end;
  Dec(Result, 1 + N);
end;

class function TTextBoard.UpperCaseString(const S: String): String;
begin
  Result := S;
end;

procedure TTextBoard.WriteLine(N: Integer; const S: String);
begin
  WriteText(0, N, UTF8AddCharR(SpaceChar, S, ColCount));
end;

function TTextBoard.WriteText(X, Y: Integer; const S: String): Integer;
begin
  Result := Succ(PointToOrdCell(X, Y));
  UTF8Delete(fBoardString, Result, UTF8Length(S));
  UTF8Insert(CyrillizeString(S), fBoardString, Result);
  Dec(Result);
end;

{ TPragotronBoard }

procedure TPragotronBoard.CreateCells;
var
  I: Integer;
begin
  inherited CreateCells;
  for I := Pred(CellsCount) downto 0 do
  begin
    BoardLayers[0].BoardCells[I mod ColCount, I div ColCount].SetData0;
  end;
end;

function TPragotronBoard.IsCellCorrect(N: Integer): Boolean;
begin
  with BoardLayers[0].BoardCells[N mod ColCount, N div ColCount] do
  begin
    Result := (Phase = 0) and (State = CharID(N));
  end;
end;

class function TPragotronBoard.TileList: TSimstraBitmapTileList;
begin
  Result := SpriteConfig.PragotronBankTileList;
end;

procedure TPragotronBoard.Timer;
var
  I: Integer;
begin
  for I := Pred(CellsCount) downto 0 do
  begin
    if not IsCellCorrect(I) and not Chance(FlipChance) then
    begin
      BoardLayers[0].BoardCells[I mod ColCount, I div ColCount].Flip;
    end;
  end;
  inherited Timer;
end;

class function TPragotronBoard.UpperCaseString(const S: String): String;
begin
  Result := UTF8UpperCase(S);
end;

{ TVisInformBoard }

function TVisInformBoard.CharColor(N: Integer): TColor;
begin
  Result := clDefault;
end;

procedure TVisInformBoard.CreateCells;
var
  I: Integer;
begin
  inherited CreateCells;
  for I := Pred(CellsCount) downto 0 do
  begin
    BackgroundCells[I mod ColCount, I div ColCount].SetData0;
  end;
end;

procedure TVisInformBoard.DrawAura(I: Integer; CellRect: TRect);
var
  N, X, Y: Integer;
  C: TColor;
begin
  N := CharID(I);
  C := CharColor(I);
  CellRect.Offset(2, 3);
  for X := 0 to 6 do
  begin
    for Y := 0 to 4 do
    begin
      if (VisInformDotCharset[N, X] and (1 shl Y)) > 0 then
      begin
        FrameAura.DrawPixelDot(CellRect.Left, CellRect.Top, C);
      end;
      CellRect.Offset(3, 0);
    end;
    CellRect.Offset(-15, 3);
  end;
end;

class function TVisInformBoard.LegalCharacters: String;
begin
  Result := inherited LegalCharacters + 'абвгдеёжзийклмнопрстуфхцчшщъыьэюяbdfghijklmnqrstuvwz';
end;

class function TVisInformBoard.TileList: TSimstraBitmapTileList;
begin
  Result := SpriteConfig.DotMatrixTileList;
end;

{ TColoredVisInformBoard }

constructor TColoredVisInformBoard.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, AColCount, ARowCount);
  FontColor := clDefault;
  CursorColor := clDefault;
end;

function TColoredVisInformBoard.CharColor(N: Integer): TColor;
begin
  Result := FontColor;
  if Result = clDefault then
  begin
    Result := CellColors[N];
  end;
end;

procedure TColoredVisInformBoard.ClearBoard;
begin
  inherited ClearBoard;
  RecolorArray(fCellColors, clDefault);
end;

procedure TColoredVisInformBoard.ClearLine(N: Integer);
begin
  CursorColor := clDefault;
  inherited ClearLine(N);
end;

procedure TColoredVisInformBoard.DeleteText(N, C: Integer);
begin
  inherited DeleteText(N, C);
  Delete(fCellColors, N, C);
  InsertColors(CellsCount - C, C);
end;

destructor TColoredVisInformBoard.Destroy;
begin
  SetLength(fCellColors, 0);
  inherited Destroy;
end;

procedure TColoredVisInformBoard.FromObject(N: TColoredNoteBook);
begin
  N.ColorList.ToExternal(fCellColors);
end;

function TColoredVisInformBoard.GetCellColors(N: Integer): TColor;
begin
  Result := fCellColors[N];
  if Result = clDefault then
  begin
    Result := clVisInformGreen;
  end;
end;

procedure TColoredVisInformBoard.InsDel(InsChar: String; InsPos, DelPos: Integer);
begin
  inherited InsDel(InsChar, InsPos, DelPos);
  Insert(CursorColor, fCellColors, InsPos);
  Delete(fCellColors, DelPos, 1);
end;

procedure TColoredVisInformBoard.InsertColors(N, C: Integer);
var
  A: TColorDynArray;
begin
  A := nil;
  SetLength(A, C);
  RecolorArray(A, CursorColor);
  Insert(A, fCellColors, N);
  SetLength(A, 0);
end;

procedure TColoredVisInformBoard.InsertSpaces(N, C: Integer);
begin
  inherited InsertSpaces(N, C);
  InsertColors(N, C);
  Delete(fCellColors, CellsCount, C);
end;

procedure TColoredVisInformBoard.Recolor(N1, N2: Integer);
var
  I: Integer;
begin
  for I := Max(0, N1) to Min(High(fCellColors), N2) do
  begin
    fCellColors[I] := CursorColor;
  end;
end;

procedure TColoredVisInformBoard.Recolor(P: TPoint; N: Integer);
begin
  if N > 0 then
  begin
    Recolor(P.X + P.Y * ColCount, -1 + N + P.X + P.Y * ColCount);
  end;
end;

class procedure TColoredVisInformBoard.RecolorArray(A: TColorDynArray; C: TColor);
var
  I: Integer;
begin
  for I := 0 to High(A) do
  begin
    A[I] := C;
  end;
end;

procedure TColoredVisInformBoard.ResizeArray;
begin
  inherited ResizeArray;
  SetLength(fCellColors, CellsCount);
end;

procedure TColoredVisInformBoard.SetFontColor(AValue: TColor);
begin
  if fFontColor <> AValue then
  begin
    fFontColor := AValue;
  end;
end;

procedure TColoredVisInformBoard.ToObject(N: TColoredNoteBook);
begin
  N.ColorList.FronExternal(fCellColors);
end;

function TColoredVisInformBoard.WriteText(X, Y: Integer; const S: String): Integer;
begin
  Result := inherited WriteText(X, Y, S);
  Delete(fCellColors, Result, UTF8Length(S));
  InsertColors(Result, UTF8Length(S));
end;

{ TPultDateTimeVisInformBoard }

procedure TPultDateTimeVisInformBoard.Timer;
begin
  FontColor := Game.TimerColor;
  WriteText(0, 0, Environment.DateTimeStringLong);
  inherited Timer;
end;

{ TVisInformBoardText }

constructor TVisInformBoardText.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, AColCount, ARowCount);
  fCursorPos := 0;
  TabStop := True;
end;

procedure TVisInformBoardText.ClearBoard;
begin
  inherited ClearBoard;
  fCursorPos := 0;
end;

procedure TVisInformBoardText.DataChanged;
begin
  if Assigned(fOnDataChanged) then
  begin
    fOnDataChanged(Self);
  end;
end;

procedure TVisInformBoardText.DoDelete(N: Integer);
var
  OldBoardString: String;
begin
  OldBoardString := BoardString;
  inherited DoDelete(N);
  if OldBoardString <> BoardString then
  begin
    DataChanged;
  end;
end;

procedure TVisInformBoardText.DoDown;
begin
  AddInRange(fCursorPos, ColCount, Pred(CellsCount));
end;

procedure TVisInformBoardText.DoEnd;
begin
  fCursorPos := LineEndPos(CursorPos);
  if not IsSpaces(1 + CursorPos - ColCount, ColCount) then
  begin
    Inc(fCursorPos, 1 + SpacesToDelete(CursorPos, False));
    if OrdCellToPoint(CursorPos).X = 0 then
    begin
      Dec(fCursorPos);
    end;
  end;
end;

procedure TVisInformBoardText.DoHome;
begin
  fCursorPos := LineStartPos(CursorPos);
  if not IsSpaces(CursorPos, ColCount) then
  begin
    Inc(fCursorPos, SpacesToDelete(CursorPos));
    if OrdCellToPoint(CursorPos).X = -1 + ColCount then
    begin
      Inc(fCursorPos);
    end;
  end;
end;

procedure TVisInformBoardText.DoLeft;
begin
  RotateDec(fCursorPos, 0, Pred(CellsCount));
end;

procedure TVisInformBoardText.DoRight;
begin
  RotateInc(fCursorPos, 0, Pred(CellsCount));
end;

procedure TVisInformBoardText.DoUp;
begin
  SubInRange(fCursorPos, ColCount, 0);
end;

procedure TVisInformBoardText.DrawAura(I: Integer; CellRect: TRect);
var
  C: TColor;
begin
  inherited DrawAura(I, CellRect);
  C := CursorColor;
  if CursorColor = clDefault then
  begin
    C := clVisInformGreen;
  end;
  if Focused and TabStop and (I = CursorPos) and Odd(FrameCounter shr 1) then
  begin
    with CellRect do
    begin
      FrameAura.FillRect(Succ(Left), Bottom - IfThen(InsertMode, CellHeight shr 1, 2), Pred(Right), Pred(Bottom), C);
    end;
  end;
end;

procedure TVisInformBoardText.FromObject(N: TColoredNoteBook);
begin
  with N do
  begin
    WriteText(0, 0, Caption);
    fCursorPos := CursorPosition;
  end;
  inherited FromObject(N);
end;

procedure TVisInformBoardText.KeyDown(var Key: Word; Shift: TShiftState);
var
  OldKey: Word;
begin
  OldKey := Key;
  Key := VK_UNKNOWN;
  if TabStop then
  begin
    case OldKey of
    VK_BACK:
      begin
        if CursorPos > 0 then
        begin
          DoLeft;
          DoDelete(CursorPos);
        end;
      end;
    VK_RETURN:
      begin
        if not InsertMode then
        begin
          DoReturn(CursorPos);
        end;
        DoDown;
        DoHome;
      end;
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
    VK_UP:
      begin
        DoUp;
      end;
    VK_RIGHT:
      begin
        DoRight;
      end;
    VK_DOWN:
      begin
        DoDown;
      end;
    VK_INSERT:
      begin
        InsertMode := not InsertMode;
      end;
    VK_DELETE:
      begin
        DoDelete(CursorPos);
      end;
    else
      begin
        Key := OldKey;
      end;
    end;
  end;
  inherited KeyDown(Key, Shift);
end;

procedure TVisInformBoardText.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if not InvalidPoint(PreviousCellPosition) then
  begin
    fCursorPos := PointToOrdCell(PreviousCellPosition.X, PreviousCellPosition.Y);
  end;
end;

procedure TVisInformBoardText.ResizeArray;
begin
  inherited ResizeArray;
  fCursorPos := 0;
end;

procedure TVisInformBoardText.ToObject(N: TColoredNoteBook);
begin
  inherited ToObject(N);
  N.Caption := BoardString;
  N.CursorPosition := CursorPos;
end;

procedure TVisInformBoardText.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  OldBoardString: String;
begin
  if TabStop and (UTF8Key <> '') then
  begin
    OldBoardString := BoardString;
    InsDel(CyrillizeString(UTF8Key), CursorPos, IfThen(InsertMode, 1 + CursorPos,
    IfThen(IsEndSpace(CursorPos), 1 + LineEndPos(CursorPos), CellsCount)));
    DoRight;
    UTF8Key := '';
    if OldBoardString <> BoardString then
    begin
      DataChanged;
    end;
  end;
  inherited UTF8KeyPress(UTF8Key);
end;

{ TVisInformBoardDigital }

constructor TVisInformBoardDigital.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, EnsureRange(AColCount, 2, 12), EnsureRange(ARowCount, 1, 1));
  InsertMode := True;
  InvalisNumberColor := clVisInformOrange;
end;

procedure TVisInformBoardDigital.ClearLine(N: Integer);
begin
  ClearBoard;
end;

procedure TVisInformBoardDigital.ClickDigit(B: Boolean);
var
  N: Integer;
begin
  if Focused and TabStop then
  begin
    repeat
      N := UTF8PosInLetters(BoardString, 1 + CursorPos, LegalCharacters);
      if B then
      begin
        case N of
        2 .. 10:
          begin
            InsDel(UTF8Copy(LegalCharacters, 1 + N, 1), CursorPos, 1 + CursorPos);
          end;
        11:
          begin
            InsDel(UTF8Copy(LegalCharacters, 2, 1), CursorPos, 1 + CursorPos);
          end;
        end;
      end else
      begin
        case N of
        2:
          begin
            InsDel(UTF8Copy(LegalCharacters, 11, 1), CursorPos, 1 + CursorPos);
          end;
        3 .. 11:
          begin
            InsDel(UTF8Copy(LegalCharacters, -1 + N, 1), CursorPos, 1 + CursorPos);
          end;
        end;
      end;
    until IsClickStopped;
    DataChanged;
  end;
end;

procedure TVisInformBoardDigital.DeleteLine(N: Integer);
begin
  ClearBoard;
end;

function TVisInformBoardDigital.DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean;
begin
  if InBoard(MousePos) then
  begin
    ClickDigit(False);
  end;
  Result:=inherited DoMouseWheelDown(Shift, MousePos);
end;

function TVisInformBoardDigital.DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean;
begin
  if InBoard(MousePos) then
  begin
    ClickDigit(True);
  end;
  Result:=inherited DoMouseWheelUp(Shift, MousePos);
end;

procedure TVisInformBoardDigital.DrawFrame;
begin
  FontColor := IfThen(IsDigitalValid, clDefault, clVisInformRed);
  CursorColor := FontColor;
  inherited DrawFrame;
  CursorColor := clDefault;
end;

function TVisInformBoardDigital.IsClickStopped: Boolean;
begin
  Result := True;
end;

function TVisInformBoardDigital.IsDigitalValid: Boolean;
begin
  Result := True;
end;

procedure TVisInformBoardDigital.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if InBoard(X, Y) then
  begin
    ClickDigit(True);
  end;
end;

class function TVisInformBoardDigital.SpaceChar: String;
begin
  Result := #48;
end;

procedure TVisInformBoardDigital.UTF8KeyPress(var UTF8Key: TUTF8Char);
begin
  if not (Byte(UTF8Pos(UTF8Key, LegalCharacters)) in [2 .. 11]) then
  begin
    UTF8Key := '';
  end;
  inherited UTF8KeyPress(UTF8Key);
end;

procedure TVisInformBoardDigital.WriteLine(N: Integer; const S: String);
begin
  ClearBoard;
end;

function TVisInformBoardDigital.WriteText(X, Y: Integer; const S: String): Integer;
begin
  ClearBoard;
  Result := 0;
end;

{ TVisInformBoardNumber }

function TVisInformBoardNumber.DefaultMaxValue: Int64;
begin
  Result := -1 + 10 ** ColCount;
end;

function TVisInformBoardNumber.GetNumber: Int64;
begin
  Result := StrToInt64(BoardString);
end;

procedure TVisInformBoardNumber.SetNumber(AValue: Int64);
begin
  if InRange(AValue, 0, DefaultMaxValue) then
  begin
    FromNumber(AValue);
  end else
  begin
    ClearBoard;
  end;
end;

{ TVisInformBoardRangedNumber }

constructor TVisInformBoardRangedNumber.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, AColCount, ARowCount);
  SetMinMax;
end;

procedure TVisInformBoardRangedNumber.SetMinMax;
begin
  fMinValue := 0;
  fMaxValue := DefaultMaxValue;
end;

{ TVisInformBoardVNumberWithCheckDigit }

constructor TVisInformBoardVNumberWithCheckDigit.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, AColCount, ARowCount);
  AutoCorrect := True;
end;

procedure TVisInformBoardVNumberWithCheckDigit.SetAutoCorrect(AValue: Boolean);
begin
  if fAutoCorrect <> AValue then
  begin
    fAutoCorrect := AValue;
    if not IsDigitalValid then
    begin
      DataChanged;
    end;
  end;
end;

{ TVisInformBoardCargoCode }

constructor TVisInformBoardCargoCode.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, EnsureRange(AColCount, 6, 6), ARowCount);
end;

procedure TVisInformBoardCargoCode.DataChanged;
begin
  if AutoCorrect then
  begin
    Number := CalculateCargoCode(Number);
  end;
  inherited DataChanged;
end;

function TVisInformBoardCargoCode.IsDigitalValid: Boolean;
begin
  Result := IsCargoCodeValid(Number);
end;

{ TVisInformBoardVehicleNumber }

procedure TVisInformBoardVehicleNumber.DataChanged;
begin
  if AutoCorrect then
  begin
    Number := CalculateVehicleNumberCheckDigit(Number, ColCount);
  end;
  inherited DataChanged;
end;

function TVisInformBoardVehicleNumber.IsDigitalValid: Boolean;
begin
  Result := IsVehicleNumberValid(Number, ColCount);
end;

{ TVisInformBoardVehicleNumber8 }

constructor TVisInformBoardVehicleNumber8.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, EnsureRange(AColCount, 8, 8), ARowCount);
end;

{ TVisInformBoardVehicleNumber12 }

constructor TVisInformBoardVehicleNumber12.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, EnsureRange(AColCount, 12, 12), ARowCount);
end;

{ TVisInformBoardTime }

constructor TVisInformBoardTime.Create(TheOwner: TComponent; AColCount, ARowCount: Integer);
begin
  inherited Create(TheOwner, EnsureRange(AColCount, 4, 4), ARowCount);
end;

procedure TVisInformBoardTime.DataChanged;
begin
  if IsDigitalValid then
  begin
    inherited DataChanged;
  end;
end;

procedure TVisInformBoardTime.DoDelete(N: Integer);
begin
  Time := 0;
end;

function TVisInformBoardTime.GetTime: TDateTime;
begin
  Result := EncodeTime(Hour, Minute, 0, 0);
end;

function TVisInformBoardTime.Hour: Integer;
begin
  Result := StrToInt(UTF8Copy(BoardString, 1, 2));
end;

function TVisInformBoardTime.IsClickStopped: Boolean;
begin
  Result := IsDigitalValid;
end;

function TVisInformBoardTime.IsDigitalValid: Boolean;
begin
  Result := (Hour < HoursPerDay) and (Minute < MinsPerHour);
end;

function TVisInformBoardTime.Minute: Integer;
begin
  Result := StrToInt(UTF8Copy(BoardString, 3, 2));
end;

procedure TVisInformBoardTime.SetTime(AValue: TDateTime);
var
  Old: String;
begin
  Old := BoardString;
  FromTime(AValue);
  if BoardString <> Old then
  begin
    DataChanged;
  end;
end;

procedure TVisInformBoardTime.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  OldTime: TDateTime;
begin
  OldTime := Time;
  inherited UTF8KeyPress(UTF8Key);
  if not IsDigitalValid then
  begin
    Time := OldTime;
  end;
end;

{ TCellBoardCommonTimer }

constructor TCellBoardCommonTimer.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  Interval := 50;
  OnTimer := @CommonTimer;
  Enabled := True;
  fObjectList := TObjectList.Create(False);
end;

procedure TCellBoardCommonTimer.CommonTimer(Sender: TObject);
var
  I: Integer;
begin
  for I := Pred(ObjectList.Count) downto 0 do
  begin
    (ObjectList[I] as TBoard).Timer;
  end;
  Application.ProcessMessages;
end;

destructor TCellBoardCommonTimer.Destroy;
begin
  Enabled := False;
  FreeAndNil(fObjectList);
  inherited Destroy;
end;

initialization

begin
  CellBoardCommonTimer := TCellBoardCommonTimer.Create(nil);
end;

finalization

begin
  CellBoardCommonTimer.Free;
end;

end.
