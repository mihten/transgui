{*************************************************************************************
  This file is part of Transmission Remote GUI.
  Copyright (c) 2025 by Daniel Kamil Kozar

  Transmission Remote GUI is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  Transmission Remote GUI is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  In addition, as a special exception, the copyright holders give permission to
  link the code of portions of this program with the
  OpenSSL library under certain conditions as described in each individual
  source file, and distribute linked combinations including the two.

  You should have received a copy of the GNU General Public License
  along with Transmission Remote GUI; if not, write to the Free Software
  Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA
*************************************************************************************}

unit ConnOptionsSavedFoldersFrame;

{$mode ObjFPC}{$H+}{$J-}

interface

uses
  Classes, SysUtils, LResources, Forms, Controls, Graphics, Dialogs, StdCtrls,
  Spin, Utils;

type

  { TConnOptionsSavedFoldersFrame }

  TConnOptionsSavedFoldersFrame = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    maxDaysSpinEdit: TSpinEdit;
  private

  public
    procedure LoadConnSettings(const Section: string; Ini: TIniFileUtf8);
    procedure SaveConnSettings(const Section: string; Ini: TIniFileUtf8);
    function IsConnSettingsChanged(const Section: string; Ini: TIniFileUtf8) : Boolean;

  end;

implementation

procedure TConnOptionsSavedFoldersFrame.LoadConnSettings(const Section: string; Ini: TIniFileUtf8);
begin
  raise Exception.Create('not implemented');
end;

procedure TConnOptionsSavedFoldersFrame.SaveConnSettings(const Section: string; Ini: TIniFileUtf8);
begin
  raise Exception.Create('not implemented');
end;

function TConnOptionsSavedFoldersFrame.IsConnSettingsChanged(const Section: string; Ini: TIniFileUtf8) : Boolean;
begin
  raise Exception.Create('not implemented');
  Result := False;
end;

initialization
  {$I connoptionssavedfoldersframe.lrs}

end.

