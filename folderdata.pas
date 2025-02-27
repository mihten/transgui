{*************************************************************************************
  This file is part of Transmission Remote GUI.
  Copyright (c) 2008-2019 by Yury Sidorov and Transmission Remote GUI working group.
  Copyright (c) 2023-2025 by Daniel Kamil Kozar

  Transmission Remote GUI is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  Transmission Remote GUI is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with Transmission Remote GUI; if not, write to the Free Software
  Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA

  In addition, as a special exception, the copyright holders give permission to
  link the code of portions of this program with the
  OpenSSL library under certain conditions as described in each individual
  source file, and distribute linked combinations including the two.

  You must obey the GNU General Public License in all respects for all of the
  code used other than OpenSSL.  If you modify file(s) with this exception, you
  may extend this exception to your version of the file(s), but you are not
  obligated to do so.  If you do not wish to do so, delete this exception
  statement from your version.  If you delete this exception statement from all
  source files in the program, then also delete it here.
*************************************************************************************}

unit FolderData;

{$mode ObjFPC}{$H+}{$J-}

interface

uses
  Classes, SysUtils, Generics.Collections, Utils, Math, Generics.Defaults, DateUtils;

  { stores information about a single destination folder used for torrents }
type
  TFolderData = class
  public
    class function FromIni(Ini: TIniFileUtf8; section: string;
      Index: integer): TFolderData; static;
    procedure ToIni(Ini: TIniFileUtf8; section: string;
      Index: integer);
  public
    Path: string; // the actual path
    NumUsed: integer; // how many times this folder has been used
    AddPattern: string; // pattern used to match the torrent being added to a destination folder
    LastUsed: TDateTime; // last used on
  end;

type
  TFolderDataList = specialize TObjectList<TFolderData>;

type
  TConnectionFolderData = class
  public
    constructor Create(Ini: TIniFileUtf8; ConnectionName: string);
    procedure ToIni(Ini: TIniFileUtf8);
  private
    iniSec: string;
    folderData: TFolderDataList;
    lastMoveDir: string;
    lastDownloadDir: string;
  end;

implementation

class function TFolderData.FromIni(Ini: TIniFileUtf8; section: string;
  Index: integer): TFolderData;
var
  s, lastDt: string;
  fd: TFolderData;
  day, month, year: integer;
begin
  Result := nil;
  s := Ini.ReadString(section, Format('Folder%d', [Index]), '');
  if s = '' then Exit;

  fd := TFolderData.Create;
  fd.Path := CorrectPath(s);
  fd.NumUsed := Ini.ReadInteger(section, Format('FolHit%d', [Index]), 1);
  fd.AddPattern := Ini.ReadString(section, Format('FolExt%d', [Index]), '');
  fd.LastUsed := EncodeDate(2000, 1, 1);
  lastDt := Ini.ReadString(section, Format('LastDt%d', [Index]), '');

  try
    if (lastDt <> '') then
    begin
      day := StrToInt(Copy(lastDt, 1, 2));
      month := StrToInt(Copy(lastDt, 4, 2));
      year := StrToInt(Copy(lastDt, 7, 4));

      if (day < 1) or (day > 31) then day := 1;
      if (month < 1) or (month > 12) then month := 1;
      if (year < 1) or (year > 2222) then year := 2000;
      fd.LastUsed := EncodeDate(year, month, day);
    end
  except
    raise Exception.Create('Error: LS-007. Please contact the developer');
  end;
  Result := fd;
end;

procedure TFolderData.ToIni(Ini: TIniFileUtf8; section: string;
  Index: integer);
var
  strdate: string;
begin
  try
    { switch Path to CorrectPath(Path) if it turns out all writes do this }
    Ini.WriteString (section, Format('Folder%d', [Index]), Path);
    Ini.WriteInteger(section, Format('FolHit%d', [Index]), NumUsed);
    Ini.WriteString (section, Format('FolExt%d', [Index]), AddPattern);

    DateTimeToString(strdate, 'dd.mm.yyyy', LastUsed);
    Ini.WriteString (section, Format('LastDt%d', [Index]), strdate);
  except
    raise Exception.Create('Error: LS-009. Please contact the developer');
  end;
end;

function FolderDataLastUsedCompare(const Left, Right: TFolderData): Integer;
begin
  Result := CompareDate(Left.LastUsed, Right.LastUsed);
end;

constructor TConnectionFolderData.Create(Ini: TIniFileUtf8; ConnectionName: string);
type
  TFolderDataLastUsedComparer = specialize TComparer<TFolderData>;
var
  i, numFolders: integer;
  fd: TFolderData;
  comparer: specialize IComparer<TFolderData>;
begin
  iniSec := 'AddTorrent.' + ConnectionName;
  folderData := TFolderDataList.Create;
  lastMoveDir := CorrectPath(Ini.ReadString(iniSec, 'LastMoveDir', ''));
  lastDownloadDir := CorrectPath(Ini.ReadString(iniSec, 'LastDownloadDir', ''));
  numFolders := Math.Min(
             Ini.ReadInteger('Interface', 'MaxFoldersHistory', 50),
             Ini.ReadInteger(iniSec, 'FolderCount', 0));

  for i := 0 to numFolders - 1 do begin
    fd := TFolderData.FromIni(Ini, iniSec, i);
    if fd = nil then Continue
    else
      folderData.Add(fd);
  end;

  comparer := TFolderDataLastUsedComparer.Construct(@FolderDataLastUsedCompare);
  folderData.Sort(comparer);
  FreeAndNil(comparer);
end;

procedure TConnectionFolderData.ToIni(Ini: TIniFileUtf8);
var
  index: integer;
  fd: TFolderData;
begin
  Ini.WriteInteger(iniSec, 'FolderCount', folderData.Count);
  index := 0;
  for fd in folderData do begin
    fd.ToIni(Ini, iniSec, index);
    index := index + 1;
  end;
  Ini.WriteString(iniSec, 'LastMoveDir', lastMoveDir);
  Ini.WriteString(iniSec, 'LastDownloadDir', lastDownloadDir);
  Ini.UpdateFile;
end;

end.

