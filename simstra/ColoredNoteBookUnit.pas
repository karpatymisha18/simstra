////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Блокнот».                                                           //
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

unit ColoredNoteBookUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, CellBoard, GameUnit;

type

  { TColoredNoteBookForm }

  TColoredNoteBookForm = class(TForm)
    AutoOpenCheckBox: TCheckBox;
    ClearButton: TButton;
    CloseButton: TButton;
    PresettedColorRadioGroup: TRadioGroup;
    procedure AutoOpenCheckBoxChange(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PresettedColorRadioGroupClick(Sender: TObject);
  private
    procedure CreateVisInformBoards;
  protected
    VisInformBoardText: TVisInformBoardText;
  public
    procedure ToObject(N: TColoredNoteBook);
  end;

var
  ColoredNoteBookForm: TColoredNoteBookForm;

implementation

{$R *.lfm}

uses
  ConstantsUnit;

{ TColoredNoteBookForm }

procedure TColoredNoteBookForm.AutoOpenCheckBoxChange(Sender: TObject);
begin
  Game.ColoredNoteBook.IfThenState(AutoOpenCheckBox.Checked, cnbAutoOpen);
end;

procedure TColoredNoteBookForm.ClearButtonClick(Sender: TObject);
begin
  with VisInformBoardText do
  begin
    ClearBoard;
    SetFocus;
  end;
end;

procedure TColoredNoteBookForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TColoredNoteBookForm.CreateVisInformBoards;
begin
  VisInformBoardText := TVisInformBoardText.Create(Self, 40, 25);
  with VisInformBoardText do
  begin
    Parent := Self;
    SetBounds(16, 16, 800, 700);
    FromObject(Game.ColoredNoteBook);
  end;
  PresettedColorRadioGroup.ItemIndex := Game.ColoredNoteBook.NewColorIndex;
  AutoOpenCheckBox.Checked := Game.ColoredNoteBook.GetStateOr(cnbAutoOpen);
end;

procedure TColoredNoteBookForm.FormActivate(Sender: TObject);
begin
  VisInformBoardText.SetFocus;
end;

procedure TColoredNoteBookForm.FormCreate(Sender: TObject);
begin
  ColoredNoteBookForm := Self;
  CreateVisInformBoards;
end;

procedure TColoredNoteBookForm.FormDestroy(Sender: TObject);
begin
  ColoredNoteBookForm := nil;
end;

procedure TColoredNoteBookForm.PresettedColorRadioGroupClick(Sender: TObject);
begin
  with VisInformBoardText do
  begin
    CursorColor := VisInformColors[PresettedColorRadioGroup.ItemIndex];
    if Self.Active then
    begin
      SetFocus;
    end;
  end;
end;

procedure TColoredNoteBookForm.ToObject(N: TColoredNoteBook);
begin
  N.NewColorIndex := PresettedColorRadioGroup.ItemIndex;
  VisInformBoardText.ToObject(N);
end;

end.

