unit FarProgress;

// ---------------------------------------------------------------------------
//  Окно хода операции для unIDE FAR / uniFAR: распаковка и упаковка архивов
//  (7z.exe) и операции FTP. До b.82 это было стандартное окно Windows
//  (IProgressDialog); теперь здесь только данные окна (заголовок, две
//  строки, проценты, отмена), а рисует его UnFar (DrawOpProgress) в стиле
//  FAR, поверх панелей. Esc в окне - Cancel, его видит Cancelled.
//  OnChange - что-то изменилось, окно перерисовать.
// ---------------------------------------------------------------------------

// Free Pascal (uniFAR): исходник в кодировке Windows-1251 - строки с
// кириллицей в WideString без кракозябр. Delphi 7 эту строку пропускает
{$IFDEF FPC}{$CODEPAGE CP1251}{$ENDIF}

interface

uses
  Windows, SysUtils, Classes;

type
  TFarProgress = class
  private
    FActive: Boolean;
    FCancelled: Boolean;
    FTitle: WideString;
    FLine1: WideString;
    FLine2: WideString;
    FPercent: Integer;
    FOnChange: TNotifyEvent;
    procedure Changed;
  public
    destructor Destroy; override;
    // Показать окно. AParent не нужен (окно рисует UnFar), оставлен, чтобы
    // вызовы не менялись. Всегда True
    function Start(AParent: HWND; const ATitle, ALine1: WideString): Boolean;
    procedure SetPercent(APercent: Integer);
    // Вторая строка - обычно имя файла (длинный путь сокращает UnFar)
    procedure SetLine2(const AText: WideString);
    // Esc в окне: отмену заберёт тот, кто ведёт работу (Cancelled)
    procedure Cancel;
    function Cancelled: Boolean;
    procedure Stop;
    function Active: Boolean;
    property Title: WideString read FTitle;
    property Line1: WideString read FLine1;
    property Line2: WideString read FLine2;
    property Percent: Integer read FPercent;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

// Из вывода 7z.exe -bsp1 ('  42% 3 - папка\файл', строки через #8 / #13):
// последний процент и имя файла после него. False - процента нет
function FarParse7zProgress(const ARaw: string; var APercent: Integer;
  var AFileName: string): Boolean;

implementation

destructor TFarProgress.Destroy;
begin
  FOnChange := nil;
  Stop;
  inherited Destroy;
end;

procedure TFarProgress.Changed;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function TFarProgress.Start(AParent: HWND; const ATitle,
  ALine1: WideString): Boolean;
begin
  FActive := True;
  FCancelled := False;
  FTitle := ATitle;
  FLine1 := ALine1;
  FLine2 := '';
  FPercent := 0;
  Changed;
  Result := True;
end;

procedure TFarProgress.SetPercent(APercent: Integer);
begin
  if APercent < 0 then
    APercent := 0;
  if APercent > 100 then
    APercent := 100;
  if not FActive or (APercent = FPercent) then
    Exit;
  FPercent := APercent;
  Changed;
end;

procedure TFarProgress.SetLine2(const AText: WideString);
begin
  if not FActive or (AText = FLine2) then
    Exit;
  FLine2 := AText;
  Changed;
end;

procedure TFarProgress.Cancel;
begin
  if not FActive then
    Exit;
  FCancelled := True;
  Changed;
end;

function TFarProgress.Cancelled: Boolean;
begin
  Result := FActive and FCancelled;
end;

procedure TFarProgress.Stop;
begin
  if not FActive then
    Exit;
  FActive := False;
  FCancelled := False;
  Changed;
end;

function TFarProgress.Active: Boolean;
begin
  Result := FActive;
end;

function FarParse7zProgress(const ARaw: string; var APercent: Integer;
  var AFileName: string): Boolean;
var
  CharIndex, StopIndex, DigitIndex, LineEnd: Integer;
  Tail: string;
begin
  Result := False;
  AFileName := '';
  CharIndex := Length(ARaw);
  StopIndex := CharIndex - 1024;
  if StopIndex < 1 then
    StopIndex := 1;
  // Последний '%' с цифрами перед ним
  while CharIndex > StopIndex do
  begin
    if (ARaw[CharIndex] = '%') and (CharIndex > 1) and
       (ARaw[CharIndex - 1] in ['0'..'9']) then
      Break;
    Dec(CharIndex);
  end;
  if (CharIndex <= StopIndex) or (ARaw[CharIndex] <> '%') then
    Exit;
  DigitIndex := CharIndex - 1;
  while (DigitIndex >= 1) and (ARaw[DigitIndex] in ['0'..'9']) do
    Dec(DigitIndex);
  APercent := StrToIntDef(Copy(ARaw, DigitIndex + 1,
    CharIndex - DigitIndex - 1), -1);
  if (APercent < 0) or (APercent > 100) then
    Exit;
  Result := True;
  // После процента: ' 3 - имя' (или '+ имя', '= имя') до #8 / #13 / #10
  LineEnd := CharIndex + 1;
  while (LineEnd <= Length(ARaw)) and not (ARaw[LineEnd] in [#8, #13, #10]) do
    Inc(LineEnd);
  Tail := Trim(Copy(ARaw, CharIndex + 1, LineEnd - CharIndex - 1));
  // Число файлов
  DigitIndex := 1;
  while (DigitIndex <= Length(Tail)) and (Tail[DigitIndex] in ['0'..'9']) do
    Inc(DigitIndex);
  Tail := Trim(Copy(Tail, DigitIndex, MaxInt));
  if (Length(Tail) >= 2) and (Tail[1] in ['-', '+', '=', 'U', 'T']) and
     (Tail[2] = ' ') then
    Tail := Trim(Copy(Tail, 3, MaxInt));
  AFileName := Tail;
end;

end.
