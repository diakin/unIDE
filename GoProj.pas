unit GoProj;

// ---------------------------------------------------------------------------
//  Проект Go: свой Go unIDE (tools\go), поиск go.exe и сборка go build.
//  Без VCL.
//
//  Версия Go для Windows 7. В примечаниях к выпуску Go 1.20
//  (doc/go1.20.html в ветке release-branch.go1.20 репозитория golang/go):
//    "Go 1.20 is the last release that will run on any release of
//     Windows 7, 8, Server 2008 and Server 2012. Go 1.21 will require at
//     least Windows 10 or Server 2016."
//  Последний выпуск ветки 1.20 - go1.20.14 (тег go1.20.14). Ставится он:
//  go1.20.14.windows-amd64.zip (на x86 - windows-386.zip) с dl.google.com,
//  в tools\go. SHA-256 взяты из манифеста go120.json Scoop
//  (ScoopInstaller/Versions): go.dev и dl.google.com из контейнера, где
//  писался модуль, были закрыты. Сам архив весит около 110 МБ.
//
//  Go 1.21 и новее в Windows 7 не запускаются, поэтому найденный go.exe
//  проверяется командой go version, и в Windows 7/8 версия новее 1.20
//  отмечается в журнале. GOTOOLCHAIN=local: начиная с 1.21 go может сам
//  скачивать другую версию по строке toolchain в go.mod; local это
//  запрещает (1.20 переменную просто не знает).
//
//  Настройки проекта - в разделе проекта ([Project.<имя>] в editor.ini,
//  TProjectIni), с приставкой Go_:
//    Go_Dir=               папка пакета main (go build запускается в ней);
//                          внутри папки проекта - от неё. Пусто - папка
//                          проекта
//    Go_Output=            exe; пусто - <папка пакета>\<имя папки>.exe
//    Go_Flags=             ключи go build (-ldflags "-s -w", -race, -tags ...)
//    Go_Tool=              go.exe полным путём; пусто - свой tools\go,
//                          потом найденный в системе
//    Go_Cgo=0              1 - CGO_ENABLED=1 и gcc 64-битного MinGW unIDE
//                          (tools\mingw) в PATH сборки; 0 - CGO_ENABLED=0
//    Go_RunArgs=           параметры программы для Run
//    Go_RunDir=            рабочая папка Run; пусто - папка exe
//
//  Сборку и запуск делает Unit1 (CompileGo, GoRunProgram).
// ---------------------------------------------------------------------------

interface

uses
  SysUtils, Classes, SzSetup, PrjStore;

const
  GoProjectTypeName = 'Go';
  GoSection = 'Go';                // ключи Go_* в разделе проекта

  GoVersion = '1.20.14';           // последний выпуск для Windows 7
  GoModVersion = '1.20';           // строка go в go.mod новой заготовки
  GoSha256Amd64 =
    '0e0d0190406ead891d94ecf00f961bb5cfa15ddd47499d2649f12eee80aee110';
  GoSha256X86 =
    'ceaa0e7a7c89604027d67bbcce72b8574080d5c34b68bd3152338402c9253ce2';
  GoDlUrl = 'https://dl.google.com/go/';
  GoDlUrl2 = 'https://go.dev/dl/';
  GoPage = 'https://go.dev/dl/#go1.20.14';
  GoNotesUrl = 'https://go.dev/doc/go1.20#windows';
  GoInfoFile = 'unide_go.txt';
  GoExeName = 'go' + {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};

type
  TGoSettings = record
    ProjectDir: string;   // папка проекта, с \ в конце
    PkgDir: string;       // папка пакета main, полный путь без \ в конце
    Package: string;      // что собирать: '.' или список .go через пробел
    Output: string;       // exe полным путём
    Flags: string;        // ключи go build
    Tool: string;         // go.exe полным путём; '' - найти
    Cgo: Boolean;
    RunArgs: string;
    RunDir: string;       // полный путь; '' - папка exe
  end;

// ---- Go в системе и свой Go ----------------------------------------------
// <папка exe>\tools\go\ и %LOCALAPPDATA%\unIDE\tools\go\
function GoAppDir: WideString;
function GoUserDir: WideString;
// go.exe своего Go; нет - ''
function GoLocalExe: string;
// Куда ставить: где уже есть, у exe, в профиль; '' - никуда
function GoChooseTargetDir: WideString;
// Архив Go GoVersion для этой Windows (распаковывает свой 7-Zip ASevenZip)
function GoPlan(AIs64: Boolean; const ASevenZip: WideString;
  const AOsName: string): TSzPlan;
// Все найденные go.exe: свой, переменная GO (путь к go.exe, как у
// Makefile.unide Walker64), GOROOT, PATH, Program Files\Go, C:\Go,
// %USERPROFILE%\sdk\go*; свой - первым
function GoFindAll(AList: TStrings): Integer;
// "go version go1.20.14 windows/amd64" -> 1, 20; не разобрать - False
function GoParseVersion(const AText: string; var AMajor, AMinor: Integer): Boolean;
// Версия запускается в этой Windows (Windows 7/8 - не новее 1.20)
function GoVersionFitsOs(AMajor, AMinor, AOsMajor, AOsMinor: Integer): Boolean;

// ---- Проект ---------------------------------------------------------------
function GoProjectType(const AType: string): Boolean;
// Папка с go.mod: сама ADir или выше; нет - ''. Без \ в конце
function GoFindModDir(const ADir: string): string;
// Имя модуля из go.mod ('' - нет)
function GoModuleName(const AModDir: string): string;
// .go файлы папки (без _test.go), через пробел, в кавычках при пробелах
function GoFilesIn(const ADir: string): string;
procedure GoLoadSettings(APrj: TProjectIni; const AProjectDir: string;
                         var ASettings: TGoSettings);
// Пустые настройки (go.exe выбирается как без проекта)
function GoEmptySettings: TGoSettings;
procedure GoSaveSettings(APrj: TProjectIni; const ASettings: TGoSettings);
// Настройки для одиночного файла AFile вне проекта Go: модуль с go.mod
// выше - он, иначе только этот файл
procedure GoSettingsForFile(const AFile: string; var ASettings: TGoSettings);
// exe по умолчанию: <папка пакета>\<имя папки>.exe
function GoDefaultOutput(const APkgDir: string): string;
// Путь в настройках: внутри папки проекта - от неё, иначе полный
function GoPathToStore(const AProjectDir, APath: string): string;
function GoPathFromStore(const AProjectDir, AValue: string): string;
// Параметры go: build -o "<exe>" <ключи> <пакет>
function GoBuildArgs(const ASettings: TGoSettings): string;
// Рабочая папка Run: RunDir, иначе папка exe
function GoRunDir(const ASettings: TGoSettings): string;
// Что и как будет собрано - строками для лога сборки
procedure GoDescribeBuild(const ASettings: TGoSettings; ALines: TStrings);

implementation

uses
  DevTools;

// ---------------------------------------------------------------------------
//  Go в системе и свой Go
// ---------------------------------------------------------------------------

function GoAppDir: WideString;
begin
  Result := SzToolsAppDir + 'go' + PathDelim;
end;

function GoUserDir: WideString;
begin
  Result := SzToolsUserDir;
  if Result <> '' then
    Result := Result + 'go' + PathDelim;
end;

function GoLocalExe: string;
begin
  Result := string(GoAppDir) + 'bin' + PathDelim + GoExeName;
  if FileExists(Result) then
    Exit;
  if GoUserDir <> '' then
  begin
    Result := string(GoUserDir) + 'bin' + PathDelim + GoExeName;
    if FileExists(Result) then
      Exit;
  end;
  Result := '';
end;

function GoCanPlace(const ADir: WideString): Boolean;
begin
  Result := (ADir <> '') and
    SzCanWrite(ExtractFilePath(string(SzNoSlash(ADir))));
end;

function GoChooseTargetDir: WideString;
var
  LocalExe: string;
begin
  LocalExe := GoLocalExe;
  if LocalExe <> '' then
  begin
    // <корень>\bin\go.exe -> <корень>\
    Result := ExtractFilePath(ExcludeTrailingPathDelimiter(
      ExtractFilePath(LocalExe)));
    if GoCanPlace(Result) then
      Exit;
  end;
  Result := GoAppDir;
  if GoCanPlace(Result) then
    Exit;
  Result := GoUserDir;
  if GoCanPlace(Result) then
    Exit;
  Result := '';
end;

function GoPlan(AIs64: Boolean; const ASevenZip: WideString;
  const AOsName: string): TSzPlan;
var
  Arch, FileName, ShaText: string;
begin
  if AIs64 then
  begin
    Arch := 'amd64';
    ShaText := GoSha256Amd64;
  end
  else
  begin
    Arch := '386';
    ShaText := GoSha256X86;
  end;
  FileName := 'go' + GoVersion + '.windows-' + Arch + '.zip';
  Result.Title := 'Go ' + GoVersion + ' (' + Arch + ')';
  SetLength(Result.Files, 1);
  Result.Files[0].Url1 := GoDlUrl + FileName;
  Result.Files[0].Url2 := GoDlUrl2 + FileName;
  Result.Files[0].FileName := FileName;
  // Точный размер не записан: примерный - для хода, сверяется SHA-256
  if AIs64 then
    Result.Files[0].Size := -115000000
  else
    Result.Files[0].Size := -110000000;
  Result.Files[0].Sha256 := ShaText;
  Result.Extractor := ASevenZip;
  Result.Archive := 0;
  Result.ExtractNames := 'go';
  Result.ExtractSubDir := 'go';
  Result.MoveNames := '';            // папка tools\go - целиком
  Result.CheckFile := 'bin\' + GoExeName;
  Result.InfoFile := GoInfoFile;
  Result.InfoText := 'Go ' + GoVersion + ' (windows-' + Arch +
    '), установлен unIDE ' + FormatDateTime('yyyy-mm-dd hh:nn', Now) +
    ' для ' + AOsName + #13#10 + GoDlUrl + FileName + #13#10 +
    'SHA-256 ' + ShaText + ' сверен.' + #13#10 +
    'Go 1.20 - последний выпуск для Windows 7 (' + GoNotesUrl + ').' +
    #13#10 + 'Распакован своим 7-Zip unIDE. В реестр и PATH ничего не ' +
    'записано; GOROOT go.exe находит сам по своей папке.' + #13#10;
end;

// Подпапки AMask папки ADir (полные пути с \), по алфавиту
procedure GoSubDirs(const ADir, AMask: string; AList: TStrings);
var
  SR: TSearchRec;
  Names: TStringList;
  NameIdx: Integer;
begin
  if (ADir = '') or not DirectoryExists(ADir) then
    Exit;
  Names := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + AMask, faDirectory,
                 SR) = 0 then
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and
           (SR.Name <> '..') then
          Names.Add(SR.Name);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
    Names.Sort;
    for NameIdx := 0 to Names.Count - 1 do
      AList.Add(IncludeTrailingPathDelimiter(ADir) + Names[NameIdx] +
                PathDelim);
  finally
    Names.Free;
  end;
end;

function GoFindAll(AList: TStrings): Integer;
var
  Candidates, Dirs: TStringList;
  CandIdx: Integer;
  RootDir: string;
begin
  AList.Clear;
  Candidates := TStringList.Create;
  Dirs := TStringList.Create;
  try
    Candidates.Add(GoLocalExe);
    Candidates.Add(Trim(GetEnvironmentVariable('GO')));
    RootDir := GetEnvironmentVariable('GOROOT');
    if RootDir <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(RootDir) + 'bin' +
                     PathDelim + GoExeName);
    Candidates.Add(DevFindInPath('go'));
    {$IFDEF UNIX}
    Candidates.Add('/usr/local/go/bin/go');
    Candidates.Add('/usr/lib/go/bin/go');
    {$ELSE}
    if GetEnvironmentVariable('ProgramW6432') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramW6432')) + 'Go\bin\go.exe');
    if GetEnvironmentVariable('ProgramFiles') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles')) + 'Go\bin\go.exe');
    if GetEnvironmentVariable('ProgramFiles(x86)') <> '' then
      Candidates.Add(IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('ProgramFiles(x86)')) + 'Go\bin\go.exe');
    Candidates.Add('C:\Go\bin\go.exe');
    // go install golang.org/dl/go1.20.14 && go1.20.14 download
    if GetEnvironmentVariable('USERPROFILE') <> '' then
    begin
      RootDir := IncludeTrailingPathDelimiter(
        GetEnvironmentVariable('USERPROFILE')) + 'sdk';
      GoSubDirs(RootDir, 'go1.*', Dirs);
      for CandIdx := 0 to Dirs.Count - 1 do
        Candidates.Add(Dirs[CandIdx] + 'bin\go.exe');
    end;
    {$ENDIF}
    for CandIdx := 0 to Candidates.Count - 1 do
      if (Candidates[CandIdx] <> '') and FileExists(Candidates[CandIdx]) then
        DevAddUnique(AList, ExpandFileName(Candidates[CandIdx]));
  finally
    Candidates.Free;
    Dirs.Free;
  end;
  Result := AList.Count;
end;

function GoParseVersion(const AText: string; var AMajor, AMinor: Integer): Boolean;
var
  TagPos, NumPos, NumEnd: Integer;
  Work: string;
begin
  Result := False;
  AMajor := 0;
  AMinor := 0;
  Work := AText;
  TagPos := Pos(' go1.', Work);
  if TagPos = 0 then
  begin
    if Copy(Work, 1, 4) <> 'go1.' then
      Exit;
    TagPos := 0;
  end;
  NumPos := TagPos + 3;               // на '1'
  if TagPos = 0 then
    NumPos := 3;
  NumEnd := NumPos;
  while (NumEnd <= Length(Work)) and (Work[NumEnd] in ['0'..'9']) do
    Inc(NumEnd);
  AMajor := StrToIntDef(Copy(Work, NumPos, NumEnd - NumPos), 0);
  if (NumEnd > Length(Work)) or (Work[NumEnd] <> '.') then
    Exit;
  NumPos := NumEnd + 1;
  NumEnd := NumPos;
  while (NumEnd <= Length(Work)) and (Work[NumEnd] in ['0'..'9']) do
    Inc(NumEnd);
  AMinor := StrToIntDef(Copy(Work, NumPos, NumEnd - NumPos), -1);
  Result := (AMajor > 0) and (AMinor >= 0);
end;

function GoVersionFitsOs(AMajor, AMinor, AOsMajor, AOsMinor: Integer): Boolean;
begin
  // Windows 7 - 6.1, 8 - 6.2, 8.1 - 6.3; Windows 10 - 10.0
  if (AOsMajor > 0) and (AOsMajor < 10) then
    Result := (AMajor = 1) and (AMinor <= 20)
  else
    Result := True;
end;

// ---------------------------------------------------------------------------
//  Проект
// ---------------------------------------------------------------------------

function GoProjectType(const AType: string): Boolean;
begin
  Result := CompareText(AType, GoProjectTypeName) = 0;
end;

function GoFindModDir(const ADir: string): string;
var
  Dir, Parent: string;
  Depth: Integer;
begin
  Result := '';
  if Trim(ADir) = '' then
    Exit;
  Dir := ExcludeTrailingPathDelimiter(ExpandFileName(Trim(ADir)));
  for Depth := 0 to 30 do
  begin
    if FileExists(IncludeTrailingPathDelimiter(Dir) + 'go.mod') then
    begin
      Result := Dir;
      Exit;
    end;
    Parent := ExcludeTrailingPathDelimiter(ExtractFilePath(Dir));
    if (Parent = '') or (Parent = Dir) then
      Exit;
    Dir := Parent;
  end;
end;

function GoModuleName(const AModDir: string): string;
var
  Lines: TStringList;
  LineIdx: Integer;
  LineText: string;
begin
  Result := '';
  if not FileExists(IncludeTrailingPathDelimiter(AModDir) + 'go.mod') then
    Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(IncludeTrailingPathDelimiter(AModDir) + 'go.mod');
    except
      Exit;
    end;
    for LineIdx := 0 to Lines.Count - 1 do
    begin
      LineText := Trim(Lines[LineIdx]);
      if Copy(LineText, 1, 7) = 'module ' then
      begin
        Result := Trim(Copy(LineText, 8, MaxInt));
        if (Result <> '') and (Result[1] = '"') then
          Result := StringReplace(Result, '"', '', [rfReplaceAll]);
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

function GoFilesIn(const ADir: string): string;
var
  SR: TSearchRec;
  Names: TStringList;
  NameIdx: Integer;
  LowName: string;
begin
  Result := '';
  Names := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.go', faAnyFile,
                 SR) = 0 then
    try
      repeat
        LowName := LowerCase(SR.Name);
        if ((SR.Attr and faDirectory) = 0) and
           (ExtractFileExt(LowName) = '.go') and
           (Copy(LowName, Length(LowName) - 7, 8) <> '_test.go') then
          Names.Add(SR.Name);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
    Names.Sort;
    for NameIdx := 0 to Names.Count - 1 do
    begin
      if Result <> '' then
        Result := Result + ' ';
      if Pos(' ', Names[NameIdx]) > 0 then
        Result := Result + '"' + Names[NameIdx] + '"'
      else
        Result := Result + Names[NameIdx];
    end;
  finally
    Names.Free;
  end;
end;

function GoPathToStore(const AProjectDir, APath: string): string;
var
  BaseDir: string;
begin
  Result := Trim(APath);
  if (Result = '') or (Trim(AProjectDir) = '') then
    Exit;
  BaseDir := IncludeTrailingPathDelimiter(Trim(AProjectDir));
  if CompareText(IncludeTrailingPathDelimiter(Result), BaseDir) = 0 then
    Result := '.'
  else if CompareText(Copy(Result, 1, Length(BaseDir)), BaseDir) = 0 then
    Result := Copy(Result, Length(BaseDir) + 1, MaxInt);
end;

function GoPathFromStore(const AProjectDir, AValue: string): string;
var
  Value: string;
begin
  Value := Trim(AValue);
  Result := '';
  if Value = '' then
    Exit;
  if Value = '.' then
  begin
    Result := ExcludeTrailingPathDelimiter(Trim(AProjectDir));
    Exit;
  end;
  if (ExtractFileDrive(Value) <> '') or (Value[1] in ['\', '/']) or
     (Trim(AProjectDir) = '') then
    Result := Value
  else
    Result := ExpandFileName(IncludeTrailingPathDelimiter(Trim(AProjectDir)) +
                             Value);
end;

function GoDefaultOutput(const APkgDir: string): string;
var
  ExeName: string;
begin
  ExeName := ExtractFileName(ExcludeTrailingPathDelimiter(APkgDir));
  if ExeName = '' then
    ExeName := 'main';
  Result := IncludeTrailingPathDelimiter(APkgDir) + ExeName +
    {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
end;

// Пакет и exe по папке пакета: с go.mod (в ней или выше) - '.', без него -
// список .go файлов папки (go build без модуля собирает только файлы)
procedure GoFillDefaults(var ASettings: TGoSettings);
begin
  if GoFindModDir(ASettings.PkgDir) <> '' then
    ASettings.Package := '.'
  else
    ASettings.Package := GoFilesIn(ASettings.PkgDir);
  if ASettings.Output = '' then
    ASettings.Output := GoDefaultOutput(ASettings.PkgDir);
end;

function GoEmptySettings: TGoSettings;
begin
  Result.ProjectDir := '';
  Result.PkgDir := '';
  Result.Package := '';
  Result.Output := '';
  Result.Flags := '';
  Result.Tool := '';
  Result.Cgo := False;
  Result.RunArgs := '';
  Result.RunDir := '';
end;

procedure GoLoadSettings(APrj: TProjectIni; const AProjectDir: string;
                         var ASettings: TGoSettings);
begin
  ASettings.ProjectDir := '';
  if Trim(AProjectDir) <> '' then
    ASettings.ProjectDir := IncludeTrailingPathDelimiter(Trim(AProjectDir));
  ASettings.PkgDir := ExcludeTrailingPathDelimiter(GoPathFromStore(
    ASettings.ProjectDir, APrj.ReadString(GoSection, 'Dir', '')));
  // Не задана - папка проекта (там main.go и go.mod заготовки)
  if ASettings.PkgDir = '' then
    ASettings.PkgDir := ExcludeTrailingPathDelimiter(ASettings.ProjectDir);
  ASettings.Output := GoPathFromStore(ASettings.ProjectDir,
    APrj.ReadString(GoSection, 'Output', ''));
  ASettings.Flags := Trim(APrj.ReadString(GoSection, 'Flags', ''));
  ASettings.Tool := GoPathFromStore(ASettings.ProjectDir,
    APrj.ReadString(GoSection, 'Tool', ''));
  ASettings.Cgo := APrj.ReadString(GoSection, 'Cgo', '0') = '1';
  ASettings.RunArgs := Trim(APrj.ReadString(GoSection, 'RunArgs', ''));
  ASettings.RunDir := ExcludeTrailingPathDelimiter(GoPathFromStore(
    ASettings.ProjectDir, APrj.ReadString(GoSection, 'RunDir', '')));
  GoFillDefaults(ASettings);
end;

procedure GoSaveSettings(APrj: TProjectIni; const ASettings: TGoSettings);
var
  PkgText, OutText: string;
begin
  PkgText := GoPathToStore(ASettings.ProjectDir, ASettings.PkgDir);
  if PkgText = '.' then
    PkgText := '';
  APrj.WriteString(GoSection, 'Dir', PkgText);
  // exe по умолчанию не записывается: при переименовании папки он следует
  // за ней
  OutText := '';
  if CompareText(ASettings.Output, GoDefaultOutput(ASettings.PkgDir)) <> 0 then
    OutText := GoPathToStore(ASettings.ProjectDir, ASettings.Output);
  APrj.WriteString(GoSection, 'Output', OutText);
  APrj.WriteString(GoSection, 'Flags', Trim(ASettings.Flags));
  APrj.WriteString(GoSection, 'Tool',
                   GoPathToStore(ASettings.ProjectDir, ASettings.Tool));
  if ASettings.Cgo then
    APrj.WriteString(GoSection, 'Cgo', '1')
  else
    APrj.WriteString(GoSection, 'Cgo', '0');
  APrj.WriteString(GoSection, 'RunArgs', Trim(ASettings.RunArgs));
  APrj.WriteString(GoSection, 'RunDir',
                   GoPathToStore(ASettings.ProjectDir, ASettings.RunDir));
end;

procedure GoSettingsForFile(const AFile: string; var ASettings: TGoSettings);
var
  ModDir, ExeName: string;
begin
  ModDir := GoFindModDir(ExtractFilePath(AFile));
  ASettings.ProjectDir := IncludeTrailingPathDelimiter(
    ExtractFilePath(ExpandFileName(AFile)));
  ASettings.PkgDir := ExcludeTrailingPathDelimiter(ASettings.ProjectDir);
  ASettings.Flags := '';
  ASettings.Tool := '';
  ASettings.Cgo := False;
  ASettings.RunArgs := '';
  ASettings.RunDir := '';
  if ModDir <> '' then
  begin
    // Файл модуля: собирается пакет его папки
    ASettings.Package := '.';
    ExeName := ExtractFileName(ASettings.PkgDir);
  end
  else
  begin
    // Одиночный файл без go.mod: только он
    ASettings.Package := ExtractFileName(AFile);
    if Pos(' ', ASettings.Package) > 0 then
      ASettings.Package := '"' + ASettings.Package + '"';
    ExeName := ChangeFileExt(ExtractFileName(AFile), '');
  end;
  ASettings.Output := ASettings.ProjectDir + ExeName +
    {$IFDEF UNIX}''{$ELSE}'.exe'{$ENDIF};
end;

function GoBuildArgs(const ASettings: TGoSettings): string;
begin
  Result := 'build -o "' + ASettings.Output + '"';
  if Trim(ASettings.Flags) <> '' then
    Result := Result + ' ' + Trim(ASettings.Flags);
  Result := Result + ' ' + ASettings.Package;
end;

function GoRunDir(const ASettings: TGoSettings): string;
begin
  Result := ASettings.RunDir;
  if (Result = '') and (ASettings.Output <> '') then
    Result := ExcludeTrailingPathDelimiter(ExtractFilePath(ASettings.Output));
end;

procedure GoDescribeBuild(const ASettings: TGoSettings; ALines: TStrings);
var
  ModDir: string;
begin
  ALines.Clear;
  ALines.Add('Папка пакета: ' + ASettings.PkgDir);
  ModDir := GoFindModDir(ASettings.PkgDir);
  if ModDir <> '' then
    ALines.Add('go.mod:       ' + IncludeTrailingPathDelimiter(ModDir) +
               'go.mod (модуль ' + GoModuleName(ModDir) + ')')
  else
    ALines.Add('go.mod:       нет - собираются файлы: ' + ASettings.Package);
  ALines.Add('exe:          ' + ASettings.Output);
  if ASettings.Cgo then
    ALines.Add('cgo:          включён (CGO_ENABLED=1)')
  else
    ALines.Add('cgo:          выключен (CGO_ENABLED=0)');
  if ASettings.RunArgs <> '' then
    ALines.Add('Run:          ' + ASettings.Output + ' ' + ASettings.RunArgs);
end;

end.
