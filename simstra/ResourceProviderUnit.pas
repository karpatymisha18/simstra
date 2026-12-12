////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль поставщика графических и звуковых ресурсов.                        //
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

unit ResourceProviderUnit;

interface

uses
  Types, Classes, SysUtils, laz2_DOM, ctypes, BGRABitmapTypes, Logic, BasicObjectsUnit;

const
(* "no distance model" or "no buffer" *)
  AL_NONE                           = 0;

(* Boolean False. *)
  AL_FALSE                          = 0;

(** Boolean True. *)
  AL_TRUE                           = 1;

(** Indicate Source has relative coordinates. *)
  AL_SOURCE_RELATIVE                = $202;

(**
 * Directional source, inner cone angle, in degrees.
 * Range:    [0-360]
 * Default:  360
 *)
  AL_CONE_INNER_ANGLE               = $1001;

(**
 * Directional source, outer cone angle, in degrees.
 * Range:    [0-360]
 * Default:  360
 *)
  AL_CONE_OUTER_ANGLE               = $1002;

(**
 * Specify the pitch to be applied, either at source,
 *  or on mixer results, at listener.
 * Range:   [0.5-2.0]
 * Default: 1.0
 *)
  AL_PITCH                          = $1003;

(**
 * Specify the current location in three dimensional space.
 * OpenAL, like OpenGL, uses a right handed coordinate system,
 *  where in a frontal default view X (thumb) points right,
 *  Y points up (index finger), and Z points towards the
 *  viewer/camera (middle finger).
 * To switch from a left handed coordinate system, flip the
 *  sign on the Z coordinate.
 * Listener position is always in the world coordinate system.
 *)
  AL_POSITION                       = $1004;

(** Specify the current direction. *)
  AL_DIRECTION                      = $1005;

(** Specify the current velocity in three dimensional space. *)
  AL_VELOCITY                       = $1006;

(**
 * Indicate whether source is looping.
 * Type: ALboolean?
 * Range:   [AL_TRUE, AL_FALSE]
 * Default: FALSE.
 *)
  AL_LOOPING                        = $1007;

(**
 * Indicate the buffer to provide sound samples.
 * Type: ALuint.
 * Range: any valid Buffer id.
 *)
  AL_BUFFER                         = $1009;

(**
 * Indicate the gain (volume amplification) applied.
 * Type:   ALfloat.
 * Range:  ]0.0-  ]
 * A value of 1.0 means un-attenuated/unchanged.
 * Each division by 2 equals an attenuation of -6dB.
 * Each multiplicaton with 2 equals an amplification of +6dB.
 * A value of 0.0 is meaningless with respect to a logarithmic
 *  scale; it is interpreted as zero volume - the channel
 *  is effectively disabled.
 *)
  AL_GAIN                           = $100A;

(*
 * Indicate minimum source attenuation
 * Type: ALfloat
 * Range:  [0.0 - 1.0]
 *
 * Logarthmic
 *)
  AL_MIN_GAIN                       = $100D;

(**
 * Indicate maximum source attenuation
 * Type: ALfloat
 * Range:  [0.0 - 1.0]
 *
 * Logarthmic
 *)
  AL_MAX_GAIN                       = $100E;

(**
 * Indicate listener orientation.
 *
 * at/up
 *)
  AL_ORIENTATION                    = $100F;

(**
 * Source state information.
 *)
  AL_SOURCE_STATE                   = $1010;
  AL_INITIAL                        = $1011;
  AL_PLAYING                        = $1012;
  AL_PAUSED                         = $1013;
  AL_STOPPED                        = $1014;

(**
 * Buffer Queue params
 *)
  AL_BUFFERS_QUEUED                 = $1015;
  AL_BUFFERS_PROCESSED              = $1016;

(**
 * Source buffer position information
 *)
  AL_SEC_OFFSET                     = $1024;
  AL_SAMPLE_OFFSET                  = $1025;
  AL_BYTE_OFFSET                    = $1026;

(*
 * Source type (Static, Streaming or undetermined)
 * Source is Static if a Buffer has been attached using AL_BUFFER
 * Source is Streaming if one or more Buffers have been attached using alSourceQueueBuffers
 * Source is undetermined when it has the NULL buffer attached
 *)
  AL_SOURCE_TYPE                    = $1027;
  AL_STATIC                         = $1028;
  AL_STREAMING                      = $1029;
  AL_UNDETERMINED                   = $1030;

(** Sound samples: format specifier. *)
  AL_FORMAT_MONO8                   = $1100;
  AL_FORMAT_MONO16                  = $1101;
  AL_FORMAT_STEREO8                 = $1102;
  AL_FORMAT_STEREO16                = $1103;

(**
 * source specific reference distance
 * Type: ALfloat
 * Range:  0.0 - +inf
 *
 * At 0.0, no distance attenuation occurs.  Default is
 * 1.0.
 *)
  AL_REFERENCE_DISTANCE             = $1020;

(**
 * source specific rolloff factor
 * Type: ALfloat
 * Range:  0.0 - +inf
 *
 *)
  AL_ROLLOFF_FACTOR                 = $1021;

(**
 * Directional source, outer cone gain.
 *
 * Default:  0.0
 * Range:    [0.0 - 1.0]
 * Logarithmic
 *)
  AL_CONE_OUTER_GAIN                = $1022;

(**
 * Indicate distance above which sources are not
 * attenuated using the inverse clamped distance model.
 *
 * Default: +inf
 * Type: ALfloat
 * Range:  0.0 - +inf
 *)
  AL_MAX_DISTANCE                   = $1023;

(**
 * Sound samples: frequency, in units of Hertz [Hz].
 * This is the number of samples per second. Half of the
 *  sample frequency marks the maximum significant
 *  frequency component.
 *)
  AL_FREQUENCY                      = $2001;
  AL_BITS                           = $2002;
  AL_CHANNELS                       = $2003;
  AL_SIZE                           = $2004;

(**
 * Buffer state.
 *
 * Not supported for public use (yet).
 *)
  AL_UNUSED                         = $2010;
  AL_PENDING                        = $2011;
  AL_PROCESSED                      = $2012;


(** Errors: No Error. *)
  AL_NO_ERROR                       = AL_FALSE;

(**
 * Invalid Name paramater passed to AL call.
 *)
  AL_INVALID_NAME                   = $A001;

(**
 * Invalid parameter passed to AL call.
 *)
  AL_INVALID_ENUM                   = $A002;

(**
 * Invalid enum parameter value.
 *)
  AL_INVALID_VALUE                  = $A003;

(**
 * Illegal call.
 *)
  AL_INVALID_OPERATION              = $A004;


(**
 * No mojo.
 *)
  AL_OUT_OF_MEMORY                  = $A005;


(** Context strings: Vendor Name. *)
  AL_VENDOR                         = $B001;
  AL_VERSION                        = $B002;
  AL_RENDERER                       = $B003;
  AL_EXTENSIONS                     = $B004;

(** Global tweakage. *)

(**
 * Doppler scale.  Default 1.0
 *)
  AL_DOPPLER_FACTOR                 = $C000;

(**
 * Tweaks speed of propagation.
 *)
  AL_DOPPLER_VELOCITY               = $C001;

(**
 * Speed of Sound in units per second
 *)
  AL_SPEED_OF_SOUND                 = $C003;

(**
 * Distance models
 *
 * used in conjunction with DistanceModel
 *
 * implicit: NONE, which disances distance attenuation.
 *)
  AL_DISTANCE_MODEL                 = $D000;
  AL_INVERSE_DISTANCE               = $D001;
  AL_INVERSE_DISTANCE_CLAMPED       = $D002;
  AL_LINEAR_DISTANCE                = $D003;
  AL_LINEAR_DISTANCE_CLAMPED        = $D004;
  AL_EXPONENT_DISTANCE              = $D005;
  AL_EXPONENT_DISTANCE_CLAMPED      = $D006;

type

{ TTarBallItem }

  TTarBallItem = class
  strict private
    fItemSize: Int64;
    fItemPos: Int64;
  public
    constructor Create(AItemSize, AItemPos: Int64);
    property ItemSize: Int64 read fItemSize;
    property ItemPos: Int64 read fItemPos;
  end;

  { TTarBall }

  TTarBall = class
  strict private
    fStream: TStream;
    fBytesToGo: Int64;
    fItemList: TStringList;
    const RecordSize = 512;
    const NameSize = 100;
    const TUNMLength =  32;
    const TGNMLength =  32;
    type
      TTarHeader = packed record
        Name: array [0 .. NameSize-1] of AnsiChar;
        Mode: array [0 .. 7] of AnsiChar;
        UID: array [0 .. 7] of AnsiChar;
        GID: array [0 .. 7] of AnsiChar;
        Size: array [0 .. 11] of AnsiChar;
        MTime: array [0 .. 11] of AnsiChar;
        ChkSum: array [0 .. 7] of AnsiChar;
        LinkFlag: AnsiChar;
        LinkName: array [0 .. TUNMLength-1] of AnsiChar;
        Magic: array [0 .. 7] of AnsiChar;
        UName: array [0 .. TUNMLength-1] of AnsiChar;
        GName: array [0 .. TGNMLength-1] of AnsiChar;
        DevMajor: array [0 .. 7] of AnsiChar;
        DevMinor: array [0 .. 7] of AnsiChar;
      end;
    class function ExtractNumber64(P: PAnsiChar; MaxLen: Integer): Int64;
    procedure FillItemList;
    class function Records(Bytes: Int64): Int64;
  protected
    function IndexOfNumber(N: Integer): Integer;
    property ItemList: TStringList read fItemList;
    property Stream: TStream read fStream;
  public
    constructor Create(Filename: String; FileMode: Word = fmOpenread or fmShareDenyWrite);
    destructor Destroy; override;
  end;

  { TResourceProvider }

  TResourceProvider = class(TFlaggedObject)
  strict private
    fItemsCount: Integer;
    fFileName: String;
    fMD5Hash: String;
  private
    function IsFileCorrect: Boolean;
  strict protected
    procedure LoadItemFromStream(S: TStream; ItemSize: Int64); virtual; abstract;
  protected
    procedure AfterLoading; override;
    property FileName: String read fFileName;
    property ItemsCount: Integer read fItemsCount;
    property MD5Hash: String read fMD5Hash;
  public
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
  end;

  { TSimstraBitmapProvider }

  TSimstraBitmapProvider = class(TResourceProvider)
  strict private
    fSimstraBitmapList: TSimstraBitmapList;
    function GetSimstraBitmap(N: Integer): TSimstraBitmap;
  strict protected
    procedure LoadItemFromStream(S: TStream; {%H-}ItemSize: Int64); override;
  protected
    property SimstraBitmapList: TSimstraBitmapList read fSimstraBitmapList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure CheckSpriteID(var S: String; SpriteID: Integer);
    property SimstraBitmaps[N: Integer]: TSimstraBitmap read GetSimstraBitmap; default;
  end;

  { TSimstraBitmapTileList }

  TSimstraBitmapTileList = class(TSimstraBitmapList)
  strict private
    fTilesCountX: Integer;
    fTilesCountY: Integer;
    procedure FillBWRYG(I, K: Integer; A: Byte; Mask: TSimstraBitmap);
  private
    procedure CreateAlphaFromSprite0;
    procedure CreateTiles(S: TPoint; SimstraBitmap: TSimstraBitmap);
  public
    procedure ExportTiles(B: TSimstraBitmap; W, H: Integer);
    procedure PreparePultLamps;
    property TilesCountX: Integer read fTilesCountX;
    property TilesCountY: Integer read fTilesCountY;
  end;

  { TSimstraBitmapTileListList }

  TSimstraBitmapTileListList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TSimstraBitmapTileList;
  private
    procedure CheckTileListIDAndSpriteID(var S: String; ListID, TileID: Integer);
  public
    property Items[N: Integer]: TSimstraBitmapTileList read GetItems; default;
  end;

  { TSimstraBitmapTileSize }

  TSimstraBitmapTileSize = class(TPointedObject)
  private
    procedure PrepareAlpha;
  end;

  { TSimstraBitmapTileSizeList }

  TSimstraBitmapTileSizeList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TSimstraBitmapTileSize;
  public
    property Items[N: Integer]: TSimstraBitmapTileSize read GetItems; default;
  end;

  { TTiledSimstraBitmapProvider }

  TTiledSimstraBitmapProvider = class(TResourceProvider)
  strict private
    fSimstraBitmapTileSizeList: TSimstraBitmapTileSizeList;
    fSimstraBitmapTileListList: TSimstraBitmapTileListList;
    function GetTile(ListID, TileID: Integer): TSimstraBitmap;
  strict protected
    procedure LoadItemFromStream(S: TStream; {%H-}ItemSize: Int64); override;
  protected
    property SimstraBitmapTileListList: TSimstraBitmapTileListList read fSimstraBitmapTileListList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure CheckTileListIDAndSpriteID(var S: String; ListID, TileID: Integer);
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    property SimstraBitmapTileSizeList: TSimstraBitmapTileSizeList read fSimstraBitmapTileSizeList;
    property Tile[ListID, TileID: Integer]: TSimstraBitmap read GetTile; default;
  end;

  { TOpenALBuffer }

  TOpenALBuffer = class(TFlaggedObject)
  strict private
    fRawDataLength: Integer;
    fRawData: TByteDynArray;
    fBuffer: LongWord;
    class function GetFormat(ChannelNumber, BitsPerSample: Word): Word;
  private
    procedure LoadFromStream(S: TStream; ItemSize, ItemID: Int64);
  protected
    property RawDataLength: Integer read fRawDataLength;
    property RawData: TByteDynArray read fRawData;
    property Buffer: LongWord read fBuffer;
  public
    destructor Destroy; override;
  end;

  { TOpenALBufferList }

  TOpenALBufferList = class(TFlaggedObjectList)
  strict private
    function GetItems(N: Integer): TOpenALBuffer;
  public
    property Items[N: Integer]: TOpenALBuffer read GetItems; default;
  end;

  { TOpenALSource }

  TOpenALSource = class(TFlaggedObject)
  const
    LoopedBuffrerIDs = [11 .. 15, 31, 55];
    PultSoundBufferIDs = [1 .. 4, 11 .. 15];
  strict private
    fOpenALBuffer: Integer;
    fSource: LongWord;
    function GetOpenALBuffer: TOpenALBuffer;
    function IsLooped: Boolean;
    procedure SetOpenALBuffer(AValue: TOpenALBuffer);
  protected
    property OpenALBuffer: TOpenALBuffer read GetOpenALBuffer write SetOpenALBuffer;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    procedure Inverse(B: Boolean);
    procedure Play;
    procedure SetBufferByID(BufferID: Integer);
    procedure SetPosition(P: TDoublePoint3d);
    procedure Stop;
  end;

  { TOpenALSourceList }

  TOpenALSourceList = class(TSporadicObjectList)
  strict private
    function GetItems(N: Integer): TOpenALSource;
    function GetSporadicItems(N: Integer): TOpenALSource;
  public
    procedure StopPultSounds;
    property Items[N: Integer]: TOpenALSource read GetItems;
    property SporadicItems[N: Integer]: TOpenALSource read GetSporadicItems; default;
  end;

  { TSoundProvider }

  TSoundProvider = class(TResourceProvider)
  type
    PALCdevice = ^ALCdevice;
    ALCdevice = record
    end;
    PALCcontext = ^ALCcontext;
    ALCcontext = record
    end;
  strict private
    fLibraryName: String;
    fLibraryHandle: TLibHandle;
    fDevice: PALCdevice;
    fContext: PALCcontext;
    fOpenALBufferList: TOpenALBufferList;
    fOpenALSourceList: TOpenALSourceList;
    procedure GetAddresses;
  private
    alGenBuffers: procedure(n: cint32; buffers: pcuint32); cdecl;
    alBufferData: procedure(bid: cuint32; format: cint32; Data: pointer; size: cint32; freq: cint32); cdecl;
    alGenSources: procedure(n: cint32; sources: pcuint32); cdecl;
    alSourcei: procedure(sid: cuint32; param: cint32; Value: cint32); cdecl;
    alSource3f: procedure(sid: cuint32; param: cint32; Value1, Value2, Value3: cfloat); cdecl;
    alDeleteBuffers: procedure(n: cint32; const buffers: pcuint32); cdecl;
    alDeleteSources: procedure(n: cint32; const sources: pcuint32); cdecl;
    alSourcef: procedure(sid: cuint32; param: cint32; Value: cfloat); cdecl;
    alGetSourcef: procedure(sid: cuint32; param: cint32; var Value: cfloat); cdecl;
    alGetSourcei: procedure(sid: cuint32; param: cint32; var Value: cint32); cdecl;
    alSourcePlay: procedure(sid: cuint32); cdecl;
    alSourcePause: procedure(sid: cuint32); cdecl;
    alSourceStop: procedure(sid: cuint32); cdecl;
    alSourceRewind: procedure(sid: cuint32); cdecl;
    alListenerfv: procedure(param: cint32; const values: pcfloat); cdecl;
    alcOpenDevice: function(const devicename: pcchar): PALCdevice; cdecl;
    alcCloseDevice: function(device: PALCdevice): cbool; cdecl;
    alcCreateContext: function(device: PALCdevice; const attrlist: pcint32): PALCcontext; cdecl;
    alcDestroyContext: procedure(context: PALCcontext); cdecl;
    alcMakeContextCurrent: function(context: PALCcontext): cbool; cdecl;
    alDistanceModel: procedure(distanceModel: cint32); cdecl;
    alGetError: function(): cint32; cdecl;
  strict protected
    procedure LoadItemFromStream(S: TStream; ItemSize: Int64); override;
  protected
    procedure AfterLoading; override;
    property LibraryName: String read fLibraryName;
    property LibraryHandle: TLibHandle read fLibraryHandle;
    property Device: PALCdevice read fDevice;
    property Context: PALCcontext read fContext;
    property OpenALBufferList: TOpenALBufferList read fOpenALBufferList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    function CreateOpenALSource(BufferID: Integer): TOpenALSource;
    procedure FreeOpenALSource(Source: TOpenALSource);
    procedure LoadFromXml(Node: TDOMNode); override;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    procedure SetListenerAngle(Angle: Double);
    property OpenALSourceList: TOpenALSourceList read fOpenALSourceList;
  end;

  { TOpenALBufferIDList }

  TOpenALBufferIDList = class(TIDList)
  strict protected
    class function ItemName: String; override;
  end;

  { TSpriteConfig }

  TSpriteConfig = class(TFlaggedObject)
  strict private
    fPixelDotSpriteID: Integer;
    fColorDefinitionSpriteID: Integer;
    fHorizonColorSpriteID: Integer;
    fFlashLightMaskSpriteID: Integer;
    fElectronicalClockBodySpriteID: Integer;
    fElectronicalClockDotSpriteID: Integer;
    fRelayClockSpriteID: Integer;
    fSecondaryClockSpriteID: Integer;
    fMechanicalClockSpriteID: Integer;
    fCommunicationPanelSpriteID: Integer;
    fHandleFacePlateSpriteID: Integer;
    fPanel120SpriteID: Integer;
    fTokenInstrumentSpriteID: Integer;
    fTokenInstrumentDrumExitSpriteID: Integer;
    fInductorSpriteID: Integer;
    fKeyTokenSpriteID: Integer;
    fTrackForConsistSpriteID: Integer;
    fPultBankTileListID: Integer;
    fPragotronBankTileListID: Integer;
    fDotMatrixTileListID: Integer;
    fDifficultyTileListID: Integer;
    fWorkerFaceTileListID: Integer;
    fRomanSignalDeviceLetterTileListID: Integer;
    fCyrillicSignalDeviceLetterTileListID: Integer;
    fCounterTileListID: Integer;
    fTokenTileListID: Integer;
    fTokenInstrumentDrumTileListID: Integer;
    fTokenInstrumentNamePlateTileListID: Integer;
    fInductorDirectionHandleTileListID: Integer;
    fInductorHandleTileListID: Integer;
    fPultSignalDeviceTileListID: Integer;
    fPultIRJTileListID: Integer;
    fDangerousCargoMarkingTileListID: Integer;
    function ColorDefinitionSprite: TSimstraBitmap;
    function HorizonColorSprite: TSimstraBitmap;
    class function Sprite(N: Integer): TSimstraBitmap;
    class function TileList(N: Integer): TSimstraBitmapTileList;
  public
    constructor Create(O: TFlaggedObject); override;
    destructor Destroy; override;
    function CommunicationPanelSprite: TSimstraBitmap;
    function CounterTileList: TSimstraBitmapTileList;
    function CyrillicSignalDeviceLetterTileList: TSimstraBitmapTileList;
    function DangerousCargoMarkingTileList: TSimstraBitmapTileList;
    function DefinedBGRAPixel(X, Y: Integer): TBGRAPixel;
    function DifficultyTileList: TSimstraBitmapTileList;
    function DotMatrixTileList: TSimstraBitmapTileList;
    function ElectronicalClockBodySprite: TSimstraBitmap;
    function ElectronicalClockDotSprite: TSimstraBitmap;
    function FlashLightMaskSprite: TSimstraBitmap;
    function HandleFacePlateSprite: TSimstraBitmap;
    function HorizonBGRAPixel(X, Y: Double): TBGRAPixel;
    function InductorDirectionHandleTileList: TSimstraBitmapTileList;
    function InductorHandleTileList: TSimstraBitmapTileList;
    function InductorSprite: TSimstraBitmap;
    function KeyTokenSprite: TSimstraBitmap;
    procedure LoadFromXml(Node: TDOMNode); override;
    function MechanicalClockSprite: TSimstraBitmap;
    function Panel120Sprite: TSimstraBitmap;
    function PixelDotSprite: TSimstraBitmap;
    function PragotronBankTileList: TSimstraBitmapTileList;
    function PultBankTileList: TSimstraBitmapTileList;
    function PultEyeSprite(N: Integer): TSimstraBitmap;
    function PultIRJTileList: TSimstraBitmapTileList;
    function PultSignalDeviceTileList: TSimstraBitmapTileList;
    function RelayClockSprite: TSimstraBitmap;
    function RomanSignalDeviceLetterTileList: TSimstraBitmapTileList;
    function SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement; override;
    function SecondaryClockSprite: TSimstraBitmap;
    function TokenInstrumentDrumExitSprite: TSimstraBitmap;
    function TokenInstrumentDrumTileList: TSimstraBitmapTileList;
    function TokenInstrumentNamePlateTileList: TSimstraBitmapTileList;
    function TokenInstrumentSprite: TSimstraBitmap;
    function TokenTileList: TSimstraBitmapTileList;
    function TrackForConsistSprite: TSimstraBitmap;
    function WorkerFaceTileList: TSimstraBitmapTileList;
  end;

var
  SimstraBitmapProvider: TSimstraBitmapProvider = nil;
  TiledSimstraBitmapProvider: TTiledSimstraBitmapProvider = nil;
  SoundProvider: TSoundProvider = nil;
  SpriteConfig: TSpriteConfig = nil;

implementation

uses
  LCLType, Forms, Math, LazUTF8, MD5, DynLibs, MainUnit, ConstantsUnit, GameUnit, MainModelUnit;

type
  EFileNotFoundError = class(Exception);
  EIncorrectTarBallError = class(Exception);
  EItemNotFoundError = class(Exception);
  EInvalidTileSize = class(Exception);

const
  FileNotFoundErrorText = 'Файл %s не найден!';
  IncorrectTarBallErrorText = 'Неправильная контрольная сумма в %s!';
  EItemNotFoundErrorText = 'Объект %.5d не найден в тарболе %s!';
  EInvalidTileSizeText = 'Некорректные размары плитки %dх%d для портянки размером %dх%d';

type
  TWavHeader = packed record
    RIFFHeader: LongWord;
    FileSize: Integer;
    WAVEHeader: LongWord;
    FormatHeader: LongWord;
    FormatHeaderSize: Integer;
    FormatCode: Word;
    ChannelNumber: Word;
    SampleRate: LongWord;
    BytesPerSecond: LongWord;
    BytesPerSample: Word;
    BitsPerSample: Word;
 end;

  TWavChunk = packed record
    ChunkName: LongWord;
    ChunkSize: Integer;
  end;

{ TTarBallItem }

constructor TTarBallItem.Create(AItemSize, AItemPos: Int64);
begin
  inherited Create;
  fItemSize := AItemSize;
  fItemPos := AItemPos;
end;

{ TTarBall }

constructor TTarBall.Create(Filename: String; FileMode: Word);
begin
  inherited Create;
  fItemList := TStringList.Create;
  ItemList.OwnsObjects := True;
  fStream := TFileStream.Create(Filename, FileMode);
  fBytesToGo := 0;
  FillItemList;
end;

destructor TTarBall.Destroy;
begin
  FreeAndNil(fStream);
  FreeAndNil(fItemList);
  inherited Destroy;
end;

class function TTarBall.ExtractNumber64(P: PAnsiChar; MaxLen: Integer): Int64;
var
  S0: array [0 .. 255] of AnsiChar;
  Strg: AnsiString;
begin
  StrLCopy(S0, P, MaxLen);
  Strg := AnsiString(Trim(String(S0)));
  P := PAnsiChar(Strg);
  Result := 0;
  while (P^ <> #32) and (P^ <> #0) do
  begin
    Result := (Ord(P^) - Ord('0')) or (Result shl 3);
    Inc(P);
  end;
end;

procedure TTarBall.FillItemList;
var
  Rec: array [0 .. RecordSize - 1] of Char;
  Header: TTarHeader absolute Rec;
  CurrentFilePos: Int64;
  CurrentFileSize: Int64;
begin
  Stream.Position := 0;
  repeat
    try
      CurrentFilePos := Stream.Position;
      Stream.ReadBuffer(Rec, RecordSize);
    except
      Exit;
    end;
    if Rec[0] <> #0 then
    begin
      CurrentFileSize := ExtractNumber64(@Header.Size, 12);
      Stream.Seek(Records(CurrentFileSize) * RecordSize, soCurrent);
      if Pos('PaxHeader/', Header.Name) = 0 then
      begin
        ItemList.AddObject(Header.Name, TTarBallItem.Create(CurrentFileSize, CurrentFilePos + RecordSize));
      end;
    end;
  until Rec[0] = #0;
end;

function TTarBall.IndexOfNumber(N: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to Pred(ItemList.Count) do
  begin
    if UTF8Copy(ItemList[I], 1, 5) = Format('%.5d',[N]) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

class function TTarBall.Records(Bytes: Int64): Int64;
begin
  Result := Bytes div RecordSize;
  if Bytes mod RecordSize > 0 then
  begin
    Inc(Result);
  end;
end;

{ TResourceProvider }

procedure TResourceProvider.AfterLoading;
var
  T: TTarBall;
  I: Integer;
  N: Integer;
begin
  if IsFileCorrect then
  begin
    try
      T := TTarBall.Create(FileName);
      for I := 0 to Pred(ItemsCount) do
      begin
        N := T.IndexOfNumber(I);
        if N = -1 then
        begin
          raise EItemNotFoundError.CreateFmt(EItemNotFoundErrorText, [I, FileName]);
        end else
        begin
          T.Stream.Position := (T.ItemList.Objects[I] as TTarBallItem).ItemPos;
          LoadItemFromStream(T.Stream, (T.ItemList.Objects[I] as TTarBallItem).ItemSize);
        end;
      end;
    finally
      FreeAndNil(T);
    end;
  end;
end;

function TResourceProvider.IsFileCorrect: Boolean;
begin
  Result := False;
  if FileExists(FileName) then
  begin
    Result := (MD5Print(MD5File(FileName)) = MD5Hash);
    if not Result then
    begin
      raise EIncorrectTarBallError.CreateFmt(IncorrectTarBallErrorText, [FileName]);
    end;
  end else
  begin
    raise EFileNotFoundError.CreateFmt(FileNotFoundErrorText, [FileName]);
  end;
end;

procedure TResourceProvider.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fItemsCount := ReadAttributeInteger(Node, 'ItemsCount');
  fFileName := ReadAttributeString(Node, 'FileName');
  fMD5Hash := ReadAttributeString(Node, 'MD5Hash');
end;

function TResourceProvider.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'ItemsCount', fItemsCount);
  WriteAttributeString(Result, 'FileName', fFileName);
  WriteAttributeString(Result, 'MD5Hash', fMD5Hash);
end;

{ TSimstraBitmapProvider }

constructor TSimstraBitmapProvider.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  SimstraBitmapProvider := Self;
  fSimstraBitmapList := TSimstraBitmapList.Create(nil);
end;

procedure TSimstraBitmapProvider.CheckSpriteID(var S: String; SpriteID: Integer);
begin
  SimstraBitmapList.CheckSpriteID(S, SpriteID);
end;

destructor TSimstraBitmapProvider.Destroy;
begin
  FreeAndNil(fSimstraBitmapList);
  SimstraBitmapProvider := nil;
  inherited Destroy;
end;

function TSimstraBitmapProvider.GetSimstraBitmap(N: Integer): TSimstraBitmap;
begin
  Result := SimstraBitmapList[N];
end;

procedure TSimstraBitmapProvider.LoadItemFromStream(S: TStream; ItemSize: Int64);
var
  SimstraBitmap: TSimstraBitmap;
begin
  SimstraBitmap := TSimstraBitmap.Create(S);
  SimstraBitmap.InplaceAlphaFromBlack;
  SimstraBitmapList.Add(SimstraBitmap);
end;

{ TSimstraBitmapTileList }

procedure TSimstraBitmapTileList.CreateAlphaFromSprite0;
var
  I: Integer;
begin
  for I := Pred(ItemsCount) downto 1 do
  begin
    SimstraBitmaps[I].ApplyMask(SimstraBitmaps[0], 65535);
  end;
end;

procedure TSimstraBitmapTileList.CreateTiles(S: TPoint; SimstraBitmap: TSimstraBitmap);
var
  P: TPoint;
  B: TSimstraBitmap;
begin
  if ((SimstraBitmap.Width mod S.X) > 0) or ((SimstraBitmap.Height mod S.Y) > 0) then
  begin
    raise EInvalidTileSize.CreateFmt(EInvalidTileSizeText, [S.X, S.Y, SimstraBitmap.Width, SimstraBitmap.Height]);
  end else
  begin
    fTilesCountX := SimstraBitmap.Width div S.X;
    fTilesCountY := SimstraBitmap.Height div S.Y;
    P := TPoint.Zero;
    repeat
      repeat
        B := TSimstraBitmap.Create(S.X, S.Y);
        B.PutImage(P.X, P.Y, SimstraBitmap, dmSet);
        SimstraBitmapList.Add(B);
        P.Offset(-S.X, 0);
      until P.X = -SimstraBitmap.Width;
      P.Offset(SimstraBitmap.Width, -S.Y);
    until P.Y = -SimstraBitmap.Height;
  end;
end;

procedure TSimstraBitmapTileList.ExportTiles(B: TSimstraBitmap; W, H: Integer);
var
  X, Y: Integer;
begin
  for Y := 0 to Pred(TilesCountY) do
  begin
    for X := 0 to Pred(TilesCountX) do
    begin
      B.Brick(Bounds(X * W, Y * H, W, H), Pult.BasicColor, PultCellIntensity);
      B.PutImage(X * W, Y * H, SimstraBitmaps[X + Y * TilesCountX], dmLinearBlend);
    end;
  end;
end;

procedure TSimstraBitmapTileList.FillBWRYG(I, K: Integer; A: Byte; Mask: TSimstraBitmap);
var
  P: TBGRAPixel;
begin
  P := SpriteConfig.DefinedBGRAPixel(K, Pult.ActualDefinedColorSet);
  with SimstraBitmaps[11 + K + I * TilesCountX] do
  begin
    Fill(BGRAPixelTransparent);
    FillMask(0, 0, Mask, P, dmLinearBlend);
  end;
  P.Alpha := A;
  with SimstraBitmaps[6 + K + I * TilesCountX] do
  begin
    Fill(BGRAPixelTransparent);
    FillMask(0, 0, Mask, P, dmLinearBlend);
  end;
end;

procedure TSimstraBitmapTileList.PreparePultLamps;
var
  BMask: TSimstraBitmap;
  I, K: Integer;
  P: TBGRAPixel;
  A: Byte;
begin
  A := MainStructure.PowerPanel.PultLampIntensity;
  for I := 0 to Pred(TilesCountY) do
  begin
    if (I in PultLampsState0) or (I in PultSignalLampsState) then
    begin
      for K := 0 to 4 do
      begin
        if I in PultSignalLampsState then
        begin
          BMask := SimstraBitmaps[1 + I * TilesCountX];
        end else
        begin
          BMask := SimstraBitmaps[IfThen(Odd(K), 1, 2) + I * TilesCountX];
        end;
        FillBWRYG(I, K, MainStructure.PowerPanel.PultLampIntensity, BMask);
      end;
      with SimstraBitmaps[PultWhiteRed + I * TilesCountX] do
      begin
        PutImage(0, 0, SimstraBitmaps[PultRed + I * TilesCountX], dmSet);
        PutImage(0, 0, SimstraBitmaps[PultWhite + I * TilesCountX], dmLinearBlend);
      end;
      with SimstraBitmaps[PultGreenYellow + I * TilesCountX] do
      begin
        PutImage(0, 0, SimstraBitmaps[PultGreen + I * TilesCountX], dmSet);
        PutImage(0, 0, SimstraBitmaps[PultYellow + I * TilesCountX], dmLinearBlend);
      end;
    end;
    if I in PultLampsState1 then
    begin
      P := SpriteConfig.DefinedBGRAPixel(StaticData.DefinedColorWarmWhite, Pult.ActualDefinedColorSet);
      P.Alpha := A;
      with SimstraBitmaps[2 + I * TilesCountX] do
      begin
        Fill(BGRAPixelTransparent);
        FillMask(0, 0, SimstraBitmaps[1 + I * TilesCountX], P, dmLinearBlend);
      end;
    end;
    if I in PultLampsState2 then
    begin
      BMask := SimstraBitmaps[5 + I * TilesCountX];
      for K := 0 to 4 do
      begin
        FillBWRYG(I, K, MainStructure.PowerPanel.PultLampIntensity, SimstraBitmaps[5 + I * TilesCountX]);
      end;
    end;
  end;
end;

{ TSimstraBitmapTileListList }

procedure TSimstraBitmapTileListList.CheckTileListIDAndSpriteID(var S: String; ListID, TileID: Integer);
begin
  if InRange(ListID, 0, Pred(Count)) then
  begin
    Items[ListID].CheckSpriteID(S, TileID);
  end else
  begin
    S := Format('Список %d вне диапазона [0 .. %d]', [ListID, Pred(Count)]);
  end;
end;

function TSimstraBitmapTileListList.GetItems(N: Integer): TSimstraBitmapTileList;
begin
  Result := inherited Items[N] as TSimstraBitmapTileList;
end;

{ TSimstraBitmapTileSize }

procedure TSimstraBitmapTileSize.PrepareAlpha;
begin
  if GetStateOr(tszAlphaFromSprite0) then
  begin
    TiledSimstraBitmapProvider.SimstraBitmapTileListList[ID].CreateAlphaFromSprite0;
  end;
end;

{ TSimstraBitmapTileSizeList }

function TSimstraBitmapTileSizeList.GetItems(N: Integer): TSimstraBitmapTileSize;
begin
  Result := inherited Items[N] as TSimstraBitmapTileSize;
end;

{ TTiledSimstraBitmapProvider }

constructor TTiledSimstraBitmapProvider.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  TiledSimstraBitmapProvider := Self;
  fSimstraBitmapTileSizeList := TSimstraBitmapTileSizeList.Create(nil);
  fSimstraBitmapTileListList := TSimstraBitmapTileListList.Create(nil);
end;

procedure TTiledSimstraBitmapProvider.CheckTileListIDAndSpriteID(var S: String; ListID, TileID: Integer);
begin
  SimstraBitmapTileListList.CheckTileListIDAndSpriteID(S, ListID, TileID);
end;

destructor TTiledSimstraBitmapProvider.Destroy;
begin
  FreeAndNil(fSimstraBitmapTileListList);
  FreeAndNil(fSimstraBitmapTileSizeList);
  TiledSimstraBitmapProvider := nil;
  inherited Destroy;
end;

function TTiledSimstraBitmapProvider.GetTile(ListID, TileID: Integer): TSimstraBitmap;
begin
  Result := SimstraBitmapTileListList[ListID][TileID];
end;

procedure TTiledSimstraBitmapProvider.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  ClassRegister.CheckAndLoadObject(SimstraBitmapTileSizeList, Node);
end;

procedure TTiledSimstraBitmapProvider.LoadItemFromStream(S: TStream; ItemSize: Int64);
var
  SimstraBitmap: TSimstraBitmap;
  TileList: TSimstraBitmapTileList;
  P: TSimstraBitmapTileSize;
begin
  TileList := TSimstraBitmapTileList.Create(nil);
  SimstraBitmapTileListList.AddFlaggedObject(TileList, True);
  SimstraBitmap := TSimstraBitmap.Create(S);
  SimstraBitmap.InplaceAlphaFromBlack;
  P := SimstraBitmapTileSizeList[Pred(SimstraBitmapTileListList.Count)];
  TileList.CreateTiles(P.Position, SimstraBitmap);
  FreeAndNil(SimstraBitmap);
  P.PrepareAlpha;
end;

function TTiledSimstraBitmapProvider.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  SimstraBitmapTileSizeList.SaveToXML(XML, Result);
end;

{ TOpenALBuffer }

destructor TOpenALBuffer.Destroy;
begin
  SoundProvider.alDeleteBuffers(1, @FBuffer);
  SetLength(fRawData, 0);
  inherited Destroy;
end;

class function TOpenALBuffer.GetFormat(ChannelNumber, BitsPerSample: Word): Word;
begin
  Result := 0;
  case ChannelNumber of
  1:
    begin
      case BitsPerSample of
      8:
        begin
          Result := AL_FORMAT_MONO8;
        end;
      16:
        begin
          Result := AL_FORMAT_MONO16;
        end;
      end;
    end;
  2:
    begin
      case BitsPerSample of
      8:
        begin
          Result := AL_FORMAT_STEREO8;
        end;
      16:
        begin
          Result := AL_FORMAT_STEREO16;
        end;
      end;
    end;
  end;
end;

procedure TOpenALBuffer.LoadFromStream(S: TStream; ItemSize, ItemID: Int64);
const
  RIFFValue = $46464952; // RIFF
  WaveValue = $45564157; // WAVE
  DataValue = $61746164; // data
var
  WavHeader: TWavHeader;
  WavChunk: TWavChunk;
begin
  //WriteLn(ItemID);
  S.ReadBuffer(WavHeader, SizeOf(TWavHeader));
  with WavHeader do
  begin
    if (RIFFHeader = RIFFValue) and (ItemSize - FileSize = 8) and (WAVEHeader = WaveValue) then
    begin
      {Write(FormatHeaderSize);
      Write(' ');
      Write(FormatCode); // 1
      Write(' ');
      Write(ChannelNumber); // 1 или 2
      Write(' ');
      Write(SampleRate); // 44100
      Write(' ');
      Write(BytesPerSecond); // 88200 или 176400
      Write(' ');
      Write(BytesPerSample); // 2 или 4
      Write(' ');
      WriteLn(BitsPerSample); // 16 или 32 }
      S.ReadBuffer(WavChunk, SizeOf(TWavChunk));
      if WavChunk.ChunkName = DataValue then
      begin
        fRawDataLength := WavChunk.ChunkSize;
        SetLength(fRawData, RawDataLength);
        IfThenState(S.Read(fRawData[0], RawDataLength) = RawDataLength, oabLoaded);
      end;
      if GetStateOr(oabLoaded) then
      begin
        SoundProvider.alGenBuffers(1, @fBuffer);
        SoundProvider.alBufferData(fBuffer, GetFormat(WavHeader.ChannelNumber, WavHeader.BitsPerSample), @fRawData[0],
        RawDataLength, WavHeader.SampleRate);
        IfThenState(SoundProvider.alGetError() = 0, oabInitialized);
      end else
      begin
        MainForm.ErrorMessage(Format('Не удалось загрузить звук %d', [ItemID]), False);
      end;
    end;
  end;
end;

{ TOpenALBufferList }

function TOpenALBufferList.GetItems(N: Integer): TOpenALBuffer;
begin
  Result := inherited Items[N] as TOpenALBuffer;
end;

{ TOpenALSource }

constructor TOpenALSource.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  if SoundProvider.GetStateOr(spInitialized) then
  begin
    SoundProvider.alGenSources(1, @fSource);
  end;
end;

destructor TOpenALSource.Destroy;
begin
  Stop;
  if GetStateOr(oasInitialized) then
  begin
    SoundProvider.alSourcei(fSource, AL_BUFFER, 0);
    SoundProvider.alDeleteSources(1, @fSource);
  end;
  inherited Destroy;
end;

function TOpenALSource.GetOpenALBuffer: TOpenALBuffer;
begin
  Result := SoundProvider.OpenALBufferList[fOpenALBuffer];
end;

procedure TOpenALSource.Inverse(B: Boolean);
begin
  if GetStateOr(oasInitialized) then
  begin
    if B then
    begin
      SoundProvider.alSourcePlay(fSource);
    end else
    begin
      SoundProvider.alSourcePause(fSource);
    end;
  end;
end;

function TOpenALSource.IsLooped: Boolean;
begin
  Result := (OpenALBuffer.ID in LoopedBuffrerIDs);
end;

procedure TOpenALSource.Play;
begin
  if GetStateOr(oasInitialized) then
  begin
    if not IsLooped then
    begin
      SoundProvider.alSourceRewind(fSource);
    end;
    SoundProvider.alSourcePlay(fSource);
  end;
end;

procedure TOpenALSource.SetBufferByID(BufferID: Integer);
begin
  OpenALBuffer := SoundProvider.OpenALBufferList[BufferID];
end;

procedure TOpenALSource.SetOpenALBuffer(AValue: TOpenALBuffer);
begin
  fOpenALBuffer := -1;
  if Assigned(AValue) then
  begin
    fOpenALBuffer := AValue.ID;
    if SoundProvider.GetStateOr(spInitialized) and OpenALBuffer.GetStateOr(oabInitialized) then
    begin
      SoundProvider.alSourcei(fSource, AL_BUFFER, OpenALBuffer.Buffer);
      SoundProvider.alSourcei(fSource, AL_LOOPING, IfThen(IsLooped, AL_TRUE, AL_FALSE));
      IfThenState(SoundProvider.alGetError() = 0, oasInitialized);
    end;
  end;
end;

procedure TOpenALSource.SetPosition(P: TDoublePoint3d);
begin
  if GetStateOr(oasInitialized) then
  begin
    with P do
    begin
      SoundProvider.alSource3f(fSource, AL_POSITION, X, Y, Z); // X слева направо, Y снизу вверх, Z на себя
    end;
  end;
end;

procedure TOpenALSource.Stop;
begin
  if GetStateOr(oasInitialized) then
  begin
    if IsLooped then
    begin
      SoundProvider.alSourcePause(fSource);
    end else
    begin
      SoundProvider.alSourceStop(fSource);
    end;
  end;
end;

{ TOpenALSourceList }

function TOpenALSourceList.GetItems(N: Integer): TOpenALSource;
begin
  Result := inherited Items[N] as TOpenALSource;
end;

function TOpenALSourceList.GetSporadicItems(N: Integer): TOpenALSource;
begin
  Result := inherited SporadicItems[N] as TOpenALSource;
end;

procedure TOpenALSourceList.StopPultSounds;
var
  I: Integer;
begin
  for I := 0 to Pred(Count) do
  begin
    with Items[I] do
    begin
      if OpenALBuffer.ID in PultSoundBufferIDs then
      begin
        Stop;
      end;
    end;
  end;
end;

{ TSoundProvider }

constructor TSoundProvider.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  SoundProvider := Self;
  fOpenALBufferList := TOpenALBufferList.Create(nil);
  fOpenALSourceList := TOpenALSourceList.Create(nil);
end;

procedure TSoundProvider.AfterLoading;
begin
  fLibraryHandle := LoadLibrary(LibraryName);
  if LibraryHandle = NilHandle then
  begin
    MainForm.ErrorMessage(Format('Не удалось загрузить библиотеку %s!', [LibraryName]), False);
  end else
  begin
    GetAddresses;
    fDevice := alcOpenDevice(nil);
    if Assigned(Device) then
    begin
      fContext := alcCreateContext(Device, nil);
      if Assigned(Context) then
      begin
        alcMakeContextCurrent(Context);
        inherited AfterLoading;
        SetState(spInitialized);
      end;
    end;
    //WriteLn(Format('%x', [alGetError()]));
  end;
end;

function TSoundProvider.CreateOpenALSource(BufferID: Integer): TOpenALSource;
begin
  Result := TOpenALSource.Create(nil);
  Result.OpenALBuffer := OpenALBufferList[BufferID];
  OpenALSourceList.AddFlaggedObject(Result, False);
end;

destructor TSoundProvider.Destroy;
begin
  FreeAndNil(fOpenALSourceList);
  FreeAndNil(fOpenALBufferList);
  if SoundProvider.GetStateOr(spInitialized) then
  begin
    alcMakeContextCurrent(nil);
    alcDestroyContext(Context);
    alcCloseDevice(Device);
  end;
  UnloadLibrary(LibraryHandle);
  SoundProvider := nil;
  inherited Destroy;
end;

procedure TSoundProvider.FreeOpenALSource(Source: TOpenALSource);
begin
  OpenALSourceList.DeleteFlaggedObject(Source);
end;

procedure TSoundProvider.GetAddresses;
begin
  Pointer(alGenBuffers) := GetProcedureAddress(LibraryHandle, PChar('alGenBuffers'));
  Pointer(alBufferData) := GetProcedureAddress(LibraryHandle, PChar('alBufferData'));
  Pointer(alGenSources) := GetProcedureAddress(LibraryHandle, PChar('alGenSources'));
  Pointer(alSourcei) := GetProcedureAddress(LibraryHandle, PChar('alSourcei'));
  Pointer(alSource3f) := GetProcedureAddress(LibraryHandle, PChar('alSource3f'));
  Pointer(alDeleteBuffers) := GetProcedureAddress(LibraryHandle, PChar('alDeleteBuffers'));
  Pointer(alDeleteSources) := GetProcedureAddress(LibraryHandle, PChar('alDeleteSources'));
  Pointer(alSourcef) := GetProcedureAddress(LibraryHandle, PChar('alSourcef'));
  Pointer(alGetSourcef) := GetProcedureAddress(LibraryHandle, PChar('alGetSourcef'));
  Pointer(alGetSourcei) := GetProcedureAddress(LibraryHandle, PChar('alGetSourcei'));
  Pointer(alSourcePlay) := GetProcedureAddress(LibraryHandle, PChar('alSourcePlay'));
  Pointer(alSourcePause) := GetProcedureAddress(LibraryHandle, PChar('alSourcePause'));
  Pointer(alSourceStop) := GetProcedureAddress(LibraryHandle, PChar('alSourceStop'));
  Pointer(alSourceRewind) := GetProcedureAddress(LibraryHandle, PChar('alSourceRewind'));
  Pointer(alListenerfv) := GetProcedureAddress(LibraryHandle, PChar('alListenerfv'));
  Pointer(alcOpenDevice) := GetProcedureAddress(LibraryHandle, PChar('alcOpenDevice'));
  Pointer(alcCloseDevice) := GetProcedureAddress(LibraryHandle, PChar('alcCloseDevice'));
  Pointer(alcCreateContext) := GetProcedureAddress(LibraryHandle, PChar('alcCreateContext'));
  Pointer(alcDestroyContext) := GetProcedureAddress(LibraryHandle, PChar('alcDestroyContext'));
  Pointer(alcMakeContextCurrent) := GetProcedureAddress(LibraryHandle, PChar('alcMakeContextCurrent'));
  Pointer(alDistanceModel) := GetProcedureAddress(LibraryHandle, PChar('alDistanceModel'));
  Pointer(alGetError) := GetProcedureAddress(LibraryHandle, PChar('alGetError'));
end;

procedure TSoundProvider.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  {$IFDEF MSWINDOWS}
  // The XML data is shared with Linux builds, but Windows uses the OpenAL
  // Soft DLL name and ships the runtime beside simstra.exe.
  fLibraryName := 'OpenAL32.dll';
  {$ELSE}
  fLibraryName := ReadAttributeString(Node, 'LibraryName');
  {$ENDIF}
end;

procedure TSoundProvider.LoadItemFromStream(S: TStream; ItemSize: Int64);
var
  OpenALBuffer: TOpenALBuffer;
begin
  OpenALBuffer := TOpenALBuffer.Create(nil);
  OpenALBuffer.LoadFromStream(S, ItemSize, OpenALBufferList.Count);
  OpenALBufferList.AddFlaggedObject(OpenALBuffer, True);
end;

function TSoundProvider.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeString(Result, 'LibraryName', fLibraryName);
end;

procedure TSoundProvider.SetListenerAngle(Angle: Double);
type
  TOrientation3d = packed record
    X, Y, Z, U, V, W: Single;
  end;
var
  Orientation3d: TOrientation3d;
begin
  if GetStateOr(spInitialized) then
  begin
    with Orientation3d do
    begin
      X := Sin(Angle);
      Y := 0;
      Z := -Cos(Angle);
      U := 0;
      V := 1;
      W := 0;
    end;
    alListenerfv(AL_ORIENTATION, @Orientation3d);
  end;
end;

{ TOpenALBufferIDList }

class function TOpenALBufferIDList.ItemName: String;
begin
  Result := 'OpenALBufferID';
end;

{ TSpriteConfig }

constructor TSpriteConfig.Create(O: TFlaggedObject);
begin
  inherited Create(O);
  SpriteConfig := Self;
end;

function TSpriteConfig.ColorDefinitionSprite: TSimstraBitmap;
begin
  Result := Sprite(fColorDefinitionSpriteID);
end;

function TSpriteConfig.CommunicationPanelSprite: TSimstraBitmap;
begin
  Result := Sprite(fCommunicationPanelSpriteID);
end;

function TSpriteConfig.CounterTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fCounterTileListID);
end;

function TSpriteConfig.CyrillicSignalDeviceLetterTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fCyrillicSignalDeviceLetterTileListID);
end;

function TSpriteConfig.DangerousCargoMarkingTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fDangerousCargoMarkingTileListID);
end;

function TSpriteConfig.DefinedBGRAPixel(X, Y: Integer): TBGRAPixel;
begin
  Result := ColorDefinitionSprite.GetPixel(X, Y);
end;

destructor TSpriteConfig.Destroy;
begin
  SpriteConfig := nil;
  inherited Destroy;
end;

function TSpriteConfig.DifficultyTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fDifficultyTileListID);
end;

function TSpriteConfig.DotMatrixTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fDotMatrixTileListID);
end;

function TSpriteConfig.ElectronicalClockBodySprite: TSimstraBitmap;
begin
  Result := Sprite(fElectronicalClockBodySpriteID);
end;

function TSpriteConfig.ElectronicalClockDotSprite: TSimstraBitmap;
begin
  Result := Sprite(fElectronicalClockDotSpriteID);
end;

function TSpriteConfig.FlashLightMaskSprite: TSimstraBitmap;
begin
  Result := Sprite(fFlashLightMaskSpriteID);
end;

function TSpriteConfig.HandleFacePlateSprite: TSimstraBitmap;
begin
  Result := Sprite(fHandleFacePlateSpriteID);
end;

function TSpriteConfig.HorizonBGRAPixel(X, Y: Double): TBGRAPixel;
begin
  Result := HorizonColorSprite.GetPixel(X, Y);
end;

function TSpriteConfig.HorizonColorSprite: TSimstraBitmap;
begin
  Result := Sprite(fHorizonColorSpriteID);
end;

function TSpriteConfig.InductorDirectionHandleTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fInductorDirectionHandleTileListID);
end;

function TSpriteConfig.InductorHandleTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fInductorHandleTileListID);
end;

function TSpriteConfig.InductorSprite: TSimstraBitmap;
begin
  Result := Sprite(fInductorSpriteID);
end;

function TSpriteConfig.KeyTokenSprite: TSimstraBitmap;
begin
  Result := Sprite(fKeyTokenSpriteID);
end;

procedure TSpriteConfig.LoadFromXml(Node: TDOMNode);
begin
  inherited LoadFromXml(Node);
  fPixelDotSpriteID := ReadAttributeInteger(Node, 'PixelDotSpriteID');
  fColorDefinitionSpriteID := ReadAttributeInteger(Node, 'ColorDefinitionSpriteID');
  fHorizonColorSpriteID := ReadAttributeInteger(Node, 'HorizonColorSpriteID');
  fFlashLightMaskSpriteID := ReadAttributeInteger(Node, 'FlashLightMaskSpriteID');
  fElectronicalClockBodySpriteID := ReadAttributeInteger(Node, 'ElectronicalClockBodySpriteID');
  fElectronicalClockDotSpriteID := ReadAttributeInteger(Node, 'ElectronicalClockDotSpriteID');
  fRelayClockSpriteID := ReadAttributeInteger(Node, 'RelayClockSpriteID');
  fSecondaryClockSpriteID := ReadAttributeInteger(Node, 'SecondaryClockSpriteID');
  fMechanicalClockSpriteID := ReadAttributeInteger(Node, 'MechanicalClockSpriteID');
  fCommunicationPanelSpriteID := ReadAttributeInteger(Node, 'CommunicationPanelSpriteID');
  fHandleFacePlateSpriteID := ReadAttributeInteger(Node, 'HandleFacePlateSpriteID');
  fPanel120SpriteID := ReadAttributeInteger(Node, 'Panel120SpriteID');
  fTokenInstrumentSpriteID := ReadAttributeInteger(Node, 'TokenInstrumentSpriteID');
  fTokenInstrumentDrumExitSpriteID := ReadAttributeInteger(Node, 'TokenInstrumentDrumExitSpriteID');
  fInductorSpriteID := ReadAttributeInteger(Node, 'InductorSpriteID');
  fKeyTokenSpriteID := ReadAttributeInteger(Node, 'KeyTokenSpriteID');
  fTrackForConsistSpriteID := ReadAttributeInteger(Node, 'TrackForConsistSpriteID');
  fPultBankTileListID := ReadAttributeInteger(Node, 'PultBankTileListID');
  fPragotronBankTileListID := ReadAttributeInteger(Node, 'PragotronBankTileListID');
  fDotMatrixTileListID := ReadAttributeInteger(Node, 'DotMatrixTileListID');
  fDifficultyTileListID := ReadAttributeInteger(Node, 'DifficultyTileListID');
  fWorkerFaceTileListID := ReadAttributeInteger(Node, 'WorkerFaceTileListID');
  fRomanSignalDeviceLetterTileListID := ReadAttributeInteger(Node, 'RomanSignalDeviceLetterTileListID');
  fCyrillicSignalDeviceLetterTileListID := ReadAttributeInteger(Node, 'CyrillicSignalDeviceLetterTileListID');
  fCounterTileListID := ReadAttributeInteger(Node, 'CounterTileListID');
  fTokenTileListID := ReadAttributeInteger(Node, 'TokenTileListID');
  fTokenInstrumentDrumTileListID := ReadAttributeInteger(Node, 'TokenInstrumentDrumTileListID');
  fTokenInstrumentNamePlateTileListID := ReadAttributeInteger(Node, 'TokenInstrumentNamePlateTileListID');
  fInductorDirectionHandleTileListID := ReadAttributeInteger(Node, 'InductorDirectionHandleTileListID');
  fInductorHandleTileListID := ReadAttributeInteger(Node, 'InductorHandleTileListID');
  fPultSignalDeviceTileListID := ReadAttributeInteger(Node, 'PultSignalDeviceTileListID');
  fPultIRJTileListID := ReadAttributeInteger(Node, 'PultIRJTileListID');
  fDangerousCargoMarkingTileListID := ReadAttributeInteger(Node, 'DangerousCargoMarkingTileListID');
end;

function TSpriteConfig.MechanicalClockSprite: TSimstraBitmap;
begin
  Result := Sprite(fMechanicalClockSpriteID);
end;

function TSpriteConfig.Panel120Sprite: TSimstraBitmap;
begin
  Result := Sprite(fPanel120SpriteID);
end;

function TSpriteConfig.PixelDotSprite: TSimstraBitmap;
begin
  Result := Sprite(fPixelDotSpriteID);
end;

function TSpriteConfig.PragotronBankTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fPragotronBankTileListID);
end;

function TSpriteConfig.PultBankTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fPultBankTileListID);
end;

function TSpriteConfig.PultEyeSprite(N: Integer): TSimstraBitmap;
begin
  with PultBankTileList do
  begin
    Result := SimstraBitmaps[PultEyeState * TilesCountX + N]
  end;
end;

function TSpriteConfig.PultIRJTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fPultIRJTileListID);
end;

function TSpriteConfig.PultSignalDeviceTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fPultSignalDeviceTileListID);
end;

function TSpriteConfig.RelayClockSprite: TSimstraBitmap;
begin
  Result := Sprite(fRelayClockSpriteID);
end;

function TSpriteConfig.RomanSignalDeviceLetterTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fRomanSignalDeviceLetterTileListID);
end;

function TSpriteConfig.SaveToXML(XML: TXMLDocument; Node: TDOMNode): TDOMElement;
begin
  Result := inherited SaveToXML(XML, Node);
  WriteAttributeInteger(Result, 'PixelDotSpriteID', fPixelDotSpriteID);
  WriteAttributeInteger(Result, 'ColorDefinitionSpriteID', fColorDefinitionSpriteID);
  WriteAttributeInteger(Result, 'HorizonColorSpriteID', fHorizonColorSpriteID);
  WriteAttributeInteger(Result, 'FlashLightMaskSpriteID', fFlashLightMaskSpriteID);
  WriteAttributeInteger(Result, 'ElectronicalClockBodySpriteID', fElectronicalClockBodySpriteID);
  WriteAttributeInteger(Result, 'ElectronicalClockDotSpriteID', fElectronicalClockDotSpriteID);
  WriteAttributeInteger(Result, 'RelayClockSpriteID', fRelayClockSpriteID);
  WriteAttributeInteger(Result, 'SecondaryClockSpriteID', fSecondaryClockSpriteID);
  WriteAttributeInteger(Result, 'MechanicalClockSpriteID', fMechanicalClockSpriteID);
  WriteAttributeInteger(Result, 'CommunicationPanelSpriteID', fCommunicationPanelSpriteID);
  WriteAttributeInteger(Result, 'HandleFacePlateSpriteID', fHandleFacePlateSpriteID);
  WriteAttributeInteger(Result, 'Panel120SpriteID', fPanel120SpriteID);
  WriteAttributeInteger(Result, 'TokenInstrumentSpriteID', fTokenInstrumentSpriteID);
  WriteAttributeInteger(Result, 'TokenInstrumentDrumExitSpriteID', fTokenInstrumentDrumExitSpriteID);
  WriteAttributeInteger(Result, 'InductorSpriteID', fInductorSpriteID);
  WriteAttributeInteger(Result, 'KeyTokenSpriteID', fKeyTokenSpriteID);
  WriteAttributeInteger(Result, 'TrackForConsistSpriteID', fTrackForConsistSpriteID);
  WriteAttributeInteger(Result, 'PultBankTileListID', fPultBankTileListID);
  WriteAttributeInteger(Result, 'PragotronBankTileListID', fPragotronBankTileListID);
  WriteAttributeInteger(Result, 'DotMatrixTileListID', fDotMatrixTileListID);
  WriteAttributeInteger(Result, 'DifficultyTileListID', fDifficultyTileListID);
  WriteAttributeInteger(Result, 'WorkerFaceTileListID', fWorkerFaceTileListID);
  WriteAttributeInteger(Result, 'CounterTileListID', fCounterTileListID);
  WriteAttributeInteger(Result, 'RomanSignalDeviceLetterTileListID', fRomanSignalDeviceLetterTileListID);
  WriteAttributeInteger(Result, 'CyrillicSignalDeviceLetterTileListID', fCyrillicSignalDeviceLetterTileListID);
  WriteAttributeInteger(Result, 'TokenTileListID', fTokenTileListID);
  WriteAttributeInteger(Result, 'TokenInstrumentDrumTileListID', fTokenInstrumentDrumTileListID);
  WriteAttributeInteger(Result, 'TokenInstrumentNamePlateTileListID', fTokenInstrumentNamePlateTileListID);
  WriteAttributeInteger(Result, 'InductorDirectionHandleTileListID', fInductorDirectionHandleTileListID);
  WriteAttributeInteger(Result, 'InductorHandleTileListID', fInductorHandleTileListID);
  WriteAttributeInteger(Result, 'PultSignalDeviceTileListID', fPultSignalDeviceTileListID);
  WriteAttributeInteger(Result, 'PultIRJTileListID', fPultIRJTileListID);
  WriteAttributeInteger(Result, 'DangerousCargoMarkingTileListID', fDangerousCargoMarkingTileListID);
end;

function TSpriteConfig.SecondaryClockSprite: TSimstraBitmap;
begin
  Result := Sprite(fSecondaryClockSpriteID);
end;

class function TSpriteConfig.Sprite(N: Integer): TSimstraBitmap;
begin
  Result := SimstraBitmapProvider[N];
end;

class function TSpriteConfig.TileList(N: Integer): TSimstraBitmapTileList;
begin
  Result := TiledSimstraBitmapProvider.SimstraBitmapTileListList[N];
end;

function TSpriteConfig.TokenInstrumentDrumExitSprite: TSimstraBitmap;
begin
  Result := Sprite(fTokenInstrumentDrumExitSpriteID);
end;

function TSpriteConfig.TokenInstrumentDrumTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fTokenInstrumentDrumTileListID);
end;

function TSpriteConfig.TokenInstrumentNamePlateTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fTokenInstrumentNamePlateTileListID);
end;

function TSpriteConfig.TokenInstrumentSprite: TSimstraBitmap;
begin
  Result := Sprite(fTokenInstrumentSpriteID);
end;

function TSpriteConfig.TokenTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fTokenTileListID);
end;

function TSpriteConfig.TrackForConsistSprite: TSimstraBitmap;
begin
  Result := Sprite(fTrackForConsistSpriteID);
end;

function TSpriteConfig.WorkerFaceTileList: TSimstraBitmapTileList;
begin
  Result := TileList(fWorkerFaceTileListID);
end;

end.
