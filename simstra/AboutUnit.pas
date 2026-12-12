////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «О программе».                                                       //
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

unit AboutUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;

type

  { TAboutForm }

  TAboutForm = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
  public
  end;

var
  AboutForm: TAboutForm;

implementation

{$R *.lfm}

uses
  CellBoard, MainUnit;

{ TAboutForm }

procedure TAboutForm.FormCreate(Sender: TObject);
const
  StringCount = 11;
  A: array[0..StringCount] of String =(
  '      Симулятор станционной работы «Симстра». Сборка %.4d.',
  '          Copyright (c) Timas S. Adamaitis, 2011-2024.',
  'Распространяется по лицензии GNU GPL версии 3 или более поздней.',
  '     Ссылку на исходный код можно получить у автора проекта,',
  '       написав по электронной почте: trainmania@yandex.ru.',
  '     Не рекомендуется детям до 16 лет, беременным женщинам,',
  '     слабонервным и психически неуравновешенным личностям!',
  'Имена смежных работников, названия станций, нумерация, маршруты',
  ' следования и расписания поездов, сигнализация, устройства СЦБ,',
  ' аппараты управления, характеристики подвижного состава, грузы,',
  ' регламент переговоров и алгоритмы работы являются вымышленными.',
  ' Совпадения случайны и не имеют никакого логического объяснения!');
var
  C: TPragotronBoard;
  I: Integer;
begin
  AboutForm := Self;
  C := TPragotronBoard.Create(Self, 64, Succ(StringCount));
  with C do
  begin
    Parent := Self;
    WriteLine(0, Format(A[0], [MainForm.ProgramVersion.Build]));
    for I := 1 to StringCount do
    begin
      WriteLine(I, A[I]);
    end;
  end;
end;

procedure TAboutForm.FormDestroy(Sender: TObject);
begin
  AboutForm := nil;
end;

end.

