////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Этот файл - часть проекта Simstra.                                        //
//  Окно «Ведомость парков и путей».                                          //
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

unit StationTrackListUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, Types, MainModelUnit;

type

  { TStationTrackListForm }

  TStationTrackListForm = class(TForm)
    CloseButton: TButton;
    ProfileImage: TImage;
    Label1: TLabel;
    ProfileListBox: TListBox;
    StationTrackListBox: TListBox;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ProfileListBoxClick(Sender: TObject);
    procedure StationTrackListBoxClick(Sender: TObject);
    procedure StationTrackListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
  private
    function ProfileElementSelected: Boolean;
    function SelectedTrack: TTrack;
    function TrackSelected: Boolean;
  public
  end;

var
  StationTrackListForm: TStationTrackListForm;

implementation

{$R *.lfm}

uses
  BasicObjectsUnit, ConstantsUnit, GameUnit;

{ TStationTrackListForm }

procedure TStationTrackListForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TStationTrackListForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

procedure TStationTrackListForm.FormCreate(Sender: TObject);
begin
  StationTrackListForm := Self;
  with StationTrackListBox do
  begin
    Font.Assign(StaticData.ObjectListBoxConfig.Font);
    TrackLayout.TrackList.FillObjectsList(Items, 9, nil);
  end;
  ProfileListBox.Font.Assign(StaticData.ObjectListBoxConfig.Font);
  with ProfileImage.Canvas do
  begin
    Brush.Color := clBlack;
    Pen.Color := clVisInformGreen;
    Font.Assign(StationTrackListBox.Font);
  end;
end;

procedure TStationTrackListForm.FormDestroy(Sender: TObject);
begin
  StationTrackListForm := nil;
end;

function TStationTrackListForm.ProfileElementSelected: Boolean;
begin
  Result := (ProfileListBox.ItemIndex > -1);
end;

procedure TStationTrackListForm.ProfileListBoxClick(Sender: TObject);
begin
  if ProfileElementSelected then
  begin
    with SelectedTrack.ProfileElementList do
    begin
      SelectItem(ProfileListBox.Items.Objects[ProfileListBox.ItemIndex] as TFlaggedObject);
      DrawAll(ProfileImage.Canvas);
    end;
  end;
end;

function TStationTrackListForm.SelectedTrack: TTrack;
begin
  with StationTrackListBox do
  begin
    Result := Items.Objects[ItemIndex] as TTrack;
  end;
end;

procedure TStationTrackListForm.StationTrackListBoxClick(Sender: TObject);
begin
  if TrackSelected then
  begin
    with SelectedTrack, ProfileElementList do
    begin
      FillObjectsList(ProfileListBox.Items, 10, nil);
      DeselectItem;
      with ProfileImage do
      begin
        Canvas.FillRect(0, 0, Width, Height);
        DrawAll(Canvas);
        Visible := True;
      end;
    end;
  end else
  begin
    ProfileListBox.Clear;
    ProfileImage.Visible := False;
  end;
end;

procedure TStationTrackListForm.StationTrackListBoxDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
begin
  TFlaggedObject.DrawListBoxItem(StationTrackListBox, ARect, Index, 9);
end;

function TStationTrackListForm.TrackSelected: Boolean;
begin
  with StationTrackListBox do
  begin
    Result := (ItemIndex > -1) and Assigned(Items.Objects[ItemIndex]);
  end;
end;

end.

