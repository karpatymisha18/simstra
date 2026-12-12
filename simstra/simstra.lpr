////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Simstra - Симулятор станционной работы.                                   //
//                                                                            //
//  copyright © 2011-2021 Timas S. Adamaitis <trainmania@yandex.ru>           //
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

program Simstra;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
    {$DEFINE UseCThreads}
    cthreads,
  {$ENDIF}
  {$IFDEF WIN64}
    {$DEFINE MSWINDOWS}
  {$ENDIF}

  Interfaces, // this includes the LCL widgetset
  Forms, lazcontrols, lhelpcontrolpkg, MainUnit, AboutUnit, ColoredNoteBookUnit,
  ControlBoardUnit, GameCheckUnit, InterlockingSealsUnit,
  InterlockingSectionListUnit, InterlockingSignalDeviceListUnit, MapUnit,
  NeighbouringTrackUnit, PowerPanelListUnit, StationTrackListUnit,
  TimeCalculatorUnit, VehicleNumbersUnit, InterlockingSwitchListUnit,
  PlatformItemListUnit, InterlockingCrossingListUnit, InventoryTokenListUnit,
  OversizedIRJListUnit, AutoReturnTimingDeviceListUnit,
  LockingConditionListUnit, DangerousGroupListUnit, CargoGroup2ListUnit, CargoGroup3ListUnit;

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.

