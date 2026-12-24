unit PathEdit;

// ---------------------------------------------------------------------------
//  PATH Windows для unIDE (24.12.2026): чтение и запись PATH пользователя
//  (HKCU\Environment, без прав администратора), просмотр системного
//  (HKLM\...\Session Manager\Environment) и окно правки - Instruments -
//  Edit PATH. После записи - WM_SETTINGCHANGE "Environment": новые
//  программы видят PATH сразу, открытые окна cmd - после перезапуска.
//  Пользователь: «Это слишком сложно. Надо добавить в Unide редактирование
//  Path» (ручная правка через Свойства системы - Переменные среды).
//
//  Системный PATH идёт раньше пользовательского: программа из него
//  находится первой. Его здесь только видно - менять его можно лишь с
//  правами администратора.
//
//  Delphi 7 и FPC: строки - через WideString (string(...) - в кодировке
//  своей сборки), SendMessageTimeoutW - своим заголовком. На Linux - пусто.
// ---------------------------------------------------------------------------

interface

uses
  {$IFDEF MSWINDOWS}Windows, Messages,{$ENDIF} SysUtils, Classes, Controls,
  Forms, StdCtrls, ExtCtrls, Dialogs, StrUtils {$IFNDEF FPC}, FileCtrl{$ENDIF};

// PATH пользователя и системы как в реестре (с %ПЕРЕМЕННЫМИ%); '' - нет
function PathUserRead: string;
function PathSystemRead: string;
// Записать PATH пользователя (REG_EXPAND_SZ) и сообщить программам
function PathUserWrite(const AValue: string): Boolean;
// %ПЕРЕМЕННЫЕ% раскрыть
function PathExpand(const AText: string): string;
// Части PATH (через ;) в AList, пустые пропускаются
procedure PathSplit(const AValue: string; AList: TStrings);
// Окно правки PATH пользователя; True - сохранён
function PathEditDialog: Boolean;

implementation

{$IFDEF MSWINDOWS}
const
  PathUserKey = 'Environment';
  PathSystemKey = 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment';

function PathBroadcast(AWnd: HWND; AMsg: UINT; AWParam: WPARAM;
  ALParam: LPARAM; AFlags, ATimeout: UINT; AResult: Pointer): LRESULT;
  stdcall; external 'user32.dll' name 'SendMessageTimeoutW';

function PathRead(ARootKey: HKEY; const ASubKey: WideString): string;
var
  PathKey: HKEY;
  ValueType, ValueSize: DWORD;
  Buffer: WideString;
begin
  Result := '';
  if RegOpenKeyExW(ARootKey, PWideChar(ASubKey), 0, KEY_READ, PathKey) <>
     ERROR_SUCCESS then
    Exit;
  try
    ValueSize := 0;
    if (RegQueryValueExW(PathKey, 'Path', nil, @ValueType, nil,
        @ValueSize) <> ERROR_SUCCESS) or (ValueSize < 2) then
      Exit;
    SetLength(Buffer, ValueSize div 2 + 1);
    FillChar(PWideChar(Buffer)^, Length(Buffer) * 2, 0);
    if RegQueryValueExW(PathKey, 'Path', nil, @ValueType,
        PByte(PWideChar(Buffer)), @ValueSize) = ERROR_SUCCESS then
      Result := string(WideString(PWideChar(Buffer)));
  finally
    RegCloseKey(PathKey);
  end;
end;
{$ENDIF}

function PathUserRead: string;
begin
  {$IFDEF MSWINDOWS}
  Result := PathRead(HKEY_CURRENT_USER, PathUserKey);
  {$ELSE}
  Result := '';
  {$ENDIF}
end;

function PathSystemRead: string;
begin
  {$IFDEF MSWINDOWS}
  Result := PathRead(HKEY_LOCAL_MACHINE, PathSystemKey);
  {$ELSE}
  Result := '';
  {$ENDIF}
end;

function PathUserWrite(const AValue: string): Boolean;
{$IFDEF MSWINDOWS}
var
  KeyHandle: HKEY;
  ValueText, Section: WideString;
  MsgResult: Pointer;
begin
  Result := False;
  if RegOpenKeyExW(HKEY_CURRENT_USER, PathUserKey, 0, KEY_SET_VALUE,
     KeyHandle) <> ERROR_SUCCESS then
    Exit;
  try
    ValueText := WideString(AValue);
    Result := RegSetValueExW(KeyHandle, 'Path', 0, REG_EXPAND_SZ,
      PWideChar(ValueText), (Length(ValueText) + 1) * 2) = ERROR_SUCCESS;
  finally
    RegCloseKey(KeyHandle);
  end;
  if Result then
  begin
    Section := 'Environment';
    MsgResult := nil;
    PathBroadcast(HWND_BROADCAST, WM_SETTINGCHANGE, 0,
      LPARAM(PWideChar(Section)), SMTO_ABORTIFHUNG, 5000, @MsgResult);
  end;
end;
{$ELSE}
begin
  Result := False;
end;
{$ENDIF}

function PathExpand(const AText: string): string;
{$IFDEF MSWINDOWS}
var
  Wide, Buffer: WideString;
  Size: DWORD;
begin
  Result := AText;
  Wide := WideString(AText);
  Size := ExpandEnvironmentStringsW(PWideChar(Wide), nil, 0);
  if Size = 0 then
    Exit;
  SetLength(Buffer, Size);
  ExpandEnvironmentStringsW(PWideChar(Wide), PWideChar(Buffer), Size);
  Result := string(WideString(PWideChar(Buffer)));
end;
{$ELSE}
begin
  Result := AText;
end;
{$ENDIF}

procedure PathSplit(const AValue: string; AList: TStrings);
var
  Rest, Part: string;
  SepPos: Integer;
begin
  AList.Clear;
  Rest := AValue;
  while Rest <> '' do
  begin
    SepPos := Pos(';', Rest);
    if SepPos = 0 then
    begin
      Part := Rest;
      Rest := '';
    end
    else
    begin
      Part := Copy(Rest, 1, SepPos - 1);
      Delete(Rest, 1, SepPos);
    end;
    Part := Trim(Part);
    if Part <> '' then
      AList.Add(Part);
  end;
end;

{ the window }

type
  TPathForm = class(TForm)
  private
    UserList, SystemList: TListBox;
    InfoLabel, LengthLabel: TLabel;
    Changed: Boolean;
    procedure Build;
    procedure ShowInfo;
    procedure UserListClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure RemoveClick(Sender: TObject);
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure CleanClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    function AskFolder(var AFolder: string): Boolean;
  end;

function PathFolderExists(const APart: string): Boolean;
begin
  Result := DirectoryExists(ExcludeTrailingPathDelimiter(PathExpand(APart)));
end;

procedure TPathForm.Build;
var
  TopLabel, SystemLabel: TLabel;
  ButtonTop: Integer;

  function MakeButton(const ACaption: string; AClick: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Self;
    Result.Caption := ACaption;
    Result.SetBounds(640, ButtonTop, 150, 26);
    Result.OnClick := AClick;
    Result.Anchors := [akTop, akRight];
    ButtonTop := ButtonTop + 32;
  end;

begin
  Caption := 'PATH Windows';
  Width := 810;
  Height := 600;
  Position := poScreenCenter;
  BorderIcons := [biSystemMenu, biMaximize];

  TopLabel := TLabel.Create(Self);
  TopLabel.Parent := Self;
  TopLabel.SetBounds(10, 8, 620, 18);
  TopLabel.Caption := 'PATH пользователя (без прав администратора; ' +
    'идёт после системного):';
  UserList := TListBox.Create(Self);
  UserList.Parent := Self;
  UserList.SetBounds(10, 28, 620, 230);
  UserList.Anchors := [akLeft, akTop, akRight];
  UserList.OnClick := UserListClick;
  UserList.OnDblClick := EditClick;

  InfoLabel := TLabel.Create(Self);
  InfoLabel.Parent := Self;
  InfoLabel.SetBounds(10, 262, 620, 34);
  InfoLabel.AutoSize := False;
  InfoLabel.WordWrap := True;
  InfoLabel.Anchors := [akLeft, akTop, akRight];
  LengthLabel := TLabel.Create(Self);
  LengthLabel.Parent := Self;
  LengthLabel.SetBounds(10, 298, 620, 18);
  LengthLabel.Anchors := [akLeft, akTop, akRight];

  SystemLabel := TLabel.Create(Self);
  SystemLabel.Parent := Self;
  SystemLabel.SetBounds(10, 322, 620, 18);
  SystemLabel.Caption := 'Системный PATH (только просмотр: менять - с ' +
    'правами администратора):';
  SystemList := TListBox.Create(Self);
  SystemList.Parent := Self;
  SystemList.SetBounds(10, 342, 620, 210);
  SystemList.Anchors := [akLeft, akTop, akRight, akBottom];

  ButtonTop := 28;
  MakeButton('Добавить папку...', AddClick);
  MakeButton('Изменить...', EditClick);
  MakeButton('Удалить', RemoveClick);
  MakeButton('Вверх', UpClick);
  MakeButton('Вниз', DownClick);
  MakeButton('Убрать несуществующие', CleanClick);
  ButtonTop := ButtonTop + 16;
  MakeButton('Сохранить', SaveClick);
  with MakeButton('Закрыть', nil) do
  begin
    ModalResult := mrCancel;
    Cancel := True;
  end;

  PathSplit(PathUserRead, UserList.Items);
  PathSplit(PathSystemRead, SystemList.Items);
  ShowInfo;
end;

procedure TPathForm.ShowInfo;
var
  Joined: string;
  ItemIdx, Missing: Integer;
begin
  if UserList.ItemIndex >= 0 then
  begin
    if PathFolderExists(UserList.Items[UserList.ItemIndex]) then
      InfoLabel.Caption := PathExpand(UserList.Items[UserList.ItemIndex]) +
        ' - папка есть'
    else
      InfoLabel.Caption := PathExpand(UserList.Items[UserList.ItemIndex]) +
        ' - ПАПКИ НЕТ';
  end
  else
    InfoLabel.Caption := 'Выберите строку: здесь будет её полный путь и ' +
      'есть ли такая папка.';
  Missing := 0;
  for ItemIdx := 0 to UserList.Items.Count - 1 do
    if not PathFolderExists(UserList.Items[ItemIdx]) then
      Inc(Missing);
  Joined := '';
  for ItemIdx := 0 to UserList.Items.Count - 1 do
  begin
    if Joined <> '' then
      Joined := Joined + ';';
    Joined := Joined + UserList.Items[ItemIdx];
  end;
  LengthLabel.Caption := Format('Строк: %d, нет папки: %d, длина: %d ' +
    'символов%s', [UserList.Items.Count, Missing, Length(Joined),
    IfThen(Changed, ' - не сохранено', '')]);
end;

procedure TPathForm.UserListClick(Sender: TObject);
begin
  ShowInfo;
end;

function TPathForm.AskFolder(var AFolder: string): Boolean;
var
  Chosen: string;
begin
  Chosen := PathExpand(AFolder);
  {$IFDEF FPC}
  Result := SelectDirectory('Папка для PATH', Chosen, Chosen);
  {$ELSE}
  Result := SelectDirectory('Папка для PATH', '', Chosen);
  {$ENDIF}
  if Result then
    AFolder := ExcludeTrailingPathDelimiter(Chosen);
end;

procedure TPathForm.AddClick(Sender: TObject);
var
  Folder: string;
  ItemIdx: Integer;
begin
  Folder := '';
  if not AskFolder(Folder) then
    Exit;
  for ItemIdx := 0 to UserList.Items.Count - 1 do
    if SameText(ExcludeTrailingPathDelimiter(PathExpand(UserList.Items[ItemIdx])),
       Folder) then
    begin
      UserList.ItemIndex := ItemIdx;
      ShowInfo;
      MessageDlg('Эта папка уже есть в PATH пользователя.', mtInformation,
        [mbOK], 0);
      Exit;
    end;
  UserList.Items.Add(Folder);
  UserList.ItemIndex := UserList.Items.Count - 1;
  Changed := True;
  ShowInfo;
end;

procedure TPathForm.EditClick(Sender: TObject);
var
  Folder: string;
begin
  if UserList.ItemIndex < 0 then
    Exit;
  Folder := UserList.Items[UserList.ItemIndex];
  if not InputQuery('PATH', 'Папка (можно с %ПЕРЕМЕННЫМИ%):', Folder) then
    Exit;
  Folder := Trim(Folder);
  if (Folder = '') or (Pos(';', Folder) > 0) then
    Exit;
  UserList.Items[UserList.ItemIndex] := Folder;
  Changed := True;
  ShowInfo;
end;

procedure TPathForm.RemoveClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := UserList.ItemIndex;
  if Index < 0 then
    Exit;
  UserList.Items.Delete(Index);
  if Index >= UserList.Items.Count then
    Index := UserList.Items.Count - 1;
  UserList.ItemIndex := Index;
  Changed := True;
  ShowInfo;
end;

procedure TPathForm.UpClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := UserList.ItemIndex;
  if Index <= 0 then
    Exit;
  UserList.Items.Exchange(Index, Index - 1);
  UserList.ItemIndex := Index - 1;
  Changed := True;
  ShowInfo;
end;

procedure TPathForm.DownClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := UserList.ItemIndex;
  if (Index < 0) or (Index >= UserList.Items.Count - 1) then
    Exit;
  UserList.Items.Exchange(Index, Index + 1);
  UserList.ItemIndex := Index + 1;
  Changed := True;
  ShowInfo;
end;

procedure TPathForm.CleanClick(Sender: TObject);
var
  Index, Removed: Integer;
begin
  Removed := 0;
  for Index := UserList.Items.Count - 1 downto 0 do
    if not PathFolderExists(UserList.Items[Index]) then
    begin
      UserList.Items.Delete(Index);
      Inc(Removed);
    end;
  if Removed > 0 then
    Changed := True;
  ShowInfo;
  MessageDlg(Format('Убрано строк без папки: %d.', [Removed]), mtInformation,
    [mbOK], 0);
end;

procedure TPathForm.SaveClick(Sender: TObject);
var
  Joined: string;
  ItemIdx: Integer;
begin
  Joined := '';
  for ItemIdx := 0 to UserList.Items.Count - 1 do
  begin
    if Joined <> '' then
      Joined := Joined + ';';
    Joined := Joined + UserList.Items[ItemIdx];
  end;
  if not PathUserWrite(Joined) then
  begin
    MessageDlg('PATH не записан (HKCU\Environment).', mtError, [mbOK], 0);
    Exit;
  end;
  Changed := False;
  ShowInfo;
  MessageDlg('PATH пользователя сохранён. Новые программы видят его сразу; ' +
    'открытые окна cmd и программы - после перезапуска.', mtInformation,
    [mbOK], 0);
  ModalResult := mrOk;
end;

function PathEditDialog: Boolean;
var
  Form: TPathForm;
begin
  Form := TPathForm.CreateNew(nil);
  try
    Form.Build;
    Result := Form.ShowModal = mrOk;
  finally
    Form.Free;
  end;
end;

end.
