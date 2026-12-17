unit CMakeTool;

// ---------------------------------------------------------------------------
//  CMake для unIDE: свой CMake в tools\cmake и поиск cmake и ninja в
//  системе. Без VCL.
//
//  Зачем: make-проекты, у которых сборка на CMake (Walker64 - ioquake3:
//  Makefile.unide в корне вызывает cmake и ninja). CMake 3.17.2 из RosBE
//  (C:\RosBE\Bin, для ReactOS) для них старый: Walker64 требует 3.25.
//
//  Сборка: xPack CMake 3.31.9-1 (xpack-dev-tools/cmake-xpack, выпуск
//  v3.31.9-1), архив xpack-cmake-3.31.9-1-win32-x64.zip; SHA-256
//  fbb9233a...05567e3 - со страницы выпуска (xpack-dev-tools.github.io/
//  cmake-xpack, blog 2025-10-04). По той же странице: Windows 7 x64 с
//  Universal C Runtime (KB2999226), Windows 8, 10, 11; только 64-битная
//  Windows. Официальный CMake с 4.3 требует Windows 10, поэтому 3.31.
//  В архиве bin\cmake.exe (рядом libgcc_s_seh-1.dll и libstdc++-6.dll),
//  share\cmake-3.31, doc. Ninja в архиве нет.
//
//  Папка в архиве - xpack-cmake-3.31.9-1, по обычной раскладке xPack (как
//  у MinGW-w64 в MingwTool); сам архив отсюда не открывался: не та
//  раскладка - установка скажет, что нет CheckFile.
//
//  Ninja своя не ставится: берётся найденная (tools\cmake\bin, PATH,
//  C:\RosBE\Bin - в RosBE 2.2.1 ninja 1.10.0).
//
//  Сборка make (Unit1.CompileMake) кладёт в PATH tools\cmake\bin и
//  tools\mingw\bin (64-битный MinGW-w64 unIDE) после папок make, а в
//  переменные CMAKE и NINJA - найденные cmake (не старше 3.25) и ninja:
//  Makefile.unide берёт их (CMAKE ?= cmake).
// ---------------------------------------------------------------------------

interface

uses
  SysUtils, Classes, SzSetup;

const
  CMakeVersion = '3.31.9';
  CMakeXpack = '3.31.9-1';
  CMakeRelease = 'v3.31.9-1';
  CMakeFileName = 'xpack-cmake-3.31.9-1-win32-x64.zip';
  CMakeSubDir = 'xpack-cmake-3.31.9-1';
  CMakeSha256 =
    'fbb9233a1a16347ca58ae874d2c148a5744b9358607fe16abb665637a05567e3';
  CMakeApproxSize = 45000000;      // примерно, байт (для хода)
  CMakeSite = 'https://xpack-dev-tools.github.io/cmake-xpack/';
  CMakeInfoFile = 'unide_cmake.txt';
  CMakeExeName = 'cmake' + {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
  NinjaExeName = 'ninja' + {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
  // Не старше - для проектов на CMake (Walker64: cmake_minimum_required 3.25)
  CMakeNeedMajor = 3;
  CMakeNeedMinor = 25;
  CMakeRosBEBin = 'C:\RosBE\Bin\';

// <папка exe>\tools\cmake\ и %LOCALAPPDATA%\unIDE\tools\cmake\
function CMakeAppDir: WideString;
function CMakeUserDir: WideString;
// cmake.exe своего CMake; нет - ''
function CMakeLocalExe: string;
// Куда ставить: где уже есть, иначе у exe, если туда пишется, иначе в
// профиль; '' - никуда
function CMakeChooseTargetDir: WideString;
// Адрес архива выпуска (GitHub)
function CMakeUrl: string;
// План установки (распаковывает свой 7-Zip ASevenZip)
function CMakePlan(const ASevenZip: WideString; const AOsName: string): TSzPlan;
// Все найденные cmake.exe: свой, PATH, Program Files\CMake, RosBE
function CMakeFindAll(AList: TStrings): Integer;
// Все найденные ninja.exe: рядом со своим CMake, PATH, RosBE
function NinjaFindAll(AList: TStrings): Integer;
// 'cmake version 3.17.2-ReactOS' -> 3, 17
function CMakeParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;
// Не старше CMakeNeedMajor.CMakeNeedMinor
function CMakeVersionFits(AMajor, AMinor: Integer): Boolean;

implementation

uses
  DevTools;

function CMakeAppDir: WideString;
begin
  Result := SzToolsAppDir + 'cmake' + PathDelim;
end;

function CMakeUserDir: WideString;
begin
  Result := SzToolsUserDir;
  if Result <> '' then
    Result := Result + 'cmake' + PathDelim;
end;

function CMakeLocalExe: string;
begin
  Result := string(CMakeAppDir) + 'bin' + PathDelim + CMakeExeName;
  if FileExists(Result) then
    Exit;
  if CMakeUserDir <> '' then
  begin
    Result := string(CMakeUserDir) + 'bin' + PathDelim + CMakeExeName;
    if FileExists(Result) then
      Exit;
  end;
  Result := '';
end;

// Папку можно создать или заменить: пишется в папку над ней
function CMakeCanPlace(const ADir: WideString): Boolean;
begin
  Result := (ADir <> '') and
    SzCanWrite(ExtractFilePath(string(SzNoSlash(ADir))));
end;

function CMakeChooseTargetDir: WideString;
var
  LocalExe: string;
begin
  LocalExe := CMakeLocalExe;
  if LocalExe <> '' then
  begin
    // <корень>\bin\cmake.exe -> <корень>\
    Result := ExtractFilePath(ExcludeTrailingPathDelimiter(
      ExtractFilePath(LocalExe)));
    if CMakeCanPlace(Result) then
      Exit;
  end;
  Result := CMakeAppDir;
  if CMakeCanPlace(Result) then
    Exit;
  Result := CMakeUserDir;
  if CMakeCanPlace(Result) then
    Exit;
  Result := '';
end;

function CMakeUrl: string;
begin
  Result := 'https://github.com/xpack-dev-tools/cmake-xpack/releases/' +
    'download/' + CMakeRelease + '/' + CMakeFileName;
end;

function CMakePlan(const ASevenZip: WideString; const AOsName: string): TSzPlan;
begin
  Result.Title := 'CMake ' + CMakeVersion + ' (x64)';
  SetLength(Result.Files, 1);
  Result.Files[0].Url1 := CMakeUrl;
  Result.Files[0].Url2 := '';
  Result.Files[0].FileName := CMakeFileName;
  // Точный размер не записан: примерный - для хода, сверяется SHA-256
  Result.Files[0].Size := -CMakeApproxSize;
  Result.Files[0].Sha256 := CMakeSha256;
  Result.Extractor := ASevenZip;
  Result.Archive := 0;
  // Имя папки - 7-Zip достаёт её со всем содержимым
  Result.ExtractNames := CMakeSubDir;
  Result.ExtractSubDir := CMakeSubDir;
  Result.MoveNames := '';            // папка tools\cmake - целиком
  Result.CheckFile := 'bin\' + CMakeExeName;
  Result.InfoFile := CMakeInfoFile;
  Result.InfoText := 'CMake ' + CMakeVersion + ' (xPack ' + CMakeXpack +
    ', x64), установлен unIDE ' + FormatDateTime('yyyy-mm-dd hh:nn', Now) +
    ' для ' + AOsName + #13#10 + CMakeUrl + #13#10 +
    'SHA-256 ' + CMakeSha256 + ' сверен.' + #13#10 +
    'Распакован своим 7-Zip unIDE. В реестр и PATH ничего не записано; ' +
    'сборка make кладёт bin в PATH своего процесса.' + #13#10;
end;

function CMakeFindAll(AList: TStrings): Integer;
var
  Candidates: TStringList;
  CandIdx: Integer;
begin
  AList.Clear;
  Candidates := TStringList.Create;
  try
    Candidates.Add(CMakeLocalExe);
    Candidates.Add(DevFindInPath('cmake'));
    {$IFDEF UNIX}
    Candidates.Add('/usr/bin/cmake');
    Candidates.Add('/usr/local/bin/cmake');
    {$ELSE}
    if GetEnvironmentVariable('ProgramW6432') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramW6432')) + 'CMake\bin\cmake.exe');
    if GetEnvironmentVariable('ProgramFiles') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles')) + 'CMake\bin\cmake.exe');
    if GetEnvironmentVariable('ProgramFiles(x86)') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles(x86)')) + 'CMake\bin\cmake.exe');
    Candidates.Add(CMakeRosBEBin + CMakeExeName);
    {$ENDIF}
    for CandIdx := 0 to Candidates.Count - 1 do
      if (Candidates[CandIdx] <> '') and FileExists(Candidates[CandIdx]) then
        DevAddUnique(AList, ExpandFileName(Candidates[CandIdx]));
  finally
    Candidates.Free;
  end;
  Result := AList.Count;
end;

function NinjaFindAll(AList: TStrings): Integer;
var
  Candidates: TStringList;
  CandIdx: Integer;
begin
  AList.Clear;
  Candidates := TStringList.Create;
  try
    if CMakeLocalExe <> '' then
      Candidates.Add(ExtractFilePath(CMakeLocalExe) + NinjaExeName);
    Candidates.Add(DevFindInPath('ninja'));
    {$IFDEF UNIX}
    Candidates.Add('/usr/bin/ninja');
    {$ELSE}
    Candidates.Add(CMakeRosBEBin + NinjaExeName);
    {$ENDIF}
    for CandIdx := 0 to Candidates.Count - 1 do
      if (Candidates[CandIdx] <> '') and FileExists(Candidates[CandIdx]) then
        DevAddUnique(AList, ExpandFileName(Candidates[CandIdx]));
  finally
    Candidates.Free;
  end;
  Result := AList.Count;
end;

function CMakeIsDigit(AChar: Char): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function CMakeParseVersion(const AText: string;
  var AMajor, AMinor: Integer): Boolean;
var
  TextPos, NumStart: Integer;
begin
  Result := False;
  AMajor := 0;
  AMinor := 0;
  TextPos := Pos('version ', LowerCase(AText));
  if TextPos = 0 then
    Exit;
  TextPos := TextPos + Length('version ');
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and CMakeIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if (TextPos = NumStart) or (TextPos > Length(AText)) or
     (AText[TextPos] <> '.') then
    Exit;
  AMajor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Inc(TextPos);
  NumStart := TextPos;
  while (TextPos <= Length(AText)) and CMakeIsDigit(AText[TextPos]) do
    Inc(TextPos);
  if TextPos = NumStart then
    Exit;
  AMinor := StrToIntDef(Copy(AText, NumStart, TextPos - NumStart), 0);
  Result := True;
end;

function CMakeVersionFits(AMajor, AMinor: Integer): Boolean;
begin
  Result := (AMajor > CMakeNeedMajor) or
    ((AMajor = CMakeNeedMajor) and (AMinor >= CMakeNeedMinor));
end;

end.
