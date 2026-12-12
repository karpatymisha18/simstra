////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Светофоры».                                                         //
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

unit InterlockingSignalDeviceListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, BasicObjectsUnit;

type

  { TInterlockingSignalDeviceListForm }

  TInterlockingSignalDeviceListForm = class(TForm)
    CloseButton: TButton;
    SignalDeviceImage: TImage;
    InfoGroupBox: TGroupBox;
    InfoListBox: TListBox;
    HighLightButton: TButton;
    SignalDeviceListBox: TListBox;
    SignalDeviceListGroupBox: TGroupBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HighLightButtonClick(Sender: TObject);
    procedure SignalDeviceListBoxClick(Sender: TObject);
    procedure SignalDeviceListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
    fAuraFrame: TSimstraBitmap;
    fFrame: TSimstraBitmap;
  protected
    property AuraFrame: TSimstraBitmap read fAuraFrame;
    property Frame: TSimstraBitmap read fFrame;
  public
    procedure RefreshList;
  end;

var
  InterlockingSignalDeviceListForm: TInterlockingSignalDeviceListForm;

implementation

{$R *.lfm}

uses
  GameUnit, MainModelUnit;

{ TInterlockingSignalDeviceListForm }

procedure TInterlockingSignalDeviceListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TInterlockingSignalDeviceListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TInterlockingSignalDeviceListForm.FormCreate(Sender: TObject);
begin
  InterlockingSignalDeviceListForm := Self;
  with SignalDeviceListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    MainModel.SignalDeviceList.FillObjectsList(Items, 7, nil);
  end;
  InfoListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  with SignalDeviceImage do
  begin
    fAuraFrame := TSimstraBitmap.Create(Width, Height);
    fFrame := TSimstraBitmap.Create(Width, Height);
  end;
  RefreshList;
end;

procedure TInterlockingSignalDeviceListForm.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fAuraFrame);
  FreeAndNil(fFrame);
  InterlockingSignalDeviceListForm := nil;
end;

procedure TInterlockingSignalDeviceListForm.HighLightButtonClick(Sender: TObject);
begin
  Pult.PultCellList.FindCells(MainModel.SignalDeviceList.SelectedItem);
end;

procedure TInterlockingSignalDeviceListForm.RefreshList;
var
  S: TSignalDevice;
begin
  with SignalDeviceListBox do
  begin
    if ItemIndex > -1 then
    begin
      HighLightButton.Enabled := True;
      with MainModel.SignalDeviceList do
      begin
        SelectItem(SignalDeviceListBox.Items.Objects[ItemIndex] as TFlaggedObject);
        S := SelectedItem;
        with S do
        begin
          FillInfo(InfoListBox.Items);
          SignalDeviceConfig.DrawSignalDevice(S, AuraFrame, Frame);
        end;
      end;
      Frame.Draw(SignalDeviceImage.Canvas, 0, 0, True);
      SignalDeviceImage.Invalidate;
    end;
    Invalidate;
  end;
end;

procedure TInterlockingSignalDeviceListForm.SignalDeviceListBoxClick( Sender: TObject);
begin
  RefreshList;
end;

procedure TInterlockingSignalDeviceListForm.SignalDeviceListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(SignalDeviceListBox, ARect, Index, 7);
end;

end.

