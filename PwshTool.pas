unit PwshTool;

// ---------------------------------------------------------------------------
//  PowerShell 7 для unIDE: свой PowerShell в tools\pwsh и поиск pwsh в
//  системе. Без VCL.
//
//  Сборка: zip-архив выпуска с GitHub (PowerShell/PowerShell, Releases),
//  PowerShell-<версия>-win-<x64|x86|arm64>.zip. Размеры - Content-Length
//  файлов выпуска, SHA-256 - из hashes.sha256 того же выпуска (сняты
//  24.12.2026; у 7.2.24 win-x64, win-x86 и 7.6.11 win-x64 суммы сверены
//  со скачанными файлами).
//
//  Версия по Windows: PowerShell 7.3 и новее собраны на .NET 7+, а .NET 7+
//  не работает в Windows 7 - для Windows до 10 ставится 7.2.24 (последний
//  выпуск ветки 7.2 LTS, .NET 6; срок поддержки ветки закончился), для
//  Windows 10 и новее - 7.6.11 (ветка 7.6 LTS).
//
//  В архиве нет вложенной папки: pwsh.exe и остальные файлы в корне. В
//  7.2.24 есть свой ucrtbase.dll и api-ms-win-crt-*.dll (обновление UCRT в
//  Windows 7 не нужно); в 7.6.11 их нет - в Windows 10 UCRT системный.
//  Архив x64: 7.2.24 - 108 МБ, распакованный 266 МБ; 7.6.11 - 110 и 257 МБ.
//
//  Ищется: свой tools\pwsh, PATH, Program Files\PowerShell\7 (и x86, и
//  64-битная папка из 32-битного unIDE). Версия - pwsh --version
//  ("PowerShell 7.2.24"); годится PowerShell 7.
// ---------------------------------------------------------------------------

interface

uses
  SysUtils, Classes, SzSetup;

const
  PwshVersionWin7 = '7.2.24';        // последний для Windows 7 (.NET 6)
  PwshVersionNew = '7.6.11';         // Windows 10 и новее (7.6 LTS)
  PwshPage = 'https://github.com/PowerShell/PowerShell/releases';
  PwshInfoFile = 'unide_pwsh.txt';
  PwshExeName = 'pwsh' + {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
  PwshNeedMajor = 7;

// Версия своего PowerShell для Windows с номером AOsMajor (10 и новее -
// PwshVersionNew, раньше - PwshVersionWin7)
function PwshVersionFor(AOsMajor: Integer): string;
// 'x64', 'x86' или 'arm64' по Windows
function PwshArchFor(const AOsInfo: TSzOsInfo): string;
// Размер архива версии AVersion для AArch в байтах (0 - нет такого)
function PwshZipSize(const AVersion, AArch: string): Integer;
// <папка exe>\tools\pwsh\ и %LOCALAPPDATA%\unIDE\tools\pwsh\
function PwshAppDir: WideString;
function PwshUserDir: WideString;
// pwsh.exe своего PowerShell; нет - ''
function PwshLocalExe: string;
// Куда ставить: где уже есть, иначе у exe, иначе в профиль; '' - никуда
function PwshChooseTargetDir: WideString;
// План установки AVersion для AArch (распаковывает свой 7-Zip ASevenZip);
// False - для этой версии и архитектуры архива нет
function PwshPlan(const AVersion, AArch: string; const ASevenZip: WideString;
  const AOsName: string; var APlan: TSzPlan): Boolean;
// Все найденные pwsh.exe: свой, PATH, Program Files\PowerShell\7
function PwshFindAll(AList: TStrings): Integer;
// 'PowerShell 7.2.24' (ответ pwsh --version) -> 7, 2
function PwshParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;

implementation

uses
  DevTools;

type
  TPwshZip = record
    Version: string;
    Arch: string;
    Size: Integer;
    Sha256: string;
  end;

const
  PwshZipCount = 6;
  PwshZips: array[0..PwshZipCount - 1] of TPwshZip = (
    (Version: '7.2.24'; Arch: 'x64'; Size: 107886044;
     Sha256: 'a1ccb6d8ad52f917470a136c3752af4465f261bcbe570cf44f52aa69ae6e867e'),
    (Version: '7.2.24'; Arch: 'x86'; Size: 98656455;
     Sha256: '6d9c88f5dcb0dad94d835329e9da104cd5e8aa4866c39c9a2f8303b4343a23a8'),
    (Version: '7.2.24'; Arch: 'arm64'; Size: 68854702;
     Sha256: 'c5d6cf97b19d28b583efb7f55d0a96cccf73b86c108efaeaf1d21944442fb574'),
    (Version: '7.6.11'; Arch: 'x64'; Size: 109631526;
     Sha256: '6be9b24d7675e053209e4c7a388f01524d95c8eb083523b45ee40523d91a463a'),
    (Version: '7.6.11'; Arch: 'x86'; Size: 101789018;
     Sha256: 'f4cc52d8742f0c18e53ab98cbaddbdb1e9eb52b1b482ac6ba9d05ee45b329b58'),
    (Version: '7.6.11'; Arch: 'arm64'; Size: 102314695;
     Sha256: 'ae726960c8259f5423cae95a2043c45550320077f4f24df5d75affc5f4d1e268'));

function PwshVersionFor(AOsMajor: Integer): string;
begin
  if (AOsMajor > 0) and (AOsMajor < 10) then
    Result := PwshVersionWin7
  else
    Result := PwshVersionNew;
end;

function PwshArchFor(const AOsInfo: TSzOsInfo): string;
begin
  if AOsInfo.IsArm64 then
    Result := 'arm64'
  else if AOsInfo.Is64 then
    Result := 'x64'
  else
    Result := 'x86';
end;

function PwshZipIndex(const AVersion, AArch: string): Integer;
var
  ZipIdx: Integer;
begin
  Result := -1;
  for ZipIdx := 0 to PwshZipCount - 1 do
    if (PwshZips[ZipIdx].Version = AVersion) and
       (PwshZips[ZipIdx].Arch = AArch) then
    begin
      Result := ZipIdx;
      Exit;
    end;
end;

function PwshZipSize(const AVersion, AArch: string): Integer;
var
  ZipIdx: Integer;
begin
  ZipIdx := PwshZipIndex(AVersion, AArch);
  if ZipIdx < 0 then
    Result := 0
  else
    Result := PwshZips[ZipIdx].Size;
end;

function PwshAppDir: WideString;
begin
  Result := SzToolsAppDir + 'pwsh' + PathDelim;
end;

function PwshUserDir: WideString;
begin
  Result := SzToolsUserDir;
  if Result <> '' then
    Result := Result + 'pwsh' + PathDelim;
end;

function PwshLocalExe: string;
begin
  Result := string(PwshAppDir) + PwshExeName;
  if FileExists(Result) then
    Exit;
  if PwshUserDir <> '' then
  begin
    Result := string(PwshUserDir) + PwshExeName;
    if FileExists(Result) then
      Exit;
  end;
  Result := '';
end;

// Папку можно создать или заменить: пишется в папку над ней
function PwshCanPlace(const ADir: WideString): Boolean;
begin
  Result := (ADir <> '') and
    SzCanWrite(ExtractFilePath(string(SzNoSlash(ADir))));
end;

function PwshChooseTargetDir: WideString;
var
  LocalExe: string;
begin
  LocalExe := PwshLocalExe;
  if LocalExe <> '' then
  begin
    // <корень>\pwsh.exe -> <корень>\
    Result := ExtractFilePath(LocalExe);
    if PwshCanPlace(Result) then
      Exit;
  end;
  Result := PwshAppDir;
  if PwshCanPlace(Result) then
    Exit;
  Result := PwshUserDir;
  if PwshCanPlace(Result) then
    Exit;
  Result := '';
end;

function PwshPlan(const AVersion, AArch: string; const ASevenZip: WideString;
  const AOsName: string; var APlan: TSzPlan): Boolean;
var
  ZipIdx: Integer;
  FileName, Url: string;
begin
  Result := False;
  ZipIdx := PwshZipIndex(AVersion, AArch);
  if ZipIdx < 0 then
    Exit;
  FileName := 'PowerShell-' + AVersion + '-win-' + AArch + '.zip';
  Url := 'https://github.com/PowerShell/PowerShell/releases/download/v' +
    AVersion + '/' + FileName;
  APlan.Title := 'PowerShell ' + AVersion + ' (' + AArch + ')';
  SetLength(APlan.Files, 1);
  APlan.Files[0].Url1 := Url;
  APlan.Files[0].Url2 := '';
  APlan.Files[0].FileName := FileName;
  APlan.Files[0].Size := PwshZips[ZipIdx].Size;
  APlan.Files[0].Sha256 := PwshZips[ZipIdx].Sha256;
  APlan.Extractor := ASevenZip;
  APlan.Archive := 0;
  // Файлы лежат в корне архива - всё содержимое
  APlan.ExtractNames := '*';
  APlan.ExtractSubDir := '';
  APlan.MoveNames := '';             // папка tools\pwsh - целиком
  APlan.CheckFile := PwshExeName;
  APlan.InfoFile := PwshInfoFile;
  APlan.InfoText := 'PowerShell ' + AVersion + ' (win-' + AArch +
    '), установлен unIDE ' + FormatDateTime('yyyy-mm-dd hh:nn', Now) +
    ' для ' + AOsName + #13#10 + Url + #13#10 + 'SHA-256 ' +
    PwshZips[ZipIdx].Sha256 + ' сверен.' + #13#10 +
    'Распакован своим 7-Zip unIDE. В реестр и PATH ничего не записано.' +
    #13#10;
  Result := True;
end;

{$IFNDEF UNIX}
// <ProgramFiles>\PowerShell\7\pwsh.exe по имени переменной среды
procedure PwshAddProgramDir(ACandidates: TStrings; const AVarName: string);
var
  BaseDir: string;
begin
  BaseDir := SysUtils.GetEnvironmentVariable(AVarName);
  if BaseDir <> '' then
    ACandidates.Add(IncludeTrailingPathDelimiter(BaseDir) +
      'PowerShell\7\' + PwshExeName);
end;
{$ENDIF}

function PwshFindAll(AList: TStrings): Integer;
var
  Candidates: TStringList;
  CandIdx: Integer;
begin
  AList.Clear;
  Candidates := TStringList.Create;
  try
    Candidates.Add(PwshLocalExe);
    Candidates.Add(DevFindInPath('pwsh'));
    {$IFDEF UNIX}
    Candidates.Add('/usr/bin/pwsh');
    Candidates.Add('/usr/local/bin/pwsh');
    Candidates.Add('/opt/microsoft/powershell/7/pwsh');
    Candidates.Add('/snap/bin/pwsh');
    {$ELSE}
    // ProgramW6432 - 64-битная Program Files и для 32-битного unIDE
    PwshAddProgramDir(Candidates, 'ProgramW6432');
    PwshAddProgramDir(Candidates, 'ProgramFiles');
    PwshAddProgramDir(Candidates, 'ProgramFiles(x86)');
    {$ENDIF}
    for CandIdx := 0 to Candidates.Count - 1 do
      if (Candidates[CandIdx] <> '') and FileExists(Candidates[CandIdx]) then
        DevAddUnique(AList, ExpandFileName(Candidates[CandIdx]));
  finally
    Candidates.Free;
  end;
  Result := AList.Count;
end;

function PwshIsDigit(AChar: Char): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function PwshParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;
var
  TextPos, NumStart: Integer;
begin
  Result := False;
  AMajor := 0;
  AMinor := 0;
  TextPos := 1;
  // 'PowerShell 7.2.24', у предварительных - 'PowerShell 7.7.0-preview.1'
  while (TextPos <= Length(AText)) and not PwshIsDigit(AText[TextPos]) do
    Inc(TextPos);
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and PwshIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if (TextPos = NumStart) or (TextPos > Length(AText)) or
     (AText[TextPos] <> '.') then
    Exit;
  AMajor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Inc(TextPos);
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and PwshIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if TextPos = NumStart then
    Exit;
  AMinor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Result := True;
end;

end.
