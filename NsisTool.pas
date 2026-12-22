unit NsisTool;

// ---------------------------------------------------------------------------
//  NSIS для unIDE: свой NSIS в tools\nsis и поиск makensis в системе. Без
//  VCL.
//
//  Зачем: make-проекты, которые собирают установщик (Walker64:
//  Makefile.unide, цель installer - makensis над walker\installer\
//  walker-setup.nsi; переменная MAKENSIS).
//
//  Сборка: NSIS 3.13 (выпуск 27.09.2026), архив nsis-3.13.zip с
//  SourceForge (проект nsis, папка "NSIS 3/3.13"). Размер и SHA-256 сняты
//  с файла, скачанного 22.12.2026 (на SourceForge для него нет ни SHA-1,
//  ни MD5). В архиве одна папка nsis-3.13 - она становится tools\nsis:
//  makensis.exe (запускает Bin\makensis.exe), Bin, Stubs, Plugins,
//  Include, Contrib. makensis 32-битный, заголовок PE - Windows 4.0:
//  работает в Windows 7 и на 32-битной, и на 64-битной.
//
//  Ищется: свой tools\nsis, PATH, папка из реестра (HKLM\SOFTWARE\NSIS,
//  её пишет установщик NSIS), Program Files (x86)\NSIS, Program Files\NSIS.
//  Версия - makensis /VERSION ("v3.13"); годится NSIS 3.
// ---------------------------------------------------------------------------

interface

uses
  {$IFDEF MSWINDOWS}Windows,{$ENDIF} SysUtils, Classes, SzSetup;

const
  NsisVersion = '3.13';
  NsisFileName = 'nsis-3.13.zip';
  NsisSubDir = 'nsis-3.13';
  NsisSize = 2363925;
  NsisSha256 =
    'ba63dffc4410ee89193e1cb5a41989991bd77c61068da17e3156d136b7b0b3d8';
  NsisUrl1 = 'https://downloads.sourceforge.net/project/nsis/NSIS%203/' +
    '3.13/' + NsisFileName;
  NsisUrl2 = 'https://sourceforge.net/projects/nsis/files/NSIS%203/3.13/' +
    NsisFileName + '/download';
  NsisPage = 'https://nsis.sourceforge.io/Download';
  NsisInfoFile = 'unide_nsis.txt';
  NsisExeName = 'makensis' + {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
  NsisNeedMajor = 3;

// <папка exe>\tools\nsis\ и %LOCALAPPDATA%\unIDE\tools\nsis\
function NsisAppDir: WideString;
function NsisUserDir: WideString;
// makensis.exe своего NSIS; нет - ''
function NsisLocalExe: string;
// Куда ставить: где уже есть, иначе у exe, иначе в профиль; '' - никуда
function NsisChooseTargetDir: WideString;
// План установки (распаковывает свой 7-Zip ASevenZip)
function NsisPlan(const ASevenZip: WideString; const AOsName: string): TSzPlan;
// Все найденные makensis.exe: свой, PATH, реестр, Program Files
function NsisFindAll(AList: TStrings): Integer;
// 'v3.13' (ответ makensis /VERSION) -> 3, 13
function NsisParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;

implementation

uses
  DevTools;

function NsisAppDir: WideString;
begin
  Result := SzToolsAppDir + 'nsis' + PathDelim;
end;

function NsisUserDir: WideString;
begin
  Result := SzToolsUserDir;
  if Result <> '' then
    Result := Result + 'nsis' + PathDelim;
end;

function NsisLocalExe: string;
begin
  Result := string(NsisAppDir) + NsisExeName;
  if FileExists(Result) then
    Exit;
  if NsisUserDir <> '' then
  begin
    Result := string(NsisUserDir) + NsisExeName;
    if FileExists(Result) then
      Exit;
  end;
  Result := '';
end;

// Папку можно создать или заменить: пишется в папку над ней
function NsisCanPlace(const ADir: WideString): Boolean;
begin
  Result := (ADir <> '') and
    SzCanWrite(ExtractFilePath(string(SzNoSlash(ADir))));
end;

function NsisChooseTargetDir: WideString;
var
  LocalExe: string;
begin
  LocalExe := NsisLocalExe;
  if LocalExe <> '' then
  begin
    // <корень>\makensis.exe -> <корень>\
    Result := ExtractFilePath(LocalExe);
    if NsisCanPlace(Result) then
      Exit;
  end;
  Result := NsisAppDir;
  if NsisCanPlace(Result) then
    Exit;
  Result := NsisUserDir;
  if NsisCanPlace(Result) then
    Exit;
  Result := '';
end;

function NsisPlan(const ASevenZip: WideString; const AOsName: string): TSzPlan;
begin
  Result.Title := 'NSIS ' + NsisVersion;
  SetLength(Result.Files, 1);
  Result.Files[0].Url1 := NsisUrl1;
  Result.Files[0].Url2 := NsisUrl2;
  Result.Files[0].FileName := NsisFileName;
  Result.Files[0].Size := NsisSize;
  Result.Files[0].Sha256 := NsisSha256;
  Result.Extractor := ASevenZip;
  Result.Archive := 0;
  // Имя папки - 7-Zip достаёт её со всем содержимым
  Result.ExtractNames := NsisSubDir;
  Result.ExtractSubDir := NsisSubDir;
  Result.MoveNames := '';            // папка tools\nsis - целиком
  Result.CheckFile := NsisExeName;
  Result.InfoFile := NsisInfoFile;
  Result.InfoText := 'NSIS ' + NsisVersion + ', установлен unIDE ' +
    FormatDateTime('yyyy-mm-dd hh:nn', Now) + ' для ' + AOsName + #13#10 +
    NsisUrl1 + #13#10 + 'SHA-256 ' + NsisSha256 + ' сверен.' + #13#10 +
    'Распакован своим 7-Zip unIDE. В реестр и PATH ничего не записано; ' +
    'сборка make передаёт путь в переменной MAKENSIS.' + #13#10;
end;

{$IFDEF MSWINDOWS}
// Папка установки NSIS из реестра: значение по умолчанию HKLM\SOFTWARE\NSIS
// (установщик NSIS 32-битный - в 64-битной Windows это WOW6432Node)
function NsisRegistryDir: string;
const
  KeyWow64Of32 = $0200;            // KEY_WOW64_32KEY
var
  KeyHandle: HKEY;
  ValueType, ValueSize: DWORD;
  Buffer: array[0..MAX_PATH] of Char;
begin
  Result := '';
  if RegOpenKeyEx(HKEY_LOCAL_MACHINE, 'SOFTWARE\NSIS', 0,
                  KEY_READ or KeyWow64Of32, KeyHandle) <> ERROR_SUCCESS then
    if RegOpenKeyEx(HKEY_LOCAL_MACHINE, 'SOFTWARE\NSIS', 0, KEY_READ,
                    KeyHandle) <> ERROR_SUCCESS then
      Exit;
  try
    ValueSize := SizeOf(Buffer) - 1;
    FillChar(Buffer, SizeOf(Buffer), 0);
    if (RegQueryValueEx(KeyHandle, nil, nil, @ValueType, @Buffer[0],
                        @ValueSize) = ERROR_SUCCESS) and
       ((ValueType = REG_SZ) or (ValueType = REG_EXPAND_SZ)) then
      Result := Trim(string(PChar(@Buffer[0])));
  finally
    RegCloseKey(KeyHandle);
  end;
end;
{$ENDIF}

function NsisFindAll(AList: TStrings): Integer;
var
  Candidates: TStringList;
  CandIdx: Integer;
  {$IFDEF MSWINDOWS}
  RegDir: string;
  {$ENDIF}
begin
  AList.Clear;
  Candidates := TStringList.Create;
  try
    Candidates.Add(NsisLocalExe);
    Candidates.Add(DevFindInPath('makensis'));
    {$IFDEF UNIX}
    Candidates.Add('/usr/bin/makensis');
    Candidates.Add('/usr/local/bin/makensis');
    {$ELSE}
    RegDir := NsisRegistryDir;
    if RegDir <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(RegDir) + NsisExeName);
    if GetEnvironmentVariable('ProgramFiles(x86)') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles(x86)')) + 'NSIS\' + NsisExeName);
    if GetEnvironmentVariable('ProgramFiles') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles')) + 'NSIS\' + NsisExeName);
    {$ENDIF}
    for CandIdx := 0 to Candidates.Count - 1 do
      if (Candidates[CandIdx] <> '') and FileExists(Candidates[CandIdx]) then
        DevAddUnique(AList, ExpandFileName(Candidates[CandIdx]));
  finally
    Candidates.Free;
  end;
  Result := AList.Count;
end;

function NsisIsDigit(AChar: Char): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function NsisParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;
var
  TextPos, NumStart: Integer;
begin
  Result := False;
  AMajor := 0;
  AMinor := 0;
  TextPos := 1;
  // 'v3.13', у сборок Linux бывает 'v3.09-4'
  while (TextPos <= Length(AText)) and not NsisIsDigit(AText[TextPos]) do
    Inc(TextPos);
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and NsisIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if (TextPos = NumStart) or (TextPos > Length(AText)) or
     (AText[TextPos] <> '.') then
    Exit;
  AMajor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Inc(TextPos);
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and NsisIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if TextPos = NumStart then
    Exit;
  AMinor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Result := True;
end;

end.
