unit FarFileOp;

// ---------------------------------------------------------------------------
//  Операции с файлами uniFAR / unIDE FAR без SHFileOperation: копирование,
//  перенос, удаление (в корзину и мимо неё). Своя реализация, чтобы окна
//  хода, ошибок и вопросов были свои, в стиле FAR (их рисует UnFar).
//
//  Работа идёт порциями в главном потоке: Step(мс) делает, сколько успеет
//  за отведённое время, и возвращает состояние. Окно перерисовывается
//  между порциями (их вызывает таймер UnFar), поэтому программа не
//  замирает и Esc срабатывает сразу.
//
//  Порядок: сначала подсчёт (osScan) - сколько файлов и байт, потом сама
//  операция (osRun). Ошибка - osError: работа стоит, пока UnFar не
//  передаст ответ (Answer: Retry, Skip, Skip all, Cancel).
//
//  Перенос в пределах одного диска - MoveFileExW (переименование, мгновенно,
//  и для папок целиком). На другой диск - копирование и удаление исходного.
//  Копирование файла - блоками по 1 МБ (ход внутри большого файла виден),
//  затем время и атрибуты как у исходного.
//
//  Корзина: в Windows у неё нет другого программного входа, кроме
//  оболочки, поэтому удаление в корзину - SHFileOperationW по одному
//  элементу с флагами без окон (FOF_SILENT, FOF_NOCONFIRMATION,
//  FOF_NOERRORUI); ход и ошибки показывает UnFar. Так же делает FAR.
// ---------------------------------------------------------------------------

// Free Pascal (uniFAR): исходник в кодировке Windows-1251 - строки с
// кириллицей в WideString без кракозябр. Delphi 7 эту строку пропускает
{$IFDEF FPC}{$CODEPAGE CP1251}{$ENDIF}

interface

uses
  Windows, SysUtils;

type
  TFarOpKind = (okCopy, okMove, okDelete, okRecycle);
  TFarOpState = (osScan, osRun, osError, osDone);
  TFarOpAnswer = (oaRetry, oaSkip, oaSkipAll, oaCancel);

  // Что сейчас делается - для первой строки окна хода
  TFarOpAction = (oaNone, oaScanning, oaCopying, oaMoving, oaDeleting,
    oaRecycling);

  TFarOpTaskKind = (
    tkItem,        // копировать / перенести файл или папку
    tkDirDone,     // папка скопирована: атрибуты; перенос - убрать исходную
    tkDelete,      // удалить файл или папку
    tkDelDirDone,  // содержимое папки удалено - удалить саму папку
    tkRecycle,     // в корзину (элемент целиком)
    tkRemoveDir);  // убрать пустую папку (разобранные при переносе)

  TFarOpTask = record
    Kind: TFarOpTaskKind;
    Source: WideString;
    Dest: WideString;
    Append: Boolean;       // tkItem: дописать в конец существующего файла
    Attr: DWORD;           // tkDirDone: атрибуты исходной папки
  end;
  TFarOpTasks = array of TFarOpTask;

  TFarFileOp = class
  private
    FKind: TFarOpKind;
    FState: TFarOpState;
    FItems: TFarOpTasks;       // верхние задачи, по порядку
    FNextItem: Integer;
    FStack: TFarOpTasks;       // разобранная текущая задача (вершина - конец)
    FScanStack: array of WideString;
    FScanItem: Integer;
    // Файл, который копируется сейчас
    FFileOpen: Boolean;
    FSourceHandle: THandle;
    FDestHandle: THandle;
    FDestCreated: Boolean;     // файл назначения создан нами (не Append)
    FFileTask: TFarOpTask;
    FFileAttr: DWORD;
    FBuffer: array of Byte;
    // Ход
    FAction: TFarOpAction;
    FCurSource: WideString;
    FCurDest: WideString;
    FFileSize: Int64;
    FFileDone: Int64;
    FTotalBytes: Int64;
    FBytesDone: Int64;
    FTotalFiles: Integer;
    FFilesDone: Integer;
    FStartTick: Cardinal;
    FRunTick: Cardinal;
    // Ошибка
    FErrorTitle: WideString;
    FErrorPath: WideString;
    FErrorDest: WideString;
    FErrorText: WideString;
    FErrorTask: TFarOpTask;
    FErrorInFile: Boolean;
    FSkipAll: Boolean;
    FSkipped: Integer;
    FCancelled: Boolean;
    procedure Push(const ATask: TFarOpTask);
    procedure PushChildren(const ATask: TFarOpTask; AChildKind: TFarOpTaskKind);
    function ScanStep: Boolean;
    procedure ScanCount(const APath, ADest: WideString);
    procedure RunStep;
    procedure RunTask(const ATask: TFarOpTask);
    procedure DoItem(const ATask: TFarOpTask);
    procedure DoDirDone(const ATask: TFarOpTask);
    procedure DoDelete(const ATask: TFarOpTask);
    procedure DoDelDirDone(const ATask: TFarOpTask);
    procedure DoRecycle(const ATask: TFarOpTask);
    function FileBegin(const ATask: TFarOpTask; AAttr: DWORD): Boolean;
    procedure FileChunk;
    procedure FileFinish;
    procedure FileClose(ADropDest: Boolean);
    procedure Fail(const ATask: TFarOpTask; const ATitle, APath,
      ADest: WideString; ACode: DWORD; AInFile: Boolean);
  public
    constructor Create(AKind: TFarOpKind);
    destructor Destroy; override;
    // Копирование / перенос: ASource -> ADest (полные пути, ADest - с
    // именем). AAppend - дописать файл в конец существующего
    procedure AddItem(const ASource, ADest: WideString; AAppend: Boolean);
    // Удаление (okDelete, okRecycle): полный путь
    procedure AddDelete(const APath: WideString);
    // После всего: убрать папку, если она пуста (ошибки не показываются)
    procedure AddRemoveDir(const APath: WideString);
    // Порция работы, не дольше ABudgetMs (примерно). Результат - состояние
    function Step(ABudgetMs: Cardinal): TFarOpState;
    // Ответ на ошибку (состояние osError)
    procedure Answer(AAnswer: TFarOpAnswer);
    // Прервать: открытый файл закрыть, недописанную копию удалить
    procedure Cancel;
    // Время с начала операции (без подсчёта), мс
    function RunMs: Cardinal;

    property Kind: TFarOpKind read FKind;
    property State: TFarOpState read FState;
    property Action: TFarOpAction read FAction;
    property CurSource: WideString read FCurSource;
    property CurDest: WideString read FCurDest;
    property FileSize: Int64 read FFileSize;
    property FileDone: Int64 read FFileDone;
    property TotalBytes: Int64 read FTotalBytes;
    property BytesDone: Int64 read FBytesDone;
    property TotalFiles: Integer read FTotalFiles;
    property FilesDone: Integer read FFilesDone;
    property ErrorTitle: WideString read FErrorTitle;
    property ErrorPath: WideString read FErrorPath;
    property ErrorDest: WideString read FErrorDest;
    property ErrorText: WideString read FErrorText;
    property Skipped: Integer read FSkipped;
    property Cancelled: Boolean read FCancelled;
  end;

// Удалить папку со всем содержимым без окон и вопросов (временные папки
// архивов). Ссылки на папки удаляются без содержимого
procedure FarOpDeleteTree(const ADir: WideString);

implementation

const
  OpChunkSize = 1024 * 1024;
  OpShareDelete = $00000004;      // FILE_SHARE_DELETE (нет в Delphi 7)
  OpAttrReparse = $00000400;      // FILE_ATTRIBUTE_REPARSE_POINT
  OpMoveReplace = $00000001;      // MOVEFILE_REPLACE_EXISTING
  OpErrorNotSameDevice = 17;      // ERROR_NOT_SAME_DEVICE
  OpErrorAlreadyExists = 183;     // ERROR_ALREADY_EXISTS
  OpErrorDirNotEmpty = 145;       // ERROR_DIR_NOT_EMPTY
  OpInvalidAttr = DWORD($FFFFFFFF);

  OpFoDelete = 3;
  OpFofSilent = $4;
  OpFofNoConfirmation = $10;
  OpFofAllowUndo = $40;
  OpFofNoErrorUI = $400;

type
  // SHFILEOPSTRUCTW: в 32-битной Windows без выравнивания (packed),
  // в 64-битной - обычное выравнивание (как TFarShFileOp в UnFar)
  TOpShFileOp = {$IFDEF CPU64}record{$ELSE}packed record{$ENDIF}
    Wnd: HWND;
    Func: UINT;
    From: PWideChar;
    Dest: PWideChar;
    Flags: Word;
    AnyAborted: BOOL;
    NameMappings: Pointer;
    ProgressTitle: PWideChar;
  end;

function OpShFileOperation(var AOp: TOpShFileOp): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_SHFileOperationW'{$ELSE}'shell32.dll' name 'SHFileOperationW'{$ENDIF};

// Путь длиннее MAX_PATH - с префиксом \\?\ (Windows), иначе как есть
function OpLong(const APath: WideString): WideString;
begin
  Result := APath;
{$IFNDEF UNIX}
  if Length(APath) < MAX_PATH - 12 then
    Exit;
  if Copy(APath, 1, 4) = '\\?\' then
    Exit;
  if Copy(APath, 1, 2) = '\\' then
    Result := '\\?\UNC\' + Copy(APath, 3, MaxInt)
  else
    Result := '\\?\' + APath;
{$ENDIF}
end;

function OpSep: WideChar;
begin
{$IFDEF UNIX}
  Result := '/';
{$ELSE}
  Result := '\';
{$ENDIF}
end;

function OpErrorText(ACode: DWORD): WideString;
begin
  if ACode = 0 then
    Result := ''
  else
    Result := WideString(SysErrorMessage(ACode));
end;

// Сведения о файле или папке: атрибуты и размер. False - нет такого
function OpInfo(const APath: WideString; var AAttr: DWORD;
  var ASize: Int64): Boolean;
var
  FindHandle: THandle;
  FindData: TWin32FindDataW;
begin
  AAttr := GetFileAttributesW(PWideChar(OpLong(APath)));
  ASize := 0;
  Result := AAttr <> OpInvalidAttr;
  if not Result or (AAttr and FILE_ATTRIBUTE_DIRECTORY <> 0) then
    Exit;
  FindHandle := FindFirstFileW(PWideChar(OpLong(APath)), FindData);
  if FindHandle <> INVALID_HANDLE_VALUE then
  begin
    ASize := Int64(FindData.nFileSizeHigh) shl 32 + FindData.nFileSizeLow;
    Windows.FindClose(FindHandle);
  end;
end;

// Время создания, доступа и записи файла (из FindFirstFileW: GetFileTime
// нет в слое WinAPI для Linux)
function OpTimes(const APath: WideString; var ACreate, AAccess,
  AWrite: TFileTime): Boolean;
var
  FindHandle: THandle;
  FindData: TWin32FindDataW;
begin
  FindHandle := FindFirstFileW(PWideChar(OpLong(APath)), FindData);
  Result := FindHandle <> INVALID_HANDLE_VALUE;
  if not Result then
    Exit;
  ACreate := FindData.ftCreationTime;
  AAccess := FindData.ftLastAccessTime;
  AWrite := FindData.ftLastWriteTime;
  Windows.FindClose(FindHandle);
end;

// Один и тот же диск (буква или \\сервер\ресурс): перенос - переименованием
function OpSameVolume(const ASource, ADest: WideString): Boolean;

  function VolumeOf(const APath: WideString): WideString;
  var
    SlashCount, CharIndex: Integer;
  begin
    Result := '';
    if (Length(APath) >= 2) and (APath[2] = ':') then
      Result := WideUpperCase(Copy(APath, 1, 2))
    else if Copy(APath, 1, 2) = '\\' then
    begin
      SlashCount := 0;
      for CharIndex := 3 to Length(APath) do
        if APath[CharIndex] = '\' then
        begin
          Inc(SlashCount);
          if SlashCount = 2 then
          begin
            Result := WideUpperCase(Copy(APath, 1, CharIndex - 1));
            Exit;
          end;
        end;
      Result := WideUpperCase(APath);
    end;
  end;

begin
{$IFDEF UNIX}
  Result := True;   // rename сам скажет EXDEV - тогда копирование
{$ELSE}
  Result := (VolumeOf(ASource) <> '') and
    (VolumeOf(ASource) = VolumeOf(ADest));
{$ENDIF}
end;

type
  TOpNames = array of WideString;

// Имена в папке (без '.' и '..'); False - папку не прочитать (код в ACode)
function OpReadDir(const ADir: WideString; var ANames: TOpNames;
  var ACode: DWORD): Boolean;
var
  FindHandle: THandle;
  FindData: TWin32FindDataW;
  FoundName: WideString;
  NameCount: Integer;
begin
  ANames := nil;
  ACode := 0;
  NameCount := 0;
  FindHandle := FindFirstFileW(PWideChar(OpLong(ADir + OpSep + '*')),
    FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
  begin
    ACode := GetLastError;
    // Пустая папка в корне диска - ERROR_FILE_NOT_FOUND: не ошибка
    Result := ACode = ERROR_FILE_NOT_FOUND;
    if Result then
      ACode := 0;
    Exit;
  end;
  try
    repeat
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName <> '.') and (FoundName <> '..') then
      begin
        if NameCount = Length(ANames) then
          SetLength(ANames, NameCount * 2 + 16);
        ANames[NameCount] := FoundName;
        Inc(NameCount);
      end;
    until not FindNextFileW(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;
  SetLength(ANames, NameCount);
  Result := True;
end;

// Снять «только чтение» (и скрытый / системный), чтобы файл можно было
// заменить или удалить
procedure OpClearAttr(const APath: WideString; AAttr: DWORD);
begin
  if AAttr and (FILE_ATTRIBUTE_READONLY or FILE_ATTRIBUTE_HIDDEN or
     FILE_ATTRIBUTE_SYSTEM) <> 0 then
    SetFileAttributesW(PWideChar(OpLong(APath)), FILE_ATTRIBUTE_NORMAL);
end;

procedure FarOpDeleteTree(const ADir: WideString);
var
  Dir: WideString;
  Names: TOpNames;
  NameIndex: Integer;
  ItemPath: WideString;
  Attr, Code: DWORD;
begin
  Dir := ADir;
  if (Length(Dir) > 3) and (Dir[Length(Dir)] = OpSep) then
    SetLength(Dir, Length(Dir) - 1);
  if Dir = '' then
    Exit;
  Attr := GetFileAttributesW(PWideChar(OpLong(Dir)));
  if (Attr = OpInvalidAttr) or (Attr and FILE_ATTRIBUTE_DIRECTORY = 0) then
    Exit;
  if (Attr and OpAttrReparse = 0) and OpReadDir(Dir, Names, Code) then
    for NameIndex := 0 to High(Names) do
    begin
      ItemPath := Dir + OpSep + Names[NameIndex];
      Attr := GetFileAttributesW(PWideChar(OpLong(ItemPath)));
      if Attr = OpInvalidAttr then
        Continue;
      if Attr and FILE_ATTRIBUTE_DIRECTORY <> 0 then
        FarOpDeleteTree(ItemPath)
      else
      begin
        OpClearAttr(ItemPath, Attr);
        DeleteFileW(PWideChar(OpLong(ItemPath)));
      end;
    end;
  OpClearAttr(Dir, GetFileAttributesW(PWideChar(OpLong(Dir))));
  RemoveDirectoryW(PWideChar(OpLong(Dir)));
end;

{ TFarFileOp }

constructor TFarFileOp.Create(AKind: TFarOpKind);
begin
  inherited Create;
  FKind := AKind;
  FState := osScan;
  FSourceHandle := INVALID_HANDLE_VALUE;
  FDestHandle := INVALID_HANDLE_VALUE;
  FStartTick := GetTickCount;
  FAction := oaScanning;
end;

destructor TFarFileOp.Destroy;
begin
  FileClose(False);
  inherited Destroy;
end;

procedure TFarFileOp.AddItem(const ASource, ADest: WideString;
  AAppend: Boolean);
var
  ItemIndex: Integer;
begin
  ItemIndex := Length(FItems);
  SetLength(FItems, ItemIndex + 1);
  FItems[ItemIndex].Kind := tkItem;
  FItems[ItemIndex].Source := ASource;
  FItems[ItemIndex].Dest := ADest;
  FItems[ItemIndex].Append := AAppend;
end;

procedure TFarFileOp.AddDelete(const APath: WideString);
var
  ItemIndex: Integer;
begin
  ItemIndex := Length(FItems);
  SetLength(FItems, ItemIndex + 1);
  if FKind = okRecycle then
    FItems[ItemIndex].Kind := tkRecycle
  else
    FItems[ItemIndex].Kind := tkDelete;
  FItems[ItemIndex].Source := APath;
  FItems[ItemIndex].Dest := '';
end;

procedure TFarFileOp.AddRemoveDir(const APath: WideString);
var
  ItemIndex: Integer;
begin
  ItemIndex := Length(FItems);
  SetLength(FItems, ItemIndex + 1);
  FItems[ItemIndex].Kind := tkRemoveDir;
  FItems[ItemIndex].Source := APath;
  FItems[ItemIndex].Dest := '';
end;

procedure TFarFileOp.Push(const ATask: TFarOpTask);
var
  TaskIndex: Integer;
begin
  TaskIndex := Length(FStack);
  SetLength(FStack, TaskIndex + 1);
  FStack[TaskIndex] := ATask;
end;

// Содержимое папки ATask.Source - задачами AChildKind (в стек - с конца,
// чтобы выполнялись по порядку). Папку не прочитать - Fail
procedure TFarFileOp.PushChildren(const ATask: TFarOpTask;
  AChildKind: TFarOpTaskKind);
var
  Names: TOpNames;
  NameIndex: Integer;
  Code: DWORD;
  Child: TFarOpTask;
begin
  if not OpReadDir(ATask.Source, Names, Code) then
  begin
    Fail(ATask, 'Cannot read the folder', ATask.Source, '', Code, False);
    Exit;
  end;
  Child.Kind := AChildKind;
  Child.Append := False;
  Child.Attr := 0;
  for NameIndex := High(Names) downto 0 do
  begin
    Child.Source := ATask.Source + OpSep + Names[NameIndex];
    if ATask.Dest <> '' then
      Child.Dest := ATask.Dest + OpSep + Names[NameIndex]
    else
      Child.Dest := '';
    Push(Child);
  end;
end;

// ---------------------------------------------------------------------------
//  Подсчёт: файлов и байт (перенос на тот же диск - элемент целиком,
//  без байт; корзина - верхние элементы)
// ---------------------------------------------------------------------------

procedure TFarFileOp.ScanCount(const APath, ADest: WideString);
var
  Attr: DWORD;
  Size: Int64;
begin
  if not OpInfo(APath, Attr, Size) then
    Exit;
  if Attr and FILE_ATTRIBUTE_DIRECTORY = 0 then
  begin
    Inc(FTotalFiles);
    if (FKind = okCopy) or ((FKind = okMove) and
       not OpSameVolume(APath, ADest)) then
      Inc(FTotalBytes, Size);
    Exit;
  end;
  // Папка: перенос на тот же диск - одним шагом; ссылка на папку при
  // удалении - без содержимого
  if ((FKind = okMove) and OpSameVolume(APath, ADest)) or
     ((FKind = okDelete) and (Attr and OpAttrReparse <> 0)) then
  begin
    Inc(FTotalFiles);
    Exit;
  end;
  if FKind = okDelete then
    Inc(FTotalFiles);   // сама папка - тоже шаг удаления
  SetLength(FScanStack, Length(FScanStack) + 1);
  FScanStack[High(FScanStack)] := APath;
end;

// Шаг подсчёта: одна папка из стека или один верхний элемент. False -
// подсчёт закончен
function TFarFileOp.ScanStep: Boolean;
var
  Dir: WideString;
  Names: TOpNames;
  NameIndex: Integer;
  Code: DWORD;
begin
  Result := True;
  if Length(FScanStack) > 0 then
  begin
    Dir := FScanStack[High(FScanStack)];
    SetLength(FScanStack, Length(FScanStack) - 1);
    FCurSource := Dir;
    // Ошибки чтения здесь не показываются: их покажет сама операция
    if OpReadDir(Dir, Names, Code) then
      for NameIndex := 0 to High(Names) do
        ScanCount(Dir + OpSep + Names[NameIndex], '');
    Exit;
  end;
  if FScanItem <= High(FItems) then
  begin
    case FItems[FScanItem].Kind of
      tkItem, tkDelete:
        ScanCount(FItems[FScanItem].Source, FItems[FScanItem].Dest);
      tkRecycle:
        Inc(FTotalFiles);
    end;
    Inc(FScanItem);
    Exit;
  end;
  Result := False;
end;

// ---------------------------------------------------------------------------
//  Операция
// ---------------------------------------------------------------------------

function TFarFileOp.Step(ABudgetMs: Cardinal): TFarOpState;
var
  StepStart: Cardinal;
begin
  StepStart := GetTickCount;
  while FState in [osScan, osRun] do
  begin
    if FState = osScan then
    begin
      // Корзина: считать нечего, кроме верхних элементов
      if not ScanStep then
      begin
        FState := osRun;
        FRunTick := GetTickCount;
        FAction := oaNone;
        if FBuffer = nil then
          SetLength(FBuffer, OpChunkSize);
      end;
    end
    else
      RunStep;
    if GetTickCount - StepStart >= ABudgetMs then
      Break;
  end;
  Result := FState;
end;

procedure TFarFileOp.RunStep;
var
  Task: TFarOpTask;
begin
  if FFileOpen then
  begin
    FileChunk;
    Exit;
  end;
  if Length(FStack) = 0 then
  begin
    if FNextItem > High(FItems) then
    begin
      FState := osDone;
      FAction := oaNone;
      Exit;
    end;
    Push(FItems[FNextItem]);
    Inc(FNextItem);
  end;
  Task := FStack[High(FStack)];
  SetLength(FStack, Length(FStack) - 1);
  RunTask(Task);
end;

procedure TFarFileOp.RunTask(const ATask: TFarOpTask);
begin
  case ATask.Kind of
    tkItem: DoItem(ATask);
    tkDirDone: DoDirDone(ATask);
    tkDelete: DoDelete(ATask);
    tkDelDirDone: DoDelDirDone(ATask);
    tkRecycle: DoRecycle(ATask);
    tkRemoveDir:
      RemoveDirectoryW(PWideChar(OpLong(ATask.Source)));
  end;
end;

// Ошибка: работа стоит до ответа. Skip all уже выбран - пропуск без окна
procedure TFarFileOp.Fail(const ATask: TFarOpTask; const ATitle, APath,
  ADest: WideString; ACode: DWORD; AInFile: Boolean);
begin
  if FSkipAll then
  begin
    FErrorTask := ATask;
    FErrorInFile := AInFile;
    Inc(FSkipped);
    if AInFile then
    begin
      Inc(FBytesDone, FFileSize - FFileDone);
      FileClose(True);
    end;
    Inc(FFilesDone);
    Exit;
  end;
  FErrorTitle := ATitle;
  FErrorPath := APath;
  FErrorDest := ADest;
  FErrorText := OpErrorText(ACode);
  FErrorTask := ATask;
  FErrorInFile := AInFile;
  FState := osError;
end;

procedure TFarFileOp.Answer(AAnswer: TFarOpAnswer);
begin
  if FState <> osError then
    Exit;
  case AAnswer of
    oaRetry:
      begin
        if FErrorInFile then
        begin
          // Файл - заново с начала
          Dec(FBytesDone, FFileDone);
          FileClose(True);
        end;
        Push(FErrorTask);
        FState := osRun;
      end;
    oaSkip, oaSkipAll:
      begin
        if AAnswer = oaSkipAll then
          FSkipAll := True;
        Inc(FSkipped);
        if FErrorInFile then
        begin
          // Остаток файла - как сделанный, чтобы общий ход шёл дальше
          Inc(FBytesDone, FFileSize - FFileDone);
          FileClose(True);
        end;
        Inc(FFilesDone);
        FState := osRun;
      end;
  else
    Cancel;
  end;
end;

procedure TFarFileOp.Cancel;
begin
  FileClose(True);
  FCancelled := True;
  FStack := nil;
  FState := osDone;
  FAction := oaNone;
end;

function TFarFileOp.RunMs: Cardinal;
begin
  if FState = osScan then
    Result := 0
  else
    Result := GetTickCount - FRunTick;
end;

// Копировать / перенести файл или папку
procedure TFarFileOp.DoItem(const ATask: TFarOpTask);
var
  Attr, DestAttr, Code: DWORD;
  Size: Int64;
  DirTask: TFarOpTask;
begin
  FCurSource := ATask.Source;
  FCurDest := ATask.Dest;
  if FKind = okMove then
    FAction := oaMoving
  else
    FAction := oaCopying;
  if not OpInfo(ATask.Source, Attr, Size) then
  begin
    Code := GetLastError;
    Fail(ATask, 'Cannot find the file', ATask.Source, '', Code, False);
    Exit;
  end;

  // Перенос на тот же диск - переименованием (файл или папка целиком)
  if (FKind = okMove) and not ATask.Append and
     OpSameVolume(ATask.Source, ATask.Dest) then
  begin
    DestAttr := GetFileAttributesW(PWideChar(OpLong(ATask.Dest)));
    // Замена файла уже подтверждена (окно Warning)
    if (DestAttr <> OpInvalidAttr) and
       (DestAttr and FILE_ATTRIBUTE_DIRECTORY = 0) and
       (Attr and FILE_ATTRIBUTE_DIRECTORY = 0) then
      OpClearAttr(ATask.Dest, DestAttr);
    if MoveFileExW(PWideChar(OpLong(ATask.Source)),
       PWideChar(OpLong(ATask.Dest)), OpMoveReplace) then
    begin
      Inc(FFilesDone);
      Exit;
    end;
    Code := GetLastError;
    if Code <> OpErrorNotSameDevice then
    begin
      Fail(ATask, 'Cannot move the file', ATask.Source, ATask.Dest, Code,
        False);
      Exit;
    end;
    // Другой том (точка подключения и т.п.) - копированием
  end;

  if Attr and FILE_ATTRIBUTE_DIRECTORY = 0 then
  begin
    FileBegin(ATask, Attr);
    Exit;
  end;

  // Папка: создать, потом содержимое, потом атрибуты (и удаление исходной)
  if not CreateDirectoryW(PWideChar(OpLong(ATask.Dest)), nil) then
  begin
    Code := GetLastError;
    if (Code <> OpErrorAlreadyExists) or
       (GetFileAttributesW(PWideChar(OpLong(ATask.Dest))) and
        FILE_ATTRIBUTE_DIRECTORY = 0) then
    begin
      Fail(ATask, 'Cannot create the folder', ATask.Dest, '', Code, False);
      Exit;
    end;
  end;
  DirTask := ATask;
  DirTask.Kind := tkDirDone;
  DirTask.Attr := Attr;
  Push(DirTask);
  PushChildren(ATask, tkItem);
  if FState = osError then
  begin
    // Папку не прочитать: Retry - заново этот же шаг (DirDone убрать)
    SetLength(FStack, Length(FStack) - 1);
  end;
end;

procedure TFarFileOp.DoDirDone(const ATask: TFarOpTask);
begin
  // Атрибуты папки (без «только чтение»: в Windows у папок он почти
  // ничего не значит, а мешает)
  SetFileAttributesW(PWideChar(OpLong(ATask.Dest)), ATask.Attr and
    not (FILE_ATTRIBUTE_DIRECTORY or FILE_ATTRIBUTE_READONLY or
    OpAttrReparse));
  // Перенос: исходная папка; не пуста (там пропущенное) - остаётся
  if FKind = okMove then
  begin
    OpClearAttr(ATask.Source, GetFileAttributesW(
      PWideChar(OpLong(ATask.Source))));
    RemoveDirectoryW(PWideChar(OpLong(ATask.Source)));
  end;
end;

procedure TFarFileOp.DoDelete(const ATask: TFarOpTask);
var
  Attr, Code: DWORD;
  Size: Int64;
  DirTask: TFarOpTask;
begin
  FCurSource := ATask.Source;
  FCurDest := '';
  FAction := oaDeleting;
  if not OpInfo(ATask.Source, Attr, Size) then
  begin
    Inc(FFilesDone);   // уже нет - удалять нечего
    Exit;
  end;
  if Attr and FILE_ATTRIBUTE_DIRECTORY = 0 then
  begin
    OpClearAttr(ATask.Source, Attr);
    if DeleteFileW(PWideChar(OpLong(ATask.Source))) then
      Inc(FFilesDone)
    else
    begin
      Code := GetLastError;
      Fail(ATask, 'Cannot delete the file', ATask.Source, '', Code, False);
    end;
    Exit;
  end;
  // Ссылка на папку - только она сама, содержимое не трогаем
  if Attr and OpAttrReparse <> 0 then
  begin
    DirTask := ATask;
    DirTask.Kind := tkDelDirDone;
    DoDelDirDone(DirTask);
    Exit;
  end;
  DirTask := ATask;
  DirTask.Kind := tkDelDirDone;
  Push(DirTask);
  PushChildren(ATask, tkDelete);
  if FState = osError then
    SetLength(FStack, Length(FStack) - 1);
end;

procedure TFarFileOp.DoDelDirDone(const ATask: TFarOpTask);
var
  Code: DWORD;
  Names: TOpNames;
begin
  FCurSource := ATask.Source;
  OpClearAttr(ATask.Source, GetFileAttributesW(
    PWideChar(OpLong(ATask.Source))));
  if RemoveDirectoryW(PWideChar(OpLong(ATask.Source))) then
  begin
    Inc(FFilesDone);
    Exit;
  end;
  Code := GetLastError;
  // Внутри остались пропущенные файлы - папка остаётся без вопроса
  if (Code = OpErrorDirNotEmpty) and (FSkipped > 0) and
     OpReadDir(ATask.Source, Names, Code) and (Length(Names) > 0) then
  begin
    Inc(FFilesDone);
    Exit;
  end;
  Fail(ATask, 'Cannot delete the folder', ATask.Source, '', Code, False);
end;

procedure TFarFileOp.DoRecycle(const ATask: TFarOpTask);
var
  ShellOp: TOpShFileOp;
  FromList: WideString;
  ResultCode: Integer;
begin
  FCurSource := ATask.Source;
  FCurDest := '';
  FAction := oaRecycling;
  if GetFileAttributesW(PWideChar(ATask.Source)) = OpInvalidAttr then
  begin
    Inc(FFilesDone);
    Exit;
  end;
  FromList := ATask.Source + WideChar(#0) + WideChar(#0);
  FillChar(ShellOp, SizeOf(ShellOp), 0);
  ShellOp.Wnd := 0;
  ShellOp.Func := OpFoDelete;
  ShellOp.From := PWideChar(FromList);
  ShellOp.Dest := nil;
  ShellOp.Flags := OpFofSilent or OpFofNoConfirmation or OpFofAllowUndo or
    OpFofNoErrorUI;
  ResultCode := OpShFileOperation(ShellOp);
  if (ResultCode = 0) and not ShellOp.AnyAborted then
  begin
    Inc(FFilesDone);
    Exit;
  end;
  // Коды SHFileOperation - не всегда коды Windows: текст - если он есть
  FErrorText := '';
  Fail(ATask, 'Cannot move to the Recycle Bin', ATask.Source, '',
    DWORD(ResultCode), False);
  if (FState = osError) and (FErrorText = '') then
    FErrorText := 'Error code ' + WideString(IntToStr(ResultCode));
end;

// ---------------------------------------------------------------------------
//  Копирование одного файла блоками
// ---------------------------------------------------------------------------

function TFarFileOp.FileBegin(const ATask: TFarOpTask; AAttr: DWORD): Boolean;
var
  Code, DestAttr, SizeHigh, SizeLow: DWORD;
begin
  Result := False;
  FFileTask := ATask;
  FFileAttr := AAttr;
  FFileDone := 0;
  FFileSize := 0;
  FDestCreated := False;
  FSourceHandle := CreateFileW(PWideChar(OpLong(ATask.Source)), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE or OpShareDelete, nil, OPEN_EXISTING,
    FILE_FLAG_SEQUENTIAL_SCAN, 0);
  if FSourceHandle = INVALID_HANDLE_VALUE then
  begin
    Code := GetLastError;
    Fail(ATask, 'Cannot open the file', ATask.Source, '', Code, False);
    Exit;
  end;
  SizeHigh := 0;
  SizeLow := GetFileSize(FSourceHandle, @SizeHigh);
  FFileSize := Int64(SizeHigh) shl 32 + SizeLow;
  if ATask.Append then
  begin
    FDestHandle := CreateFileW(PWideChar(OpLong(ATask.Dest)), GENERIC_WRITE,
      0, nil, OPEN_EXISTING, 0, 0);
    if FDestHandle <> INVALID_HANDLE_VALUE then
      SetFilePointer(FDestHandle, 0, nil, FILE_END);
  end
  else
  begin
    // Замена уже подтверждена: «только чтение» у старого файла не мешает
    DestAttr := GetFileAttributesW(PWideChar(OpLong(ATask.Dest)));
    if DestAttr <> OpInvalidAttr then
      OpClearAttr(ATask.Dest, DestAttr);
    FDestHandle := CreateFileW(PWideChar(OpLong(ATask.Dest)), GENERIC_WRITE,
      0, nil, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL or
      FILE_FLAG_SEQUENTIAL_SCAN, 0);
    FDestCreated := FDestHandle <> INVALID_HANDLE_VALUE;
  end;
  if FDestHandle = INVALID_HANDLE_VALUE then
  begin
    Code := GetLastError;
    CloseHandle(FSourceHandle);
    FSourceHandle := INVALID_HANDLE_VALUE;
    Fail(ATask, 'Cannot create the file', ATask.Dest, '', Code, False);
    Exit;
  end;
  FFileOpen := True;
  Result := True;
end;

procedure TFarFileOp.FileChunk;
var
  ReadCount, WrittenCount, Code: DWORD;
begin
  ReadCount := 0;
  if not ReadFile(FSourceHandle, FBuffer[0], OpChunkSize, ReadCount, nil) then
  begin
    Code := GetLastError;
    Fail(FFileTask, 'Cannot read the file', FFileTask.Source, '', Code, True);
    Exit;
  end;
  if ReadCount = 0 then
  begin
    FileFinish;
    Exit;
  end;
  WrittenCount := 0;
  if not WriteFile(FDestHandle, FBuffer[0], ReadCount, WrittenCount, nil) or
     (WrittenCount <> ReadCount) then
  begin
    Code := GetLastError;
    Fail(FFileTask, 'Cannot write the file', FFileTask.Dest, '', Code, True);
    Exit;
  end;
  Inc(FFileDone, ReadCount);
  Inc(FBytesDone, ReadCount);
end;

// Файл дописан: время как у исходного, атрибуты; перенос - удалить исходный
procedure TFarFileOp.FileFinish;
var
  CreateTime, AccessTime, WriteTime: TFileTime;
  Code: DWORD;
  Task: TFarOpTask;
begin
  Task := FFileTask;
  if not Task.Append and OpTimes(Task.Source, CreateTime, AccessTime,
     WriteTime) then
    SetFileTime(FDestHandle, @CreateTime, @AccessTime, @WriteTime);
  CloseHandle(FSourceHandle);
  FSourceHandle := INVALID_HANDLE_VALUE;
  CloseHandle(FDestHandle);
  FDestHandle := INVALID_HANDLE_VALUE;
  FFileOpen := False;
  FDestCreated := False;
  if not Task.Append then
    SetFileAttributesW(PWideChar(OpLong(Task.Dest)), FFileAttr and
      not (FILE_ATTRIBUTE_DIRECTORY or OpAttrReparse));
  if FKind = okMove then
  begin
    OpClearAttr(Task.Source, FFileAttr);
    if not DeleteFileW(PWideChar(OpLong(Task.Source))) then
    begin
      Code := GetLastError;
      // Копия уже есть, исходный не удалён: Retry - снова только удаление
      // исходного (шаг tkDelete), без повторного копирования
      Task.Kind := tkDelete;
      Fail(Task, 'Cannot delete the source file', Task.Source, '', Code,
        False);
      Exit;
    end;
  end;
  Inc(FFilesDone);
end;

// Закрыть файлы копирования; ADropDest - недописанную копию удалить
procedure TFarFileOp.FileClose(ADropDest: Boolean);
begin
  if FSourceHandle <> INVALID_HANDLE_VALUE then
    CloseHandle(FSourceHandle);
  FSourceHandle := INVALID_HANDLE_VALUE;
  if FDestHandle <> INVALID_HANDLE_VALUE then
    CloseHandle(FDestHandle);
  FDestHandle := INVALID_HANDLE_VALUE;
  if FFileOpen and ADropDest and FDestCreated then
    DeleteFileW(PWideChar(OpLong(FFileTask.Dest)));
  FFileOpen := False;
  FDestCreated := False;
end;

end.
