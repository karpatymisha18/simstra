////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Модуль вспомогательной логики.                                            //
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
unit Logic;

interface

uses
  Types, Graphics, SysUtils, laz2_DOM;

type
  TColorDynArray = array of TColor;

  TDoublePoint = packed record
    X: Double;
    Y: Double;
  end;

  TDoublePoint3d = packed record
    X: Double;
    Y: Double;
    Z: Double;
  end;

  THSB = packed record
    Hue, Saturnation, Brightness: Double;
  end;

  THSL = packed record
    Hue, Saturnation, Lightness: Double;
  end;

function PointsEqual(const P1, P2: TSmallPoint): Boolean; overload;
function PointsEqual(const P1, P2: TPoint): Boolean; overload;
function PointsEqual(const P1, P2: TDoublePoint): Boolean; overload;
function PointsEqual(const P1, P2: TDoublePoint3d): Boolean; overload;

function DoublePoint(AX, AY: Double): TDoublePoint;
function DoublePoint3d(AX, AY, AZ: Double): TDoublePoint3d;

function ABxCx2(A, B, C, X: Double): Double;
function StraightLineInterpolation(X1, Y1, X2, Y2, X: Double): Double;
function Intersection(P1, P2, P3, P4: TDoublePoint): Boolean;

function IntToBin(Value: Int64; Digits: Integer): String;

function Percentage(Value, Value100: Int64): Double; overload;
function Percentage(Value, Value100: Double): Double; overload;

function Distance(P1, P2: TSmallPoint): Double; overload;
function Distance(P1, P2: TPoint): Double; overload;
function Distance(P1, P2: TDoublePoint): Double; overload;

function IntersectionAngle(P1, P2: TDoublePoint): Double;

function MidPoint(P1, P2: TDoublePoint): TDoublePoint;

function Chance(I: Integer): Boolean;

function RotateDec(var X: SmallInt; AMin, AMax: SmallInt): Boolean;
function RotateInc(var X: SmallInt; AMin, AMax: SmallInt): Boolean;

procedure AddInRange(var X: SmallInt; Delta, AMax: SmallInt); overload;
procedure AddInRange(var X: Integer; Delta, AMax: Integer); overload;
procedure SubInRange(var X: SmallInt; Delta, AMin: SmallInt); overload;
procedure SubInRange(var X: Integer; Delta, AMin: Integer); overload;

function InRect(X, Y, MaxX, MaxY: Integer): Boolean;

function WordCase0(N: Integer; const S: String; D: SmallInt): String;
function WordCase1(N: Integer; const S: String; D: SmallInt): String;
function WordCase1Str(N: Integer; const S: String; D: SmallInt; Female: Boolean): String;
function WordCase2(N: Integer; const S1: String; D1: SmallInt; const S2: String; D2: SmallInt): String;
function WordCase2Str(N: Integer; const S1: String; D1: SmallInt; const S2: String; D2: SmallInt; Female: Boolean): String;

function CountToStr(I: Integer; Female: Boolean): String;
function OneOrMany(Count: Integer; const S1, S2: String): String;

function UTF8PosInLetters(const S: String; StartCharIndex: Integer; const SearchInText: String): Integer;

procedure RGBToHSBL(Color: TColor; out H, S1, S2, B, L: Double);
function HSBLToRGB(H, S, B, L: Double): TColor;
function RGBToHSB(Color: TColor): THSB;
function HSBToRGB(HSB: THSB): TColor;
function RGBToHSL(Color: TColor): THSL;
function HSLToRGB(HSL: THSL): TColor;

function ShiftSaturnationViaHSB(Color: TColor; Delta: Double): TColor;
function ShiftBrightnessViaHSB(Color: TColor; Delta: Double): TColor;
function ShiftSaturnationViaHSL(Color: TColor; Delta: Double): TColor;
function ShiftLightnessViaHSL(Color: TColor; Delta: Double): TColor;

function CorrectlyImageBackGroundColor: Longint;

procedure DeleteCommentsFromXML(Node: TDOMNode);

function CalculateVehicleNumberCheckDigit(Number: Int64; Count: Integer): Int64;
function VehicleNumber7to8(Number: Integer): Integer;
function IsVehicleNumberValid(Number: Int64; Count: Integer): Boolean;
function VehicleNumber7ToStr(Number: Integer): String;
function VehicleNumber8ToStr(Number: Integer): String;
procedure VehicleNumber8To2Str(Number: Integer; out Str1, Str2: String);
function GenerateVehicleNumber7(MinDigits, MaxDigits: Integer): Integer;
function GenerateVehicleNumber8(MinDigits, MaxDigits :Integer) :Integer;

function CalculateCargoCode(Number: Int64): Int64;
function IsCargoCodeValid(Number: Int64): Boolean;

implementation

uses
  Math, Classes, StrUtils, LazUTF8;

type
  ETripletError = class(Exception);
  ECountError = class(Exception);

const
  WordCaseArray: array[0 .. 13, 0 .. 2] of String = (
    ('', 'а', 'ы'),
    ('ок', 'ки', 'ок'),
    ('', 'ы', ''),
    ('ых', 'ой', 'ых'),
    ('ков', 'ок', 'ка'),
    ('', 'и', ''),
    ('ов', '', 'а'),
    ('ых', 'ый', 'ых'),
    ('ых', 'ая', 'ых'),
    ('о', 'а', 'о'),
    ('ок', 'ка', 'ки'), { 10 }
    ('', 'а', 'и'),
    ('ей', 'ь', 'я'),
    ('й', 'я', 'и'));

  TripletToStr100: array[0 .. 9] of String = (
  '',
  'сто ',
  'двести ',
  'триста ',
  'четыреста ',
  'пятьсот ',
  'шестьсот ',
  'семьсот ',
  'восемьсот ',
  'девятьсот ');

  TripletToStr20: array[2 .. 9] of String = (
  'двадцать ',
  'тридцать ',
  'сорок ',
  'пятьдесят ',
  'шестьдесят ',
  'семьдесят ',
  'восемьдесят ',
  'девяносто ');

  TripletToStr11: array[11 .. 19] of String = (
  'один',
  'две',
  'три',
  'четыр',
  'пят',
  'шест',
  'сем',
  'восем',
  'девят');

  TripletToStr3: array[3 .. 9] of String = (
  'три ',
  'четыре ',
  'пять ',
  'шесть ',
  'семь ',
  'восемь ',
  'девять ');

{ Points with Double type coordinates }

function PointsEqual(const P1, P2: TSmallPoint): Boolean;
begin
  Result := (P1.X = P2.X) and (P1.Y = P2.Y);
end;

function PointsEqual(const P1, P2: TPoint): Boolean;
begin
  Result := (P1.X = P2.X) and (P1.Y = P2.Y);
end;

function PointsEqual(const P1, P2: TDoublePoint): Boolean;
begin
  Result := (P1.X = P2.X) and (P1.Y = P2.Y);
end;

function PointsEqual(const P1, P2: TDoublePoint3d): Boolean;
begin
  Result := (P1.X = P2.X) and (P1.Y = P2.Y) and (P1.Z = P2.Z);
end;

function DoublePoint(AX, AY: Double): TDoublePoint;
begin
  with Result do
  begin
    X := AX;
    Y := AY;
  end;
end;

function DoublePoint3d(AX, AY, AZ: Double): TDoublePoint3d;
begin
  with Result do
  begin
    X := AX;
    Y := AY;
    Z := AZ;
  end;
end;

{ Logic }

function ABxCx2(A, B, C, X: Double): Double;
begin
  Result := A + B * X + C * Sqr(X);
end;

function StraightLineInterpolation(X1, Y1, X2, Y2, X: Double): Double;
begin
  if X1 = X2 then
  begin
    Result := X1;
  end else
  begin
    Result := Y2 - (Y2 - Y1) * (X2 - X) / (X2 - X1);
  end;
end;

function Intersection(P1, P2, P3, P4: TDoublePoint): Boolean;
begin
  Result := (((P4.X - P3.X) * (P1.Y - P3.Y) - (P4.Y - P3.Y) * (P1.X - P3.X)) *
  ((P4.X - P3.X) * (P2.Y - P3.Y) - (P4.Y-P3.Y) * (P2.X - P3.X)) < 0)
  and (((P2.X - P1.X) * (P3.Y - P1.Y) - (P2.Y - P1.Y) * (P3.X - P1.X)) *
  ((P2.X - P1.X) * (P4.Y - P1.Y) - (P2.Y - P1.Y) * (P4.X-P1.X)) < 0);
end;

function IntToBin(Value: Int64; Digits: Integer): String;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to Pred(Digits) do
  begin
    Result := Format('%s%s', [IfThen((Value and 1) > 0, '1', '0'), Result]);
    Value := Value shr 1;
  end;
end;

function Percentage(Value, Value100: Int64): Double;
begin
  Result := 100 / Value100 * Value;
end;

function Percentage(Value, Value100: Double): Double;
begin
  Result := 100 / Value100 * Value;
end;

function Distance(P1, P2: TSmallPoint): Double;
begin
  Result := Hypot(P1.X - P2.X, P1.Y - P2.Y);
end;

function Distance(P1, P2: TPoint): Double;
begin
  Result := Hypot(P1.X - P2.X, P1.Y - P2.Y);
end;

function Distance(P1, P2: TDoublePoint): Double;
begin
  Result := Hypot(P1.X - P2.X, P1.Y - P2.Y);
end;

function IntersectionAngle(P1, P2: TDoublePoint): Double;
begin
  Result := Arccos(Abs(P1.X * P2.X + P1.Y * P2.Y) / (Sqrt(Sqr(P1.X) + Sqr(P1.Y)) * Sqrt(Sqr(P2.X) + Sqr(P2.Y))));
  if IsNaN(Result) then
  begin
    Result := 0;
  end;
end;

function MidPoint(P1, P2: TDoublePoint): TDoublePoint;
begin
  with Result do
  begin
    X := (P1.X + P2.X) / 2;
    Y := (P1.Y + P2.Y) / 2;
  end;
end;

function Chance(I: Integer): Boolean;
begin
  Result := (Random(I) = 0);
end;

function RotateDec(var X: SmallInt; AMin, AMax: SmallInt): Boolean;
begin
  X := IfThen(X > AMin, X - 1, AMax);
  Result := (X = AMax);
end;

function RotateInc(var X: SmallInt; AMin, AMax: SmallInt): Boolean;
begin
  X := IfThen(X < AMax, X + 1, AMin);
  Result := (X = AMin);
end;

procedure AddInRange(var X: SmallInt; Delta, AMax: SmallInt);
begin
  X := Min(X + Delta, AMax);
end;

procedure AddInRange(var X: Integer; Delta, AMax: Integer);
begin
  X := Min(X + Delta, AMax);
end;

procedure SubInRange(var X: SmallInt; Delta, AMin: SmallInt);
begin
  X := Max(X - Delta, AMin);
end;

procedure SubInRange(var X: Integer; Delta, AMin: Integer);
begin
  X := Max(X - Delta, AMin);
end;

function InRect(X, Y, MaxX, MaxY: Integer): Boolean;
begin
  Result := InRange(X, 0, MaxX - 1) and InRange(Y, 0, MaxY - 1);
end;

{ Word Case }

function WordCase0(N: Integer; const S: String; D: SmallInt): String;
var
  A: SmallInt;
begin
  case N mod 100 of
  1, 21, 31, 41, 51, 61, 71, 81, 91:
    begin
      A := 1;
    end;
  2..4, 22..24, 32..34, 42..44, 52..54, 62..64, 72..74, 82..84, 92..94:
    begin
      A := 2;
    end;
    else
    begin
      A := 0;
    end;
  end;
  Result := Format('%s%s', [S, WordCaseArray[D, A]]);
end;

function WordCase1(N: Integer; const S: String; D: SmallInt): String;
begin
  Result := Format('%d %s', [N, WordCase0(N, S, D)]);
end;

function WordCase1Str(N: Integer; const S: String; D: SmallInt; Female: Boolean): String;
begin
  Result := Format('%s%s', [CountToStr(N, Female), WordCase0(N, S, D)]);
end;

function WordCase2(N: Integer; const S1: String; D1: SmallInt; const S2: String; D2: SmallInt): String;
begin
  Result := Format('%d %s %s', [N, WordCase0(N, S1, D1), WordCase0(N, S2, D2)]);
end;

function WordCase2Str(N: Integer; const S1: String; D1: SmallInt; const S2: String; D2: SmallInt; Female: Boolean): String;
begin
  Result := Format('%s%s %s', [CountToStr(N, Female), WordCase0(N, S1, D1), WordCase0(N, S2, D2)]);
end;

function TripletToStr(I: Integer; Female: Boolean): String;
var
  K1, K2: Integer;
begin
  if I > 999 then
  begin
    raise ETripletError.CreateFmt('Triplet is too big (%d)', [I]);
  end;
  Result := TripletToStr100[I div 100];
  K1 := I mod 100;
  case K1 of
  10:
    begin
      Result := Format('%s%s', [Result, 'десять ']);
    end;
  11..19:
    begin
      Result := Format('%s%s%s', [Result, TripletToStr11[K1], 'надцать ']);
    end;
  else
    begin
      K2 := K1 div 10;
      if K2 in [2..9] then
      begin
        Result := Format('%s%s', [Result, TripletToStr20[K2]]);
      end;
      K2 := K1 mod 10;
      case K2 of
      1:
        begin
          Result := Format('%s%s', [Result, IfThen(Female, 'одна ', 'один ')]);
        end;
      2:
        begin
          Result := Format('%s%s', [Result, IfThen(Female, 'две ', 'два ')]);
        end;
      3..9:
        begin
          Result := Format('%s%s', [Result, TripletToStr3[K2]]);
        end;
      end;
    end;
  end;
end;

function CountToStr(I: Integer; Female: Boolean): String;
var
  K: Integer;
begin
  if I = 0 then
  begin
    Result := 'ноль ';
  end else
  begin
    if I > 999999999 then
    begin
      raise ECountError.CreateFmt('Count is too big (%d)', [I]);
    end else
    begin
      K := I div 1000000;
      if K > 0 then
      begin
        Result := Format('%s%s ', [TripletToStr(K, False), WordCase0(K, 'миллион', 6)]);
      end else
      begin
        Result := '';
      end;
      K := I mod 1000000 div 1000;
      if K > 0 then
      begin
        Result := Format('%s%s%s ', [Result, TripletToStr(K, True), WordCase0(K, 'тысяч', 11)]);
      end;
      K := I mod 1000;
      if K > 0 then
      begin
        Result := Format('%s%s', [Result, TripletToStr(K, Female)]);
      end;
    end;
  end;
end;

function OneOrMany(Count: Integer; const S1, S2: String): String;
begin
  Result := IfThen(Count = 1, S1, S2);
end;

function UTF8PosInLetters(const S: String; StartCharIndex: Integer; const SearchInText: String): Integer;
begin
  Result := UTF8Pos(UTF8Copy(S, StartCharIndex, 1), SearchInText);
end;

{ RGB <> HSB }

procedure RGBToHSBL(Color: TColor; out H, S1, S2, B, L: Double);
var
  MinRGB, MaxRGB, Delta, D: Double;
  Rr, Gg, Bb: Double;
begin
  Rr := Red(Color) / 255;
  Gg := Green(Color) / 255;
  Bb := Blue(Color) / 255;
  MinRGB := Min(Min(Rr, Gg), Bb);
  MaxRGB := Max(Max(Rr, Gg), Bb);
  Delta := MaxRGB - MinRGB;
  L := (MaxRGB + MinRGB) / 2;
  D := MaxRGB - MinRGB;
  B := MaxRGB;
  if L < 0.5 then
  begin
    S2 := D / (MaxRGB + MinRGB);
  end
  else begin
    if MaxRGB + MinRGB = 2 then
    begin
      S2 := 0;
    end else
    begin
      S2 := D / (2 - MaxRGB - MinRGB);
    end;
  end;
  if Delta = 0 then
  begin
    S1 := 0;
    H := 0;
  end else
  begin
    if MaxRGB = Rr then
    begin
      H := (Gg - Bb) / Delta;
    end else
    begin
      if MaxRGB = Gg then
      begin
        H := 2 + (Bb - Rr) / Delta;
      end else
      begin
        if MaxRGB = Bb then
        begin
          H := 4 + (Rr - Gg) / Delta;
        end;
      end;
    end;
    if H < 0 then
    begin
      H := H + 6;
    end;
    H := H * 60;
    S1 := Delta / MaxRGB;
  end;
end;

function HSBLToRGB(H, S, B, L: Double): TColor;
var
  Hi: Integer;
  F, P, Q, T, Rr, Gg, Bb: Double;
begin
  B := EnsureRange(B, 0, 1);
  S := EnsureRange(S, 0, 1);
  L := EnsureRange(L, 0, 1);
  Hi := (Floor(H) div 60) mod 6;
  F := H / 60 - (Floor(H) div 60);
  if L > 0 then
  begin
    B := L + S * Min(L, 1 - L);
    if B = 0 then
    begin
      S := 0;
    end else
    begin
      S := 2 * (1 - L / B);
    end;
  end;
  P := B * (1 - S);
  Q := B * (1 - F * S);
  T := B * (1 - (1 - F) * S);
  case Hi of
  0:
    begin
      Rr := B;
      Gg := T;
      Bb := P;
    end;
  1:
    begin
      Rr := Q;
      Gg := B;
      Bb := P;
    end;
  2:
    begin
      Rr := P;
      Gg := B;
      Bb := T;
    end;
  3:
    begin
      Rr := P;
      Gg := Q;
      Bb := B;
    end;
  4:
    begin
      Rr := T;
      Gg := P;
      Bb := B;
    end;
  5:
    begin
      Rr := B;
      Gg := P;
      Bb := Q;
    end;
  else
    begin
      Rr := 0;
      Gg := 0;
      Bb := 0;
    end;
  end;
  Result := RGBToColor(Round(Rr * 255), Round(Gg * 255), Round(Bb * 255));
end;

function RGBToHSB(Color: TColor): THSB;
var
  Temp1, Temp2: Double;
begin
  with Result do
  begin
    RGBToHSBL(Color, Hue, Saturnation, Temp1, Brightness, Temp2);
  end;
end;

function HSBToRGB(HSB: THSB): TColor;
begin
  with HSB do
  begin
    Result := HSBLToRGB(Hue, Saturnation, Brightness, 0);
  end;
end;

function RGBToHSL(Color: TColor): THSL;
var
  Temp1, Temp2: Double;
begin
  with Result do
  begin
    RGBToHSBL(Color, Hue, Temp1, Saturnation, Temp2, Lightness);
  end;
end;

function HSLToRGB(HSL: THSL): TColor;
begin
  with HSL do
  begin
    Result := HSBLToRGB(Hue, Saturnation, 0, Lightness);
  end;
end;

function ShiftSaturnationViaHSB(Color: TColor; Delta: Double): TColor;
var
  HSB: THSB;
begin
  HSB := RGBToHSB(Color);
  HSB.Saturnation := HSB.Saturnation + Delta;
  Result := HSBToRGB(HSB);
  if Result = clBlack then
  begin
    Result := RGBToColor(1, 1, 1);
  end;
end;

function ShiftBrightnessViaHSB(Color: TColor; Delta: Double): TColor;
var
  HSB: THSB;
begin
  HSB := RGBToHSB(Color);
  HSB.Brightness := HSB.Brightness + Delta;
  Result := HSBToRGB(HSB);
  if Result = clBlack then
  begin
    Result := RGBToColor(1, 1, 1);
  end;
end;

function ShiftSaturnationViaHSL(Color: TColor; Delta: Double): TColor;
var
  HSL: THSL;
begin
  HSL := RGBToHSL(Color);
  HSL.Saturnation := HSL.Saturnation + Delta;
  Result := HSLToRGB(HSL);
  if Result = clBlack then
  begin
    Result := RGBToColor(1, 1, 1);
  end;
end;

function ShiftLightnessViaHSL(Color: TColor; Delta: Double): TColor;
var
  HSL: THSL;
begin
  HSL := RGBToHSL(Color);
  HSL.Lightness := HSL.Lightness + Delta;
  Result := HSLToRGB(HSL);
  if Result = clBlack then
  begin
    Result := RGBToColor(1, 1, 1);
  end;
end;

function CorrectlyImageBackGroundColor: Longint;
begin
  {$IFDEF MSWINDOWS}
  Result := ColorToRGB(clMenu);
  {$ENDIF}
  {$IFDEF UNIX}
  Result := ColorToRGB(clBackground);
  {$ENDIF}
end;

{ XML }

procedure DeleteCommentsFromXML(Node: TDOMNode);
var
  Child, CommentChild: TDOMNode;
begin
  Child := Node.FirstChild;
  while Assigned(Child) do
  begin
    if Child.NodeType = COMMENT_NODE then
    begin
      CommentChild := Child;
      Child := CommentChild.NextSibling;
      CommentChild.Free;
    end else
    begin
      if Child.HasChildNodes then
      begin
        DeleteCommentsFromXML(Child);
      end;
      Child := Child.NextSibling;
    end;
  end;
end;

{ Luhn algorithm functions }

function CalculateVehicleNumberCheckDigit(Number: Int64; Count: Integer): Int64;
const
  ASummOfDigits : array [0 .. 9] of byte = (0, 2, 4, 6, 8, 1, 3, 5, 7, 9);
var
  I: Integer;
  N, M: Int64;
begin
  Result := 120;
  N := Number;
  for I := 1 to Pred(Count) do
  begin
    N := N div 10;
    M := N mod 10;
    Dec(Result, IfThen(Odd(I), ASummOfDigits[M], M));
  end;
  Result := Result mod 10;
  Inc(Result, (Number div 10) * 10);
end;

function VehicleNumber7to8(Number: Integer): Integer;
begin
  Result := CalculateVehicleNumberCheckDigit(Number * 10, 8);
end;

function IsVehicleNumberValid(Number: Int64; Count: Integer): Boolean;
begin
  Result := (Number = CalculateVehicleNumberCheckDigit(Number, Count));
end;

function VehicleNumber7ToStr(Number: Integer): String;
begin
  Result := Format('%.3d-%.4d', [Number div 10000, Number mod 10000]);
end;

function VehicleNumber8ToStr(Number: Integer): String;
begin
  Result := Format('%.8d', [Number]);
end;

procedure VehicleNumber8To2Str(Number: Integer; out Str1, Str2: String);
begin
  Str1 := Format('%.3d', [Number div 100000]);
  Str2 := Format('%.5d', [Number mod 100000]);
end;

function GenerateVehicleNumber7(MinDigits, MaxDigits: Integer): Integer;
var
  I, M1, M2: Integer;
  A: array [1 .. 7] of Byte;
begin
  Result := 0;
  for I := 7 downto 1 do
  begin
    M1 := MinDigits mod 10;
    M2 := MaxDigits mod 10;
    A[I] := IfThen(M1 = M2, M1, Random(M2 - M1 + 1) + M1);
    MinDigits := MinDigits div 10;
    MaxDigits := MaxDigits div 10;
  end;
  for I := 1 to 7 do
  begin
    Inc(Result, A[I]);
    if I <> 7 then
    begin
      Result := Result * 10;
    end
  end;
end;

function GenerateVehicleNumber8(MinDigits, MaxDigits :Integer) :Integer;
begin
  Result := VehicleNumber7to8(GenerateVehicleNumber7(MinDigits div 10, MaxDigits div 10));
end;

{ Cargo code functions }

function CalculateCargoCode(Number: Int64): Int64;
var
  I: Integer;
  N: Int64;
begin
  Result := 0;
  N := Number;
  for I := 5 downto 1 do
  begin
    N := N div 10;
    Inc(Result, (N mod 10) * I);
  end;
  Result := Result mod 11;
  if Result = 10 then
  begin
    Result := 0;
    N := Number;
    for I := 5 downto 1 do
    begin
      N := N div 10;
      Inc(Result, (N mod 10) * (2 + I));
    end;
    Result := Result mod 11;
    if Result = 10 then
    begin
      Result := 0;
    end;
  end;
  Inc(Result, (Number div 10) * 10);
end;

function IsCargoCodeValid(Number: Int64): Boolean;
begin
  Result := (Number = CalculateCargoCode(Number));
end;

{ Other }

function Erlang(L: Double; K: Integer; T: Double): Double;
var
  I: Integer;
  S: Double;
begin
  S :=  0;
  for I := 1 to K do
  begin
    S := S + Ln(Random);
  end;
  Result := -T / (K * L) * S;
end;

initialization

begin
  Randomize;
end;

end.
