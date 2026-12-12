////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль базовых объектов.                                                  //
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

unit BasicObjectsUnit;

interface

uses
  Types, Classes, Forms, StdCtrls, Contnrs, SysUtils, Graphics, laz2_DOM, Logic, BGRABitmap, BGRABitmapTypes, BGRAFilterType,
  ConstantsUnit;

type
  TFlaggedObject = class;
  TFlaggedObjectList = class;
  TSimstraBitmap = class;

  TFlaggedObjectClass = class of TFlaggedObject;
  TFlaggedObjectArray = array of TFlaggedObject;

  { TPreloadedID }

  TPreloadedID = class(TObject)
  strict private
    fFlaggedObjectList: TFlaggedObjectList;
    fStringID: Integer;
    fOwnerFlaggedObjectList: TFlaggedObjectList;
  private
    procedure Calculate;
    procedure FillData(S: TFlaggedObjectList; N: Integer; F: TFlaggedObjectList);
  strict protected
    property FlaggedObjectList: TFlaggedObjectList read fFlaggedObjectList;
    property StringID: Integer read fStringID;
    property OwnerFlaggedObjectList: TFlaggedObjectList read fOwnerFlaggedObjectList;
  end;

  { TPreloadedIDList }

  TPreloadedIDList = class(TObjectList)
  private
    procedure CalculatePreloadedIDs;
  protected
    function GetItem(Index: Integer): TPreloadedID;
  public
    function First: TPreloadedID;
    function Last: TPreloadedID;
    property Items[Index: Integer]: TPreloadedID read GetItem; default;
  end;

  { TClassRegister }

  TClassRegister = class(TClassList)
  strict private
    fPreloadedIDList: TPreloadedIDList;
    procedure AddClasses;
    function GetItems(Index: Integer): TFlaggedObjectClass;
  private
    procedure AddPreloadedID(S: TFlaggedObjectList; N: Integer; F: TFlaggedObjectList);
    function ClassByObjectCaption(const S: String): TFlaggedObjectClass;
    procedure LoadObject(F: TFlaggedObject; Node: TDOMNode);
  public
    constructor Create;
    destructor Destroy; override;
    procedure CalculatePreloadedIDs;
    procedure CheckAndLoadObject(F: TFlaggedObject; Node: TDOMNode);
    function CreateObject(Node: TDOMNode; AOwner: TFlaggedObject): TFlaggedObject;
    property Items[Index: Integer]: TFlaggedObjectClass read GetItems; default;
    property PreloadedIDList: TPreloadedIDList read fPreloadedIDList;
  end;

  { TFlaggedObject }

  TFlaggedObject = class(TObject)
  strict private
    fID: Integer;
    fFlags: Int64;
    fOwner: TFlaggedObject;
  private
    class function ClassCaptionForXML: String;
  strict protected
    procedure AfterGameLoading; virtual;
    procedure AfterListLoading; virtual;
    procedure CheckIt(var S: String); virtual;
    function ColorForList(const {%H-}V: Integer): TColor; virtual;
    procedure DeSelect; virtual;
    procedure Select; virtual;
    function SpriteForList(const {%H-}V: Integer): TSimstraBitmap; virtual;
    function SpriteOffsetForList(const {%H-}V: Integer): TPoint; virtual;
    function StringForList(const {%H-}V: Integer; {%H-}O: TFlaggedObject): String; virtual;
  protected
    function AddPosition(const S: String): String; virtual;
    procedure AddToList(List: TStrings; const V: Integer; O: TFlaggedObject); virtual;
    procedure AfterLoading; virtual;
    class function CombineGYLamps(BGreen, BYellow: Boolean): SmallInt;
    class function CombineRWLamps(BRed, BWhite: Boolean): SmallInt;
    procedure DrawSelf({%H-}Canvas: TCanvas); virtual; overload;
    procedure DrawSelf({%H-}SimstraBitmap, {%H-}AuraBitmap: TSimstraBitmap); virtual; overload;
    procedure DrawSelf({%H-}SimstraBitmap: TSimstraBitmap); virtual; overload;
    class procedure DrawTextOnCanvas(const S: String; Canvas: TCanvas; C: TColor; P: TPoint);
    procedure FlagsROR(B: Boolean);
    function HasOwner: Boolean;
    function IsFirst: Boolean;
    procedure LoadFromXML(Node: TDOMNode); virtual;
    class function NotCrossoverLink(const S: String): String;
    class function PaddedString(const S: String; PadsCount: Integer): String;
    class function ReadAttributeDoublePoint(Node: TDOMNode; const AttributeName: String): TDoublePoint;
    class function ReadAttributeDoublePoint3d(Node: TDOMNode; const AttributeName: String): TDoublePoint3d;
    class function ReadAttributeFloat(Node: TDOMNode; const AttributeName: String; ADefault: Double = 0): Double;
    class function ReadAttributeInt64(Node: TDOMNode; const AttributeName: String; ADefault: Int64 = 0): Int64;
    class function ReadAttributeInteger(Node: TDOMNode; const AttributeName: String; ADefault: Integer = 0): Integer;
    class function ReadAttributePoint(Node: TDOMNode; const AttributeName: String): TPoint;
    class function ReadAttributeString(Node: TDOMNode; const AttributeName: String): String;
    procedure Run; virtual;
    class function NoYes(B: Boolean; PadsCount: Integer): String; overload;
    function NoYes(F: Int64; PadsCount: Integer): String; overload;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; virtual;
    function Selected: Boolean; virtual;
    procedure StartGame; virtual;
    function SwapPrivate(N: SmallInt): SmallInt; virtual;
    function VisibleOnCanvas: Boolean; virtual;
    class procedure WriteAttributeColor(Node: TDOMElement; const AttributeName: string; AttributeValue: TColor);
    class procedure WriteAttributeDoublePoint(Node: TDOMElement; const AttributeName: string; AttributeValue: TDoublePoint);
    class procedure WriteAttributeDoublePoint3d(Node: TDOMElement; const AttributeName: string; AttributeValue: TDoublePoint3d);
    class procedure WriteAttributeFloat(Node: TDOMElement; const AttributeName: string; AttributeValue: Double);
    class procedure WriteAttributeHex(Node: TDOMElement; const AttributeName: string; AttributeValue: Int64);
    class procedure WriteAttributeInt64(Node: TDOMElement; const AttributeName: string; AttributeValue: Int64);
    class procedure WriteAttributeInteger(Node: TDOMElement; const AttributeName: string; AttributeValue: Integer);
    class procedure WriteAttributePoint(Node: TDOMElement; const AttributeName: string; AttributeValue: TPoint);
    class procedure WriteAttributeString(Node: TDOMElement; const AttributeName, AttributeValue: String);
    class function YesNo(B: Boolean; PadsCount: Integer): String; overload;
    function YesNo(F: Int64; PadsCount: Integer): String; overload;
    property Owner: TFlaggedObject read fOwner;
  public
    constructor Create(O: TFlaggedObject); virtual;
    procedure AddInfoString(List: TStrings; F: Int64; const Text: String);
    procedure ChangeState(B: Boolean; FState, FChanged: Int64);
    procedure ClearState(F: Int64);
    class procedure DrawListBoxItem(ListBox: TListBox; Rect: TRect; Index, V: Integer);
    procedure DrawToCanvas(Canvas: TCanvas);
    procedure DrawToSimstraBitmap(SimstraBitmap, AuraBitmap: TSimstraBitmap); overload;
    procedure DrawToSimstraBitmap(SimstraBitmap: TSimstraBitmap); overload;
    procedure ExchangeStates(F1, F2: Int64);
    procedure FillInfo(List: TStrings); virtual;
    function GetStateAnd(F: Int64): Boolean;
    function GetStateOr(F: Int64): Boolean;
    function HexFlags: String;
    procedure IfState(var R: Integer; F: Int64; V: Integer);
    function IfStateOr(F: Int64; const V1, V2: Double): Double; overload;
    function IfStateOr(F: Int64; const V1, V2: Integer): Integer; overload;
    function IfStateOr(F: Int64; const V1, V2: String): String; overload;
    function IfStateText(F: Int64; const S: String): String;
    procedure IfThenState(B: Boolean; F: Int64);
    function InverseState(F: Int64): Boolean;
    function OddOrEven: String;
    procedure SetState(F: Int64);
    function UpdateState(FClear, FSet: Int64): Boolean;
    property ID: Integer read fID write fID;
    property Flags: Int64 read fFlags;
  end;

  { TFlaggedObjectList }

  TFlaggedObjectList = class(TFlaggedObject)
  strict private
    fObjectList: TStringList;
    fItemsFlaggedObjectList: TFlaggedObjectList;
    fSelectedItem: Integer;
    procedure AddID(const S: String);
    procedure Enumerate;
    function GetCount: Integer;
    function GetFirst: TFlaggedObject;
    function GetItems(N: Integer): TFlaggedObject;
    function GetLast: TFlaggedObject;
    function GetOwnsObjects: Boolean;
    function GetPreLast: TFlaggedObject;
    function GetRandomItem: TFlaggedObject;
    function GetSelectedItem: TFlaggedObject;
    function RandomItemID: Integer;
  strict protected
    procedure AfterListLoading; override;
    class function NeededItemsCount: Integer; virtual;
    function OwnerForItems: TFlaggedObject; virtual; // Owner на уровень выше списка
    class function RandomIDPermitted: Boolean; virtual;
    procedure SortList(List: TStringList; const {%H-}V: Integer; {%H-}O: TFlaggedObject); virtual;
    property ItemsFlaggedObjectList: TFlaggedObjectList read fItemsFlaggedObjectList;
  protected
    function AddFlaggedObject(AObject: TFlaggedObject; IDNeeded: Boolean): Integer; virtual;
    procedure AfterGameLoading; override;
    procedure AllIfThenState(B: Boolean; F: Int64);
    procedure CheckIt(var S: String); override;
    procedure Clear; virtual;
    class function ListLimit: Integer; virtual;
    procedure ReverseList; virtual;
    property ObjectList: TStringList read fObjectList;
    property OwnsObjects: Boolean read GetOwnsObjects;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    function AllInState(F: Int64): Boolean;
    function AllNotInState(F: Int64): Boolean;
    procedure AssignItemsFlaggedObjectList(List: TFlaggedObjectList);
    function CheckAll(List: TStrings; const S2: String): Integer;
    function CheckRange(N: SmallInt; CheckMinusOne: Boolean; const ParameterName: String; var S: String): Boolean;
    procedure DeleteFlaggedObject(AObject: TFlaggedObject);
    procedure DeselectItem;
    procedure DrawAll(SimstraBitmap, AuraBitmap: TSimstraBitmap); overload;
    procedure DrawAll(SimstraBitmap: TSimstraBitmap); overload;
    procedure DrawAll(C: TCanvas); overload;
    procedure FillObjectsList(List: TStrings; V: Integer; O: TFlaggedObject);
    function HasSelectedItem: Boolean;
    function IsEmpty: Boolean;
    function IsIdentical(List: TFlaggedObjectList): Boolean;
    function IsPresent(F: TFlaggedObject): Boolean;
    procedure LoadFromXML(Node: TDOMNode); override;
    procedure Run; override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure SelectItem(F: TFlaggedObject);
    procedure StartGame; override;
    function StatesOffCount(F: Int64): Integer;
    function StatesOnCount(F: Int64): Integer;
    property Items[N: Integer]: TFlaggedObject read GetItems; default;
    property Count: Integer read GetCount;
    property First: TFlaggedObject read GetFirst;
    property Last: TFlaggedObject read GetLast;
    property PreLast: TFlaggedObject read GetPreLast;
    property RandomItem: TFlaggedObject read GetRandomItem;
    property SelectedItem: TFlaggedObject read GetSelectedItem;
  end;

  { TSporadicObjectList }

  TSporadicObjectList = class(TFlaggedObjectList)
  strict private
    fNextID: Integer;
    function GetSporadicItems(N: Integer): TFlaggedObject;
  strict protected
    class function RandomIDPermitted: Boolean; override;
  protected
    function AddFlaggedObject(AObject: TFlaggedObject; IDNeeded: Boolean): Integer; override;
    property NextID: Integer read fNextID;
  public
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property SporadicItems[N: Integer]: TFlaggedObject read GetSporadicItems; default;
  end;

  { TIDList }

  TIDList = class(TFlaggedObject)
  strict private
    fItems: TIntegerDynArray;
    function GetCount: Integer;
    function GetItems(N: Integer): TColor;
  strict protected
    class function ItemName: String; virtual;
    class procedure WriteElement(DOMElement: TDomElement; I: Integer); virtual;
  public
    destructor Destroy; override;
    procedure FronExternal(C: TColorDynArray);
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure ToExternal(var C: TColorDynArray);
    property Items[N: Integer]: TColor read GetItems; default;
    property Count: Integer read GetCount;
  end;

  { TColorList }

  TColorList = class(TIDList)
  strict private
    function GetItems(N: Integer): TColor;
  strict protected
    class function ItemName: String; override;
    class procedure WriteElement(DOMElement: TDomElement; I: Integer); override;
  public
    function BGRAPixel(N: Integer): TBGRAPixel;
    property Items[N: Integer]: TColor read GetItems; default;
  end;

  { TNamedObject }

  TNamedObject = class(TFlaggedObject)
  strict private
    fCaption: String;
  strict protected
    function StringForList(const {%H-}V: Integer; {%H-}O: TFlaggedObject): String; override;
  protected
    function InvalidCaption(const S: String): String;
    procedure LoadFromXML(Node: TDOMNode); override;
    function ObjectCaption: String; virtual;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    procedure FillInfo(List: TStrings); override;
    function PaddedCaption(PadsCount: Integer): String;
    property Caption: String read fCaption write fCaption;
  end;

  { TColoredObject }

  TColoredObject = class(TNamedObject)
  strict private
    fTextColor: TColor;
  protected
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property TextColor: TColor read fTextColor write fTextColor;
  end;

  { TBlurredColor }

  TBlurredColor = class(TFlaggedObject)
  strict private
    fBasicColor: TColor;
    fDeviation: Double;
    fBlurR: Integer;
    fBlurG: Integer;
    fBlurB: Integer;
    class procedure ShiftColor(var C: TColor; R, G, B: Integer);
  private
  protected
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property BlurR: Integer read fBlurR;
    property BlurG: Integer read fBlurG;
    property BlurB: Integer read fBlurB;
    property Deviation: Double read fDeviation;
  public
    function BlurredColor: TColor;
    function BlurredPixel: TBGRAPixel;
    procedure Refresh;
    property BasicColor: TColor read fBasicColor;
  end;

  { TBrickObject }

  TBrickObject = class(TBlurredColor)
  strict private
    fWidth: SmallInt;
    fHeight: SmallInt;
    fTextColor: TColor;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property Width: SmallInt read fWidth;
    property Height: SmallInt read fHeight;
    property TextColor: TColor read fTextColor write fTextColor;
  end;

  { TPointedObject }

  TPointedObject = class(TFlaggedObject)
  strict private
    fPosition: TPoint;
    procedure CheckRange(var S: String);
  strict protected
    procedure CheckIt(var S: String); override;
    function GetPosition: TPoint; virtual;
    function Range: TPoint; virtual;
  protected
    function AddPosition(const S: String): String; override;
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    procedure MoveRel(Rel: TPoint);
    procedure MoveTo(NewPos: TPoint);
    class function PositionText(P: TPoint): String; overload;
    function PositionText: String; overload;
    property Position: TPoint read GetPosition;
  end;

  { TAlgorithmObject }

  TAlgorithmObject = class(TPointedObject)
  strict private
    fAlgorithm: Integer;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property Algorithm: Integer read fAlgorithm;
  end;

  { TDoublePointedObject }

  TDoublePointedObject = class(TFlaggedObject)
  strict private
    fCoordinate: TDoublePoint;
  protected
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property Coordinate: TDoublePoint read fCoordinate;
  end;

  { TDoublePointed3dObject }

  TDoublePointed3dObject = class(TFlaggedObject)
  strict private
    fCoordinate: TDoublePoint3d;
  protected
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    property Coordinate: TDoublePoint3d read fCoordinate;
  end;

  { TObjectWithSwitchState }

  TObjectWithSwitchState = class(TFlaggedObject)
  const
    StateTextText: array[0 .. Ord(High(TSwitchStates))] of String = ('плюсовое', 'минусовое', 'отсутствует');
    StateSignText: array[0 .. Ord(High(TSwitchStates))] of String = ('[+]', '[-]', '[?]');
  strict private
    fNeededState: TSwitchStates;
  protected
    procedure LoadFromXML(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    function StateSign: String; overload;
  public
    class function OppositeState(Ss: TSwitchStates): TSwitchStates; overload;
    function OppositeState: TSwitchStates; overload;
    class function StateSign(Ss: TSwitchStates): String; overload;
    class procedure StateText(List: TStrings; Ss: TSwitchStates; const S: String);
    property NeededState: TSwitchStates read fNeededState write fNeededState;
  end;

  { TObjectOnMonitor }

  TObjectOnMonitor = class(TFlaggedObject)
  strict private
    fMonitorNum: SmallInt;
  private
    function HasMonitorNum: Boolean;
  strict protected
    function AnotherMonitorPermitted: Boolean; virtual; abstract;
  protected
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  public
    function Monitor(StartedOnMonitor: Integer): TMonitor;
    property MonitorNum: SmallInt read fMonitorNum write fMonitorNum;
  end;

  { TSimstraBitmap }

  TSimstraBitmap = class(TBGRABitmap)
  strict private
    const LegalCharacters = 'АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ-1234567890/.ABCDEFGHIJKLMNOPQRSTUVWXYZ'+
      'абвгдежзийклмнопрстуфхцчшщъыьэюяřabcdefghijklmnopqrstuvwxyz ';
    const CharacterPos: array[1 .. 132] of Word = (
      0, 3, 6, 9, 12, 16, 19, 24, // АБВГДЕЖЗ
      27, 31, 35, 38, 41, 46, 49, 52, // ИЙКЛМНОП
      55, 58, 61, 64, 67, 72, 75, 79, // РСТУФХЦЧ
      82, 87, 92, 96, 101, 104, 107, // ШЩЪЫЬЭЮ
      112, 115, 117, 120, 123, 126, 129, 132, 135, 138, // Я-12345678
      141, 144, 147, 150, 151, 154, 157, 160, 163, 166, // 90/.ABCDEF
      169, 172, 175, 176, 178, 181, 184, 189, 193, // GHIJKLMNO
      196, 199, 202, 205, 208, 211, 214, 217, 222, // PQRSTUVWX
      225, 228, 231, 234, 237, 240, 243, 247, // YZабвгде
      250, 255, 258, 262, 266, 269, 272, // жзийклм
      277, 280, 283, 286, 289, 292, 295, 298, // нопрстуф
      303, 306, 309, 312, 317, 322, 326, // хцчшщъы
      331, 334, 337, 342, 345, 348, 351, 354, // ьэюяřabc
      357, 360, 363, 366, 369, 372, 373, 375, 378, 379, // defghijklm
      384, 387, 390, 393, 396, 399, 402, 405, 408, // nopqrstuv
      411, 416, 419, 422, 425, 427); // wxyz пробел
    const Matrix: array [0 .. 426] of Byte = (
      30, 36, 62, 62, 42, 46, 62, 42, 54, 62, 32, 32, 3, 30, 34, 63, 62, 42, 34, 54, 8, 62, 8, 54, 34, 42, 54, // АБВГДЕЖЗ
      62, 12, 24, 62, 30, 38, 44, 30, 62, 8, 54, 30, 32, 62, 62, 24, 12, 24, 62, 62, 8, 62, 62, 34, 62, 62, 32, 62, // ИЙКЛМНОП
      62, 40, 56, 62, 34, 34, 32, 62, 32, 58, 10, 62, 60, 36, 62, 36, 60, 54, 8, 54, 62, 2, 62, 3, 56, 8, 62, // РСТУФХЦЧ
      62, 2, 62, 2, 62, 62, 2, 62, 2, 63, 32, 62, 10, 14, 62, 10, 14, 0, 62, 62, 10, 14, 34, 42, 62, 62, 8, 62, 34, 62, // ШЩЪЫЬЭЮ
      54, 40, 62, 8, 8, 18, 62, 2, 46, 42, 58, 42, 42, 54, 60, 4, 30, 58, 42, 46, 30, 42, 46, 38, 44, 56, 62, 42, 62, // Я-12345678
      58, 42, 60, 62, 34, 62, 4, 8, 16, 2, 30, 36, 62, 62, 42, 54, 62, 34, 34, 62, 34, 28, 62, 42, 34, 62, 40, 32, // 90/.ABCDEF
      62, 34, 46, 62, 8, 62, 62, 6, 60, 62, 8, 54, 62, 2, 2, 62, 24, 12, 24, 62, 62, 24, 12, 62, 62, 34, 62, // GHIJKLMNO
      62, 40, 56, 60, 36, 62, 62, 40, 54, 26, 42, 44, 32, 62, 32, 62, 2, 62, 60, 6, 60, 60, 6, 60, 6, 60, 54, 8, 54, // PQRSTUVWX
      56, 14, 56, 38, 42, 50, 22, 22, 14, 14, 22, 22, 30, 26, 14, 30, 16, 16, 3, 14, 18, 31, 12, 26, 26, // YZабвгде
      22, 8, 30, 8, 30, 18, 26, 22, 30, 6, 12, 30, 30, 38, 44, 30, 30, 8, 22, 14, 16, 30, 30, 12, 6, 12, 30, // жзийклм
      30, 8, 30, 30, 18, 30, 30, 16, 30, 31, 18, 30, 30, 18, 18, 16, 30, 16, 29, 5, 30, 28, 20, 30, 20, 28, // нопрстуф
      22, 8, 22, 30, 2, 31, 28, 4, 30, 30, 2, 30, 2, 30, 30, 2, 30, 2, 31, 16, 30, 10, 14, 30, 10, 14, 0, 30, // хцчшщъы
      30, 10, 14, 18, 30, 12, 30, 8, 30, 18, 30, 26, 20, 30, 14, 40, 8, 22, 22, 14, 62, 18, 30, 30, 18, 18, // ьэюяřabc
      30, 18, 62, 12, 26, 26, 8, 62, 40, 29, 21, 30, 62, 16, 14, 46, 1, 47, 62, 8, 22, 62, 30, 16, 30, 16, 14, // defghijklm
      30, 16, 14, 30, 18, 30, 31, 18, 30, 30, 18, 31, 30, 8, 16, 26, 30, 22, 8, 62, 10, 30, 2, 30, 28, 2, 28, // nopqrstuv
      28, 2, 28, 2, 28, 22, 8, 22, 29, 5, 30, 22, 30, 26, 0, 0); // wxyz пробел
      //
      // 32  x x x x x
      // 16  x x x x x
      //  8  x x x x x
      //  4  x x x x x
      //  2  x x x x x
      //  1  x x x x x
      //
    class function LengthOfPixelText(const S: String): Integer;
    class function PixelCharWidth(const S: String): Integer;
    class function PixelFontPos(const S: String): Integer;
  public
    procedure Brick(Rect: TRect; C: TColor; BrickIntensity: TBrickIntensity);
    procedure DrawPixelDot(X, Y: Integer; C: TColor);
    procedure DrawPixelText(X, Y: Integer; Alignment: TAlignment; const S: String; C: TColor);
    procedure FillMaskOnCenter(X, Y: Integer; Mask: TCustomUniversalBitmap; const BGRAPixel: TBGRAPixel; DrawMode: TDrawMode);
    procedure InplaceAlphaFromBlack;
    procedure InplaceSpottyBlurred;
    procedure PutImageOnCenter(X, Y: Integer; SimstraBitmap: TSimstraBitmap; DrawMode: TDrawMode);
  end;

  { TSimstraBitmapList }

  TSimstraBitmapList = class(TFlaggedObject)
  strict private
    fSimstraBitmapList: TObjectList;
    function GetItemsCount: Integer;
    function GetSimstraBitmap(N: Integer): TSimstraBitmap;
  private
    function HasSimstraBitmap(Index: Integer): Boolean;
  protected
    property SimstraBitmapList: TObjectList read fSimstraBitmapList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure Add(SimstraBitmap: TSimstraBitmap);
    procedure CheckSpriteID(var S: String; AID: Integer);
    property ItemsCount: Integer read GetItemsCount;
    property SimstraBitmaps[N: Integer]: TSimstraBitmap read GetSimstraBitmap; default;
  end;

  { TBGRAFilterScannerSpottyBlurred }

  TBGRAFilterScannerSpottyBlurred = class(TBGRAFilterScannerPixelwise)
  public
    class procedure ComputeFilterAt({%H-}ASource: PBGRAPixel; ADest: PBGRAPixel; ACount: integer; {%H-}AGammaCorrection: boolean); override;
  end;

  { TBGRAFilterScannerAlphaFromBlack }

  TBGRAFilterScannerAlphaFromBlack = class(TBGRAFilterScannerPixelwise)
  public
    class procedure ComputeFilterAt({%H-}ASource: PBGRAPixel; ADest: PBGRAPixel; ACount: integer; {%H-}AGammaCorrection: boolean); override;
  end;

  TMonthString = packed record
    Month1st: Integer;
    Dates: String;
  end;

  { TDateList }

  TDateList = class(TNamedObject)
  private
    fMonthStrings: array of TMonthString;
    function GetMonthStrings(N: Integer): TMonthString;
    function GetMonthStringsCount: Integer;
//    procedure LoadMonths(Node: TXmlNode);
//    procedure SaveMonths(Node: TXmlNode);
  public
    destructor Destroy; override;
    procedure LoadFromXML(Node: TDOMNode); override;
    function RideOn(Date: TDateTime): Boolean;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property MonthStrings[N: Integer]: TMonthString read GetMonthStrings;
    property MonthStringsCount: Integer read GetMonthStringsCount;
  end;

var
  ClassRegister: TClassRegister = nil;

implementation

uses
  StrUtils, DateUtils, LazUTF8, Math, Dialogs, ResourceProviderUnit, GameUnit, MainModelUnit;

type
  EInvalidObjectType = class(Exception);
  EInvalidObjectNode = class(Exception);
  EObjectListOwnObjectsError = class(Exception);
  EInvalidPreloadedListIndex = class(Exception);
  EInvalidArrayIndex = class(Exception);
  EInvalidArrayCapacity = class(Exception);
  EInvalidArrayLimit = class(Exception);
  EInvalidIDArrayCapacity = class(Exception);
  EInvalidIDArrayLimit = class(Exception);
  EInvalidListEnumerate = class(Exception);
  EInvalidListID = class(Exception);
  EInvalidPixelFontSymbol = class(Exception);
  EInvalidSpriteIndex = class(Exception);
  ESpriteNotLoaded = class(Exception);

const
  EInvalidObjectTypeText = 'Неизвестный объект: %s';
  EInvalidObjectNodeText = 'Отсутствует узел для объекта %s';
  EObjectListOwnObjectsErrorText = 'Ошибка управления принадлежностью объектов в списке %s';
  EInvalidPreloadedListIndexText = 'Ошибка в ссылочном списке %s[%d] = %d при %s.Count = %d';
  EInvalidArrayIndexText = 'Индекс вне списка (%s[%d])';
  EInvalidArrayCapacityText = 'Несоответствие размера списка (%s): %d вместо %d';
  EInvalidArrayLimitText = 'Превышение объёма списка (%s): %d вместо %d';
  EInvalidListEnumerateText = 'Недопустимая перенумерация ссылочного списка %s';
  EInvalidListIDText = 'Недопустимый ID списка (%d)';
  EInvalidPixelFontSymbolText = 'Некорректный символ для пиксельного шрифта (%s)';
  EInvalidSpriteIndexText = 'Спрайт %d вне диапазона ([0 .. %d])';
  ESpriteNotLoadedText = 'Спрайт %d не загружен';

type
  ItemListHeader = packed record
    EmptyListString: String;
    HeaderString: String;
    HeaderLength: SmallInt;
  end;

{ Other }

function FlaggedObjectCaptionCompare(List: TStringList; Index1, Index2: Integer): Integer;
begin
  with List do
  begin
    if UseLocale then
    begin
      Result := AnsiCompareText(Strings[Index1], Strings[Index2]);
    end
    else begin
      Result := CompareText(Strings[Index1], Strings[Index2]);
    end;
    if Result = 0 then
    begin
      Result := (Objects[Index1] as TFlaggedObject).ID - (Objects[Index2] as TFlaggedObject).ID
    end;
  end;
end;

{ TPreloadedID }

procedure TPreloadedID.Calculate;
var
  I: Integer;
  O: TFlaggedObject = nil;
begin
  I := StrToInt(FlaggedObjectList.ObjectList[StringID]);
  if OwnerFlaggedObjectList is TSporadicObjectList then
  begin
    O := (OwnerFlaggedObjectList as TSporadicObjectList).SporadicItems[I];
  end else
  begin
    if I < OwnerFlaggedObjectList.Count then
    begin
      O := OwnerFlaggedObjectList[I];
    end;
  end;
  if Assigned(O) then
  begin
    FlaggedObjectList.ObjectList.Objects[StringID] := O;
  end else
  begin
    raise EInvalidPreloadedListIndex.CreateFmt(EInvalidPreloadedListIndexText,
    [FlaggedObjectList.ClassName, StringID, I, OwnerFlaggedObjectList.ClassName, OwnerFlaggedObjectList.Count]);
  end;
end;

procedure TPreloadedID.FillData(S: TFlaggedObjectList; N: Integer; F: TFlaggedObjectList);
begin
  fFlaggedObjectList := S;
  fStringID := N;
  fOwnerFlaggedObjectList := F;
end;

{ TPreloadedIDList }

procedure TPreloadedIDList.CalculatePreloadedIDs;
begin
  while Count > 0 do
  begin
    First.Calculate;
    Remove(First);
  end;
end;

function TPreloadedIDList.First: TPreloadedID;
begin
  Result := TPreloadedID(inherited First);
end;

function TPreloadedIDList.GetItem(Index: Integer): TPreloadedID;
begin
  Result := inherited Items[Index] as TPreloadedID;
end;

function TPreloadedIDList.Last: TPreloadedID;
begin
  Result := TPreloadedID(inherited Last);
end;

{ TClassRegister }

constructor TClassRegister.Create;
begin
  inherited Create;
  ClassRegister := Self;
  fPreloadedIDList := TPreloadedIDList.Create;
  AddClasses;
end;

procedure TClassRegister.AddClasses;
begin
  Add(TAdvancedClickSoundConfig);
  Add(TAggregativeCargoGroup);
  Add(TAggregativeCargoGroupList);
  Add(TAmmeter);
  Add(TAmmeterConfig);
  Add(TAmmeterConfigList);
  Add(TAmmeterList);
  Add(TAmmeterSprite);
  Add(TApproach);
  Add(TApproachList);
  Add(TArrow);
  Add(TArrowList);
  Add(TAstronomy);
  Add(TAutoblockApproach);
  Add(TAutoBlockCodeReceiver);
  Add(TAutoblockLine);
  Add(TAutoblockLineEnd);
  Add(TAutoBlockSignalDevice);
  Add(TAutoBlockSignalDeviceList);
  Add(TAutoReturnTimingDevice);
  Add(TAutoRoute);
  Add(TAutoRouteIndicationGroup);
  Add(TAutoRouteList);
  Add(TAuxiliarySwitchingCounter);
  Add(TBanner);
  Add(TBannerList);
  Add(TBattery);
  Add(TBlurredColor);
  Add(TCab);
  Add(TCallingOnSignalCounter);
  Add(TCargo);
  Add(TCargoGroup2);
  Add(TCargoGroup2List);
  Add(TCargoGroup3);
  Add(TCargoGroup3Caption);
  Add(TCargoGroup3List);
  Add(TCargoModel);
  Add(TCatchSwitch);
  Add(TCellHint);
  Add(TCellHintList);
  Add(TCHMHelpConfig);
  Add(TClickDownOpenALBufferIDList);
  Add(TClickPullOpenALBufferIDList);
  Add(TClickReleaseOpenALBufferIDList);
  Add(TClickSoundConfig);
  Add(TClickSoundConfigList);
  Add(TClickUpOpenALBufferIDList);
  Add(TClockList);
  Add(TClockSprite);
  Add(TCodeDisk);
  Add(TCodeReceiver);
  Add(TCodeReceiverList);
  Add(TCodeTransmitter);
  Add(TColorList);
  Add(TColoredNoteBook);
  Add(TCombinedCodeReceiver);
  Add(TCommunicationPanelSprite);
  Add(TConsist);
  Add(TConsistList);
  Add(TCounterConfig);
  Add(TCounterConfigList);
  Add(TCounterList);
  Add(TCounterSprite);
  Add(TCrankHandle);
  Add(TCrankHandleList);
  Add(TCrew);
  Add(TCrewDriver);
  Add(TCrewList);
  Add(TCrewWorker);
  Add(TCrossing);
  Add(TCrossingAnnouncementTimingDevice);
  Add(TCrossingList);
  Add(TCrossingSideA);
  Add(TCrossingSideB);
  Add(TCrossingTrack);
  Add(TCrossingTrackList);
  Add(TCrossingWithWorker);
  Add(TCrossOverRelay);
  Add(TCrossOverSwitch);
  Add(TCrossingCodeReceiver);
  Add(TCurvedSubSection);
  Add(TDangerousGroup);
  Add(TDangerousGroupList);
  Add(TDemountableAmmeter);
  Add(TDepartureApproach);
  Add(TDepartureIndicator);
  Add(TDepartureIndicatorList);
  Add(TDepot);
  Add(TDepotList);
  Add(TDepotSpawner);
  Add(TDerailer);
  Add(TDerailerList);
  Add(TDiamondIndicationGroup);
  Add(TDiamondRelay);
  Add(TDiamondRelayList);
  Add(TDiamondSectionRouteBlock);
  Add(TDiamondSectionSP);
  Add(TDiesel);
  Add(TDispatcherArea);
  Add(TDispatcherAreaList);
  Add(TDistanceSignalDevice);
  Add(TDoubleCrossingIntersectionIRJ);
  Add(TDoubleTrackNode);
  Add(TDummyRelay);
  Add(TEC);
  Add(TECCaption);
  Add(TECERCounter);
  Add(TECList);
  Add(TElectricSwitchGear);
  Add(TElectronicalClock);
  Add(TElectronicalClockSprite);
  Add(TEmergenceUnlockingTimingDevice);
  Add(TEmptyCargoList);
  Add(TEnvironment);
  Add(TEra);
  Add(TEraList);
  Add(TExitRouteBlock);
  Add(TFeeder);
  Add(TFeederList);
  Add(TFeederPanel);
  Add(TFictitiousStraightSubSection);
  Add(TFictitiousTrackCircuit);
  Add(TFlankProtectionList);
  Add(TFlasherRelay);
  Add(TFlasherRelayList);
  Add(TFlatSwitch);
  Add(TFrequencyChannelCG6);
  Add(TFrequencyChannelCGSh);
  Add(TFrequencyChannelIndicationGroup);
  Add(TFrequencyChannelList);
  Add(TGame);
  Add(TGate);
  Add(TGateList);
  Add(THighLightSectionGroup);
  Add(THomeSignalDevice);
  Add(THomeSignalDeviceWithPreSignal);
  Add(THomeSignalRelay);
  Add(TIRJSprite);
  Add(TIndicationGroupList);
  Add(TInductor);
  Add(TInductorList);
  Add(TInductorSprite);
  Add(TInlineSignalRelay);
  Add(TInlineSignalRelayBlock);
  Add(TInventoryStorage);
  Add(TInventoryStorageList);
  Add(TJunctionIndicationGroup);
  Add(TJunctionRouteBlock);
  Add(TJunctionToken);
  Add(TKeyToken);
  Add(TLightBar1IndicationGroup);
  Add(TLightBar2IndicationGroup);
  Add(TLockingConditionList);
  Add(TLockingRelayGroup);
  Add(TLockingRelayTimingDevice);
  Add(TMainModel);
  Add(TMainSignalDevice);
  Add(TMainStructure);
  Add(TMaintenanceToken);
  Add(TMap);
  Add(TMapLine);
  Add(TMapLineList);
  Add(TMechanicalClock);
  Add(TMinusSwitchDirection);
  Add(TMotorList);
  Add(TMotorsOffTimingDevice);
  Add(TNeighbour);
  Add(TNeighbourWorkPlace);
  Add(TNumberPlateHorizontal);
  Add(TNumberPlateStencil);
  Add(TNumberPlateVertical);
  Add(TObjectListBoxConfig);
  Add(TOccupancyShuntingCounter);
  Add(TOversizeIRJ);
  Add(TPadlock);
  Add(TPadlockList);
  Add(TPanel120Caption);
  Add(TPathStep);
  Add(TPathWay);
  Add(TPedestrain);
  Add(TPlatform);
  Add(TPlatformItem);
  Add(TPlatformItemList);
  Add(TPlatformList);
  Add(TPlatformType);
  Add(TPlatformTypeList);
  Add(TPlusSwitchDirection);
  Add(TPowerBranch);
  Add(TPowerBranchList);
  Add(TPowerPanel);
  Add(TPowerPanelList);
  Add(TPowerPanelWithBattery);
  Add(TPowerPanelWithDiesel);
  Add(TPowerPanelWithReserve);
  Add(TPowerPanelWithSwitches);
  Add(TPreHomeCodeReceiver);
  Add(TPreHomePad);
  Add(TPult);
  Add(TPultCell);
  Add(TPultCellList);
  Add(TPultEye);
  Add(TPultPoint);
  Add(TPultPointList);
  Add(TPusherToken);
  Add(TRailScate);
  Add(TRelay);
  Add(TRelayCaption);
  Add(TRelayClock);
  Add(TRelayClockIndicationGroup);
  Add(TRelayGroupList);
  Add(TRelayHandleCaption);
  Add(TRelayHandleConfig);
  Add(TRelayHandleConfigList);
  Add(TRelayHandleSprite);
  Add(TRelayList);
  Add(TRelayRoute);
  Add(TRelayState);
  Add(TRelayStateList);
  Add(TRelayStateListList);
  Add(TRelayWithHandle);
  Add(TRepeaterSignalDevice);
  Add(TReversedShortPad);
  Add(TRoomSpeaker);
  Add(TRoomSpeakerSample);
  Add(TRoomSpeakerSampleList);
  Add(TRouteBlockConnector);
  Add(TRouteBlockConnectorList);
  Add(TRouteBlockIndicationGroupGreen);
  Add(TRouteBlockIndicationGroupWhite);
  Add(TRouteBlockList);
  Add(TRouteBlockMarker);
  Add(TRouteCancellingTimingDevice);
  Add(TRouteFromTimeTableLineLockingCondition);
  Add(TRouteIndicatorAspect);
  Add(TRouteIndicatorAspectList);
  Add(TRouteIndicatorGreen);
  Add(TRouteIndicatorE);
  Add(TRouteIndicatorWhite);
  Add(TRouteList);
  Add(TRouteSettingDevice);
  Add(TRunningTrack);
  Add(TSafetyOffice);
  Add(TSeal);
  Add(TSealList);
  Add(TSecondFlasherIndicationGroup);
  Add(TSecondaryClock);
  Add(TSectionCaption);
  Add(TSectionERCounter);
  Add(TSectionGroupList);
  Add(TSectionIndicationGroup);
  Add(TSectionList);
  Add(TSectionLockingCondition);
  Add(TSectionMapLine);
  Add(TSectionP);
  Add(TSectionPEnd1);
  Add(TSectionPEnd2);
  Add(TSectionPHalf);
  Add(TSectionRouteBlock);
  Add(TSectionSP);
  Add(TSectionSPEmpty);
  Add(TSectionUP);
  Add(TSectionUnlockingTimingDevice);
  Add(TSemiAutoblockArrivalLatchCounter1);
  Add(TSemiAutoblockArrivalLatchCounter2);
  //Add(TSemiAutoBlockEntranceSection);
  Add(TSemiAutoblockLine);
  Add(TSemiAutoblockLineEnd);
  Add(TServicePoint);
  Add(TServicePointList);
  Add(TShowCase);
  Add(TShowCaseConfig);
  Add(TSignal);
  Add(TSignalDevice); // Временно до написания маневрового на остряках!
  Add(TSignalDeviceCaption);
  Add(TSignalDeviceConfig);
  Add(TSignalDeviceConfigList);
  Add(TSignalDeviceEmptyHead);
  Add(TSignalDeviceHead);
  Add(TSignalDeviceHeadList);
  Add(TSignalDeviceHeadSet);
  Add(TSignalDeviceHeadSetList);
  Add(TSignalDeviceLight);
  Add(TSignalDeviceLightConfig);
  Add(TSignalDeviceLightConfigList);
  Add(TSignalDeviceLightList);
  Add(TSignalDeviceLightSet);
  Add(TSignalDeviceLightSetList);
  Add(TSignalDeviceMast);
  Add(TSignalDeviceMastList);
  Add(TSignalDeviceSprite);
  Add(TSignalDeviceStore);
  Add(TSignalDeviceList);
  Add(TSignalList);
  Add(TSignalRelay);
  Add(TSignalRelayBlock);
  Add(TSignalRelayFromOversizeIRJ);
  Add(TSignalRelayFromStationLineWithRelays);
  Add(TSignalRelayList);
  Add(TSignalRelayRed1TimingDevice);
  Add(TSignalRelayRed2TimingDevice);
  Add(TSignalRelayWithRed);
  Add(TSignalRelayWithRouteTransform);
  Add(TSignalRelayWithTrackCornerRide);
  Add(TSimpleTrackNode);
  Add(TSimstraBitmapProvider);
  Add(TSimstraBitmapTileSize);
  Add(TSimstraBitmapTileSizeList);
  Add(TSinkSignalDevice);
  Add(TSoundProvider);
  Add(TSpawnerList);
  Add(TSpawnerSubSection);
  Add(TSpeedData);
  Add(TSpeedDataList);
  Add(TSpeedPull);
  Add(TSpeedPullCurve);
  Add(TSpeedPullCurveList);
  Add(TSprite);
  Add(TSpriteConfig);
  Add(TSpriteList);
  Add(TStartingPoint);
  Add(TStartingPointList);
  Add(TStaticData);
  Add(TStaticRoute);
  Add(TStaticRouteList);
  Add(TStationLine);
  Add(TStationLineCaption);
  Add(TStationLineEnd);
  Add(TStationLineRouteBlock);
  Add(TStationLineWithRelay);
  Add(TStationMaster);
  Add(TStationMasterWorkPlace);
  Add(TStationSignalDevice);
  Add(TStationSignalDeviceWithRepeater);
  Add(TStationTrack);
  Add(TStationYard);
  Add(TStationYardTab);
  Add(TStationYardTabList);
  Add(TStationYardWithRadio);
  Add(TStraightSubSection);
  Add(TSubBlockLayer);
  Add(TSubBlockLayer01);
  Add(TSubBlockLayer2);
  Add(TSubBlockLayer3);
  Add(TSubBlockLayerList);
  Add(TSubSectionEnd1);
  Add(TSubSectionEnd2);
  Add(TSubSectionList);
  Add(TSwitch);
  Add(TSwitchBlades);
  Add(TSwitchGear);
  Add(TSwitchGearList);
  Add(TSwitchGeometry);
  Add(TSwitchGeometryList);
  Add(TSwitchList);
  Add(TSwitchMapLine);
  Add(TSwitchMotor);
  Add(TSwitchRelay);
  Add(TSwitchRelayList);
  Add(TSwitchRelayRouteBlock);
  Add(TSwitchRelayToDiamond);
  Add(TSwitchReport);
  Add(TSwitchReportList);
  Add(TSwitchTrailSoundTimingDevice);
  Add(TSwitchedOversizeIRJ);
  Add(TTerritory);
  Add(TTerritoryList);
  Add(TTextBanner1);
  Add(TTextBanner2);
  Add(TTextCaption);
  Add(TTiledSprite);
  Add(TTiledSimstraBitmapProvider);
  Add(TTimeTableLine);
  Add(TTimeTableLineEndList);
  Add(TTimeTableLineList);
  Add(TTimingDevice);
  Add(TTimingDeviceList);
  Add(TToken);
  Add(TTokenInstrument);
  Add(TTokenInstrumentList);
  Add(TTokenInstrumentSprite);
  Add(TTokenItemList);
  Add(TTokenItemSprite);
  Add(TTokenItemSpriteList);
  Add(TTokenLine);
  Add(TTokenLineEnd);
  Add(TTokenList);
  Add(TToponym);
  Add(TToponymList);
  Add(TTrackCircuit);
  Add(TTrackCircuitList);
  Add(TTrackLayout);
  Add(TTrackLine);
  Add(TTrackLineEndCodeReceiver);
  Add(TTrackList);
  Add(TTrackNode);
  Add(TTrackNodeList);
  Add(TTrackNodeWithCrossing);
  Add(TTrackNodeWithDerailer);
  Add(TTrackNodeWithGate);
  Add(TTrackNodeWithWeighBridge);
  Add(TTrackRole);
  Add(TTrackRoleList);
  Add(TTrackYard);
  Add(TTrainCategory);
  Add(TTrainCategoryList);
  Add(TTurnOutSubSection);
  Add(TVKRelayGroup);
  Add(TVariantRouteBlock);
  Add(TVehicle);
  Add(TVehicleClass);
  Add(TVehicleClassList);
  Add(TVehicleEnd);
  Add(TVehicleEndList);
  Add(TVehicleEndWithCab);
  Add(TVehicleList);
  Add(TVehicleStore);
  Add(TViolation);
  Add(TViolationList);
  Add(TVisibleTokenInstrument);
  Add(TWeighBridge);
  Add(TWeighBridgeList);
  Add(TWorker);
  Add(TWorkerFaceSetList);
  Add(TWorkerList);
  Add(TWorkPlace);
  Add(TWorkPlaceList);
  Add(TWorkerPost);
  Add(TWorkerPostFaceSet);
  Add(TWorkerPostFaceSetList);
  Add(TWorkerPostList);
  Add(TYard);
  Add(TYardList);
  Add(TYardSpawner);
end;

procedure TClassRegister.AddPreloadedID(S: TFlaggedObjectList; N: Integer; F: TFlaggedObjectList);
var
  P: TPreloadedID;
begin
  P := TPreloadedID.Create;
  P.FillData(S, N, F);
  PreloadedIDList.Add(P);
end;

procedure TClassRegister.CalculatePreloadedIDs;
begin
  PreloadedIDList.CalculatePreloadedIDs;
end;

procedure TClassRegister.CheckAndLoadObject(F: TFlaggedObject; Node: TDOMNode);
var
  S: String;
begin
  S := F.ClassCaptionForXML;
  if F is ClassByObjectCaption(S) then
  begin
    Node := Node.FindNode(S);
    if Assigned(Node) then
    begin
      LoadObject(F, Node);
    end else
    begin
      raise EInvalidObjectNode.CreateFmt(EInvalidObjectNodeText, [S]);
    end;
  end;
end;

function TClassRegister.ClassByObjectCaption(const S: String): TFlaggedObjectClass;
var
  I: Integer;
  Ss: String;
begin
  Result := nil;
  Ss := Format('T%s', [S]);
  for I := 0 to Pred(Count) do
  begin
    if Items[I].ClassName = Ss then
    begin
      Result := Items[I];
      Exit;
    end;
  end;
  raise EInvalidObjectType.CreateFmt(EInvalidObjectTypeText, [S]);
end;

function TClassRegister.CreateObject(Node: TDOMNode; AOwner: TFlaggedObject): TFlaggedObject;
begin
  Result := ClassByObjectCaption(Node.NodeName).Create(AOwner);
  LoadObject(Result, Node);
end;

destructor TClassRegister.Destroy;
begin
  FreeAndNil(fPreloadedIDList);
  ClassRegister := nil;
  inherited Destroy;
end;

function TClassRegister.GetItems(Index: Integer): TFlaggedObjectClass;
begin
  Result := TFlaggedObjectClass(inherited Items[Index]);
end;

procedure TClassRegister.LoadObject(F: TFlaggedObject; Node: TDOMNode);
begin
  F.LoadFromXML(Node);
  F.AfterLoading;
end;

{ TFlaggedObject }

constructor TFlaggedObject.Create(O: TFlaggedObject);
begin
  inherited Create;
  fOwner := O;
  fID := -1;
end;

procedure TFlaggedObject.AddInfoString(List: TStrings; F: Int64; const Text: String);
begin
  if GetStateOr(F) then
  begin
    List.Add(Text);
  end;
end;

function TFlaggedObject.AddPosition(const S: String): String;
begin
  Result := S;
end;

procedure TFlaggedObject.AddToList(List: TStrings; const V: Integer; O: TFlaggedObject);
var
  S: String;
begin
  S := StringForList(V, O);
  if S <> '' then
  begin
    List.AddObject(S, Self);
  end;
end;

procedure TFlaggedObject.AfterGameLoading;
begin
end;

procedure TFlaggedObject.AfterListLoading;
begin
end;

procedure TFlaggedObject.AfterLoading;
begin
  DeSelect;
end;

procedure TFlaggedObject.ChangeState(B: Boolean; FState, FChanged: Int64);
var
  OldState: Boolean;
begin
  OldState := GetStateOr(FState);
  IfThenState(B, FState);
  IfThenState(OldState <> B, FChanged);
end;

procedure TFlaggedObject.CheckIt(var S: String);
begin
  S := '';
end;

class function TFlaggedObject.ClassCaptionForXML: String;
begin
  Result := Copy(ClassName, 2, 255);
end;

procedure TFlaggedObject.ClearState(F: Int64);
begin
  fFlags := fFlags and not F;
end;

function TFlaggedObject.ColorForList(const V: Integer): TColor;
begin
  Result := clVisInformGreen;
end;

class function TFlaggedObject.CombineGYLamps(BGreen, BYellow: Boolean): SmallInt;
begin
  Result := GYColorArray[IfThen(BGreen, 0, 1), IfThen(BYellow, 0, 1)];
end;

class function TFlaggedObject.CombineRWLamps(BRed, BWhite: Boolean): SmallInt;
begin
  Result := RWColorArray[IfThen(BRed, 0, 1), IfThen(BWhite, 0, 1)];
end;

procedure TFlaggedObject.DeSelect;
begin
end;

class procedure TFlaggedObject.DrawListBoxItem(ListBox: TListBox; Rect: TRect; Index, V: Integer);
var
  F: TFlaggedObject = nil;
  B: TSimstraBitmap;
  P: TPoint;
begin
  with ListBox do
  begin
    if Assigned(Items.Objects[Index]) then
    begin
      F := Items.Objects[Index] as TFlaggedObject;
      Canvas.Font.Color := F.ColorForList(V);
    end else
    begin
      Canvas.Font.Color := clVisInformWhite;
    end;
    Canvas.FillRect(Rect);
    Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top + 2, Items[Index]);
    if Assigned(F) then
    begin
      B := F.SpriteForList(V);
      if Assigned(B) then
      begin
        P := F.SpriteOffsetForList(V);
        B.Draw(Canvas, Rect.Left + P.X, Rect.Top + P.Y, False);
      end;
    end;
  end;
end;

procedure TFlaggedObject.DrawSelf(Canvas: TCanvas);
begin
end;

procedure TFlaggedObject.DrawSelf(SimstraBitmap, AuraBitmap: TSimstraBitmap);
begin
end;

procedure TFlaggedObject.DrawSelf(SimstraBitmap: TSimstraBitmap);
begin
end;

class procedure TFlaggedObject.DrawTextOnCanvas(const S: String; Canvas: TCanvas; C: TColor; P: TPoint);
var
  Size: TSize;
begin
  with Canvas do
  begin
    Font.Color := C;
    Size := TextExtent(S);
    TextOut(P.X - (Size.Cx shr 1), P.Y - (Size.Cy shr 1), S);
  end;
end;

procedure TFlaggedObject.DrawToCanvas(Canvas: TCanvas);
begin
  if VisibleOnCanvas then
  begin
    DrawSelf(Canvas);
  end;
end;

procedure TFlaggedObject.DrawToSimstraBitmap(SimstraBitmap, AuraBitmap: TSimstraBitmap);
begin
  if VisibleOnCanvas then
  begin
    DrawSelf(SimstraBitmap, AuraBitmap);
  end;
end;

procedure TFlaggedObject.DrawToSimstraBitmap(SimstraBitmap: TSimstraBitmap);
begin
  if VisibleOnCanvas then
  begin
    DrawSelf(SimstraBitmap);
  end;
end;

procedure TFlaggedObject.ExchangeStates(F1, F2: Int64);
begin
  if GetStateOr(F1) xor GetStateOr(F2) then
  begin
    InverseState(F1 or F2);
  end;
end;

procedure TFlaggedObject.FillInfo(List: TStrings);
begin
  List.Clear;
  Environment.ActualiseList(List);
end;

procedure TFlaggedObject.FlagsROR(B: Boolean);
var
  F: Int64;
begin
  F := Flags and cdOtherBits;
  fFlags := ((Flags shr 1) and cdPattern123) or F;
  if B then
  begin
    SetState(cdHighestBit);
  end;
end;

function TFlaggedObject.GetStateAnd(F: Int64): Boolean;
begin
  Result := ((fFlags and F) = F);
end;

function TFlaggedObject.GetStateOr(F: Int64): Boolean;
begin
  Result := ((fFlags and F) > 0);
end;

function TFlaggedObject.HasOwner: Boolean;
begin
  Result := Assigned(Owner);
end;

function TFlaggedObject.HexFlags: String;
begin
  Result := Format('[%.16x]', [Flags]);
end;

procedure TFlaggedObject.IfState(var R: Integer; F: Int64; V: Integer);
begin
  if GetStateOr(F) then
  begin
    R := V;
  end;
end;

function TFlaggedObject.IfStateOr(F: Int64; const V1, V2: Double): Double;
begin
  Result := IfThen(GetStateOr(F), V1, V2);
end;

function TFlaggedObject.IfStateOr(F: Int64; const V1, V2: Integer): Integer;
begin
  Result := IfThen(GetStateOr(F), V1, V2);
end;

function TFlaggedObject.IfStateOr(F: Int64;  const V1, V2: String): String;
begin
  Result := IfThen(GetStateOr(F), V1, V2);
end;

function TFlaggedObject.IfStateText(F: Int64; const S: String): String;
begin
  Result := '';
  if GetStateOr(F) then
  begin
    Result := S;
  end;
end;

procedure TFlaggedObject.IfThenState(B: Boolean; F: Int64);
begin
  if B then
  begin
    SetState(F);
  end else
  begin
    ClearState(F);
  end;
end;

function TFlaggedObject.InverseState(F: Int64): Boolean;
begin
  fFlags := fFlags xor F;
  Result := GetStateOr(F);
end;

function TFlaggedObject.IsFirst: Boolean;
begin
  Result := (ID = 0);
end;

procedure TFlaggedObject.LoadFromXML(Node: TDOMNode);
begin
  fID := ReadAttributeInteger(Node, 'ID', -1);
  fFlags := ReadAttributeInt64(Node, 'Flags');
end;

class function TFlaggedObject.NotCrossoverLink(const S: String): String;
begin
  Result := Format('%s не имеет взаимной увязки', [S]);
end;

class function TFlaggedObject.ReadAttributeDoublePoint(Node: TDOMNode; const AttributeName: String): TDoublePoint;
begin
  with Result do
  begin
    X := ReadAttributeFloat(Node, Format('%sX', [AttributeName]), 0);
    Y := ReadAttributeFloat(Node, Format('%sY', [AttributeName]), 0);
  end;
end;

class function TFlaggedObject.ReadAttributeDoublePoint3d(Node: TDOMNode; const AttributeName: String): TDoublePoint3d;
begin
  with Result do
  begin
    X := ReadAttributeFloat(Node, Format('%sX', [AttributeName]), 0);
    Y := ReadAttributeFloat(Node, Format('%sY', [AttributeName]), 0);
    Z := ReadAttributeFloat(Node, Format('%sZ', [AttributeName]), 0);
  end;
end;

class function TFlaggedObject.ReadAttributeFloat(Node: TDOMNode; const AttributeName: String; ADefault: Double): Double;
begin
  Result := StrToFloatDef(ReadAttributeString(Node, AttributeName), ADefault);
end;

class function TFlaggedObject.ReadAttributeInt64(Node: TDOMNode; const AttributeName: String; ADefault: Int64): Int64;
begin
  Result := StrToInt64Def(ReadAttributeString(Node, AttributeName), ADefault);
end;

class function TFlaggedObject.ReadAttributeInteger(Node: TDOMNode; const AttributeName: String; ADefault: Integer): Integer;
begin
  Result := StrToIntDef(ReadAttributeString(Node, AttributeName), ADefault);
end;

class function TFlaggedObject.ReadAttributePoint(Node: TDOMNode; const AttributeName: String): TPoint;
begin
  with Result do
  begin
    X := ReadAttributeInteger(Node, Format('%sX', [AttributeName]), 0);
    Y := ReadAttributeInteger(Node, Format('%sY', [AttributeName]), 0);
  end;
end;

class function TFlaggedObject.ReadAttributeString(Node: TDOMNode; const AttributeName: String): String;
var
  Item: TDOMNode;
begin
  Item := Node.Attributes.GetNamedItem(AttributeName);
  if Assigned(Item) then
  begin
    Result := Item.NodeValue;
  end else
  begin
    Result := '';
  end;
end;

class function TFlaggedObject.NoYes(B: Boolean; PadsCount: Integer): String;
begin
  Result := YesNo(not B, PadsCount);
end;

function TFlaggedObject.NoYes(F: Int64; PadsCount: Integer): String;
begin
  Result := YesNo(not GetStateOr(F), PadsCount);
end;

function TFlaggedObject.OddOrEven: String;
begin
  Result := IfThen(IsFirst, 'не', '');
end;

class function TFlaggedObject.PaddedString(const S: String; PadsCount: Integer): String;
begin
  if PadsCount > 0 then
  begin
    Result := UTF8PadLeft(S, PadsCount);
  end else
  begin
    if PadsCount < 0 then
    begin
      Result := UTF8PadRight(S, -PadsCount);
    end else
    begin
      Result := S;
    end;
  end;
end;

procedure TFlaggedObject.Run;
begin
end;

function TFlaggedObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := XML.CreateElement(ClassCaptionForXML);
  Node.AppendChild(Result);
  WriteAttributeInteger(Result, 'ID', ID);
  WriteAttributeHex(Result, 'Flags', Flags);
end;

procedure TFlaggedObject.Select;
begin
end;

function TFlaggedObject.Selected: Boolean;
begin
  Result := False;
end;

procedure TFlaggedObject.SetState(F: Int64);
begin
  fFlags := fFlags or F;
end;

function TFlaggedObject.SpriteForList(const V: Integer): TSimstraBitmap;
begin
  Result := nil;
end;

function TFlaggedObject.SpriteOffsetForList(const V: Integer): TPoint;
begin
  Result := TPoint.Zero;
end;

procedure TFlaggedObject.StartGame;
begin
end;

function TFlaggedObject.StringForList(const V: Integer; O: TFlaggedObject): String;
begin
  Result := '';
end;

function TFlaggedObject.SwapPrivate(N: SmallInt): SmallInt;
begin
  Result := N;
end;

function TFlaggedObject.UpdateState(FClear, FSet: Int64): Boolean;
var
  OldFlags: Int64;
begin
  OldFlags := Flags;
  ClearState(FClear);
  SetState(FSet);
  Result := (Flags <> OldFlags);
end;

function TFlaggedObject.VisibleOnCanvas: Boolean;
begin
  Result := True;
end;

class procedure TFlaggedObject.WriteAttributeColor(Node: TDOMElement; const AttributeName: string; AttributeValue: TColor);
begin
  WriteAttributeString(Node, AttributeName, Format('$%.8x', [AttributeValue]));
end;

class procedure TFlaggedObject.WriteAttributeDoublePoint(Node: TDOMElement; const AttributeName: string; AttributeValue: TDoublePoint);
begin
  with AttributeValue do
  begin
    WriteAttributeFloat(Node, Format('%sX', [AttributeName]), X);
    WriteAttributeFloat(Node, Format('%sY', [AttributeName]), Y);
  end;
end;

class procedure TFlaggedObject.WriteAttributeDoublePoint3d(Node: TDOMElement; const AttributeName: string; AttributeValue: TDoublePoint3d);
begin
  with AttributeValue do
  begin
    WriteAttributeFloat(Node, Format('%sX', [AttributeName]), X);
    WriteAttributeFloat(Node, Format('%sY', [AttributeName]), Y);
    WriteAttributeFloat(Node, Format('%sZ', [AttributeName]), Z);
  end;
end;

class procedure TFlaggedObject.WriteAttributeFloat(Node: TDOMElement; const AttributeName: string; AttributeValue: Double);
begin
  WriteAttributeString(Node, AttributeName, Format('%.14f', [AttributeValue]));
end;

class procedure TFlaggedObject.WriteAttributeHex(Node: TDOMElement; const AttributeName: string; AttributeValue: Int64);
begin
  WriteAttributeString(Node, AttributeName, Format('$%.16x', [AttributeValue]));
end;

class procedure TFlaggedObject.WriteAttributeInt64(Node: TDOMElement; const AttributeName: string; AttributeValue: Int64);
begin
  WriteAttributeString(Node, AttributeName, Format('%d', [AttributeValue]));
end;

class procedure TFlaggedObject.WriteAttributeInteger(Node: TDOMElement; const AttributeName: string; AttributeValue: Integer);
begin
  WriteAttributeString(Node, AttributeName, Format('%d', [AttributeValue]));
end;

class procedure TFlaggedObject.WriteAttributePoint(Node: TDOMElement; const AttributeName: string; AttributeValue: TPoint);
begin
  with AttributeValue do
  begin
    WriteAttributeInteger(Node, Format('%sX', [AttributeName]), X);
    WriteAttributeInteger(Node, Format('%sY', [AttributeName]), Y);
  end;
end;

class procedure TFlaggedObject.WriteAttributeString(Node: TDOMElement; const AttributeName, AttributeValue: String);
begin
  Node.SetAttribute(AttributeName, AttributeValue);
end;

class function TFlaggedObject.YesNo(B: Boolean; PadsCount: Integer): String;
begin
  Result := PaddedString(IfThen(B, 'Есть', 'Нет'), PadsCount);
end;

function TFlaggedObject.YesNo(F: Int64; PadsCount: Integer): String;
begin
  Result := YesNo(GetStateOr(F), PadsCount);
end;

{ TFlaggedObjectList }

constructor TFlaggedObjectList.Create(O: TFlaggedObject);
begin
  Inherited Create(O);
  fObjectList := TStringList.Create;
  ObjectList.OwnsObjects := True;
  fSelectedItem := -1;
end;

function TFlaggedObjectList.AddFlaggedObject(AObject: TFlaggedObject; IDNeeded: Boolean): Integer;
begin
  with ObjectList do
  begin
    if OwnsObjects and IDNeeded then
    begin
      AObject.ID := Count;
    end;
    Result := AddObject(IntToStr(AObject.ID), AObject);
  end;
end;

procedure TFlaggedObjectList.AddID(const S: String);
var
  I, N: Integer;
begin
  N := ObjectList.AddObject(S, nil);
  I := StrToInt(S);
  if I > -1 then
  begin
    if I < ItemsFlaggedObjectList.Count then
    begin
      ObjectList.Objects[N] := ItemsFlaggedObjectList[I];
    end else
    begin
      ClassRegister.AddPreloadedID(Self, N, ItemsFlaggedObjectList);
    end;
  end;
end;

procedure TFlaggedObjectList.AfterGameLoading;
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].AfterGameLoading;
  end;
end;

procedure TFlaggedObjectList.AfterListLoading;
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].AfterListLoading;
  end;
end;

procedure TFlaggedObjectList.AllIfThenState(B: Boolean; F: Int64);
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].IfThenState(B, F);
  end;
end;

function TFlaggedObjectList.AllInState(F: Int64): Boolean;
begin
  Result := (StatesOnCount(F) = Count);
end;

function TFlaggedObjectList.AllNotInState(F: Int64): Boolean;
begin
  Result := (StatesOnCount(F) = 0);
end;

procedure TFlaggedObjectList.AssignItemsFlaggedObjectList(List: TFlaggedObjectList);
begin
  if IsEmpty then
  begin
    ObjectList.OwnsObjects := False;
    fItemsFlaggedObjectList := List;
  end else
  begin
    raise EObjectListOwnObjectsError.CreateFmt(EObjectListOwnObjectsErrorText, [ClassName]);
  end;
end;

function TFlaggedObjectList.CheckAll(List: TStrings; const S2: String): Integer;
var
  I: Integer;
  S: String = '';
begin
  Result := 0;
  if IsEmpty then
  begin
    List.Add('Список пуст!');
  end else
  begin
    for I := 0 to Pred(Count) do
    begin
      Items[I].CheckIt(S);
      if S <> '' then
      begin
        List.Add(Format('%s %d: %s', [Items[I].AddPosition(S2), I, S]));
        Inc(Result);
      end;
    end;
  end;
end;

procedure TFlaggedObjectList.CheckIt(var S: String);
var
  I: Integer;
begin
  inherited CheckIt(S);
  for I := 0 to Pred(Count) do
  begin
    Items[I].CheckIt(S);
    if S <> '' then
    begin
      S := Format('%s[%d]: %s', [Items[I].ClassName, I, S]);
      Exit;
    end;
  end;
end;

function TFlaggedObjectList.CheckRange(N: SmallInt; CheckMinusOne: Boolean; const ParameterName: String; var S: String): Boolean;
begin
  if S = '' then
  begin
    if N < 0 then
    begin
      if CheckMinusOne then
      begin
        S := Format('%s = %d', [ParameterName, N]);
      end;
    end else
    begin
      if N >= Count then
      begin
        S := Format('%s вне диапазона', [ParameterName]);
      end;
    end;
  end;
  Result := (S = '');
end;

procedure TFlaggedObjectList.Clear;
begin
  ObjectList.Clear;
end;

procedure TFlaggedObjectList.DeleteFlaggedObject(AObject: TFlaggedObject);
begin
  with ObjectList do
  begin
    Delete(IndexOfObject(AObject));
  end;
end;

procedure TFlaggedObjectList.DeselectItem;
begin
  if HasSelectedItem then
  begin
    SelectedItem.DeSelect;
    fSelectedItem := -1;
  end;
end;

destructor TFlaggedObjectList.Destroy;
begin
  FreeAndNil(fObjectList);
  inherited Destroy;
end;

procedure TFlaggedObjectList.DrawAll(SimstraBitmap, AuraBitmap: TSimstraBitmap);
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].DrawToSimstraBitmap(SimstraBitmap, AuraBitmap);
  end;
end;

procedure TFlaggedObjectList.DrawAll(SimstraBitmap: TSimstraBitmap);
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].DrawToSimstraBitmap(SimstraBitmap);
  end;
end;

procedure TFlaggedObjectList.DrawAll(C: TCanvas);
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].DrawToCanvas(C);
  end;
end;

procedure TFlaggedObjectList.Enumerate;
var
  I: Integer;
begin
  if OwnsObjects then
  begin
    for I := 0 to Pred(Count) do
    begin
      Items[I].ID := I;
    end;
  end else
  begin
    raise EInvalidListEnumerate.CreateFmt(EInvalidListEnumerateText, [ClassName]);
  end;
end;

procedure TFlaggedObjectList.FillObjectsList(List: TStrings; V: Integer; O: TFlaggedObject);
const
  ItemListHeaderCount = 20; // 1 символ в списке = 10 px. Для 101 символов ширина списка 1016 px. Ширину в символах делать по модулю 8
  ItemListHeaderArray: array [0 .. ItemListHeaderCount] of ItemListHeader = (
    // ID = 0 // TTerritory // Список вводных в главном окне
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 1 // TStartingPoint // Список точек входа в симуляцию в главном окне
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 2 // TStationYardTab // Список вкладок станций в окне "Карта участка"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 3 // TPowerPanel // Список панелей питания в окне "Панели питания"
    (EmptyListString: '';
    HeaderString: '   ID Наименование                                 Фидер 1  Фидер 2  Фидер 3  Батарея  Резерв';
    HeaderLength: 105),
    // ID = 4 // TYard // Список прилегающих перегонов в окне "Прилегающие перегоны"
    (EmptyListString: '';
    HeaderString: 'Перегон                                       Число путей     Длина';
    HeaderLength: 101),
    // ID = 5 // TTimeTableLine // Список путей прилегающих перегонов в окне "Прилегающие перегоны"
    (EmptyListString: '';
    HeaderString: 'Путь Оснащение';
    HeaderLength: 101),
    // ID = 6 // TSection // Список секций маршрутов в окне "Секции маршрутов"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 7 // TSignalDevice // Список светолфоров в окне "Светофоры"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 8 // TSeal // Список пломб в окне "Ведомость пломб"
    (EmptyListString: '';
    HeaderString: 'Название кнопки                                                       Последнее действие';
    HeaderLength: 101),
    // ID = 9 // TTrack // Список путей в окне "Ведомость парков и путей"
    (EmptyListString: '';
    HeaderString: 'Парк   Путь Длина Назначение                               От           До    РЦ    КС  АЛСН  Примечания';
    HeaderLength: 117),
    // ID = 10 // TProfileElement // Список элементов продольного профиля в окне "Ведомость парков и путей"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 11 // TSwitch // Список стрелок в окне "Стрелки"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 12 // TPlatformItem // Список пассажирских и грузовых устройств в окне "Пассажирские и грузовые устройства"
    (EmptyListString: '';
    HeaderString: 'Путь Длина Устройства                                 Расположение';
    HeaderLength: 97),
    // ID = 13 // TCrossing // Список переездов в окне "Переезды"
    (EmptyListString: ''; HeaderString: ''; HeaderLength: 0),
    // ID = 14 // TTokenItem // Список жезлов и ключей-жезлов в окне "Жезлы и ключи-жезлы"
    (EmptyListString: 'Нет изъятых жезлов или ключей-жезлов';
    HeaderString: 'Изъятые из аппарата жезлы и ключи-жезлы';
    HeaderLength: 105),
    // ID = 15 // TFlankProtection // Список негабаритных стыков в окне "Негабаритные стыки"
    (EmptyListString: 'Негабаритных стыков на станции нет';
    HeaderString: 'Для стрелки     Секция  Условия снятия негабаритности';
    HeaderLength: 61),
    // ID = 16 // TTimingDevice // Список стрелок с автовозвратом в окне "Стрелки с автовозвратом"
    (EmptyListString: 'Стрелок, оборудованных автовозвратом, нет';
    HeaderString: 'Стрелка          Время';
    HeaderLength: 45),
    // ID = 17 // TRelay // Список стрелок с усиленным замыканием в окне "Усиленное замыкание стрелок"
    (EmptyListString: 'Стрелок с усиленным замыканием нет';
    HeaderString: 'Стрелка     Условие замыкания';
    HeaderLength: 61),
    // ID = 18 // TDangerousGroup // Список классов опасности грузов в окне "Классы опасности"
    (EmptyListString: '';
    HeaderString: 'Знак Класс опасности груза';
    HeaderLength: 69),
    // ID = 19 // TCargoGroup2 // Список тарифных групп грузов в окне "Тарифные группы"
    (EmptyListString: '';
    HeaderString: 'Код Наименование тарифной группы грузов';
    HeaderLength: 117),
    // ID = 20 // TCargoGroup3 // Список позиций в тарифных группах грузов в окне "Позиции тарифных групп"
    (EmptyListString: '';
    HeaderString: 'Код Шифр Наименование позиции';
    HeaderLength: 109)
  );
var
  A: TStringList;
  I: Integer;
begin
  if V > ItemListHeaderCount then
  begin
    raise EInvalidListID.CreateFmt(EInvalidListIDText, [V]);
  end else
  begin
    A := TStringList.Create;
    A.UseLocale := False;
    for I := IfThen(ListLimit = 0, 0, Max(0, Count - ListLimit)) to Pred(Count) do
    begin
      Items[I].AddToList(A, V, O);
    end;
    SortList(A, V, O);
    with List do
    begin
      BeginUpdate;
      Assign(A);
      if (ListLimit > 0) and (Self.Count > ListLimit) then
      begin
        List.Insert(0, Format('Последние %d записей: ', [ListLimit]));
      end;
      if Count = 0 then
      begin
        if ItemListHeaderArray[V].EmptyListString <> '' then
        begin
          Add(ItemListHeaderArray[V].EmptyListString);
        end;
      end else
      begin
        if ItemListHeaderArray[V].HeaderLength > 0 then
        begin
          Insert(0, UTF8StringOfChar(TMLongDash, ItemListHeaderArray[V].HeaderLength));
          Insert(0, ItemListHeaderArray[V].HeaderString);
        end;
      end;
      EndUpdate;
    end;
    FreeAndNil(A);
  end;
end;

function TFlaggedObjectList.GetCount: Integer;
begin
  Result := ObjectList.Count;
end;

function TFlaggedObjectList.GetFirst: TFlaggedObject;
begin
  Result := Items[0];
end;

function TFlaggedObjectList.GetItems(N: Integer): TFlaggedObject;
begin
  if InRange(N, 0, Pred(Count)) then
  begin
    Result := ObjectList.Objects[N] as TFlaggedObject;
  end else
  begin
    raise EInvalidArrayIndex.CreateFmt(EInvalidArrayIndexText, [ClassName, N]);
  end;
end;

function TFlaggedObjectList.GetLast: TFlaggedObject;
begin
  Result := Items[Pred(Count)];
end;

function TFlaggedObjectList.GetOwnsObjects: Boolean;
begin
  Result := ObjectList.OwnsObjects;
end;

function TFlaggedObjectList.GetPreLast: TFlaggedObject;
begin
  Result := Items[Pred(Pred(Count))];
end;

function TFlaggedObjectList.GetRandomItem: TFlaggedObject;
begin
  Result := Items[RandomItemID];
end;

function TFlaggedObjectList.GetSelectedItem: TFlaggedObject;
begin
  Result := Items[fSelectedItem];
end;

function TFlaggedObjectList.HasSelectedItem: Boolean;
begin
  Result := (fSelectedItem > -1);
end;

function TFlaggedObjectList.IsEmpty: Boolean;
begin
  Result := (Count = 0);
end;

function TFlaggedObjectList.IsIdentical(List: TFlaggedObjectList): Boolean;
var
  I: Integer;
begin
  Result := (Count <> List.Count);
  if not Result then
  begin
    for I := Pred(Count) downto 0 do
    begin
      if Items[I] <> List[I] then
      begin
        Exit;
      end;
    end;
  end;
  Result := True;
end;

function TFlaggedObjectList.IsPresent(F: TFlaggedObject): Boolean;
begin
  Result := (ObjectList.IndexOfObject(F) > -1);
end;

class function TFlaggedObjectList.ListLimit: Integer;
begin
  Result := 0;
end;

procedure TFlaggedObjectList.LoadFromXML(Node: TDOMNode);
var
  I: Integer;
  F: TFlaggedObject;
  S: String;
  B: Boolean;
begin
  inherited LoadFromXML(Node);
  B := OwnsObjects;
  with Node.ChildNodes do
  begin
    for I := 0 to Pred(Count) do
    begin
      if B then
      begin
        F := ClassRegister.CreateObject(Item[I], OwnerForItems);
        if not RandomIDPermitted then
        begin
          with F do
          begin
            If ID <> I then
            begin
              S := Format('%s.ID <> I ( %d <> %d )', [ClassName, ID, I]);
              if HasOwner then
              begin
                S := Format('%s (Owner.ID = %d)', [S, Owner.ID]);
              end;
              ShowMessage(S);
            end;
          end;
        end;
        ObjectList.AddObject(IntToStr(F.ID), F);
      end else
      begin
        AddID(ReadAttributeString(Item[I], 'ID'));
      end;
    end;
    I := NeededItemsCount;
    if I > 0 then
    begin
      if Count <> I then
      begin
        raise EInvalidArrayCapacity.CreateFmt(EInvalidArrayCapacityText, [Self.ClassName, Count, I]);
      end;
    end else
    begin
      if (I < 0) and (Count > Abs(I)) then
      begin
        raise EInvalidArrayLimit.CreateFmt(EInvalidArrayLimitText, [Self.ClassName, Count, Abs(I)]);
      end
    end;
  end;
  if B then
  begin
    AfterListLoading;
  end;
end;

class function TFlaggedObjectList.NeededItemsCount: Integer;
begin
  Result := 0; // Положительные - точное соответствие, отрицательные - не более модуля
end;

function TFlaggedObjectList.OwnerForItems: TFlaggedObject;
begin
  Result := Self;
end;

class function TFlaggedObjectList.RandomIDPermitted: Boolean;
begin
  Result := False;
end;

function TFlaggedObjectList.RandomItemID: Integer;
begin
  Result := Random(Count);
end;

procedure TFlaggedObjectList.ReverseList;
var
  I: Integer;
begin
  for I := 0 to (Count shr 1) - 1 do
  begin
    ObjectList.Exchange(I, Pred(Count) - I);
  end;
  Enumerate;
end;

procedure TFlaggedObjectList.Run;
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    Items[I].Run;
  end;
end;

function TFlaggedObjectList.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
var
  I: Integer;
  DOMElement: TDomElement;
begin
  Result := inherited SaveToXML(XML, Node);
  for I := 0 to Pred(Count) do
  begin
    if ObjectList.OwnsObjects then
    begin
      Items[I].SaveToXML(XML, Result);
    end else
    begin
      DOMElement := XML.CreateElement(Items[I].ClassCaptionForXML);
      Result.AppendChild(DOMElement);
      WriteAttributeString(DOMElement, 'ID', ObjectList.Strings[I]);
    end;
  end;
end;

procedure TFlaggedObjectList.SelectItem(F: TFlaggedObject);
var
  N: Integer;
begin
  if Assigned(F) then
  begin
    N := ObjectList.IndexOfObject(F);
    if N < 0 then
    begin
      raise EInvalidArrayIndex.CreateFmt(EInvalidArrayIndexText, [ClassName, N]);
    end else
    begin
      if not HasSelectedItem or (SelectedItem <> F) then
      begin
        DeSelectItem;
        fSelectedItem := N;
        SelectedItem.Select;
      end;
    end;
  end;
end;

procedure TFlaggedObjectList.SortList(List: TStringList; const V: Integer; O: TFlaggedObject);
begin
  List.CustomSort(@FlaggedObjectCaptionCompare);
end;

procedure TFlaggedObjectList.StartGame;
var
  I: Integer;
begin
  inherited StartGame;
  for I := 0 to Pred(Count) do
  begin
    Items[I].StartGame;
  end;
end;

function TFlaggedObjectList.StatesOffCount(F: Int64): Integer;
begin
  Result := Count - StatesOnCount(F);
end;

function TFlaggedObjectList.StatesOnCount(F: Int64): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Pred(Count) do
  begin
    if Items[I].GetStateOr(F) then
    begin
      Inc(Result);
    end;
  end;
end;

{ TSporadicObjectList }

function TSporadicObjectList.AddFlaggedObject(AObject: TFlaggedObject; IDNeeded: Boolean): Integer;
begin
  inherited AddFlaggedObject(AObject, False);
  Result := NextID;
  if IDNeeded then
  begin
    AObject.ID := Result;
    Inc(fNextID);
  end;
end;

function TSporadicObjectList.GetSporadicItems(N: Integer): TFlaggedObject;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Pred(Count) do
  begin
    if Items[I].ID = N then
    begin
      Result := Items[I];
      Exit;
    end;
  end;
end;

procedure TSporadicObjectList.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fNextID := ReadAttributeInteger(Node, 'NextID');
end;

class function TSporadicObjectList.RandomIDPermitted: Boolean;
begin
  Result := True;
end;

function TSporadicObjectList.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'NextID', fNextID);
end;

{ TIDList }

destructor TIDList.Destroy;
begin
  SetLength(fItems, 0);
  inherited Destroy;
end;

procedure TIDList.FronExternal(C: TColorDynArray);
begin
  fItems := Copy(C);
end;

function TIDList.GetCount: Integer;
begin
  Result := Length(fItems);
end;

function TIDList.GetItems(N: Integer): TColor;
begin
  Result := fItems[N];
end;

class function TIDList.ItemName: String;
begin
  Result := 'Object';
end;

procedure TIDList.LoadFromXML(Node: TDOMNode);
var
  I: Integer;
begin
  inherited LoadFromXML(Node);
  with Node do
  begin
    SetLength(fItems, ChildNodes.Count);
    for I := 0 to Pred(ChildNodes.Count) do
    begin
      fItems[I] := ReadAttributeInteger(ChildNodes[I], 'ID');
    end;
  end;
end;

function TIDList.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
var
  I: Integer;
  DOMElement: TDomElement;
begin
  Result := inherited SaveToXML(XML, Node);
  for I := 0 to Pred(Count) do
  begin
    DOMElement := XML.CreateElement(ItemName);
    Result.AppendChild(DOMElement);
    WriteElement(DOMElement, Items[I]);
  end;
end;

procedure TIDList.ToExternal(var C: TColorDynArray);
begin
  C := Copy(fItems);
end;

class procedure TIDList.WriteElement(DOMElement: TDomElement; I: Integer);
begin
  WriteAttributeInteger(DOMElement, 'ID', I);
end;

{ TColorList }

function TColorList.BGRAPixel(N: Integer): TBGRAPixel;
begin
  Result.FromColor(Items[N]);
end;

function TColorList.GetItems(N: Integer): TColor;
begin
  Result := inherited Items[N];
end;

class function TColorList.ItemName: String;
begin
  Result := 'Color';
end;

class procedure TColorList.WriteElement(DOMElement: TDomElement; I: Integer);
begin
  WriteAttributeColor(DOMElement, 'ID', I);
end;

{ TNamedObject }

procedure TNamedObject.FillInfo(List: TStrings);
begin
  inherited FillInfo(List);
  List.Add(ObjectCaption);
end;

function TNamedObject.InvalidCaption(const S: String): String;
begin
  Result := '';
  if Caption <> S then
  begin
    Result := Format('Несоответствие имени: %s <> %s', [Caption, S]);
  end;
end;

procedure TNamedObject.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fCaption := ReadAttributeString(Node, 'Name');
end;

function TNamedObject.ObjectCaption: String;
begin
  Result := Caption;
end;

function TNamedObject.PaddedCaption(PadsCount: Integer): String;
begin
  Result := PaddedString(Caption, PadsCount);
end;

function TNamedObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'Name', fCaption);
end;

function TNamedObject.StringForList(const V: Integer; O: TFlaggedObject): String;
begin
  Result := Caption;
end;

{ TColoredObject }

procedure TColoredObject.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fTextColor := ReadAttributeInteger(Node, 'TextColor', clDefault);
end;

function TColoredObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeColor(Result, 'TextColor', fTextColor);
end;

{ TBlurredColor }

function TBlurredColor.BlurredColor: TColor;
begin
  Result := BasicColor;
  if Deviation > 0 then
  begin
    ShiftColor(Result, BlurR, BlurG, BlurB);
  end;
end;

function TBlurredColor.BlurredPixel: TBGRAPixel;
begin
  Result.FromColor(BlurredColor);
end;

procedure TBlurredColor.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fBasicColor := ReadAttributeInteger(Node, 'BasicColor', clDefault);
  fDeviation := ReadAttributeFloat(Node, 'Deviation');
  Refresh;
end;

procedure TBlurredColor.Refresh;
begin
  fBlurR := Round(RandG(0, Deviation));
  fBlurG := Round(RandG(0, Deviation));
  fBlurB := Round(RandG(0, Deviation));
end;

function TBlurredColor.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeColor(Result, 'BasicColor', fBasicColor);
  WriteAttributeFloat(Result, 'Deviation', fDeviation);
end;

class procedure TBlurredColor.ShiftColor(var C: TColor; R, G, B: Integer);
begin
  C := RGBToColor(Red(C) + R, Green(C) + G, Blue(C) + B);
end;

{ TBrickObject }

procedure TBrickObject.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fWidth := ReadAttributeInteger(Node, 'Width');
  fHeight := ReadAttributeInteger(Node, 'Height');
  fTextColor := ReadAttributeInteger(Node, 'TextColor', clDefault);
end;

function TBrickObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'Width', fWidth);
  WriteAttributeInteger(Result, 'Height', fHeight);
  WriteAttributeColor(Result, 'TextColor', fTextColor);
end;

{ TPointedObject }

function TPointedObject.AddPosition(const S: String): String;
begin
  Result := Format('%s %s', [S, PositionText]);
end;

procedure TPointedObject.CheckIt(var S: String);
begin
  inherited CheckIt(S);
  If S = '' then
  begin
    CheckRange(S);
  end;
end;

procedure TPointedObject.CheckRange(var S: String);
var
  P: TPoint;
begin
  P := Range;
  if (P <> TPoint.Zero) and not InRect(Position.X, Position.Y, P.X, P.Y) then
  begin
    S := Format('%s не попадает в %s', [PositionText, PositionText(P)]);
  end;
end;

function TPointedObject.GetPosition: TPoint;
begin
  Result := fPosition;
end;

procedure TPointedObject.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fPosition := ReadAttributePoint(Node, '');
end;

procedure TPointedObject.MoveRel(Rel: TPoint);
begin
  fPosition.Add(Rel);
end;

procedure TPointedObject.MoveTo(NewPos: TPoint);
begin
  fPosition := NewPos;
end;

class function TPointedObject.PositionText(P: TPoint): String;
begin
  with P do
  begin
    Result := Format('[%d:%d]', [X, Y]);
  end;
end;

function TPointedObject.PositionText: String;
begin
  Result := PositionText(Position);
end;

function TPointedObject.Range: TPoint;
begin
  Result := Result.Zero;
end;

function TPointedObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXml(XML, Node);
  WriteAttributePoint(Result, '', fPosition);
end;

{ TAlgorithmObject }

procedure TAlgorithmObject.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fAlgorithm := ReadAttributeInteger(Node, 'Algorithm');
end;

function TAlgorithmObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'Algorithm', fAlgorithm);
end;

{ TDoublePointedObject }

procedure TDoublePointedObject.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fCoordinate := ReadAttributeDoublePoint(Node, '');
end;

function TDoublePointedObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeDoublePoint(Result, '', fCoordinate);
end;

{ TDoublePointed3dObject }

procedure TDoublePointed3dObject.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fCoordinate := ReadAttributeDoublePoint3d(Node, '');
end;

function TDoublePointed3dObject.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeDoublePoint3d(Result, '', fCoordinate);
end;

{ TObjectWithSwitchState }

procedure TObjectWithSwitchState.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
  fNeededState := TSwitchStates(ReadAttributeInteger(Node, 'NeededState', 0));
end;

class function TObjectWithSwitchState.OppositeState(Ss: TSwitchStates): TSwitchStates;
begin
  case Ss of
  ssPlus:
    begin
      Result := ssMinus;
    end;
  ssMinus:
    begin
      Result := ssPlus;
    end;
  else
    begin
      Result := ssNothing;
    end;
  end;
end;

function TObjectWithSwitchState.OppositeState: TSwitchStates;
begin
  Result := OppositeState(NeededState);
end;

function TObjectWithSwitchState.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'NeededState', Ord(fNeededState));
end;

class function TObjectWithSwitchState.StateSign(Ss: TSwitchStates): String;
begin
  Result := StateSignText[Ord(Ss)];
end;

function TObjectWithSwitchState.StateSign: String;
begin
  Result := StateSign(NeededState);
end;

class procedure TObjectWithSwitchState.StateText(List: TStrings; Ss: TSwitchStates; const S: String);
begin
  List.Add(Format('%s%s', [PaddedString(S, -48), PaddedString(StateTextText[Ord(Ss)], 11)]));
end;

{ TObjectOnMonitor }

function TObjectOnMonitor.HasMonitorNum: Boolean;
begin
  Result := (fMonitorNum > -1);
end;

procedure TObjectOnMonitor.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fMonitorNum := ReadAttributeInteger(Node, 'MonitorNum', -1);
end;

function TObjectOnMonitor.Monitor(StartedOnMonitor: Integer): TMonitor;
var
  M: Integer;
begin
  M := StartedOnMonitor;
  if Screen.MonitorCount > 1 then
  begin
    if HasMonitorNum then
    begin
      M := IfThen(MonitorNum <= Screen.MonitorCount, MonitorNum, StartedOnMonitor);
    end else
    begin
      if AnotherMonitorPermitted then
      begin
        M := IfThen(StartedOnMonitor = 0, 1, 0);
      end;
    end;
  end;
  Result := Screen.Monitors[M];
end;

function TObjectOnMonitor.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'MonitorNum', fMonitorNum);
end;

{ TSimstraBitmap }

procedure TSimstraBitmap.Brick(Rect: TRect; C: TColor; BrickIntensity: TBrickIntensity);
begin
  with Rect do
  begin
    SetPixel(Left, Top, ShiftLightnessViaHSL(C, BrickIntensity.TopLeftCorner));
    SetPixel(Pred(Right), Top, ShiftLightnessViaHSL(C, BrickIntensity.TopRightAndBottomLeftCorner));
    SetPixel(Left, Pred(Bottom), ShiftLightnessViaHSL(C, BrickIntensity.TopRightAndBottomLeftCorner));
    SetPixel(Pred(Right), Pred(Bottom), ShiftLightnessViaHSL(C, BrickIntensity.BottomRightCorner));
    FastBlendHorizLine(Succ(Left), Top, Pred(Pred(Right)), ShiftLightnessViaHSL(C, BrickIntensity.TopLeftEdge));
    FastBlendVertLine(Left, Succ(Top), Pred(Pred(Bottom)), ShiftLightnessViaHSL(C, BrickIntensity.TopLeftEdge));
    FastBlendVertLine(Pred(Right), Succ(Top), Pred(Pred(Bottom)), ShiftLightnessViaHSL(C, BrickIntensity.BottomRightEdge));
    FastBlendHorizLine(Succ(Left), Pred(Bottom), Pred(Pred(Right)), ShiftLightnessViaHSL(C, BrickIntensity.BottomRightEdge));
    FillRect(Succ(Left), Succ(Top), Pred(Right), Pred(Bottom), C);
  end;
end;

procedure TSimstraBitmap.DrawPixelDot(X, Y: Integer; C: TColor);
begin
  FillMask(X, Y, SpriteConfig.PixelDotSprite, ColorToBGRA(C), dmLinearBlend);
end;

procedure TSimstraBitmap.DrawPixelText(X, Y: Integer; Alignment: TAlignment; const S: String; C: TColor);
var
  I, J, W, Xx, Yy: Integer;
  S1: String;
  B: Byte;
begin
  case Alignment of
  taRightJustify:
    begin
      Xx := Succ(X) - LengthOfPixelText(S);
    end;
  taCenter:
    begin
      Xx := X - (LengthOfPixelText(S) shr 1);
    end;
  else
    begin
      Xx := X;
    end;
  end;
  for I := 1 to UTF8Length(S) do
  begin
    S1 := UTF8Copy(S, I, 1);
    W := PixelCharWidth(S1);
    for J := 0 to Pred(W) do
    begin
      B := Matrix[CharacterPos[PixelFontPos(S1)] + J];
      Yy := Y + 5;
      while B > 0 do
      begin
        if Odd(B) then
        begin
          SetPixel(Xx + J, Yy, C);
        end;
        B := B shr 1;
        Dec(Yy);
      end;
    end;
    Inc(Xx, Succ(W));
  end;
end;

procedure TSimstraBitmap.FillMaskOnCenter(X, Y: Integer; Mask: TCustomUniversalBitmap; const BGRAPixel: TBGRAPixel; DrawMode: TDrawMode);
begin
  FillMask(X - (Succ(Mask.Width) shr 1), Y - (Succ(Mask.Height) shr 1), Mask, BGRAPixel, DrawMode);
end;

procedure TSimstraBitmap.InplaceAlphaFromBlack;
begin
  TBGRAFilterScannerAlphaFromBlack.ComputeFilterInplace(Self, Rect(0, 0, Width, Height), False);
end;

procedure TSimstraBitmap.InplaceSpottyBlurred;
begin
  TBGRAFilterScannerSpottyBlurred.ComputeFilterInplace(Self, Rect(0, 0, Width, Height), False);
end;

class function TSimstraBitmap.LengthOfPixelText(const S: String): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 1 to UTF8Length(S) do
  begin
    Inc(Result, Succ(PixelCharWidth(UTF8Copy(S, I, 1))));
  end;
end;

class function TSimstraBitmap.PixelCharWidth(const S: String): Integer;
begin
  Result := PixelFontPos(S);
  Result := CharacterPos[Succ(Result)] - CharacterPos[Result];
end;

class function TSimstraBitmap.PixelFontPos(const S: String): Integer;
begin
  Result := UTF8Pos(S, LegalCharacters);
  if Result = 0 then
  begin
    raise EInvalidPixelFontSymbol.CreateFmt(EInvalidPixelFontSymbolText, [S]);
  end;
end;

procedure TSimstraBitmap.PutImageOnCenter(X, Y: Integer; SimstraBitmap: TSimstraBitmap; DrawMode: TDrawMode);
begin
  PutImage(X - (Succ(SimstraBitmap.Width) shr 1), Y - (Succ(SimstraBitmap.Height) shr 1), SimstraBitmap, DrawMode);
end;

{ TSimstraBitmapList }

constructor TSimstraBitmapList.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  fSimstraBitmapList := TObjectList.Create;
end;

procedure TSimstraBitmapList.Add(SimstraBitmap: TSimstraBitmap);
begin
  SimstraBitmapList.Add(SimstraBitmap);
end;

procedure TSimstraBitmapList.CheckSpriteID(var S: String; AID: Integer);
begin
  if not InRange(AID, 0, Pred(ItemsCount)) then
  begin
    S := Format('Спрайт %d вне диапазона [0 .. %d]', [AID, Pred(ItemsCount)]);
  end;
end;

destructor TSimstraBitmapList.Destroy;
begin
  FreeAndNil(fSimstraBitmapList);
  inherited Destroy;
end;

function TSimstraBitmapList.GetItemsCount: Integer;
begin
  Result := SimstraBitmapList.Count;
end;

function TSimstraBitmapList.GetSimstraBitmap(N: Integer): TSimstraBitmap;
begin
  if InRange(N, 0, Pred(ItemsCount)) then
  begin
    if HasSimstraBitmap(N) then
    begin
      Result := SimstraBitmapList[N] as TSimstraBitmap;
    end else
    begin
      raise ESpriteNotLoaded.CreateFmt(ESpriteNotLoadedText, [N]);
    end;
  end else
  begin
    raise EInvalidSpriteIndex.CreateFmt(EInvalidSpriteIndexText, [N, Pred(ItemsCount)]);
  end;
end;

function TSimstraBitmapList.HasSimstraBitmap(Index: Integer): Boolean;
begin
  Result := Assigned(SimstraBitmapList[Index]);
end;

{ TBGRAFilterScannerSpottyBlurred }

class procedure TBGRAFilterScannerSpottyBlurred.ComputeFilterAt(ASource: PBGRAPixel; ADest: PBGRAPixel; ACount: integer; AGammaCorrection: boolean);
begin
  while ACount > 0 do
  begin
    Pult.Refresh;
    ADest^ := Pult.BlurredPixel;
    Inc(ADest);
    Dec(ACount);
  end;
end;

{ TBGRAFilterScannerAlphaFromBlack }

class procedure TBGRAFilterScannerAlphaFromBlack.ComputeFilterAt(ASource: PBGRAPixel; ADest: PBGRAPixel; ACount: integer; AGammaCorrection: boolean);
begin
  while ACount > 0 do
  begin
    if ADest^.ToColor = clBlack then
    begin
      ADest^ := BGRAPixelTransparent;
    end;
    Inc(ADest);
    Dec(ACount);
  end;
end;

{ TDateList }

destructor TDateList.Destroy;
begin
  SetLength(fMonthStrings, 0);
  inherited Destroy;
end;

function TDateList.GetMonthStrings(N: Integer): TMonthString;
begin
  Result := fMonthStrings[N];
end;

function TDateList.GetMonthStringsCount: Integer;
begin
  Result := Length(fMonthStrings);
end;

procedure TDateList.LoadFromXML(Node: TDOMNode);
begin
  inherited LoadFromXML(Node);
//  LoadMonths(Node.NodeByName('Months'));
end;

{procedure TDateList.LoadMonths(Node: TXmlNode);
var
  I: Integer;
begin
  with Node do
  begin
    SetLength(fMonthStrings, NodeCount);
    for I := 0 to NodeCount - 1 do
    begin
      with fMonthStrings[I], Nodes[I] do
      begin
        Month1st := ReadAttributeInteger('Month1st');
        Dates := ReadAttributeString('Dates');
      end;
    end;
  end;
end; }

function TDateList.RideOn(Date: TDateTime): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to Pred(MonthStringsCount) do
  begin
    with MonthStrings[I] do
    begin
      Result := (MonthOf(Month1st) = MonthOf(Date)) and (Dates[DayOf(Date)] = 'х');
      if Result then
      begin
        Break;
      end;
    end;
  end;
end;

{procedure TDateList.SaveMonths(Node: TXmlNode);
var
  I: Integer;
begin
  for I := 0 to MonthStringsCount - 1 do
  begin
    with MonthStrings[I], Node.NodeNew('MonthString') do
    begin
      WriteAttributeInteger('Month1st', Month1st);
      WriteAttributeString('Dates', Dates);
    end;
  end;
end; }

function TDateList.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
//  SaveMonths(Node.NodeNew('Months'));
end;

initialization;

begin
  ClassRegister := TClassRegister.Create;
end;

finalization;

begin
  ClassRegister.Free;
end;

end.
