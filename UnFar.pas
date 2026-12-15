unit UnFar;

// ---------------------------------------------------------------------------
//  unIDE FAR - двухпанельный файловый менеджер в духе FAR Manager
//  (меню Utils - unIDE FAR).
//
//  Окно встаёт поверх области редактора: вкладки, тулбар, лог, инспектор и
//  строки состояния остаются видны. Место и размер задаёт Unit1
//  (TForm1.FarLayout), закрывает окно тоже Unit1 (OnClose, клавиша F10).
//
//  Сделано (FarBuild):
//    - две панели в режиме Brief (две колонки имён), как в FAR;
//    - переходы по папкам: Enter, Ctrl+PgDn - войти, Ctrl+PgUp - выше,
//      Ctrl+\ - в корень диска; Tab - другая панель; Ctrl+R - перечитать;
//    - курсор: стрелки, Home/End, PgUp/PgDn (на страницу, как в FAR);
//    - выделение: Ins, Shift+стрелки, Shift+PgUp/PgDn, Shift+Home/End;
//    - нижняя строка - кейбар FAR, при Shift / Ctrl / Alt - свой слой;
//    - пути панелей и файл под курсором - в editor.ini, раздел [Far];
//    - b.2: F5 / Shift+F5 - копирование, F6 / Shift+F6 - перенос и
//      переименование, F7 - папка, F8 / Shift+F8 / Del - удаление в
//      корзину, Shift+Del - удаление мимо корзины. Диалоги - свои, в
//      духе FAR, поверх панелей; сами операции - SHFileOperationW
//      (ход и вопросы о замене файлов - стандартные окна Windows);
//    - b.2: панели следят за своими папками (FindFirstChangeNotification)
//      и перечитываются сами, когда в папке что-то изменилось;
//    - b.3: Alt+F1 / Alt+F2 - смена диска левой / правой панели (другая
//      панель на этом диске - в её папку, иначе - в последнюю папку на
//      диске; активная панель не меняется); Ctrl+F12 - меню
//      сортировки, Ctrl+F3 .. Ctrl+F9 - сортировка сразу (повтор -
//      обратный порядок), Shift+F12 - выделенные первыми; буква
//      сортировки - в левом верхнем углу панели; Alt+F12 - история папок
//      (Del - убрать папку из истории). Сортировка панелей, история и
//      последние папки дисков - в editor.ini ([Far], [FarHistory]);
//    - b.7: F4 - файл под курсором в редактор unIDE: окно FAR остаётся с
//      одной (активной) панелью, редактор - во второй половине (это
//      делает Unit1 по OnEditFile, панель - SetSingle); Shift+F4 - имя
//      файла в диалоге, нет файла - создаётся пустой; Tab в FAR с одной
//      панелью - в редактор (OnLeave); ShowFile - курсор на файл вкладки;
//    - b.8: узкое окно (меньше 8 клеток на клавишу) - кейбар в две строки:
//      F1..F6 и F7..F12; HalfWidth - ширина окна FAR в режиме F4 (её
//      меняет сплиттер в Unit1), хранится в editor.ini;
//    - b.15: раскраска файлов по расширению (цвет текста и фона, любые
//      цвета; правила - editor.ini [FarColors], окно - DlgFarColors);
//      F9 - меню Options (Files highlighting - окно правил, Save setup -
//      записать настройки, Shift+F9 - то же);
//    - b.16: Ctrl+Up - нижняя граница панелей вверх (панели короче),
//      Ctrl+Down - вниз (длиннее); под панелями - вывод команд; в editor.ini
//      ([Far] PanelCut - на сколько строк панели короче окна);
//    - b.17: командная строка над кейбаром, как в FAR. Буквы - в неё,
//      Enter - выполнить (cmd.exe /C в папке активной панели, вывод - в
//      область под панелями, кодировка OEM), Esc - очистить, Ctrl+E /
//      Ctrl+X - история, Ctrl+Enter - имя файла под курсором, Ctrl+[ /
//      Ctrl+] - путь левой / правой панели, Ctrl+S / Ctrl+D - каретка,
//      Ctrl+O - спрятать / показать панели (виден весь вывод), Ctrl+Break -
//      прервать команду. Свои команды: cd, X:, cls. Пока строка не пуста,
//      Del и Backspace правят её, файлы не удаляются;
//    - b.19: Enter (и двойной щелчок) на файле: exe, com, bat, cmd -
//      выполнить, как команду (вывод - под панелями), остальные - открыть
//      программой по ассоциации (ShellExecute; ассоциации нет - окно
//      «Открыть с помощью»). Shift+Enter - открыть в своём окне (exe -
//      в отдельном окне, папку - в Проводнике);
//    - b.20: архивы (7-Zip из папки tools\7zip рядом с exe): Enter на
//      архиве (Ctrl+PgDn - на любом файле) раскрывает его в этой же панели,
//      по архиву - как по папкам, '..' в корне - выход; архив в архиве
//      (.tar в .gz) - так же, вложенно. F5 из архива - распаковать
//      выбранное в папку другой панели; Enter на файле в архиве -
//      распаковать во временную папку и открыть. Пароль - спрашивается.
//      Остальные операции в архиве пока не делаются (сообщение).
//    - b.25: буфер обмена. Ctrl+[ / Ctrl+] - путь левой / правой панели в
//      командную строку и в буфер; Ctrl+F - полный путь файла под
//      курсором в командную строку и в буфер; Ctrl+Insert - имя файла под
//      курсором в буфер. В буфер - без кавычек, текстом Unicode
//      (CF_UNICODETEXT; имена вне cp1251 не теряются).
//    - b.26: Ctrl+Left / Ctrl+Right - граница между панелями влево /
//      вправо (левая панель уже / шире; при пустой командной строке, как в
//      FAR; в строке с текстом - каретка на слово). Сдвиг от середины -
//      editor.ini [Far] PanelShift.
//    - b.27: Ctrl+Left / Ctrl+Right в режиме F4 (одна панель) - граница
//      окна FAR и редактора на клетку (OnHalfResize, ширину меняет Unit1,
//      как сплиттер).
//    - b.28: режим F4, Alt+F1 / Alt+F2 на скрытую панель (на её месте
//      редактор) - снова обе панели (OnShowPanels, Unit1 - как кнопка []:
//      файл остаётся вкладкой); на видимую - меню дисков, как раньше. Из
//      редактора - так же (Unit1, AltPanelKey).
//    - b.29: Alt+F7 - поиск файлов, как Find file в FAR (FarFind: маски,
//      текст в cp1251 / cp866 / UTF-8 / UTF-16LE, регистр, слово целиком,
//      папки, где искать). Найденное - окном поверх панелей: Enter / Go to
//      - панель на файл, F4 - файл в редактор (окно остаётся), Esc - стоп,
//      потом закрыть.
//    - b.30: меню дисков (Alt+F1 / Alt+F2), как в FAR: номер тома (Том #,
//      состояние и сведения - из diskpart, в своём потоке; без прав
//      администратора - пояснение), тип, ФС, метка, размер, свободно;
//      ниже - тома без буквы (FarVolumes).
//    - b.31: меню дисков без diskpart: вместо Том # - диск и раздел
//      ('0:2'), колонка 'Модель'; в конце - физические диски (модель, шина,
//      размер, буквы). Запросы к устройствам без прав на чтение (FarVolumes).
//    - b.32: F9 - Options - Colors: палитра окна FAR - цвет каждого
//      элемента панелей, меню, диалогов, кейбара и командной строки
//      (editor.ini [FarPalette], окно - DlgFarPalette). Недоступные пункты
//      меню по умолчанию чёрные (тёмно-серый на бирюзовом не виден).
//    - b.33: FTP (пункт FTP в меню дисков, как плагин FTP в FAR): список
//      адресов (Host | Home | User; Shift+F4 - новый, F4 - изменить,
//      F8 / Del - удалить; editor.ini [FarFtp], пароль - DPAPI), вход
//      на сервер и папки сервера (Enter, '..', Ctrl+R) - WinInet в своём
//      потоке (FarFtp). Файлы на сервере: F3, F4, F5, F6, F7, F8 (TFarFtpJob).
//    - b.34: FTP: Home адреса не открылся (550) - тот же путь без '/' в
//      начале (от папки входа), нет и его - папка входа, причина - в строке
//      состояния.
//    - b.35: распаковка и упаковка - стандартное окно хода Windows
//      (IProgressDialog, FarProgress): проценты и имя файла из 7z.exe
//      -bsp1, «Отмена» - прервать. Перенос распакованного на место и
//      копирование - SHFileOperation (окно хода - от Windows).
//    - b.36: cd в командной строке: папки нет - папка выше (без последней
//      папки пути); нет и её - 'Папка ... не существует', команда остаётся
//      в строке ввода для правки.
//    - b.37: F4 - свой редактор с подсветкой по схеме .clr (FarEdit,
//      SchemeLine): в панели рядом с файлами или на всю ширину (F5);
//      основной редактор unIDE по F4 больше не открывается.
//    - b.38: палитра: цвет текста и фона редактора (нет - из схемы).
//    - b.54: редактор, Shift+F8 - кодировка записи (ANSI, UTF-8, UTF-8 с
//      BOM, UTF-16); другая, чем у файла, - файл изменён, F2 пишет в ней.
//    - b.58: поля окон с несколькими строками (Alt+F7 и др.) правятся как
//      в редакторе: выделение Shift+стрелки / мышью, Ctrl+A, Ctrl+C / X / V,
//      Ctrl+Z. Masks и Text в Alt+F7 - со списком прежних значений
//      (Ctrl+Down, стрелка справа; [FarFindHistory] в ini).
//    - b.59: F1 - справка (FarHelp): окно поверх всего, тема - по месту, где
//      нажали (панели, просмотр, редактор, поиск, FTP, архив, меню дисков,
//      F9); ссылки - Tab / Enter, назад - Backspace / Alt+F1.
//    - b.60: F3 на папке - её размер (выделены папки - их размер): обход в
//      своём потоке (TFarDirSizeThread), ход и итог - в строке сообщений,
//      размер - в строке о файле под курсором вместо Folder. Esc - прервать.
//    - b.61: Ctrl+A - атрибуты файлов и папок (окно Attributes): только
//      чтение, архивный, скрытый, системный, временный, неиндексируемый,
//      автономный; время записи, создания, доступа; с подпапками. У
//      нескольких файлов меняется только то, что переключили или вписали.
//    - b.62: щелчок по заголовку панели (путь) или по приглашению перед
//      командной строкой - путь этой папки в буфер обмена.
//    - b.63: F5 / F6: файл уже есть в папке назначения - своё окно Warning
//      как в FAR (New / Existing: размер и время, Remember choice;
//      Overwrite, Skip, Rename, Append, Cancel) вместо окна Windows.
//      Вопросы задаются до начала копирования; сама операция -
//      SHFileOperation по списку файл -> файл (FOF_MULTIDESTFILES).
//    - b.64: F3 на папке: итог - в строке панели о папке под курсором:
//      'файлов N, папок M' и в конце размер с единицей ('... байт');
//      в строке сообщений - только общий итог нескольких папок.
//    - b.65: строка о файле под курсором: размер, время создания и время
//      изменения отдельно ('2270  Created 02.10.26 19:38  Modified
//      04.10.26 08:52'); узкая панель - как раньше, размер и время изменения.
//    - b.66: строка о папке под курсором: 'Folder  Created 02.10.26 19:38'.
//    - b.67: редактор F4: номера строк слева (как в редакторе unIDE),
//      номер строки с кареткой - цветом текста.
//    - b.68: F9 - Options - Schemes (uniFAR; в unIDE - окно IDE Options):
//      Color schemes - разделы файла .clr, цвет текста и фона, строка
//      данных; Editor options - шаг табуляции, номера строк; File types -
//      какое расширение какой схемой (schemes\alias.ini).
//    - b.69: Schemes - одно окно вместо цепочки меню: вкладки, таблица
//      разделов (Section, Text, Back, Data), строка данных под ней, кнопки
//      Save & Exit и Cancel (окно закрывается только ими). При открытии -
//      схема файла под курсором (по расширению).
//    - b.70: каретка редактора F4 и командной строки мигает; символ под
//      кареткой в F4 подсвечивается цветами раздела CaretChar схемы (нет
//      цвета фона - фон чуть отличается от обычного).
//    - b.71: редактор F4: F7 - окно поиска как в FAR (история в поле,
//      Case sensitive, Whole words, Reverse search, Regular expressions;
//      выделение - в поле поиска; [ All ] - список всех вхождений),
//      Ctrl+F7 - замена с вопросом Replace / All / Skip / Cancel.
//    - b.72: выделение группы серыми +, -, * цифровой клавиатуры, как в
//      FAR: Gray+ / Gray- - окно маски (выделить / снять), Ctrl+Gray+ /
//      Ctrl+Gray- - файлы с расширением файла под курсором, Shift+Gray+ /
//      Shift+Gray- - все файлы / снять всё, Gray* - обратить (Ctrl+Gray* -
//      и папки). Командная строка не пуста - символ идёт в неё.
//    - b.74: меню F9: пункт выбирается и буквой, и Alt+буквой (Alt+C -
//      Colors и т.д.); пункт Compare folders (O, Alt+O), как Сравнение
//      папок в FAR: в обеих панелях выделяются файлы, которых нет в другой
//      панели или которые новее одноимённых в другой панели (папки не
//      сравниваются).
//    - b.77: поле ввода простых диалогов (F7 - папка, F5 / F6 - куда,
//      Shift+F4, пароль и др.) - то же поле, что в окнах с несколькими
//      полями: выделение Shift+стрелки / Shift+Home / Shift+End, мышью и
//      двойным щелчком, Ctrl+A; Ctrl+C / Ctrl+Ins, Ctrl+X / Shift+Del,
//      Ctrl+V / Shift+Ins; Del / Backspace удаляют выделенное, ввод
//      заменяет его; Ctrl+стрелки и Ctrl+Backspace / Ctrl+Del - по словам;
//      Ctrl+Z - отмена.
//    - b.78: Ctrl+L - панель Information вместо другой панели (повтор -
//      убрать), как в FAR: имя компьютера и пользователя, диск папки
//      активной панели (тип, файловая система, всего и свободно байт, метка,
//      серийный номер), память (загрузка, установлено, всего / свободно
//      физической, виртуальной и файла подкачки), файл описания папки
//      (DirInfo, File_Id.diz, Descript.ion, ReadMe.*, Read.Me) или
//      'Folder description file is absent'. Tab - в неё и обратно.
//    - b.79: после Ctrl+F, Ctrl+[, Ctrl+] и щелчка по пути (приглашение,
//      заголовок панели) - полный путь в буфере - 1 с не обрабатываются
//      Ctrl+Ins, Ctrl+C, Shift+Ins, Ctrl+V, Ctrl+X, Shift+Del: Ctrl+Ins
//      по привычке не заменяет путь в буфере одним именем файла.
//    - b.80: эта пауза - 3 с по умолчанию, задаётся в F9 - Options -
//      Panel settings (мс, 0 - выключена), editor.ini [Far] PathCopyPauseMs.
//    - b.81: окна предупреждений в операциях с файлами - свои, как в FAR:
//      распаковка из архива - то же окно Warning, что у F5 / F6 (файл уже
//      есть: Overwrite, Skip, Rename, Append, Cancel) вместо окна Windows
//      о слиянии папок; F8 / Shift+Del - Delete folder (папка не пуста:
//      Delete, All, Skip, Cancel) и Warning о файле только для чтения
//      (Delete, All, Skip, Skip all, Cancel). Esc в этих окнах - Cancel.
//    - b.82: операции с файлами без SHFileOperation (FarFileOp): копирование,
//      перенос, удаление, перенос распакованного - своим кодом, порциями
//      по таймеру; окно хода в стиле FAR (файл, всего байт, файлов, время,
//      скорость), ошибки - окно Error (Retry, Skip, Skip all, Cancel), Esc -
//      вопрос о прерывании. Ход распаковки, упаковки и FTP - то же окно
//      вместо окна Windows (FarProgress). 7z.exe - свой процесс, отдельно
//      от командной строки: архив открывается, пока работает запущенная
//      из командной строки программа.
//    - b.83: Home / End при непустой командной строке - каретка в начало /
//      конец строки; строка пуста - по-прежнему курсор панели на первый /
//      последний файл.
//    - b.84: командная строка занята (запущенная программа ещё работает,
//      например сервер) - Enter на exe, com, bat, cmd в панели и команда из
//      строки не отклоняются: запускаются в своём окне консоли (cmd.exe /K,
//      окно остаётся открытым), прежняя продолжает работать, Ctrl+Break
//      прерывает её. Оконная (GUI) программа из панели запускается сразу,
//      мимо cmd.exe и окна вывода. cd, X:, cls выполняются и при занятой
//      строке.
//    - b.85: Schemes - File types: F4 - править схему строки (вкладка
//      Color schemes; в строке состояния - какие ещё расширения ею
//      подсвечены), F5 - своя копия схемы для расширения (<ext>.clr из
//      схемы строки, правка не трогает общую схему; строка alias.ini этого
//      расширения убирается). Копия пишется по Save & Exit.
//    - b.86: архивы 7z, zip, tar, wim меняются в панели (7z.exe a / d / rn):
//      F5 / F6 из папки в архив другой панели (в его текущую папку; F6 -
//      потом удалить с диска), F8 / Shift+Del - удалить из архива, Shift+F6
//      - переименовать, F7 - папка в архиве, F6 из архива - распаковать и
//      удалить из архива. F3 / F4 на файле в архиве - просмотр / редактор
//      (файл во временной папке), запись в редакторе (F2) - обратно в
//      архив. После изменения архив перечитывается. Вложенный архив и
//      форматы, которые 7-Zip только читает (rar, cab, iso...), не
//      меняются.
//  Остальные клавиши FAR пока сообщают в строке состояния, что не сделаны
//  (F2, F12 - заглушки по плану).
//
//  Имена файлов - WideString, папки читаются W-функциями Windows
//  (FindFirstFileW): имена с символами вне cp1251 не теряются.
//
//  Шрифт - Terminus Bold 10x18 в кодировке cp1251 (SIL OFL 1.1) из ресурсов
//  exe (farfont.res, см. fonts\make_farfont.py). При первом открытии файл
//  шрифта пишется во временную папку и подключается только для этой
//  программы (AddFontResourceEx с FR_PRIVATE). Файл ter-c18b.fnt рядом с
//  exe важнее ресурса - так шрифт можно заменить без пересборки.
//  Нет Terminus - Lucida Console того же размера.
//  Символов вне cp1251 в Terminus нет: их рисует Lucida Console в ту же
//  клетку. Рамки рисуются линиями (псевдографики в cp1251 нет).
//
//  Клавиши приходят из TForm1.AppMessage (KeyMessage) раньше всех
//  обработчиков IDE: F-клавиши FAR не доходят ни до отладчика, ни до
//  ярлыков меню, F10 и Alt+F... - до полосы меню.
//
//  Цвета - палитра FAR по умолчанию (far\palette.cpp форка FarManager).
// ---------------------------------------------------------------------------

// Free Pascal (uniFAR): исходник в кодировке Windows-1251 - строки с
// кириллицей в WideString без кракозябр. Delphi 7 эту строку пропускает
{$IFDEF FPC}{$CODEPAGE CP1251}{$ENDIF}

interface

uses
  {$IFDEF UNIX}LCLType, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, ExtCtrls,
  IniBuf, SzSetup, ProcRun, FarFind, FarVolumes, FarFtp, FarProgress,
  ClrScheme, SchemeLine, FarEdit, FarViewer, FarHelp, SchemeFiles,
  SchemeData, FarFileOp{$IFDEF FPC}, uRegExpr{$ENDIF};

const
  FarBuild = 'b.86';
  // После копирования полного пути копипаста не работает столько мс (по
  // умолчанию; задаётся в F9 - Options - Panel settings), предел - 60 с
  FarPathCopyPauseDefault = 3000;
  FarPathCopyPauseMax = 60000;
  // Строка о папке под курсором (F3): меньше места под имя - без 'файлов, папок'
  FarMinNameW = 12;

  // Фон панели - для образца раскраски в окне DlgFarColors
  FarPanelColor = $800000;

type
  TFarItem = record
    Name: WideString;
    FtpRaw: string;      // FTP: имя байтами сервера (для команд серверу)
    Size: Int64;
    Attr: DWORD;
    WriteTime: TFileTime;
    CreateTime: TFileTime;
    AccessTime: TFileTime;
    OrigIndex: Integer;  // порядок, в котором отдала Windows (Unsorted)
    IsDir: Boolean;
    IsUp: Boolean;       // строка '..'
    Selected: Boolean;
    DirSizeKnown: Boolean; // папка: размер посчитан (F3), он - в Size
    DirFiles: Integer;     // папка (F3): файлов внутри, с подпапками
    DirDirs: Integer;      //   и папок внутри
  end;
  // Один тип массива для поля и локальных переменных: в Delphi 7 два
  // отдельно описанных 'array of TFarItem' - разные типы, присвоить нельзя
  TFarItems = array of TFarItem;
  TFarNames = array of WideString;

  // F5 / F6: что сделать с одним файлом (папкой) операции. caAsk - файл
  // уже есть в папке назначения, ответ ещё не получен
  TFarCopyAction = (caCopy, caAsk, caSkip, caAppend);
  TFarCopyStep = record
    Source: WideString;          // полный путь
    Dest: WideString;            // полный путь, с именем
    Action: TFarCopyAction;
  end;
  TFarCopySteps = array of TFarCopyStep;

  // Чья операция FarFileOp идёт (что делать в конце)
  TFarOpUse = (ouCopy, ouDelete);

  // Открытый диалог: копирование, перенос, папка, удаление
  TFarDlgKind = (fdNone, fdCopy, fdMove, fdMkDir, fdDelete, fdEditNew,
    fdArcExtract, fdPassword, fdSzOffer, fdSzProgress, fdSzFail, fdArcAdd,
    fdFind, fdFtpEdit, fdFtpPassword, fdFtpDelete, fdFtpError,
    fdEditQuit, fdEditSave, fdEditEncode, fdEditFind, fdEditGoto, fdEditError,
    fdViewFind, fdViewGoto, fdHiDelete, fdHistClear,
    fdFtpCopy, fdFtpMkDir, fdFtpDelFiles, fdFtpOverwrite, fdAttr,
    fdOverwrite, fdOverRename, fdEditReplace, fdEditReplAsk,
    fdSelectMask, fdDeselectMask, fdFtpAbort, fdPanelSettings,
    fdDelFolder, fdDelReadOnly, fdOpError, fdOpAbort,
    fdArcPut, fdArcDelete, fdArcRename);

  // Строка окна с несколькими полями (Shift+F1): поле ввода или выбор из
  // нескольких значений
  TFarDlgRow = record
    Caption: WideString;
    IsChoice: Boolean;
    Masked: Boolean;         // поле ввода звёздочками (пароль)
    Text: WideString;
    Pos: Integer;            // каретка: 0..Length(Text)
    Scroll: Integer;
    Fresh: Boolean;          // текст не трогали: ввод заменяет его
    Values: TFarNames;
    Index: Integer;          // выбранное значение
    IsCheck: Boolean;        // флажок [x] (выбор из двух: 0 - снят)
    Anchor: Integer;         // начало выделения (-1 - нет), конец - Pos
    IsCombo: Boolean;        // поле со списком прежних значений (стрелка)
    History: TFarNames;      // прежние значения, первое - последнее
    UndoText: WideString;    // Ctrl+Z: текст до последней правки
    UndoPos: Integer;
    Typing: Boolean;         // идёт набор: правки - одним шагом отмены
    IsSep: Boolean;          // разделитель - одинарная линия, без фокуса
    FieldOfs: Integer;       // поле от начала строки; -1 - FarDlgCaptionW
    CaptionRight: Boolean;   // подпись прижата вправо, к полю
  end;
  TFarDlgRows = array of TFarDlgRow;

  // Строка окна найденного (Alt+F7): заголовок папки или файл (номер в
  // списке найденного)
  TFarFindRow = record
    IsHeader: Boolean;
    Item: Integer;
  end;
  TFarFindRows = array of TFarFindRow;

  // Запись архива (из списка 7z l -slt): путь в архиве через ''
  TFarArcEntry = record
    Path: WideString;
    IsDir: Boolean;
    Size: Int64;
    Time: TFileTime;      // UTC
  end;
  TFarArcEntries = array of TFarArcEntry;

  // Внешний архив, когда открыт вложенный (.tar в .gz): к нему '..'
  TFarArcLevel = record
    ArcFile: WideString;
    Title: WideString;
    Dir: WideString;
    Password: WideString;
    Entries: TFarArcEntries;
  end;
  TFarArcLevels = array of TFarArcLevel;

  // Что делает запущенный 7z.exe
  // aaPut - добавить в открытый архив (F5 / F6 в архив, F7, запись F4),
  // aaDelete - удалить из архива (F8), aaRename - переименовать (Shift+F6)
  TFarArcAction = (aaNone, aaList, aaExtract, aaOpenFile, aaAdd, aaPut,
    aaDelete, aaRename);


  // Сортировка панели (порядок - как в меню Ctrl+F12 и клавиши Ctrl+F3 ..
  // Ctrl+F9)
  TFarSortMode = (fsName, fsExt, fsWrite, fsSize, fsUnsorted, fsCreation,
    fsAccess);

  // Открытое меню: смена диска (Alt+F1 / Alt+F2), сортировка (Ctrl+F12),
  // история папок (Alt+F12)
  TFarMenuKind = (fmNone, fmDrive, fmSort, fmHistory, fmOptions,
    fmPalGroups, fmPalItems, fmHiRules, fmThemes, fmEditEncoding,
    fmEditFindAll);

  TFarMenuItem = record
    Text: WideString;       // '&' перед буквой быстрого выбора
    RightText: WideString;  // справа: клавиша и т.п.
    Mark: WideChar;         // слева: ' ', '+', '-', отметка
    Separator: Boolean;
    Disabled: Boolean;      // недоступен: виден серым, выбрать нельзя
    Data: WideString;       // что выбрано: путь, буква диска
    Tag: Integer;
    // Текст пункта - своими цветами (образец цвета; clNone - цвет панели)
    HasColors: Boolean;
    Fore: TColor;
    Back: TColor;
    // Справа - квадратики с цветом (1 или 2) вместо RightText
    SwatchCount: Integer;
    Swatch1: TColor;
    Swatch2: TColor;
  end;
  TFarMenuItems = array of TFarMenuItem;

  // Вхождение найденного в редакторе ([ All ] окна поиска)
  TFarEditHit = record
    Row: Integer;
    Col: Integer;      // с 0
    Len: Integer;
  end;

  // Окно Schemes: схема в правке (ключ '' - •default•.clr), есть ли
  // незаписанные изменения
  TFarSwScheme = record
    Key: string;
    Scheme: TClrScheme;
    Dirty: Boolean;
  end;
  // Строка File types: Kind 0 - alias.ini, 1 - встроенное, 2 - своя схема
  TFarSwType = record
    Ext: string;
    Scheme: string;
    From: string;
    Kind: Integer;
    Changed: Boolean;
  end;

  // Одна панель: папка, её список и курсор
  TFarPanel = class
  private
    FPath: WideString;          // всегда с '\' на конце
    FItems: TFarItems;
    FCount: Integer;
    FCursor: Integer;
    FTopIndex: Integer;
    FFileCount: Integer;
    FFileBytes: Int64;
    FFreeBytes: Int64;
    FFreeKnown: Boolean;
    FSortMode: TFarSortMode;
    FSortReverse: Boolean;
    FDirsFirst: Boolean;
    FSelFirst: Boolean;
    // Архив в панели: файл архива ('' - обычная папка; вложенный - его
    // копия во временной папке), заголовок (путь для показа), папка в
    // архиве ('' - корень), записи, пароль, внешние архивы. FPath при
    // этом - папка, где лежит (внешний) архив
    FArcFile: WideString;
    FArcTitle: WideString;
    FArcDir: WideString;
    FArcEntries: TFarArcEntries;
    FArcPassword: WideString;
    FArcLevels: TFarArcLevels;
    // FTP: 0 - нет, 1 - список адресов, 2 - папка сервера (FFtpDir -
    // байтами сервера). FPath - папка, где панель была до FTP (туда '..'
    // из списка адресов). FFtpConn - соединение (nil, пока его держит
    // поток); FFtpSession растёт при каждом уходе с FTP - ответ потока для
    // прежнего захода отбрасывается
    FFtpMode: Integer;
    FFtpHost: TFarFtpHost;
    FFtpHostIdx: Integer;
    FFtpDir: string;
    FFtpConn: TFarFtpConn;
    FFtpSession: Integer;
    procedure SortItems;
    function ItemLess(const ItemA, ItemB: TFarItem): Boolean;
  public
    constructor Create;
    // Пересортировать (сменилась сортировка или выделение при
    // FSelFirst); курсор остаётся на том же файле
    procedure Resort;
    // Прочитать папку APath и поставить курсор на AFocusName. False - папку
    // прочитать нельзя (нет доступа и т.п.), прежнее содержимое остаётся.
    function ReadDir(const APath, AFocusName: WideString;
      var AError: string): Boolean;
    // Перечитать текущую папку: курсор и выделение по именам сохраняются
    procedure Reread;
    // Архив: содержимое папки FArcDir из FArcEntries, курсор - на AFocus
    procedure BuildArcView(const AFocusName: WideString);
    function IsArchive: Boolean;
    function IsFtp: Boolean;
    // Уйти с FTP: соединение закрыть, режим - обычная папка
    procedure FtpLeave;
    // Путь для заголовка: в архиве - архив и папка в нём
    function DisplayPath: WideString;
    // Путь элемента панели в архиве
    function ArcInnerPath(const AName: WideString): WideString;
    function IndexOfName(const AName: WideString): Integer;
    function SelCount: Integer;
    function SelBytes: Int64;
    procedure SetSelected(AIndex: Integer; AValue: Boolean);
    function IsRoot: Boolean;
    function ParentPath(var AChildName: WideString): WideString;
    property Path: WideString read FPath;
    property Count: Integer read FCount;
    property Cursor: Integer read FCursor write FCursor;
    property TopIndex: Integer read FTopIndex write FTopIndex;
  end;

  // Раскраска файлов: расширение (без точки, строчными), включено ли,
  // цвет текста и фона (clNone - фон панели). Цвета - любые RGB.
  TFarColorRule = record
    Ext: string;
    Enabled: Boolean;
    Fore: TColor;
    Back: TColor;
  end;
  TFarColorRules = array of TFarColorRule;

  // Палитра окна FAR (F9 - Options - Colors): цвет каждого элемента.
  // Порядок - как в окне DlgFarPalette (по группам)
  TFarPalItem = (
    fpPanelBack, fpPanelText, fpPanelDir, fpPanelSelected, fpPanelHeader,
    fpPanelFrame, fpPanelCursorBack, fpPanelCursorText,
    fpMenuBack, fpMenuText, fpMenuHotkey, fpMenuDisabled, fpMenuFrame,
    fpMenuCursorBack,
    fpDlgBack, fpDlgText, fpDlgFocusBack, fpDlgFocusText, fpDlgEditBack,
    fpDlgEditText, fpDlgSelBack, fpDlgSelText,
    fpWarnBack, fpWarnText, fpWarnFocusBack, fpWarnFocusText,
    fpKeyNum, fpKeyNumBack, fpKeyText, fpKeyBack,
    fpCmdBack, fpCmdPrompt, fpCmdText, fpOutText,
    fpEditBack, fpEditText, fpEditTitleBack, fpEditTitleText, fpEditSelBack,
    fpEditSelText,
    // Вкладки папок uniFAR (FarTabs)
    fpTabBarBack, fpTabBack, fpTabText, fpTabCurText, fpTabSelBack,
    fpTabSelText, fpTabFrame);
  TFarPalette = array[TFarPalItem] of TColor;

  TFarStatusEvent = procedure(const AText: string) of object;
  // Схема подсветки для файла (редактор F4); объект переходит редактору,
  // nil - без подсветки
  TFarSchemeEvent = function(const AFileName: WideString): TClrScheme of object;
  // F4 / Shift+F4: файл - в редактор. ACreated - файла не было, его создал
  // Shift+F4 (пустой)
  TFarEditEvent = procedure(const AFileName: WideString;
    ACreated: Boolean) of object;
  // Режим F4, Ctrl+Left / Ctrl+Right: граница окна FAR влево (ADelta = -1)
  // или вправо (1) на ACellWidth пикселей
  TFarHalfResizeEvent = procedure(ADelta, ACellWidth: Integer) of object;

  // Размер папок (F3 на папке): обход папок с подпапками в своём потоке.
  // Ссылки на папки (reparse point) не обходятся - как и в FAR, чтобы не
  // считать одно дважды и не уйти в петлю
  TFarDirSizeThread = class(TThread)
  private
    FPaths: TFarNames;
    FSizes: array of Int64;
    FFileCounts: array of Integer;   // по каждой папке: файлов
    FDirCounts: array of Integer;    //   и папок внутри
    FLock: TRTLCriticalSection;
    FBytes: Int64;
    FFiles: Integer;
    FDirs: Integer;
    FCancelled: Boolean;
    FDone: Integer;
    procedure ScanDir(const ADir: WideString; var ASize: Int64);
  protected
    procedure Execute; override;
  public
    constructor Create(const APaths: TFarNames);
    destructor Destroy; override;
    procedure Cancel;
    function Done: Boolean;
    procedure Progress(var ABytes: Int64; var AFiles, ADirs: Integer);
    function PathSize(AIndex: Integer): Int64;
    function PathFiles(AIndex: Integer): Integer;
    function PathDirs(AIndex: Integer): Integer;
    property Cancelled: Boolean read FCancelled;
  end;

  TFarView = class(TCustomControl)
  private
    FPanels: array[0..1] of TFarPanel;
    FActive: Integer;
    FFontMain: HFONT;
    FFontAlt: HFONT;           // для символов вне cp1251 (только при Terminus)
    FFontIsTerminus: Boolean;
    FCellW: Integer;
    FCellH: Integer;
    FTextTop: Integer;
    FCols: Integer;
    FRows: Integer;
    FBuffer: TBitmap;
    FDx: array of Integer;     // шаг символов для ExtTextOutW - ширина клетки
    FShiftSelActive: Boolean;  // Shift держат: выделение идёт одним значением
    FShiftSelValue: Boolean;
    FEatAltUp: Boolean;
    FOnClose: TNotifyEvent;
    FOnStatus: TFarStatusEvent;
    FOnEditFile: TFarEditEvent;
    FOnLeave: TNotifyEvent;
    FOnHalfResize: TFarHalfResizeEvent;
    FOnShowPanels: TNotifyEvent;
    FOnColorsDialog: TNotifyEvent;
    FOnPaletteDialog: TNotifyEvent;
    FOnGetScheme: TFarSchemeEvent;
    // Своя строка сообщений над командной строкой (uniFAR; в unIDE
    // сообщения - в строку состояния IDE через OnStatus)
    FMessageLine: Boolean;
    FMessageText: WideString;
    // WM_CHAR приходит в UTF-16 (окно Unicode, uniFAR); иначе - байт
    // кодировки Windows (окно VCL Delphi 7)
    FUnicodeChars: Boolean;
    // Редактор (F4): текст; в какой панели (или обе - FEditWide); поиск;
    // куда записать после вопроса о кодировке; закрыть после записи
    FEditor: TFarEditor;
    FEditPanel: Integer;
    FEditWide: Boolean;
    FEditFind: WideString;
    FEditFindCase: Boolean;
    // Поиск и замена (F7, Ctrl+F7): флажки, текст замены, история полей,
    // подготовленный текст поиска (FEditNeedle) или выражение, вхождения
    // для [ All ], счётчик замен
    FEditFindWhole: Boolean;
    FEditFindReverse: Boolean;
    FEditFindRegex: Boolean;
    FEditReplace: WideString;
    FEditFindHist: TFarNames;
    FEditReplHist: TFarNames;
    FEditNeedle: WideString;
    {$IFDEF FPC}
    FEditRegex: TRegExpr;
    {$ENDIF}
    FEditHits: array of TFarEditHit;
    FEditReplCount: Integer;
    FEditSaveName: WideString;
    FEditQuitAfterSave: Boolean;
    FEditDragging: Boolean;
    FEditTabSize: Integer;        // editor.ini [Editor] TabChars
    FEditLineNumbers: Boolean;    // номера строк слева ([Far] EditLineNumbers)
    // Просмотр (F3): на месте редактора (FEditPanel / FEditWide), вместе с
    // редактором не бывает
    FViewer: TFarViewer;
    FViewFind: WideString;
    FViewFindCase: Boolean;
    // Справка (F1): окно поверх всего; где нарисовано (для мыши)
    FHelp: TFarHelp;
    FHelpBoxLeft, FHelpBoxTop, FHelpBoxW, FHelpBoxH: Integer;
    FHelpTextRows: Integer;
    // Размер папок (F3 на папке): поток, опрос, какая панель и папка,
    // имена считаемых папок в ней
    FDirSizeThread: TFarDirSizeThread;
    FDirSizeTimer: TTimer;
    FDirSizePanel: Integer;
    FDirSizePath: WideString;
    FDirSizeNames: TFarNames;
    // Окно атрибутов (Ctrl+A): флажки и время при открытии (что изменено -
    // сравнением с ними), есть ли среди файлов папки
    FAttrInit: array[0..6] of Boolean;
    FAttrTimeInit: array[0..2] of WideString;
    FAttrHasDir: Boolean;
    // F9 - Colors / Files highlighting своими окнами: группа палитры в
    // меню элементов, правило для удаления, окно выбора цвета (Pick*)
    FPalGroupFirst: TFarPalItem;
    FHiDelIdx: Integer;
    FPickOpen: Boolean;
    FPickRuleIdx: Integer;
    FPickExt: WideString;
    FPickExtPos: Integer;
    FPickFore: TColor;
    FPickBack: TColor;
    FPickFocus: Integer;
    FPickExtRow, FPickExtCol, FPickForeRow, FPickBackRow: Integer;
    FPickPanelRow, FPickBtnRow: Integer;
    FPickBtnCol: array[0..1] of Integer;
    // F9 - Options - Schemes: папка схем, тема и цвета редактора (их задаёт
    // uniFAR), схема в правке, её ключ ('' - •default•.clr), раздел в
    // правке, расширение в File types
    FSchemesDir: string;
    FSchemeTheme: string;
    FSchemeFontColor: TColor;
    FSchemeBgColor: TColor;
    // Окно Schemes (Sw*): вкладка, фокус, схемы в правке, таблица
    // разделов, поле ввода, список схем, File types, места на экране
    FSwOpen: Boolean;
    FSwPage: Integer;
    FSwFocus: Integer;
    FSwSchemes: array of TFarSwScheme;
    FSwCur: Integer;
    FSwNames: TStringList;
    FSwSections: TStringList;
    FSwRow, FSwTop, FSwCol: Integer;
    FSwEditing: Boolean;
    FSwEditText: WideString;
    FSwEditPos: Integer;
    FSwTabText: WideString;
    FSwTabPos: Integer;
    FSwLineNumbers: Boolean;
    FSwTypes: array of TFarSwType;
    FSwTypesDel: TStringList;
    FSwTypesLoaded: Boolean;
    FSwTypeRow, FSwTypeTop: Integer;
    FSwAdding: Boolean;
    FSwDropOpen: Boolean;
    FSwDropItems: array of string;
    FSwDropIdx, FSwDropTop, FSwDropRows: Integer;
    FSwDropLeft, FSwDropTopRow, FSwDropW: Integer;
    FSwTabsRow, FSwFieldRow, FSwFieldCol, FSwGridTop, FSwGridRows: Integer;
    FSwLineRow, FSwBtnRow, FSwColText, FSwColBack, FSwColData: Integer;
    FSwTabCol: array[0..3] of Integer;
    FSwBtnCol: array[0..1] of Integer;
    FOnSchemesDialog: TNotifyEvent;
    // Тема (F9 - Options - Themes) и свои цвета окна выбора цвета
    FThemeName: string;
    FCustColors: array[0..15] of COLORREF;
    FPal: TFarPalette;            // цвета элементов (F9 - Options - Colors)
    FIniName: string;             // editor.ini (LoadState) - для Save setup
    // Раскраска файлов: правила и их расширения как WideString (сравнение
    // с именами файлов)
    FColorRules: TFarColorRules;
    FColorExt: array of WideString;
    FSingle: Integer;             // -1 - две панели; 0 / 1 - только эта (F4)
    FHalfWidth: Integer;          // ширина окна в режиме F4, пикселей (0 - нет)
    FPanelCut: Integer;           // на сколько строк панели короче окна
                                  // (Ctrl+Up / Ctrl+Down)
    FPanelShift: Integer;         // граница панелей: сдвиг от середины, клеток
                                  // (Ctrl+Left / Ctrl+Right)
    // Командная строка: текст, каретка (0..Length), история (старые
    // сверху) и место в ней при Ctrl+E / Ctrl+X
    FCmdText: WideString;
    FCmdPos: Integer;
    FCmdHistory: TFarNames;
    FCmdHistPos: Integer;
    // Когда полный путь попал в буфер (Ctrl+F, Ctrl+[, Ctrl+], щелчок по
    // пути): GetTickCount; FPathCopyValid - был ли такой момент
    FPathCopyTick: Cardinal;
    FPathCopyValid: Boolean;
    // Сколько мс после этого копипаста не работает; 0 - всегда работает
    FPathCopyPauseMs: Integer;
    // Вывод команд: строки (последняя может быть не закончена -
    // FOutOpen), прокрутка колесом (строк экрана от низа)
    FOutLines: TFarNames;
    FOutOpen: Boolean;
    FOutScroll: Integer;
    FPanelsHidden: Boolean;       // Ctrl+O: панели спрятаны, виден вывод
    // Ctrl+L: панель Information на месте панели FInfoPanel (-1 - нет).
    // Сведения о диске и файл описания собираются для папки FInfoPath
    // (папка другой панели) и не перечитываются при каждой перерисовке
    FInfoPanel: Integer;
    FInfoValid: Boolean;
    FInfoPath: WideString;
    FInfoComputer: WideString;
    FInfoUser: WideString;
    FInfoHasDisk: Boolean;        // False - FTP (диска нет)
    FInfoDiskTitle: WideString;   // 'Fixed disk D: (NTFS)'
    FInfoSizeKnown: Boolean;
    FInfoTotalBytes: Int64;
    FInfoFreeBytes: Int64;
    FInfoLabel: WideString;
    FInfoSerial: WideString;
    FInfoDescName: WideString;    // файл описания папки ('' - нет)
    FInfoDescLines: TFarNames;
    // Выполняемая команда: процесс cmd.exe (7z.exe) с выводом в канал
    FCmdProc: TProcRun;
    FProcTimer: TTimer;
    // Загрузка 7-Zip (нет tools\7zip\7z.exe)
    FSzThread: TSzInstall;
    FSzTarget: WideString;
    FSzTimer: TTimer;
    FSzPackage: TSzPackage;
    FSzOsName: string;
    // Shift+F1: последние формат (0 - ZIP, 1 - 7z) и уровень (0..5); работа
    FArcAddFormat: Integer;
    FArcAddLevel: Integer;
    FArcJobFormat: Integer;
    FArcJobLevel: Integer;
    FArcJobExists: Boolean;       // архив был до упаковки (дополняется)
    FArcAddPercent: Integer;
    // Окно хода распаковки / упаковки (рисует DrawOpProgress)
    FArcProgress: TFarProgress;
    // 7z.exe - свой процесс, отдельно от команды командной строки
    // (FCmdProc): архив открывается, пока та работает
    FArcProc: TProcRun;
    FArcTimer: TTimer;
    // Вывод 7z.exe - в буфер (список архива, ход, ошибки)
    FProcRaw: string;
    // Linux: вывод в UTF-8 - конец куска с неполным символом ждёт
    // следующего куска
    FProcTail: string;
    // Работа с архивом через 7z.exe: что делается и с чем (для повтора с
    // паролем - всё здесь)
    FArcAction: TFarArcAction;
    FArcJobPanel: Integer;
    FArcJobFile: WideString;      // файл архива
    FArcJobTitle: WideString;     // его заголовок (для вложенного)
    FArcJobNested: Boolean;       // открыть как вложенный в текущий архив
    FArcJobStart: WideString;     // DisplayPath панели при запуске
    FArcJobPrefix: WideString;    // папка в архиве ('' - корень)
    FArcJobNames: TFarNames;      // что распаковать (имена в FArcJobPrefix)
    FArcJobDest: WideString;      // куда (с '')
    FArcJobTemp: WideString;      // временная папка распаковки (с '')
    FArcJobPassword: WideString;
    FArcJobForce: Boolean;        // файл из архива - открыть как архив
    // Файл из архива: 0 - открыть (Enter), 1 - просмотр (F3), 2 - редактор
    // (F4, запись F2 - обратно в архив)
    FArcJobOpenMode: Integer;
    // Изменение архива (aaPut, aaDelete, aaRename): рабочая папка 7z.exe a
    // (имена в списке - от неё), папка-заготовка (удаляется после), откуда
    // перенесено (F6: после упаковки - удалить FArcJobSources), панель
    // архива (перечитать после), новое имя (aaRename), имя для курсора и
    // итог для строки состояния после перечитывания
    FArcJobWorkDir: WideString;
    FArcJobStage: WideString;
    FArcJobMoveFrom: WideString;
    FArcJobMoveIn: Boolean;
    FArcJobSources: TFarNames;
    FArcJobSourcePanel: Integer;
    FArcJobArcPanel: Integer;
    FArcJobNewName: WideString;
    FArcJobFocus: WideString;
    FArcJobReport: string;
    // Список - перечитывание открытого архива (папка в нём остаётся)
    FArcJobReread: Boolean;
    // F6 из архива: после распаковки - удалить распакованное из архива
    FArcJobMoveOut: Boolean;
    FDlgArcMove: Boolean;
    // F4 на файле в архиве: файл во временной папке, её корень (рабочая
    // папка для 7z.exe a), путь в архиве, архив, пароль; '' - нет
    FEditArcTemp: WideString;
    FEditArcRoot: WideString;
    FEditArcInner: WideString;
    FEditArcFile: WideString;
    FEditArcPassword: WideString;
    // Диалог (F5 - F8): рисуется поверх панелей, клавиши - ему
    FDlgKind: TFarDlgKind;
    FDlgTitle: WideString;
    FDlgLines: TFarNames;
    FDlgCentered: Boolean;
    FDlgWarn: Boolean;            // красный, как предупреждения FAR
    FDlgButtons: TFarNames;
    FDlgFocus: Integer;           // -1 - поле ввода, 0.. - кнопка
    FDlgButtonCol: array of Integer;  // где нарисованы кнопки (для мыши)
    FDlgButtonRow: Integer;
    FDlgNames: TFarNames;         // с чем работает операция
    // F5 / F6: план операции и вопросы «файл уже есть» (CopyAskNext)
    FCopySteps: TFarCopySteps;
    FCopyDirs: TFarNames;         // папки, разобранные по файлам (перенос:
                                  // пустые потом удаляются)
    FCopyMove: Boolean;
    FCopyFocus: WideString;       // курсор после операции
    FCopyAsk: Integer;            // шаг, о котором спрашиваем
    FCopyRemember: Integer;       // запомненный ответ (кнопка); -1 - нет
    FCopyMismatch: Integer;       // файл на месте папки и наоборот
    // Распаковка: план F5 / F6 переносит файлы из временной папки архива
    FCopyArc: Boolean;
    FCopyArcTemp: WideString;     // временная папка (удаляется после)
    FCopyArcDest: WideString;     // куда распаковали
    FCopyArcCount: Integer;       // сколько верхних элементов
    FCopyArcClean: Boolean;       // 7-Zip закончил без предупреждений
    // F6 из архива: распакованное - удалить из архива (панель, архив,
    // папка в нём, имена, пароль)
    FCopyArcMoveOut: Boolean;
    FCopyArcPanel: Integer;
    FCopyArcFile: WideString;
    FCopyArcPrefix: WideString;
    FCopyArcNames: TFarNames;
    FCopyArcPassword: WideString;
    // F8: вопросы о непустых папках и файлах только для чтения
    FDelKeep: array of Boolean;   // по FDlgNames: удалять ли
    FDelAsk: Integer;             // о каком спрашиваем
    FDelFolderAll: Boolean;       // Delete folder - All
    FDelReadOnlyMode: Integer;    // 0 - спрашивать, 1 - все, 2 - пропускать
    FDlgPermanent: Boolean;       // удаление мимо корзины
    FDlgRows: TFarDlgRows;        // поля окна Shift+F1 (под строками текста)
    FDlgRow: Integer;             // строка с фокусом; -1 - фокус на кнопках
    FDlgRowsTop: Integer;         // где нарисована первая (для мыши)
    FDlgRowsLeft: Integer;        // колонка начала полей
    FDlgRowsW: Integer;           // ширина полей (со стрелкой списка)
    FDlgRowsInner: Integer;       // колонка начала строк (подписей)
    FDlgDrop: Integer;            // строка с открытым списком; -1 - нет
    FDlgDropIndex: Integer;       // выбранное в списке
    FDlgDropTop: Integer;         // первое видимое в списке
    FDlgDropRow: Integer;         // где нарисован список (для мыши)
    FDlgDropH: Integer;
    FDlgDragRow: Integer;         // протяжка мышью в поле; -1 - нет
    // Слежение за папками панелей
    FWatch: array[0..1] of THandle;
    FWatchPath: array[0..1] of WideString;
    FWatchDirty: array[0..1] of Boolean;
    FWatchFirstTick: Cardinal;    // первый сигнал из ещё не перечитанных
    FWatchLastTick: Cardinal;     // последний сигнал
    FWatchTimer: TTimer;
    // Мигание каретки (редактор F4, командная строка): видна ли сейчас
    FCaretTimer: TTimer;
    FCaretOn: Boolean;
    FBusy: Boolean;               // идёт операция с файлами
    // Операция с файлами (FarFileOp): идёт порциями по таймеру, окно хода -
    // DrawOpProgress, ошибки - окно fdOpError
    FOpJob: TFarFileOp;
    FOpUse: TFarOpUse;
    FOpTimer: TTimer;
    FOpStartTick: Cardinal;
    FCopySkipCount: Integer;      // пропущено по ответам до начала
    FCopyWorkCount: Integer;      // сколько шагов отдано операции
    FDelSkipCount: Integer;
    // Меню (Alt+F1 / Alt+F2, Ctrl+F12, Alt+F12): рисуется поверх панелей
    FMenuKind: TFarMenuKind;
    FMenuTitle: WideString;
    FMenuItems: TFarMenuItems;
    FMenuCursor: Integer;
    FMenuTop: Integer;            // первый видимый пункт
    FMenuPanel: Integer;          // к какой панели относится
    FMenuLeft: Integer;           // где нарисовано (для мыши)
    FMenuTopRow: Integer;
    FMenuWidth: Integer;
    FMenuRows: Integer;
    // История папок (Alt+F12): старые сверху, новые снизу. FHistoryLock -
    // закреплённые (Ins в меню): их не удаляют Del, Shift+Del и вытеснение
    // старых записей при переполнении
    FHistory: TFarNames;
    FHistoryLock: array of Boolean;
    // Вкладки папок uniFAR (FarTabs): пока по вкладкам ходят, переходы в
    // историю не пишутся
    FHistoryPaused: Boolean;
    FEditWideDefault: Boolean;
    FOnPainted: TNotifyEvent;
    // Поиск файлов (Alt+F7): окно Find file - что искать (запоминается),
    // окно найденного - поверх панелей
    FFindMask: WideString;
    FSelMaskHist: TFarNames;      // Gray+ / Gray-: прежние маски (список поля)
    FSelMask: WideString;         // Gray+ / Gray-: последняя маска выделения
    FFindText: WideString;
    FFindMaskHist: TFarNames;     // прежние маски и тексты (списки полей)
    FFindTextHist: TFarNames;
    FFindCodePage: Integer;
    FFindCase: Boolean;
    FFindWhole: Boolean;
    FFindFolders: Boolean;
    FFindArea: Integer;            // 0 - с подпапками, 1 - только папка, 2 - диск
    FFindOpen: Boolean;
    // Окно найденного спрятано на время редактора / просмотра (F4 / F3 в
    // нём): закрыли их - окно снова на месте
    FFindSuspended: Boolean;
    FFindThread: TFarFindThread;
    FFindTimer: TTimer;
    FFindOptions: TFarFindOptions;
    FFindItems: TFarFindItems;
    FFindRows: TFarFindRows;
    FFindCursor: Integer;
    FFindTop: Integer;
    FFindFocus: Integer;           // -1 - список, 0..3 - кнопка
    FFindDone: Boolean;
    FFindListTop: Integer;         // где нарисовано (для мыши)
    FFindButtonRow: Integer;
    FFindButtonCol: array[0..3] of Integer;
    FFindButtonLen: array[0..3] of Integer;
    // Последняя папка на каждом диске A..Z (любой из панелей) - куда
    // вести при смене диска, если другая панель не на этом диске
    FDriveLast: array[0..25] of WideString;
    // FTP: адреса (editor.ini [FarFtp]), поток запроса каждой панели и что
    // он делает (заход FFtpSession панели, курсор после чтения, адрес)
    FFtpHosts: TFarFtpHosts;
    FFtpThread: array[0..1] of TFarFtpThread;
    // Окно «Ожидаю соединения...»: панель, чей поток соединяется (-1 - нет),
    // время начала, сервер
    FFtpConnPanel: Integer;
    FFtpConnTime: WideString;
    FFtpConnHost: WideString;
    FFtpJobSession: array[0..1] of Integer;
    FFtpJobFocus: array[0..1] of string;
    FFtpJobHost: array[0..1] of TFarFtpHost;
    FFtpJobHostIdx: array[0..1] of Integer;
    FFtpEditIdx: Integer;          // окно адреса: какой адрес (-1 - новый)
    FFtpEditPanel: Integer;
    FFtpPassPanel: Integer;        // окно пароля: панель и адрес
    FFtpPassHostIdx: Integer;
    FFtpDelIdx: Integer;           // удалить адрес: какой
    // Операции с файлами на сервере (TFarFtpJob): идущая
    FFtpJob: TFarFtpJob;
    FFtpJobPanel: Integer;         // панель FTP, чьё соединение у операции
    FFtpJobSess: Integer;          // FFtpSession панели при запуске
    FFtpJobAfter: Integer;         // после: 1 - просмотр, 2 - редактор
    FFtpJobTemp: WideString;       // файл для просмотра / редактора
    FFtpJobFocusRaw: string;       // курсор панели FTP после - на это имя
    FFtpJobMove: Boolean;
    FFtpProgress: TFarProgress;
    FFtpStartTick: Cardinal;      // начало операции FTP (время, скорость)
    // ... и ждущая ответа в окне (F5, F6, F7, F8, «файлы уже есть»)
    FFtpOpKind: TFarFtpJobKind;
    FFtpOpItems: TFarFtpJobItems;
    FFtpOpPanel: Integer;
    FFtpOpMove: Boolean;
    FFtpOpRemoteDir: string;
    FFtpOpRemoteTarget: string;
    FFtpOpLocalDir: WideString;
    // Файл с сервера в редакторе (F4): F2 - отправить обратно
    FEditFtpTemp: WideString;
    FEditFtpRaw: string;
    FEditFtpDir: string;
    FEditFtpPanel: Integer;
    FEditFtpHost: TFarFtpHost;
    FFtpDelPanel: Integer;
    procedure CreateFonts;
    procedure FreeFonts;
    procedure UpdateGrid;
    function ActivePanel: TFarPanel;
    procedure PanelBounds(AIndex: Integer; var AX0, AWidth: Integer);
    function PanelHeight: Integer;
    function DocHeight: Integer;
    function InDocArea(AX, AY: Integer): Boolean;
    function MaxPanelCut: Integer;
    // Командная строка и вывод
    function CmdRow: Integer;
    function OutBottom: Integer;
    procedure SetMessageLine(AValue: Boolean);
    procedure DrawMessageLine;
    function KeyChar(ACode: WPARAM): WideChar;
    // Текст в буфер обмена, в строке состояния - что скопировано
    procedure CopyToClipboard(const AText: WideString);
    // То же для полного пути: следом на FPathCopyPauseMs копипаста не
    // работает (PathCopyGuard)
    procedure CopyPathToClipboard(const AText: WideString);
    // True - клавиша копипасты сразу после копирования пути: пропустить
    function PathCopyGuard(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    // Полный путь файла под курсором активной панели ('..' - путь панели;
    // в архиве - путь для показа: архив\папка\имя); пусто - панель пуста
    function CursorFullName: WideString;
    function CmdKey(AKey: Word; AShift, ACtrl, AAlt: Boolean;
      var AHandled: Boolean): Boolean;
    procedure CmdInsert(const AText: WideString);
    procedure CmdSetText(const AText: WideString);
    procedure CmdExecute;
    function CmdBuiltin(const ACommand: WideString): Boolean;
    procedure CmdRun(const ACommand: WideString);
    function CmdRunSeparate(const ACommand: WideString): Boolean;
    procedure CmdHistoryAdd(const ACommand: WideString);
    procedure DrawCmdLine;
    procedure DrawOutput(ATopRow, ABottomRow: Integer);
    procedure OutAppend(const AText: WideString);
    procedure OutLine(const AText: WideString);
    procedure ProcTick(Sender: TObject);
    procedure ProcFinish(AKill: Boolean);
    procedure ArcTick(Sender: TObject);
    procedure ArcFinish(AKill: Boolean);
    function PromptText: WideString;
    // Щелчок по приглашению командной строки (путь перед '>')
    function PromptClickAt(AX, AY: Integer): Boolean;
    // Щелчок по заголовку панели (путь); APanelIndex - чей заголовок
    function TitleClickAt(AX, AY: Integer; var APanelIndex: Integer): Boolean;
    procedure ChangePanelCut(ADelta: Integer);
    procedure ChangePanelShift(ADelta: Integer);
    function LeftPanelWidth: Integer;
    function KeyBarRows: Integer;
    function FileRows: Integer;
    procedure ColumnWidths(AWidth: Integer; var AFirst, ASecond: Integer);
    function PageSize(APanel: TFarPanel): Integer;
    procedure EnsureVisible(APanel: TFarPanel);
    function FitsMainFont(AText: PWideChar; ACount: Integer): Boolean;
    procedure FillCells(ACol, ARow, AWidth: Integer; ABack: TColor);
    procedure PutText(ACol, ARow, AWidth: Integer; const AText: WideString;
      AFore, ABack: TColor);
    procedure PutCentered(ACol, ARow, AWidth: Integer;
      const AText: WideString; AFore, ABack: TColor);
    procedure DrawPanel(AIndex: Integer);
    // Панель Information (Ctrl+L) на месте панели AIndex
    procedure DrawInfoPanel(AIndex: Integer);
    procedure InfoCollect(const APath: WideString; AHasDisk: Boolean);
    procedure ToggleInfoPanel;
    // Номер панели под точкой окна (по колонке)
    function PanelAtX(AX: Integer): Integer;
    // ASecondCol - вторая граница колонок (-1 - нет)
    procedure DrawFrame(AX0, AWidth, AHeight, AFirstCol: Integer;
      ASecondCol: Integer = -1);
    procedure DrawKeyBar;
    procedure Status(const AText: string);
    function KeyName(AKey: Word; AShift, ACtrl, AAlt: Boolean): string;
    function DoKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure MoveCursor(ADelta: Integer; ASelect: Boolean);
    procedure MovePage(ADirection: Integer; ASelect: Boolean);
    procedure ToggleSelection;
    function SelectKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure StartSelectMask(ASelect: Boolean);
    procedure SelectMaskConfirm;
    procedure SelectByMask(const AMaskText: WideString; ASelect: Boolean);
    procedure SelectByExt(ASelect: Boolean);
    procedure SelectAllFiles(ASelect: Boolean);
    procedure CompareFolders;
    procedure InvertSelection(AWithDirs: Boolean);
    procedure SelectionChanged;
    procedure EnterItem;
    procedure GoUp;
    procedure GoRoot;
    procedure ChangeDir(APanel: TFarPanel; const APath, AFocus: WideString);
    function ItemAt(AX, AY: Integer; var APanelIndex, AItemIndex: Integer): Boolean;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    // Диалоги и операции с файлами
    function CollectNames(ACurrentOnly: Boolean): TFarNames;
    procedure DlgOpen(AKind: TFarDlgKind; const ATitle: WideString;
      const ALines: array of WideString; ACentered, AWarn, AHasEdit: Boolean;
      const AEdit: WideString; const AButtons: array of WideString);
    procedure DlgClose;
    procedure DlgAddCheck(const ACaption: WideString; AChecked: Boolean);
    // Поиск файлов (Alt+F7)
    procedure StartFind;
    // FTP
    procedure FtpHostColumns(AWidth: Integer; var AHostW, AHomeW,
      AUserW: Integer);
    function PanelColumns(APanel: TFarPanel): Integer;
    procedure FtpFillHosts(APanel: TFarPanel; AFocusIdx: Integer);
    procedure FtpFillEntries(APanel: TFarPanel;
      const AEntries: TFarFtpEntries; const AFocusRaw: string);
    procedure OpenFtpHosts(APanelIndex: Integer);
    procedure FtpExit(APanel: TFarPanel);
    procedure FtpError(const ATitle, AText: WideString);
    procedure FtpStartList(APanelIndex: Integer; const AHost: TFarFtpHost;
      AHostIdx: Integer; const ADir, AFocusRaw: string;
      AIsHome: Boolean = False);
    procedure FtpConnect(APanelIndex, AHostIdx: Integer);
    procedure FtpPasswordEntered(const APassword: WideString);
    procedure FtpCheck;
    procedure FtpUp(APanelIndex: Integer);
    procedure FtpEnter(APanelIndex: Integer);
    function FtpBusy: Boolean;
    function FtpCollect(APanel: TFarPanel;
      ACurrentOnly: Boolean): TFarFtpJobItems;
    function FtpCollectLocal(APanel: TFarPanel): TFarFtpJobItems;
    procedure FtpRunJob(AKind: TFarFtpJobKind; APanelIdx: Integer;
      const ARemoteDir: string; const ALocalDir: WideString;
      const AItems: TFarFtpJobItems; const ANewName: string; AMove: Boolean;
      AAfter: Integer; const ATemp: WideString; const AFocusRaw: string);
    procedure FtpViewEdit(AEdit: Boolean);
    procedure FtpStartCopyFrom(AMove, ACurrentOnly: Boolean);
    procedure FtpStartCopyTo(AMove: Boolean);
    procedure FtpCopyConfirm(const AText: WideString);
    procedure FtpOverwriteAnswer(AButton: Integer);
    procedure CopyAddStep(const ASource, ADest: WideString;
      AAction: TFarCopyAction);
    procedure CopyPlan(const ASource, ADest: WideString);
    procedure CopyAskNext;
    procedure CopyAnswer(AButton: Integer; ARemember: Boolean);
    procedure CopyRenameAnswer(AConfirmed: Boolean; const AText: WideString);
    procedure CopyRun;
    procedure CopyFinish(AJob: TFarFileOp);
    procedure CopyArcDrop;
    procedure DelAskNext;
    procedure DelAnswer(AButton: Integer);
    procedure DelRun;
    procedure DelFinish(AJob: TFarFileOp);
    procedure FtpRunOp;
    procedure FtpAskMkDir;
    procedure FtpMkDirConfirm(const AText: WideString);
    procedure FtpAskDelete;
    procedure FtpUploadEdited;
    procedure FtpJobDone;
    procedure FtpEditHost(APanelIndex, AHostIdx: Integer);
    procedure DrawFtpConnecting;
    procedure FtpAbortAsk;
    procedure FtpAbortConfirmed;
    procedure FtpEditConfirm(AConnect: Boolean);
    procedure FtpDeleteHost(APanelIndex: Integer);
    procedure FtpDeleteConfirmed;
    procedure FtpImportHosts;
    procedure FtpCopyHosts;
    function FtpPasteHosts: Boolean;
    function FtpEditPasteUrl(const AText: WideString): Boolean;
    procedure FtpExportHosts;
    function FtpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure DrawFtpHosts(APanel: TFarPanel; APanelX, APanelW: Integer;
      AIsActive: Boolean);
    // Редактор (F4)
    function EditorShown(APanelIndex: Integer): Boolean;
    function EditorActive: Boolean;
    procedure EditBounds(var AX0, AWidth: Integer);
    function EditGutterW: Integer;
    procedure EditTextBounds(var AX0, AWidth: Integer);
    function EditTextRows: Integer;
    procedure EditEnsureVisible;
    procedure OpenEditor(const AFileName: WideString);
    procedure CloseEditor;
    procedure EditQuit;
    procedure EditSave(const AFileName: WideString;
      AEncoding: TFarEditEncoding; AAllowLossy: Boolean);
    procedure EditFindDialog(AReplace: Boolean);
    function EditFindTakeRows: Boolean;
    function EditFindPrepare: Boolean;
    function EditMatchLine(const ALine: WideString; AFrom: Integer;
      ALast: Boolean; ABefore: Integer; var APos, ALen: Integer): Boolean;
    function EditFindStep(AWrap: Boolean): Boolean;
    procedure EditFindConfirm(AAll: Boolean);
    procedure EditFindNext;
    procedure EditFindAll;
    procedure EditGoHit(AIndex: Integer);
    function EditReplacement: WideString;
    procedure EditReplaceConfirm;
    procedure EditReplaceAsk;
    procedure EditReplaceDone;
    procedure EditReplaceOne;
    procedure EditReplaceAnswer(AButton: Integer);
    procedure EditGoto(const AText: WideString);
    procedure EditEncodingMenu;
    procedure EditChar(ACh: WideChar);
    function EditKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure EditMouse(AX, AY: Integer; AShiftDown, ADrag: Boolean);
    procedure DrawEditor;
    function DocOpen: Boolean;
    function ViewerActive: Boolean;
    function ViewTextRows: Integer;
    procedure ViewCurrent;
    procedure OpenViewer(const AFileName: WideString);
    procedure CloseViewer;
    procedure ViewFindConfirm;
    procedure ViewFindNext;
    procedure ViewGoto(const AText: WideString);
    function ViewKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function ViewKeyLabel(AKeyIndex: Integer; AShift, ACtrl,
      AAlt: Boolean): string;
    procedure DrawViewer;
    function HelpContext: string;
    procedure OpenHelp(const ATopic: string);
    procedure CloseHelp;
    procedure HelpLayout;
    function HelpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure HelpMouse(AX, AY: Integer);
    procedure DrawHelp;
    procedure StartDirSize;
    procedure DirSizeStop;
    procedure DirSizeTick(Sender: TObject);
    procedure DirSizeApply;
    procedure StartAttributes;
    procedure AttrConfirm;
    procedure ShowPalGroups(ACursor: Integer);
    procedure ShowPalItems(AFirst: TFarPalItem; ACursor: TFarPalItem);
    procedure ShowHiRules(ACursor: Integer);
    procedure HiRulesApply(ACursor: Integer);
    function HiRulesKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure HiDeleteRule(AIndex: Integer);
    procedure PalItemChoose(AItem: TFarPalItem);
    procedure PalItemDefault(AItem: TFarPalItem);
    function ChooseColor(var AColor: TColor; const ATitle: WideString): Boolean;
    procedure SaveThemeState;
    procedure LoadThemeState(const AIniName: string);
    procedure ShowThemesMenu;
    procedure ApplyTheme(const AName: string; const APalette: TFarPalette);
    procedure ThemeImport;
    procedure SchemeReloadEditor;
    function SchemeShownBack(AColor: TColor): TColor;
    procedure SchemeIniWrite(const ASection, AKey, AValue: string);
    procedure OpenSchemeWindow;
    function SwScheme: TClrScheme;
    procedure SwFreeAll;
    function SwKeyForFile(const AFileName: WideString): string;
    procedure SwSelectScheme(const AKey: string);
    function SwSection: string;
    function SwCellOk(const ASec: string; ACol: Integer): Boolean;
    procedure SwFixCol(ADir: Integer);
    function SwZoneOk(AZone: Integer): Boolean;
    procedure SwSetFocus(AZone: Integer);
    procedure SwMoveFocus(ADelta: Integer);
    procedure SwCommitLine;
    procedure SwHint;
    procedure SwSetPage(APage: Integer);
    procedure SwChooseColor(ABack: Boolean);
    procedure SwLoadTypes;
    procedure SwOpenDrop;
    procedure SwDropChoose;
    procedure SwDropCancel;
    procedure SwAddTypeDone;
    procedure SwDeleteType;
    function SwTypeUsers(const AKey: string): string;
    procedure SwEditTypeScheme;
    procedure SwCopyTypeScheme;
    procedure SwClose;
    procedure SwSaveExit;
    procedure SwButton(AIndex: Integer);
    function SwRowCount: Integer;
    procedure SwMoveRow(ADelta: Integer);
    function SwDropKey(AKey: Word): Boolean;
    function SwKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure SwChar(ACh: WideChar);
    procedure SwWheel(ADelta: Integer);
    procedure SwPutEdit(ACol, ARow, AWidth: Integer; const AText: WideString;
      APos: Integer; AFocused: Boolean);
    procedure DrawSchemeWin;
    procedure SwMouse(AX, AY: Integer);
    procedure PickOpenRule(AIndex: Integer);
    procedure PickClose;
    function PickButtonText(AIndex: Integer): WideString;
    procedure PickMoveFocus(ADelta: Integer);
    procedure PickChooseColor(ABack: Boolean);
    procedure PickButton(AIndex: Integer);
    procedure PickEditKey(var AText: WideString; var APos: Integer;
      AKey: Word; AChar: WideChar);
    function PickKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure PickChar(ACh: WideChar);
    procedure DrawPick;
    procedure PickMouse(AX, AY: Integer);
    function GetParentFormHandle: HWND;
    procedure FindConfirm;
    procedure FindBegin(const AOptions: TFarFindOptions);
    procedure FindStopThread;
    procedure FindQuit;
    procedure FindTakeFound;
    procedure FindTick(Sender: TObject);
    function FindListRows: Integer;
    procedure FindMove(ADelta: Integer);
    function FindCurrent(var AItem: TFarFindItem): Boolean;
    procedure FindGoTo;
    procedure FindEdit;
    procedure FindView;
    procedure FindButton(AIndex: Integer);
    function FindKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function FindRowText(ARowIdx, AWidth: Integer): WideString;
    procedure DrawFind;
    function FileCountOf: Integer;
    function DirCountOf: Integer;
    procedure FindMouse(AX, AY: Integer);
    function DlgKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function DlgEditText: WideString;
    procedure DrawDialogRow(ARowIndex, ARow, AInnerLeft, AInnerW: Integer;
      AFore, ABack: TColor);
    procedure DlgActivate(AButton: Integer);
    procedure DrawBox(ALeft, ATop, ARight, ABottom: Integer; AColor: TColor);
    procedure DrawDialog;
    procedure StartCopy(AMove, ACurrentOnly: Boolean);
    procedure StartMkDir;
    procedure StartDelete(ACurrentOnly, APermanent: Boolean);
    procedure DoCopyMove(AMove: Boolean; const ATarget: WideString);
    procedure DoMkDir(const AName: WideString);
    procedure OpenItem(ASeparate: Boolean);
    procedure ShellOpen(const AFile, ADir: WideString);
    // Архивы (7z.exe)
    function SevenZipPath: WideString;
    function IsArchiveName(const AName: WideString): Boolean;
    function ArcBlocked: Boolean;
    function StartProcess(const ACommandLine, AWorkDir: WideString;
      ACapture: Boolean): Boolean;
    procedure OpenArchive(APanelIndex: Integer; const AFile,
      ATitle: WideString; ANested: Boolean; const APassword: WideString);
    procedure ArcRun;
    procedure ArcDone(AExitCode: DWORD);
    procedure ArcApplyList(const AOutput: WideString);
    procedure ArcCleanupTemp;
    procedure SzOffer;
    procedure SzStartDownload;
    procedure SzTick(Sender: TObject);
    procedure SzProgress;
    procedure SzCancel;
    procedure SzFail(const AText: WideString);
    procedure ArcUp(APanel: TFarPanel);
    procedure ArcOpenItem(ASeparate, AForceArchive: Boolean);
    procedure StartArcExtract(AMove: Boolean);
    procedure StartArcAdd;
    procedure ArcAddConfirm;
    procedure ArcAddFormatChanged(AOldFormat: Integer);
    procedure ArcAddProgress;
    procedure ArcProgressStart;
    procedure ArcAddDone(AExitCode: DWORD; const AOutput: WideString);
    procedure DlgAddRow(const ACaption: WideString; AIsChoice, AMasked: Boolean;
      const AText: WideString; const AValues: array of WideString;
      AIndex: Integer);
    function DlgRowsKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function DlgRowIsEdit: Boolean;
    procedure DlgRowInsert(const AText: WideString);
    procedure DlgRowsMouse(AX, AY: Integer);
    procedure DlgRowsMouseMove(AX: Integer);
    procedure DlgRowsDblClick;
    procedure DlgAddSep;
    function DlgRowFieldLeft(ARowIndex: Integer): Integer;
    procedure DlgAddCombo(const ACaption, AText: WideString;
      const AHistory: TFarNames);
    function DlgRowSel(const ARow: TFarDlgRow; out ASelFrom,
      ASelTo: Integer): Boolean;
    procedure DlgRowDeleteSel;
    procedure DlgRowSaveUndo(ATyping: Boolean);
    function DlgRowEditKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure DlgDropOpen;
    procedure DlgDropChoose;
    function DlgDropKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function DlgDropMouse(AX, AY: Integer): Boolean;
    procedure DlgDropDelete;
    procedure DlgHistoryStore(ARowIndex: Integer);
    procedure DrawDialogDrop;
    function DlgChoiceCol(const ARow: TFarDlgRow; AValueIndex: Integer): Integer;
    procedure DoArcExtract(const ATarget: WideString);
    procedure ArcError(const AOutput: WideString);
    // Изменение открытого архива (aaPut, aaDelete, aaRename)
    function ArcCanChange(APanel: TFarPanel): Boolean;
    function ArcJobTempDir(const APrefix: WideString): WideString;
    procedure ArcCleanupStage;
    procedure ArcReread(APanelIndex: Integer; const AFocus: WideString);
    procedure ArcChangeDone(AAction: TFarArcAction; AExitCode: DWORD;
      const AOutput: WideString);
    procedure ArcOpenFile(AMode: Integer; AForceArchive: Boolean);
    procedure StartArcPut(AMove: Boolean);
    procedure DoArcPut;
    procedure StartArcDelete(ACurrentOnly: Boolean);
    procedure DoArcDelete;
    procedure StartArcRename;
    procedure DoArcRename(const ANewName: WideString);
    procedure ArcMkDir(const AName: WideString);
    procedure ArcDeleteNames(APanelIndex: Integer; const AArcFile, APrefix,
      APassword: WideString; const ANames: TFarNames);
    procedure ArcUploadEdited;
    procedure DoDelete;
    procedure EditCurrent;
    procedure StartEditNew;
    procedure DoEditNew(const AName: WideString);
    // Операции с файлами (FarFileOp): запуск, порции, ошибки, конец
    procedure OpStart(AJob: TFarFileOp; AUse: TFarOpUse);
    procedure OpTick(Sender: TObject);
    procedure OpShowError;
    procedure OpAnswer(AButton: Integer);
    procedure OpFinish;
    function OpShown: Boolean;
    function OpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    function OpTitle: WideString;
    procedure ProgressChanged(Sender: TObject);
    procedure DrawOpProgress;
    procedure DrawOpBox(AInnerRows: Integer; const ATitle: WideString;
      var ABoxLeft, ABoxW, AInnerLeft, AInnerW, AFirstRow: Integer);
    procedure DrawOpSep(ABoxLeft, ABoxW, ARow: Integer;
      const AText: WideString);
    procedure DrawOpBar(ACol, ARow, AWidth, APercent: Integer);
    procedure DrawFileOpProgress;
    procedure DrawSimpleProgress(AProgress: TFarProgress);
    procedure DrawFtpProgress;
    procedure AfterOperation(const AFocusName: WideString);
    procedure WatchTick(Sender: TObject);
    procedure CaretTick(Sender: TObject);
    procedure CaretRestart;
    procedure WatchStop;
    // Меню, сортировка, диски, история папок
    procedure MenuOpen(AKind: TFarMenuKind; const ATitle: WideString;
      const AItems: TFarMenuItems; ACursor, APanel: Integer);
    procedure MenuClose;
    function MenuKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
    procedure MenuMove(ADelta: Integer);
    procedure MenuActivate(AIndex: Integer);
    function MenuItemAt(AX, AY: Integer): Integer;
    procedure DrawMenu;
    procedure DrawSwatch(ACol, ARow: Integer; AColor, AFrame: TColor);
    procedure ShowDriveMenu(APanelIndex: Integer);
{$IFDEF UNIX}
    procedure UnixDriveMenu(APanelIndex: Integer);
{$ENDIF}
    procedure ShowSortMenu;
    procedure ShowHistoryMenu(ACursor: Integer = -1);
    function HistoryFind(const APath: WideString): Integer;
    procedure HistoryDelete(AIndex: Integer);
    procedure HistoryClearUnlocked;
    procedure SetSort(APanel: TFarPanel; AMode: TFarSortMode);
    procedure ToggleSelFirst(APanel: TFarPanel);
    procedure SelectDrive(APanelIndex: Integer; ALetter: WideChar);
    procedure HistoryAdd(const APath: WideString);
    function MenuSkip(AIndex: Integer): Boolean;
    procedure ShowOptionsMenu;
    // F9 - Options - Panel settings: окно (пока - пауза после пути)
    procedure ShowPanelSettings;
    procedure PanelSettingsConfirm;
    procedure SaveSetup;
    function RuleColors(const AName: WideString;
      var AFore, ABack: TColor): Boolean;
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      PosX, PosY: Integer); override;
    procedure DblClick; override;
{$IFDEF UNIX}
    // Linux: символ (UTF-8 от gtk) - в KeyMessage как WM_CHAR (UTF-16)
    procedure UTF8KeyPress(var UTF8Key: TUTF8Char); override;
    // Linux: отпускание клавиши - в KeyMessage (WM_KEYUP): слой кейбара
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
{$ENDIF}
    procedure MouseMove(Shift: TShiftState; PosX, PosY: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      PosX, PosY: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    // Клавиатурное сообщение окна FAR (WM_KEYDOWN, WM_SYSKEYDOWN, WM_KEYUP,
    // WM_SYSKEYUP) из TForm1.AppMessage. True - разобрано, дальше не
    // отдавать. F1..F12 FAR забирает всегда.
    function KeyMessage(const AMsg: TMsg): Boolean;
    // Alt+F1 (APanelIndex = 0) / Alt+F2 (1): панель скрыта (режим F4) -
    // снова обе панели (OnShowPanels), видна - меню дисков. Отпускание Alt
    // после этого гасится (полоса меню IDE не открывается). Зовёт и Unit1,
    // когда Alt+F1 / Alt+F2 нажаты в редакторе
    procedure AltPanelKey(APanelIndex: Integer);
    // Перечитать обе панели (окно открыли снова - файлы могли измениться)
    procedure RereadAll;
    // Одна панель на всё окно (APanel 0 / 1, она же активная) или обе (-1).
    // Режим F4: окно FAR - половина области, вторая половина - редактор.
    procedure SetSingle(APanel: Integer);
    // Правила раскраски (копируются); ColorRules - копия текущих
    procedure SetColorRules(const ARules: TFarColorRules);
    function ColorRules: TFarColorRules;
    // Палитра (копируется, окно перерисовывается); Palette - копия текущей
    procedure SetPalette(const APalette: TFarPalette);
    function Palette: TFarPalette;
    function ActiveIndex: Integer;
    // Курсор активной панели - на файл AFileName (папка другая - перейти
    // в неё). Щелчок по вкладке редактора, когда FAR открыт.
    procedure ShowFile(const AFileName: WideString);
    // Активная панель - в папку APath (uniFAR: папка из командной строки)
    procedure ShowFolder(const APath: WideString);
    procedure LoadState(const AIniName: string; const ADefaultDir: WideString);
    // Закрытие unIDE: в редакторе F4 изменён текст - спросить (окном
    // Windows). False - не закрывать
    function EditorCanClose: Boolean;
    procedure SaveState(const AIniName: string);
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
    property OnStatus: TFarStatusEvent read FOnStatus write FOnStatus;
    property OnEditFile: TFarEditEvent read FOnEditFile write FOnEditFile;
    // Tab, когда видна одна панель: фокус - редактору
    property OnLeave: TNotifyEvent read FOnLeave write FOnLeave;
    // Ctrl+Left / Ctrl+Right, когда видна одна панель: ширина окна FAR
    property OnHalfResize: TFarHalfResizeEvent read FOnHalfResize
      write FOnHalfResize;
    // Alt+F1 / Alt+F2 на скрытую панель (режим F4): снова обе панели (Unit1)
    property OnShowPanels: TNotifyEvent read FOnShowPanels write FOnShowPanels;
    // F9 - Options - Files highlighting: окно правил раскраски (Unit1)
    property OnColorsDialog: TNotifyEvent read FOnColorsDialog
      write FOnColorsDialog;
    // F9 - Options - Colors: окно палитры (Unit1)
    property OnPaletteDialog: TNotifyEvent read FOnPaletteDialog
      write FOnPaletteDialog;
    // Редактор F4: схема подсветки файла (Unit1)
    property OnGetScheme: TFarSchemeEvent read FOnGetScheme write FOnGetScheme;
    // F9 - Options - Schemes: окно настроек unIDE (Unit1). Не задано -
    // свои меню по папке SchemesDir (uniFAR)
    property OnSchemesDialog: TNotifyEvent read FOnSchemesDialog
      write FOnSchemesDialog;
    // Папка схем (с '\' на конце), тема ([Themes] Current) и цвета
    // редактора без схемы - для правки схем (uniFAR, FarApp)
    property SchemesDir: string read FSchemesDir write FSchemesDir;
    property SchemeTheme: string read FSchemeTheme write FSchemeTheme;
    property SchemeFontColor: TColor read FSchemeFontColor
      write FSchemeFontColor;
    property SchemeBgColor: TColor read FSchemeBgColor write FSchemeBgColor;
    // Строка сообщений над командной строкой: туда же Status, если
    // OnStatus не задан
    property MessageLine: Boolean read FMessageLine write SetMessageLine;
    property UnicodeChars: Boolean read FUnicodeChars write FUnicodeChars;
    property SinglePanel: Integer read FSingle;
    // Ширина окна FAR в режиме F4 (пикселей, 0 - не задана): ставит и
    // читает Unit1 (сплиттер), хранится в editor.ini ([Far] HalfWidth)
    property HalfWidth: Integer read FHalfWidth write FHalfWidth;
    // Для вкладок папок (FarTabs, uniFAR). ActivePath - папка активной
    // панели (FTP, архив - то, что в заголовке панели)
    function ActivePath: WideString;
    // Имя под курсором активной панели ('' - список пуст)
    function ActiveCursorItem: WideString;
    // Можно ходить по вкладкам: нет диалога и меню, активная панель -
    // обычная папка (не FTP, не архив, не редактор и не просмотр)
    function TabsAllowed: Boolean;
    // История папок (Alt+F12): 0 - самая старая
    function HistoryCount: Integer;
    function HistoryItem(AIndex: Integer): WideString;
    function HistoryIsLocked(AIndex: Integer): Boolean;
    procedure HistoryAddPath(const APath: WideString);
    // 1 - убрана, 0 - в истории её нет, -1 - закреплена (не убрана)
    function HistoryRemovePath(const APath: WideString): Integer;
    // Сообщение в строке сообщений (или OnStatus)
    procedure StatusText(const AText: string);
    property HistoryPaused: Boolean read FHistoryPaused write FHistoryPaused;
    // F4: редактор сразу на всю ширину окна (uniFAR); F5 - в половину
    property EditWideDefault: Boolean read FEditWideDefault
      write FEditWideDefault;
    property MainFont: HFONT read FFontMain;
    property CellHeight: Integer read FCellH;
    // После каждой перерисовки (uniFAR: перерисовать вкладки)
    property OnPainted: TNotifyEvent read FOnPainted write FOnPainted;
  end;

var
  // Имя программы в сообщениях и заголовках окон: 'unIDE FAR' - FAR внутри
  // unIDE; uniFAR ставит своё до создания TFarView
  FarProduct: string = 'unIDE FAR';

// Путь для ANSI-кода IDE (Delphi 7): в кодировке Windows, если она вмещает
// все символы, иначе - короткое имя 8.3; нельзя ни так, ни так - ''
function FarToAnsiPath(const APath: WideString): string;
// Путь для ini: в кодировке Windows, если она вмещает все символы, иначе
// UTF-8 с пометкой (FarDecodePath читает оба вида)
function FarEncodePath(const APath: WideString): string;
function FarDecodePath(const AText: string): WideString;

// Раскраска файлов: стандартный набор, чтение и запись editor.ini
// ([FarColors]: '_Set=1' и строки 'ext=1,#RRGGBB,#RRGGBB'; '-' вместо фона
// - фон панели). Раздела нет (или в нём нет _Set) - стандартный набор.
procedure FarColorsDefault(var ARules: TFarColorRules);
procedure FarColorsLoad(const AIniName: string; var ARules: TFarColorRules);
procedure FarColorsSave(const AIniName: string; const ARules: TFarColorRules);
function FarColorToText(AColor: TColor): string;
function FarTextToColor(const AText: string; ADefault: TColor): TColor;
// Расширение для правила: без '*.' и '.', строчными; '' - нельзя
function FarNormalizeExt(const AText: string): string;
procedure FarCopyRules(const ASource: TFarColorRules;
  var ADest: TFarColorRules);

// Палитра окна FAR: стандартная, чтение и запись editor.ini ([FarPalette]:
// 'PanelBack=#000080' и т.д.; нет ключа - стандартный цвет)
procedure FarPaletteDefault(var APalette: TFarPalette);
procedure FarPaletteLoad(const AIniName: string; var APalette: TFarPalette);
procedure FarPaletteSave(const AIniName: string; const APalette: TFarPalette);
// Сведения об элементе палитры: ключ в editor.ini, группа, подпись,
// стандартный цвет, фон ли это, парный элемент (фон для цвета текста и
// наоборот - для образца)
function FarPalKey(AItem: TFarPalItem): string;
function FarPalGroup(AItem: TFarPalItem): string;
function FarPalCaption(AItem: TFarPalItem): string;
function FarPalDefault(AItem: TFarPalItem): TColor;
function FarPalIsBack(AItem: TFarPalItem): Boolean;
function FarPalPair(AItem: TFarPalItem): TFarPalItem;
// Фон панели текущей палитры (образцы в окне DlgFarColors)
function FarPanelBackColor: TColor;

implementation

{$IFDEF UNIX}
uses
  BaseUnix;
{$ENDIF}

{$R farfont.res}  // RCDATA FAR_TER_C18B - Terminus Bold 10x18, cp1251

const
  // Палитра FAR по умолчанию (TColor - $00BBGGRR)
  FarBlue = $800000;          // B_BLUE
  FarCyan = $808000;          // B_CYAN (тёмно-бирюзовый)
  FarLightCyan = $FFFF00;     // F_LIGHTCYAN
  FarYellow = $00FFFF;        // F_YELLOW
  FarWhite = $FFFFFF;         // F_WHITE
  FarBlack = $000000;
  FarLightGray = $C0C0C0;     // F_LIGHTGRAY
  FarDarkGray = $808080;      // F_DARKGRAY

  FarFontRes = 'FAR_TER_C18B';
  FarFontFile = 'ter-c18b.fnt';
  FarGaRoot = 2;                  // GA_ROOT
  FarFontFace = 'Terminus';
  FarFallbackFace = 'Lucida Console';
  FarCellHeight = 18;
  FarCellWidth = 10;

  FarIniSection = 'Far';
  FarUtf8Prefix = 'utf8:';

  FarFrPrivate = $10;              // FR_PRIVATE
  FarNoBestFit = $400;             // WC_NO_BEST_FIT_CHARS
  FarQualityNoAntialias = 3;       // NONANTIALIASED_QUALITY
  FarVkBackslash = $DC;            // VK_OEM_5: '\' над Enter
  FarVkBackslash2 = $E2;           // VK_OEM_102: '\' у левого Shift

  // Диалоги (палитра FAR: Dialog.*, WarnDialog.*)
  FarRed = $000080;                // B_RED
  FarDlgTitleCopy = 'Copy';
  FarDlgTitleMove = 'Rename/Move';

  // Операции с файлами: порция работы за тик таймера (мс) и через сколько
  // мс показывать окно хода (короткая операция - без окна)
  FarOpSliceMs = 60;
  FarOpShowMs = 300;

  // FindFirstChangeNotification: имена файлов и папок, атрибуты, размер,
  // время записи
  FarNotifyFilter = $01 or $02 or $04 or $08 or $10;
  FarWatchInterval = 250;          // мс, опрос сигналов
  FarWatchQuiet = 300;             // мс без новых сигналов - перечитать
  FarWatchMaxDelay = 2000;         // но не реже, чем раз в столько мс

  // Буква сортировки в левом верхнем углу панели (как в FAR 2): по
  // возрастанию - строчная, обратный порядок - прописная
  FarSortLetters = 'nxmsuca';
  FarHistoryMax = 50;
  // Ширина квадратика с цветом в меню цветов (клеток)
  FarSwatchCells = 4;
  FarHistorySection = 'FarHistory';
  FarCheckMark = WideChar($221A);  // отметка в меню (в Terminus cp1251 её
                                   // нет - рисует Lucida Console)
  FarSemFailCritical = 1;          // SEM_FAILCRITICALERRORS
  FarDriveRemovable = 2;
  FarDriveFixed = 3;
  FarDriveRemote = 4;
  FarDriveCdRom = 5;
  FarDriveRamDisk = 6;

  // Командная строка
  FarCpOem = 1;                    // CP_OEMCP: вывод консольных программ
  FarOutMaxLines = 2000;           // столько строк вывода держим
  FarCmdHistoryMax = 50;
  FarCmdHistorySection = 'FarCmdHistory';
  FarFindHistorySection = 'FarFindHistory';
  FarFindHistoryMax = 20;          // столько прежних масок / текстов
  FarDlgDropRows = 8;              // строк в списке поля
  FarVkLeftBracket = $DB;          // VK_OEM_4: '['
  FarVkRightBracket = $DD;         // VK_OEM_6: ']'
  FarSeErrNoAssoc = 31;            // SE_ERR_NOASSOC: нет программы для файла

  // Архивы: 7z.exe - в папке tools\7zip рядом с exe unIDE. Enter
  // раскрывает файлы с этими расширениями (остальные - Ctrl+PgDn): exe,
  // msi, docx, jar, chm и т.п. Enter запускает или открывает программой
  FarArcExts = ' 7z zip zipx rar arj cab lzh lha tar gz gzip tgz tpz bz2 ' +
    'bzip2 tbz2 tbz xz txz zst lzma z taz cpio rpm deb xar wim swm esd ' +
    'iso udf img vhd vhdx vmdk vdi qcow qcow2 dmg squashfs cramfs 001 r00 ' +
    'chm msi jar apk xpi war ear ';
  FarArcTempDir = 'unIDE_far';
  // Разделитель папок в путях на диске (внутри архива - всегда '\')
  FarSep = {$IFDEF UNIX}'/'{$ELSE}'\'{$ENDIF};
  // Пункт FTP в меню дисков (Data пункта)
  FarFtpMenuData = 'ftp:';
  // Окно Shift+F1: ширина подписей полей; форматы и уровни сжатия (-mx)
  FarDlgCaptionW = 11;
  // Архивы, которые 7-Zip умеет менять (a, d, rn)
  FarArcUpdExts = ' 7z zip tar wim ';
  FarArcAddExts: array[0..1] of string = ('.zip', '.7z');
  FarArcAddTypes: array[0..1] of string = ('zip', '7z');
  FarArcAddLevels: array[0..5] of Integer = (0, 1, 3, 5, 7, 9);
  FarMoveReplace = 1;      // MOVEFILE_REPLACE_EXISTING
  FarMoveCopyAllowed = 2;  // MOVEFILE_COPY_ALLOWED
  FarInvalidAttr = $FFFFFFFF;

  // Кейбар: подписи FAR (far\farlang.templ.m4) для того, что есть или
  // будет в unIDE FAR. Пустые - клавиша в unIDE FAR не используется.
  FarKeysNormal: array[0..11] of string = ('Help', 'UserMn', 'View', 'Edit',
    'Copy', 'RenMov', 'MkFold', 'Delete', 'ConfMn', 'Quit', '', 'Screen');
  FarKeysShift: array[0..11] of string = ('Add', '', '', 'Edit..', 'Copy',
    'Rename', '', 'Delete', 'Save', '', '', 'SelUp');
  FarKeysAlt: array[0..11] of string = ('Left', 'Right', '', '', '', '',
    'Find', '', '', '', '', 'FoldHs');
  FarKeysCtrl: array[0..11] of string = ('', '', 'Name', 'Extens', 'Write',
    'Size', 'Unsort', 'Creatn', 'Access', '', '', 'Sort');
  // Кейбар редактора (F4)
  // Кейбар справки (F1)
  FarHelpBarNormal: array[0..11] of string = ('Index', '', '', '', '', '',
    '', '', '', 'Quit', '', '');
  FarHelpBarAlt: array[0..11] of string = ('Prev', '', '', '', '', '', '',
    '', '', '', '', '');
  FarEdKeysNormal: array[0..11] of string = ('Help', 'Save', '', '', 'Wide', '',
    'Search', '', '', 'Quit', '', '');
  FarEdKeysShift: array[0..11] of string = ('', 'SaveAs', '', '', '', '',
    'Next', 'Encode', '', '', '', '');
  FarEdKeysAlt: array[0..11] of string = ('', '', '', '', '', '', '', 'Goto',
    '', '', '', '');

type
  TFarFindData = record
    dwFileAttributes: DWORD;
    ftCreationTime: TFileTime;
    ftLastAccessTime: TFileTime;
    ftLastWriteTime: TFileTime;
    nFileSizeHigh: DWORD;
    nFileSizeLow: DWORD;
    dwReserved0: DWORD;
    dwReserved1: DWORD;
    cFileName: array[0..MAX_PATH - 1] of WideChar;
    cAlternateFileName: array[0..13] of WideChar;
  end;

  TFarInt64Ptr = ^Int64;


// W-функции Windows - свои объявления, чтобы не зависеть от того, как они
// описаны в Windows.pas Delphi 7
function FarFindFirst(AFileName: PWideChar;
  var AFindData: TFarFindData): THandle; stdcall;
  external {$IFDEF UNIX}name 'unidewin_FindFirstFileW'{$ELSE}'kernel32.dll' name 'FindFirstFileW'{$ENDIF};
function FarFindNext(AFindHandle: THandle;
  var AFindData: TFarFindData): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_FindNextFileW'{$ELSE}'kernel32.dll' name 'FindNextFileW'{$ENDIF};
function FarGetAttributes(AFileName: PWideChar): DWORD; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetFileAttributesW'{$ELSE}'kernel32.dll' name 'GetFileAttributesW'{$ENDIF};
function FarDiskFree(ADir: PWideChar; AFreeAvail, ATotalBytes,
  ATotalFree: TFarInt64Ptr): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetDiskFreeSpaceExW'{$ELSE}'kernel32.dll' name 'GetDiskFreeSpaceExW'{$ENDIF};
function FarCompareStr(ALocale: LCID; AFlags: DWORD; AStr1: PWideChar;
  ALen1: Integer; AStr2: PWideChar; ALen2: Integer): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_CompareStringW'{$ELSE}'kernel32.dll' name 'CompareStringW'{$ENDIF};
function FarWideToMulti(ACodePage: UINT; AFlags: DWORD; AWide: PWideChar;
  AWideLen: Integer; AMulti: PAnsiChar; AMultiLen: Integer;
  ADefaultChar: PAnsiChar; var AUsedDefault: BOOL): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_WideCharToMultiByte'{$ELSE}'kernel32.dll' name 'WideCharToMultiByte'{$ENDIF};
function FarExtTextOut(ADC: HDC; AX, AY: Integer; AOptions: UINT;
  ARect: PRect; AStr: PWideChar; ACount: UINT; ADx: PInteger): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_ExtTextOutW'{$ELSE}'gdi32.dll' name 'ExtTextOutW'{$ENDIF};
function FarAddFontResourceEx(AFileName: PAnsiChar; AFlags: DWORD;
  AReserved: Pointer): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_AddFontResourceExA'{$ELSE}'gdi32.dll' name 'AddFontResourceExA'{$ENDIF};
function FarMultiToWide(ACodePage: UINT; AFlags: DWORD; AMulti: PAnsiChar;
  AMultiLen: Integer; AWide: PWideChar; AWideLen: Integer): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_MultiByteToWideChar'{$ELSE}'kernel32.dll' name 'MultiByteToWideChar'{$ENDIF};
function FarCreateDir(APath: PWideChar; ASecurity: Pointer): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_CreateDirectoryW'{$ELSE}'kernel32.dll' name 'CreateDirectoryW'{$ENDIF};
function FarMessageBox(AWnd: HWND; AText, ACaption: PWideChar;
  AType: UINT): Integer; stdcall; external {$IFDEF UNIX}name 'unidewin_MessageBoxW'{$ELSE}'user32.dll' name 'MessageBoxW'{$ENDIF};
function FarGetAncestor(AWnd: HWND; AFlags: UINT): HWND; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetAncestor'{$ELSE}'user32.dll' name 'GetAncestor'{$ENDIF};
// Указатели, а не const: так одинаково в Delphi 7 и Free Pascal
function FarCompareFileTime(AFirst, ASecond: PFileTime): Longint; stdcall;
  external {$IFDEF UNIX}name 'unidewin_CompareFileTime'{$ELSE}'kernel32.dll' name 'CompareFileTime'{$ENDIF};

// Панель Information (Ctrl+L): память, имя компьютера и пользователя.
// MEMORYSTATUSEX - своя запись: в Windows.pas Delphi 7 её нет
type
  TFarMemoryStatusEx = record
    dwLength: DWORD;
    dwMemoryLoad: DWORD;
    ullTotalPhys: Int64;
    ullAvailPhys: Int64;
    ullTotalPageFile: Int64;
    ullAvailPageFile: Int64;
    ullTotalVirtual: Int64;
    ullAvailVirtual: Int64;
    ullAvailExtendedVirtual: Int64;
  end;

function FarMemoryStatus(var AStatus: TFarMemoryStatusEx): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GlobalMemoryStatusEx'{$ELSE}'kernel32.dll' name 'GlobalMemoryStatusEx'{$ENDIF};
function FarGetComputerName(ABuffer: PWideChar; var ASize: DWORD): BOOL;
  stdcall; external {$IFDEF UNIX}name 'unidewin_GetComputerNameW'{$ELSE}'kernel32.dll' name 'GetComputerNameW'{$ENDIF};
function FarGetUserName(ABuffer: PWideChar; var ASize: DWORD): BOOL;
  stdcall; external {$IFDEF UNIX}name 'unidewin_GetUserNameW'{$ELSE}'advapi32.dll' name 'GetUserNameW'{$ENDIF};

// Сравнение времён файлов (-1, 0, 1); параметры - копии, их адреса - для
// CompareFileTime
function FarFileTimeCmp(ATimeA, ATimeB: TFileTime): Integer;
begin
  Result := FarCompareFileTime(@ATimeA, @ATimeB);
end;

function FarFindFirstChange(APath: PWideChar; AWatchSubtree: BOOL;
  AFilter: DWORD): THandle; stdcall;
  external {$IFDEF UNIX}name 'unidewin_FindFirstChangeNotificationW'{$ELSE}'kernel32.dll' name 'FindFirstChangeNotificationW'{$ENDIF};
function FarFindNextChange(AHandle: THandle): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_FindNextChangeNotification'{$ELSE}'kernel32.dll' name 'FindNextChangeNotification'{$ENDIF};
function FarFindCloseChange(AHandle: THandle): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_FindCloseChangeNotification'{$ELSE}'kernel32.dll' name 'FindCloseChangeNotification'{$ENDIF};
function FarGetDriveType(ARoot: PWideChar): UINT; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetDriveTypeW'{$ELSE}'kernel32.dll' name 'GetDriveTypeW'{$ENDIF};
function FarGetVolumeInfo(ARoot, AVolumeName: PWideChar; AVolumeNameSize: DWORD;
  ASerial, AMaxComponent, AFsFlags: Pointer; AFsName: PWideChar;
  AFsNameSize: DWORD): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetVolumeInformationW'{$ELSE}'kernel32.dll' name 'GetVolumeInformationW'{$ENDIF};
function FarSetErrorMode(AMode: UINT): UINT; stdcall;
  external {$IFDEF UNIX}name 'unidewin_SetErrorMode'{$ELSE}'kernel32.dll' name 'SetErrorMode'{$ENDIF};
function FarGetShortPath(ALongPath, AShortPath: PWideChar;
  ABufferLen: DWORD): DWORD; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetShortPathNameW'{$ELSE}'kernel32.dll' name 'GetShortPathNameW'{$ENDIF};
// Командная строка
function FarGetEnvVar(AName, ABuffer: PWideChar; ASize: DWORD): DWORD;
  stdcall; external {$IFDEF UNIX}name 'unidewin_GetEnvironmentVariableW'{$ELSE}'kernel32.dll' name 'GetEnvironmentVariableW'{$ENDIF};
function FarGetFullPath(AFileName: PWideChar; ABufferLen: DWORD;
  ABuffer: PWideChar; AFilePart: Pointer): DWORD; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetFullPathNameW'{$ELSE}'kernel32.dll' name 'GetFullPathNameW'{$ENDIF};
function FarGetTempPath(ABufferLen: DWORD; ABuffer: PWideChar): DWORD;
  stdcall; external {$IFDEF UNIX}name 'unidewin_GetTempPathW'{$ELSE}'kernel32.dll' name 'GetTempPathW'{$ENDIF};
function FarShellExecute(AWnd: HWND; AOperation, AFile, AParameters,
  ADirectory: PWideChar; AShowCmd: Integer): THandle; stdcall;
  external {$IFDEF UNIX}name 'unidewin_ShellExecuteW'{$ELSE}'shell32.dll' name 'ShellExecuteW'{$ENDIF};
function FarCreateFile(AFileName: PWideChar; AAccess, AShare: DWORD;
  ASecurity: Pointer; ADisposition, AFlags: DWORD;
  ATemplate: THandle): THandle; stdcall;
  external {$IFDEF UNIX}name 'unidewin_CreateFileW'{$ELSE}'kernel32.dll' name 'CreateFileW'{$ENDIF};
function FarMoveFileEx(AExisting, ANew: PWideChar; AFlags: DWORD): BOOL;
  stdcall; external {$IFDEF UNIX}name 'unidewin_MoveFileExW'{$ELSE}'kernel32.dll' name 'MoveFileExW'{$ENDIF};
function FarDeleteFile(AFileName: PWideChar): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_DeleteFileW'{$ELSE}'kernel32.dll' name 'DeleteFileW'{$ENDIF};

var
  FarFontTried: Boolean = False;

// ---------------------------------------------------------------------------
//  Вспомогательные функции
// ---------------------------------------------------------------------------

// Шрифт Terminus - один раз за запуск: файл рядом с exe или из ресурса
// через временную папку. Подключается только для этой программы.
procedure FarRegisterFont;
var
  FontPath: string;
  TempDir: array[0..MAX_PATH] of Char;
  ResStream: TResourceStream;
  FileStream: TFileStream;
  NeedWrite: Boolean;
begin
  if FarFontTried then
    Exit;
  FarFontTried := True;

  FontPath := ExtractFilePath(ParamStr(0)) + FarFontFile;
  if not FileExists(FontPath) then
  begin
    FontPath := '';
    if FindResource(HInstance, FarFontRes, RT_RCDATA) = 0 then
      Exit;
    if GetTempPath(SizeOf(TempDir), TempDir) = 0 then
      Exit;
    FontPath := IncludeTrailingPathDelimiter(TempDir) + 'unIDE_' + FarFontFile;
    ResStream := TResourceStream.Create(HInstance, FarFontRes, RT_RCDATA);
    try
      // Файл того же размера уже есть - не переписываем: его может держать
      // другой запущенный unIDE
      NeedWrite := True;
      if FileExists(FontPath) then
      begin
        try
          FileStream := TFileStream.Create(FontPath,
            fmOpenRead or fmShareDenyNone);
          try
            NeedWrite := FileStream.Size <> ResStream.Size;
          finally
            FileStream.Free;
          end;
        except
          NeedWrite := True;
        end;
      end;
      if NeedWrite then
      try
        FileStream := TFileStream.Create(FontPath, fmCreate);
        try
          FileStream.CopyFrom(ResStream, 0);
        finally
          FileStream.Free;
        end;
      except
        Exit;
      end;
    finally
      ResStream.Free;
    end;
  end;
  FarAddFontResourceEx(PAnsiChar(FontPath), FarFrPrivate, nil);
end;

function FarCompareNames(const ANameA, ANameB: WideString): Integer;
begin
  Result := FarCompareStr(LOCALE_USER_DEFAULT, NORM_IGNORECASE,
    PWideChar(ANameA), Length(ANameA), PWideChar(ANameB), Length(ANameB)) - 2;
end;

function FarDirExists(const APath: WideString): Boolean;
var
  Attr: DWORD;
begin
  Attr := FarGetAttributes(PWideChar(APath));
  Result := (Attr <> FarInvalidAttr) and
            (Attr and FILE_ATTRIBUTE_DIRECTORY <> 0);
end;

function FarFileExists(const APath: WideString): Boolean;
var
  Attr: DWORD;
begin
  Attr := FarGetAttributes(PWideChar(APath));
  Result := (Attr <> FarInvalidAttr) and
            (Attr and FILE_ATTRIBUTE_DIRECTORY = 0);
end;

function FarWithSlash(const APath: WideString): WideString;
begin
  Result := APath;
  if (Result <> '') and (Result[Length(Result)] <> FarSep) then
    Result := Result + FarSep;
end;

// Удалить папку ADir (с '\' в конце или без) со всем содержимым, без
// окон и сообщений; для временных папок архивов (FarFileOp)
procedure FarDeleteTree(const ADir: WideString);
begin
  FarOpDeleteTree(ADir);
end;

// 1234567 -> '1 234 567'
function FarGroupDigits(AValue: Int64): string;
var
  Digits: string;
  Position: Integer;
begin
  Digits := IntToStr(AValue);
  Result := '';
  Position := Length(Digits);
  while Position > 3 do
  begin
    Result := ' ' + Copy(Digits, Position - 2, 3) + Result;
    Dec(Position, 3);
  end;
  Result := Copy(Digits, 1, Position) + Result;
end;

function FarFileDate(const ATime: TFileTime): string;
var
  LocalTime: TFileTime;
  SysTime: Windows.TSystemTime;
begin
  Result := '';
  if not FileTimeToLocalFileTime(ATime, LocalTime) then
    Exit;
  if not FileTimeToSystemTime(LocalTime, SysTime) then
    Exit;
  Result := Format('%.2d.%.2d.%.2d %.2d:%.2d', [SysTime.wDay, SysTime.wMonth,
    SysTime.wYear mod 100, SysTime.wHour, SysTime.wMinute]);
end;

// Имя в колонку шириной AWidth: длинное - обрезается, последняя клетка '}'
// (так в FAR)
function FarFitName(const AName: WideString; AWidth: Integer): WideString;
begin
  if AWidth <= 0 then
    Result := ''
  else if Length(AName) <= AWidth then
    Result := AName
  else
    Result := Copy(AName, 1, AWidth - 1) + '}';
end;

// Путь в заголовок шириной AWidth: длинный - '...' и конец пути
function FarFitPath(const APath: WideString; AWidth: Integer): WideString;
begin
  if AWidth <= 3 then
    Result := ''
  else if Length(APath) <= AWidth then
    Result := APath
  else
    Result := '...' + Copy(APath, Length(APath) - AWidth + 4, AWidth - 3);
end;

// Папка выше: 'D:\a\b\' -> 'D:\a\', AChildName = 'b'. У корня ('D:\',
// '\\server\share\') - ''.
// 'D:\a\' -> 'D:\a' (корень 'D:\' - как есть) - для сообщений
function FarStripSlash(const APath: WideString): WideString;
begin
  Result := APath;
  if (Length(Result) > {$IFDEF UNIX}1{$ELSE}3{$ENDIF}) and
     (Result[Length(Result)] = FarSep) then
    SetLength(Result, Length(Result) - 1);
end;

function FarParentOf(const APath: WideString;
  var AChildName: WideString): WideString;
var
  Trimmed: WideString;
  SlashPos, SlashCount, CharIndex: Integer;
begin
  Result := '';
  AChildName := '';
  Trimmed := APath;
  if (Trimmed <> '') and (Trimmed[Length(Trimmed)] = FarSep) then
    SetLength(Trimmed, Length(Trimmed) - 1);
  SlashPos := Length(Trimmed);
  while (SlashPos > 0) and (Trimmed[SlashPos] <> FarSep) do
    Dec(SlashPos);
{$IFDEF UNIX}
  if SlashPos < 1 then
    Exit;  // '/' - корень
{$ELSE}
  if SlashPos < 3 then
    Exit;  // 'D:' - корень
  if Copy(Trimmed, 1, 2) = '\\' then
  begin
    // \\server\share - корень: выше него не идём
    SlashCount := 0;
    for CharIndex := 1 to Length(Trimmed) do
      if Trimmed[CharIndex] = '\' then
        Inc(SlashCount);
    if SlashCount <= 3 then
      Exit;
  end;
{$ENDIF}
  AChildName := Copy(Trimmed, SlashPos + 1, MaxInt);
  Result := Copy(Trimmed, 1, SlashPos);
end;

// Корень пути: 'D:\', '\\server\share\'
function FarRootOf(const APath: WideString): WideString;
var
  ChildName, Upper: WideString;
begin
  Result := FarWithSlash(APath);
  Upper := FarParentOf(Result, ChildName);
  while Upper <> '' do
  begin
    Result := Upper;
    Upper := FarParentOf(Result, ChildName);
  end;
end;

function FarTrimW(const AText: WideString): WideString;
var
  FirstPos, LastPos: Integer;
begin
  FirstPos := 1;
  LastPos := Length(AText);
  while (FirstPos <= LastPos) and (AText[FirstPos] <= ' ') do
    Inc(FirstPos);
  while (LastPos >= FirstPos) and (AText[LastPos] <= ' ') do
    Dec(LastPos);
  Result := Copy(AText, FirstPos, LastPos - FirstPos + 1);
end;

{$IFDEF UNIX}
// Linux: файл можно выполнить (право x у текущего пользователя)
function FarIsExecutable(const APath: WideString): Boolean;
begin
  Result := FarFileExists(APath) and
    (BaseUnix.FpAccess(PChar(UTF8Encode(APath)), X_OK) = 0);
end;

// Linux: строка в одинарных кавычках для sh ('a b' -> 'a b', it's ->
// 'it'\''s')
function FarShellQuote(const AText: WideString): WideString;
var
  CharIndex: Integer;
begin
  Result := '''';
  for CharIndex := 1 to Length(AText) do
    if AText[CharIndex] = '''' then
      Result := Result + '''\'''''
    else
      Result := Result + AText[CharIndex];
  Result := Result + '''';
end;
{$ENDIF}

// Аргумент командной строки 7-Zip и т.п.: Windows - в двойных кавычках;
// Linux - в одинарных для sh (StartProcess: /bin/sh -c)
function FarArg(const AText: WideString): WideString;
begin
{$IFDEF UNIX}
  Result := FarShellQuote(AText);
{$ELSE}
  Result := WideString('"') + AText + WideString('"');
{$ENDIF}
end;

// Путь внутри архива ('a\b', всегда '\') -> путь на диске (Linux: 'a/b')
function FarArcToDisk(const AArcPath: WideString): WideString;
{$IFDEF UNIX}
var
  CharIndex: Integer;
{$ENDIF}
begin
  Result := AArcPath;
{$IFDEF UNIX}
  for CharIndex := 1 to Length(Result) do
    if Result[CharIndex] = '\' then
      Result[CharIndex] := '/';
{$ENDIF}
end;

// Имя для вставки в строку: с пробелом - в кавычках
function FarQuoteName(const AName: WideString): WideString;
var
  CharIndex: Integer;
begin
  Result := AName;
  for CharIndex := 1 to Length(AName) do
    if AName[CharIndex] = ' ' then
    begin
      Result := WideString('"') + AName + WideString('"');
      Exit;
    end;
end;

{$IFNDEF UNIX}
// exe - оконная программа (заголовок PE: Subsystem = 2, Windows GUI)?
// Консольная, не PE или не прочитать - False
function FarExeIsGui(const AFileName: WideString): Boolean;
const
  SubsystemGui = 2;
  // Subsystem - со смещения 68 в необязательном заголовке (PE32 и PE32+)
  SubsystemOffset = 4 + 20 + 68;
var
  FileHandle: THandle;
  Header: array[0..63] of Byte;
  PeHeader: array[0..SubsystemOffset + 1] of Byte;
  ReadCount: DWORD;
  PeOffset: LongInt;
begin
  Result := False;
  FileHandle := FarCreateFile(PWideChar(AFileName), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);
  if FileHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    ReadCount := 0;
    if not ReadFile(FileHandle, Header[0], SizeOf(Header), ReadCount, nil) or
       (ReadCount <> SizeOf(Header)) or (Header[0] <> Ord('M')) or
       (Header[1] <> Ord('Z')) then
      Exit;
    // e_lfanew - смещение заголовка PE
    Move(Header[$3C], PeOffset, SizeOf(PeOffset));
    if (PeOffset <= 0) or (PeOffset > 64 * 1024 * 1024) then
      Exit;
    if SetFilePointer(FileHandle, PeOffset, nil, FILE_BEGIN) = $FFFFFFFF then
      Exit;
    ReadCount := 0;
    if not ReadFile(FileHandle, PeHeader[0], SizeOf(PeHeader), ReadCount,
       nil) or (ReadCount <> SizeOf(PeHeader)) then
      Exit;
    if (PeHeader[0] <> Ord('P')) or (PeHeader[1] <> Ord('E')) or
       (PeHeader[2] <> 0) or (PeHeader[3] <> 0) then
      Exit;
    Result := (PeHeader[SubsystemOffset] or
      (PeHeader[SubsystemOffset + 1] shl 8)) = SubsystemGui;
  finally
    CloseHandle(FileHandle);
  end;
end;
{$ENDIF}

// Текст в буфер обмена (CF_UNICODETEXT; CF_TEXT Windows сделает сама)
function FarCopyToClipboard(AOwnerWnd: HWND; const AText: WideString): Boolean;
var
  MemHandle: HGLOBAL;
  MemData: PWideChar;
  ByteLen: Integer;
begin
  Result := False;
  ByteLen := (Length(AText) + 1) * SizeOf(WideChar);
  MemHandle := GlobalAlloc(GMEM_MOVEABLE or GMEM_DDESHARE, ByteLen);
  if MemHandle = 0 then
    Exit;
  MemData := GlobalLock(MemHandle);
  if MemData = nil then
  begin
    GlobalFree(MemHandle);
    Exit;
  end;
  if AText <> '' then
    Move(AText[1], MemData^, ByteLen - SizeOf(WideChar));
  MemData[Length(AText)] := #0;
  GlobalUnlock(MemHandle);
  // Память после SetClipboardData - буфера обмена. Окно-владелец нужно:
  // при OpenClipboard(0) SetClipboardData может не сработать
  if OpenClipboard(AOwnerWnd) then
  begin
    EmptyClipboard;
    Result := SetClipboardData(CF_UNICODETEXT, MemHandle) <> 0;
    CloseClipboard;
  end;
  if not Result then
    GlobalFree(MemHandle);
end;

// В буфере обмена есть текст
function FarClipboardHasText: Boolean;
begin
  Result := IsClipboardFormatAvailable(CF_UNICODETEXT) or
    IsClipboardFormatAvailable(CF_TEXT);
end;

function FarSameName(const ANameA, ANameB: WideString): Boolean;
begin
  Result := FarCompareNames(ANameA, ANameB) = 0;
end;

// Путь из диалога: полный - как есть, '\...' - от корня диска панели,
// остальное - от папки панели ABase
function FarFullPath(const ABase, ATarget: WideString): WideString;
begin
{$IFDEF UNIX}
  // '/...' - полный путь, '~/...' - от домашней папки
  if (ATarget <> '') and (ATarget[1] = '/') then
    Result := ATarget
  else if (ATarget = '~') or (Copy(ATarget, 1, 2) = '~/') then
    Result := WideString(UTF8Decode(GetEnvironmentVariable('HOME'))) +
      Copy(ATarget, 2, MaxInt)
  else
    Result := ABase + ATarget;
{$ELSE}
  if (Length(ATarget) >= 2) and (ATarget[2] = ':') then
    Result := ATarget
  else if Copy(ATarget, 1, 2) = '\\' then
    Result := ATarget
  else if (ATarget <> '') and (ATarget[1] = '\') then
    Result := Copy(FarRootOf(ABase), 1, Length(FarRootOf(ABase)) - 1) +
      ATarget
  else
    Result := ABase + ATarget;
{$ENDIF}
end;

// 'D:\a\b.txt' -> ADir = 'D:\a\', AName = 'b.txt'
procedure FarSplitPath(const APath: WideString; var ADir, AName: WideString);
var
  SlashPos: Integer;
begin
  SlashPos := Length(APath);
  while (SlashPos > 0) and (APath[SlashPos] <> FarSep) do
    Dec(SlashPos);
  ADir := Copy(APath, 1, SlashPos);
  AName := Copy(APath, SlashPos + 1, MaxInt);
end;

// Номер диска пути: 'D:\...' - 3 (A = 0); не диск - -1
function FarDriveIndex(const APath: WideString): Integer;
var
  Code: Integer;
begin
  Result := -1;
  if (Length(APath) < 2) or (APath[2] <> ':') then
    Exit;
  Code := Ord(APath[1]);
  if (Code >= Ord('a')) and (Code <= Ord('z')) then
    Dec(Code, 32);
  if (Code >= Ord('A')) and (Code <= Ord('Z')) then
    Result := Code - Ord('A');
end;

// Папка со всеми недостающими папками выше
function FarForceDirs(const APath: WideString): Boolean;
var
  DirPath, Upper, ChildName: WideString;
begin
  DirPath := APath;
  DirPath := FarStripSlash(DirPath);
  if FarDirExists(DirPath) then
  begin
    Result := True;
    Exit;
  end;
  Upper := FarParentOf(FarWithSlash(DirPath), ChildName);
  if (Upper <> '') and not FarDirExists(Upper) then
    if not FarForceDirs(Upper) then
    begin
      Result := False;
      Exit;
    end;
  Result := FarCreateDir(PWideChar(DirPath), nil) or
            (GetLastError = ERROR_ALREADY_EXISTS);
end;

// Путь в ini: в кодировке Windows, если она вмещает все символы, иначе
// 'utf8:' и UTF-8
// Текст в кодировке Windows без замен; False - есть символы вне неё
function FarWideToAnsi(const AText: WideString; var AResult: string): Boolean;
var
  UsedDefault: BOOL;
  Buffer: string;
  Written: Integer;
begin
  Result := False;
  AResult := '';
  if AText = '' then
  begin
    Result := True;
    Exit;
  end;
  SetLength(Buffer, Length(AText) * 2 + 1);
  UsedDefault := False;
  Written := FarWideToMulti(CP_ACP, FarNoBestFit, PWideChar(AText),
    Length(AText), PAnsiChar(Buffer), Length(Buffer), nil, UsedDefault);
  if (Written > 0) and not UsedDefault then
  begin
    AResult := Copy(Buffer, 1, Written);
    Result := True;
  end;
end;

function FarToAnsiPath(const APath: WideString): string;
var
  ShortBuffer: array[0..MAX_PATH] of WideChar;
  ShortLen: DWORD;
  ShortPath: WideString;
begin
  Result := '';
  if APath = '' then
    Exit;
  if FarWideToAnsi(APath, Result) then
    Exit;
  ShortLen := FarGetShortPath(PWideChar(APath), ShortBuffer, MAX_PATH + 1);
  if (ShortLen = 0) or (ShortLen > MAX_PATH) then
  begin
    Result := '';
    Exit;
  end;
  ShortPath := PWideChar(@ShortBuffer[0]);
  if not FarWideToAnsi(ShortPath, Result) then
    Result := '';
end;

// ---------------------------------------------------------------------------
//  Раскраска файлов
// ---------------------------------------------------------------------------

const
  FarColorsSection = 'FarColors';

// #RRGGBB <-> TColor ($00BBGGRR)
function FarColorToText(AColor: TColor): string;
var
  RgbValue: Longint;
begin
  if AColor = clNone then
  begin
    Result := '-';
    Exit;
  end;
  RgbValue := ColorToRGB(AColor);
  Result := '#' + IntToHex(GetRValue(RgbValue), 2) +
    IntToHex(GetGValue(RgbValue), 2) + IntToHex(GetBValue(RgbValue), 2);
end;

function FarTextToColor(const AText: string; ADefault: TColor): TColor;
var
  Text: string;
  Value: Integer;
begin
  Result := ADefault;
  Text := Trim(AText);
  if Text = '-' then
  begin
    Result := clNone;
    Exit;
  end;
  if (Length(Text) <> 7) or (Text[1] <> '#') then
    Exit;
  Value := StrToIntDef('$' + Copy(Text, 2, 6), -1);
  if Value < 0 then
    Exit;
  Result := RGB((Value shr 16) and $FF, (Value shr 8) and $FF, Value and $FF);
end;

function FarNormalizeExt(const AText: string): string;
var
  CharIndex: Integer;
begin
  Result := LowerCase(Trim(AText));
  if Copy(Result, 1, 2) = '*.' then
    Delete(Result, 1, 2);
  while (Result <> '') and (Result[1] = '.') do
    Delete(Result, 1, 1);
  for CharIndex := 1 to Length(Result) do
    if Result[CharIndex] in ['\', '/', ':', '*', '?', '"', '<', '>', '|',
       ' ', ',', '=', '[', ']', ';'] then
    begin
      Result := '';
      Exit;
    end;
end;

procedure FarCopyRules(const ASource: TFarColorRules;
  var ADest: TFarColorRules);
var
  RuleIndex: Integer;
begin
  SetLength(ADest, Length(ASource));
  for RuleIndex := 0 to High(ASource) do
    ADest[RuleIndex] := ASource[RuleIndex];
end;

// ---------------------------------------------------------------------------
//  Палитра окна FAR (F9 - Options - Colors)
// ---------------------------------------------------------------------------

const
  FarPaletteSection = 'FarPalette';
  // Недоступные пункты меню: в палитре FAR - тёмно-серый, на бирюзовом
  // фоне его не видно; по умолчанию - чёрный
  FarMenuDisabledColor = $000000;

  FarPalKeys: array[TFarPalItem] of string = (
    'PanelBack', 'PanelText', 'PanelDir', 'PanelSelected', 'PanelHeader',
    'PanelFrame', 'PanelCursorBack', 'PanelCursorText',
    'MenuBack', 'MenuText', 'MenuHotkey', 'MenuDisabled', 'MenuFrame',
    'MenuCursorBack',
    'DialogBack', 'DialogText', 'DialogFocusBack', 'DialogFocusText',
    'DialogEditBack', 'DialogEditText', 'DialogSelBack', 'DialogSelText',
    'WarnBack', 'WarnText', 'WarnFocusBack', 'WarnFocusText',
    'KeyNum', 'KeyNumBack', 'KeyText', 'KeyBack',
    'CmdBack', 'CmdPrompt', 'CmdText', 'OutText',
    'EditBack', 'EditText', 'EditTitleBack', 'EditTitleText', 'EditSelBack',
    'EditSelText',
    'TabBarBack', 'TabBack', 'TabText', 'TabCurrentText', 'TabSelBack',
    'TabSelText', 'TabFrame');

  FarPalGroups: array[TFarPalItem] of string = (
    'Панели', 'Панели', 'Панели', 'Панели', 'Панели',
    'Панели', 'Панели', 'Панели',
    'Меню', 'Меню', 'Меню', 'Меню', 'Меню',
    'Меню',
    'Диалоги', 'Диалоги', 'Диалоги', 'Диалоги',
    'Диалоги', 'Диалоги', 'Диалоги', 'Диалоги',
    'Предупреждения', 'Предупреждения', 'Предупреждения', 'Предупреждения',
    'Кейбар', 'Кейбар', 'Кейбар', 'Кейбар',
    'Командная строка', 'Командная строка', 'Командная строка',
    'Командная строка',
    'Редактор', 'Редактор', 'Редактор', 'Редактор', 'Редактор', 'Редактор',
    'Вкладки', 'Вкладки', 'Вкладки', 'Вкладки', 'Вкладки', 'Вкладки',
    'Вкладки');

  FarPalCaptions: array[TFarPalItem] of string = (
    'Фон панели',
    'Файлы, строка о файле, итоги',
    'Папки',
    'Выделенные файлы',
    'Заголовки колонок',
    'Рамка',
    'Курсор, заголовок активной панели: фон',
    'Курсор, заголовок активной панели: текст',
    'Фон меню',
    'Пункты',
    'Буква-клавиша, стрелки прокрутки',
    'Недоступные пункты, сведения',
    'Рамка и заголовок',
    'Курсор: фон',
    'Фон окна',
    'Текст и рамка',
    'Кнопка с фокусом, курсор списка: фон',
    'Кнопка с фокусом, курсор списка: текст',
    'Поле ввода: фон',
    'Поле ввода: текст, каретка',
    'Выделенный текст, флажок с фокусом: фон',
    'Выделенный текст, флажок с фокусом: текст',
    'Фон окна',
    'Текст и рамка',
    'Кнопка с фокусом: фон',
    'Кнопка с фокусом: текст',
    'Номер клавиши',
    'Номер клавиши: фон',
    'Подпись клавиши',
    'Подпись клавиши: фон',
    'Фон (и вывод команд)',
    'Путь (приглашение), каретка',
    'Текст команды',
    'Вывод команд',
    'Фон текста (нет - из схемы)',
    'Текст (нет - из схемы)',
    'Строка заголовка: фон',
    'Строка заголовка: текст',
    'Выделенный текст: фон',
    'Выделенный текст: текст',
    'Фон полосы вкладок',
    'Вкладка: фон',
    'Вкладка: текст',
    'Вкладка активной панели: текст',
    'Вкладка под мышью / курсором: фон',
    'Вкладка под мышью / курсором: текст',
    'Рамка вкладки');

  FarPalDefaults: array[TFarPalItem] of TColor = (
    FarBlue, FarLightCyan, FarWhite, FarYellow, FarYellow,
    FarLightCyan, FarCyan, FarBlack,
    FarCyan, FarWhite, FarYellow, FarMenuDisabledColor, FarWhite,
    FarBlack,
    FarLightGray, FarBlack, FarCyan, FarBlack,
    FarCyan, FarBlack, FarBlack, FarWhite,
    FarRed, FarWhite, FarLightGray, FarBlack,
    FarLightGray, FarBlack, FarBlack, FarCyan,
    FarBlack, FarLightGray, FarWhite, FarLightGray,
    clNone, clNone, FarCyan, FarBlack, FarCyan, FarBlack,
    FarBlack, FarBlue, FarLightCyan, FarYellow, FarCyan, FarBlack,
    FarLightCyan);

  FarPalBacks: array[TFarPalItem] of Boolean = (
    True, False, False, False, False,
    False, True, False,
    True, False, False, False, False,
    True,
    True, False, True, False,
    True, False, True, False,
    True, False, True, False,
    False, True, False, True,
    True, False, False, False,
    True, False, True, False, True, False,
    True, True, False, False, True, False, False);

  FarPalPairs: array[TFarPalItem] of TFarPalItem = (
    fpPanelText, fpPanelBack, fpPanelBack, fpPanelBack, fpPanelBack,
    fpPanelBack, fpPanelCursorText, fpPanelCursorBack,
    fpMenuText, fpMenuBack, fpMenuBack, fpMenuBack, fpMenuBack,
    fpMenuText,
    fpDlgText, fpDlgBack, fpDlgFocusText, fpDlgFocusBack,
    fpDlgEditText, fpDlgEditBack, fpDlgSelText, fpDlgSelBack,
    fpWarnText, fpWarnBack, fpWarnFocusText, fpWarnFocusBack,
    fpKeyNumBack, fpKeyNum, fpKeyBack, fpKeyText,
    fpCmdText, fpCmdBack, fpCmdBack, fpCmdBack,
    fpEditText, fpEditBack, fpEditTitleText, fpEditTitleBack, fpEditSelText,
    fpEditSelBack,
    fpTabText, fpTabText, fpTabBack, fpTabBack, fpTabSelText, fpTabSelBack,
    fpTabBarBack);

var
  FarCurPanelBack: TColor = FarBlue;

function FarPalKey(AItem: TFarPalItem): string;
begin
  Result := FarPalKeys[AItem];
end;

function FarPalGroup(AItem: TFarPalItem): string;
begin
  Result := FarPalGroups[AItem];
end;

function FarPalCaption(AItem: TFarPalItem): string;
begin
  Result := FarPalCaptions[AItem];
end;

function FarPalDefault(AItem: TFarPalItem): TColor;
begin
  Result := FarPalDefaults[AItem];
end;

function FarPalIsBack(AItem: TFarPalItem): Boolean;
begin
  Result := FarPalBacks[AItem];
end;

function FarPalPair(AItem: TFarPalItem): TFarPalItem;
begin
  Result := FarPalPairs[AItem];
end;

function FarPanelBackColor: TColor;
begin
  Result := FarCurPanelBack;
end;

const
  // 16 цветов консоли (TColor - $00BBGGRR) в порядке номеров консоли:
  // свои цвета окна выбора цвета по умолчанию, цвета fgindex / bgindex
  // в .farconfig
  FarConColors: array[0..15] of TColor = (
    $000000, $800000, $008000, $808000, $000080, $800080, $008080, $C0C0C0,
    $808080, $FF0000, $00FF00, $FFFF00, $0000FF, $FF00FF, $00FFFF, $FFFFFF);
  // Поля окна правила раскраски (FPickFocus)
  pfExt = 0;
  pfFore = 1;
  pfBack = 2;
  pfPanel = 3;
  pfBtn = 4;                 // pfBtn + номер кнопки (OK, Cancel)

  // Темы (F9 - Options - Themes): 0 - Classic (FarPalDefaults), дальше -
  // палитры по темам FarDark 2026 и FarLight 2026 из github.com/diakin/
  // theming-far (ключи .farconfig -> элементы палитры - FarThemeKeys).
  // Курсор панели (и меню у светлой) - заметнее, чем в оригинале: там он
  // почти цвета фона. Цвета текста и фона редактора - из схемы (clNone)
  FarThemeCount = 3;
  FarThemeNames: array[0..FarThemeCount - 1] of string = ('Classic',
    'FarDark 2026', 'FarLight 2026');
  FarThemePalettes: array[1..2] of TFarPalette = (
    // FarDark 2026
    (
      $001F1F1F, $00CCCCCC, $00FFC14F, $008484FF, $00FFC14F,
      $006E6E6E, $00714709, $00CCCCCC, $001F1F1F, $00CCCCCC,
      $00FFC14F, $006E6E6E, $00CCCCCC, $00714709, $00252525,
      $00CCCCCC, $00D47800, $00FFFFFF, $001F1F1F, $00CCCCCC,
      $00784F26, $00CCCCCC, $001F1F6F, $00FFFFFF, $00CCCCCC,
      $001F1F6F, $006E6E6E, $00252525, $00CCCCCC, $00252525,
      $001F1F1F, $00FFC14F, $00CCCCCC, $00CCCCCC, clNone,
      clNone, $00D47800, $00FFFFFF, $00784F26, $00CCCCCC,
      $00181818, $00252525, $00CCCCCC, $00FFC14F, $00714709, $00FFFFFF,
      $006E6E6E),
    // FarLight 2026
    (
      $00FFFFFF, $003B3B3B, $00B85F00, $000D26A1, $00B85F00,
      $00B0B0B0, $00F7E4CC, $003B3B3B, $00FFFFFF, $003B3B3B,
      $00B85F00, $00A0A0A0, $003B3B3B, $00F7E4CC, $00F8F8F8,
      $003B3B3B, $00B85F00, $00FFFFFF, $00FFFFFF, $003B3B3B,
      $00FFD6AD, $003B3B3B, $000D26A1, $00FFFFFF, $00FFFFFF,
      $000D26A1, $007E7E7E, $00F8F8F8, $003B3B3B, $00F8F8F8,
      $00FFFFFF, $00B85F00, $003B3B3B, $003B3B3B, clNone,
      clNone, $00B85F00, $00FFFFFF, $00FFD6AD, $003B3B3B,
      $00EEEEEE, $00FFFFFF, $003B3B3B, $00B85F00, $00F7E4CC, $003B3B3B,
      $00B0B0B0));
  FarThemeKeys: array[TFarPalItem] of string = (
    'Panel.Text', 'Panel.Text', 'Panel.Text.Highlight',
    'Panel.Text.Selected', 'Panel.Title.Column', 'Panel.Box',
    'Panel.Cursor', 'Panel.Cursor', 'Menu.Text',
    'Menu.Text', 'Menu.Highlight', 'Menu.Text.Disabled',
    'Menu.Box', 'Menu.Text.Selected', 'Dialog.Text',
    'Dialog.Text', 'Dialog.Button.Selected', 'Dialog.Button.Selected',
    'Dialog.Edit', 'Dialog.Edit', 'Dialog.Edit.Selected',
    'Dialog.Edit.Selected', 'WarnDialog.Text', 'WarnDialog.Text',
    'WarnDialog.Button.Selected', 'WarnDialog.Button.Selected', 'Keybar.Num',
    'Keybar.Num', 'Keybar.Text', 'Keybar.Text',
    'CommandLine', 'CommandLine.Prefix', 'CommandLine',
    'CommandLine.UserScreen', '', '',
    'Editor.Status', 'Editor.Status', 'Editor.Text.Selected',
    'Editor.Text.Selected',
    'CommandLine', 'Panel.Text', 'Panel.Text', 'Panel.Title.Column',
    'Panel.Cursor', 'Panel.Cursor', 'Panel.Box');
  FarThemeBackKey: array[TFarPalItem] of Boolean = (
    True, False, False, False, False, False, True, False,
    True, False, False, False, False, True, True, False,
    True, False, True, False, True, False, True, False,
    True, False, False, True, False, True, True, False,
    False, False, False, False, True, False, True, False,
    True, True, False, False, True, False, False);
  FarThemeSection = 'FarTheme';

// Смесь цветов: AShare (0..100) процентов ATo в AFrom
function FarBlend(AFrom, ATo: TColor; AShare: Integer): TColor;
var
  FromRgb, ToRgb: Longint;
begin
  FromRgb := ColorToRGB(AFrom);
  ToRgb := ColorToRGB(ATo);
  Result := RGB(
    (GetRValue(FromRgb) * (100 - AShare) + GetRValue(ToRgb) * AShare) div 100,
    (GetGValue(FromRgb) * (100 - AShare) + GetGValue(ToRgb) * AShare) div 100,
    (GetBValue(FromRgb) * (100 - AShare) + GetBValue(ToRgb) * AShare) div 100);
end;

// Яркость 0..255
function FarLuma(AColor: TColor): Integer;
var
  RgbValue: Longint;
begin
  RgbValue := ColorToRGB(AColor);
  Result := (GetRValue(RgbValue) * 299 + GetGValue(RgbValue) * 587 +
    GetBValue(RgbValue) * 114) div 1000;
end;

// Цвет текста AFore на фоне ABack, читаемый: мало отличается по яркости -
// темнее на светлом фоне, светлее на тёмном (правила раскраски, сделанные
// под синий фон, - на светлой и тёмной темах)
function FarReadable(AFore, ABack: TColor): TColor;
begin
  Result := AFore;
  if (AFore = clNone) or (ABack = clNone) then
    Exit;
  if Abs(FarLuma(AFore) - FarLuma(ABack)) >= 90 then
    Exit;
  if FarLuma(ABack) > 128 then
    Result := FarBlend(AFore, FarBlack, 60)
  else
    Result := FarBlend(AFore, FarWhite, 60);
end;

function FarThemePalette(AIndex: Integer; var APalette: TFarPalette): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex < FarThemeCount);
  if not Result then
    Exit;
  if AIndex = 0 then
    FarPaletteDefault(APalette)
  else
    APalette := FarThemePalettes[AIndex];
end;

// Атрибут AName="..." в теге ATag; нет - пусто
function FarXmlAttr(const ATag, AName: string): string;
var
  AttrPos, EndPos: Integer;
  Rest: string;
begin
  Result := '';
  AttrPos := Pos(' ' + AName + '="', ATag);
  if AttrPos = 0 then
    Exit;
  Rest := Copy(ATag, AttrPos + Length(AName) + 3, MaxInt);
  EndPos := Pos('"', Rest);
  if EndPos > 0 then
    Result := Copy(Rest, 1, EndPos - 1);
end;

// Цвет .farconfig: AARRGGBB; с AIndexed - номер цвета консоли в младшем
// байте ($80 - «по умолчанию хоста»: нет цвета). False - не разобрать
function FarConfigColor(const AText: string; AIndexed: Boolean;
  var AColor: TColor): Boolean;
var
  Value: Int64;
begin
  Result := False;
  if Length(AText) <> 8 then
    Exit;
  Value := StrToInt64Def('$' + AText, -1);
  if Value < 0 then
    Exit;
  if AIndexed then
  begin
    if (Value and $FF) > 15 then
      Exit;
    AColor := FarConColors[Value and $FF];
  end
  else
    AColor := RGB((Value shr 16) and $FF, (Value shr 8) and $FF,
      Value and $FF);
  Result := True;
end;

function FarPaletteFromFarconfig(const AFileName: WideString;
  var APalette: TFarPalette; var AError: string): Boolean;
var
  FileHandle: THandle;
  FileSize, ReadCount: DWORD;
  Text, Tag, Name, Flags, Value: string;
  Tags: TStringList;
  StartPos, EndPos, Mapped: Integer;
  Item: TFarPalItem;
  Color: TColor;
  IsBack: Boolean;
begin
  Result := False;
  AError := '';
  FileHandle := FarCreateFile(PWideChar(AFileName), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);
  if FileHandle = INVALID_HANDLE_VALUE then
  begin
    AError := SysErrorMessage(GetLastError);
    Exit;
  end;
  try
    FileSize := GetFileSize(FileHandle, nil);
    if (FileSize = $FFFFFFFF) or (FileSize > 4 * 1024 * 1024) then
    begin
      AError := 'файл не прочитать или он больше 4 МБ';
      Exit;
    end;
    SetLength(Text, FileSize);
    ReadCount := 0;
    if (FileSize > 0) and (not ReadFile(FileHandle, Text[1], FileSize,
       ReadCount, nil) or (ReadCount <> FileSize)) then
    begin
      AError := SysErrorMessage(GetLastError);
      Exit;
    end;
  finally
    CloseHandle(FileHandle);
  end;
  // Теги <object name=... background=... foreground=... flags=...>
  Tags := TStringList.Create;
  try
    StartPos := Pos('<object ', Text);
    while StartPos > 0 do
    begin
      Text := Copy(Text, StartPos, MaxInt);
      EndPos := Pos('>', Text);
      if EndPos = 0 then
        Break;
      Tag := StringReplace(Copy(Text, 1, EndPos), #9, ' ', [rfReplaceAll]);
      Tag := StringReplace(StringReplace(Tag, #13, ' ', [rfReplaceAll]), #10,
        ' ', [rfReplaceAll]);
      Name := FarXmlAttr(Tag, 'name');
      if Name <> '' then
        Tags.Values[Name] := Tag;
      Text := Copy(Text, EndPos + 1, MaxInt);
      StartPos := Pos('<object ', Text);
    end;
    Mapped := 0;
    for Item := Low(TFarPalItem) to High(TFarPalItem) do
    begin
      if FarThemeKeys[Item] = '' then
        Continue;
      Tag := Tags.Values[FarThemeKeys[Item]];
      if Tag = '' then
        Continue;
      IsBack := FarThemeBackKey[Item];
      Flags := ' ' + FarXmlAttr(Tag, 'flags') + ' ';
      if IsBack then
      begin
        Value := FarXmlAttr(Tag, 'background');
        if FarConfigColor(Value, Pos(' bgindex ', Flags) > 0, Color) then
        begin
          APalette[Item] := Color;
          Inc(Mapped);
        end;
      end
      else
      begin
        Value := FarXmlAttr(Tag, 'foreground');
        if FarConfigColor(Value, Pos(' fgindex ', Flags) > 0, Color) then
        begin
          APalette[Item] := Color;
          Inc(Mapped);
        end;
      end;
    end;
  finally
    Tags.Free;
  end;
  if Mapped = 0 then
  begin
    AError := 'в файле нет цветов FAR (<object name="Panel.Text" ...>)';
    Exit;
  end;
  Result := True;
end;

// ---------------------------------------------------------------------------
//  Окно выбора цвета Windows (ChooseColorW) в цветах палитры FAR: фон и
//  текст окна - цвета диалогов, кнопки рисуются сами (BS_OWNERDRAW). На
//  тёмной теме окно тёмное. Заголовок окна (рамка Windows) - как в системе
// ---------------------------------------------------------------------------

type
  TFarChooseColor = record
    lStructSize: DWORD;
    hWndOwner: HWND;
    hInstance: HWND;
    rgbResult: COLORREF;
    lpCustColors: Pointer;
    Flags: DWORD;
    lCustData: LPARAM;
    lpfnHook: Pointer;
    lpTemplateName: PWideChar;
  end;

  TFarOpenFileName = record
    lStructSize: DWORD;
    hWndOwner: HWND;
    hInstance: HINST;
    lpstrFilter: PWideChar;
    lpstrCustomFilter: PWideChar;
    nMaxCustFilter: DWORD;
    nFilterIndex: DWORD;
    lpstrFile: PWideChar;
    nMaxFile: DWORD;
    lpstrFileTitle: PWideChar;
    nMaxFileTitle: DWORD;
    lpstrInitialDir: PWideChar;
    lpstrTitle: PWideChar;
    Flags: DWORD;
    nFileOffset: Word;
    nFileExtension: Word;
    lpstrDefExt: PWideChar;
    lCustData: LPARAM;
    lpfnHook: Pointer;
    lpTemplateName: PWideChar;
  end;

const
  FarCcRgbInit = $0001;        // CC_RGBINIT
  FarCcFullOpen = $0002;       // CC_FULLOPEN
  FarCcEnableHook = $0010;     // CC_ENABLEHOOK
  FarCcAnyColor = $0100;       // CC_ANYCOLOR
  FarBsTypeMask = $000F;
  FarBsOwnerDraw = $000B;
  FarOfnFileMustExist = $1000;
  FarOfnPathMustExist = $0800;
  FarOfnHideReadOnly = $0004;
  FarOfnNoChangeDir = $0008;

function FarChooseColorW(var AChoose: TFarChooseColor): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_ChooseColorW'{$ELSE}'comdlg32.dll' name 'ChooseColorW'{$ENDIF};
function FarGetOpenFileNameW(var AOpen: TFarOpenFileName): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_GetOpenFileNameW'{$ELSE}'comdlg32.dll' name 'GetOpenFileNameW'{$ENDIF};
function FarEnumChildWindows(AParent: HWND; AFunc: Pointer;
  AParam: LPARAM): BOOL; stdcall; external {$IFDEF UNIX}name 'unidewin_EnumChildWindows'{$ELSE}'user32.dll' name 'EnumChildWindows'{$ENDIF};
function FarGetClassNameW(AWnd: HWND; AName: PWideChar;
  AMax: Integer): Integer; stdcall; external {$IFDEF UNIX}name 'unidewin_GetClassNameW'{$ELSE}'user32.dll' name 'GetClassNameW'{$ENDIF};
function FarGetWindowTextW(AWnd: HWND; AText: PWideChar;
  AMax: Integer): Integer; stdcall; external {$IFDEF UNIX}name 'unidewin_GetWindowTextW'{$ELSE}'user32.dll' name 'GetWindowTextW'{$ENDIF};
function FarSetWindowTextW(AWnd: HWND; AText: PWideChar): BOOL; stdcall;
  external {$IFDEF UNIX}name 'unidewin_SetWindowTextW'{$ELSE}'user32.dll' name 'SetWindowTextW'{$ENDIF};
function FarDrawTextW(ADC: HDC; AText: PWideChar; ACount: Integer;
  ARect: PRect; AFormat: UINT): Integer; stdcall;
  external {$IFDEF UNIX}name 'unidewin_DrawTextW'{$ELSE}'user32.dll' name 'DrawTextW'{$ENDIF};

var
  // Цвета окна выбора цвета (на время ChooseColor)
  FarCcBack, FarCcText, FarCcEditBack, FarCcEditText: TColor;
  FarCcBtnBack, FarCcBtnFocus, FarCcBtnFocusText: TColor;
  FarCcBackBrush: HBRUSH = 0;
  FarCcEditBrush: HBRUSH = 0;
  FarCcTitle: WideString = '';

// Кнопки окна - рисуются сами
function FarCcEnumChild(AWnd: HWND; AParam: LPARAM): BOOL; stdcall;
var
  ClassName: array[0..31] of WideChar;
  Style: Longint;
begin
  Result := True;
  if FarGetClassNameW(AWnd, ClassName, 32) = 0 then
    Exit;
  if WideString(ClassName) <> 'Button' then
    Exit;
  Style := GetWindowLong(AWnd, GWL_STYLE);
  if (Style and FarBsTypeMask = BS_PUSHBUTTON) or
     (Style and FarBsTypeMask = BS_DEFPUSHBUTTON) then
  begin
    SetWindowLong(AWnd, GWL_STYLE, (Style and not FarBsTypeMask) or
      FarBsOwnerDraw);
    InvalidateRect(AWnd, nil, True);
  end;
end;

procedure FarCcDrawButton(ADraw: PDrawItemStruct);
var
  Caption: array[0..127] of WideChar;
  TextLen: Integer;
  ItemRect: TRect;
  Back, Fore: TColor;
  Brush: HBRUSH;
  Pen, OldPen: HGDIOBJ;
  OldBrush: HGDIOBJ;
begin
  // Поля по одному: TRect у Delphi 7 и Free Pascal объявлен в разных модулях
  ItemRect.Left := ADraw^.rcItem.Left;
  ItemRect.Top := ADraw^.rcItem.Top;
  ItemRect.Right := ADraw^.rcItem.Right;
  ItemRect.Bottom := ADraw^.rcItem.Bottom;
  if (ADraw^.itemState and ODS_FOCUS) <> 0 then
  begin
    Back := FarCcBtnFocus;
    Fore := FarCcBtnFocusText;
  end
  else
  begin
    Back := FarCcBtnBack;
    Fore := FarCcText;
  end;
  if (ADraw^.itemState and ODS_DISABLED) <> 0 then
    Fore := FarBlend(Fore, Back, 50);
  Brush := CreateSolidBrush(ColorToRGB(Back));
  Pen := CreatePen(PS_SOLID, 1, ColorToRGB(FarBlend(Back, FarCcText, 40)));
  OldPen := SelectObject(ADraw^.hDC, Pen);
  OldBrush := SelectObject(ADraw^.hDC, Brush);
  Windows.Rectangle(ADraw^.hDC, ItemRect.Left, ItemRect.Top, ItemRect.Right,
    ItemRect.Bottom);
  SelectObject(ADraw^.hDC, OldPen);
  SelectObject(ADraw^.hDC, OldBrush);
  DeleteObject(Pen);
  DeleteObject(Brush);
  TextLen := FarGetWindowTextW(ADraw^.hwndItem, Caption, 128);
  if (ADraw^.itemState and ODS_SELECTED) <> 0 then
  begin
    Inc(ItemRect.Left);
    Inc(ItemRect.Top);
    Inc(ItemRect.Right);
    Inc(ItemRect.Bottom);
  end;
  SetBkMode(ADraw^.hDC, TRANSPARENT);
  SetTextColor(ADraw^.hDC, ColorToRGB(Fore));
  FarDrawTextW(ADraw^.hDC, Caption, TextLen, @ItemRect,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

function FarCcHook(AWnd: HWND; AMsg: UINT; AWParam: WPARAM;
  ALParam: LPARAM): LRESULT; stdcall;
begin
  Result := 0;
  case AMsg of
    WM_INITDIALOG:
      begin
        if FarCcTitle <> '' then
          FarSetWindowTextW(AWnd, PWideChar(FarCcTitle));
        FarEnumChildWindows(AWnd, @FarCcEnumChild, 0);
      end;
    WM_CTLCOLORDLG, WM_CTLCOLORSTATIC, WM_CTLCOLORBTN:
      begin
        SetTextColor(HDC(AWParam), ColorToRGB(FarCcText));
        SetBkColor(HDC(AWParam), ColorToRGB(FarCcBack));
        Result := LRESULT(FarCcBackBrush);
      end;
    WM_CTLCOLOREDIT:
      begin
        SetTextColor(HDC(AWParam), ColorToRGB(FarCcEditText));
        SetBkColor(HDC(AWParam), ColorToRGB(FarCcEditBack));
        Result := LRESULT(FarCcEditBrush);
      end;
    WM_DRAWITEM:
      if PDrawItemStruct(ALParam)^.CtlType = ODT_BUTTON then
      begin
        FarCcDrawButton(PDrawItemStruct(ALParam));
        Result := 1;
      end;
  end;
end;

// Номер группы палитры, где элемент AItem
function FarPalGroupIndex(AItem: TFarPalItem): Integer;
var
  Item: TFarPalItem;
  GroupName: string;
begin
  Result := -1;
  GroupName := '';
  for Item := Low(TFarPalItem) to AItem do
    if FarPalGroup(Item) <> GroupName then
    begin
      GroupName := FarPalGroup(Item);
      Inc(Result);
    end;
end;

procedure FarPaletteDefault(var APalette: TFarPalette);
var
  Item: TFarPalItem;
begin
  for Item := Low(TFarPalItem) to High(TFarPalItem) do
    APalette[Item] := FarPalDefaults[Item];
end;

procedure FarPaletteLoad(const AIniName: string; var APalette: TFarPalette);
var
  Ini: TBufIniFile;
  Item: TFarPalItem;
  Color: TColor;
begin
  FarPaletteDefault(APalette);
  if (AIniName = '') or not FileExists(AIniName) then
    Exit;
  Ini := TBufIniFile.Create(AIniName);
  try
    for Item := Low(TFarPalItem) to High(TFarPalItem) do
    begin
      // '-' (clNone) - только у элементов, где «нет» - стандартное значение
      // (цвета редактора: нет - из схемы); у остальных - стандартный цвет
      Color := FarTextToColor(Ini.ReadString(FarPaletteSection,
        FarPalKeys[Item], ''), FarPalDefaults[Item]);
      if (Color <> clNone) or (FarPalDefaults[Item] = clNone) then
        APalette[Item] := Color;
    end;
    // Палитра записана до вкладок (своя тема, импорт): их цвета - от
    // цветов панели и командной строки
    if Ini.ReadString(FarPaletteSection, FarPalKeys[fpTabBack], #1) = #1 then
    begin
      APalette[fpTabBarBack] := APalette[fpCmdBack];
      APalette[fpTabBack] := APalette[fpPanelBack];
      APalette[fpTabText] := APalette[fpPanelText];
      APalette[fpTabCurText] := APalette[fpPanelHeader];
      APalette[fpTabSelBack] := APalette[fpPanelCursorBack];
      APalette[fpTabSelText] := APalette[fpPanelCursorText];
      APalette[fpTabFrame] := APalette[fpPanelFrame];
    end;
  finally
    Ini.Free;
  end;
end;

procedure FarPaletteSave(const AIniName: string; const APalette: TFarPalette);
var
  Ini: TBufIniFile;
  Item: TFarPalItem;
begin
  Ini := TBufIniFile.Create(AIniName);
  try
    Ini.EraseSection(FarPaletteSection);
    for Item := Low(TFarPalItem) to High(TFarPalItem) do
      Ini.WriteString(FarPaletteSection, FarPalKeys[Item],
        FarColorToText(APalette[Item]));
  finally
    Ini.Free;
  end;
end;

// Стандартный набор: группы расширений с цветом текста и фона (#RRGGBB,
// '-' - фон панели). Цвета подобраны под синий фон панелей FAR.
procedure FarColorsDefault(var ARules: TFarColorRules);
const
  GroupCount = 17;
  GroupExts: array[0..GroupCount - 1] of string = (
    'exe com bat cmd msi',                     // программы
    'dll ocx sys bpl drv',                     // библиотеки
    'zip rar 7z arj cab gz tar bz2 xz lzh iso',// архивы
    'doc docx rtf odt',                        // документы
    'pdf djvu',                                // PDF
    'xls xlsx ods csv',                        // таблицы
    'pas dpr dpk inc',                         // Delphi
    'dfm lfm',                                 // формы
    'bas bi frm',                              // Basic (RapidQ, FreeBASIC)
    'c cpp h hpp ino',                         // C / C++ / Arduino
    'htm html css js xml json',                // веб
    'txt log md ini cfg',                      // текст
    'png jpg jpeg bmp gif ico tif svg',        // картинки
    'mp3 wav mp4 avi mkv',                     // звук и видео
    'res rc',                                  // ресурсы
    'dcu obj o bak tmp dsk ddp map drc',       // промежуточные
    'mnb spl7 spl');                           // схемы и прочие проекты
  GroupFore: array[0..GroupCount - 1] of string = (
    '#55FF55', '#40C040', '#FF66FF', '#FFA0A0', '#FFFFFF', '#80FFC0',
    '#FFFF80', '#FFD080', '#FF9A40', '#C0A0FF', '#60E0FF', '#E0E0E0',
    '#FFD700', '#FF80C0', '#A0C8FF', '#8080A0', '#FFFFFF');
  GroupBack: array[0..GroupCount - 1] of string = (
    '-', '-', '-', '-', '#A01010', '-',
    '-', '-', '-', '-', '-', '-',
    '-', '-', '-', '-', '#207020');
var
  GroupIndex, RuleCount, SpacePos: Integer;
  Exts, OneExt: string;
begin
  SetLength(ARules, 0);
  RuleCount := 0;
  for GroupIndex := 0 to GroupCount - 1 do
  begin
    Exts := GroupExts[GroupIndex] + ' ';
    while Exts <> '' do
    begin
      SpacePos := Pos(' ', Exts);
      OneExt := Copy(Exts, 1, SpacePos - 1);
      Delete(Exts, 1, SpacePos);
      if OneExt = '' then
        Continue;
      SetLength(ARules, RuleCount + 1);
      ARules[RuleCount].Ext := OneExt;
      ARules[RuleCount].Enabled := True;
      ARules[RuleCount].Fore := FarTextToColor(GroupFore[GroupIndex], clWhite);
      ARules[RuleCount].Back := FarTextToColor(GroupBack[GroupIndex], clNone);
      Inc(RuleCount);
    end;
  end;
end;

procedure FarColorsLoad(const AIniName: string; var ARules: TFarColorRules);
var
  Ini: TBufIniFile;
  Keys: TStringList;
  KeyIndex, RuleCount, CommaPos: Integer;
  Value, Part, Ext: string;
begin
  Ini := TBufIniFile.Create(AIniName);
  Keys := TStringList.Create;
  try
    if Ini.ReadString(FarColorsSection, '_Set', '') <> '1' then
    begin
      FarColorsDefault(ARules);
      Exit;
    end;
    Ini.ReadSection(FarColorsSection, Keys);
    SetLength(ARules, 0);
    RuleCount := 0;
    for KeyIndex := 0 to Keys.Count - 1 do
    begin
      if (Keys[KeyIndex] = '') or (Keys[KeyIndex][1] = '_') then
        Continue;
      Ext := FarNormalizeExt(Keys[KeyIndex]);
      if Ext = '' then
        Continue;
      Value := Ini.ReadString(FarColorsSection, Keys[KeyIndex], '') + ',';
      SetLength(ARules, RuleCount + 1);
      ARules[RuleCount].Ext := Ext;
      // вкл
      CommaPos := Pos(',', Value);
      Part := Trim(Copy(Value, 1, CommaPos - 1));
      Delete(Value, 1, CommaPos);
      ARules[RuleCount].Enabled := Part <> '0';
      // текст
      CommaPos := Pos(',', Value);
      Part := Copy(Value, 1, CommaPos - 1);
      Delete(Value, 1, CommaPos);
      ARules[RuleCount].Fore := FarTextToColor(Part, clWhite);
      if ARules[RuleCount].Fore = clNone then
        ARules[RuleCount].Fore := clWhite;
      // фон
      CommaPos := Pos(',', Value);
      if CommaPos > 0 then
        Part := Copy(Value, 1, CommaPos - 1)
      else
        Part := '-';
      ARules[RuleCount].Back := FarTextToColor(Part, clNone);
      Inc(RuleCount);
    end;
  finally
    Keys.Free;
    Ini.Free;
  end;
end;

procedure FarColorsSave(const AIniName: string; const ARules: TFarColorRules);
var
  Ini: TBufIniFile;
  RuleIndex: Integer;
begin
  Ini := TBufIniFile.Create(AIniName);
  try
    Ini.EraseSection(FarColorsSection);
    Ini.WriteString(FarColorsSection, '_Set', '1');
    for RuleIndex := 0 to High(ARules) do
      if ARules[RuleIndex].Ext <> '' then
        Ini.WriteString(FarColorsSection, ARules[RuleIndex].Ext,
          IntToStr(Ord(ARules[RuleIndex].Enabled)) + ',' +
          FarColorToText(ARules[RuleIndex].Fore) + ',' +
          FarColorToText(ARules[RuleIndex].Back));
  finally
    Ini.Free;
  end;
end;

function FarEncodePath(const APath: WideString): string;
var
  UsedDefault: BOOL;
  Buffer: string;
  Written: Integer;
begin
  Result := '';
  if APath = '' then
    Exit;
  SetLength(Buffer, Length(APath) * 2 + 1);
  UsedDefault := False;
  Written := FarWideToMulti(CP_ACP, FarNoBestFit, PWideChar(APath),
    Length(APath), PAnsiChar(Buffer), Length(Buffer), nil, UsedDefault);
  if (Written > 0) and not UsedDefault then
    Result := Copy(Buffer, 1, Written)
  else
    Result := FarUtf8Prefix + UTF8Encode(APath);
end;

function FarDecodePath(const AText: string): WideString;
begin
  if Copy(AText, 1, Length(FarUtf8Prefix)) = FarUtf8Prefix then
    Result := UTF8Decode(Copy(AText, Length(FarUtf8Prefix) + 1, MaxInt))
  else
    Result := AText;
end;

// ---------------------------------------------------------------------------
//  TFarPanel
// ---------------------------------------------------------------------------

constructor TFarPanel.Create;
begin
  inherited Create;
  FSortMode := fsName;
  FSortReverse := False;
  FDirsFirst := True;
  FSelFirst := False;
  FFtpMode := 0;
  FFtpHostIdx := -1;
  FFtpConn := nil;
  FFtpSession := 0;
end;

// Расширение имени: после последней точки ('' - нет точки)
function FarNameExt(const AName: WideString): WideString;
var
  DotPos: Integer;
begin
  DotPos := Length(AName);
  while (DotPos > 0) and (AName[DotPos] <> '.') do
    Dec(DotPos);
  if DotPos > 1 then
    Result := Copy(AName, DotPos + 1, MaxInt)
  else
    Result := '';
end;

function FarCompareInt64(AValueA, AValueB: Int64): Integer;
begin
  if AValueA < AValueB then
    Result := -1
  else if AValueA > AValueB then
    Result := 1
  else
    Result := 0;
end;

// Порядок, как в FAR (filelist.cpp, SortModes): '..' - первым; при
// FSelFirst - выделенные, при FDirsFirst - папки перед файлами; дальше по
// ключу сортировки. Имя и расширение - по возрастанию, время и размер - по
// убыванию (новые и большие сверху); FSortReverse переворачивает ключ.
// Равные по ключу - по имени.
function TFarPanel.ItemLess(const ItemA, ItemB: TFarItem): Boolean;
var
  Cmp: Integer;
begin
  if ItemA.IsUp <> ItemB.IsUp then
  begin
    Result := ItemA.IsUp;
    Exit;
  end;
  if FSelFirst and (ItemA.Selected <> ItemB.Selected) then
  begin
    Result := ItemA.Selected;
    Exit;
  end;
  if FDirsFirst and (ItemA.IsDir <> ItemB.IsDir) then
  begin
    Result := ItemA.IsDir;
    Exit;
  end;
  case FSortMode of
    fsExt:
      Cmp := FarCompareNames(FarNameExt(ItemA.Name), FarNameExt(ItemB.Name));
    fsWrite:
      Cmp := -FarFileTimeCmp(ItemA.WriteTime, ItemB.WriteTime);
    fsSize:
      Cmp := -FarCompareInt64(ItemA.Size, ItemB.Size);
    fsUnsorted:
      Cmp := ItemA.OrigIndex - ItemB.OrigIndex;
    fsCreation:
      Cmp := -FarFileTimeCmp(ItemA.CreateTime, ItemB.CreateTime);
    fsAccess:
      Cmp := -FarFileTimeCmp(ItemA.AccessTime, ItemB.AccessTime);
  else
    Cmp := 0;
  end;
  if (Cmp = 0) and (FSortMode <> fsUnsorted) then
  begin
    Cmp := FarCompareNames(ItemA.Name, ItemB.Name);
    if Cmp = 0 then
      Cmp := ItemA.OrigIndex - ItemB.OrigIndex;
  end;
  if FSortReverse then
    Cmp := -Cmp;
  Result := Cmp < 0;
end;

procedure TFarPanel.Resort;
var
  FocusName: WideString;
  NewIndex: Integer;
begin
  FocusName := '';
  if (FCursor >= 0) and (FCursor < FCount) then
    FocusName := FItems[FCursor].Name;
  SortItems;
  if FocusName <> '' then
  begin
    NewIndex := IndexOfName(FocusName);
    if NewIndex >= 0 then
      FCursor := NewIndex;
  end;
end;

procedure TFarPanel.SortItems;
var
  Gap, Outer, Inner: Integer;
  Temp: TFarItem;
begin
  // Сортировка Шелла: без рекурсии, для тысяч имён быстрая
  Gap := FCount div 2;
  while Gap > 0 do
  begin
    for Outer := Gap to FCount - 1 do
    begin
      Temp := FItems[Outer];
      Inner := Outer;
      while (Inner >= Gap) and ItemLess(Temp, FItems[Inner - Gap]) do
      begin
        FItems[Inner] := FItems[Inner - Gap];
        Dec(Inner, Gap);
      end;
      FItems[Inner] := Temp;
    end;
    Gap := Gap div 2;
  end;
end;

function TFarPanel.ReadDir(const APath, AFocusName: WideString;
  var AError: string): Boolean;
var
  NewPath, Mask: WideString;
  FindData: TFarFindData;
  FindHandle: THandle;
  FoundName: WideString;
  NewItems: TFarItems;
  NewCount, LastError, ItemIndex: Integer;
  IsRootDir: Boolean;
  FreeAvail, TotalBytes, TotalFree: Int64;
begin
  Result := False;
  AError := '';
  NewPath := FarWithSlash(APath);
  Mask := NewPath + '*';
  NewCount := 0;
  SetLength(NewItems, 64);

{$IFDEF UNIX}
  IsRootDir := NewPath = '/';
{$ELSE}
  IsRootDir := (Length(NewPath) = 3) and (NewPath[2] = ':');
{$ENDIF}
  if not IsRootDir then
  begin
    NewItems[0].Name := '..';
    NewItems[0].IsUp := True;
    NewItems[0].IsDir := True;
    NewItems[0].Size := 0;
    NewItems[0].Attr := FILE_ATTRIBUTE_DIRECTORY;
    NewItems[0].Selected := False;
    NewItems[0].OrigIndex := -1;
    FillChar(NewItems[0].CreateTime, SizeOf(TFileTime), 0);
    FillChar(NewItems[0].AccessTime, SizeOf(TFileTime), 0);
    FillChar(NewItems[0].WriteTime, SizeOf(TFileTime), 0);
    NewCount := 1;
  end;

  FindHandle := FarFindFirst(PWideChar(Mask), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
  begin
    LastError := GetLastError;
    if (LastError <> ERROR_FILE_NOT_FOUND) and
       (LastError <> ERROR_NO_MORE_FILES) then
    begin
      AError := SysErrorMessage(LastError);
      Exit;
    end;
  end
  else
  try
    repeat
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName <> '.') and (FoundName <> '..') then
      begin
        if NewCount >= Length(NewItems) then
          SetLength(NewItems, Length(NewItems) * 2);
        NewItems[NewCount].Name := FoundName;
        NewItems[NewCount].Attr := FindData.dwFileAttributes;
        NewItems[NewCount].IsDir :=
          FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY <> 0;
        NewItems[NewCount].IsUp := False;
        NewItems[NewCount].Selected := False;
        NewItems[NewCount].DirSizeKnown := False;
        NewItems[NewCount].WriteTime := FindData.ftLastWriteTime;
        NewItems[NewCount].CreateTime := FindData.ftCreationTime;
        NewItems[NewCount].AccessTime := FindData.ftLastAccessTime;
        NewItems[NewCount].OrigIndex := NewCount;
        if NewItems[NewCount].IsDir then
          NewItems[NewCount].Size := 0
        else
          NewItems[NewCount].Size := Int64(FindData.nFileSizeHigh) shl 32 +
                                     FindData.nFileSizeLow;
        Inc(NewCount);
      end;
    until not FarFindNext(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;

  FPath := NewPath;
  FItems := NewItems;
  FCount := NewCount;
  SortItems;
  // Обычная папка - архив и FTP (если были) закрыты
  if FFtpMode <> 0 then
    FtpLeave;
  FArcFile := '';
  FArcTitle := '';
  FArcDir := '';
  FArcEntries := nil;
  FArcPassword := '';
  FArcLevels := nil;

  FFileCount := 0;
  FFileBytes := 0;
  for ItemIndex := 0 to FCount - 1 do
    if not FItems[ItemIndex].IsDir then
    begin
      Inc(FFileCount);
      Inc(FFileBytes, FItems[ItemIndex].Size);
    end;

  FFreeKnown := FarDiskFree(PWideChar(FPath), @FreeAvail, @TotalBytes,
    @TotalFree);
  if FFreeKnown then
    FFreeBytes := FreeAvail;

  FCursor := 0;
  FTopIndex := 0;
  if AFocusName <> '' then
  begin
    FCursor := IndexOfName(AFocusName);
    if FCursor < 0 then
      FCursor := 0;
  end;
  Result := True;
end;

function TFarPanel.IsArchive: Boolean;
begin
  Result := FArcFile <> '';
end;

function TFarPanel.DisplayPath: WideString;
begin
  if FFtpMode = 1 then
    Result := 'FTP:'
  else if FFtpMode = 2 then
  begin
    Result := FarFtpHostUrl(FFtpHost);
    if (FFtpDir = '') or (FFtpDir[1] <> '/') then
      Result := Result + '/';
    Result := Result + FarFtpDecode(FFtpDir);
  end
  else if FArcFile = '' then
    Result := FPath
  else if FArcDir = '' then
    Result := FArcTitle
  else
    Result := FArcTitle + FarSep + FarArcToDisk(FArcDir);
end;

function TFarPanel.ArcInnerPath(const AName: WideString): WideString;
begin
  if FArcDir = '' then
    Result := AName
  else
    Result := FArcDir + '\' + AName;
end;

// Кандидат в список папки архива: имя, явная ли это запись (а не только
// часть пути другой записи), номер записи
type
  TFarArcCandidate = record
    Name: WideString;
    Direct: Boolean;
    EntryIndex: Integer;
  end;

procedure TFarPanel.BuildArcView(const AFocusName: WideString);
var
  Prefix, Rest: WideString;
  Candidates: array of TFarArcCandidate;
  Temp: TFarArcCandidate;
  CandCount, EntryIndex, SlashPos, Gap, Outer, Inner, ItemIndex,
    CandIndex: Integer;
  NewItems: TFarItems;
  NewCount: Integer;
begin
  if FArcDir = '' then
    Prefix := ''
  else
    Prefix := FArcDir + '\';

  // Имена первого уровня под FArcDir: записи самой папки и папки, которые
  // видны только по путям записей глубже
  SetLength(Candidates, 64);
  CandCount := 0;
  for EntryIndex := 0 to High(FArcEntries) do
  begin
    if (Prefix <> '') and
       (Copy(FArcEntries[EntryIndex].Path, 1, Length(Prefix)) <> Prefix) then
      Continue;
    Rest := Copy(FArcEntries[EntryIndex].Path, Length(Prefix) + 1, MaxInt);
    if Rest = '' then
      Continue;
    SlashPos := 1;
    while (SlashPos <= Length(Rest)) and (Rest[SlashPos] <> '\') do
      Inc(SlashPos);
    if CandCount >= Length(Candidates) then
      SetLength(Candidates, Length(Candidates) * 2);
    Candidates[CandCount].Name := Copy(Rest, 1, SlashPos - 1);
    Candidates[CandCount].Direct := SlashPos > Length(Rest);
    Candidates[CandCount].EntryIndex := EntryIndex;
    Inc(CandCount);
  end;

  // По имени (точное сравнение), явная запись - первой из одинаковых
  Gap := CandCount div 2;
  while Gap > 0 do
  begin
    for Outer := Gap to CandCount - 1 do
    begin
      Temp := Candidates[Outer];
      Inner := Outer;
      while (Inner >= Gap) and
            ((Temp.Name < Candidates[Inner - Gap].Name) or
             ((Temp.Name = Candidates[Inner - Gap].Name) and Temp.Direct and
              not Candidates[Inner - Gap].Direct)) do
      begin
        Candidates[Inner] := Candidates[Inner - Gap];
        Dec(Inner, Gap);
      end;
      Candidates[Inner] := Temp;
    end;
    Gap := Gap div 2;
  end;

  SetLength(NewItems, CandCount + 1);
  NewCount := 0;
  // '..' - всегда: в корне архива это выход из него
  NewItems[0].Name := '..';
  NewItems[0].IsUp := True;
  NewItems[0].IsDir := True;
  NewItems[0].Size := 0;
  NewItems[0].Attr := FILE_ATTRIBUTE_DIRECTORY;
  NewItems[0].Selected := False;
  NewItems[0].OrigIndex := -1;
  FillChar(NewItems[0].WriteTime, SizeOf(TFileTime), 0);
  FillChar(NewItems[0].CreateTime, SizeOf(TFileTime), 0);
  FillChar(NewItems[0].AccessTime, SizeOf(TFileTime), 0);
  NewCount := 1;
  CandIndex := 0;
  while CandIndex < CandCount do
  begin
    with Candidates[CandIndex] do
    begin
      ItemIndex := NewCount;
      NewItems[ItemIndex].Name := Name;
      NewItems[ItemIndex].IsUp := False;
      NewItems[ItemIndex].Selected := False;
      NewItems[ItemIndex].OrigIndex := EntryIndex;
      if Direct then
      begin
        NewItems[ItemIndex].IsDir := FArcEntries[EntryIndex].IsDir;
        if NewItems[ItemIndex].IsDir then
          NewItems[ItemIndex].Size := 0
        else
          NewItems[ItemIndex].Size := FArcEntries[EntryIndex].Size;
        NewItems[ItemIndex].WriteTime := FArcEntries[EntryIndex].Time;
      end
      else
      begin
        NewItems[ItemIndex].IsDir := True;
        NewItems[ItemIndex].Size := 0;
        FillChar(NewItems[ItemIndex].WriteTime, SizeOf(TFileTime), 0);
      end;
      if NewItems[ItemIndex].IsDir then
        NewItems[ItemIndex].Attr := FILE_ATTRIBUTE_DIRECTORY
      else
        NewItems[ItemIndex].Attr := 0;
      NewItems[ItemIndex].CreateTime := NewItems[ItemIndex].WriteTime;
      NewItems[ItemIndex].AccessTime := NewItems[ItemIndex].WriteTime;
      Inc(NewCount);
    end;
    // Одинаковые имена - один элемент (первый - явная запись, если есть)
    Inc(CandIndex);
    while (CandIndex < CandCount) and
          (Candidates[CandIndex].Name = NewItems[NewCount - 1].Name) do
    begin
      // Файл с тем же именем, что и папка, - не бывает; а путь глубже
      // делает элемент папкой
      if not Candidates[CandIndex].Direct then
        NewItems[NewCount - 1].IsDir := True;
      Inc(CandIndex);
    end;
  end;

  FItems := NewItems;
  FCount := NewCount;
  SortItems;
  FFileCount := 0;
  FFileBytes := 0;
  for ItemIndex := 0 to FCount - 1 do
    if not FItems[ItemIndex].IsDir then
    begin
      Inc(FFileCount);
      Inc(FFileBytes, FItems[ItemIndex].Size);
    end;
  FCursor := 0;
  FTopIndex := 0;
  if AFocusName <> '' then
  begin
    FCursor := IndexOfName(AFocusName);
    if FCursor < 0 then
      FCursor := 0;
  end;
end;

procedure TFarPanel.Reread;
var
  FocusName: WideString;
  SelectedNames: array of WideString;
  SelectedCount, ItemIndex, NameIndex, OldTop, OldCursor: Integer;
  ErrorText: string;
begin
  // FTP перечитывает TFarView (Ctrl+R - запрос к серверу)
  if (FPath = '') or (FFtpMode <> 0) then
    Exit;
  FocusName := '';
  OldCursor := FCursor;
  if (FCursor >= 0) and (FCursor < FCount) then
    FocusName := FItems[FCursor].Name;
  SelectedCount := 0;
  SetLength(SelectedNames, SelCount);
  for ItemIndex := 0 to FCount - 1 do
    if FItems[ItemIndex].Selected then
    begin
      SelectedNames[SelectedCount] := FItems[ItemIndex].Name;
      Inc(SelectedCount);
    end;
  OldTop := FTopIndex;
  // Архив перечитывать нечего - его папка строится заново из записей
  if IsArchive then
    BuildArcView(FocusName)
  else if not ReadDir(FPath, FocusName, ErrorText) then
    Exit;
  FTopIndex := OldTop;
  // Файла под курсором больше нет (удалён, переименован) - курсор на том
  // же месте списка, как в FAR
  if (FocusName <> '') and (IndexOfName(FocusName) < 0) then
  begin
    FCursor := OldCursor;
    if FCursor >= FCount then
      FCursor := FCount - 1;
    if FCursor < 0 then
      FCursor := 0;
  end;
  for NameIndex := 0 to SelectedCount - 1 do
  begin
    ItemIndex := IndexOfName(SelectedNames[NameIndex]);
    if ItemIndex >= 0 then
      SetSelected(ItemIndex, True);
  end;
  // Выделенные первыми: при чтении выделения ещё не было
  if FSelFirst and (SelectedCount > 0) then
    Resort;
end;

function TFarPanel.IndexOfName(const AName: WideString): Integer;
var
  ItemIndex: Integer;
begin
  Result := -1;
  for ItemIndex := 0 to FCount - 1 do
    if FarCompareNames(FItems[ItemIndex].Name, AName) = 0 then
    begin
      Result := ItemIndex;
      Exit;
    end;
end;

function TFarPanel.SelCount: Integer;
var
  ItemIndex: Integer;
begin
  Result := 0;
  for ItemIndex := 0 to FCount - 1 do
    if FItems[ItemIndex].Selected then
      Inc(Result);
end;

function TFarPanel.SelBytes: Int64;
var
  ItemIndex: Integer;
begin
  Result := 0;
  for ItemIndex := 0 to FCount - 1 do
    if FItems[ItemIndex].Selected then
      Inc(Result, FItems[ItemIndex].Size);
end;

procedure TFarPanel.SetSelected(AIndex: Integer; AValue: Boolean);
begin
  if (AIndex < 0) or (AIndex >= FCount) or FItems[AIndex].IsUp then
    Exit;
  FItems[AIndex].Selected := AValue;
end;

function TFarPanel.IsRoot: Boolean;
var
  ChildName: WideString;
begin
  Result := ParentPath(ChildName) = '';
end;

function TFarPanel.ParentPath(var AChildName: WideString): WideString;
begin
  Result := FarParentOf(FPath, AChildName);
end;

// ---------------------------------------------------------------------------
//  TFarView
// ---------------------------------------------------------------------------

constructor TFarView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  TabStop := True;
  Color := FPal[fpPanelBack];
{$IFDEF UNIX}
  FUnicodeChars := True;
{$ENDIF}
  FPanels[0] := TFarPanel.Create;
  FPanels[1] := TFarPanel.Create;
  FActive := 0;
  FarPaletteDefault(FPal);
  FBuffer := TBitmap.Create;
  CreateFonts;
  FDlgKind := fdNone;
  FDlgFocus := -1;
  FSingle := -1;
  FInfoPanel := -1;
  FPathCopyPauseMs := FarPathCopyPauseDefault;
  FFtpThread[0] := nil;
  FFtpThread[1] := nil;
  FFtpConnPanel := -1;
  FEditor := nil;
  FEditPanel := 1;
  FEditTabSize := 4;
  FEditLineNumbers := True;
  FSchemeFontColor := clBlack;
  FSchemeBgColor := clWhite;
  FSwCur := -1;
  FFtpEditIdx := -1;
  FFtpPassPanel := -1;
  FFtpDelIdx := -1;
  FWatch[0] := 0;
  FWatch[1] := 0;
  FWatchTimer := TTimer.Create(Self);
  FWatchTimer.Interval := FarWatchInterval;
  FWatchTimer.OnTimer := WatchTick;
  FWatchTimer.Enabled := True;
  // Каретка мигает с частотой Windows (Панель управления - Клавиатура)
  FCaretOn := True;
  FCaretTimer := TTimer.Create(Self);
  {$IFDEF UNIX}
  FCaretTimer.Interval := 530;
  {$ELSE}
  FCaretTimer.Interval := GetCaretBlinkTime;
  if (FCaretTimer.Interval < 100) or (FCaretTimer.Interval > 5000) then
    FCaretTimer.Interval := 530;
  {$ENDIF}
  FCaretTimer.OnTimer := CaretTick;
  FCaretTimer.Enabled := True;
  FProcTimer := TTimer.Create(Self);
  FProcTimer.Interval := 100;
  FProcTimer.OnTimer := ProcTick;
  FProcTimer.Enabled := False;
  FArcTimer := TTimer.Create(Self);
  FArcTimer.Interval := 100;
  FArcTimer.OnTimer := ArcTick;
  FArcTimer.Enabled := False;
  FOpTimer := TTimer.Create(Self);
  FOpTimer.Interval := 10;
  FOpTimer.OnTimer := OpTick;
  FOpTimer.Enabled := False;
  FSzThread := nil;
  FArcAddFormat := 0;
  FArcAddLevel := 3;
  FDlgRow := -1;
  FSzTimer := TTimer.Create(Self);
  FSzTimer.Interval := 200;
  FSzTimer.OnTimer := SzTick;
  FSzTimer.Enabled := False;
  FFindMask := '*.*';
  FSelMask := '*.*';
  FFindFolders := True;
  FFindDone := True;
  FDlgDrop := -1;
  FDlgDragRow := -1;
end;

destructor TFarView.Destroy;
var
  TempBuffer: array[0..MAX_PATH] of WideChar;
  TempLen: DWORD;
  FtpIdx: Integer;
begin
  FOnStatus := nil;
  FreeAndNil(FHelp);
  SwFreeAll;
  {$IFDEF FPC}
  FreeAndNil(FEditRegex);
  {$ENDIF}
  DirSizeStop;
  FSzTimer.Enabled := False;
  if FFindTimer <> nil then
    FFindTimer.Enabled := False;
  if FFindThread <> nil then
  begin
    FFindThread.Cancel;
    FFindThread.WaitFor;
    FFindThread.Free;
    FFindThread := nil;
  end;
  if FSzThread <> nil then
  begin
    FSzThread.Cancel;
    FSzThread.WaitFor;
    FSzThread.Free;
    FSzThread := nil;
  end;
  // FTP: запрос прервать (закрыть соединение), соединения панелей закрыть
  for FtpIdx := 0 to 1 do
  begin
    if FFtpThread[FtpIdx] <> nil then
    begin
      FFtpThread[FtpIdx].Cancel;
      FFtpThread[FtpIdx].WaitFor;
      FFtpThread[FtpIdx].Conn.Free;
      FFtpThread[FtpIdx].Free;
      FFtpThread[FtpIdx] := nil;
    end;
    FPanels[FtpIdx].FtpLeave;
  end;
  if FFtpJob <> nil then
  begin
    FFtpJob.Cancel;
    FFtpJob.WaitFor;
    FFtpJob.Conn.Free;
    FFtpJob.Free;
    FFtpJob := nil;
  end;
  FreeAndNil(FFtpProgress);
  FProcTimer.Enabled := False;
  if FCmdProc <> nil then
    ProcFinish(True);
  FArcTimer.Enabled := False;
  // Окно уже закрывается: окно хода не перерисовывать
  if FArcProgress <> nil then
    FArcProgress.OnChange := nil;
  if FFtpProgress <> nil then
    FFtpProgress.OnChange := nil;
  if FArcProc <> nil then
    ArcFinish(True);
  // Операция с файлами не закончена: прервать (недописанный файл удаляется)
  FOpTimer.Enabled := False;
  if FOpJob <> nil then
  begin
    FOpJob.Cancel;
    FreeAndNil(FOpJob);
  end;
  FArcProgress.Free;
  FArcProgress := nil;
  FreeAndNil(FEditor);
  FreeAndNil(FViewer);
  // Файлы, открытые из архивов (Enter), - %TEMP%\unIDE_far; FAR закрыт -
  // удалить
  TempLen := FarGetTempPath(MAX_PATH + 1, TempBuffer);
  if (TempLen > 0) and (TempLen <= MAX_PATH) then
    FarDeleteTree(FarWithSlash(PWideChar(@TempBuffer[0])) + FarArcTempDir);
  FWatchTimer.Enabled := False;
  WatchStop;
  FreeFonts;
  FBuffer.Free;
  FPanels[0].Free;
  FPanels[1].Free;
  inherited Destroy;
end;

procedure TFarView.CreateFonts;
var
  ScreenDC: HDC;
  OldFont: HFONT;
  Metrics: TTextMetric;
  FaceBuffer: array[0..63] of Char;
begin
  FarRegisterFont;
  FFontMain := CreateFont(FarCellHeight, FarCellWidth, 0, 0, FW_BOLD, 0, 0, 0,
    RUSSIAN_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, DEFAULT_QUALITY,
    FIXED_PITCH or FF_MODERN, FarFontFace);
  ScreenDC := GetDC(0);
  try
    OldFont := SelectObject(ScreenDC, FFontMain);
    FaceBuffer[0] := #0;
    GetTextFace(ScreenDC, SizeOf(FaceBuffer), FaceBuffer);
    GetTextMetrics(ScreenDC, Metrics);
    SelectObject(ScreenDC, OldFont);
    FFontIsTerminus := (CompareText(FaceBuffer, FarFontFace) = 0) and
                       (Metrics.tmHeight = FarCellHeight) and
                       (Metrics.tmAveCharWidth = FarCellWidth);
    if not FFontIsTerminus then
    begin
      DeleteObject(FFontMain);
      FFontMain := CreateFont(FarCellHeight, 0, 0, 0, FW_NORMAL, 0, 0, 0,
        DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
        FarQualityNoAntialias, FIXED_PITCH or FF_MODERN, FarFallbackFace);
      OldFont := SelectObject(ScreenDC, FFontMain);
      GetTextMetrics(ScreenDC, Metrics);
      SelectObject(ScreenDC, OldFont);
    end;
  finally
    ReleaseDC(0, ScreenDC);
  end;

  FCellH := Metrics.tmHeight;
  FCellW := Metrics.tmAveCharWidth;
  if FCellH < 8 then
    FCellH := FarCellHeight;
  if FCellW < 4 then
    FCellW := FarCellWidth;
  FTextTop := 0;

  // Символы вне cp1251 - Lucida Console в ту же клетку
  if FFontIsTerminus then
    FFontAlt := CreateFont(FCellH, FCellW, 0, 0, FW_NORMAL, 0, 0, 0,
      DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
      FarQualityNoAntialias, FIXED_PITCH or FF_MODERN, FarFallbackFace)
  else
    FFontAlt := 0;
end;

procedure TFarView.FreeFonts;
begin
  if FFontMain <> 0 then
    DeleteObject(FFontMain);
  if FFontAlt <> 0 then
    DeleteObject(FFontAlt);
  FFontMain := 0;
  FFontAlt := 0;
end;

procedure TFarView.UpdateGrid;
begin
  FCols := ClientWidth div FCellW;
  FRows := ClientHeight div FCellH;
  EnsureVisible(FPanels[0]);
  EnsureVisible(FPanels[1]);
end;

function TFarView.ActivePanel: TFarPanel;
begin
  Result := FPanels[FActive];
end;

procedure TFarView.PanelBounds(AIndex: Integer; var AX0, AWidth: Integer);
begin
  // Одна панель (F4): она на всё окно, другой нет
  if FSingle >= 0 then
  begin
    AX0 := 0;
    if AIndex = FSingle then
      AWidth := FCols
    else
      AWidth := 0;
    Exit;
  end;
  if AIndex = 0 then
  begin
    AX0 := 0;
    AWidth := LeftPanelWidth;
  end
  else
  begin
    AX0 := LeftPanelWidth;
    AWidth := FCols - AX0;
  end;
end;

// Ширина левой панели (две панели): половина окна со сдвигом PanelShift;
// у каждой панели - не меньше FarMinPanelCols клеток
const
  FarMinPanelCols = 16;

function TFarView.LeftPanelWidth: Integer;
begin
  Result := FCols div 2;
  if FCols < 2 * FarMinPanelCols then
    Exit;
  Result := Result + FPanelShift;
  if Result < FarMinPanelCols then
    Result := FarMinPanelCols;
  if Result > FCols - FarMinPanelCols then
    Result := FCols - FarMinPanelCols;
end;

// Ctrl+Left - граница панелей влево (ADelta = -1), Ctrl+Right - вправо
procedure TFarView.ChangePanelShift(ADelta: Integer);
var
  OldWidth: Integer;
begin
  // Одна панель (F4): двигается граница окна FAR и редактора (Unit1)
  if FSingle >= 0 then
  begin
    if Assigned(FOnHalfResize) then
      FOnHalfResize(ADelta, FCellW);
    Exit;
  end;
  OldWidth := LeftPanelWidth;
  // Сдвиг - от той ширины, что видна (упёрлись в край - дальше не копится)
  FPanelShift := OldWidth - FCols div 2 + ADelta;
  if LeftPanelWidth = OldWidth then
  begin
    FPanelShift := OldWidth - FCols div 2;
    Exit;
  end;
  Invalidate;
end;

// Строк у панели: всё окно без нижней строки (кейбар)
// Строк у панелей: окно без кейбара и без строк, на которые панели
// укоротили (Ctrl+Up); под панелями - вывод команд, как в FAR
function TFarView.PanelHeight: Integer;
begin
  if FPanelCut > MaxPanelCut then
    FPanelCut := MaxPanelCut;
  if FPanelCut < 0 then
    FPanelCut := 0;
  Result := OutBottom + 1 - FPanelCut;
end;

// Редактор (F4) и просмотр (F3) - во всю высоту до командной строки
// (строки сообщений), укорачивание панелей (Ctrl+Up) их не касается
function TFarView.DocHeight: Integer;
begin
  Result := OutBottom + 1;
end;

// Точка (пиксели окна) - в окне редактора / просмотра
function TFarView.InDocArea(AX, AY: Integer): Boolean;
var
  DocX, DocW: Integer;
begin
  Result := False;
  if not DocOpen or FPanelsHidden or (AY div FCellH >= DocHeight) then
    Exit;
  EditBounds(DocX, DocW);
  Result := FEditWide or ((AX div FCellW >= DocX) and
    (AX div FCellW < DocX + DocW));
end;

// Короче не укоротить: у панели должно остаться место под рамку,
// заголовок колонок, две строки имён, строку о файле и итог
function TFarView.MaxPanelCut: Integer;
const
  MinPanelRows = 8;
begin
  Result := OutBottom + 1 - MinPanelRows;
  if Result < 0 then
    Result := 0;
end;

// Ctrl+Up - панели короче на строку (ADelta = 1), Ctrl+Down - длиннее
procedure TFarView.ChangePanelCut(ADelta: Integer);
var
  NewCut: Integer;
begin
  NewCut := FPanelCut + ADelta;
  if NewCut > MaxPanelCut then
    NewCut := MaxPanelCut;
  if NewCut < 0 then
    NewCut := 0;
  if NewCut = FPanelCut then
    Exit;
  FPanelCut := NewCut;
  EnsureVisible(FPanels[0]);
  EnsureVisible(FPanels[1]);
  Invalidate;
end;

// Кейбар: на клавишу нужно 8 клеток (номер до 2 и подпись до 6). Не
// вмещаются 12 в строку - две строки по 6
function TFarView.KeyBarRows: Integer;
begin
  if FCols div 12 < 8 then
    Result := 2
  else
    Result := 1;
end;

// Строки имён: рамка сверху, заголовок колонок, (имена), разделитель,
// строка о файле, рамка снизу
function TFarView.FileRows: Integer;
begin
  Result := PanelHeight - 5;
  if Result < 1 then
    Result := 1;
end;

procedure TFarView.ColumnWidths(AWidth: Integer; var AFirst, ASecond: Integer);
var
  Inner: Integer;
begin
  Inner := AWidth - 2;            // без рамки слева и справа
  AFirst := (Inner - 1) div 2;    // одна клетка - разделитель колонок
  ASecond := Inner - 1 - AFirst;
  if AFirst < 0 then
    AFirst := 0;
  if ASecond < 0 then
    ASecond := 0;
end;

// Имён на экране панели (две колонки; список адресов FTP - одна)
function TFarView.PageSize(APanel: TFarPanel): Integer;
begin
  Result := FileRows * PanelColumns(APanel);
end;

procedure TFarView.EnsureVisible(APanel: TFarPanel);
var
  Capacity, MaxTop: Integer;
begin
  if APanel.Count = 0 then
  begin
    APanel.Cursor := 0;
    APanel.TopIndex := 0;
    Exit;
  end;
  if APanel.Cursor >= APanel.Count then
    APanel.Cursor := APanel.Count - 1;
  if APanel.Cursor < 0 then
    APanel.Cursor := 0;
  Capacity := PageSize(APanel);
  if APanel.Cursor < APanel.TopIndex then
    APanel.TopIndex := APanel.Cursor;
  if APanel.Cursor >= APanel.TopIndex + Capacity then
    APanel.TopIndex := APanel.Cursor - Capacity + 1;
  MaxTop := APanel.Count - Capacity;
  if MaxTop < 0 then
    MaxTop := 0;
  if APanel.TopIndex > MaxTop then
    APanel.TopIndex := MaxTop;
  if APanel.TopIndex < 0 then
    APanel.TopIndex := 0;
end;

// ---------------------------------------------------------------------------
//  Рисование
// ---------------------------------------------------------------------------

function TFarView.FitsMainFont(AText: PWideChar; ACount: Integer): Boolean;
var
  UsedDefault: BOOL;
  Buffer: array[0..255] of AnsiChar;
  Chunk: Integer;
begin
  Result := True;
  if FFontAlt = 0 then
    Exit;  // не Terminus: Lucida Console рисует всё сама
  while ACount > 0 do
  begin
    Chunk := ACount;
    if Chunk > 120 then
      Chunk := 120;
    UsedDefault := False;
    FarWideToMulti(1251, FarNoBestFit, AText, Chunk, Buffer, SizeOf(Buffer),
      nil, UsedDefault);
    if UsedDefault then
    begin
      Result := False;
      Exit;
    end;
    Inc(AText, Chunk);
    Dec(ACount, Chunk);
  end;
end;

procedure TFarView.FillCells(ACol, ARow, AWidth: Integer; ABack: TColor);
begin
  if AWidth <= 0 then
    Exit;
  FBuffer.Canvas.Brush.Style := bsSolid;
  FBuffer.Canvas.Brush.Color := ABack;
  FBuffer.Canvas.FillRect(Rect(ACol * FCellW, ARow * FCellH,
    (ACol + AWidth) * FCellW, (ARow + 1) * FCellH));
end;

procedure TFarView.PutText(ACol, ARow, AWidth: Integer;
  const AText: WideString; AFore, ABack: TColor);
var
  DrawDC: HDC;
  CharCount, CharIndex, StepIndex: Integer;
  CharPtr: PWideChar;
begin
  FillCells(ACol, ARow, AWidth, ABack);
  CharCount := Length(AText);
  if CharCount > AWidth then
    CharCount := AWidth;
  if CharCount <= 0 then
    Exit;
  if Length(FDx) < CharCount then
  begin
    SetLength(FDx, CharCount + 64);
    for StepIndex := 0 to High(FDx) do
      FDx[StepIndex] := FCellW;
  end;
  DrawDC := FBuffer.Canvas.Handle;
  SetBkMode(DrawDC, TRANSPARENT);
  SetTextAlign(DrawDC, TA_LEFT or TA_TOP);
  SetTextColor(DrawDC, ColorToRGB(AFore));
  CharPtr := PWideChar(AText);
  if FitsMainFont(CharPtr, CharCount) then
  begin
    SelectObject(DrawDC, FFontMain);
    FarExtTextOut(DrawDC, ACol * FCellW, ARow * FCellH + FTextTop, 0, nil,
      CharPtr, CharCount, @FDx[0]);
  end
  else
    for CharIndex := 0 to CharCount - 1 do
    begin
      if FitsMainFont(CharPtr, 1) then
        SelectObject(DrawDC, FFontMain)
      else
        SelectObject(DrawDC, FFontAlt);
      FarExtTextOut(DrawDC, (ACol + CharIndex) * FCellW,
        ARow * FCellH + FTextTop, 0, nil, CharPtr, 1, @FDx[0]);
      Inc(CharPtr);
    end;
end;

procedure TFarView.PutCentered(ACol, ARow, AWidth: Integer;
  const AText: WideString; AFore, ABack: TColor);
var
  TextLen: Integer;
begin
  TextLen := Length(AText);
  if TextLen > AWidth then
    TextLen := AWidth;
  if TextLen <= 0 then
    Exit;
  PutText(ACol + (AWidth - TextLen) div 2, ARow, TextLen, AText, AFore, ABack);
end;

// Двойная рамка панели, разделитель над строкой о файле и линия между
// колонками - линиями (в cp1251 нет псевдографики)
procedure TFarView.DrawFrame(AX0, AWidth, AHeight, AFirstCol,
  ASecondCol: Integer);
var
  LeftX, RightX, TopY, BottomY, SepY, ColX: Integer;
begin
  LeftX := AX0 * FCellW + FCellW div 2;
  RightX := (AX0 + AWidth - 1) * FCellW + FCellW div 2;
  TopY := FCellH div 2;
  BottomY := (AHeight - 1) * FCellH + FCellH div 2;
  SepY := (AHeight - 3) * FCellH + FCellH div 2;
  ColX := (AX0 + 1 + AFirstCol) * FCellW + FCellW div 2;

  with FBuffer.Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Pen.Color := FPal[fpPanelFrame];
    Brush.Style := bsClear;
    Rectangle(LeftX - 1, TopY - 1, RightX + 2, BottomY + 2);
    Rectangle(LeftX + 1, TopY + 1, RightX, BottomY);
    Brush.Style := bsSolid;
    MoveTo(LeftX + 1, SepY);
    LineTo(RightX, SepY);
    MoveTo(ColX, TopY + 1);
    LineTo(ColX, SepY);
    // Вторая граница колонок (список адресов FTP)
    if ASecondCol >= 0 then
    begin
      ColX := (AX0 + 1 + ASecondCol) * FCellW + FCellW div 2;
      MoveTo(ColX, TopY + 1);
      LineTo(ColX, SepY);
    end;
  end;
end;

procedure TFarView.DrawPanel(AIndex: Integer);
var
  Panel: TFarPanel;
  PanelX, PanelW, PanelH, FirstW, SecondW, Rows: Integer;
  ColumnIndex, RowIndex, ItemIndex, ColX, ColW, InnerW, NameW: Integer;
  Fore, Back: TColor;
  IsActive: Boolean;
  Title, ItemName, RightText, Totals, FreeText, SelText: WideString;
  CountText: WideString;
  TotalsLen, StartCol: Integer;
  SortLetter: string;
  HasRule: Boolean;
  RuleFore, RuleBack: TColor;
  HostW, HomeW, UserW: Integer;
begin
  Panel := FPanels[AIndex];
  PanelBounds(AIndex, PanelX, PanelW);
  PanelH := PanelHeight;
  FillCells(PanelX, 0, PanelW, FPal[fpPanelBack]);
  for RowIndex := 1 to PanelH - 1 do
    FillCells(PanelX, RowIndex, PanelW, FPal[fpPanelBack]);
  if (PanelW < 8) or (PanelH < 7) then
    Exit;

  IsActive := AIndex = FActive;
  ColumnWidths(PanelW, FirstW, SecondW);
  Rows := FileRows;
  InnerW := PanelW - 2;

  // Список адресов FTP: Host | Home | User, строка на адрес
  if Panel.FFtpMode = 1 then
    DrawFtpHosts(Panel, PanelX, PanelW, IsActive)
  else
  begin
    // Заголовки колонок
    PutCentered(PanelX + 1, 1, FirstW, 'Name', FPal[fpPanelHeader],
      FPal[fpPanelBack]);
    PutCentered(PanelX + 2 + FirstW, 1, SecondW, 'Name', FPal[fpPanelHeader],
      FPal[fpPanelBack]);

    // Имена: колонка за колонкой, сверху вниз
    for ColumnIndex := 0 to 1 do
    begin
      if ColumnIndex = 0 then
      begin
        ColX := PanelX + 1;
        ColW := FirstW;
      end
      else
      begin
        ColX := PanelX + 2 + FirstW;
        ColW := SecondW;
      end;
      for RowIndex := 0 to Rows - 1 do
      begin
        ItemIndex := Panel.TopIndex + ColumnIndex * Rows + RowIndex;
        if ItemIndex >= Panel.Count then
          Break;
        with Panel.FItems[ItemIndex] do
        begin
          // Раскраска по расширению - только у файлов
          Back := FPal[fpPanelBack];
          HasRule := not IsDir and RuleColors(Name, RuleFore, RuleBack);
          if HasRule and (RuleBack <> clNone) then
            Back := RuleBack;
          if Selected then
            Fore := FPal[fpPanelSelected]
          else if IsDir then
            Fore := FPal[fpPanelDir]
          else if HasRule then
            Fore := RuleFore
          else
            Fore := FPal[fpPanelText];
          if IsActive and (ItemIndex = Panel.Cursor) then
          begin
            Back := FPal[fpPanelCursorBack];
            if not Selected then
              Fore := FPal[fpPanelCursorText];
          end;
          PutText(ColX, 2 + RowIndex, ColW, FarFitName(Name, ColW), Fore, Back);
        end;
      end;
    end;
  end;

  // Строка о файле под курсором
  if (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) then
    with Panel.FItems[Panel.Cursor] do
    begin
      if IsUp then
        RightText := 'Up'
      else if Panel.FFtpMode = 1 then
        RightText := ''
      else if IsDir and DirSizeKnown then
      begin
        // F3: 'файлов N, папок M   1 234 байт'; не помещается с именем -
        // только размер
        RightText := WideString(FarGroupDigits(Size)) + WideString(' байт');
        CountText := WideString('файлов ') + WideString(IntToStr(DirFiles)) +
          WideString(', папок ') + WideString(IntToStr(DirDirs)) + '   ';
        if Length(CountText) + Length(RightText) + FarMinNameW < InnerW then
          RightText := CountText + RightText;
      end
      else if IsDir then
      begin
        // Папка: время создания (нет его или не помещается - просто Folder)
        RightText := 'Folder';
        if ((CreateTime.dwLowDateTime <> 0) or
            (CreateTime.dwHighDateTime <> 0)) and
           (Length(RightText) + 26 + FarMinNameW < InnerW) then
          RightText := RightText + '  Created ' +
            WideString(FarFileDate(CreateTime));
      end
      else
      begin
        // Размер, время создания и изменения; не помещается с именем -
        // размер и время изменения
        // (у файлов архива и FTP времени создания нет - тоже как раньше)
        RightText := WideString(IntToStr(Size)) + '  Created ' +
          WideString(FarFileDate(CreateTime)) + '  Modified ' +
          WideString(FarFileDate(WriteTime));
        if (Length(RightText) + FarMinNameW >= InnerW) or
           ((CreateTime.dwLowDateTime = 0) and
            (CreateTime.dwHighDateTime = 0)) then
          RightText := WideString(IntToStr(Size)) + ' ' +
            WideString(FarFileDate(WriteTime));
      end;
      if Length(RightText) > InnerW then
        RightText := '';
      NameW := InnerW - Length(RightText) - 1;
      if IsUp then
        ItemName := '..'
      else if (Panel.FFtpMode = 1) and (OrigIndex >= 0) and
              (OrigIndex <= High(FFtpHosts)) then
      begin
        // Адрес: описание, нет его - адрес целиком
        ItemName := FFtpHosts[OrigIndex].Description;
        if ItemName = '' then
          ItemName := FarFtpHostUrl(FFtpHosts[OrigIndex]) +
            FFtpHosts[OrigIndex].Home;
      end
      else
        ItemName := Name;
      PutText(PanelX + 1, PanelH - 2, NameW, FarFitName(ItemName, NameW),
        FPal[fpPanelText], FPal[fpPanelBack]);
      PutText(PanelX + 1 + InnerW - Length(RightText), PanelH - 2,
        Length(RightText), RightText, FPal[fpPanelText],
        FPal[fpPanelBack]);
    end;

  if Panel.FFtpMode = 1 then
  begin
    FtpHostColumns(PanelW, HostW, HomeW, UserW);
    DrawFrame(PanelX, PanelW, PanelH, HostW, HostW + 1 + HomeW);
  end
  else
    DrawFrame(PanelX, PanelW, PanelH, FirstW);

  // Буква сортировки в левом верхнем углу
  SortLetter := Copy(FarSortLetters, Ord(Panel.FSortMode) + 1, 1);
  if Panel.FSortReverse then
    SortLetter := UpperCase(SortLetter);
  PutText(PanelX + 1, 0, 1, SortLetter, FPal[fpPanelText],
    FPal[fpPanelBack]);

  // Заголовок - путь; у активной панели - цветом курсора
  Title := Panel.DisplayPath;
  Title := FarStripSlash(Title);
  Title := ' ' + FarFitPath(Title, PanelW - 6) + ' ';
  if IsActive then
    PutCentered(PanelX, 0, PanelW, Title, FPal[fpPanelCursorText],
      FPal[fpPanelCursorBack])
  else
    PutCentered(PanelX, 0, PanelW, Title, FPal[fpPanelText],
      FPal[fpPanelBack]);

  // Выделенные - на разделителе
  if Panel.SelCount > 0 then
  begin
    SelText := ' ' + FarGroupDigits(Panel.SelBytes) + ' bytes in ' +
      IntToStr(Panel.SelCount) + ' files ';
    PutCentered(PanelX + 1, PanelH - 3, InnerW, SelText, FPal[fpPanelSelected],
      FPal[fpPanelCursorBack]);
  end;

  // Внизу: байты в файлах (число файлов) и свободно на диске
  Totals := ' ' + FarGroupDigits(Panel.FFileBytes) + ' (' +
    IntToStr(Panel.FFileCount) + ') ';
  if Panel.FFreeKnown then
    FreeText := ' ' + FarGroupDigits(Panel.FFreeBytes) + ' '
  else
    FreeText := '';
  TotalsLen := Length(Totals);
  if FreeText <> '' then
    Inc(TotalsLen, Length(FreeText) + 2);
  if TotalsLen > InnerW then
  begin
    FreeText := '';
    TotalsLen := Length(Totals);
  end;
  if TotalsLen <= InnerW then
  begin
    StartCol := PanelX + (PanelW - TotalsLen) div 2;
    PutText(StartCol, PanelH - 1, Length(Totals), Totals,
      FPal[fpPanelText], FPal[fpPanelBack]);
    if FreeText <> '' then
      PutText(StartCol + Length(Totals) + 2, PanelH - 1, Length(FreeText),
        FreeText, FPal[fpPanelText], FPal[fpPanelBack]);
  end;
end;

// ---------------------------------------------------------------------------
// Панель Information (Ctrl+L), как в FAR
// ---------------------------------------------------------------------------

function TFarView.PanelAtX(AX: Integer): Integer;
begin
  if FSingle >= 0 then
    Result := FSingle
  else if AX div FCellW < LeftPanelWidth then
    Result := 0
  else
    Result := 1;
end;

// Ctrl+L: панель Information на месте другой панели; уже есть - убрать
procedure TFarView.ToggleInfoPanel;
begin
  if FInfoPanel >= 0 then
    FInfoPanel := -1
  else if FSingle >= 0 then
  begin
    Status(FarProduct + ': Ctrl+L - при двух панелях');
    Exit;
  end
  else
  begin
    FInfoPanel := 1 - FActive;
    FInfoValid := False;
  end;
  Invalidate;
end;

// Тип диска по корню: 'Fixed disk' и т.д., как в FAR
function FarDriveTypeText(const ARoot: WideString): WideString;
begin
  case FarGetDriveType(PWideChar(ARoot)) of
    DRIVE_REMOVABLE:
      Result := 'Removable disk';
    DRIVE_FIXED:
      Result := 'Fixed disk';
    DRIVE_REMOTE:
      Result := 'Network drive';
    DRIVE_CDROM:
      Result := 'CD-ROM';
    DRIVE_RAMDISK:
      Result := 'RAM disk';
  else
    Result := 'Disk';
  end;
end;

// Текст файла описания папки: BOM UTF-8 / UTF-16, иначе UTF-8, если байты
// им читаются, иначе OEM (File_Id.diz, Descript.ion, DirInfo - из DOS) или
// ANSI. Читается не больше 64 КБ
function FarReadDescText(const AFileName: WideString;
  AOem: Boolean): WideString;
const
  FarDescMaxBytes = 65536;
  FarMbErrInvalidChars = 8;
var
  FileHandle: THandle;
  FileSize, ReadCount: DWORD;
  Bytes: string;
  WideLen, CodePage: Integer;
begin
  Result := '';
  FileHandle := FarCreateFile(PWideChar(AFileName), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);
  if FileHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    FileSize := GetFileSize(FileHandle, nil);
    if FileSize = $FFFFFFFF then
      Exit;
    if FileSize > FarDescMaxBytes then
      FileSize := FarDescMaxBytes;
    SetLength(Bytes, FileSize);
    ReadCount := 0;
    if (FileSize > 0) and not ReadFile(FileHandle, Bytes[1], FileSize,
       ReadCount, nil) then
      Exit;
    SetLength(Bytes, ReadCount);
  finally
    CloseHandle(FileHandle);
  end;
  if Bytes = '' then
    Exit;
  // UTF-16 LE с BOM
  if (Length(Bytes) >= 2) and (Bytes[1] = #$FF) and (Bytes[2] = #$FE) then
  begin
    WideLen := (Length(Bytes) - 2) div 2;
    SetLength(Result, WideLen);
    if WideLen > 0 then
      Move(Bytes[3], Result[1], WideLen * 2);
    Exit;
  end;
  // UTF-8 с BOM - BOM убрать
  if (Length(Bytes) >= 3) and (Bytes[1] = #$EF) and (Bytes[2] = #$BB) and
     (Bytes[3] = #$BF) then
  begin
    Delete(Bytes, 1, 3);
    CodePage := CP_UTF8;
  end
  else
  begin
    CodePage := CP_UTF8;
    if FarMultiToWide(CP_UTF8, FarMbErrInvalidChars, PAnsiChar(Bytes),
       Length(Bytes), nil, 0) <= 0 then
      if AOem then
        CodePage := CP_OEMCP
      else
        CodePage := CP_ACP;
  end;
  if Bytes = '' then
    Exit;
  WideLen := FarMultiToWide(CodePage, 0, PAnsiChar(Bytes), Length(Bytes),
    nil, 0);
  if WideLen <= 0 then
    Exit;
  SetLength(Result, WideLen);
  FarMultiToWide(CodePage, 0, PAnsiChar(Bytes), Length(Bytes),
    PWideChar(Result), WideLen);
end;

// Сведения для панели Information: имя компьютера и пользователя (один
// раз), диск папки APath (AHasDisk = False - FTP) и файл описания папки
procedure TFarView.InfoCollect(const APath: WideString; AHasDisk: Boolean);
const
  FarDescMasks: array[0..4] of string = ('DirInfo', 'File_Id.diz',
    'Descript.ion', 'ReadMe.*', 'Read.Me');
var
  NameBuf: array[0..MAX_PATH] of WideChar;
  FsBuf: array[0..MAX_PATH] of WideChar;
  NameSize: DWORD;
  Root, FsName, DiskName, DescText, LineText: WideString;
  Serial, MaxComponent, FsFlags: DWORD;
  FreeAvail, TotalBytes, TotalFree: Int64;
  OldMode: UINT;
  MaskIndex, CharIndex, LineCount: Integer;
  FindData: TFarFindData;
  FindHandle: THandle;
  LowerName: WideString;
begin
  FInfoValid := True;
  FInfoPath := APath;
  if FInfoComputer = '' then
  begin
    NameSize := MAX_PATH;
    if FarGetComputerName(NameBuf, NameSize) then
      FInfoComputer := NameBuf;
    NameSize := MAX_PATH;
    if FarGetUserName(NameBuf, NameSize) then
      FInfoUser := NameBuf;
  end;

  FInfoHasDisk := AHasDisk and (APath <> '');
  FInfoDiskTitle := '';
  FInfoSizeKnown := False;
  FInfoTotalBytes := 0;
  FInfoFreeBytes := 0;
  FInfoLabel := '';
  FInfoSerial := '';
  FInfoDescName := '';
  SetLength(FInfoDescLines, 0);
  if not FInfoHasDisk then
    Exit;

  OldMode := FarSetErrorMode(SEM_FAILCRITICALERRORS);
  try
    Root := FarRootOf(APath);
    // 'D:\' -> 'D:'; '\\server\share\' - без '\' на конце
    DiskName := FarStripSlash(Root);
    if (Length(DiskName) = 3) and (DiskName[2] = ':') then
      DiskName := Copy(DiskName, 1, 2);
    FsName := '';
    Serial := 0;
    MaxComponent := 0;
    FsFlags := 0;
    NameBuf[0] := #0;
    FsBuf[0] := #0;
    if FarGetVolumeInfo(PWideChar(Root), NameBuf, MAX_PATH, @Serial,
       @MaxComponent, @FsFlags, FsBuf, MAX_PATH) then
    begin
      FInfoLabel := NameBuf;
      FsName := FsBuf;
      FInfoSerial := WideString(IntToHex(Serial shr 16, 4) + '-' +
        IntToHex(Serial and $FFFF, 4));
    end;
    FInfoDiskTitle := FarDriveTypeText(Root) + ' ' + DiskName;
    if FsName <> '' then
      FInfoDiskTitle := FInfoDiskTitle + ' (' + FsName + ')';
    if FarDiskFree(PWideChar(APath), @FreeAvail, @TotalBytes, @TotalFree) then
    begin
      FInfoSizeKnown := True;
      FInfoTotalBytes := TotalBytes;
      FInfoFreeBytes := FreeAvail;
    end;

    // Файл описания папки: первый по списку масок
    for MaskIndex := Low(FarDescMasks) to High(FarDescMasks) do
    begin
      FindHandle := FarFindFirst(PWideChar(FarWithSlash(APath) +
        WideString(FarDescMasks[MaskIndex])), FindData);
      if FindHandle = INVALID_HANDLE_VALUE then
        Continue;
      repeat
        if FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY = 0 then
        begin
          FInfoDescName := FindData.cFileName;
          Break;
        end;
      until not FarFindNext(FindHandle, FindData);
      Windows.FindClose(FindHandle);
      if FInfoDescName <> '' then
        Break;
    end;
  finally
    FarSetErrorMode(OldMode);
  end;
  if FInfoDescName = '' then
    Exit;

  LowerName := WideString(LowerCase(string(FInfoDescName)));
  DescText := FarReadDescText(FarWithSlash(APath) + FInfoDescName,
    (LowerName = 'file_id.diz') or (LowerName = 'descript.ion') or
    (LowerName = 'dirinfo'));
  // На строки: CR LF / LF, табуляция - пробелы
  LineCount := 0;
  LineText := '';
  for CharIndex := 1 to Length(DescText) + 1 do
  begin
    if (CharIndex > Length(DescText)) or (DescText[CharIndex] = #10) then
    begin
      if (CharIndex <= Length(DescText)) or (LineText <> '') then
      begin
        SetLength(FInfoDescLines, LineCount + 1);
        FInfoDescLines[LineCount] := LineText;
        Inc(LineCount);
      end;
      LineText := '';
    end
    else if DescText[CharIndex] = #9 then
      LineText := LineText + '    '
    else if DescText[CharIndex] >= ' ' then
      LineText := LineText + DescText[CharIndex];
  end;
end;

procedure TFarView.DrawInfoPanel(AIndex: Integer);
type
  TFarInfoSep = record
    Row: Integer;
    Title: WideString;
  end;
var
  Source: TFarPanel;
  PanelX, PanelW, PanelH, InnerW, Row, RowIndex, LineIndex: Integer;
  Seps: array of TFarInfoSep;
  SepIndex: Integer;
  MemStatus: TFarMemoryStatusEx;
  MemKnown: Boolean;
  InstalledKb: Int64;
  InstalledFunc: function(var ATotalKb: Int64): BOOL; stdcall;
  LeftX, RightX, TopY, BottomY, LineY: Integer;
  Title: WideString;
  IsActive: Boolean;

  // Строка 'подпись ..... значение' (значение - прижато вправо)
  procedure InfoLine(const ACaption, AValue: WideString);
  var
    ValueLen: Integer;
  begin
    if Row >= PanelH - 1 then
      Exit;
    PutText(PanelX + 2, Row, InnerW - 2, ACaption, FPal[fpPanelText],
      FPal[fpPanelBack]);
    ValueLen := Length(AValue);
    if ValueLen > InnerW - 2 then
      ValueLen := InnerW - 2;
    if ValueLen > 0 then
      PutText(PanelX + PanelW - 2 - ValueLen, Row, ValueLen,
        Copy(AValue, Length(AValue) - ValueLen + 1, ValueLen),
        FPal[fpPanelSelected], FPal[fpPanelBack]);
    Inc(Row);
  end;

  // Разделитель с заголовком посередине (линия рисуется после текста)
  procedure InfoSep(const ATitle: WideString);
  begin
    if Row >= PanelH - 1 then
      Exit;
    SetLength(Seps, Length(Seps) + 1);
    Seps[High(Seps)].Row := Row;
    Seps[High(Seps)].Title := ATitle;
    Inc(Row);
  end;

  function Bytes(AValue: Int64): WideString;
  begin
    Result := WideString(FarGroupDigits(AValue));
  end;

begin
  PanelBounds(AIndex, PanelX, PanelW);
  PanelH := PanelHeight;
  for RowIndex := 0 to PanelH - 1 do
    FillCells(PanelX, RowIndex, PanelW, FPal[fpPanelBack]);
  if (PanelW < 8) or (PanelH < 7) then
    Exit;
  InnerW := PanelW - 2;
  IsActive := AIndex = FActive;

  Source := FPanels[1 - AIndex];
  if not FInfoValid or (FInfoPath <> Source.Path) or
     (FInfoHasDisk = Source.IsFtp) then
    InfoCollect(Source.Path, not Source.IsFtp);

  Row := 1;
  SetLength(Seps, 0);
  InfoLine('Computer name', FInfoComputer);
  InfoLine('User name', FInfoUser);

  if FInfoHasDisk then
  begin
    InfoSep(FInfoDiskTitle);
    if FInfoSizeKnown then
    begin
      InfoLine('Total bytes', Bytes(FInfoTotalBytes));
      InfoLine('Free bytes', Bytes(FInfoFreeBytes));
    end
    else
    begin
      InfoLine('Total bytes', '');
      InfoLine('Free bytes', '');
    end;
    InfoLine('Volume label', FInfoLabel);
    InfoLine('Serial number', FInfoSerial);
  end;

  // Память - при каждой перерисовке (вызов дешёвый)
  FillChar(MemStatus, SizeOf(MemStatus), 0);
  MemStatus.dwLength := SizeOf(MemStatus);
  MemKnown := FarMemoryStatus(MemStatus);
  InstalledKb := 0;
  {$IFNDEF UNIX}
  // GetPhysicallyInstalledSystemMemory - с Vista SP1, на XP её нет
  @InstalledFunc := GetProcAddress(GetModuleHandle('kernel32.dll'),
    'GetPhysicallyInstalledSystemMemory');
  if Assigned(InstalledFunc) and not InstalledFunc(InstalledKb) then
    InstalledKb := 0;
  {$ELSE}
  InstalledFunc := nil;
  {$ENDIF}
  InfoSep('Memory');
  if MemKnown then
  begin
    InfoLine('Memory load', WideString(IntToStr(MemStatus.dwMemoryLoad)) +
      '%');
    if InstalledKb > 0 then
      InfoLine('Installed memory', Bytes(InstalledKb * 1024));
    InfoLine('Total memory', Bytes(MemStatus.ullTotalPhys));
    InfoLine('Free memory', Bytes(MemStatus.ullAvailPhys));
    InfoLine('Total virtual', Bytes(MemStatus.ullTotalVirtual));
    InfoLine('Free virtual', Bytes(MemStatus.ullAvailVirtual));
    InfoLine('Total paging file', Bytes(MemStatus.ullTotalPageFile));
    InfoLine('Free paging file', Bytes(MemStatus.ullAvailPageFile));
  end;

  // Файл описания папки
  if FInfoHasDisk then
  begin
    if FInfoDescName <> '' then
    begin
      InfoSep(FInfoDescName);
      for LineIndex := 0 to High(FInfoDescLines) do
      begin
        if Row >= PanelH - 1 then
          Break;
        PutText(PanelX + 2, Row, InnerW - 2,
          FarFitName(FInfoDescLines[LineIndex], InnerW - 2),
          FPal[fpPanelText], FPal[fpPanelBack]);
        Inc(Row);
      end;
    end
    else
    begin
      InfoSep('');
      if Row < PanelH - 1 then
        PutText(PanelX + 2, Row, InnerW - 2,
          'Folder description file is absent', FPal[fpPanelText],
          FPal[fpPanelBack]);
    end;
  end;

  // Рамка и разделители - линиями, как у панели файлов
  LeftX := PanelX * FCellW + FCellW div 2;
  RightX := (PanelX + PanelW - 1) * FCellW + FCellW div 2;
  TopY := FCellH div 2;
  BottomY := (PanelH - 1) * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Pen.Color := FPal[fpPanelFrame];
    Brush.Style := bsClear;
    Rectangle(LeftX - 1, TopY - 1, RightX + 2, BottomY + 2);
    Rectangle(LeftX + 1, TopY + 1, RightX, BottomY);
    Brush.Style := bsSolid;
    for SepIndex := 0 to High(Seps) do
    begin
      LineY := Seps[SepIndex].Row * FCellH + FCellH div 2;
      MoveTo(LeftX + 1, LineY);
      LineTo(RightX, LineY);
    end;
  end;
  for SepIndex := 0 to High(Seps) do
    if Seps[SepIndex].Title <> '' then
      PutCentered(PanelX + 1, Seps[SepIndex].Row, InnerW,
        ' ' + FarFitName(Seps[SepIndex].Title, InnerW - 4) + ' ',
        FPal[fpPanelText], FPal[fpPanelBack]);

  // Заголовок; у активной панели - цветом курсора
  Title := ' Information ';
  if IsActive then
    PutCentered(PanelX, 0, PanelW, Title, FPal[fpPanelCursorText],
      FPal[fpPanelCursorBack])
  else
    PutCentered(PanelX, 0, PanelW, Title, FPal[fpPanelText],
      FPal[fpPanelBack]);
end;

procedure TFarView.DrawKeyBar;
var
  KeyIndex, SlotW, SlotCol, LabelW, RowCount, PerRow, KeyRow, SlotIndex: Integer;
  Number, KeyLabel: string;
  AltDown, CtrlDown, ShiftDown: Boolean;
begin
  RowCount := KeyBarRows;
  if FRows < RowCount then
    Exit;
  AltDown := GetKeyState(VK_MENU) < 0;
  CtrlDown := GetKeyState(VK_CONTROL) < 0;
  ShiftDown := GetKeyState(VK_SHIFT) < 0;
  PerRow := 12 div RowCount;
  for KeyRow := FRows - RowCount to FRows - 1 do
    FillCells(0, KeyRow, FCols, FPal[fpKeyNumBack]);
  SlotW := FCols div PerRow;
  if SlotW < 3 then
    Exit;
  for KeyIndex := 0 to 11 do
  begin
    KeyRow := FRows - RowCount + KeyIndex div PerRow;
    SlotIndex := KeyIndex mod PerRow;
    SlotCol := SlotIndex * SlotW;
    if FHelp <> nil then
    begin
      if AltDown then
        KeyLabel := FarHelpBarAlt[KeyIndex]
      else if CtrlDown or ShiftDown then
        KeyLabel := ''
      else
        KeyLabel := FarHelpBarNormal[KeyIndex];
    end
    else if ViewerActive then
      KeyLabel := ViewKeyLabel(KeyIndex, ShiftDown, CtrlDown, AltDown)
    else if EditorActive then
    begin
      // Редактор: свои подписи
      if AltDown then
        KeyLabel := FarEdKeysAlt[KeyIndex]
      else if CtrlDown then
        KeyLabel := ''
      else if ShiftDown then
        KeyLabel := FarEdKeysShift[KeyIndex]
      else
        KeyLabel := FarEdKeysNormal[KeyIndex];
    end
    else if AltDown then
      KeyLabel := FarKeysAlt[KeyIndex]
    else if CtrlDown then
      KeyLabel := FarKeysCtrl[KeyIndex]
    else if ShiftDown then
      KeyLabel := FarKeysShift[KeyIndex]
    else
      KeyLabel := FarKeysNormal[KeyIndex];
    Number := IntToStr(KeyIndex + 1);
    LabelW := SlotW - Length(Number);
    if SlotIndex = PerRow - 1 then
      LabelW := FCols - SlotCol - Length(Number);  // последняя - до края
    PutText(SlotCol, KeyRow, Length(Number), Number, FPal[fpKeyNum],
      FPal[fpKeyNumBack]);
    PutText(SlotCol + Length(Number), KeyRow, LabelW, KeyLabel, FPal[fpKeyText],
      FPal[fpKeyBack]);
  end;
end;

procedure TFarView.Paint;
var
  OldFont: HFONT;
begin
  if (FBuffer.Width <> ClientWidth) or (FBuffer.Height <> ClientHeight) then
  begin
    FBuffer.Width := ClientWidth;
    FBuffer.Height := ClientHeight;
  end;
  if (FCols <> ClientWidth div FCellW) or (FRows <> ClientHeight div FCellH) then
    UpdateGrid;
  OldFont := SelectObject(FBuffer.Canvas.Handle, FFontMain);
  try
    FBuffer.Canvas.Brush.Style := bsSolid;
    FBuffer.Canvas.Brush.Color := FPal[fpCmdBack];
    FBuffer.Canvas.FillRect(Rect(0, 0, ClientWidth, ClientHeight));
    if (FCols >= 20) and (FRows >= 8) then
    begin
      // Вывод команд: под панелями, а спрятаны панели (Ctrl+O) - всё окно
      if FPanelsHidden then
        DrawOutput(0, OutBottom)
      else
      begin
        // Редактор (F4) - вместо своей панели или обеих
        // Панель Information (Ctrl+L) - вместо своей панели
        if not EditorShown(0) then
          if FInfoPanel = 0 then
            DrawInfoPanel(0)
          else
            DrawPanel(0);
        if not EditorShown(1) then
          if FInfoPanel = 1 then
            DrawInfoPanel(1)
          else
            DrawPanel(1);
        // Вывод команд под панелями - до редактора: тот во всю высоту
        // и закрывает вывод в своей части окна
        if PanelHeight <= OutBottom then
          DrawOutput(PanelHeight, OutBottom);
        if FEditor <> nil then
          DrawEditor;
        if FViewer <> nil then
          DrawViewer;
      end;
      if FMessageLine then
        DrawMessageLine;
      DrawCmdLine;
      DrawKeyBar;
      if FFindOpen then
        DrawFind;
      if FMenuKind <> fmNone then
        DrawMenu;
      if FFtpConnPanel >= 0 then
        DrawFtpConnecting;
      // Окно хода - под окнами ошибок и вопросов операции
      if OpShown then
        DrawOpProgress;
      if FDlgKind <> fdNone then
        DrawDialog;
      if FPickOpen then
        DrawPick;
      if FSwOpen then
        DrawSchemeWin;
      if FHelp <> nil then
        DrawHelp;
    end;
  finally
    SelectObject(FBuffer.Canvas.Handle, OldFont);
  end;
  Canvas.Draw(0, 0, FBuffer);
  if Assigned(FOnPainted) then
    FOnPainted(Self);
end;

procedure TFarView.Resize;
begin
  inherited Resize;
  UpdateGrid;
  Invalidate;
end;

procedure TFarView.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFarView.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS or DLGC_WANTTAB or DLGC_WANTCHARS or
                    DLGC_WANTALLKEYS;
end;

procedure TFarView.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TFarView.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  FShiftSelActive := False;
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Мышь
// ---------------------------------------------------------------------------

function TFarView.ItemAt(AX, AY: Integer;
  var APanelIndex, AItemIndex: Integer): Boolean;
var
  Col, Row, PanelX, PanelW, FirstW, SecondW, Column: Integer;
begin
  Result := False;
  AItemIndex := -1;
  Col := AX div FCellW;
  Row := AY div FCellH;
  if FSingle >= 0 then
    APanelIndex := FSingle
  else if Col < LeftPanelWidth then
    APanelIndex := 0
  else
    APanelIndex := 1;
  PanelBounds(APanelIndex, PanelX, PanelW);
  ColumnWidths(PanelW, FirstW, SecondW);
  if (Row < 2) or (Row >= 2 + FileRows) then
    Exit;
  // Список адресов FTP: строка на адрес во всю ширину
  if FPanels[APanelIndex].FFtpMode = 1 then
  begin
    if (Col <= PanelX) or (Col >= PanelX + PanelW - 1) then
      Exit;
    AItemIndex := FPanels[APanelIndex].TopIndex + Row - 2;
    Result := AItemIndex < FPanels[APanelIndex].Count;
    Exit;
  end;
  if (Col > PanelX) and (Col <= PanelX + FirstW) then
    Column := 0
  else if (Col > PanelX + 1 + FirstW) and (Col < PanelX + PanelW - 1) then
    Column := 1
  else
    Exit;
  AItemIndex := FPanels[APanelIndex].TopIndex + Column * FileRows + Row - 2;
  Result := AItemIndex < FPanels[APanelIndex].Count;
end;

procedure TFarView.MouseDown(Button: TMouseButton; Shift: TShiftState;
  PosX, PosY: Integer);
var
  PanelIndex, ItemIndex: Integer;
  HasItem: Boolean;
  EditX0, EditW0: Integer;
begin
  inherited MouseDown(Button, Shift, PosX, PosY);
  CaretRestart;
  EditX0 := 0;
  EditW0 := 0;
  // Окно хода операции без окна вопроса: щелчки ждут конца операции
  if OpShown and (FDlgKind = fdNone) and (FHelp = nil) then
    Exit;
  if DocOpen then
    EditBounds(EditX0, EditW0);
  if CanFocus and not Focused then
    SetFocus;
  // Справка: щелчки - только ей
  if FHelp <> nil then
  begin
    if Button = mbLeft then
      HelpMouse(PosX, PosY);
    Invalidate;
    Exit;
  end;
  // Окно выбора цвета: щелчки - только ему
  if FPickOpen then
  begin
    if Button = mbLeft then
      PickMouse(PosX, PosY);
    Invalidate;
    Exit;
  end;
  // Окно Schemes: щелчки - только ему
  if FSwOpen then
  begin
    if Button = mbLeft then
      SwMouse(PosX, PosY);
    Invalidate;
    Exit;
  end;
  // Открыто меню: щелчок по пункту выбирает его, мимо меню - закрывает
  if FMenuKind <> fmNone then
  begin
    ItemIndex := MenuItemAt(PosX, PosY);
    if ItemIndex >= 0 then
      MenuActivate(ItemIndex)
    else
      MenuClose;
    Invalidate;
    Exit;
  end;
  // Открыт диалог: щелчок по его кнопке нажимает её, панели не трогаем
  if FDlgKind <> fdNone then
  begin
    // Открыт список поля: щелчок по нему выбирает, мимо - закрывает
    if FDlgDrop >= 0 then
    begin
      if (Button = mbLeft) and DlgDropMouse(PosX, PosY) then
      begin
        Invalidate;
        Exit;
      end;
      FDlgDrop := -1;
    end;
    if (Button = mbLeft) and (Length(FDlgRows) > 0) and
       (PosY div FCellH >= FDlgRowsTop) and
       (PosY div FCellH < FDlgRowsTop + Length(FDlgRows)) then
    begin
      DlgRowsMouse(PosX, PosY);
      // Двойной щелчок по полю - выделить слово
      if (ssDouble in Shift) and DlgRowIsEdit and (FDlgDrop < 0) and
         (PosX div FCellW >= DlgRowFieldLeft(FDlgRow)) then
        DlgRowsDblClick;
    end
    else if (Button = mbLeft) and (PosY div FCellH = FDlgButtonRow) then
      for ItemIndex := 0 to High(FDlgButtonCol) do
        if (PosX div FCellW >= FDlgButtonCol[ItemIndex]) and
           (PosX div FCellW < FDlgButtonCol[ItemIndex] +
                           Length(FDlgButtons[ItemIndex]) + 4) then
        begin
          DlgActivate(ItemIndex);
          Break;
        end;
    Invalidate;
    Exit;
  end;
  // Окно найденного (Alt+F7)
  if FFindOpen then
  begin
    if Button = mbLeft then
      FindMouse(PosX, PosY);
    Invalidate;
    Exit;
  end;
  // Щелчок по приглашению командной строки - путь активной панели в буфер
  if (Button = mbLeft) and not InDocArea(PosX, PosY) and
     PromptClickAt(PosX, PosY) then
  begin
    CopyPathToClipboard(Copy(PromptText, 1, Length(PromptText) - 1));
    Invalidate;
    Exit;
  end;
  // Панели спрятаны или щелчок ниже панелей (вывод, командная строка);
  // редактор и просмотр - во всю высоту
  if FPanelsHidden or ((PosY div FCellH >= PanelHeight) and
     not InDocArea(PosX, PosY)) then
  begin
    Invalidate;
    Exit;
  end;
  // Просмотр (F3): щелчок - перейти в него
  if (FViewer <> nil) and (FEditWide or
     ((PosX div FCellW >= EditX0) and (PosX div FCellW < EditX0 + EditW0))) then
  begin
    FActive := FEditPanel;
    Invalidate;
    Exit;
  end;
  // Редактор (F4): каретка под мышь, Shift - выделение до неё
  if (FEditor <> nil) and (FEditWide or
     ((PosX div FCellW >= EditX0) and (PosX div FCellW < EditX0 + EditW0))) then
  begin
    FActive := FEditPanel;
    if Button = mbLeft then
    begin
      EditMouse(PosX, PosY, ssShift in Shift, False);
      FEditDragging := True;
    end;
    Invalidate;
    Exit;
  end;
  // Щелчок по панели Information (Ctrl+L) - она активная, и только
  if (FInfoPanel >= 0) and (PanelAtX(PosX) = FInfoPanel) then
  begin
    FActive := FInfoPanel;
    Invalidate;
    Exit;
  end;
  // Щелчок по заголовку панели - её путь в буфер, панель - активная
  if (Button = mbLeft) and TitleClickAt(PosX, PosY, PanelIndex) then
  begin
    FActive := PanelIndex;
    CopyPathToClipboard(FarStripSlash(FPanels[PanelIndex].DisplayPath));
    Invalidate;
    Exit;
  end;
  HasItem := ItemAt(PosX, PosY, PanelIndex, ItemIndex);
  FActive := PanelIndex;
  if HasItem then
  begin
    FPanels[PanelIndex].Cursor := ItemIndex;
    // Правая кнопка - выделить / снять, как в FAR
    if Button = mbRight then
      FPanels[PanelIndex].SetSelected(ItemIndex,
        not FPanels[PanelIndex].FItems[ItemIndex].Selected);
  end;
  Invalidate;
end;

{$IFDEF UNIX}
procedure TFarView.KeyUp(var Key: Word; Shift: TShiftState);
var
  KeyMsg: TMsg;
begin
  inherited KeyUp(Key, Shift);
  FillChar(KeyMsg, SizeOf(KeyMsg), 0);
  KeyMsg.hwnd := Handle;
  if (ssAlt in Shift) or (Key = VK_MENU) then
    KeyMsg.message := WM_SYSKEYUP
  else
    KeyMsg.message := WM_KEYUP;
  KeyMsg.wParam := Key;
  if KeyMessage(KeyMsg) then
    Key := 0;
end;

procedure TFarView.UTF8KeyPress(var UTF8Key: TUTF8Char);
var
  CharMsg: TMsg;
  WideText: WideString;
begin
  inherited UTF8KeyPress(UTF8Key);
  WideText := UTF8Decode(UTF8Key);
  if Length(WideText) <> 1 then
    Exit;
  FillChar(CharMsg, SizeOf(CharMsg), 0);
  CharMsg.hwnd := Handle;
  CharMsg.message := WM_CHAR;
  CharMsg.wParam := Ord(WideText[1]);
  if KeyMessage(CharMsg) then
    UTF8Key := '';
end;
{$ENDIF}

procedure TFarView.DblClick;
var
  PanelIndex, ItemIndex: Integer;
  CursorPos: TPoint;
begin
  inherited DblClick;
  if (FHelp <> nil) or (FDlgKind <> fdNone) or (FMenuKind <> fmNone) or
     OpShown then
    Exit;
  // Окно найденного: двойной щелчок по файлу - Go to
  if FFindOpen then
  begin
    CursorPos := ScreenToClient(Mouse.CursorPos);
    if (CursorPos.Y div FCellH >= FFindListTop) and
       (CursorPos.Y div FCellH < FFindListTop + FindListRows) then
      FindGoTo;
    Exit;
  end;
  CursorPos := ScreenToClient(Mouse.CursorPos);
  if FPanelsHidden or (CursorPos.Y div FCellH >= PanelHeight) then
    Exit;
  // В редакторе и просмотре двойной щелчок файлы не открывает
  if EditorShown(FActive) then
    Exit;
  if ItemAt(CursorPos.X, CursorPos.Y, PanelIndex, ItemIndex) then
    OpenItem(False);   // как Enter: папка - войти, файл - выполнить / открыть
end;

procedure TFarView.WMMouseWheel(var Message: TWMMouseWheel);
var
  WheelPoint: TPoint;
  WheelX, WheelW, WheelStep: Integer;
begin
  Message.Result := 1;
  if FHelp <> nil then
  begin
    HelpLayout;
    if Message.WheelDelta > 0 then
      FHelp.Scroll(-3, FHelpTextRows)
    else if Message.WheelDelta < 0 then
      FHelp.Scroll(3, FHelpTextRows);
    Invalidate;
    Exit;
  end;
  if FPickOpen then
    Exit;
  if FSwOpen then
  begin
    if Message.WheelDelta > 0 then
      SwWheel(-3)
    else if Message.WheelDelta < 0 then
      SwWheel(3);
    Invalidate;
    Exit;
  end;
  if FMenuKind <> fmNone then
  begin
    if Message.WheelDelta > 0 then
      MenuMove(-1)
    else if Message.WheelDelta < 0 then
      MenuMove(1);
    Invalidate;
    Exit;
  end;
  if FDlgKind <> fdNone then
    Exit;
  if FFindOpen then
  begin
    if Message.WheelDelta > 0 then
      FindMove(-3)
    else if Message.WheelDelta < 0 then
      FindMove(3);
    Invalidate;
    Exit;
  end;
  // Колесо над выводом (или панели спрятаны) - прокрутка вывода
  WheelPoint := ScreenToClient(Point(Message.XPos, Message.YPos));
  if FPanelsHidden or ((WheelPoint.Y div FCellH >= PanelHeight) and
     not InDocArea(WheelPoint.X, WheelPoint.Y)) then
  begin
    if Message.WheelDelta > 0 then
      Inc(FOutScroll, 3)
    else if Message.WheelDelta < 0 then
      Dec(FOutScroll, 3);
    if FOutScroll < 0 then
      FOutScroll := 0;
    Invalidate;
    Exit;
  end;
  // Колесо над просмотром - на три строки
  if (FViewer <> nil) and EditorShown(FActive) then
  begin
    EditBounds(WheelX, WheelW);
    for WheelStep := 1 to 3 do
      if Message.WheelDelta > 0 then
        FViewer.LineUp(WheelW)
      else if Message.WheelDelta < 0 then
        FViewer.LineDown(WheelW, ViewTextRows);
    Invalidate;
    Exit;
  end;
  // Колесо над редактором - прокрутка текста (каретка на месте)
  if (FEditor <> nil) and EditorShown(FActive) then
  begin
    if Message.WheelDelta > 0 then
      FEditor.TopRow := FEditor.TopRow - 3
    else if Message.WheelDelta < 0 then
      FEditor.TopRow := FEditor.TopRow + 3;
    if FEditor.TopRow > FEditor.Count - 1 then
      FEditor.TopRow := FEditor.Count - 1;
    if FEditor.TopRow < 0 then
      FEditor.TopRow := 0;
    Invalidate;
    Exit;
  end;
  // Панель Information (Ctrl+L) - прокручивать нечего
  if FInfoPanel = FActive then
  begin
    Message.Result := 1;
    Exit;
  end;
  if Message.WheelDelta > 0 then
    MoveCursor(-1, False)
  else if Message.WheelDelta < 0 then
    MoveCursor(1, False);
  Message.Result := 1;
end;

procedure TFarView.MouseMove(Shift: TShiftState; PosX, PosY: Integer);
begin
  inherited MouseMove(Shift, PosX, PosY);
  // Протяжка в редакторе - выделение
  if FEditDragging and (FEditor <> nil) and (ssLeft in Shift) then
    EditMouse(PosX, PosY, True, True);
  // Протяжка в поле окна - выделение
  if (FDlgDragRow >= 0) and (FDlgKind <> fdNone) and (ssLeft in Shift) then
    DlgRowsMouseMove(PosX);
end;

procedure TFarView.MouseUp(Button: TMouseButton; Shift: TShiftState;
  PosX, PosY: Integer);
begin
  inherited MouseUp(Button, Shift, PosX, PosY);
  if Button = mbLeft then
  begin
    FEditDragging := False;
    FDlgDragRow := -1;
  end;
end;

// ---------------------------------------------------------------------------
//  Клавиши
// ---------------------------------------------------------------------------

procedure TFarView.Status(const AText: string);
var
  Prefix: string;
begin
  if Assigned(FOnStatus) then
    FOnStatus(AText)
  else if FMessageLine then
  begin
    // Своя строка: имя программы в начале не нужно
    Prefix := FarProduct + ': ';
    if Copy(AText, 1, Length(Prefix)) = Prefix then
      FMessageText := WideString(Copy(AText, Length(Prefix) + 1, MaxInt))
    else
      FMessageText := WideString(AText);
    Invalidate;
  end;
end;

// Символ из WM_CHAR
function TFarView.KeyChar(ACode: WPARAM): WideChar;
var
  AnsiCh: AnsiChar;
begin
  if FUnicodeChars then
  begin
    Result := WideChar(ACode and $FFFF);
    Exit;
  end;
  AnsiCh := AnsiChar(ACode and $FF);
  Result := #0;
  FarMultiToWide(CP_ACP, 0, @AnsiCh, 1, @Result, 1);
end;

function TFarView.KeyName(AKey: Word; AShift, ACtrl, AAlt: Boolean): string;
begin
  Result := '';
  if ACtrl then
    Result := Result + 'Ctrl+';
  if AAlt then
    Result := Result + 'Alt+';
  if AShift then
    Result := Result + 'Shift+';
  if (AKey >= VK_F1) and (AKey <= VK_F12) then
    Result := Result + 'F' + IntToStr(AKey - VK_F1 + 1)
  else
    Result := Result + '#' + IntToStr(AKey);
end;

function TFarView.KeyMessage(const AMsg: TMsg): Boolean;
var
  KeyCode: Word;
  ShiftDown, CtrlDown, AltDown: Boolean;
  WideCh: WideChar;
begin
  Result := False;
  KeyCode := Word(AMsg.wParam);
  // Нажатие - каретка видна сразу, мигание - заново
  CaretRestart;

  // Символ для поля ввода диалога. Окно VCL в Delphi 7 - ANSI: символ
  // приходит в кодировке Windows; окно uniFAR - Unicode (KeyChar)
  if AMsg.message = WM_CHAR then
  begin
    // Идёт операция с файлами (окно хода): символы не нужны никому
    if OpShown and (FDlgKind = fdNone) and (FHelp = nil) then
    begin
      Result := True;
      Exit;
    end;
    // Справка: символы не нужны никому
    if FHelp <> nil then
    begin
      Result := True;
      Exit;
    end;
    // Окно выбора цвета: поля расширения и #RRGGBB
    if FPickOpen then
    begin
      WideCh := KeyChar(AMsg.wParam);
      if (KeyCode >= 32) and (WideCh <> #0) then
        PickChar(WideCh);
      Invalidate;
      Result := True;
      Exit;
    end;
    // Окно Schemes: поля ввода
    if FSwOpen then
    begin
      WideCh := KeyChar(AMsg.wParam);
      if (KeyCode >= 32) and (WideCh <> #0) then
        SwChar(WideCh);
      Invalidate;
      Result := True;
      Exit;
    end;
    if (FDlgKind <> fdNone) and (KeyCode >= 32) and
       DlgRowIsEdit then
    begin
      WideCh := KeyChar(AMsg.wParam);
      if WideCh <> #0 then
      begin
        FDlgDrop := -1;
        DlgRowSaveUndo(True);
        DlgRowInsert(WideCh);
      end;
      Invalidate;
      Result := True;
    end
    // Символ в редактор (F4), если он активен
    else if (FDlgKind = fdNone) and (FMenuKind = fmNone) and
            not FFindOpen and (KeyCode >= 32) and EditorActive then
    begin
      WideCh := KeyChar(AMsg.wParam);
      if WideCh <> #0 then
        EditChar(WideCh);
      Result := True;
    end
    // В просмотре символы не нужны (и не в командную строку)
    else if (FDlgKind = fdNone) and (FMenuKind = fmNone) and
            not FFindOpen and (KeyCode >= 32) and ViewerActive then
      Result := True
    // Символ без диалога и меню - в командную строку
    else if (FDlgKind = fdNone) and (FMenuKind = fmNone) and
            not FFindOpen and (KeyCode >= 32) then
    begin
      WideCh := KeyChar(AMsg.wParam);
      if WideCh <> #0 then
        CmdInsert(WideCh);
      Result := True;
    end;
    Exit;
  end;

  if (AMsg.message = WM_KEYUP) or (AMsg.message = WM_SYSKEYUP) then
  begin
    if KeyCode = VK_SHIFT then
      FShiftSelActive := False;
    if (KeyCode = VK_SHIFT) or (KeyCode = VK_CONTROL) or (KeyCode = VK_MENU) then
      Invalidate;  // слой кейбара
    // Отпускание Alt после Alt+F1 и т.п.: иначе Windows откроет меню IDE -
    // нажатие F1 до неё не дошло, и Alt выглядит нажатым отдельно
    if (AMsg.message = WM_SYSKEYUP) and (KeyCode = VK_MENU) and FEatAltUp then
    begin
      FEatAltUp := False;
      Result := True;
    end;
    Exit;
  end;

  if (AMsg.message <> WM_KEYDOWN) and (AMsg.message <> WM_SYSKEYDOWN) then
    Exit;

  if (KeyCode = VK_SHIFT) or (KeyCode = VK_CONTROL) or (KeyCode = VK_MENU) then
  begin
    if KeyCode = VK_MENU then
      FEatAltUp := False;
    Invalidate;  // слой кейбара
    Exit;
  end;

  ShiftDown := GetKeyState(VK_SHIFT) < 0;
  CtrlDown := GetKeyState(VK_CONTROL) < 0;
  AltDown := GetKeyState(VK_MENU) < 0;

  // Сообщение в своей строке - до следующей клавиши
  if FMessageText <> '' then
  begin
    FMessageText := '';
    Invalidate;
  end;

  // Справка (F1): открыта - клавиши ей; F1 без Shift, Ctrl, Alt - открыть
  // справку о том, где нажали
  if FHelp <> nil then
  begin
    Result := HelpKey(KeyCode, ShiftDown, CtrlDown, AltDown);
    Invalidate;
  end
  else if (KeyCode = VK_F1) and not ShiftDown and not CtrlDown and
          not AltDown then
  begin
    OpenHelp(HelpContext);
    Result := True;
  end
  else if FSwOpen then
  begin
    Result := SwKey(KeyCode, ShiftDown, CtrlDown, AltDown);
    Invalidate;
  end
  else if FPickOpen then
  begin
    Result := PickKey(KeyCode, ShiftDown, CtrlDown, AltDown);
    // Символы полей - WM_CHAR: без TranslateMessage его не будет
    if FPickFocus = pfExt then
      if (KeyCode <> VK_ESCAPE) and (KeyCode <> VK_TAB) and
         (KeyCode <> VK_RETURN) and (KeyCode <> VK_BACK) and
         (KeyCode <> VK_DELETE) and (KeyCode <> VK_LEFT) and
         (KeyCode <> VK_RIGHT) and (KeyCode <> VK_HOME) and
         (KeyCode <> VK_END) and not ((KeyCode >= VK_F1) and
         (KeyCode <= VK_F12)) then
        Result := False;
    Invalidate;
  end
  else if FMenuKind <> fmNone then
  begin
    Result := MenuKey(KeyCode, ShiftDown, CtrlDown, AltDown);
    Invalidate;
  end
  else if FDlgKind <> fdNone then
  begin
    Result := DlgKey(KeyCode, ShiftDown, CtrlDown, AltDown);
    Invalidate;
  end
  // Окно хода операции: Esc - прервать, остальные клавиши ждут конца
  else if OpShown then
    Result := OpKey(KeyCode, ShiftDown, CtrlDown, AltDown)
  else if FFindOpen then
    Result := FindKey(KeyCode, ShiftDown, CtrlDown, AltDown)
  else if ViewerActive then
    Result := ViewKey(KeyCode, ShiftDown, CtrlDown, AltDown)
  else if EditorActive then
    Result := EditKey(KeyCode, ShiftDown, CtrlDown, AltDown)
  else
    Result := DoKey(KeyCode, ShiftDown, CtrlDown, AltDown);
  // F-клавиши FAR не отдаёт никому: ни отладчику, ни ярлыкам меню
  if (KeyCode >= VK_F1) and (KeyCode <= VK_F12) then
    Result := True;
  if Result and AltDown then
    FEatAltUp := True;
end;

function TFarView.DoKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  Plain, CmdHandled: Boolean;
begin
  Result := True;
  Plain := not ACtrl and not AAlt;

  // Идёт подсчёт размера папок (F3): Esc - прервать
  if (FDirSizeThread <> nil) and (AKey = VK_ESCAPE) and Plain and
     not AShift then
  begin
    DirSizeStop;
    Status(FarProduct + ': подсчёт размера прерван');
    Exit;
  end;

  // Только что скопирован полный путь (Ctrl+F и т.п.): копипаста 1 с
  // не работает, чтобы Ctrl+Ins по привычке не заменил путь именем
  if PathCopyGuard(AKey, AShift, ACtrl, AAlt) then
    Exit;

  // Список адресов FTP: Ctrl+Ins (Ctrl+C) - адреса в буфер обмена,
  // Shift+Ins (Ctrl+V) - адреса из буфера (если там ftp://...; иначе -
  // вставка в командную строку, как обычно)
  if (ActivePanel.FFtpMode = 1) and not AAlt then
  begin
    if ACtrl and not AShift and ((AKey = VK_INSERT) or (AKey = Ord('C'))) then
    begin
      FtpCopyHosts;
      Exit;
    end;
    if ((AShift and not ACtrl and (AKey = VK_INSERT)) or
        (ACtrl and not AShift and (AKey = Ord('V')))) and FtpPasteHosts then
      Exit;
  end;

  // Командная строка: её клавиши - первыми
  if CmdKey(AKey, AShift, ACtrl, AAlt, CmdHandled) then
  begin
    Result := CmdHandled;
    Exit;
  end;

  // Панели спрятаны (Ctrl+O): работают только F10 и командная строка
  if FPanelsHidden and not ((AKey = VK_F10) and Plain and not AShift) then
  begin
    if (AKey >= VK_F1) and (AKey <= VK_F12) then
      Status(FarProduct + ': панели спрятаны - Ctrl+O');
    Result := (AKey >= VK_F1) and (AKey <= VK_F12) or (AKey = VK_UP) or
      (AKey = VK_DOWN) or (AKey = VK_LEFT) or (AKey = VK_RIGHT) or
      (AKey = VK_PRIOR) or (AKey = VK_NEXT) or (AKey = VK_HOME) or
      (AKey = VK_END) or (AKey = VK_INSERT) or (AKey = VK_DELETE) or
      (AKey = VK_TAB) or (AKey = VK_RETURN);
    Exit;
  end;

  // Активна панель Information (Ctrl+L): Tab / Ctrl+Tab - в другую панель,
  // Ctrl+L - убрать её, Ctrl+R - перечитать сведения, F1 и F10 - как
  // обычно; остальные клавиши панелей здесь ничего не делают (файлов нет)
  if FInfoPanel = FActive then
  begin
    if (AKey = VK_TAB) and not AAlt and not AShift then
    begin
      FActive := 1 - FActive;
      Invalidate;
      Exit;
    end;
    if ACtrl and not AAlt and not AShift and (AKey = Ord('L')) then
    begin
      ToggleInfoPanel;
      Exit;
    end;
    if ACtrl and not AAlt and not AShift and (AKey = Ord('R')) then
    begin
      FInfoValid := False;
      Invalidate;
      Exit;
    end;
    if not (((AKey = VK_F10) or (AKey = VK_F1)) and Plain and not AShift) then
    begin
      Result := (AKey >= VK_F1) and (AKey <= VK_F12) or (AKey = VK_UP) or
        (AKey = VK_DOWN) or (AKey = VK_LEFT) or (AKey = VK_RIGHT) or
        (AKey = VK_PRIOR) or (AKey = VK_NEXT) or (AKey = VK_HOME) or
        (AKey = VK_END) or (AKey = VK_INSERT) or (AKey = VK_DELETE) or
        (AKey = VK_RETURN) or ACtrl or AAlt;
      Exit;
    end;
  end;

  // Ctrl+L - панель Information вместо другой панели (повтор - убрать);
  // раньше FtpKey: на FTP тоже
  if ACtrl and not AAlt and not AShift and (AKey = Ord('L')) then
  begin
    ToggleInfoPanel;
    Exit;
  end;

  // Панель на FTP: свои Enter, Ctrl+R, F4, F8 и т.д.
  if ActivePanel.IsFtp and FtpKey(AKey, AShift, ACtrl, AAlt) then
    Exit;

  // F-клавиши
  if (AKey >= VK_F1) and (AKey <= VK_F12) then
  begin
    // Ctrl+F3 .. Ctrl+F9 - сортировка (повтор - обратный порядок),
    // Ctrl+F12 - меню сортировки
    if ACtrl and not AAlt and not AShift then
      case AKey of
        VK_F3..VK_F9:
          begin
            SetSort(ActivePanel, TFarSortMode(AKey - VK_F3));
            Exit;
          end;
        VK_F12:
          begin
            ShowSortMenu;
            Exit;
          end;
      end;
    // Alt+F1 / Alt+F2 - смена диска левой / правой панели, Alt+F12 -
    // история папок
    if AAlt and not ACtrl and not AShift then
      case AKey of
        VK_F1:
          begin
            AltPanelKey(0);
            Exit;
          end;
        VK_F2:
          begin
            AltPanelKey(1);
            Exit;
          end;
        VK_F12:
          begin
            ShowHistoryMenu;
            Exit;
          end;
        VK_F7:
          begin
            StartFind;
            Exit;
          end;
      end;
    if Plain then
      case AKey of
        VK_F1:              // Shift+F1 - упаковать в архив
          if AShift then
          begin
            StartArcAdd;
            Exit;
          end;
        VK_F12:             // Shift+F12 - выделенные первыми
          if AShift then
          begin
            ToggleSelFirst(ActivePanel);
            Exit;
          end;
        VK_F10:
          if not AShift then
          begin
            if Assigned(FOnClose) then
              FOnClose(Self);
            Exit;
          end;
        VK_F9:              // F9 - меню Options, Shift+F9 - Save setup
          begin
            if AShift then
              SaveSetup
            else
              ShowOptionsMenu;
            Exit;
          end;
        VK_F3:              // F3 - просмотр файла
          if not AShift then
          begin
            ViewCurrent;
            Exit;
          end;
        VK_F4:              // F4 - файл в редактор, Shift+F4 - по имени
          begin
            if AShift then
              StartEditNew
            else
              EditCurrent;
            Exit;
          end;
        VK_F5:              // Shift+F5 - только файл под курсором
          begin
            StartCopy(False, AShift);
            Exit;
          end;
        VK_F6:              // Shift+F6 - переименовать файл под курсором
          begin
            StartCopy(True, AShift);
            Exit;
          end;
        VK_F7:
          if not AShift then
          begin
            StartMkDir;
            Exit;
          end;
        VK_F8:              // Shift+F8 - только файл под курсором
          begin
            StartDelete(AShift, False);
            Exit;
          end;
      end;
    if Plain and not AShift and ((AKey = VK_F2) or (AKey = VK_F12)) then
      Status(FarProduct + ': ' + KeyName(AKey, AShift, ACtrl, AAlt) +
        ' - заглушка')
    else
      Status(FarProduct + ' ' + FarBuild + ': ' +
        KeyName(AKey, AShift, ACtrl, AAlt) + ' - ещё не сделано');
    Exit;
  end;

  // Серые +, -, * цифровой клавиатуры - выделение группы
  if SelectKey(AKey, AShift, ACtrl, AAlt) then
    Exit;

  if Plain then
    case AKey of
      VK_UP:
        MoveCursor(-1, AShift);
      VK_DOWN:
        MoveCursor(1, AShift);
      VK_LEFT:
        MoveCursor(-FileRows, AShift);
      VK_RIGHT:
        MoveCursor(FileRows, AShift);
      VK_PRIOR:
        MovePage(-1, AShift);
      VK_NEXT:
        MovePage(1, AShift);
      VK_HOME:
        MoveCursor(-ActivePanel.Count, AShift);
      VK_END:
        MoveCursor(ActivePanel.Count, AShift);
      VK_TAB:
        if FSingle >= 0 then
        begin
          // Видна одна панель (F4) - Tab уводит в редактор
          if Assigned(FOnLeave) then
            FOnLeave(Self);
        end
        else
        begin
          // Другая панель - редактор F4: в него (так и было бы: 1 - FActive)
          FActive := 1 - FActive;
          Invalidate;
        end;
      VK_RETURN:            // Shift+Enter - в своём окне
        OpenItem(AShift);
      VK_INSERT:
        if not AShift then
          ToggleSelection
        else
          Result := False;
      VK_DELETE:            // Del - как F8, Shift+Del - мимо корзины
        StartDelete(False, AShift);
    else
      Result := False;
    end
  else if ACtrl and not AAlt and not AShift then
    case AKey of
      VK_TAB:
        // Режим F4 (одна панель): Ctrl+Tab - в редактор (обратно -
        // Ctrl+Tab в редакторе, Unit1); две панели - как Tab, другая панель
        if FSingle >= 0 then
        begin
          if Assigned(FOnLeave) then
            FOnLeave(Self);
        end
        else
        begin
          FActive := 1 - FActive;
          Invalidate;
        end;
      VK_PRIOR:
        GoUp;
      VK_NEXT:
        EnterItem;
      VK_LEFT:              // граница между панелями влево
        ChangePanelShift(-1);
      VK_RIGHT:             // граница между панелями вправо
        ChangePanelShift(1);
      VK_DOWN:              // граница панелей вниз - панели длиннее
        ChangePanelCut(-1);
      VK_UP:                // граница панелей вверх - панели короче
        ChangePanelCut(1);
      FarVkBackslash, FarVkBackslash2:
        GoRoot;
      Ord('R'):
        begin
          ActivePanel.Reread;
          EnsureVisible(ActivePanel);
          FInfoValid := False;
          Invalidate;
        end;
      Ord('A'):             // атрибуты файлов и папок
        StartAttributes;
    else
      Result := False;
    end
  else
    Result := False;
end;

procedure TFarView.MoveCursor(ADelta: Integer; ASelect: Boolean);
var
  Panel: TFarPanel;
  Target, Step: Integer;
begin
  Panel := ActivePanel;
  if Panel.Count = 0 then
    Exit;
  Target := Panel.Cursor + ADelta;
  if Target < 0 then
    Target := 0;
  if Target >= Panel.Count then
    Target := Panel.Count - 1;
  if ASelect then
  begin
    // Первое движение с Shift задаёт, выделять или снимать: обратное
    // состоянию строки, с которой начали (так в FAR)
    if not FShiftSelActive then
    begin
      FShiftSelValue := not Panel.FItems[Panel.Cursor].Selected;
      FShiftSelActive := True;
    end;
    if ADelta > 0 then
      Step := 1
    else
      Step := -1;
    if Panel.Cursor = Target then
      Panel.SetSelected(Panel.Cursor, FShiftSelValue)  // на краю списка
    else
      while Panel.Cursor <> Target do
      begin
        Panel.SetSelected(Panel.Cursor, FShiftSelValue);
        Panel.Cursor := Panel.Cursor + Step;
      end;
    if Panel.FSelFirst then
      Panel.Resort;
  end
  else
    Panel.Cursor := Target;
  EnsureVisible(Panel);
  Invalidate;
end;

// PgUp / PgDn: курсор и первая строка сдвигаются на экран без одной строки,
// как в FAR (FileList::ProcessKey, KEY_PGDN)
procedure TFarView.MovePage(ADirection: Integer; ASelect: Boolean);
var
  Panel: TFarPanel;
  Step: Integer;
begin
  Panel := ActivePanel;
  if Panel.Count = 0 then
    Exit;
  Step := PageSize(Panel) - 1;
  if Step < 1 then
    Step := 1;
  if not ASelect then
    Panel.TopIndex := Panel.TopIndex + ADirection * Step;
  MoveCursor(ADirection * Step, ASelect);
end;

procedure TFarView.ToggleSelection;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if Panel.Count = 0 then
    Exit;
  Panel.SetSelected(Panel.Cursor, not Panel.FItems[Panel.Cursor].Selected);
  MoveCursor(1, False);
  if Panel.FSelFirst then
  begin
    Panel.Resort;
    EnsureVisible(Panel);
  end;
end;

// Серые +, -, * (цифровая клавиатура), как в FAR:
//   Gray+ / Gray-            окно маски: выделить / снять выделение
//   Ctrl+Gray+ / Ctrl+Gray-  файлы с расширением файла под курсором
//   Shift+Gray+ / Shift+Gray- все файлы / снять всё
//   Gray* / Ctrl+Gray*       обратить выделение файлов / и папок
// Командная строка не пуста - False: символ уйдёт в неё (WM_CHAR)
function TFarView.SelectKey(AKey: Word; AShift, ACtrl,
  AAlt: Boolean): Boolean;
begin
  Result := False;
  if AAlt or (FCmdText <> '') then
    Exit;
  if (AKey <> VK_ADD) and (AKey <> VK_SUBTRACT) and
     (AKey <> VK_MULTIPLY) then
    Exit;
  if ActivePanel.Count = 0 then
  begin
    Result := True;
    Exit;
  end;
  Result := True;
  if AKey = VK_MULTIPLY then
  begin
    if not AShift then
      InvertSelection(ACtrl)
    else
      Result := False;
  end
  else if ACtrl and not AShift then
    SelectByExt(AKey = VK_ADD)
  else if AShift and not ACtrl then
    SelectAllFiles(AKey = VK_ADD)
  else if not AShift and not ACtrl then
    StartSelectMask(AKey = VK_ADD)
  else
    Result := False;
end;

procedure TFarView.StartSelectMask(ASelect: Boolean);
begin
  if FSelMask = '' then
    FSelMask := '*.*';
  // Поле с раскрывающимся списком прежних масок, как в FAR
  if ASelect then
    DlgOpen(fdSelectMask, 'Select', [], False, False, False, '',
      ['OK', 'Cancel'])
  else
    DlgOpen(fdDeselectMask, 'Deselect', [], False, False, False, '',
      ['OK', 'Cancel']);
  DlgAddCombo('Mask:', FSelMask, FSelMaskHist);
  FDlgRow := 0;
end;

// Маски через ';' или ',' ('*.pas;*.dfm'). Папки не трогаются (так в FAR
// по умолчанию), '..' - тоже
procedure TFarView.SelectByMask(const AMaskText: WideString;
  ASelect: Boolean);
var
  Panel: TFarPanel;
  Masks: TFarFindMasks;
  ItemIndex: Integer;
begin
  FSelMask := FarTrimW(AMaskText);
  if FSelMask = '' then
    FSelMask := '*.*';
  FarSplitMasks(FSelMask, Masks);
  Panel := ActivePanel;
  for ItemIndex := 0 to Panel.Count - 1 do
    if not Panel.FItems[ItemIndex].IsUp and
       not Panel.FItems[ItemIndex].IsDir and
       FarMasksMatch(Panel.FItems[ItemIndex].Name, Masks) then
      Panel.SetSelected(ItemIndex, ASelect);
  SelectionChanged;
end;

// Расширение файла под курсором; у файла без расширения - все файлы без
// расширения
procedure TFarView.SelectByExt(ASelect: Boolean);
var
  Panel: TFarPanel;
  CursorExt: WideString;
  ItemIndex: Integer;
begin
  Panel := ActivePanel;
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) or
     Panel.FItems[Panel.Cursor].IsUp then
    Exit;
  CursorExt := WideLowerCase(FarNameExt(Panel.FItems[Panel.Cursor].Name));
  for ItemIndex := 0 to Panel.Count - 1 do
    if not Panel.FItems[ItemIndex].IsUp and
       not Panel.FItems[ItemIndex].IsDir and
       (WideLowerCase(FarNameExt(Panel.FItems[ItemIndex].Name)) =
        CursorExt) then
      Panel.SetSelected(ItemIndex, ASelect);
  SelectionChanged;
end;

// Shift+Gray+: все файлы (папки - нет); Shift+Gray-: снять всё
procedure TFarView.SelectAllFiles(ASelect: Boolean);
var
  Panel: TFarPanel;
  ItemIndex: Integer;
begin
  Panel := ActivePanel;
  for ItemIndex := 0 to Panel.Count - 1 do
    if not Panel.FItems[ItemIndex].IsUp then
      if not ASelect then
        Panel.SetSelected(ItemIndex, False)
      else if not Panel.FItems[ItemIndex].IsDir then
        Panel.SetSelected(ItemIndex, True);
  SelectionChanged;
end;

// Номера файлов панели (без '..' и папок), по имени - для CompareFolders
procedure FarSortByName(const AItems: TFarItems; var AOrder: array of Integer;
  ALow, AHigh: Integer);
var
  LeftPos, RightPos, Pivot, Swap: Integer;
begin
  while ALow < AHigh do
  begin
    LeftPos := ALow;
    RightPos := AHigh;
    Pivot := AOrder[(ALow + AHigh) div 2];
    repeat
      while FarCompareNames(AItems[AOrder[LeftPos]].Name,
            AItems[Pivot].Name) < 0 do
        Inc(LeftPos);
      while FarCompareNames(AItems[AOrder[RightPos]].Name,
            AItems[Pivot].Name) > 0 do
        Dec(RightPos);
      if LeftPos <= RightPos then
      begin
        Swap := AOrder[LeftPos];
        AOrder[LeftPos] := AOrder[RightPos];
        AOrder[RightPos] := Swap;
        Inc(LeftPos);
        Dec(RightPos);
      end;
    until LeftPos > RightPos;
    if ALow < RightPos then
      FarSortByName(AItems, AOrder, ALow, RightPos);
    ALow := LeftPos;
  end;
end;

// F9 - Compare folders (Сравнение папок FAR): выделение в обеих панелях
// снимается, затем выделяются файлы, которых нет в другой панели, и файлы
// новее одноимённых в другой панели (по времени изменения). Папки не
// сравниваются.
procedure TFarView.CompareFolders;
var
  Orders: array[0..1] of array of Integer;
  OrderLen, SelTotal: array[0..1] of Integer;
  PanelIdx, ItemIndex, PosLeft, PosRight, NameCmp, TimeCmp: Integer;
  Panel: TFarPanel;
  LeftPanel, RightPanel: TFarPanel;
begin
  for PanelIdx := 0 to 1 do
  begin
    Panel := FPanels[PanelIdx];
    SetLength(Orders[PanelIdx], Panel.Count);
    OrderLen[PanelIdx] := 0;
    SelTotal[PanelIdx] := 0;
    for ItemIndex := 0 to Panel.Count - 1 do
    begin
      Panel.SetSelected(ItemIndex, False);
      if not Panel.FItems[ItemIndex].IsUp and
         not Panel.FItems[ItemIndex].IsDir then
      begin
        Orders[PanelIdx][OrderLen[PanelIdx]] := ItemIndex;
        Inc(OrderLen[PanelIdx]);
      end;
    end;
    if OrderLen[PanelIdx] > 1 then
      FarSortByName(Panel.FItems, Orders[PanelIdx], 0,
        OrderLen[PanelIdx] - 1);
  end;
  LeftPanel := FPanels[0];
  RightPanel := FPanels[1];
  PosLeft := 0;
  PosRight := 0;
  while (PosLeft < OrderLen[0]) or (PosRight < OrderLen[1]) do
  begin
    if PosLeft >= OrderLen[0] then
      NameCmp := 1
    else if PosRight >= OrderLen[1] then
      NameCmp := -1
    else
      NameCmp := FarCompareNames(
        LeftPanel.FItems[Orders[0][PosLeft]].Name,
        RightPanel.FItems[Orders[1][PosRight]].Name);
    if NameCmp < 0 then
    begin
      // Только слева
      LeftPanel.SetSelected(Orders[0][PosLeft], True);
      Inc(SelTotal[0]);
      Inc(PosLeft);
    end
    else if NameCmp > 0 then
    begin
      // Только справа
      RightPanel.SetSelected(Orders[1][PosRight], True);
      Inc(SelTotal[1]);
      Inc(PosRight);
    end
    else
    begin
      // Есть в обеих - выделяется более новый
      TimeCmp := FarFileTimeCmp(
        LeftPanel.FItems[Orders[0][PosLeft]].WriteTime,
        RightPanel.FItems[Orders[1][PosRight]].WriteTime);
      if TimeCmp > 0 then
      begin
        LeftPanel.SetSelected(Orders[0][PosLeft], True);
        Inc(SelTotal[0]);
      end
      else if TimeCmp < 0 then
      begin
        RightPanel.SetSelected(Orders[1][PosRight], True);
        Inc(SelTotal[1]);
      end;
      Inc(PosLeft);
      Inc(PosRight);
    end;
  end;
  for PanelIdx := 0 to 1 do
  begin
    Panel := FPanels[PanelIdx];
    if Panel.FSelFirst then
      Panel.Resort;
    EnsureVisible(Panel);
  end;
  if SelTotal[0] + SelTotal[1] = 0 then
    Status(FarProduct + ': файлы в папках одинаковы')
  else
    Status(FarProduct + ': отличаются файлов - слева ' +
      IntToStr(SelTotal[0]) + ', справа ' + IntToStr(SelTotal[1]));
  Invalidate;
end;

procedure TFarView.InvertSelection(AWithDirs: Boolean);
var
  Panel: TFarPanel;
  ItemIndex: Integer;
begin
  Panel := ActivePanel;
  for ItemIndex := 0 to Panel.Count - 1 do
    if not Panel.FItems[ItemIndex].IsUp and
       (AWithDirs or not Panel.FItems[ItemIndex].IsDir) then
      Panel.SetSelected(ItemIndex, not Panel.FItems[ItemIndex].Selected);
  SelectionChanged;
end;

procedure TFarView.SelectionChanged;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if Panel.FSelFirst then
    Panel.Resort;
  EnsureVisible(Panel);
  Invalidate;
end;

procedure TFarView.ChangeDir(APanel: TFarPanel; const APath,
  AFocus: WideString);
var
  ErrorText: string;
  DriveIndex: Integer;
begin
  if not APanel.ReadDir(APath, AFocus, ErrorText) then
  begin
    Status(FarProduct + ': папку не открыть: ' + ErrorText);
    Exit;
  end;
  if not FHistoryPaused then
    HistoryAdd(APanel.Path);
  DriveIndex := FarDriveIndex(APanel.Path);
  if DriveIndex >= 0 then
    FDriveLast[DriveIndex] := APanel.Path;
  EnsureVisible(APanel);
  Invalidate;
end;

procedure TFarView.EnterItem;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor >= Panel.Count) then
    Exit;
  if Panel.IsFtp then
  begin
    FtpEnter(FActive);
    Exit;
  end;
  // Ctrl+PgDn: в архиве - как Enter, файл - открыть как архив
  if Panel.IsArchive then
  begin
    ArcOpenItem(False, True);
    Exit;
  end;
  with Panel.FItems[Panel.Cursor] do
    if IsUp then
      GoUp
    else if IsDir then
      ChangeDir(Panel, Panel.Path + Name + FarSep, '')
    else
      // Файл - открыть как архив, какое бы ни было расширение
      OpenArchive(FActive, Panel.Path + Name, Panel.Path + Name, False, '');
end;

// Enter на файле: exe, com, bat, cmd - выполнить, как команду из
// командной строки (cmd.exe /C, вывод - под панелями); остальные - открыть
// по ассоциации. ASeparate (Shift+Enter) - в своём окне через ShellExecute:
// exe - отдельным окном, папка - в Проводнике. На папке без Shift - войти
procedure TFarView.OpenItem(ASeparate: Boolean);
var
  Panel: TFarPanel;
  Name, Ext: WideString;
  IsUp, IsDir: Boolean;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor < 0) or
     (Panel.Cursor >= Panel.Count) then
    Exit;
  // FTP: двойной щелчок - как Enter
  if Panel.IsFtp then
  begin
    FtpEnter(FActive);
    Exit;
  end;
  if Panel.IsArchive then
  begin
    ArcOpenItem(ASeparate, False);
    Exit;
  end;
  Name := Panel.FItems[Panel.Cursor].Name;
  IsUp := Panel.FItems[Panel.Cursor].IsUp;
  IsDir := Panel.FItems[Panel.Cursor].IsDir;
  if IsUp then
  begin
    if not ASeparate then
      GoUp;
    Exit;
  end;
  if ASeparate then
  begin
    ShellOpen(Panel.Path + Name, Panel.Path);
    Exit;
  end;
  if IsDir then
  begin
    EnterItem;
    Exit;
  end;
  // Архив - раскрыть в этой же панели (7-Zip из tools\7zip)
  if IsArchiveName(Name) then
  begin
    OpenArchive(FActive, Panel.Path + Name, Panel.Path + Name, False, '');
    Exit;
  end;
  Ext := WideLowerCase(FarNameExt(Name));
{$IFDEF UNIX}
  // Linux: исполняемый файл (право x) или .sh - выполнить через sh
  if FarIsExecutable(Panel.Path + Name) or (Ext = 'sh') then
{$ELSE}
  if (Ext = 'exe') or (Ext = 'com') or (Ext = 'bat') or (Ext = 'cmd') then
{$ENDIF}
  begin
{$IFNDEF UNIX}
    // Оконная программа: вывода в консоль у неё нет - сразу, мимо cmd.exe
    // (и мимо занятой командной строки)
    if (Ext = 'exe') and FarExeIsGui(Panel.Path + Name) then
    begin
      ShellOpen(Panel.Path + Name, Panel.Path);
      Exit;
    end;
{$ENDIF}
    if FCmdProc <> nil then
    begin
{$IFDEF UNIX}
      Status(FarProduct + ': прежняя команда ещё выполняется (Ctrl+Break - ' +
        'прервать; Shift+Enter - запустить в своём окне)');
{$ELSE}
      // Строка занята (программа ещё работает) - в своём окне консоли
      CmdHistoryAdd(FarQuoteName(Name));
      if CmdRunSeparate(WideString('""') + Name + WideString('""')) then
        Status(FarProduct + ': прежняя команда ещё выполняется - ' +
          string(Name) + ' запущен в своём окне (Ctrl+Break - прервать ' +
          'прежнюю)');
{$ENDIF}
      Exit;
    end;
    CmdHistoryAdd(FarQuoteName(Name));
    FOutScroll := 0;
    OutLine(PromptText + FarQuoteName(Name));
{$IFDEF UNIX}
    if FarIsExecutable(Panel.Path + Name) then
      CmdRun('./' + FarShellQuote(Name))
    else
      CmdRun('sh ' + FarShellQuote(Name));
{$ELSE}
    // Имя - в двойных кавычках: cmd.exe /C снимает внешнюю пару, и имя с
    // пробелами и знаками & ( ) остаётся в кавычках
    CmdRun(WideString('""') + Name + WideString('""'));
{$ENDIF}
    if not FPanelsHidden and (PanelHeight > OutBottom) then
      Status(FarProduct + ': вывод команды - Ctrl+O или Ctrl+Up');
    Invalidate;
    Exit;
  end;
  ShellOpen(Panel.Path + Name, Panel.Path);
end;

// Открыть файл (папку) программой Windows по ассоциации; программы для
// файла нет - окно «Открыть с помощью»
procedure TFarView.ShellOpen(const AFile, ADir: WideString);
var
  OwnerWnd: HWND;
  ResultCode: Integer;
  Verb: WideString;
begin
  OwnerWnd := GetParentFormHandle;
  ResultCode := Integer(FarShellExecute(OwnerWnd, nil, PWideChar(AFile), nil,
    PWideChar(ADir), SW_SHOWNORMAL));
  if ResultCode = FarSeErrNoAssoc then
  begin
    Verb := 'openas';
    ResultCode := Integer(FarShellExecute(OwnerWnd, PWideChar(Verb),
      PWideChar(AFile), nil, PWideChar(ADir), SW_SHOWNORMAL));
  end;
  if (ResultCode >= 0) and (ResultCode <= 32) then
    Status(FarProduct + ': файл не открыть: ' + SysErrorMessage(ResultCode));
end;

procedure TFarView.GoUp;
var
  Panel: TFarPanel;
  ParentDir, ChildName: WideString;
begin
  Panel := ActivePanel;
  if Panel.FFtpMode = 2 then
  begin
    FtpUp(FActive);
    Exit;
  end;
  if Panel.FFtpMode = 1 then
  begin
    FtpExit(Panel);
    Exit;
  end;
  if Panel.IsArchive then
  begin
    ArcUp(Panel);
    Exit;
  end;
  ParentDir := Panel.ParentPath(ChildName);
  if ParentDir <> '' then
    ChangeDir(Panel, ParentDir, ChildName);
end;

procedure TFarView.GoRoot;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  // В архиве: Ctrl+\ - в корень архива, в корне - в корень диска
  if Panel.IsArchive and (Panel.FArcDir <> '') then
  begin
    Panel.FArcDir := '';
    Panel.BuildArcView('');
    EnsureVisible(Panel);
    Invalidate;
    Exit;
  end;
  if Panel.Path <> '' then
    ChangeDir(Panel, FarRootOf(Panel.Path), '');
end;

procedure TFarView.RereadAll;
begin
  FPanels[0].Reread;
  FPanels[1].Reread;
  EnsureVisible(FPanels[0]);
  EnsureVisible(FPanels[1]);
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Диалоги в духе FAR: рамка, строки текста, поле ввода, кнопки.
//  Esc и F10 - отмена, Enter - кнопка в фокусе (из поля ввода - первая),
//  Tab / стрелки вверх-вниз - следующий элемент, стрелки влево-вправо на
//  кнопках - соседняя кнопка. Поле ввода - строка FDlgRows[0] без подписи
//  (во всю ширину): правка как в полях окон с несколькими полями
//  (DlgRowEditKey) - выделение Shift+стрелки / Home / End и мышью, Ctrl+A,
//  буфер обмена, Ctrl+стрелки по словам, Ctrl+Z. Пока текст не трогали, он
//  показан выделенным и первый набранный символ заменяет его.
// ---------------------------------------------------------------------------

procedure TFarView.DlgOpen(AKind: TFarDlgKind; const ATitle: WideString;
  const ALines: array of WideString; ACentered, AWarn, AHasEdit: Boolean;
  const AEdit: WideString; const AButtons: array of WideString);
var
  LineIndex: Integer;
begin
  FDlgKind := AKind;
  FDlgTitle := ATitle;
  SetLength(FDlgLines, Length(ALines));
  for LineIndex := 0 to High(ALines) do
    FDlgLines[LineIndex] := ALines[LineIndex];
  SetLength(FDlgButtons, Length(AButtons));
  for LineIndex := 0 to High(AButtons) do
    FDlgButtons[LineIndex] := AButtons[LineIndex];
  SetLength(FDlgButtonCol, Length(AButtons));
  FDlgCentered := ACentered;
  FDlgWarn := AWarn;
  FDlgRows := nil;
  FDlgRow := -1;
  FDlgDrop := -1;
  FDlgDragRow := -1;
  FDlgFocus := 0;
  // поле ввода - строка без подписи во всю ширину; фокус на ней
  if AHasEdit then
  begin
    DlgAddRow('', False, False, AEdit, [], 0);
    FDlgRows[0].FieldOfs := 0;
  end;
  FDlgButtonRow := -1;
  Invalidate;
end;

procedure TFarView.DlgClose;
begin
  // Окно пароля закрыто (Esc, Cancel) - работа с архивом отменена; OK
  // возвращает её сам (DlgActivate)
  if FDlgKind in [fdPassword, fdSzOffer] then
  begin
    FArcAction := aaNone;
    FArcJobTemp := '';
    ArcCleanupStage;
    FArcJobReread := False;
  end;
  // Окно хода загрузки 7-Zip закрыто (Esc, Cancel) - отмена загрузки
  if (FDlgKind = fdSzProgress) and (FSzThread <> nil) then
  begin
    FDlgKind := fdNone;
    SzCancel;
  end;
  FDlgKind := fdNone;
  FDlgLines := nil;
  FDlgRows := nil;
  FDlgRow := -1;
  FDlgDrop := -1;
  FDlgDragRow := -1;
  FDlgButtons := nil;
  FDlgButtonCol := nil;
  Invalidate;
end;

// Текст поля ввода диалога (первая строка-поле); нет поля - ''
function TFarView.DlgEditText: WideString;
begin
  Result := '';
  if (Length(FDlgRows) > 0) and not FDlgRows[0].IsChoice then
    Result := FDlgRows[0].Text;
end;

function TFarView.DlgKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  ButtonCount: Integer;
begin
  Result := True;
  // Есть поля (ввод, выбор, флажки) - клавиши полей и кнопок
  if Length(FDlgRows) > 0 then
  begin
    Result := DlgRowsKey(AKey, AShift, ACtrl, AAlt);
    Exit;
  end;
  ButtonCount := Length(FDlgButtons);
  case AKey of
    VK_ESCAPE, VK_F10:
      // Вопросы посреди операции: Esc - кнопка Cancel (план отменяется,
      // временная папка распаковки удаляется)
      if (FDlgKind in [fdOverwrite, fdOverRename, fdDelFolder,
         fdDelReadOnly, fdOpError, fdOpAbort]) and
         (ButtonCount > 0) then
        DlgActivate(ButtonCount - 1)
      else
        DlgClose;
    VK_RETURN, VK_SPACE:
      DlgActivate(FDlgFocus);
    VK_TAB, VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT:
      if ButtonCount > 0 then
      begin
        if (AKey = VK_UP) or (AKey = VK_LEFT) or
           ((AKey = VK_TAB) and AShift) then
          FDlgFocus := (FDlgFocus + ButtonCount - 1) mod ButtonCount
        else
          FDlgFocus := (FDlgFocus + 1) mod ButtonCount;
      end;
  else
    // окно только с кнопками: прочие клавиши с Ctrl / Alt поглощаются
    Result := ACtrl or AAlt;
  end;
end;

procedure TFarView.DlgActivate(AButton: Integer);
var
  Kind: TFarDlgKind;
  Remember: Boolean;
  EditText, SavedTemp: WideString;
  SavedAction: TFarArcAction;
begin
  // Shift+F1, Add: сначала проверка полей - окно закрывается, только если
  // всё верно
  if (FDlgKind = fdArcAdd) and (AButton = 0) then
  begin
    ArcAddConfirm;
    Exit;
  end;
  // Ctrl+A, Set: атрибуты - проверка времени, окно закрывает AttrConfirm
  if (FDlgKind = fdAttr) and (AButton = 0) then
  begin
    AttrConfirm;
    Exit;
  end;
  // F9 - Options - Panel settings: OK - проверка числа и запись
  if (FDlgKind = fdPanelSettings) and (AButton = 0) then
  begin
    PanelSettingsConfirm;
    Exit;
  end;
  // Alt+F7, Find: поиск
  if (FDlgKind = fdFind) and (AButton = 0) then
  begin
    FindConfirm;
    Exit;
  end;
  // Адрес FTP: Save / Connect - проверка, окно закрывает FtpEditConfirm
  if (FDlgKind = fdFtpEdit) and (AButton <= 1) then
  begin
    FtpEditConfirm(AButton = 1);
    Exit;
  end;
  // Gray+ / Gray-: OK - выделение по маске из поля
  if (FDlgKind in [fdSelectMask, fdDeselectMask]) and (AButton = 0) then
  begin
    SelectMaskConfirm;
    Exit;
  end;
  // Редактор: поиск
  if (FDlgKind = fdEditFind) and (AButton <= 1) then
  begin
    EditFindConfirm(AButton = 1);
    Exit;
  end;
  // Редактор: замена - [ Replace ]; вопрос о вхождении - ответ
  if (FDlgKind = fdEditReplace) and (AButton = 0) then
  begin
    EditReplaceConfirm;
    Exit;
  end;
  if FDlgKind = fdEditReplAsk then
  begin
    EditReplaceAnswer(AButton);
    Exit;
  end;
  // История папок: очистить? Потом - снова меню истории (если что-то
  // осталось)
  if FDlgKind = fdHistClear then
  begin
    DlgClose;
    if AButton = 0 then
    begin
      HistoryClearUnlocked;
      ShowHistoryMenu;
    end
    else
      ShowHistoryMenu(FHiDelIdx);
    Exit;
  end;
  // Files highlighting: удалить правило? Потом - снова список правил
  if FDlgKind = fdHiDelete then
  begin
    DlgClose;
    if AButton = 0 then
      HiDeleteRule(FHiDelIdx)
    else
      ShowHiRules(FHiDelIdx);
    Exit;
  end;
  // Просмотр: поиск
  if (FDlgKind = fdViewFind) and (AButton = 0) then
  begin
    ViewFindConfirm;
    Exit;
  end;
  // Редактор: изменён - Save / Don't save / Cancel
  if FDlgKind = fdEditQuit then
  begin
    DlgClose;
    if (AButton = 0) and (FEditor <> nil) then
    begin
      FEditQuitAfterSave := True;
      EditSave(FEditor.FileName, FEditor.Encoding, False);
    end
    else if AButton = 1 then
      CloseEditor;
    Exit;
  end;
  // Редактор: не все символы в кодировке Windows - UTF-8 / ANSI / Cancel
  if FDlgKind = fdEditEncode then
  begin
    DlgClose;
    if AButton = 0 then
      EditSave(FEditSaveName, feUtf8, False)
    else if AButton = 1 then
      EditSave(FEditSaveName, feAnsi, True)
    else
      FEditQuitAfterSave := False;
    Exit;
  end;
  // Ошибка посреди операции: Retry / Skip / Skip all / Cancel
  if FDlgKind = fdOpError then
  begin
    DlgClose;
    OpAnswer(AButton);
    Exit;
  end;
  // Esc посреди операции: прервать? Yes - прервать, No - дальше
  if FDlgKind = fdOpAbort then
  begin
    DlgClose;
    if (AButton = 0) and (FOpJob <> nil) then
    begin
      FOpJob.Cancel;
      OpFinish;
    end
    else if (AButton = 0) and (FFtpProgress <> nil) and
            FFtpProgress.Active then
    begin
      FFtpProgress.Cancel;
      Status(FarProduct + ': FTP - прерываю...');
    end;
    Exit;
  end;
  // F8: непустая папка / файл только для чтения
  if FDlgKind in [fdDelFolder, fdDelReadOnly] then
  begin
    DelAnswer(AButton);
    Exit;
  end;
  // F5 / F6: файл уже есть - Overwrite / Skip / Rename / Append / Cancel
  if FDlgKind = fdOverwrite then
  begin
    Remember := (Length(FDlgRows) > 0) and FDlgRows[0].IsCheck and
      (FDlgRows[0].Index = 1);
    DlgClose;
    CopyAnswer(AButton, Remember);
    Exit;
  end;
  // F5 / F6, Rename: новое имя файла
  if FDlgKind = fdOverRename then
  begin
    EditText := DlgEditText;
    DlgClose;
    CopyRenameAnswer(AButton = 0, EditText);
    Exit;
  end;
  // FTP: файлы уже есть - Overwrite / Skip / Cancel
  if FDlgKind = fdFtpOverwrite then
  begin
    DlgClose;
    FtpOverwriteAnswer(AButton);
    Exit;
  end;
  Kind := FDlgKind;
  EditText := DlgEditText;
  SavedAction := FArcAction;
  SavedTemp := FArcJobTemp;
  // Пароль введён или 7-Zip будет загружен - работа с архивом продолжится:
  // её заготовку (DlgClose) не убирать
  if ((Kind = fdPassword) and (AButton = 0) and (EditText <> '')) or
     ((Kind = fdSzOffer) and (AButton = 0)) then
    FDlgKind := fdNone;
  DlgClose;
  // Окно «нет 7-Zip»: вторая кнопка - страница загрузки 7-Zip в браузере
  if (Kind = fdSzFail) and (AButton = 1) then
  begin
    ShellOpen(SzDownloadPage, '');
    Exit;
  end;
  // Первая кнопка - действие, остальные (Cancel) - отмена
  if AButton <> 0 then
    Exit;
  case Kind of
    fdCopy:
      DoCopyMove(False, EditText);
    fdMove:
      DoCopyMove(True, EditText);
    fdMkDir:
      DoMkDir(EditText);
    fdSelectMask:
      SelectByMask(EditText, True);
    fdDeselectMask:
      SelectByMask(EditText, False);
    fdDelete:
      DoDelete;
    fdEditNew:
      DoEditNew(EditText);
    fdArcExtract:
      DoArcExtract(EditText);
    fdArcPut:
      DoArcPut;
    fdArcDelete:
      DoArcDelete;
    fdArcRename:
      DoArcRename(EditText);
    fdPassword:
      // Повтор работы с архивом с паролем
      if (SavedAction <> aaNone) and (EditText <> '') then
      begin
        FArcAction := SavedAction;
        FArcJobTemp := SavedTemp;
        FArcJobPassword := EditText;
        ArcRun;
      end;
    fdSzOffer:
      begin
        FArcAction := SavedAction;
        FArcJobTemp := SavedTemp;
        SzStartDownload;
      end;
    fdFtpPassword:
      FtpPasswordEntered(EditText);
    fdFtpDelete:
      FtpDeleteConfirmed;
    fdFtpAbort:
      FtpAbortConfirmed;
    fdFtpCopy:
      FtpCopyConfirm(EditText);
    fdFtpMkDir:
      FtpMkDirConfirm(EditText);
    fdFtpDelFiles:
      FtpRunJob(fjDelete, FFtpOpPanel, FFtpOpRemoteDir, '', FFtpOpItems, '',
        False, 0, '', '');
    fdEditSave:
      if (FEditor <> nil) and (FarTrimW(EditText) <> '') then
        EditSave(FarFullPath(FarWithSlash(ExtractFilePath(
          string(FEditor.FileName))), FarTrimW(EditText)), FEditor.Encoding,
          False);
    fdEditGoto:
      EditGoto(EditText);
    fdViewGoto:
      ViewGoto(EditText);
  end;
end;

// Двойная рамка по клеткам: линии посередине клеток краёв
procedure TFarView.DrawBox(ALeft, ATop, ARight, ABottom: Integer;
  AColor: TColor);
var
  LeftX, RightX, TopY, BottomY: Integer;
begin
  LeftX := ALeft * FCellW + FCellW div 2;
  RightX := ARight * FCellW + FCellW div 2;
  TopY := ATop * FCellH + FCellH div 2;
  BottomY := ABottom * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Pen.Color := AColor;
    Brush.Style := bsClear;
    Rectangle(LeftX - 1, TopY - 1, RightX + 2, BottomY + 2);
    Rectangle(LeftX + 1, TopY + 1, RightX, BottomY);
    Brush.Style := bsSolid;
  end;
end;

procedure TFarView.DrawDialog;
var
  BoxW, BoxH, BoxLeft, BoxTop, InnerLeft, InnerW, Row, LineIndex: Integer;
  ButtonIndex, ButtonsW, ButtonCol, SepY: Integer;
  Back, Fore, ButtonBack, ButtonFore, FocusBack, FocusFore: TColor;
  ButtonText: WideString;
begin
  BoxW := 72;
  if BoxW > FCols - 2 then
    BoxW := FCols - 2;
  if BoxW < 20 then
    Exit;
  BoxH := Length(FDlgLines) + 6 + Length(FDlgRows);
  BoxLeft := (FCols - BoxW) div 2;
  BoxTop := (PanelHeight - BoxH) div 2;
  if BoxTop < 0 then
    BoxTop := 0;
  InnerLeft := BoxLeft + 5;
  InnerW := BoxW - 10;

  if FDlgWarn then
  begin
    Back := FPal[fpWarnBack];
    Fore := FPal[fpWarnText];
    ButtonBack := FPal[fpWarnBack];
    ButtonFore := FPal[fpWarnText];
    FocusBack := FPal[fpWarnFocusBack];
    FocusFore := FPal[fpWarnFocusText];
  end
  else
  begin
    Back := FPal[fpDlgBack];
    Fore := FPal[fpDlgText];
    ButtonBack := FPal[fpDlgBack];
    ButtonFore := FPal[fpDlgText];
    FocusBack := FPal[fpDlgFocusBack];
    FocusFore := FPal[fpDlgFocusText];
  end;

  for Row := BoxTop to BoxTop + BoxH - 1 do
    FillCells(BoxLeft, Row, BoxW, Back);
  DrawBox(BoxLeft + 2, BoxTop + 1, BoxLeft + BoxW - 3, BoxTop + BoxH - 2, Fore);
  PutCentered(BoxLeft, BoxTop + 1, BoxW, ' ' + FDlgTitle + ' ', Fore, Back);

  Row := BoxTop + 2;
  for LineIndex := 0 to High(FDlgLines) do
  begin
    if FDlgCentered then
      PutCentered(InnerLeft, Row, InnerW,
        FarFitName(FDlgLines[LineIndex], InnerW), Fore, Back)
    else
      PutText(InnerLeft, Row, InnerW,
        FarFitName(FDlgLines[LineIndex], InnerW), Fore, Back);
    Inc(Row);
  end;

  // Поля окна Shift+F1: подпись, справа - поле ввода (бирюзовое) или
  // значения выбора (выбранное - бирюзовым, с фокусом - белым по чёрному)
  FDlgRowsTop := Row;
  FDlgRowsLeft := InnerLeft + FarDlgCaptionW;
  FDlgRowsW := InnerW - FarDlgCaptionW;
  FDlgRowsInner := InnerLeft;
  for LineIndex := 0 to High(FDlgRows) do
  begin
    DrawDialogRow(LineIndex, Row, InnerLeft, InnerW, Fore, Back);
    Inc(Row);
  end;

  // Разделитель над кнопками - одинарная линия до внутренней рамки
  SepY := Row * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Color := Fore;
    MoveTo((BoxLeft + 2) * FCellW + FCellW div 2 + 1, SepY);
    LineTo((BoxLeft + BoxW - 3) * FCellW + FCellW div 2, SepY);
  end;
  Inc(Row);

  // Кнопки по центру: [ Copy ] [ Cancel ]
  ButtonsW := 0;
  for ButtonIndex := 0 to High(FDlgButtons) do
    Inc(ButtonsW, Length(FDlgButtons[ButtonIndex]) + 4 + 1);
  Dec(ButtonsW);
  ButtonCol := BoxLeft + (BoxW - ButtonsW) div 2;
  FDlgButtonRow := Row;
  for ButtonIndex := 0 to High(FDlgButtons) do
  begin
    ButtonText := '[ ' + FDlgButtons[ButtonIndex] + ' ]';
    FDlgButtonCol[ButtonIndex] := ButtonCol;
    if ButtonIndex = FDlgFocus then
      PutText(ButtonCol, Row, Length(ButtonText), ButtonText, FocusFore,
        FocusBack)
    else
      PutText(ButtonCol, Row, Length(ButtonText), ButtonText, ButtonFore,
        ButtonBack);
    Inc(ButtonCol, Length(ButtonText) + 1);
  end;
  // Открытый список поля - поверх всего окна
  if FDlgDrop >= 0 then
    DrawDialogDrop;
end;

// ---------------------------------------------------------------------------
//  F5 - F8: копирование, перенос, папка, удаление
// ---------------------------------------------------------------------------

// Имена для операции: выделенные, а нет выделенных (или ACurrentOnly) -
// файл под курсором. '..' не берётся.
function TFarView.CollectNames(ACurrentOnly: Boolean): TFarNames;
var
  Panel: TFarPanel;
  ItemIndex, NameCount: Integer;
begin
  Result := nil;
  Panel := ActivePanel;
  if Panel.Count = 0 then
    Exit;
  if not ACurrentOnly and (Panel.SelCount > 0) then
  begin
    SetLength(Result, Panel.SelCount);
    NameCount := 0;
    for ItemIndex := 0 to Panel.Count - 1 do
      if Panel.FItems[ItemIndex].Selected then
      begin
        Result[NameCount] := Panel.FItems[ItemIndex].Name;
        Inc(NameCount);
      end;
    SetLength(Result, NameCount);
  end
  else if (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) and
          not Panel.FItems[Panel.Cursor].IsUp then
  begin
    SetLength(Result, 1);
    Result[0] := Panel.FItems[Panel.Cursor].Name;
  end;
end;

procedure TFarView.StartCopy(AMove, ACurrentOnly: Boolean);
var
  Names: TFarNames;
  Subject, Prompt, Target: WideString;
begin
  // Из архива: F5 - распаковать, F6 - распаковать и удалить из архива,
  // Shift+F6 - переименовать в архиве; Shift+F5 - нельзя
  if ActivePanel.IsArchive then
  begin
    if ACurrentOnly and AMove then
      StartArcRename
    else if ACurrentOnly then
      ArcBlocked
    else
      StartArcExtract(AMove);
    Exit;
  end;
  // В архив другой панели: F5 - добавить, F6 - добавить и удалить здесь
  if not ACurrentOnly and FPanels[1 - FActive].IsArchive then
  begin
    StartArcPut(AMove);
    Exit;
  end;
  // F5 на файлы адресов FAR Manager (FTP-плагин) в список адресов FTP
  // другой панели - добавить адреса
  if not ACurrentOnly and not AMove and not ActivePanel.IsFtp and
     (FPanels[1 - FActive].FFtpMode = 1) then
  begin
    FtpImportHosts;
    Exit;
  end;
  // На панель FTP (папка сервера) - закачать
  if not ACurrentOnly and (FPanels[1 - FActive].FFtpMode = 2) and
     not ActivePanel.IsFtp and not ActivePanel.IsArchive then
  begin
    FtpStartCopyTo(AMove);
    Exit;
  end;
  if not ACurrentOnly and FPanels[1 - FActive].IsFtp then
  begin
    Status(FarProduct + ': FTP - сначала войдите на сервер в другой панели');
    Exit;
  end;
  Names := CollectNames(ACurrentOnly);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  // F5 / F6 - в папку другой панели; Shift+F5 / Shift+F6 - новое имя
  // в той же папке
  if ACurrentOnly then
    Target := Names[0]
  else
    Target := FPanels[1 - FActive].Path;
  if Length(Names) = 1 then
    Subject := '"' + Names[0] + '"'
  else
    Subject := IntToStr(Length(Names)) + ' items';
  if AMove then
  begin
    Prompt := 'Rename or move ' + Subject + ' to:';
    DlgOpen(fdMove, FarDlgTitleMove, [Prompt], False, False, True, Target,
      ['Rename', 'Cancel']);
  end
  else
  begin
    Prompt := 'Copy ' + Subject + ' to:';
    DlgOpen(fdCopy, FarDlgTitleCopy, [Prompt], False, False, True, Target,
      ['Copy', 'Cancel']);
  end;
end;

// ---------------------------------------------------------------------------
//  F4 / Shift+F4: файл - в редактор unIDE (OnEditFile, делает Unit1)
// ---------------------------------------------------------------------------

procedure TFarView.EditCurrent;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor < 0) or
     (Panel.Cursor >= Panel.Count) then
    Exit;
  // Папку F4 не открывает (так в FAR)
  if Panel.FItems[Panel.Cursor].IsDir then
    Exit;
  // Файл из архива - во временную папку и в редактор; F2 - обратно в архив
  if Panel.IsArchive then
  begin
    ArcOpenFile(2, False);
    Exit;
  end;
  OpenEditor(Panel.Path + Panel.FItems[Panel.Cursor].Name);
end;

procedure TFarView.StartEditNew;
begin
  if ArcBlocked or (ActivePanel.Path = '') then
    Exit;
  DlgOpen(fdEditNew, 'Editor', ['File to edit:'], False, False, True, '',
    ['OK', 'Cancel']);
end;

// Shift+F4: есть файл - открыть; нет - создать пустой (и недостающие
// папки) и открыть
procedure TFarView.DoEditNew(const AName: WideString);
var
  Name, FullPath, FileDir, FileName: WideString;
  FileHandle: THandle;
  Created: Boolean;
  ItemIndex: Integer;
begin
  Name := FarTrimW(AName);
  if Name = '' then
    Exit;
  FullPath := FarFullPath(ActivePanel.Path, Name);
  if FarDirExists(FullPath) then
  begin
    Status(FarProduct + ': это папка: ' + FullPath);
    Exit;
  end;
  Created := False;
  if FarGetAttributes(PWideChar(FullPath)) = FarInvalidAttr then
  begin
    FarSplitPath(FullPath, FileDir, FileName);
    if (FileDir <> '') and not FarForceDirs(FileDir) then
    begin
      Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
      Exit;
    end;
    FileHandle := FarCreateFile(PWideChar(FullPath), GENERIC_WRITE, 0, nil,
      CREATE_NEW, FILE_ATTRIBUTE_NORMAL, 0);
    if FileHandle = INVALID_HANDLE_VALUE then
    begin
      Status(FarProduct + ': файл не создать: ' + SysErrorMessage(GetLastError));
      Exit;
    end;
    CloseHandle(FileHandle);
    Created := True;
    // Новый файл в той же папке - курсор на него
    if FarSameName(FileDir, ActivePanel.Path) then
    begin
      ActivePanel.Reread;
      ItemIndex := ActivePanel.IndexOfName(FileName);
      if ItemIndex >= 0 then
        ActivePanel.Cursor := ItemIndex;
      EnsureVisible(ActivePanel);
      Invalidate;
    end;
  end;
  OpenEditor(FullPath);
end;

procedure TFarView.SetSingle(APanel: Integer);
begin
  if (APanel < -1) or (APanel > 1) then
    APanel := -1;
  FSingle := APanel;
  if APanel >= 0 then
    FActive := APanel;
  UpdateGrid;
  Invalidate;
end;

function TFarView.ActiveIndex: Integer;
begin
  Result := FActive;
end;

// ---------------------------------------------------------------------------
//  Для вкладок папок uniFAR (FarTabs.pas)
// ---------------------------------------------------------------------------

function TFarView.ActivePath: WideString;
begin
  if ActivePanel.IsFtp or ActivePanel.IsArchive then
    Result := ActivePanel.DisplayPath
  else
    Result := ActivePanel.Path;
end;

function TFarView.ActiveCursorItem: WideString;
begin
  Result := '';
  if (ActivePanel.Cursor >= 0) and (ActivePanel.Cursor < ActivePanel.Count) then
    Result := ActivePanel.FItems[ActivePanel.Cursor].Name;
end;

function TFarView.TabsAllowed: Boolean;
begin
  Result := (FDlgKind = fdNone) and (FMenuKind = fmNone) and
    not FFindOpen and not FPickOpen and not FSwOpen and (FHelp = nil) and
    not FPanelsHidden and not EditorShown(FActive) and not ActivePanel.IsFtp and
    not ActivePanel.IsArchive;
end;

function TFarView.HistoryCount: Integer;
begin
  Result := Length(FHistory);
end;

function TFarView.HistoryItem(AIndex: Integer): WideString;
begin
  if (AIndex >= 0) and (AIndex <= High(FHistory)) then
    Result := FHistory[AIndex]
  else
    Result := '';
end;

function TFarView.HistoryIsLocked(AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex <= High(FHistoryLock)) and
    FHistoryLock[AIndex];
end;

procedure TFarView.HistoryAddPath(const APath: WideString);
begin
  HistoryAdd(APath);
  Invalidate;
end;

function TFarView.HistoryRemovePath(const APath: WideString): Integer;
var
  HistoryIndex: Integer;
begin
  SetLength(FHistoryLock, Length(FHistory));
  HistoryIndex := HistoryFind(APath);
  if HistoryIndex < 0 then
    Result := 0
  else if FHistoryLock[HistoryIndex] then
    Result := -1
  else
  begin
    HistoryDelete(HistoryIndex);
    Result := 1;
  end;
  Invalidate;
end;

procedure TFarView.StatusText(const AText: string);
begin
  Status(AText);
end;

procedure TFarView.ShowFolder(const APath: WideString);
begin
  if (APath = '') or not FarDirExists(APath) then
    Exit;
  if ActivePanel.IsFtp or ActivePanel.IsArchive or EditorShown(FActive) then
    FActive := 1 - FActive;
  ChangeDir(ActivePanel, FarWithSlash(APath), '');
  Invalidate;
end;

procedure TFarView.ShowFile(const AFileName: WideString);
var
  FileDir, FileName: WideString;
  Panel: TFarPanel;
  ItemIndex: Integer;
begin
  FarSplitPath(AFileName, FileDir, FileName);
  if (FileDir = '') or (FileName = '') then
    Exit;
  Panel := ActivePanel;
  // Панель на FTP - остаётся на нём
  if Panel.IsFtp then
    Exit;
  if not Panel.IsArchive and
     FarSameName(FarWithSlash(FileDir), Panel.Path) then
  begin
    ItemIndex := Panel.IndexOfName(FileName);
    if ItemIndex < 0 then
    begin
      Panel.Reread;
      ItemIndex := Panel.IndexOfName(FileName);
    end;
    if ItemIndex >= 0 then
      Panel.Cursor := ItemIndex;
    EnsureVisible(Panel);
    Invalidate;
  end
  else if FarDirExists(FileDir) then
    ChangeDir(Panel, FileDir, FileName);
end;

procedure TFarView.StartMkDir;
begin
  if ActivePanel.IsArchive then
  begin
    if not ArcCanChange(ActivePanel) then
      Exit;
  end
  else if ActivePanel.Path = '' then
    Exit;
  DlgOpen(fdMkDir, 'Make folder', ['Create the folder:'], False, False, True,
    '', ['OK', 'Cancel']);
end;

procedure TFarView.StartDelete(ACurrentOnly, APermanent: Boolean);
var
  Names: TFarNames;
  Lines: TFarNames;
  ItemIndex: Integer;
  What: WideString;
begin
  // В архиве: F8 / Shift+Del - удалить из архива (7z.exe d)
  if ActivePanel.IsArchive then
  begin
    StartArcDelete(ACurrentOnly);
    Exit;
  end;
  Names := CollectNames(ACurrentOnly);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  FDlgPermanent := APermanent;
  if Length(Names) = 1 then
  begin
    ItemIndex := ActivePanel.IndexOfName(Names[0]);
    if (ItemIndex >= 0) and ActivePanel.FItems[ItemIndex].IsDir then
      What := 'the folder'
    else
      What := 'the file';
    SetLength(Lines, 3);
    Lines[0] := 'Do you wish to delete';
    Lines[1] := What;
    Lines[2] := Names[0];
  end
  else
  begin
    SetLength(Lines, 2);
    Lines[0] := 'Do you wish to delete';
    Lines[1] := IntToStr(Length(Names)) + ' items';
  end;
  if APermanent then
  begin
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := 'bypassing the Recycle Bin';
  end;
  DlgOpen(fdDelete, 'Delete', Lines, True, True, False, '',
    ['Delete', 'Cancel']);
end;

procedure TFarView.DoCopyMove(AMove: Boolean; const ATarget: WideString);
var
  Source: TFarPanel;
  Target, TargetDir, DestPath, SourceDir, TargetName, NewName: WideString;
  NameIndex: Integer;
  IntoDir: Boolean;
begin
  Source := ActivePanel;
  Target := FarTrimW(ATarget);
  if (Target = '') or (Length(FDlgNames) = 0) then
    Exit;
  Target := FarFullPath(Source.Path, Target);
  NewName := '';

  // В папку: путь кончается на '\', папка уже есть или имён несколько.
  // Иначе (одно имя) - копия / перенос под новым именем.
  IntoDir := (Target[Length(Target)] = FarSep) or FarDirExists(Target) or
             (Length(FDlgNames) > 1);
  if IntoDir then
  begin
    TargetDir := FarWithSlash(Target);
    if FarSameName(TargetDir, Source.Path) then
    begin
      if not AMove then
        Status(FarProduct + ': нельзя копировать файл сам в себя');
      Exit;
    end;
    // Папку нельзя копировать или переносить внутрь неё самой
    for NameIndex := 0 to High(FDlgNames) do
      if FarSameName(Copy(TargetDir, 1,
           Length(Source.Path + FDlgNames[NameIndex]) + 1),
           Source.Path + FDlgNames[NameIndex] + FarSep) then
      begin
        Status(FarProduct + ': нельзя копировать или переносить папку в саму себя');
        Exit;
      end;
    if not FarForceDirs(TargetDir) then
    begin
      Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
      Exit;
    end;
    if Length(TargetDir) > 3 then
      DestPath := Copy(TargetDir, 1, Length(TargetDir) - 1)
    else
      DestPath := TargetDir;
  end
  else
  begin
    if FarSameName(Target, Source.Path + FDlgNames[0]) then
    begin
      if not AMove then
        Status(FarProduct + ': нельзя копировать файл сам в себя');
      Exit;
    end;
    FarSplitPath(Target, SourceDir, TargetName);
    if (SourceDir <> '') and not FarForceDirs(SourceDir) then
    begin
      Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
      Exit;
    end;
    if FarSameName(SourceDir, Source.Path) then
      NewName := TargetName;  // курсор - на новое имя
    DestPath := Target;
  end;

  // План: файл -> файл; файлы, что уже есть, - вопросы (окно Warning, как
  // в FAR), потом одна операция FarFileOp (CopyRun)
  FCopySteps := nil;
  FCopyDirs := nil;
  FCopyMove := AMove;
  FCopyFocus := NewName;
  FCopyAsk := 0;
  FCopyRemember := -1;
  FCopyMismatch := 0;
  for NameIndex := 0 to High(FDlgNames) do
    if IntoDir then
      CopyPlan(Source.Path + FDlgNames[NameIndex],
        TargetDir + FDlgNames[NameIndex])
    else
      CopyPlan(Source.Path + FDlgNames[NameIndex], DestPath);
  CopyAskNext;
end;

procedure TFarView.DoMkDir(const AName: WideString);
var
  Name, FullPath, FirstPart: WideString;
  SlashPos: Integer;
begin
  Name := FarTrimW(AName);
  if Name = '' then
    Exit;
  if ActivePanel.IsArchive then
  begin
    ArcMkDir(Name);
    Exit;
  end;
  FullPath := FarFullPath(ActivePanel.Path, Name);
  if not FarForceDirs(FullPath) then
  begin
    Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
    Exit;
  end;
  // 'a\b\c' - курсор на 'a'
  FirstPart := Name;
  SlashPos := 1;
  while (SlashPos <= Length(FirstPart)) and (FirstPart[SlashPos] <> FarSep) do
    Inc(SlashPos);
  FirstPart := Copy(FirstPart, 1, SlashPos - 1);
  if (Length(FirstPart) >= 2) and (FirstPart[2] = ':') then
    FirstPart := '';
  AfterOperation(FirstPart);
end;

procedure TFarView.DoDelete;
var
  NameIndex: Integer;
begin
  if Length(FDlgNames) = 0 then
    Exit;
  // Подтверждение уже было; дальше - вопросы о непустых папках и файлах
  // только для чтения (DelAskNext), потом удаление (DelRun)
  SetLength(FDelKeep, Length(FDlgNames));
  for NameIndex := 0 to High(FDelKeep) do
    FDelKeep[NameIndex] := True;
  FDelAsk := 0;
  FDelFolderAll := False;
  FDelReadOnlyMode := 0;
  DelAskNext;
end;

// После операции - обе панели перечитать, курсор на AFocusName (если задан)
procedure TFarView.AfterOperation(const AFocusName: WideString);
var
  ItemIndex: Integer;
begin
  ActivePanel.Reread;
  if AFocusName <> '' then
  begin
    ItemIndex := ActivePanel.IndexOfName(AFocusName);
    if ItemIndex >= 0 then
      ActivePanel.Cursor := ItemIndex;
  end;
  FPanels[1 - FActive].Reread;
  EnsureVisible(FPanels[0]);
  EnsureVisible(FPanels[1]);
  FWatchDirty[0] := False;
  FWatchDirty[1] := False;
  FDlgNames := nil;
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Операции с файлами (FarFileOp): идут порциями по таймеру OpTick, окно
//  хода рисует DrawOpProgress (поверх панелей, как в FAR), ошибка - окно
//  Error (Retry, Skip, Skip all, Cancel), Esc - вопрос о прерывании
// ---------------------------------------------------------------------------

procedure TFarView.OpStart(AJob: TFarFileOp; AUse: TFarOpUse);
begin
  FOpJob := AJob;
  FOpUse := AUse;
  FOpStartTick := GetTickCount;
  // Слежение за папками ждёт конца: панели перечитает OpFinish
  FBusy := True;
  FOpTimer.Enabled := True;
  // Первая порция - сразу: короткая операция кончается без окна хода
  OpTick(nil);
end;

procedure TFarView.OpTick(Sender: TObject);
begin
  if FOpJob = nil then
  begin
    FOpTimer.Enabled := False;
    Exit;
  end;
  // Окно ошибки или вопрос о прерывании открыт - работа стоит
  if FDlgKind in [fdOpError, fdOpAbort] then
    Exit;
  case FOpJob.Step(FarOpSliceMs) of
    osError:
      OpShowError;
    osDone:
      begin
        OpFinish;
        Exit;
      end;
  end;
  Invalidate;
end;

procedure TFarView.OpShowError;
var
  Lines: TFarNames;
  ErrorText: WideString;

  procedure AddLine(const AText: WideString);
  begin
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := AText;
  end;

begin
  Lines := nil;
  AddLine(FOpJob.ErrorTitle);
  AddLine(FarFitName(FOpJob.ErrorPath, 60));
  if FOpJob.ErrorDest <> '' then
  begin
    AddLine('to');
    AddLine(FarFitName(FOpJob.ErrorDest, 60));
  end;
  ErrorText := FarTrimW(FOpJob.ErrorText);
  if ErrorText <> '' then
    AddLine(ErrorText);
  DlgOpen(fdOpError, 'Error', Lines, True, True, False, '',
    ['Retry', 'Skip', 'Skip all', 'Cancel']);
end;

// Ответ в окне Error: 0 - Retry, 1 - Skip, 2 - Skip all, остальное - Cancel
procedure TFarView.OpAnswer(AButton: Integer);
begin
  if FOpJob = nil then
    Exit;
  case AButton of
    0: FOpJob.Answer(oaRetry);
    1: FOpJob.Answer(oaSkip);
    2: FOpJob.Answer(oaSkipAll);
  else
    FOpJob.Answer(oaCancel);
  end;
  if FOpJob.State = osDone then
    OpFinish
  else
    Invalidate;
end;

procedure TFarView.OpFinish;
var
  Job: TFarFileOp;
begin
  Job := FOpJob;
  FOpJob := nil;
  FOpTimer.Enabled := False;
  FBusy := False;
  if Job = nil then
    Exit;
  try
    case FOpUse of
      ouCopy:
        CopyFinish(Job);
      ouDelete:
        DelFinish(Job);
    end;
  finally
    Job.Free;
  end;
  Invalidate;
end;

// Окно хода на экране: операция с файлами, распаковка / упаковка, FTP
function TFarView.OpShown: Boolean;
begin
  Result := (FOpJob <> nil) or
    ((FArcProgress <> nil) and FArcProgress.Active) or
    ((FFtpProgress <> nil) and FFtpProgress.Active);
end;

// Клавиши при окне хода: Esc (и Ctrl+Break) - прервать, остальные - ничего
function TFarView.OpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
begin
  Result := True;
  if not ((AKey = VK_ESCAPE) or (AKey = VK_CANCEL)) then
    Exit;
  if FOpJob <> nil then
    // Как в FAR: сначала вопрос (Esc в нём - No, работа идёт дальше)
    DlgOpen(fdOpAbort, OpTitle, ['Operation has been interrupted',
      'Do you really want to cancel it?'], True, True, False, '',
      ['Yes', 'No'])
  else if (FArcProgress <> nil) and FArcProgress.Active then
    FArcProgress.Cancel
  else if (FFtpProgress <> nil) and FFtpProgress.Active then
    // Передача FTP: тоже с вопросом - случайный Esc её не обрывает
    DlgOpen(fdOpAbort, FFtpProgress.Title, ['Operation has been interrupted',
      'Do you really want to cancel it?'], True, True, False, '',
      ['Yes', 'No']);
  Invalidate;
end;

function TFarView.OpTitle: WideString;
begin
  Result := '';
  if FOpJob = nil then
    Exit;
  case FOpJob.Kind of
    okCopy:
      Result := FarDlgTitleCopy;
    okMove:
      if (FOpUse = ouCopy) and FCopyArc then
        Result := 'Extract'
      else
        Result := 'Move';
  else
    Result := 'Delete';
  end;
end;

procedure TFarView.ProgressChanged(Sender: TObject);
begin
  Invalidate;
end;

// '00:01:05'
function FarOpTime(AMs: Int64): WideString;
var
  Seconds: Int64;
begin
  Seconds := AMs div 1000;
  Result := WideString(Format('%.2d:%.2d:%.2d', [Integer(Seconds div 3600),
    Integer(Seconds div 60 mod 60), Integer(Seconds mod 60)]));
end;

// Скорость: '850 B/s', '12.4 MB/s'
function FarOpSpeed(ABytesPerSec: Int64): WideString;
begin
  if ABytesPerSec < 1024 then
    Result := WideString(IntToStr(ABytesPerSec) + ' B/s')
  else if ABytesPerSec < 1024 * 1024 then
    Result := WideString(Format('%.1f KB/s', [ABytesPerSec / 1024]))
  else if ABytesPerSec < Int64(1024) * 1024 * 1024 then
    Result := WideString(Format('%.1f MB/s', [ABytesPerSec / (1024 * 1024)]))
  else
    Result := WideString(Format('%.1f GB/s',
      [ABytesPerSec / (1024.0 * 1024 * 1024)]));
end;

function FarOpPercent(ADone, ATotal: Int64): Integer;
begin
  if ATotal <= 0 then
    Result := 0
  else if ADone >= ATotal then
    Result := 100
  else
    Result := Integer(ADone * 100 div ATotal);
end;

// Рамка окна хода (цвета диалога), AInnerRows строк внутри. Возвращает
// место: левый край и ширину окна, начало и ширину строк, первую строку
procedure TFarView.DrawOpBox(AInnerRows: Integer; const ATitle: WideString;
  var ABoxLeft, ABoxW, AInnerLeft, AInnerW, AFirstRow: Integer);
var
  BoxH, BoxTop, Row: Integer;
begin
  ABoxW := 72;
  if ABoxW > FCols - 2 then
    ABoxW := FCols - 2;
  BoxH := AInnerRows + 4;
  ABoxLeft := (FCols - ABoxW) div 2;
  BoxTop := (PanelHeight - BoxH) div 2;
  if BoxTop < 0 then
    BoxTop := 0;
  AInnerLeft := ABoxLeft + 5;
  AInnerW := ABoxW - 10;
  AFirstRow := BoxTop + 2;
  for Row := BoxTop to BoxTop + BoxH - 1 do
    FillCells(ABoxLeft, Row, ABoxW, FPal[fpDlgBack]);
  DrawBox(ABoxLeft + 2, BoxTop + 1, ABoxLeft + ABoxW - 3, BoxTop + BoxH - 2,
    FPal[fpDlgText]);
  PutCentered(ABoxLeft, BoxTop + 1, ABoxW, ' ' + ATitle + ' ',
    FPal[fpDlgText], FPal[fpDlgBack]);
end;

// Одинарная линия поперёк окна, в середине - текст (' Total: 1 234 ')
procedure TFarView.DrawOpSep(ABoxLeft, ABoxW, ARow: Integer;
  const AText: WideString);
var
  SepY: Integer;
begin
  SepY := ARow * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Pen.Color := FPal[fpDlgText];
    MoveTo((ABoxLeft + 2) * FCellW + FCellW div 2 + 1, SepY);
    LineTo((ABoxLeft + ABoxW - 3) * FCellW + FCellW div 2, SepY);
  end;
  if AText <> '' then
    PutCentered(ABoxLeft, ARow, ABoxW, ' ' + AText + ' ', FPal[fpDlgText],
      FPal[fpDlgBack]);
end;

// Полоса хода: сделанное - цветом текста, остальное - полутоном (как
// сплошные и штрихованные клетки в FAR); справа - проценты
procedure TFarView.DrawOpBar(ACol, ARow, AWidth, APercent: Integer);
var
  BarLeft, BarRight, BarTop, BarBottom, DoneRight: Integer;
  Fore, Back, Shade: TColor;
begin
  if AWidth < 6 then
    Exit;
  if APercent < 0 then
    APercent := 0;
  if APercent > 100 then
    APercent := 100;
  Fore := ColorToRGB(FPal[fpDlgText]);
  Back := ColorToRGB(FPal[fpDlgBack]);
  // Полутон - между цветом текста и фона
  Shade := RGB((GetRValue(Fore) + GetRValue(Back) * 2) div 3,
    (GetGValue(Fore) + GetGValue(Back) * 2) div 3,
    (GetBValue(Fore) + GetBValue(Back) * 2) div 3);
  BarLeft := ACol * FCellW;
  BarRight := (ACol + AWidth - 5) * FCellW;
  BarTop := ARow * FCellH + FCellH div 5;
  BarBottom := (ARow + 1) * FCellH - FCellH div 5;
  DoneRight := BarLeft + (BarRight - BarLeft) * APercent div 100;
  with FBuffer.Canvas do
  begin
    Brush.Style := bsSolid;
    Brush.Color := Shade;
    FillRect(Rect(BarLeft, BarTop, BarRight, BarBottom));
    if DoneRight > BarLeft then
    begin
      Brush.Color := Fore;
      FillRect(Rect(BarLeft, BarTop, DoneRight, BarBottom));
    end;
  end;
  PutText(ACol + AWidth - 4, ARow, 4, WideString(Format('%3d%%', [APercent])),
    FPal[fpDlgText], FPal[fpDlgBack]);
end;

procedure TFarView.DrawOpProgress;
begin
  if FOpJob <> nil then
  begin
    // Короткая операция - без окна (не мелькает)
    if GetTickCount - FOpStartTick >= FarOpShowMs then
      DrawFileOpProgress;
  end
  else if (FArcProgress <> nil) and FArcProgress.Active then
    DrawSimpleProgress(FArcProgress)
  else if (FFtpProgress <> nil) and FFtpProgress.Active then
  begin
    if FFtpJob <> nil then
      DrawFtpProgress
    else
      DrawSimpleProgress(FFtpProgress);
  end;
end;

// Окно хода копирования / переноса / удаления, как в FAR:
//   Copying the file / имя / to / куда / полоса файла
//   --- Total: байт --- / Files processed: N of M / общая полоса
//   --- / Time, Remaining, скорость
procedure TFarView.DrawFileOpProgress;
var
  BoxLeft, BoxW, InnerLeft, InnerW, Row, RunMs: Integer;
  Fore, Back: TColor;
  IsCopy: Boolean;
  Verb, TimeLine: WideString;
  Speed, RemainMs: Int64;
begin
  Fore := FPal[fpDlgText];
  Back := FPal[fpDlgBack];
  IsCopy := FOpJob.Kind in [okCopy, okMove];
  if IsCopy then
    DrawOpBox(10, OpTitle, BoxLeft, BoxW, InnerLeft, InnerW, Row)
  else
    DrawOpBox(6, OpTitle, BoxLeft, BoxW, InnerLeft, InnerW, Row);
  if InnerW < 20 then
    Exit;
  case FOpJob.Action of
    oaScanning: Verb := 'Scanning the folder';
    oaCopying: Verb := 'Copying the file';
    oaMoving: Verb := 'Moving the file';
    oaDeleting: Verb := 'Deleting the file';
    oaRecycling: Verb := 'Moving to the Recycle Bin';
  else
    Verb := '';
  end;
  PutText(InnerLeft, Row, InnerW, Verb, Fore, Back);
  PutText(InnerLeft, Row + 1, InnerW, FarFitName(FOpJob.CurSource, InnerW),
    Fore, Back);
  RunMs := FOpJob.RunMs;
  if IsCopy then
  begin
    if FOpJob.Action <> oaScanning then
    begin
      PutText(InnerLeft, Row + 2, InnerW, 'to', Fore, Back);
      PutText(InnerLeft, Row + 3, InnerW, FarFitName(FOpJob.CurDest, InnerW),
        Fore, Back);
      DrawOpBar(InnerLeft, Row + 4, InnerW, FarOpPercent(FOpJob.FileDone,
        FOpJob.FileSize));
    end;
    DrawOpSep(BoxLeft, BoxW, Row + 5, 'Total: ' +
      WideString(FarGroupDigits(FOpJob.TotalBytes)));
    PutText(InnerLeft, Row + 6, InnerW, WideString('Files processed: ' +
      IntToStr(FOpJob.FilesDone) + ' of ' + IntToStr(FOpJob.TotalFiles)),
      Fore, Back);
    if FOpJob.TotalBytes > 0 then
      DrawOpBar(InnerLeft, Row + 7, InnerW, FarOpPercent(FOpJob.BytesDone,
        FOpJob.TotalBytes))
    else
      DrawOpBar(InnerLeft, Row + 7, InnerW, FarOpPercent(FOpJob.FilesDone,
        FOpJob.TotalFiles));
    DrawOpSep(BoxLeft, BoxW, Row + 8, '');
    // Время, оставшееся время (по байтам) и скорость
    TimeLine := 'Time: ' + FarOpTime(RunMs);
    if (RunMs > 0) and (FOpJob.BytesDone > 0) then
    begin
      Speed := FOpJob.BytesDone * 1000 div RunMs;
      if FOpJob.TotalBytes > FOpJob.BytesDone then
      begin
        RemainMs := Int64(RunMs) * (FOpJob.TotalBytes - FOpJob.BytesDone) div
          FOpJob.BytesDone;
        TimeLine := TimeLine + '   Remaining: ' + FarOpTime(RemainMs);
      end;
      TimeLine := TimeLine + '   ' + FarOpSpeed(Speed);
    end;
    PutText(InnerLeft, Row + 9, InnerW, TimeLine, Fore, Back);
  end
  else
  begin
    DrawOpBar(InnerLeft, Row + 2, InnerW, FarOpPercent(FOpJob.FilesDone,
      FOpJob.TotalFiles));
    DrawOpSep(BoxLeft, BoxW, Row + 3, '');
    PutText(InnerLeft, Row + 4, InnerW, WideString('Files processed: ' +
      IntToStr(FOpJob.FilesDone) + ' of ' + IntToStr(FOpJob.TotalFiles)),
      Fore, Back);
    PutText(InnerLeft, Row + 5, InnerW, 'Time: ' + FarOpTime(RunMs), Fore,
      Back);
  end;
end;

// Окно хода распаковки / упаковки (7z.exe) и FTP: заголовок, две строки,
// полоса с процентами
procedure TFarView.DrawSimpleProgress(AProgress: TFarProgress);
var
  BoxLeft, BoxW, InnerLeft, InnerW, Row: Integer;
begin
  DrawOpBox(5, AProgress.Title, BoxLeft, BoxW, InnerLeft, InnerW, Row);
  if InnerW < 20 then
    Exit;
  PutText(InnerLeft, Row, InnerW, FarFitName(AProgress.Line1, InnerW),
    FPal[fpDlgText], FPal[fpDlgBack]);
  PutText(InnerLeft, Row + 1, InnerW, FarFitName(AProgress.Line2, InnerW),
    FPal[fpDlgText], FPal[fpDlgBack]);
  DrawOpBar(InnerLeft, Row + 2, InnerW, AProgress.Percent);
  DrawOpSep(BoxLeft, BoxW, Row + 3, '');
  if AProgress.Cancelled then
    PutCentered(InnerLeft, Row + 4, InnerW, 'Cancelling...', FPal[fpDlgText],
      FPal[fpDlgBack])
  else
    PutCentered(InnerLeft, Row + 4, InnerW, 'Esc - cancel', FPal[fpDlgText],
      FPal[fpDlgBack]);
end;

// Окно хода FTP, как Upload / Download в FAR: откуда и куда, Current -
// текущий файл (байт из скольких, полоса), Total - всего байт и файлов
// (полоса), время, оставшееся время, скорость
procedure TFarView.DrawFtpProgress;
var
  BoxLeft, BoxW, InnerLeft, InnerW, Row, FilesDone, FilesTotal: Integer;
  Fore, Back: TColor;
  BytesDone, BytesTotal, CurSize, CurDone, Speed, RemainMs, RunMs: Int64;
  CurName, CurSource, CurTarget, TimeLine: WideString;
begin
  Fore := FPal[fpDlgText];
  Back := FPal[fpDlgBack];
  FFtpJob.Progress(BytesDone, BytesTotal, FilesDone, FilesTotal, CurName);
  FFtpJob.CurFile(CurSource, CurTarget, CurSize, CurDone);
  if CurSource = '' then
    CurSource := CurName;
  DrawOpBox(9, FFtpProgress.Title, BoxLeft, BoxW, InnerLeft, InnerW, Row);
  if InnerW < 20 then
    Exit;
  if CurSource = '' then
    PutText(InnerLeft, Row, InnerW, FarFitName(FFtpProgress.Line1, InnerW),
      Fore, Back)
  else
    PutText(InnerLeft, Row, InnerW, FarFitName(CurSource, InnerW), Fore, Back);
  PutText(InnerLeft, Row + 1, InnerW, FarFitName(CurTarget, InnerW), Fore,
    Back);
  DrawOpSep(BoxLeft, BoxW, Row + 2, WideString('Current: ' +
    FarGroupDigits(CurDone) + ' of ' + FarGroupDigits(CurSize)));
  DrawOpBar(InnerLeft, Row + 3, InnerW, FarOpPercent(CurDone, CurSize));
  DrawOpSep(BoxLeft, BoxW, Row + 4, WideString('Total: ' +
    FarGroupDigits(BytesDone) + ' of ' + FarGroupDigits(BytesTotal)));
  PutText(InnerLeft, Row + 5, InnerW, WideString('Files processed: ' +
    IntToStr(FilesDone) + ' of ' + IntToStr(FilesTotal)), Fore, Back);
  if BytesTotal > 0 then
    DrawOpBar(InnerLeft, Row + 6, InnerW, FarOpPercent(BytesDone, BytesTotal))
  else
    DrawOpBar(InnerLeft, Row + 6, InnerW, FarOpPercent(FilesDone, FilesTotal));
  DrawOpSep(BoxLeft, BoxW, Row + 7, '');
  RunMs := GetTickCount - FFtpStartTick;
  TimeLine := 'Time: ' + FarOpTime(RunMs);
  if (RunMs > 0) and (BytesDone > 0) then
  begin
    Speed := BytesDone * 1000 div RunMs;
    if BytesTotal > BytesDone then
    begin
      RemainMs := RunMs * (BytesTotal - BytesDone) div BytesDone;
      TimeLine := TimeLine + '   Remaining: ' + FarOpTime(RemainMs);
    end;
    TimeLine := TimeLine + '   ' + FarOpSpeed(Speed);
  end;
  if FFtpProgress.Cancelled then
    TimeLine := 'Cancelling...';
  PutText(InnerLeft, Row + 8, InnerW, TimeLine, Fore, Back);
end;

// ---------------------------------------------------------------------------
//  Слежение за папками панелей: FindFirstChangeNotification на каждую,
//  сигналы опрашивает таймер. Перечитывается, когда сигналы затихли
//  (копирование многих файлов даёт их подряд), но не реже FarWatchMaxDelay.
//  Окно спрятано - слежение снято: открытый handle папки мешает удалить её.
// ---------------------------------------------------------------------------

procedure TFarView.WatchStop;
var
  PanelIndex: Integer;
begin
  for PanelIndex := 0 to 1 do
  begin
    if FWatch[PanelIndex] <> 0 then
      FarFindCloseChange(FWatch[PanelIndex]);
    FWatch[PanelIndex] := 0;
    FWatchPath[PanelIndex] := '';
    FWatchDirty[PanelIndex] := False;
  end;
end;

// Мигание каретки: перерисовка, только когда окно в фокусе
procedure TFarView.CaretTick(Sender: TObject);
begin
  if not Focused then
  begin
    FCaretOn := True;
    Exit;
  end;
  FCaretOn := not FCaretOn;
  Invalidate;
end;

procedure TFarView.CaretRestart;
begin
  FCaretOn := True;
  if FCaretTimer <> nil then
  begin
    FCaretTimer.Enabled := False;
    FCaretTimer.Enabled := True;
  end;
end;

procedure TFarView.WatchTick(Sender: TObject);
var
  PanelIndex: Integer;
  Panel: TFarPanel;
  NowTick: Cardinal;
  UpperPath, ChildName: WideString;
  AnyDirty: Boolean;
begin
  // Ответ сервера FTP
  FtpCheck;
  if not Visible or not HandleAllocated then
  begin
    if (FWatch[0] <> 0) or (FWatch[1] <> 0) then
      WatchStop;
    Exit;
  end;
  if FBusy then
    Exit;
  NowTick := GetTickCount;
  AnyDirty := False;
  for PanelIndex := 0 to 1 do
  begin
    Panel := FPanels[PanelIndex];
    if Panel.Path <> FWatchPath[PanelIndex] then
    begin
      if FWatch[PanelIndex] <> 0 then
        FarFindCloseChange(FWatch[PanelIndex]);
      FWatch[PanelIndex] := 0;
      FWatchPath[PanelIndex] := Panel.Path;
      if Panel.Path <> '' then
      begin
        FWatch[PanelIndex] := FarFindFirstChange(PWideChar(Panel.Path),
          False, FarNotifyFilter);
        if FWatch[PanelIndex] = INVALID_HANDLE_VALUE then
          FWatch[PanelIndex] := 0;
      end;
    end;
    if (FWatch[PanelIndex] <> 0) and
       (WaitForSingleObject(FWatch[PanelIndex], 0) = WAIT_OBJECT_0) then
    begin
      FarFindNextChange(FWatch[PanelIndex]);
      if not FWatchDirty[0] and not FWatchDirty[1] then
        FWatchFirstTick := NowTick;
      FWatchDirty[PanelIndex] := True;
      FWatchLastTick := NowTick;
    end;
    if FWatchDirty[PanelIndex] then
      AnyDirty := True;
  end;

  if not AnyDirty or (FDlgKind <> fdNone) or (FMenuKind <> fmNone) then
    Exit;
  if (NowTick - FWatchLastTick < FarWatchQuiet) and
     (NowTick - FWatchFirstTick < FarWatchMaxDelay) then
    Exit;

  for PanelIndex := 0 to 1 do
    if FWatchDirty[PanelIndex] then
    begin
      FWatchDirty[PanelIndex] := False;
      Panel := FPanels[PanelIndex];
      if (Panel.Path <> '') and not FarDirExists(Panel.Path) then
      begin
        // Папку удалили - ближайшая существующая выше, как в FAR
        UpperPath := Panel.Path;
        while (UpperPath <> '') and not FarDirExists(UpperPath) do
          UpperPath := FarParentOf(UpperPath, ChildName);
        if UpperPath <> '' then
          ChangeDir(Panel, UpperPath, '');
      end
      else
        Panel.Reread;
      EnsureVisible(Panel);
    end;
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Меню в духе FAR (VMenu): белым по бирюзовому, пункт под курсором -
//  белым по чёрному, буква быстрого выбора - жёлтая. Стрелки, Home/End,
//  PgUp/PgDn, Enter - выбрать, буква - выбрать пункт с этой буквой,
//  Esc / F10 - закрыть. В истории папок Del удаляет пункт.
// ---------------------------------------------------------------------------

// Текст пункта без '&': AHotPos - номер буквы быстрого выбора (0 - нет).
// '&&' - сам знак '&'.
function FarStripAmp(const AText: WideString; var AHotPos: Integer): WideString;
var
  CharIndex: Integer;
begin
  Result := '';
  AHotPos := 0;
  CharIndex := 1;
  while CharIndex <= Length(AText) do
  begin
    if (AText[CharIndex] = '&') and (CharIndex < Length(AText)) then
    begin
      Inc(CharIndex);
      if (AText[CharIndex] <> '&') and (AHotPos = 0) then
        AHotPos := Length(Result) + 1;
    end;
    Result := Result + AText[CharIndex];
    Inc(CharIndex);
  end;
end;

// Знак '&' в тексте пункта - буквально (пути в истории папок)
function FarEscapeAmp(const AText: WideString): WideString;
var
  CharIndex: Integer;
begin
  Result := '';
  for CharIndex := 1 to Length(AText) do
  begin
    if AText[CharIndex] = '&' then
      Result := Result + '&';
    Result := Result + AText[CharIndex];
  end;
end;

function FarPadRight(const AText: WideString; AWidth: Integer): WideString;
begin
  Result := AText;
  while Length(Result) < AWidth do
    Result := Result + ' ';
end;

procedure TFarView.MenuOpen(AKind: TFarMenuKind; const ATitle: WideString;
  const AItems: TFarMenuItems; ACursor, APanel: Integer);
begin
  if Length(AItems) = 0 then
    Exit;
  FMenuKind := AKind;
  FMenuTitle := ATitle;
  FMenuItems := AItems;
  FMenuCursor := ACursor;
  if (FMenuCursor < 0) or (FMenuCursor >= Length(AItems)) then
    FMenuCursor := 0;
  FMenuTop := 0;
  FMenuPanel := APanel;
  FMenuRows := 0;
  Invalidate;
end;

procedure TFarView.MenuClose;
begin
  FMenuKind := fmNone;
  FMenuItems := nil;
  FMenuRows := 0;
  Invalidate;
end;

// Курсор на ADelta пунктов, разделители пропускаются. Шаг на 1 с края
// списка переходит на другой край (так в FAR).
procedure TFarView.MenuMove(ADelta: Integer);
var
  ItemCount, Target, Step: Integer;
begin
  ItemCount := Length(FMenuItems);
  if ItemCount = 0 then
    Exit;
  if Abs(ADelta) = 1 then
  begin
    Target := FMenuCursor;
    repeat
      Target := (Target + ADelta + ItemCount) mod ItemCount;
    until not MenuSkip(Target) or (Target = FMenuCursor);
  end
  else
  begin
    Target := FMenuCursor + ADelta;
    if Target < 0 then
      Target := 0;
    if Target >= ItemCount then
      Target := ItemCount - 1;
    if ADelta < 0 then
      Step := 1
    else
      Step := -1;
    while MenuSkip(Target) and (Target + Step >= 0) and
          (Target + Step < ItemCount) do
      Inc(Target, Step);
  end;
  FMenuCursor := Target;
end;

function TFarView.MenuKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  ItemIndex, HotPos, HistoryIndex: Integer;
  ItemText: WideString;
  HotChar: Integer;
begin
  // Пока меню открыто, клавиши - только ему
  Result := True;
  // Правила раскраски: Ins, Del, пробел, F4, Ctrl+стрелки
  if (FMenuKind = fmHiRules) and HiRulesKey(AKey, AShift, ACtrl, AAlt) then
    Exit;
  // Элементы палитры: Del - стандартный цвет
  if (FMenuKind = fmPalItems) and (AKey = VK_DELETE) and
     (FMenuCursor >= 0) and (FMenuCursor <= High(FMenuItems)) then
  begin
    PalItemDefault(TFarPalItem(FMenuItems[FMenuCursor].Tag));
    Exit;
  end;
  case AKey of
    VK_ESCAPE, VK_F10:
      // Элементы палитры - обратно в группы
      if (AKey = VK_ESCAPE) and (FMenuKind = fmPalItems) then
        ShowPalGroups(FarPalGroupIndex(FPalGroupFirst))
      else
        MenuClose;
    VK_UP:
      MenuMove(-1);
    VK_DOWN:
      MenuMove(1);
    VK_HOME:
      begin
        FMenuCursor := 0;
        MenuMove(0);
      end;
    VK_END:
      begin
        FMenuCursor := High(FMenuItems);
        MenuMove(0);
      end;
    VK_PRIOR:
      MenuMove(-FMenuRows + 1);
    VK_NEXT:
      MenuMove(FMenuRows - 1);
    VK_RETURN:
      MenuActivate(FMenuCursor);
    VK_INSERT:
      // История папок: Ins - закрепить / открепить папку
      if (FMenuKind = fmHistory) and (FMenuCursor >= 0) and
         (FMenuCursor <= High(FMenuItems)) then
      begin
        HistoryIndex := HistoryFind(FMenuItems[FMenuCursor].Data);
        if HistoryIndex >= 0 then
        begin
          FHistoryLock[HistoryIndex] := not FHistoryLock[HistoryIndex];
          if FHistoryLock[HistoryIndex] then
            FMenuItems[FMenuCursor].Mark := FarCheckMark
          else
            FMenuItems[FMenuCursor].Mark := ' ';
          Invalidate;
        end;
      end;
    VK_DELETE:
      // История папок: Shift+Del - убрать папку под курсором (кроме
      // закреплённой), Del - очистить историю, закреплённые остаются
      if (FMenuKind = fmHistory) and AShift and (FMenuCursor >= 0) and
         (FMenuCursor <= High(FMenuItems)) then
      begin
        HistoryIndex := HistoryFind(FMenuItems[FMenuCursor].Data);
        if (HistoryIndex >= 0) and FHistoryLock[HistoryIndex] then
          Status(FarProduct + ': папка закреплена (Ins - открепить)')
        else
        begin
          if HistoryIndex >= 0 then
            HistoryDelete(HistoryIndex);
          for ItemIndex := FMenuCursor to High(FMenuItems) - 1 do
            FMenuItems[ItemIndex] := FMenuItems[ItemIndex + 1];
          SetLength(FMenuItems, Length(FMenuItems) - 1);
          if Length(FMenuItems) = 0 then
            MenuClose
          else if FMenuCursor > High(FMenuItems) then
            FMenuCursor := High(FMenuItems);
          Invalidate;
        end;
      end
      else if (FMenuKind = fmHistory) and not ACtrl and not AAlt then
      begin
        HistoryIndex := High(FHistoryLock);
        while (HistoryIndex >= 0) and FHistoryLock[HistoryIndex] do
          Dec(HistoryIndex);
        if HistoryIndex < 0 then
          Status(FarProduct + ': в истории только закреплённые папки')
        else
        begin
          FHiDelIdx := FMenuCursor;
          MenuClose;
          DlgOpen(fdHistClear, 'Folders history',
            ['Clear folders history?', 'Locked folders will be kept'],
            True, True, False, '', ['Clear', 'Cancel']);
        end;
      end;
  else
    // Буква или Alt+буква - пункт с этой буквой быстрого выбора
    if not ACtrl and
       (((AKey >= Ord('A')) and (AKey <= Ord('Z'))) or
        ((AKey >= Ord('0')) and (AKey <= Ord('9')))) then
      for ItemIndex := 0 to High(FMenuItems) do
      begin
        if MenuSkip(ItemIndex) then
          Continue;
        ItemText := FarStripAmp(FMenuItems[ItemIndex].Text, HotPos);
        if HotPos = 0 then
          Continue;
        HotChar := Ord(ItemText[HotPos]);
        if (HotChar >= Ord('a')) and (HotChar <= Ord('z')) then
          Dec(HotChar, 32);
        if HotChar = AKey then
        begin
          FMenuCursor := ItemIndex;
          MenuActivate(ItemIndex);
          Break;
        end;
      end;
  end;
end;

procedure TFarView.MenuActivate(AIndex: Integer);
var
  Item: TFarMenuItem;
  Kind: TFarMenuKind;
  PanelIndex: Integer;
  Panel: TFarPanel;
  Pal: TFarPalette;
begin
  if (AIndex < 0) or (AIndex > High(FMenuItems)) then
    Exit;
  Item := FMenuItems[AIndex];
  if Item.Separator or Item.Disabled then
    Exit;
  Kind := FMenuKind;
  PanelIndex := FMenuPanel;
  MenuClose;
  case Kind of
    fmDrive:
      // Буква - смена диска; путь (том без буквы, подключённый в папку) -
      // в эту папку
      if Item.Data = FarFtpMenuData then
        OpenFtpHosts(PanelIndex)
      else if (Length(Item.Data) = 1) and (Item.Data <> '/') then
        SelectDrive(PanelIndex, Item.Data[1])
      else if (Item.Data <> '') and FarDirExists(Item.Data) then
        ChangeDir(FPanels[PanelIndex], Item.Data, '');
    fmSort:
      begin
        Panel := FPanels[PanelIndex];
        if Item.Tag <= Ord(High(TFarSortMode)) then
          SetSort(Panel, TFarSortMode(Item.Tag))
        else if Item.Tag = 100 then
          ToggleSelFirst(Panel)
        else if Item.Tag = 101 then
        begin
          Panel.FDirsFirst := not Panel.FDirsFirst;
          Panel.Resort;
          EnsureVisible(Panel);
        end;
      end;
    fmHistory:
      if FarDirExists(Item.Data) then
        ChangeDir(ActivePanel, Item.Data, '')
      else
        Status(FarProduct + ': папки нет: ' + Item.Data);
    fmOptions:
      // Окна unIDE (VCL), если заданы; иначе свои (uniFAR)
      case Item.Tag of
        1:
          if Assigned(FOnColorsDialog) then
            FOnColorsDialog(Self)
          else
            ShowHiRules(0);
        2:
          SaveSetup;
        3:
          if Assigned(FOnPaletteDialog) then
            FOnPaletteDialog(Self)
          else
            ShowPalGroups(0);
        4:
          ShowThemesMenu;
        5:
          if Assigned(FOnSchemesDialog) then
            FOnSchemesDialog(Self)
          else
            OpenSchemeWindow;
        6:
          CompareFolders;
        7:
          ShowPanelSettings;
      end;
    fmPalGroups:
      if Item.Tag >= 0 then
        ShowPalItems(TFarPalItem(Item.Tag), TFarPalItem(Item.Tag))
      else
      begin
        // Default colors: вся палитра - стандартная
        FarPaletteDefault(Pal);
        SetPalette(Pal);
        if FIniName <> '' then
          FarPaletteSave(FIniName, Pal);
        Status(FarProduct + ': палитра - стандартные цвета');
        ShowPalGroups(0);
      end;
    fmPalItems:
      PalItemChoose(TFarPalItem(Item.Tag));
    fmThemes:
      if Item.Tag = 100 then
        ThemeImport
      else if FarThemePalette(Item.Tag, Pal) then
        ApplyTheme(FarThemeNames[Item.Tag], Pal);
    fmHiRules:
      PickOpenRule(Item.Tag);
    fmEditFindAll:
      EditGoHit(Item.Tag);
    fmEditEncoding:
      if FEditor <> nil then
      begin
        FEditor.Encoding := TFarEditEncoding(Item.Tag);
        if FEditor.Modified then
          Status(FarProduct + ': кодировка записи - ' +
            FarEditEncodingTitle(FEditor.Encoding) + '; F2 - записать')
        else
          Status(FarProduct + ': кодировка записи - ' +
            FarEditEncodingTitle(FEditor.Encoding));
      end;
  end;
  Invalidate;
end;

function TFarView.MenuSkip(AIndex: Integer): Boolean;
begin
  Result := (AIndex < 0) or (AIndex > High(FMenuItems)) or
            FMenuItems[AIndex].Separator or FMenuItems[AIndex].Disabled;
end;

// Номер пункта меню под точкой (клиентские координаты); -1 - не пункт
function TFarView.MenuItemAt(AX, AY: Integer): Integer;
var
  Col, Row: Integer;
begin
  Result := -1;
  if FMenuRows <= 0 then
    Exit;
  Col := AX div FCellW;
  Row := AY div FCellH;
  if (Col <= FMenuLeft) or (Col >= FMenuLeft + FMenuWidth - 1) then
    Exit;
  if (Row <= FMenuTopRow) or (Row > FMenuTopRow + FMenuRows) then
    Exit;
  Result := FMenuTop + Row - FMenuTopRow - 1;
  if MenuSkip(Result) then
    Result := -1;
end;

procedure TFarView.DrawMenu;
var
  ItemIndex, RowIndex, MaxW, ItemW, BoxW, BoxH, AreaX, AreaW, RowY: Integer;
  TextW, HotPos, SepY, SwatchCol: Integer;
  Item: TFarMenuItem;
  ItemText: WideString;
  Back, Fore, HotFore, SampleFore, SampleBack: TColor;
begin
  MaxW := Length(FMenuTitle) + 4;
  for ItemIndex := 0 to High(FMenuItems) do
  begin
    ItemW := Length(FarStripAmp(FMenuItems[ItemIndex].Text, HotPos)) + 2;
    if FMenuItems[ItemIndex].SwatchCount > 0 then
      Inc(ItemW, FMenuItems[ItemIndex].SwatchCount * FarSwatchCells +
        FMenuItems[ItemIndex].SwatchCount + 2)
    else if FMenuItems[ItemIndex].RightText <> '' then
      Inc(ItemW, Length(FMenuItems[ItemIndex].RightText) + 3);
    if ItemW > MaxW then
      MaxW := ItemW;
  end;
  BoxW := MaxW + 4;
  if BoxW > FCols - 2 then
    BoxW := FCols - 2;
  if BoxW < 10 then
    Exit;
  FMenuRows := Length(FMenuItems);
  if FMenuRows > PanelHeight - 4 then
    FMenuRows := PanelHeight - 4;
  if FMenuRows < 1 then
    FMenuRows := 1;
  BoxH := FMenuRows + 2;
  FMenuWidth := BoxW;

  // Смена диска и сортировка - над своей панелью, история - посередине,
  // кодировка записи - над редактором (он бывает и на всю ширину)
  if FMenuKind = fmHistory then
  begin
    AreaX := 0;
    AreaW := FCols;
  end
  else if (FMenuKind in [fmEditEncoding, fmEditFindAll]) and
          (FEditor <> nil) then
    EditBounds(AreaX, AreaW)
  else
    PanelBounds(FMenuPanel, AreaX, AreaW);
  FMenuLeft := AreaX + (AreaW - BoxW) div 2;
  if FMenuLeft + BoxW > FCols then
    FMenuLeft := FCols - BoxW;
  if FMenuLeft < 0 then
    FMenuLeft := 0;
  FMenuTopRow := (PanelHeight - BoxH) div 2;
  if FMenuTopRow < 0 then
    FMenuTopRow := 0;

  if FMenuCursor < FMenuTop then
    FMenuTop := FMenuCursor;
  if FMenuCursor >= FMenuTop + FMenuRows then
    FMenuTop := FMenuCursor - FMenuRows + 1;
  if FMenuTop > Length(FMenuItems) - FMenuRows then
    FMenuTop := Length(FMenuItems) - FMenuRows;
  if FMenuTop < 0 then
    FMenuTop := 0;

  for RowIndex := FMenuTopRow to FMenuTopRow + BoxH - 1 do
    FillCells(FMenuLeft, RowIndex, BoxW, FPal[fpMenuBack]);
  DrawBox(FMenuLeft, FMenuTopRow, FMenuLeft + BoxW - 1,
    FMenuTopRow + BoxH - 1, FPal[fpMenuFrame]);
  PutCentered(FMenuLeft, FMenuTopRow, BoxW, ' ' + FMenuTitle + ' ',
    FPal[fpMenuFrame], FPal[fpMenuBack]);
  // Пункты выше / ниже видимых - стрелки на рамке
  if FMenuTop > 0 then
    PutText(FMenuLeft + BoxW - 2, FMenuTopRow, 1, '^', FPal[fpMenuHotkey],
      FPal[fpMenuBack]);
  if FMenuTop + FMenuRows < Length(FMenuItems) then
    PutText(FMenuLeft + BoxW - 2, FMenuTopRow + BoxH - 1, 1, 'v',
      FPal[fpMenuHotkey], FPal[fpMenuBack]);

  for RowIndex := 0 to FMenuRows - 1 do
  begin
    ItemIndex := FMenuTop + RowIndex;
    if ItemIndex > High(FMenuItems) then
      Break;
    Item := FMenuItems[ItemIndex];
    RowY := FMenuTopRow + 1 + RowIndex;
    if Item.Separator then
    begin
      SepY := RowY * FCellH + FCellH div 2;
      with FBuffer.Canvas do
      begin
        Pen.Color := FPal[fpMenuFrame];
        MoveTo(FMenuLeft * FCellW + FCellW div 2 + 2, SepY);
        LineTo((FMenuLeft + BoxW - 1) * FCellW + FCellW div 2 - 1, SepY);
      end;
      Continue;
    end;
    Fore := FPal[fpMenuText];
    HotFore := FPal[fpMenuHotkey];
    if Item.Disabled then
    begin
      Fore := FPal[fpMenuDisabled];
      HotFore := FPal[fpMenuDisabled];
    end;
    if ItemIndex = FMenuCursor then
      Back := FPal[fpMenuCursorBack]
    else
      Back := FPal[fpMenuBack];
    FillCells(FMenuLeft + 1, RowY, BoxW - 2, Back);
    PutText(FMenuLeft + 2, RowY, 1, Item.Mark, Fore, Back);
    ItemText := FarStripAmp(Item.Text, HotPos);
    TextW := BoxW - 6;
    if Item.SwatchCount > 0 then
      Dec(TextW, Item.SwatchCount * (FarSwatchCells + 1) + 1)
    else if Item.RightText <> '' then
      Dec(TextW, Length(Item.RightText) + 1);
    if FMenuKind = fmHistory then
      ItemText := FarFitPath(ItemText, TextW)
    else
      ItemText := FarFitName(ItemText, TextW);
    PutText(FMenuLeft + 4, RowY, TextW, ItemText, Fore, Back);
    // Образец цвета: текст пункта - его цветами
    if Item.HasColors then
    begin
      SampleFore := Item.Fore;
      SampleBack := Item.Back;
      if SampleFore = clNone then
        SampleFore := FPal[fpPanelText];
      // Правило на фоне панели - читаемым, как в панели (RuleColors)
      if SampleBack = clNone then
      begin
        SampleBack := FPal[fpPanelBack];
        SampleFore := FarReadable(SampleFore, SampleBack);
      end;
      PutText(FMenuLeft + 4, RowY, Length(ItemText), ItemText, SampleFore,
        SampleBack);
    end;
    if (HotPos > 0) and (HotPos <= Length(ItemText)) then
      PutText(FMenuLeft + 4 + HotPos - 1, RowY, 1, ItemText[HotPos], HotFore,
        Back);
    if Item.SwatchCount > 0 then
    begin
      // Квадратики с цветом: щелчок по строке, Enter - окно выбора цвета
      SwatchCol := FMenuLeft + BoxW - 2 - Item.SwatchCount *
        (FarSwatchCells + 1) + 1;
      DrawSwatch(SwatchCol, RowY, Item.Swatch1, Fore);
      if Item.SwatchCount > 1 then
        DrawSwatch(SwatchCol + FarSwatchCells + 1, RowY, Item.Swatch2, Fore);
    end
    else if Item.RightText <> '' then
      PutText(FMenuLeft + BoxW - 2 - Length(Item.RightText), RowY,
        Length(Item.RightText), Item.RightText, Fore, Back);
  end;
end;

// Квадратик с цветом AColor в ACol, ARow (FarSwatchCells клеток), рамка -
// AFrame. clNone - фон панели
procedure TFarView.DrawSwatch(ACol, ARow: Integer; AColor, AFrame: TColor);
var
  SwatchRect: TRect;
  FrameBrush: HBRUSH;
begin
  if AColor = clNone then
    AColor := FPal[fpPanelBack];
  SwatchRect := Rect(ACol * FCellW + 1, ARow * FCellH + 2,
    (ACol + FarSwatchCells) * FCellW - 1, (ARow + 1) * FCellH - 2);
  FBuffer.Canvas.Brush.Style := bsSolid;
  FBuffer.Canvas.Brush.Color := AColor;
  FBuffer.Canvas.FillRect(SwatchRect);
  FrameBrush := CreateSolidBrush(ColorToRGB(AFrame));
  Windows.FrameRect(FBuffer.Canvas.Handle, SwatchRect, FrameBrush);
  DeleteObject(FrameBrush);
end;

// ---------------------------------------------------------------------------
//  Сортировка (Ctrl+F12, Ctrl+F3 .. Ctrl+F9, Shift+F12)
// ---------------------------------------------------------------------------

procedure TFarView.SetSort(APanel: TFarPanel; AMode: TFarSortMode);
begin
  // Та же сортировка ещё раз - обратный порядок (так в FAR)
  if APanel.FSortMode = AMode then
    APanel.FSortReverse := not APanel.FSortReverse
  else
  begin
    APanel.FSortMode := AMode;
    APanel.FSortReverse := False;
  end;
  APanel.Resort;
  EnsureVisible(APanel);
  Invalidate;
end;

procedure TFarView.ToggleSelFirst(APanel: TFarPanel);
begin
  APanel.FSelFirst := not APanel.FSelFirst;
  APanel.Resort;
  EnsureVisible(APanel);
  Invalidate;
end;

procedure TFarView.ShowSortMenu;
const
  SortTexts: array[TFarSortMode] of string = ('&Name', 'E&xtension',
    '&Write time', '&Size', '&Unsorted', '&Creation time', '&Access time');
  SortKeys: array[TFarSortMode] of string = ('Ctrl+F3', 'Ctrl+F4', 'Ctrl+F5',
    'Ctrl+F6', 'Ctrl+F7', 'Ctrl+F8', 'Ctrl+F9');
var
  Items: TFarMenuItems;
  Mode: TFarSortMode;
  Panel: TFarPanel;
  ItemIndex: Integer;
begin
  Panel := ActivePanel;
  SetLength(Items, Ord(High(TFarSortMode)) + 1 + 3);
  ItemIndex := 0;
  for Mode := Low(TFarSortMode) to High(TFarSortMode) do
  begin
    Items[ItemIndex].Text := SortTexts[Mode];
    Items[ItemIndex].RightText := SortKeys[Mode];
    Items[ItemIndex].Mark := ' ';
    if Mode = Panel.FSortMode then
    begin
      if Panel.FSortReverse then
        Items[ItemIndex].Mark := '-'
      else
        Items[ItemIndex].Mark := '+';
    end;
    Items[ItemIndex].Separator := False;
    Items[ItemIndex].Tag := Ord(Mode);
    Inc(ItemIndex);
  end;
  Items[ItemIndex].Separator := True;
  Inc(ItemIndex);
  Items[ItemIndex].Text := 'Show selected f&irst';
  Items[ItemIndex].RightText := 'Shift+F12';
  Items[ItemIndex].Separator := False;
  Items[ItemIndex].Tag := 100;
  if Panel.FSelFirst then
    Items[ItemIndex].Mark := FarCheckMark
  else
    Items[ItemIndex].Mark := ' ';
  Inc(ItemIndex);
  Items[ItemIndex].Text := 'Show &directories first';
  Items[ItemIndex].RightText := '';
  Items[ItemIndex].Separator := False;
  Items[ItemIndex].Tag := 101;
  if Panel.FDirsFirst then
    Items[ItemIndex].Mark := FarCheckMark
  else
    Items[ItemIndex].Mark := ' ';
  MenuOpen(fmSort, 'Sort by', Items, Ord(Panel.FSortMode), FActive);
end;

// ---------------------------------------------------------------------------
//  Смена диска (Alt+F1 - левая панель, Alt+F2 - правая)
// ---------------------------------------------------------------------------

procedure TFarView.AltPanelKey(APanelIndex: Integer);
begin
  FEatAltUp := True;
  // В этой панели редактор - смены диска нет
  if EditorShown(APanelIndex) then
  begin
    Status(FarProduct + ': в этой панели редактор - сначала закройте его (Esc)');
    Exit;
  end;
  if (FSingle >= 0) and (APanelIndex <> FSingle) then
  begin
    if Assigned(FOnShowPanels) then
      FOnShowPanels(Self)
    else
    begin
      SetSingle(-1);
      Invalidate;
    end;
    Exit;
  end;
  ShowDriveMenu(APanelIndex);
end;

type
  // Строка меню дисков: том с буквой
  TFarDriveRow = record
    Letter: WideString;
    DriveIndex: Integer;
    TypeText, FileSys, VolumeLabel, SizeText, FreeText: WideString;
    Device: TFarDeviceNumber;
    Model: WideString;
  end;

function FarPadLeft(const AText: WideString; AWidth: Integer): WideString;
begin
  Result := AText;
  while Length(Result) < AWidth do
    Result := ' ' + Result;
end;

// Меню дисков (Alt+F1 / Alt+F2), как в FAR: буква, диск и раздел ('0:2'),
// тип, файловая система, метка, размер, свободно, модель диска. Ниже -
// тома без буквы (системные, скрытые разделы): только для сведений, том,
// подключённый в папку, - выбирается (переход в папку). В конце -
// физические диски: номер, модель, шина, размер, буквы на нём.
// Всё - запросами к устройствам (FarVolumes), без diskpart.
// Метка, ФС и размер - у жёстких, RAM-дисков и сменных (кроме A: и B:):
// у дисководов, CD и сетевых чтение может ждать устройство или сеть
procedure TFarView.ShowDriveMenu(APanelIndex: Integer);
var
  Items: TFarMenuItems;
  Rows: array of TFarDriveRow;
  Row: TFarDriveRow;
  DriveMask: DWORD;
  DriveIndex, CurrentDrive, CursorIndex, VolIdx, RowIdx, DiskIdx: Integer;
  ModelW, DiskModelW: Integer;
  Root, DiskText, SizeText, LettersText: WideString;
  LabelBuffer, FsBuffer: array[0..MAX_PATH] of WideChar;
  DriveType: UINT;
  OldMode: UINT;
  FreeAvail, TotalBytes, TotalFree: Int64;
  NoLetter: TFarVolumes;
  NoLetterModels: array of WideString;
  Disks: TFarDisks;
  DisksError: DWORD;
  CdInfo: TFarDisk;

  procedure AddItem(const AText, ARight, AData: WideString;
    ADisabled: Boolean; ATag: Integer);
  begin
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)].Text := AText;
    Items[High(Items)].RightText := ARight;
    Items[High(Items)].Mark := ' ';
    Items[High(Items)].Separator := False;
    Items[High(Items)].Disabled := ADisabled;
    Items[High(Items)].Data := AData;
    Items[High(Items)].Tag := ATag;
  end;

  procedure AddSeparator;
  begin
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)].Text := '';
    Items[High(Items)].RightText := '';
    Items[High(Items)].Mark := ' ';
    Items[High(Items)].Separator := True;
    Items[High(Items)].Disabled := True;
    Items[High(Items)].Data := '';
    Items[High(Items)].Tag := -1;
  end;

  // Строка тома: колонки одной ширины у всех строк и у заголовка
  function Columns(const ADisk, AType, AFs, ALabel, ASize, AFree,
    AModel: WideString): WideString;
  begin
    Result := FarPadRight(ADisk, 5) + ' ' + FarPadRight(AType, 10) + ' ' +
      FarPadRight(AFs, 6) + ' ' + FarPadRight(FarFitName(ALabel, 12), 12) +
      ' ' + FarPadLeft(ASize, 9) + ' ' + FarPadLeft(AFree, 9) + '  ' +
      FarPadRight(FarFitName(AModel, ModelW), ModelW);
  end;

  // Модель диска, на котором том (CD - модель самого привода)
  function DeviceModel(const ADevice: TFarDeviceNumber;
    const ADevicePath: WideString): WideString;
  var
    FoundIdx: Integer;
  begin
    Result := '';
    if not ADevice.Valid then
      Exit;
    if ADevice.DeviceType = FarDeviceDisk then
    begin
      FoundIdx := FarFindDisk(Disks, ADevice.DiskNumber);
      if FoundIdx >= 0 then
        Result := Disks[FoundIdx].Model;
    end
    else if (ADevice.DeviceType = FarDeviceCdRom) or
            (ADevice.DeviceType = FarDeviceDvd) then
    begin
      if FarDeviceInfo(ADevicePath, False, CdInfo) then
        Result := CdInfo.Model;
    end;
  end;

  procedure WidenModel(const AModel: WideString; var AWidth: Integer);
  begin
    if Length(AModel) > AWidth then
      AWidth := Length(AModel);
  end;

begin
{$IFDEF UNIX}
  UnixDriveMenu(APanelIndex);
  Exit;
{$ENDIF}
  CurrentDrive := FarDriveIndex(FPanels[APanelIndex].Path);
  CursorIndex := -1;
  SetLength(Items, 0);
  SetLength(Rows, 0);
  DriveMask := GetLogicalDrives;
  // Нет диска в дисководе - без окна Windows с ошибкой
  OldMode := FarSetErrorMode(FarSemFailCritical);
  try
    DisksError := FarPhysicalDisks(Disks);
    for DriveIndex := 0 to 25 do
    begin
      if DriveMask and (DWORD(1) shl DriveIndex) = 0 then
        Continue;
      // Delphi 7 не складывает символ-литерал с WideChar - буква отдельной
      // строкой
      Row.Letter := WideChar(Ord('A') + DriveIndex);
      Row.DriveIndex := DriveIndex;
      Root := Row.Letter + ':\';
      DriveType := FarGetDriveType(PWideChar(Root));
      case DriveType of
        FarDriveRemovable: Row.TypeText := 'removable';
        FarDriveFixed: Row.TypeText := 'fixed';
        FarDriveRemote: Row.TypeText := 'network';
        FarDriveCdRom: Row.TypeText := 'CD-ROM';
        FarDriveRamDisk: Row.TypeText := 'RAM disk';
      else
        Row.TypeText := '';
      end;
      Row.VolumeLabel := '';
      Row.FileSys := '';
      Row.SizeText := '';
      Row.FreeText := '';
      if (DriveType = FarDriveFixed) or (DriveType = FarDriveRamDisk) or
         ((DriveType = FarDriveRemovable) and (DriveIndex >= 2)) then
      begin
        LabelBuffer[0] := #0;
        FsBuffer[0] := #0;
        if FarGetVolumeInfo(PWideChar(Root), LabelBuffer, MAX_PATH, nil, nil,
             nil, FsBuffer, MAX_PATH) then
        begin
          Row.VolumeLabel := PWideChar(@LabelBuffer[0]);
          Row.FileSys := PWideChar(@FsBuffer[0]);
        end;
        if FarDiskFree(PWideChar(Root), @FreeAvail, @TotalBytes,
           @TotalFree) then
        begin
          Row.SizeText := FarSizeShort(TotalBytes);
          Row.FreeText := FarSizeShort(TotalFree);
        end;
      end;
      // Диск и раздел: сетевые и дисководы A:, B: не спрашиваем
      Row.Model := '';
      if (DriveType = FarDriveFixed) or (DriveType = FarDriveRamDisk) or
         (DriveType = FarDriveCdRom) or
         ((DriveType = FarDriveRemovable) and (DriveIndex >= 2)) then
      begin
        FarDeviceNumber('\\.\' + Row.Letter + ':', Row.Device);
        Row.Model := DeviceModel(Row.Device, '\\.\' + Row.Letter + ':');
      end
      else
      begin
        Row.Device.Valid := False;
        Row.Device.DeviceType := 0;
        Row.Device.DiskNumber := -1;
        Row.Device.PartNumber := -1;
      end;
      SetLength(Rows, Length(Rows) + 1);
      Rows[High(Rows)] := Row;
    end;
    FarNoLetterVolumes(NoLetter);
  finally
    FarSetErrorMode(OldMode);
  end;
  SetLength(NoLetterModels, Length(NoLetter));
  for VolIdx := 0 to High(NoLetter) do
    NoLetterModels[VolIdx] := DeviceModel(NoLetter[VolIdx].Device, '');
  // Ширина колонки 'Модель' - по самой длинной, не больше 28
  ModelW := Length('Модель');
  for RowIdx := 0 to High(Rows) do
    WidenModel(Rows[RowIdx].Model, ModelW);
  for VolIdx := 0 to High(NoLetterModels) do
    WidenModel(NoLetterModels[VolIdx], ModelW);
  if ModelW > 28 then
    ModelW := 28;
  AddItem('    ' + Columns('Диск', 'Тип', 'ФС', 'Метка', 'Размер', 'Свободно',
    'Модель'), '', '', True, -1);
  for RowIdx := 0 to High(Rows) do
  begin
    Row := Rows[RowIdx];
    AddItem(WideString('&') + Row.Letter + ':  ' + FarEscapeAmp(Columns(
      FarDeviceText(Row.Device), Row.TypeText, Row.FileSys, Row.VolumeLabel,
      Row.SizeText, Row.FreeText, Row.Model)), '', Row.Letter, False,
      Row.DriveIndex);
    if (Row.DriveIndex = CurrentDrive) or (CursorIndex < 0) then
      CursorIndex := High(Items);
  end;
  // Тома без буквы
  for VolIdx := 0 to High(NoLetter) do
  begin
    if VolIdx = 0 then
      AddSeparator;
    AddItem('    ' + FarEscapeAmp(Columns(FarDeviceText(NoLetter[VolIdx].Device),
      'no letter', NoLetter[VolIdx].FileSys, NoLetter[VolIdx].VolLabel,
      NoLetter[VolIdx].SizeText, FarSizeShort(NoLetter[VolIdx].Free),
      NoLetterModels[VolIdx])), NoLetter[VolIdx].MountPath,
      NoLetter[VolIdx].MountPath, NoLetter[VolIdx].MountPath = '', -1);
  end;
  // FTP - как плагин FTP в FAR
  AddSeparator;
  if Length(FFtpHosts) > 0 then
    AddItem('    FTP', 'адресов: ' + WideString(IntToStr(Length(FFtpHosts))),
      FarFtpMenuData, False, -1)
  else
    AddItem('    FTP', '', FarFtpMenuData, False, -1);
  // Физические диски: номер, модель, шина, размер, буквы томов на нём
  if Length(Disks) > 0 then
  begin
    AddSeparator;
    DiskModelW := 6;
    for DiskIdx := 0 to High(Disks) do
      WidenModel(Disks[DiskIdx].Model, DiskModelW);
    if DiskModelW > 40 then
      DiskModelW := 40;
    for DiskIdx := 0 to High(Disks) do
    begin
      if Disks[DiskIdx].HasSize then
        SizeText := FarSizeShort(Disks[DiskIdx].Size)
      else if Disks[DiskIdx].Removable then
        SizeText := 'нет носителя'
      else
        SizeText := '';
      LettersText := '';
      for RowIdx := 0 to High(Rows) do
        if Rows[RowIdx].Device.Valid and
           (Rows[RowIdx].Device.DeviceType = FarDeviceDisk) and
           (Rows[RowIdx].Device.DiskNumber = Disks[DiskIdx].Number) then
          LettersText := LettersText + ' ' + Rows[RowIdx].Letter + ':';
      DiskText := 'Диск ' + IntToStr(Disks[DiskIdx].Number);
      AddItem('    ' + FarEscapeAmp(FarPadRight(DiskText, 8) + ' ' +
        FarPadRight(FarFitName(Disks[DiskIdx].Model, DiskModelW), DiskModelW) +
        '  ' + FarPadRight(Disks[DiskIdx].BusText, 7) +
        FarPadLeft(SizeText, 12) + ' ' + LettersText), '', '', True, -1);
    end;
  end
  else if DisksError <> 0 then
    AddItem('    Физические диски: ' + WideString(SysErrorMessage(DisksError)),
      '', '', True, -1);
  MenuOpen(fmDrive, 'Change drive', Items, CursorIndex, APanelIndex);
end;

{$IFDEF UNIX}
// Linux: строка /proc/mounts - поле с '\040' (пробел) и т.п. -> текст
function FarUnixMountField(const AText: string): string;
var
  CharIndex: Integer;
begin
  Result := '';
  CharIndex := 1;
  while CharIndex <= Length(AText) do
  begin
    if (AText[CharIndex] = '\') and (CharIndex + 3 <= Length(AText)) and
       (AText[CharIndex + 1] in ['0'..'7']) then
    begin
      Result := Result + Chr((Ord(AText[CharIndex + 1]) - 48) * 64 +
        (Ord(AText[CharIndex + 2]) - 48) * 8 + (Ord(AText[CharIndex + 3]) - 48));
      Inc(CharIndex, 4);
    end
    else
    begin
      Result := Result + AText[CharIndex];
      Inc(CharIndex);
    end;
  end;
end;

// Linux: первая строка файла (/sys/...), '' - нет файла
function FarUnixReadLine(const AFile: string): string;
var
  TextFile: Text;
begin
  Result := '';
  if not FileExists(AFile) then
    Exit;
  AssignFile(TextFile, AFile);
  {$I-}
  Reset(TextFile);
  {$I+}
  if IOResult <> 0 then
    Exit;
  if not Eof(TextFile) then
    ReadLn(TextFile, Result);
  CloseFile(TextFile);
  Result := Trim(Result);
end;

// Linux: блочное устройство тома ('/dev/sda1', '/dev/nvme0n1p2') -> имя
// диска в /sys/block ('sda', 'nvme0n1'); '' - не диск
function FarUnixDiskOf(const ADevice: string): string;
var
  DevName: string;
begin
  Result := '';
  if Copy(ADevice, 1, 5) <> '/dev/' then
    Exit;
  DevName := ExtractFileName(ExpandFileName(ADevice));
  if DirectoryExists('/sys/block/' + DevName) then
    Result := DevName
  else if DirectoryExists('/sys/class/block/' + DevName) then
    Result := ExtractFileName(ExpandFileName('/sys/class/block/' + DevName +
      '/..'));
  if (Result <> '') and not DirectoryExists('/sys/block/' + Result) then
    Result := '';
end;

// Linux: метка тома по /dev/disk/by-label
function FarUnixLabelOf(const ADevice: string): string;
var
  Found: TSearchRec;
  DevPath: string;
begin
  Result := '';
  if Copy(ADevice, 1, 5) <> '/dev/' then
    Exit;
  DevPath := ExpandFileName(ADevice);
  if FindFirst('/dev/disk/by-label/*', faAnyFile, Found) = 0 then
  begin
    repeat
      if ExpandFileName('/dev/disk/by-label/' +
           fpReadLink('/dev/disk/by-label/' + Found.Name)) = DevPath then
      begin
        // В имени ссылки пробел и т.п. - '\x20'
        Result := StringReplace(Found.Name, '\x20', ' ', [rfReplaceAll]);
        Break;
      end;
    until FindNext(Found) <> 0;
    FindClose(Found);
  end;
end;

// Linux: меню дисков - домашняя папка, точки монтирования из /proc/mounts
// (без служебных: proc, sysfs, tmpfs ...), FTP, физические диски из
// /sys/block. Data пункта - путь папки (ChangeDir)
procedure TFarView.UnixDriveMenu(APanelIndex: Integer);
const
  SkipFs = ' proc sysfs cgroup cgroup2 devpts mqueue debugfs tracefs ' +
    'securityfs pstore bpf configfs fusectl hugetlbfs autofs binfmt_misc ' +
    'devtmpfs rpc_pipefs nsfs efivarfs ramfs tmpfs squashfs fuse.portal ' +
    'fuse.gvfsd-fuse ';
  NetFs = ' nfs nfs4 cifs smb3 smbfs fuse.sshfs fuse.rclone 9p ';
type
  TUnixMount = record
    Device, Path, FileSys: string;
  end;
var
  Items: TFarMenuItems;
  Mounts: array of TUnixMount;
  MountsFile: Text;
  MountLine, Device, MountPath, FileSys, DiskName, TypeText, ModelText: string;
  Fields: TStringList;
  MountIdx, CursorIndex, BestLen, HotKey: Integer;
  FreeAvail, TotalBytes, TotalFree: Int64;
  SizeText, FreeText, HomeDir, PanelPath, HotText: WideString;
  Found: TSearchRec;

  procedure AddItem(const AText, ARight, AData: WideString;
    ADisabled: Boolean);
  begin
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)].Text := AText;
    Items[High(Items)].RightText := ARight;
    Items[High(Items)].Mark := ' ';
    Items[High(Items)].Separator := False;
    Items[High(Items)].Disabled := ADisabled;
    Items[High(Items)].Data := AData;
    Items[High(Items)].Tag := -1;
  end;

  procedure AddSeparator;
  begin
    AddItem('', '', '', True);
    Items[High(Items)].Separator := True;
  end;

  function Columns(const APath, AType, AFs, ALabel, ASize, AFree,
    AModel: WideString): WideString;
  begin
    Result := FarPadRight(FarFitName(APath, 20), 20) + ' ' +
      FarPadRight(AType, 9) + ' ' + FarPadRight(FarFitName(AFs, 6), 6) + ' ' +
      FarPadRight(FarFitName(ALabel, 12), 12) + ' ' + FarPadLeft(ASize, 9) +
      ' ' + FarPadLeft(AFree, 9) + '  ' + FarFitName(AModel, 24);
  end;

begin
  SetLength(Items, 0);
  SetLength(Mounts, 0);
  PanelPath := FPanels[APanelIndex].Path;
  Fields := TStringList.Create;
  try
    Fields.Delimiter := ' ';
    Fields.StrictDelimiter := True;
    AssignFile(MountsFile, '/proc/mounts');
    {$I-}
    Reset(MountsFile);
    {$I+}
    if IOResult = 0 then
    begin
      while not Eof(MountsFile) do
      begin
        ReadLn(MountsFile, MountLine);
        Fields.DelimitedText := MountLine;
        if Fields.Count < 3 then
          Continue;
        Device := FarUnixMountField(Fields[0]);
        MountPath := FarUnixMountField(Fields[1]);
        FileSys := Fields[2];
        if Pos(' ' + FileSys + ' ', SkipFs) > 0 then
          Continue;
        if (Copy(MountPath, 1, 6) = '/proc/') or
           (Copy(MountPath, 1, 5) = '/sys/') or
           (Copy(MountPath, 1, 5) = '/dev/') or (MountPath = '/dev') or
           (Copy(MountPath, 1, 6) = '/snap/') or
           ((Copy(MountPath, 1, 5) = '/run/') and
            (Copy(MountPath, 1, 11) <> '/run/media/')) or
           (Copy(MountPath, 1, 6) = '/boot/') then
          Continue;
        // Одна точка - один раз (последний mount поверх прежнего)
        for MountIdx := 0 to High(Mounts) do
          if Mounts[MountIdx].Path = MountPath then
          begin
            Mounts[MountIdx].Device := Device;
            Mounts[MountIdx].FileSys := FileSys;
            MountPath := '';
            Break;
          end;
        if MountPath = '' then
          Continue;
        SetLength(Mounts, Length(Mounts) + 1);
        Mounts[High(Mounts)].Device := Device;
        Mounts[High(Mounts)].Path := MountPath;
        Mounts[High(Mounts)].FileSys := FileSys;
      end;
      CloseFile(MountsFile);
    end;
  finally
    Fields.Free;
  end;

  AddItem('    ' + FarEscapeAmp(Columns('Папка', 'Тип', 'ФС', 'Метка',
    'Размер', 'Свободно', 'Модель')), '', '', True);
  // Домашняя папка - первой
  HomeDir := FarWithSlash(WideString(UTF8Decode(GetEnvironmentVariable('HOME'))));
  AddItem('&0  ' + FarEscapeAmp(Columns('~ ' + FarStripSlash(HomeDir), 'home',
    '', '', '', '', '')), '', HomeDir, False);
  CursorIndex := High(Items);
  BestLen := 0;
  if FarSameName(Copy(PanelPath, 1, Length(HomeDir)), HomeDir) then
    BestLen := Length(HomeDir);
  HotKey := 1;
  for MountIdx := 0 to High(Mounts) do
  begin
    MountPath := Mounts[MountIdx].Path;
    Device := Mounts[MountIdx].Device;
    DiskName := FarUnixDiskOf(Device);
    if Pos(' ' + Mounts[MountIdx].FileSys + ' ', NetFs) > 0 then
      TypeText := 'network'
    else if DiskName <> '' then
    begin
      if FarUnixReadLine('/sys/block/' + DiskName + '/removable') = '1' then
        TypeText := 'removable'
      else
        TypeText := 'fixed';
    end
    else
      TypeText := '';
    ModelText := '';
    if DiskName <> '' then
      ModelText := FarUnixReadLine('/sys/block/' + DiskName + '/device/model');
    SizeText := '';
    FreeText := '';
    if FarDiskFree(PWideChar(WideString(UTF8Decode(MountPath))), @FreeAvail,
         @TotalBytes, @TotalFree) and (TotalBytes > 0) then
    begin
      SizeText := FarSizeShort(TotalBytes);
      FreeText := FarSizeShort(FreeAvail);
    end;
    if HotKey <= 9 then
      HotText := WideString('&') + WideString(IntToStr(HotKey)) + '  '
    else
      HotText := '    ';
    Inc(HotKey);
    AddItem(HotText + FarEscapeAmp(Columns(UTF8Decode(MountPath), TypeText,
      Mounts[MountIdx].FileSys, UTF8Decode(FarUnixLabelOf(Device)), SizeText,
      FreeText, UTF8Decode(ModelText))), '',
      FarWithSlash(UTF8Decode(MountPath)), False);
    // Курсор - на точке, в которой панель (самая длинная подходящая)
    if (Length(FarWithSlash(UTF8Decode(MountPath))) > BestLen) and
       (Copy(PanelPath, 1, Length(FarWithSlash(UTF8Decode(MountPath)))) =
        FarWithSlash(UTF8Decode(MountPath))) then
    begin
      BestLen := Length(FarWithSlash(UTF8Decode(MountPath)));
      CursorIndex := High(Items);
    end;
  end;
  // FTP - как плагин FTP в FAR
  AddSeparator;
  if Length(FFtpHosts) > 0 then
    AddItem('    FTP', 'адресов: ' + WideString(IntToStr(Length(FFtpHosts))),
      FarFtpMenuData, False)
  else
    AddItem('    FTP', '', FarFtpMenuData, False);
  // Физические диски: /sys/block (без loop, ram, zram)
  if FindFirst('/sys/block/*', faAnyFile, Found) = 0 then
  begin
    MountIdx := 0;
    repeat
      if (Copy(Found.Name, 1, 4) = 'loop') or (Copy(Found.Name, 1, 3) = 'ram') or
         (Copy(Found.Name, 1, 4) = 'zram') or (Found.Name = '.') or
         (Found.Name = '..') then
        Continue;
      if MountIdx = 0 then
        AddSeparator;
      Inc(MountIdx);
      // size - в секторах по 512 байт
      TotalBytes := StrToInt64Def(FarUnixReadLine('/sys/block/' + Found.Name +
        '/size'), 0) * 512;
      if TotalBytes > 0 then
        SizeText := FarSizeShort(TotalBytes)
      else
        SizeText := 'нет носителя';
      AddItem('    ' + FarEscapeAmp(FarPadRight(WideString('/dev/' +
        Found.Name), 14) + ' ' + FarPadRight(FarFitName(UTF8Decode(
        FarUnixReadLine('/sys/block/' + Found.Name + '/device/model')), 32),
        32) + FarPadLeft(SizeText, 12)), '', '', True);
    until FindNext(Found) <> 0;
    FindClose(Found);
  end;
  MenuOpen(fmDrive, 'Change folder', Items, CursorIndex, APanelIndex);
end;
{$ENDIF}

// ---------------------------------------------------------------------------
//  FTP (пункт FTP в меню дисков). Панель на FTP - два режима:
//  FFtpMode = 1 - список адресов (Host | Home | User): Enter - войти,
//  Shift+F4 - новый адрес, F4 - изменить, F8 / Del - удалить, '..' -
//  обратно в папку панели; FFtpMode = 2 - папка сервера: Enter на папке -
//  войти, '..' - выше, из корня - к списку адресов, Ctrl+R - перечитать.
//  Сеть - в потоке TFarFtpThread (FarFtp), ответ забирает WatchTick
//  (FtpCheck). Пока поток идёт, соединение у него (панель - без него);
//  панель ушла с FTP за это время (FFtpSession другой) - ответ
//  отбрасывается, соединение закрывается.
//  Файлы на сервере (F3 .. F8, закачка с другой панели) - ниже, TFarFtpJob.
// ---------------------------------------------------------------------------

procedure FarEmptyItem(var AItem: TFarItem);
begin
  AItem.Name := '';
  AItem.FtpRaw := '';
  AItem.Size := 0;
  AItem.Attr := 0;
  FillChar(AItem.WriteTime, SizeOf(TFileTime), 0);
  FillChar(AItem.CreateTime, SizeOf(TFileTime), 0);
  FillChar(AItem.AccessTime, SizeOf(TFileTime), 0);
  AItem.OrigIndex := -1;
  AItem.IsDir := False;
  AItem.IsUp := False;
  AItem.Selected := False;
end;

// Текст по словам в строки шириной AWidth (для окон)
function FarWrapText(const AText: WideString; AWidth: Integer): TFarNames;
var
  Rest: WideString;
  Cut, Count: Integer;
begin
  Result := nil;
  Count := 0;
  Rest := FarTrimW(AText);
  while Rest <> '' do
  begin
    if Length(Rest) <= AWidth then
      Cut := Length(Rest)
    else
    begin
      Cut := AWidth;
      while (Cut > AWidth div 2) and (Rest[Cut + 1] <> ' ') do
        Dec(Cut);
      if Rest[Cut + 1] <> ' ' then
        Cut := AWidth;
    end;
    SetLength(Result, Count + 1);
    Result[Count] := FarTrimW(Copy(Rest, 1, Cut));
    Inc(Count);
    Rest := FarTrimW(Copy(Rest, Cut + 1, MaxInt));
  end;
end;

function TFarPanel.IsFtp: Boolean;
begin
  Result := FFtpMode <> 0;
end;

// Панель уходит с FTP (или в список адресов): соединение закрыть, ответ
// идущего потока - отбросить (FFtpSession)
procedure TFarPanel.FtpLeave;
begin
  Inc(FFtpSession);
  FFtpConn.Free;
  FFtpConn := nil;
  FFtpMode := 0;
  FFtpDir := '';
end;

// Адрес для колонки Host: 'host' или 'host:port'
function FarFtpHostText(const AHost: TFarFtpHost): WideString;
begin
  Result := WideString(AHost.Host);
  if (AHost.Port > 0) and (AHost.Port <> FarFtpDefaultPort) then
    Result := Result + ':' + WideString(IntToStr(AHost.Port));
end;

// Ширина колонок списка адресов: Host | Home | User
procedure TFarView.FtpHostColumns(AWidth: Integer; var AHostW, AHomeW,
  AUserW: Integer);
var
  Inner: Integer;
begin
  Inner := AWidth - 2;
  AHostW := Inner * 30 div 100;
  AUserW := Inner * 22 div 100;
  AHomeW := Inner - AHostW - AUserW - 2;
  if AHomeW < 0 then
    AHomeW := 0;
end;

// Колонок имён у панели: в списке адресов - одна строка на адрес
function TFarView.PanelColumns(APanel: TFarPanel): Integer;
begin
  if APanel.FFtpMode = 1 then
    Result := 1
  else
    Result := 2;
end;

// Список адресов в панели; курсор - на адрес AFocusIdx (-1 - на '..')
procedure TFarView.FtpFillHosts(APanel: TFarPanel; AFocusIdx: Integer);
var
  NewItems: TFarItems;
  HostIdx, ItemIdx: Integer;
begin
  if APanel.FFtpMode <> 1 then
  begin
    APanel.FtpLeave;
    APanel.FFtpMode := 1;
  end;
  SetLength(NewItems, Length(FFtpHosts) + 1);
  FarEmptyItem(NewItems[0]);
  NewItems[0].Name := '..';
  NewItems[0].IsUp := True;
  NewItems[0].IsDir := True;
  NewItems[0].Attr := FILE_ATTRIBUTE_DIRECTORY;
  for HostIdx := 0 to High(FFtpHosts) do
  begin
    FarEmptyItem(NewItems[HostIdx + 1]);
    NewItems[HostIdx + 1].Name := FarFtpHostText(FFtpHosts[HostIdx]);
    NewItems[HostIdx + 1].OrigIndex := HostIdx;
  end;
  APanel.FItems := NewItems;
  APanel.FCount := Length(NewItems);
  APanel.SortItems;
  APanel.FFileCount := Length(FFtpHosts);
  APanel.FFileBytes := 0;
  APanel.FFreeKnown := False;
  APanel.FCursor := 0;
  APanel.FTopIndex := 0;
  for ItemIdx := 0 to APanel.FCount - 1 do
    if (AFocusIdx >= 0) and (APanel.FItems[ItemIdx].OrigIndex = AFocusIdx) and
       not APanel.FItems[ItemIdx].IsUp then
      APanel.FCursor := ItemIdx;
  EnsureVisible(APanel);
  Invalidate;
end;

// Папка сервера в панели; курсор - на имя AFocusRaw (байтами сервера)
procedure TFarView.FtpFillEntries(APanel: TFarPanel;
  const AEntries: TFarFtpEntries; const AFocusRaw: string);
var
  NewItems: TFarItems;
  EntryIdx, ItemIdx: Integer;
begin
  SetLength(NewItems, Length(AEntries) + 1);
  FarEmptyItem(NewItems[0]);
  NewItems[0].Name := '..';
  NewItems[0].IsUp := True;
  NewItems[0].IsDir := True;
  NewItems[0].Attr := FILE_ATTRIBUTE_DIRECTORY;
  for EntryIdx := 0 to High(AEntries) do
    with NewItems[EntryIdx + 1] do
    begin
      FarEmptyItem(NewItems[EntryIdx + 1]);
      Name := AEntries[EntryIdx].Name;
      FtpRaw := AEntries[EntryIdx].Raw;
      IsDir := AEntries[EntryIdx].IsDir;
      if IsDir then
        Attr := FILE_ATTRIBUTE_DIRECTORY
      else
        Attr := FILE_ATTRIBUTE_NORMAL;
      Size := AEntries[EntryIdx].Size;
      WriteTime := AEntries[EntryIdx].Time;
      CreateTime := AEntries[EntryIdx].Time;
      AccessTime := AEntries[EntryIdx].Time;
      OrigIndex := EntryIdx;
    end;
  APanel.FItems := NewItems;
  APanel.FCount := Length(NewItems);
  APanel.FFtpMode := 2;
  APanel.SortItems;
  APanel.FFileCount := 0;
  APanel.FFileBytes := 0;
  for ItemIdx := 0 to APanel.FCount - 1 do
    if not APanel.FItems[ItemIdx].IsDir then
    begin
      Inc(APanel.FFileCount);
      Inc(APanel.FFileBytes, APanel.FItems[ItemIdx].Size);
    end;
  APanel.FFreeKnown := False;
  APanel.FCursor := 0;
  APanel.FTopIndex := 0;
  if AFocusRaw <> '' then
    for ItemIdx := 0 to APanel.FCount - 1 do
      if not APanel.FItems[ItemIdx].IsUp and
         (APanel.FItems[ItemIdx].FtpRaw = AFocusRaw) then
        APanel.FCursor := ItemIdx;
  EnsureVisible(APanel);
  Invalidate;
end;

// Пункт FTP в меню дисков: список адресов в панели
procedure TFarView.OpenFtpHosts(APanelIndex: Integer);
var
  Panel: TFarPanel;
begin
  Panel := FPanels[APanelIndex];
  // Из архива - сначала в папку архива: обычный режим панели
  if Panel.IsArchive then
    ChangeDir(Panel, Panel.Path, '');
  if Panel.IsArchive then
    Exit;
  Panel.FtpLeave;
  FtpFillHosts(Panel, -1);
  if Length(FFtpHosts) = 0 then
    Status(FarProduct + ': FTP - адресов нет: Shift+F4 - новый адрес')
  else
    Status(FarProduct + ': FTP - Enter - войти, Shift+F4 - новый адрес, F4 - ' +
      'изменить, F8 - удалить');
end;

// Выйти с FTP - в папку, где панель была до него
procedure TFarView.FtpExit(APanel: TFarPanel);
var
  ErrorText: string;
begin
  APanel.FtpLeave;
  if not APanel.ReadDir(APanel.Path, '', ErrorText) then
    APanel.ReadDir(FarRootOf(APanel.Path), '', ErrorText);
  EnsureVisible(APanel);
  Invalidate;
end;

// Окно с ошибкой FTP
procedure TFarView.FtpError(const ATitle, AText: WideString);
var
  Lines, Wrapped: TFarNames;
  LineIdx: Integer;
begin
  SetLength(Lines, 1);
  Lines[0] := ATitle;
  Wrapped := FarWrapText(AText, 58);
  for LineIdx := 0 to High(Wrapped) do
  begin
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := Wrapped[LineIdx];
  end;
  DlgOpen(fdFtpError, 'FTP', Lines, True, True, False, '', ['OK']);
  Status(FarProduct + ': FTP - ' + string(AText));
end;

// Запрос к серверу: перейти в ADir (байтами; '' - начальная папка адреса)
// и прочитать её; курсор - на AFocusRaw
procedure TFarView.FtpStartList(APanelIndex: Integer; const AHost: TFarFtpHost;
  AHostIdx: Integer; const ADir, AFocusRaw: string; AIsHome: Boolean);
var
  Panel: TFarPanel;
  Conn: TFarFtpConn;
begin
  Panel := FPanels[APanelIndex];
  if FFtpThread[APanelIndex] <> nil then
  begin
    Status(FarProduct + ': FTP - ждём ответа сервера (Esc - прервать)');
    Exit;
  end;
  Conn := Panel.FFtpConn;
  Panel.FFtpConn := nil;
  if Conn = nil then
    Conn := TFarFtpConn.Create;
  FFtpJobSession[APanelIndex] := Panel.FFtpSession;
  FFtpJobFocus[APanelIndex] := AFocusRaw;
  FFtpJobHost[APanelIndex] := AHost;
  FFtpJobHostIdx[APanelIndex] := AHostIdx;
  if Conn.Connected then
    Status(FarProduct + ': FTP - ' + string(FarFtpHostUrl(AHost)) +
      ': чтение папки...')
  else
  begin
    Status(FarProduct + ': FTP - соединение с ' + string(FarFtpHostUrl(AHost)) +
      '... (Esc - прервать)');
    FFtpConnPanel := APanelIndex;
    FFtpConnTime := WideString(FormatDateTime('hh:nn:ss', Now));
    FFtpConnHost := WideString(AHost.Host);
  end;
  FFtpThread[APanelIndex] := TFarFtpThread.Create(Conn, AHost, ADir,
    AIsHome);
  Invalidate;
end;

// Войти на адрес AHostIdx: «спрашивать пароль» - сначала окно пароля
procedure TFarView.FtpConnect(APanelIndex, AHostIdx: Integer);
var
  Host: TFarFtpHost;
begin
  if (AHostIdx < 0) or (AHostIdx > High(FFtpHosts)) then
    Exit;
  Host := FFtpHosts[AHostIdx];
  if Host.AskPassword and (Host.User <> '') then
  begin
    FFtpPassPanel := APanelIndex;
    FFtpPassHostIdx := AHostIdx;
    DlgOpen(fdFtpPassword, 'Password', ['Password for',
      FarFitName(FarFtpHostUrl(Host), 60)], True, False, True, '',
      ['OK', 'Cancel']);
    FDlgRows[0].Masked := True;
    Exit;
  end;
  FtpStartList(APanelIndex, Host, AHostIdx, FarFtpEncode(Host.Home), '',
    True);
end;

procedure TFarView.FtpPasswordEntered(const APassword: WideString);
var
  Host: TFarFtpHost;
begin
  if (FFtpPassHostIdx < 0) or (FFtpPassHostIdx > High(FFtpHosts)) or
     (FFtpPassPanel < 0) or (FFtpPassPanel > 1) then
    Exit;
  if not FPanels[FFtpPassPanel].IsFtp then
    Exit;
  Host := FFtpHosts[FFtpPassHostIdx];
  Host.Password := APassword;
  FtpStartList(FFtpPassPanel, Host, FFtpPassHostIdx, FarFtpEncode(Host.Home),
    '', True);
end;

// Ответ потока FTP (WatchTick)
procedure TFarView.FtpCheck;
var
  PanelIndex, FilesDone, FilesTotal: Integer;
  Thread: TFarFtpThread;
  Panel: TFarPanel;
  BytesDone, BytesTotal: Int64;
  CurName: WideString;
begin
  // Операция с файлами: ход в своё окно хода, Esc там - прервать
  if FFtpJob <> nil then
  begin
    if FFtpJob.Finished then
      FtpJobDone
    else if FFtpProgress <> nil then
    begin
      FFtpJob.Progress(BytesDone, BytesTotal, FilesDone, FilesTotal, CurName);
      if BytesTotal > 0 then
        FFtpProgress.SetPercent(Integer(BytesDone * 100 div BytesTotal));
      FFtpProgress.SetLine2(CurName);
      if FFtpProgress.Cancelled then
        FFtpJob.Cancel;
      // Время и скорость в окне хода меняются и без новых байт
      Invalidate;
    end;
  end;
  for PanelIndex := 0 to 1 do
  begin
    Thread := FFtpThread[PanelIndex];
    if (Thread = nil) or not Thread.Finished then
      Continue;
    Thread.WaitFor;
    FFtpThread[PanelIndex] := nil;
    // Соединение кончилось (вышло или нет) - окно ожидания и вопрос
    // «Прервать соединение?» убрать
    if FFtpConnPanel = PanelIndex then
    begin
      FFtpConnPanel := -1;
      if FDlgKind = fdFtpAbort then
        DlgClose;
      Invalidate;
    end;
    Panel := FPanels[PanelIndex];
    try
      if (Panel.FFtpSession <> FFtpJobSession[PanelIndex]) or
         not Panel.IsFtp then
        // Панель ушла с FTP, пока ждали ответа
        Thread.Conn.Free
      else if Thread.ErrorText <> '' then
      begin
        // На сервере - соединение остаётся (следующий запрос соединится
        // заново, если оно разорвано); из списка адресов - закрыть
        if Panel.FFtpMode = 2 then
          Panel.FFtpConn := Thread.Conn
        else
          Thread.Conn.Free;
        FtpError(FarFtpHostUrl(FFtpJobHost[PanelIndex]),
          WideString(Thread.ErrorText));
      end
      else
      begin
        Panel.FFtpConn := Thread.Conn;
        Panel.FFtpHost := FFtpJobHost[PanelIndex];
        Panel.FFtpHostIdx := FFtpJobHostIdx[PanelIndex];
        Panel.FFtpDir := Thread.CurDir;
        FtpFillEntries(Panel, Thread.Entries, FFtpJobFocus[PanelIndex]);
        if Thread.Warning <> '' then
          Status(FarProduct + ': FTP - ' + FarFtpDecode(Thread.Warning))
        else
          Status(FarProduct + ': FTP - ' + string(Panel.DisplayPath));
      end;
    finally
      Thread.Free;
    end;
    Invalidate;
  end;
end;

// '..' на сервере: папка выше; из корня - к списку адресов
procedure TFarView.FtpUp(APanelIndex: Integer);
var
  Panel: TFarPanel;
  ParentDir, ChildRaw: string;
  HostIdx: Integer;
begin
  Panel := FPanels[APanelIndex];
  ParentDir := FarFtpParent(Panel.FFtpDir, ChildRaw);
  if ParentDir = '' then
  begin
    HostIdx := Panel.FFtpHostIdx;
    Panel.FtpLeave;
    FtpFillHosts(Panel, HostIdx);
    Exit;
  end;
  FtpStartList(APanelIndex, Panel.FFtpHost, Panel.FFtpHostIdx, ParentDir,
    ChildRaw);
end;

// Enter в панели FTP
procedure TFarView.FtpEnter(APanelIndex: Integer);
var
  Panel: TFarPanel;
  Item: TFarItem;
begin
  Panel := FPanels[APanelIndex];
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) then
    Exit;
  Item := Panel.FItems[Panel.Cursor];
  if Panel.FFtpMode = 1 then
  begin
    if Item.IsUp then
      FtpExit(Panel)
    else
      FtpConnect(APanelIndex, Item.OrigIndex);
    Exit;
  end;
  if Item.IsUp then
    FtpUp(APanelIndex)
  else if Item.IsDir then
    FtpStartList(APanelIndex, Panel.FFtpHost, Panel.FFtpHostIdx,
      FarFtpJoin(Panel.FFtpDir, Item.FtpRaw), '')
  else
    FtpViewEdit(False);
end;

// ---------------------------------------------------------------------------
//  FTP: файлы на сервере. В панели FTP: F3 / Enter - просмотр, F4 -
//  правка (F2 в редакторе - записать и отправить на сервер), F5 -
//  скачать в папку другой панели, F6 - скачать и удалить на сервере или
//  (имя без пути на диске) переименовать на сервере, Shift+F6 -
//  переименовать, F7 - новая папка, F8 / Del - удалить. С обычной панели
//  на панель FTP: F5 - закачать, F6 - закачать и удалить на диске.
//  Работа - поток TFarFtpJob (FarFtp), ход - окно Windows (FarProgress),
//  итог забирает FtpCheck (FtpJobDone)
// ---------------------------------------------------------------------------

// Идёт запрос или операция FTP - сообщение и True
function TFarView.FtpBusy: Boolean;
var
  PanelIdx: Integer;
begin
  Result := FFtpJob <> nil;
  for PanelIdx := 0 to 1 do
    if FFtpThread[PanelIdx] <> nil then
      Result := True;
  if Result then
    Status(FarProduct + ': FTP - ждём сервер (Esc - прервать)');
end;

// Выделенные (или под курсором) файлы и папки панели FTP
function TFarView.FtpCollect(APanel: TFarPanel;
  ACurrentOnly: Boolean): TFarFtpJobItems;
var
  Items: TFarFtpJobItems;
  ItemIdx, Count: Integer;

  procedure AddItem(const AItem: TFarItem);
  begin
    SetLength(Items, Count + 1);
    Items[Count].Raw := AItem.FtpRaw;
    Items[Count].Local := AItem.Name;
    Items[Count].IsDir := AItem.IsDir;
    Items[Count].Size := AItem.Size;
    Items[Count].Time := AItem.WriteTime;
    Inc(Count);
  end;

begin
  Items := nil;
  Count := 0;
  if not ACurrentOnly then
    for ItemIdx := 0 to APanel.Count - 1 do
      if APanel.FItems[ItemIdx].Selected and not APanel.FItems[ItemIdx].IsUp then
        AddItem(APanel.FItems[ItemIdx]);
  if (Count = 0) and (APanel.Cursor >= 0) and (APanel.Cursor < APanel.Count) and
     not APanel.FItems[APanel.Cursor].IsUp then
    AddItem(APanel.FItems[APanel.Cursor]);
  Result := Items;
end;

// Выделенные (или под курсором) файлы и папки обычной панели - закачать
function TFarView.FtpCollectLocal(APanel: TFarPanel): TFarFtpJobItems;
var
  Items: TFarFtpJobItems;
  Names: TFarNames;
  NameIdx, ItemIdx: Integer;
begin
  Items := nil;
  Names := CollectNames(False);
  for NameIdx := 0 to High(Names) do
  begin
    ItemIdx := APanel.IndexOfName(Names[NameIdx]);
    if ItemIdx < 0 then
      Continue;
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)].Raw := FarFtpEncode(Names[NameIdx]);
    Items[High(Items)].Local := Names[NameIdx];
    Items[High(Items)].IsDir := APanel.FItems[ItemIdx].IsDir;
    Items[High(Items)].Size := APanel.FItems[ItemIdx].Size;
    Items[High(Items)].Time := APanel.FItems[ItemIdx].WriteTime;
  end;
  Result := Items;
end;

function FarFtpSubject(const AItems: TFarFtpJobItems): WideString;
begin
  if Length(AItems) = 1 then
    Result := '"' + AItems[0].Local + '"'
  else
    Result := WideString(IntToStr(Length(AItems))) + ' items';
end;

// Имя для файла на диске: символы, недопустимые в Windows, - '_'
function FarSafeFileName(const AName: WideString): WideString;
var
  CharIdx: Integer;
begin
  Result := AName;
  for CharIdx := 1 to Length(Result) do
    case Ord(Result[CharIdx]) of
      0..31, 34, 42, 47, 58, 60, 62, 63, 92, 124:   // " * / : < > ? \ |
        Result[CharIdx] := '_';
    end;
  if Result = '' then
    Result := '_';
end;

// Путь на диске (буква диска, \\сервер или '\' внутри), а не имя на сервере
function FarLooksLocal(const AText: WideString): Boolean;
begin
  Result := ((Length(AText) >= 2) and (AText[2] = ':')) or
    (Copy(AText, 1, 2) = '\\') or (Pos('\', AText) > 0)
    {$IFDEF UNIX} or ((AText <> '') and (AText[1] = '/')) {$ENDIF};
end;

procedure TFarView.FtpRunJob(AKind: TFarFtpJobKind; APanelIdx: Integer;
  const ARemoteDir: string; const ALocalDir: WideString;
  const AItems: TFarFtpJobItems; const ANewName: string; AMove: Boolean;
  AAfter: Integer; const ATemp: WideString; const AFocusRaw: string);
var
  Panel: TFarPanel;
  Conn: TFarFtpConn;
  Title: WideString;
begin
  Panel := FPanels[APanelIdx];
  if (Panel.FFtpMode <> 2) or FtpBusy then
    Exit;
  Conn := Panel.FFtpConn;
  Panel.FFtpConn := nil;
  if Conn = nil then
    Conn := TFarFtpConn.Create;
  FFtpJobPanel := APanelIdx;
  FFtpJobSess := Panel.FFtpSession;
  FFtpJobAfter := AAfter;
  FFtpJobTemp := ATemp;
  FFtpJobFocusRaw := AFocusRaw;
  FFtpJobMove := AMove;
  FFtpJob := TFarFtpJob.Create(Conn, Panel.FFtpHost, AKind, ARemoteDir,
    ALocalDir, AItems, ANewName, AMove);
  case AKind of
    fjDownload:
      Title := 'Download';
    fjUpload:
      Title := 'Upload';
    fjDelete:
      Title := 'Delete';
  else
    Title := '';
  end;
  if Title <> '' then
  begin
    FFtpStartTick := GetTickCount;
    FFtpProgress := TFarProgress.Create;
    FFtpProgress.OnChange := ProgressChanged;
    if not FFtpProgress.Start(GetParentFormHandle, Title,
       FarFtpHostUrl(Panel.FFtpHost)) then
      FreeAndNil(FFtpProgress);
  end;
  Status(FarProduct + ': FTP - ' + string(FarFtpHostUrl(Panel.FFtpHost)) +
    ': работаю... (Esc - прервать)');
  Invalidate;
end;

// F3 / F4 на файле сервера: скачать во временную папку и открыть
procedure TFarView.FtpViewEdit(AEdit: Boolean);
var
  Panel: TFarPanel;
  Item: TFarItem;
  Items: TFarFtpJobItems;
  TempBuffer: array[0..MAX_PATH] of WideChar;
  TempLen: DWORD;
  TempDir, SafeName: WideString;
  After: Integer;
begin
  Panel := ActivePanel;
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) then
    Exit;
  Item := Panel.FItems[Panel.Cursor];
  if Item.IsUp or Item.IsDir then
    Exit;
  if FtpBusy then
    Exit;
  if AEdit and (FEditor <> nil) and FEditor.Modified then
  begin
    Status(FarProduct + ': в редакторе изменён другой файл - сначала ' +
      'запишите (F2) или закройте (Esc)');
    Exit;
  end;
  TempLen := FarGetTempPath(MAX_PATH + 1, TempBuffer);
  if (TempLen = 0) or (TempLen > MAX_PATH) then
  begin
    Status(FarProduct + ': нет временной папки Windows');
    Exit;
  end;
  SetString(TempDir, TempBuffer, TempLen);
  TempDir := FarWithSlash(TempDir) + 'unIDE_ftp' + FarSep +
    WideString(IntToStr(GetTickCount)) + FarSep;
  if not FarForceDirs(TempDir) then
  begin
    Status(FarProduct + ': папку не создать: ' + string(TempDir));
    Exit;
  end;
  SafeName := FarSafeFileName(Item.Name);
  SetLength(Items, 1);
  Items[0].Raw := Item.FtpRaw;
  Items[0].Local := SafeName;
  Items[0].IsDir := False;
  Items[0].Size := Item.Size;
  Items[0].Time := Item.WriteTime;
  if AEdit then
  begin
    // Запись в редакторе (F2) - отправить файл обратно на сервер
    FEditFtpTemp := TempDir + SafeName;
    FEditFtpRaw := Item.FtpRaw;
    FEditFtpDir := Panel.FFtpDir;
    FEditFtpPanel := FActive;
    FEditFtpHost := Panel.FFtpHost;
    After := 2;
  end
  else
    After := 1;
  FtpRunJob(fjDownload, FActive, Panel.FFtpDir, TempDir, Items, '', False,
    After, TempDir + SafeName, '');
end;

// F5 / F6 / Shift+F6 в панели FTP
procedure TFarView.FtpStartCopyFrom(AMove, ACurrentOnly: Boolean);
var
  Panel, Other: TFarPanel;
  Target, Subject: WideString;
begin
  Panel := ActivePanel;
  if FtpBusy then
    Exit;
  FFtpOpItems := FtpCollect(Panel, ACurrentOnly);
  if Length(FFtpOpItems) = 0 then
    Exit;
  FFtpOpKind := fjDownload;
  FFtpOpMove := AMove;
  FFtpOpPanel := FActive;
  FFtpOpRemoteDir := Panel.FFtpDir;
  Other := FPanels[1 - FActive];
  if ACurrentOnly then
    Target := FFtpOpItems[0].Local
  else if not Other.IsFtp and not Other.IsArchive and (Other.Path <> '') then
    Target := Other.Path
  else
    Target := '';
  Subject := FarFtpSubject(FFtpOpItems);
  if AMove then
    DlgOpen(fdFtpCopy, FarDlgTitleMove, ['Rename or move ' + Subject +
      ' to:', 'path on disk - download, name - rename on the server'], False,
      False, True, Target, ['Rename', 'Cancel'])
  else
    DlgOpen(fdFtpCopy, FarDlgTitleCopy, ['Copy ' + Subject + ' to:'], False,
      False, True, Target, ['Copy', 'Cancel']);
end;

// F5 / F6 с обычной панели на панель FTP (папка сервера)
procedure TFarView.FtpStartCopyTo(AMove: Boolean);
var
  FtpPanel: TFarPanel;
  Subject: WideString;
begin
  FtpPanel := FPanels[1 - FActive];
  if FtpBusy then
    Exit;
  FFtpOpItems := FtpCollectLocal(ActivePanel);
  if Length(FFtpOpItems) = 0 then
    Exit;
  FFtpOpKind := fjUpload;
  FFtpOpMove := AMove;
  FFtpOpPanel := 1 - FActive;
  FFtpOpRemoteDir := FtpPanel.FFtpDir;
  FFtpOpLocalDir := ActivePanel.Path;
  Subject := FarFtpSubject(FFtpOpItems);
  if AMove then
    DlgOpen(fdFtpCopy, FarDlgTitleMove, ['Move ' + Subject +
      ' to the FTP folder:'], False, False, True,
      FarFtpDecode(FtpPanel.FFtpDir), ['Move', 'Cancel'])
  else
    DlgOpen(fdFtpCopy, FarDlgTitleCopy, ['Copy ' + Subject +
      ' to the FTP folder:'], False, False, True,
      FarFtpDecode(FtpPanel.FFtpDir), ['Copy', 'Cancel']);
end;

// [ Copy ] / [ Rename ] в окне F5 / F6 для FTP
procedure TFarView.FtpCopyConfirm(const AText: WideString);
var
  Text, Target, Base, TargetDir, TargetName: WideString;
  FtpPanel: TFarPanel;
  RemoteTarget, NewName: string;
  ItemIdx, Conflicts, ListIdx: Integer;
  IntoDir: Boolean;
  FirstConflict: WideString;
begin
  Text := FarTrimW(AText);
  FtpPanel := FPanels[FFtpOpPanel];
  if FtpPanel.FFtpMode <> 2 then
    Exit;
  Conflicts := 0;
  FirstConflict := '';
  if FFtpOpKind = fjDownload then
  begin
    if (Text <> '') and not FarLooksLocal(Text) then
    begin
      // Имя или путь на сервере: F6 - переименовать / перенести там
      if not FFtpOpMove then
      begin
        Status(FarProduct + ': FTP - копировать можно в папку на диске ' +
          '(путь с буквой диска)');
        Exit;
      end;
      NewName := FarFtpEncode(Text);
      // Одно имя - папка этой же панели: внутрь неё
      if (Length(FFtpOpItems) = 1) and (NewName[1] <> '/') then
        for ListIdx := 0 to FtpPanel.Count - 1 do
          if FtpPanel.FItems[ListIdx].IsDir and
             (FtpPanel.FItems[ListIdx].FtpRaw = NewName) then
            NewName := NewName + '/';
      if NewName[Length(NewName)] = '/' then
        FtpRunJob(fjRename, FFtpOpPanel, FFtpOpRemoteDir, '', FFtpOpItems,
          NewName, False, 0, '', '')
      else
        FtpRunJob(fjRename, FFtpOpPanel, FFtpOpRemoteDir, '', FFtpOpItems,
          NewName, False, 0, '', NewName);
      Exit;
    end;
    if Text = '' then
      Exit;
    // Папка на диске
    Base := '';
    if not FPanels[1 - FFtpOpPanel].IsFtp and
       not FPanels[1 - FFtpOpPanel].IsArchive then
      Base := FPanels[1 - FFtpOpPanel].Path;
    Target := FarFullPath(Base, Text);
    IntoDir := (Target[Length(Target)] = FarSep) or FarDirExists(Target) or
      (Length(FFtpOpItems) > 1);
    if IntoDir then
      TargetDir := FarWithSlash(Target)
    else
    begin
      FarSplitPath(Target, TargetDir, TargetName);
      TargetDir := FarWithSlash(TargetDir);
      FFtpOpItems[0].Local := TargetName;
    end;
    if not FarForceDirs(TargetDir) then
    begin
      Status(FarProduct + ': папку не создать: ' + string(TargetDir));
      Exit;
    end;
    FFtpOpLocalDir := TargetDir;
    // Файлы, что уже есть на диске
    for ItemIdx := 0 to High(FFtpOpItems) do
      if not FFtpOpItems[ItemIdx].IsDir and
         FarFileExists(TargetDir + FFtpOpItems[ItemIdx].Local) then
      begin
        Inc(Conflicts);
        if FirstConflict = '' then
          FirstConflict := FFtpOpItems[ItemIdx].Local;
      end;
  end
  else
  begin
    // Закачать: папка сервера - текущая, путь от корня или от текущей
    RemoteTarget := FarFtpEncode(Text);
    if RemoteTarget = '' then
      RemoteTarget := FFtpOpRemoteDir
    else if RemoteTarget[1] <> '/' then
      RemoteTarget := FarFtpJoin(FFtpOpRemoteDir, RemoteTarget);
    FFtpOpRemoteTarget := RemoteTarget;
    // Файлы, что уже есть в папке сервера (видна в панели)
    if RemoteTarget = FFtpOpRemoteDir then
      for ItemIdx := 0 to High(FFtpOpItems) do
        if not FFtpOpItems[ItemIdx].IsDir then
          for ListIdx := 0 to FtpPanel.Count - 1 do
            if not FtpPanel.FItems[ListIdx].IsDir and
               (FtpPanel.FItems[ListIdx].FtpRaw = FFtpOpItems[ItemIdx].Raw) then
            begin
              Inc(Conflicts);
              if FirstConflict = '' then
                FirstConflict := FFtpOpItems[ItemIdx].Local;
            end;
  end;
  if Conflicts > 0 then
  begin
    DlgOpen(fdFtpOverwrite, 'Warning', ['Files already exist: ' +
      WideString(IntToStr(Conflicts)), FarFitName(FirstConflict, 50),
      'Overwrite them?'], True, True, False, '',
      ['Overwrite', 'Skip', 'Cancel']);
    Exit;
  end;
  FtpRunOp;
end;

// Overwrite / Skip в окне «файлы уже есть»
procedure TFarView.FtpOverwriteAnswer(AButton: Integer);
var
  Kept: TFarFtpJobItems;
  ItemIdx, ListIdx: Integer;
  Exists: Boolean;
  FtpPanel: TFarPanel;
begin
  if AButton = 0 then
  begin
    FtpRunOp;
    Exit;
  end;
  if AButton <> 1 then
    Exit;
  FtpPanel := FPanels[FFtpOpPanel];
  Kept := nil;
  for ItemIdx := 0 to High(FFtpOpItems) do
  begin
    Exists := False;
    if not FFtpOpItems[ItemIdx].IsDir then
    begin
      if FFtpOpKind = fjDownload then
        Exists := FarFileExists(FFtpOpLocalDir + FFtpOpItems[ItemIdx].Local)
      else if FFtpOpRemoteTarget = FFtpOpRemoteDir then
        for ListIdx := 0 to FtpPanel.Count - 1 do
          if not FtpPanel.FItems[ListIdx].IsDir and
             (FtpPanel.FItems[ListIdx].FtpRaw = FFtpOpItems[ItemIdx].Raw) then
            Exists := True;
    end;
    if not Exists then
    begin
      SetLength(Kept, Length(Kept) + 1);
      Kept[High(Kept)] := FFtpOpItems[ItemIdx];
    end;
  end;
  FFtpOpItems := Kept;
  if Length(FFtpOpItems) = 0 then
  begin
    Status(FarProduct + ': FTP - все файлы уже есть, ничего не скопировано');
    Exit;
  end;
  FtpRunOp;
end;

procedure TFarView.FtpRunOp;
begin
  if FFtpOpKind = fjDownload then
    FtpRunJob(fjDownload, FFtpOpPanel, FFtpOpRemoteDir, FFtpOpLocalDir,
      FFtpOpItems, '', FFtpOpMove, 0, '', '')
  else
    FtpRunJob(fjUpload, FFtpOpPanel, FFtpOpRemoteTarget, FFtpOpLocalDir,
      FFtpOpItems, '', FFtpOpMove, 0, '', FFtpOpItems[0].Raw);
end;

// F7 в панели FTP
procedure TFarView.FtpAskMkDir;
begin
  if FtpBusy then
    Exit;
  FFtpOpPanel := FActive;
  DlgOpen(fdFtpMkDir, 'Make folder', ['Create the folder on the FTP ' +
    'server:'], False, False, True, '', ['OK', 'Cancel']);
end;

procedure TFarView.FtpMkDirConfirm(const AText: WideString);
var
  Name: string;
  Panel: TFarPanel;
begin
  Name := FarFtpEncode(FarTrimW(AText));
  Panel := FPanels[FFtpOpPanel];
  if (Name = '') or (Panel.FFtpMode <> 2) then
    Exit;
  FtpRunJob(fjMkDir, FFtpOpPanel, Panel.FFtpDir, '', nil, Name, False, 0, '',
    Name);
end;

// F8 / Del в панели FTP
procedure TFarView.FtpAskDelete;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if FtpBusy then
    Exit;
  FFtpOpItems := FtpCollect(Panel, False);
  if Length(FFtpOpItems) = 0 then
    Exit;
  FFtpOpPanel := FActive;
  FFtpOpRemoteDir := Panel.FFtpDir;
  DlgOpen(fdFtpDelFiles, 'Delete', ['Do you wish to delete',
    FarFitName(FarFtpSubject(FFtpOpItems), 50), 'on the FTP server?'], True,
    True, False, '', ['Delete', 'Cancel']);
end;

// Записан файл, открытый с сервера (F4): отправить его обратно
procedure TFarView.FtpUploadEdited;
var
  Panel: TFarPanel;
  Items: TFarFtpJobItems;
  TempDir, TempName: WideString;
begin
  Panel := FPanels[FEditFtpPanel];
  if (Panel.FFtpMode <> 2) or
     (CompareText(Panel.FFtpHost.Host, FEditFtpHost.Host) <> 0) or
     (Panel.FFtpHost.User <> FEditFtpHost.User) then
  begin
    Status(FarProduct + ': панель ушла с этого FTP - файл записан только ' +
      'здесь: ' + string(FEditFtpTemp));
    Exit;
  end;
  if FtpBusy then
  begin
    Status(FarProduct + ': FTP занят - файл записан здесь (' +
      string(FEditFtpTemp) + '), запишите ещё раз (F2) позже');
    Exit;
  end;
  FarSplitPath(FEditFtpTemp, TempDir, TempName);
  SetLength(Items, 1);
  Items[0].Raw := FEditFtpRaw;
  Items[0].Local := TempName;
  Items[0].IsDir := False;
  Items[0].Size := 0;
  FillChar(Items[0].Time, SizeOf(Items[0].Time), 0);
  FtpRunJob(fjUpload, FEditFtpPanel, FEditFtpDir, FarWithSlash(TempDir),
    Items, '', False, 0, '', FEditFtpRaw);
end;

// Операция FTP кончилась: соединение - панели, итог, панели - перечитать
procedure TFarView.FtpJobDone;
var
  Job: TFarFtpJob;
  Panel: TFarPanel;
  OnFtp: Boolean;
  ErrorText, Report: string;
  Kind: TFarFtpJobKind;
  Files, PanelIdx: Integer;
begin
  Job := FFtpJob;
  FFtpJob := nil;
  Job.WaitFor;
  if FFtpProgress <> nil then
  begin
    FFtpProgress.Stop;
    FreeAndNil(FFtpProgress);
  end;
  Panel := FPanels[FFtpJobPanel];
  OnFtp := (Panel.FFtpMode = 2) and (Panel.FFtpSession = FFtpJobSess);
  if OnFtp then
    Panel.FFtpConn := Job.Conn
  else
    Job.Conn.Free;
  ErrorText := Job.ErrorText;
  Kind := Job.Kind;
  Files := Job.FilesDone;
  Job.Free;
  case Kind of
    fjDownload:
      Report := 'скачано файлов: ' + IntToStr(Files);
    fjUpload:
      Report := 'закачано файлов: ' + IntToStr(Files);
    fjDelete:
      Report := 'удалено файлов: ' + IntToStr(Files);
    fjMkDir:
      Report := 'папка создана';
  else
    Report := 'переименовано: ' + IntToStr(Files);
  end;
  if ErrorText = 'прервано' then
    Status(FarProduct + ': FTP - прервано (' + Report + ')')
  else if ErrorText <> '' then
    FtpError(FarFtpHostUrl(Panel.FFtpHost), WideString(ErrorText))
  else if FFtpJobAfter = 0 then
    Status(FarProduct + ': FTP - ' + Report);
  // Обычные панели - перечитать; сервер - если там что-то изменилось
  for PanelIdx := 0 to 1 do
    if not FPanels[PanelIdx].IsFtp and not FPanels[PanelIdx].IsArchive then
    begin
      FPanels[PanelIdx].Reread;
      EnsureVisible(FPanels[PanelIdx]);
    end;
  // Скачивание с переносом - на сервере стало меньше файлов
  if OnFtp and (FFtpJobAfter = 0) and ((Kind <> fjDownload) or FFtpJobMove) then
    FtpStartList(FFtpJobPanel, Panel.FFtpHost, Panel.FFtpHostIdx,
      Panel.FFtpDir, FFtpJobFocusRaw);
  if ErrorText = '' then
    case FFtpJobAfter of
      1:
        OpenViewer(FFtpJobTemp);
      2:
        OpenEditor(FFtpJobTemp);
    end;
  Invalidate;
end;

// Строки окна адреса FTP (как в FAR): адрес одной строкой, разделитель,
// пользователь, пароль, описание, разделитель, флажки
const
  FtpRowUrl = 0;
  FtpRowUser = 2;
  FtpRowPass = 3;
  FtpRowDescr = 4;
  FtpRowAsk = 6;
  FtpRowPassive = 7;
  FtpRowCount = 8;
  FtpCaptionW = 14;

// Адрес для поля окна: ftp://сервер:порт/папка (пользователь и пароль - в
// своих полях)
function FarFtpEditUrl(const AHost: TFarFtpHost): WideString;
begin
  Result := '';
  if AHost.Host = '' then
    Exit;
  Result := 'ftp://' + FarFtpHostText(AHost);
  if AHost.Home <> '' then
  begin
    if AHost.Home[1] <> '/' then
      Result := Result + '/';
    Result := Result + AHost.Home;
  end;
end;

// Окно адреса: AHostIdx - изменить, -1 - новый
procedure TFarView.FtpEditHost(APanelIndex, AHostIdx: Integer);
var
  Host: TFarFtpHost;
  Title: WideString;

  procedure AddField(const ACaption: WideString; AMasked: Boolean;
    const AText: WideString);
  begin
    DlgAddRow(ACaption, False, AMasked, AText, [], 0);
    FDlgRows[High(FDlgRows)].FieldOfs := FtpCaptionW;
    FDlgRows[High(FDlgRows)].CaptionRight := True;
  end;

begin
  if (AHostIdx >= 0) and (AHostIdx <= High(FFtpHosts)) then
  begin
    Host := FFtpHosts[AHostIdx];
    Title := 'Редактирование адреса FTP';
  end
  else
  begin
    AHostIdx := -1;
    FarFtpHostClear(Host);
    Title := 'Новый адрес FTP';
  end;
  FFtpEditIdx := AHostIdx;
  FFtpEditPanel := APanelIndex;
  DlgOpen(fdFtpEdit, Title, ['ftp://пользователь:пароль@сервер:порт/папка'],
    False, False, False, '', ['Сохранить', 'Соединить', 'Отменить']);
  DlgAddRow('', False, False, FarFtpEditUrl(Host), [], 0);
  FDlgRows[FtpRowUrl].FieldOfs := 0;
  DlgAddSep;
  AddField('Пользователь:', False, Host.User);
  AddField('Пароль:', True, Host.Password);
  AddField('Описание:', False, Host.Description);
  DlgAddSep;
  DlgAddCheck('Запрос пароля', Host.AskPassword);
  DlgAddCheck('Пассивный режим', Host.Passive);
  FDlgRow := FtpRowUrl;
end;

// Последняя часть пути похожа на имя файла: имя.расш, расширение - 1..4
// буквы/цифры (FAR копирует адрес вместе с файлом под курсором)
function FarFtpLooksLikeFile(const AName: WideString): Boolean;
var
  DotPos, CharIdx: Integer;
begin
  Result := False;
  DotPos := 0;
  for CharIdx := Length(AName) downto 1 do
    if AName[CharIdx] = '.' then
    begin
      DotPos := CharIdx;
      Break;
    end;
  if (DotPos <= 1) or (Length(AName) - DotPos < 1) or
     (Length(AName) - DotPos > 4) then
    Exit;
  for CharIdx := DotPos + 1 to Length(AName) do
    case AName[CharIdx] of
      '0'..'9', 'A'..'Z', 'a'..'z':
        ;
    else
      Exit;
    end;
  Result := True;
end;

// Вставка в окно адреса текста ftp://user:password@host:port/dir/file (в
// любое поле): адрес (сервер, порт, папка; имя файла в конце
// отбрасывается) - в первую строку, пользователь и пароль - в свои поля.
// Пользователя в адресе нет - эти поля не меняются. False - текст не
// ftp://, вставлять как обычно
function TFarView.FtpEditPasteUrl(const AText: WideString): Boolean;
var
  Host: TFarFtpHost;
  UrlText, HomeText: WideString;
  SlashPos: Integer;

  procedure SetRow(ARowIdx: Integer; const AValue: WideString);
  begin
    with FDlgRows[ARowIdx] do
    begin
      UndoText := Text;
      UndoPos := Pos;
      Text := AValue;
      Pos := Length(AValue);
      Scroll := 0;
      Fresh := False;
      Anchor := -1;
      Typing := False;
    end;
  end;

begin
  Result := False;
  if (FDlgKind <> fdFtpEdit) or (Length(FDlgRows) < FtpRowCount) then
    Exit;
  UrlText := FarTrimW(AText);
  if WideLowerCase(Copy(UrlText, 1, 6)) <> 'ftp://' then
    Exit;
  FarFtpHostClear(Host);
  if not FarFtpParseUrl(UrlText, Host) then
    Exit;
  HomeText := Host.Home;
  if (HomeText <> '') and (HomeText[Length(HomeText)] <> '/') then
  begin
    SlashPos := Length(HomeText);
    while (SlashPos > 0) and (HomeText[SlashPos] <> '/') do
      Dec(SlashPos);
    if FarFtpLooksLikeFile(Copy(HomeText, SlashPos + 1, MaxInt)) then
    begin
      if SlashPos <= 1 then
        HomeText := '/'
      else
        HomeText := Copy(HomeText, 1, SlashPos - 1);
    end;
  end;
  Host.Home := HomeText;
  SetRow(FtpRowUrl, FarFtpEditUrl(Host));
  if Host.User <> '' then
  begin
    SetRow(FtpRowUser, Host.User);
    SetRow(FtpRowPass, Host.Password);
    // Пароль пришёл с адресом - хранить его, не спрашивать
    if Host.Password <> '' then
      FDlgRows[FtpRowAsk].Index := 0;
  end;
  Status(FarProduct + ': FTP - адрес разобран по полям');
  Invalidate;
  Result := True;
end;

// [ Сохранить ] / [ Соединить ] в окне адреса
procedure TFarView.FtpEditConfirm(AConnect: Boolean);
var
  Host: TFarFtpHost;
  HostIdx, PanelIndex: Integer;
begin
  if Length(FDlgRows) < FtpRowCount then
    Exit;
  FarFtpHostClear(Host);
  Host.User := FarTrimW(FDlgRows[FtpRowUser].Text);
  Host.Password := FDlgRows[FtpRowPass].Text;
  Host.Description := FarTrimW(FDlgRows[FtpRowDescr].Text);
  Host.AskPassword := FDlgRows[FtpRowAsk].Index = 1;
  Host.Passive := FDlgRows[FtpRowPassive].Index = 1;
  // Сервер, порт, папка - из адреса; пользователь и пароль в адресе
  // (ftp://user:password@...) заменяют поля
  if not FarFtpParseUrl(FDlgRows[FtpRowUrl].Text, Host) then
  begin
    Status(FarProduct + ': FTP - не задан адрес сервера');
    FDlgRow := FtpRowUrl;
    Invalidate;
    Exit;
  end;
  HostIdx := FFtpEditIdx;
  if (HostIdx < 0) or (HostIdx > High(FFtpHosts)) then
  begin
    HostIdx := Length(FFtpHosts);
    SetLength(FFtpHosts, HostIdx + 1);
  end;
  FFtpHosts[HostIdx] := Host;
  if FIniName <> '' then
    FarFtpHostsSave(FIniName, FFtpHosts);
  PanelIndex := FFtpEditPanel;
  DlgClose;
  if (PanelIndex < 0) or (PanelIndex > 1) then
    Exit;
  if FPanels[PanelIndex].FFtpMode = 1 then
    FtpFillHosts(FPanels[PanelIndex], HostIdx);
  if FPanels[1 - PanelIndex].FFtpMode = 1 then
    FtpFillHosts(FPanels[1 - PanelIndex], -1);
  if AConnect then
    FtpConnect(PanelIndex, HostIdx);
end;

// Окно «Ожидаю соединения...» (как в FAR): время начала и сервер. Не
// модальное - панели работают, Esc на панели спрашивает «Прервать?»
procedure TFarView.DrawFtpConnecting;
var
  BoxW, BoxH, BoxLeft, BoxTop, Row: Integer;
  FirstLine: WideString;
  Back, Fore: TColor;
begin
  if (FFtpConnPanel < 0) or (FFtpThread[FFtpConnPanel] = nil) then
    Exit;
  FirstLine := FFtpConnTime + ' "Ожидаю соединения..."';
  BoxW := Length(FirstLine);
  if Length(FFtpConnHost) > BoxW then
    BoxW := Length(FFtpConnHost);
  Inc(BoxW, 10);
  if BoxW > FCols - 2 then
    BoxW := FCols - 2;
  if BoxW < 20 then
    Exit;
  BoxH := 6;
  BoxLeft := (FCols - BoxW) div 2;
  BoxTop := (PanelHeight - BoxH) div 2 - 5;
  if BoxTop < 0 then
    BoxTop := 0;
  Back := FPal[fpDlgBack];
  Fore := FPal[fpDlgText];
  for Row := BoxTop to BoxTop + BoxH - 1 do
    FillCells(BoxLeft, Row, BoxW, Back);
  DrawBox(BoxLeft + 2, BoxTop + 1, BoxLeft + BoxW - 3, BoxTop + BoxH - 2, Fore);
  PutCentered(BoxLeft, BoxTop + 1, BoxW, ' FTP ', Fore, Back);
  PutText(BoxLeft + 5, BoxTop + 2, BoxW - 10,
    FarFitName(FirstLine, BoxW - 10), Fore, Back);
  PutText(BoxLeft + 5, BoxTop + 3, BoxW - 10,
    FarFitName(FFtpConnHost, BoxW - 10), Fore, Back);
end;

// Esc при соединении: «Прервать соединение?» [ Да ] [ Нет ]
procedure TFarView.FtpAbortAsk;
begin
  DlgOpen(fdFtpAbort, 'Внимание...', ['Прервать соединение?'], True, True,
    False, '', ['Да', 'Нет']);
end;

procedure TFarView.FtpAbortConfirmed;
begin
  if (FFtpConnPanel < 0) or (FFtpThread[FFtpConnPanel] = nil) then
    Exit;
  FFtpThread[FFtpConnPanel].Cancel;
  Status(FarProduct + ': FTP - прерываю...');
end;

// F8 / Del на адресе - спросить
procedure TFarView.FtpDeleteHost(APanelIndex: Integer);
var
  Panel: TFarPanel;
  HostIdx: Integer;
begin
  Panel := FPanels[APanelIndex];
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) or
     Panel.FItems[Panel.Cursor].IsUp then
    Exit;
  HostIdx := Panel.FItems[Panel.Cursor].OrigIndex;
  if (HostIdx < 0) or (HostIdx > High(FFtpHosts)) then
    Exit;
  FFtpDelIdx := HostIdx;
  FFtpDelPanel := APanelIndex;
  DlgOpen(fdFtpDelete, 'Delete', ['Delete FTP address',
    FarFitName(FarFtpHostUrl(FFtpHosts[HostIdx]), 60)], True, True, False,
    '', ['Delete', 'Cancel']);
end;

procedure TFarView.FtpDeleteConfirmed;
var
  HostIdx, PanelIndex: Integer;
begin
  HostIdx := FFtpDelIdx;
  if (HostIdx < 0) or (HostIdx > High(FFtpHosts)) then
    Exit;
  for PanelIndex := HostIdx to High(FFtpHosts) - 1 do
    FFtpHosts[PanelIndex] := FFtpHosts[PanelIndex + 1];
  SetLength(FFtpHosts, Length(FFtpHosts) - 1);
  if FIniName <> '' then
    FarFtpHostsSave(FIniName, FFtpHosts);
  for PanelIndex := 0 to 1 do
    if FPanels[PanelIndex].FFtpMode = 1 then
      FtpFillHosts(FPanels[PanelIndex], HostIdx);
end;

// Адрес FTP из файла: файл uniFAR (F5 в списке адресов) - адрес одной
// строкой ftp://..., с паролем; файл FAR Manager - FTP-плагин по F5 на
// адресе пишет файл его настроек (строки Ключ=Значение). Берутся адрес (Url или HostName -
// хост, порт, папка), пользователь, папка, порт, пассивный режим,
// описание. Пароль не переносится: спросится при первом входе. False - в
// файле нет адреса
function FarFtpHostFromFile(const AFileName: WideString;
  var AHost: TFarFtpHost): Boolean;
var
  Lines: TStringList;
  LineIdx, EqPos: Integer;
  Key, Value, AnsiName: string;
  UserText, HomeText, PortText, PassiveText, DescrText, UrlText: string;
begin
  Result := False;
  FarFtpHostClear(AHost);
  AnsiName := FarToAnsiPath(AFileName);
  if AnsiName = '' then
    Exit;
  UserText := '';
  HomeText := '';
  PortText := '';
  PassiveText := '';
  DescrText := '';
  UrlText := '';
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AnsiName);
    except
      Exit;
    end;
    // Файл uniFAR (F5 в списке адресов): адрес одной строкой
    // ftp://пользователь:пароль@хост:порт/папка и через табуляцию описание
    for LineIdx := 0 to Lines.Count - 1 do
      if LowerCase(Copy(Trim(Lines[LineIdx]), 1, 6)) = 'ftp://' then
      begin
        Value := Trim(Lines[LineIdx]);
        DescrText := '';
        EqPos := Pos(#9, Value);
        if EqPos > 0 then
        begin
          DescrText := Trim(Copy(Value, EqPos + 1, MaxInt));
          Value := Trim(Copy(Value, 1, EqPos - 1));
        end;
        if FarFtpParseUrl(WideString(Value), AHost) and (AHost.Host <> '') then
        begin
          AHost.Description := WideString(DescrText);
          AHost.AskPassword := AHost.Password = '';
          Result := True;
        end;
        Exit;
      end;
    for LineIdx := 0 to Lines.Count - 1 do
    begin
      EqPos := Pos('=', Lines[LineIdx]);
      if EqPos < 2 then
        Continue;
      Key := LowerCase(Trim(Copy(Lines[LineIdx], 1, EqPos - 1)));
      Value := Trim(Copy(Lines[LineIdx], EqPos + 1, MaxInt));
      if (Length(Value) >= 2) and (Value[1] = '"') and
         (Value[Length(Value)] = '"') then
        Value := Copy(Value, 2, Length(Value) - 2);
      if (Key = 'url') or (Key = 'hostname') or (Key = 'host') then
      begin
        if UrlText = '' then
          UrlText := Value;
      end
      else if (Key = 'user') or (Key = 'username') then
        UserText := Value
      else if (Key = 'directory') or (Key = 'path') or (Key = 'homedir') then
        HomeText := Value
      else if Key = 'port' then
        PortText := Value
      else if (Key = 'passivemode') or (Key = 'passive') then
        PassiveText := Value
      else if (Key = 'description') or (Key = 'hostdescr') then
        DescrText := Value;
    end;
  finally
    Lines.Free;
  end;
  if (UrlText = '') or not FarFtpParseUrl(WideString(UrlText), AHost) then
    Exit;
  if UserText <> '' then
    AHost.User := WideString(UserText);
  if (HomeText <> '') and (AHost.Home = '') then
    AHost.Home := WideString(HomeText);
  if StrToIntDef(PortText, 0) > 0 then
    AHost.Port := StrToIntDef(PortText, 0);
  if PassiveText <> '' then
    AHost.Passive := (PassiveText = '1') or (CompareText(PassiveText,
      'true') = 0) or (CompareText(PassiveText, 'yes') = 0);
  if DescrText <> '' then
    AHost.Description := WideString(DescrText);
  // Пароль - не из файла: спросить при входе
  AHost.Password := '';
  AHost.AskPassword := True;
  Result := AHost.Host <> '';
end;

// F5: выделенные файлы (или файл под курсором) - адреса FTP в список
// другой панели. Такой же адрес (хост, пользователь, папка) - пропуск
procedure TFarView.FtpImportHosts;
var
  Names: TFarNames;
  NameIdx, HostIdx, Added, Skipped, Unknown, LastIdx, AskAdded: Integer;
  NewHost: TFarFtpHost;
  Found: Boolean;
  Report: string;
begin
  Names := CollectNames(False);
  AskAdded := 0;
  Added := 0;
  Skipped := 0;
  Unknown := 0;
  LastIdx := -1;
  for NameIdx := 0 to High(Names) do
  begin
    if not FarFtpHostFromFile(ActivePanel.Path + Names[NameIdx], NewHost) then
    begin
      Inc(Unknown);
      Continue;
    end;
    Found := False;
    for HostIdx := 0 to High(FFtpHosts) do
      if (CompareText(FFtpHosts[HostIdx].Host, NewHost.Host) = 0) and
         (FFtpHosts[HostIdx].User = NewHost.User) and
         (FFtpHosts[HostIdx].Home = NewHost.Home) then
      begin
        Found := True;
        LastIdx := HostIdx;
      end;
    if Found then
    begin
      Inc(Skipped);
      Continue;
    end;
    SetLength(FFtpHosts, Length(FFtpHosts) + 1);
    FFtpHosts[High(FFtpHosts)] := NewHost;
    LastIdx := High(FFtpHosts);
    Inc(Added);
    if NewHost.AskPassword and (NewHost.User <> '') then
      Inc(AskAdded);
  end;
  if (Added > 0) and (FIniName <> '') then
    FarFtpHostsSave(FIniName, FFtpHosts);
  if LastIdx >= 0 then
    FtpFillHosts(FPanels[1 - FActive], LastIdx);
  Report := FarProduct + ': FTP - добавлено адресов: ' + IntToStr(Added);
  if Skipped > 0 then
    Report := Report + ', уже были: ' + IntToStr(Skipped);
  if Unknown > 0 then
    Report := Report + ', не адрес FTP: ' + IntToStr(Unknown);
  if AskAdded > 0 then
    Report := Report + ' (без пароля: ' + IntToStr(AskAdded) +
      ' - спросится при первом входе)';
  Status(Report);
  Invalidate;
end;

// Адрес FTP строкой для буфера обмена: ftp://пользователь:пароль@хост:порт
// /папка и через табуляцию - описание. Пароль - открытым текстом (как
// копирует FAR); у адреса «спрашивать пароль» его нет
function FarFtpHostLine(const AHost: TFarFtpHost): WideString;
begin
  Result := 'ftp://';
  if AHost.User <> '' then
  begin
    Result := Result + AHost.User;
    if (AHost.Password <> '') and not AHost.AskPassword then
      Result := Result + ':' + AHost.Password;
    Result := Result + '@';
  end;
  Result := Result + WideString(AHost.Host);
  if (AHost.Port > 0) and (AHost.Port <> FarFtpDefaultPort) then
    Result := Result + ':' + WideString(IntToStr(AHost.Port));
  if AHost.Home <> '' then
  begin
    if AHost.Home[1] <> '/' then
      Result := Result + '/';
    Result := Result + AHost.Home;
  end;
  if AHost.Description <> '' then
    Result := Result + #9 + AHost.Description;
end;

// Имя адреса из панели FTP-плагина FAR Manager - его копирует Ctrl+Ins:
// ftp_<пользователь>_<пароль>_<хост>_<остаток>.ftp, в нём '.', ':', '@',
// '/' заменены на '_'. Разбор приблизительный: хост - четыре числа подряд
// (IPv4) после пароля, всё между пользователем и ними - пароль; остаток,
// если начинается с имени пользователя, - папка /пользователь/сайт,
// иначе - в комментарий. Без IPv4: пользователь,
// пароль, остальное - имя хоста через точки. Нужны и 'ftp_' в начале, и
// '.ftp' в конце. False - не такое имя
function FarFtpHostFromFarName(const AText: WideString;
  var AHost: TFarFtpHost): Boolean;
var
  Name, Token, Password, HostText, Rest: WideString;
  Tokens: array of WideString;
  CharIdx, TokenIdx, IpIdx, ProbeIdx: Integer;
  IsIp: Boolean;

  function IsByte(const AToken: WideString): Boolean;
  var
    DigitIdx: Integer;
  begin
    Result := (Length(AToken) >= 1) and (Length(AToken) <= 3);
    for DigitIdx := 1 to Length(AToken) do
      if (AToken[DigitIdx] < '0') or (AToken[DigitIdx] > '9') then
        Result := False;
    if Result then
      Result := StrToInt(string(AToken)) <= 255;
  end;

  function JoinTokens(AFrom, ATo: Integer; const ASep: WideString): WideString;
  var
    JoinIdx: Integer;
  begin
    Result := '';
    for JoinIdx := AFrom to ATo do
    begin
      if JoinIdx > AFrom then
        Result := Result + ASep;
      Result := Result + Tokens[JoinIdx];
    end;
  end;

begin
  Result := False;
  FarFtpHostClear(AHost);
  Name := FarTrimW(AText);
  if (Length(Name) >= 2) and (Name[1] = '"') and (Name[Length(Name)] = '"') then
    Name := Copy(Name, 2, Length(Name) - 2);
  // Полное имя (Alt+Shift+Ins) - только имя файла
  CharIdx := Length(Name);
  while (CharIdx > 0) and (Name[CharIdx] <> FarSep) do
    Dec(CharIdx);
  Name := Copy(Name, CharIdx + 1, MaxInt);
  if (WideLowerCase(Copy(Name, 1, 4)) <> 'ftp_') or
     (WideLowerCase(Copy(Name, Length(Name) - 3, 4)) <> '.ftp') then
    Exit;
  Name := Copy(Name, 5, Length(Name) - 8);
  Tokens := nil;
  Token := '';
  for CharIdx := 1 to Length(Name) + 1 do
    if (CharIdx > Length(Name)) or (Name[CharIdx] = '_') then
    begin
      SetLength(Tokens, Length(Tokens) + 1);
      Tokens[High(Tokens)] := Token;
      Token := '';
    end
    else
      Token := Token + Name[CharIdx];
  if (Length(Tokens) < 3) or (Tokens[0] = '') then
    Exit;
  IpIdx := -1;
  for TokenIdx := 1 to Length(Tokens) - 4 do
  begin
    IsIp := True;
    for ProbeIdx := TokenIdx to TokenIdx + 3 do
      if not IsByte(Tokens[ProbeIdx]) then
        IsIp := False;
    if IsIp then
    begin
      IpIdx := TokenIdx;
      Break;
    end;
  end;
  Rest := '';
  if IpIdx >= 1 then
  begin
    Password := JoinTokens(1, IpIdx - 1, '_');
    HostText := JoinTokens(IpIdx, IpIdx + 3, '.');
    Rest := JoinTokens(IpIdx + 4, High(Tokens), '.');
  end
  else
  begin
    if Length(Tokens) < 4 then
      Exit;
    Password := Tokens[1];
    HostText := JoinTokens(2, High(Tokens), '.');
  end;
  if HostText = '' then
    Exit;
  AHost.Host := string(HostText);
  AHost.User := Tokens[0];
  AHost.Password := Password;
  AHost.AskPassword := Password = '';
  AHost.Passive := True;
  // Остаток начинается с имени пользователя - похоже на папку хостинга
  // /пользователь/сайт (u123_site_com - /u123/site.com); иначе - в
  // комментарий
  if (IpIdx >= 1) and (IpIdx + 4 <= High(Tokens)) and
     (Tokens[IpIdx + 4] = Tokens[0]) and (IpIdx + 5 <= High(Tokens)) then
    AHost.Home := '/' + Tokens[0] + '/' + JoinTokens(IpIdx + 5, High(Tokens), '.')
  else
    AHost.Description := Rest;
  Result := True;
end;

// Ctrl+Ins в списке адресов: выделенные адреса (или под курсором) - в
// буфер обмена, по строке на адрес
procedure TFarView.FtpCopyHosts;
var
  Panel: TFarPanel;
  ItemIdx, HostIdx, Count, WithPass: Integer;
  Text: WideString;

  procedure AddHost(AIndex: Integer);
  begin
    if (AIndex < 0) or (AIndex > High(FFtpHosts)) then
      Exit;
    if Text <> '' then
      Text := Text + #13#10;
    Text := Text + FarFtpHostLine(FFtpHosts[AIndex]);
    Inc(Count);
    if (FFtpHosts[AIndex].Password <> '') and
       not FFtpHosts[AIndex].AskPassword then
      Inc(WithPass);
  end;

begin
  Panel := ActivePanel;
  Text := '';
  Count := 0;
  WithPass := 0;
  for ItemIdx := 0 to Panel.Count - 1 do
    if Panel.FItems[ItemIdx].Selected and not Panel.FItems[ItemIdx].IsUp then
      AddHost(Panel.FItems[ItemIdx].OrigIndex);
  if (Count = 0) and (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) and
     not Panel.FItems[Panel.Cursor].IsUp then
  begin
    HostIdx := Panel.FItems[Panel.Cursor].OrigIndex;
    AddHost(HostIdx);
  end;
  if Count = 0 then
    Exit;
  if not FarCopyToClipboard(Handle, Text) then
  begin
    Status(FarProduct + ': буфер обмена занят - не скопировано');
    Exit;
  end;
  if WithPass > 0 then
    Status(FarProduct + ': FTP - в буфере обмена адресов: ' +
      IntToStr(Count) + ', с паролем: ' + IntToStr(WithPass) +
      ' (пароль - открытым текстом)')
  else
    Status(FarProduct + ': FTP - в буфере обмена адресов: ' + IntToStr(Count));
end;

// Shift+Ins в списке адресов: строки ftp://... из буфера обмена - в
// список (с паролем, если он в строке). Такой же адрес (хост,
// пользователь, папка) не повторяется; у него без пароля - пароль
// дополняется. False - в буфере нет ни одной строки ftp://
function TFarView.FtpPasteHosts: Boolean;
var
  Text, Line, Descr: WideString;
  LineIdx, HostIdx, TabPos, Added, Updated, Same, LastIdx, FarNames: Integer;
  NewHost: TFarFtpHost;
  Found: Integer;
  Report: string;
  Parsed: Boolean;
begin
  Result := False;
  FarNames := 0;
  Text := FarClipboardText;
  if Text = '' then
    Exit;
  Added := 0;
  Updated := 0;
  Same := 0;
  LastIdx := -1;
  begin
    // Строки по CR / LF (WideString - вручную)
    Line := '';
    for LineIdx := 1 to Length(Text) + 1 do
      if (LineIdx > Length(Text)) or (Text[LineIdx] = #13) or
         (Text[LineIdx] = #10) then
      begin
        Line := FarTrimW(Line);
        Parsed := False;
        if WideLowerCase(Copy(Line, 1, 6)) = 'ftp://' then
        begin
          Result := True;
          Descr := '';
          TabPos := Pos(WideString(#9), Line);
          if TabPos > 0 then
          begin
            Descr := FarTrimW(Copy(Line, TabPos + 1, MaxInt));
            Line := FarTrimW(Copy(Line, 1, TabPos - 1));
          end;
          FarFtpHostClear(NewHost);
          Parsed := FarFtpParseUrl(Line, NewHost) and (NewHost.Host <> '');
          if Parsed then
          begin
            NewHost.Description := Descr;
            NewHost.AskPassword := NewHost.Password = '';
          end;
        end
        // Имя адреса из FAR Manager (Ctrl+Ins в панели его FTP-плагина)
        else if FarFtpHostFromFarName(Line, NewHost) then
        begin
          Result := True;
          Parsed := True;
          Inc(FarNames);
        end;
        if Parsed then
        begin
          begin
            Found := -1;
            for HostIdx := 0 to High(FFtpHosts) do
              if (CompareText(FFtpHosts[HostIdx].Host, NewHost.Host) = 0) and
                 (FFtpHosts[HostIdx].User = NewHost.User) and
                 (FFtpHosts[HostIdx].Home = NewHost.Home) then
                Found := HostIdx;
            if Found < 0 then
            begin
              SetLength(FFtpHosts, Length(FFtpHosts) + 1);
              FFtpHosts[High(FFtpHosts)] := NewHost;
              LastIdx := High(FFtpHosts);
              Inc(Added);
            end
            else
            begin
              LastIdx := Found;
              if (NewHost.Password <> '') and
                 ((FFtpHosts[Found].Password = '') or
                  FFtpHosts[Found].AskPassword) then
              begin
                FFtpHosts[Found].Password := NewHost.Password;
                FFtpHosts[Found].AskPassword := False;
                Inc(Updated);
              end
              else
                Inc(Same);
            end;
          end;
        end;
        Line := '';
      end
      else
        Line := Line + Text[LineIdx];
  end;
  if not Result then
    Exit;
  if ((Added > 0) or (Updated > 0)) and (FIniName <> '') then
    FarFtpHostsSave(FIniName, FFtpHosts);
  if LastIdx >= 0 then
    FtpFillHosts(ActivePanel, LastIdx);
  Report := FarProduct + ': FTP - добавлено адресов: ' + IntToStr(Added);
  if Updated > 0 then
    Report := Report + ', пароль дополнен: ' + IntToStr(Updated);
  if Same > 0 then
    Report := Report + ', уже были: ' + IntToStr(Same);
  if FarNames > 0 then
    Report := Report + '; из имени FAR адрес разобран приблизительно - ' +
      'проверьте (F4)';
  Status(Report);
  // Один адрес из имени FAR - сразу окно адреса: проверить и поправить
  if (FarNames = 1) and (Added + Updated + Same = 1) and (LastIdx >= 0) then
    FtpEditHost(FActive, LastIdx);
  Invalidate;
end;

// F5 в списке адресов: выделенные адреса (или под курсором) - в папку
// другой панели, по файлу на адрес: «пользователь@хост_порт_папка.ftp»
// (порт - если не 21, папка - если задана), внутри -
// адрес одной строкой (как Ctrl+Ins: ftp://пользователь:пароль@хост:порт
// /папка, через табуляцию - описание). Такой файл F5 в список адресов
// добавляет обратно. Пароль - открытым текстом
procedure TFarView.FtpExportHosts;
var
  Panel, Other: TFarPanel;
  HostIdxs: array of Integer;
  ItemIdx, HostNo, Written, WithPass: Integer;
  Host: TFarFtpHost;
  FileName, FullPath, LastName, HomeText: WideString;
  LineText: string;
  FileHandle: THandle;
  WrittenLen: DWORD;
begin
  Panel := ActivePanel;
  Other := FPanels[1 - FActive];
  if Other.IsFtp or Other.IsArchive or (Other.Path = '') then
  begin
    Status(FarProduct + ': FTP - F5 пишет адреса в файлы: откройте папку ' +
      'на диске в другой панели');
    Exit;
  end;
  HostIdxs := nil;
  for ItemIdx := 0 to Panel.Count - 1 do
    if Panel.FItems[ItemIdx].Selected and not Panel.FItems[ItemIdx].IsUp then
    begin
      SetLength(HostIdxs, Length(HostIdxs) + 1);
      HostIdxs[High(HostIdxs)] := Panel.FItems[ItemIdx].OrigIndex;
    end;
  if (Length(HostIdxs) = 0) and (Panel.Cursor >= 0) and
     (Panel.Cursor < Panel.Count) and not Panel.FItems[Panel.Cursor].IsUp then
  begin
    SetLength(HostIdxs, 1);
    HostIdxs[0] := Panel.FItems[Panel.Cursor].OrigIndex;
  end;
  Written := 0;
  WithPass := 0;
  LastName := '';
  for HostNo := 0 to High(HostIdxs) do
  begin
    if (HostIdxs[HostNo] < 0) or (HostIdxs[HostNo] > High(FFtpHosts)) then
      Continue;
    Host := FFtpHosts[HostIdxs[HostNo]];
    FileName := WideString(Host.Host);
    if Host.User <> '' then
      FileName := Host.User + '@' + FileName;
    if (Host.Port > 0) and (Host.Port <> FarFtpDefaultPort) then
      FileName := FileName + '_' + WideString(IntToStr(Host.Port));
    // Папка - в имя: адреса одного сервера с разными папками - разные файлы
    HomeText := FarTrimW(Host.Home);
    while (HomeText <> '') and (HomeText[1] = '/') do
      Delete(HomeText, 1, 1);
    if HomeText <> '' then
      FileName := FileName + '_' + HomeText;
    FileName := FarSafeFileName(FileName);
    while (Length(FileName) > 0) and (FileName[Length(FileName)] = '_') do
      SetLength(FileName, Length(FileName) - 1);
    FileName := FileName + '.ftp';
    FullPath := Other.Path + FileName;
    // Кодировка Windows: файл читает и FAR, и F5 сюда же
    LineText := string(FarFtpHostLine(Host)) + #13#10;
    FileHandle := FarCreateFile(PWideChar(FullPath), GENERIC_WRITE, 0, nil,
      CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
    if FileHandle = INVALID_HANDLE_VALUE then
    begin
      Status(FarProduct + ': файл не создать: ' + string(FullPath) + ' - ' +
        SysErrorMessage(GetLastError));
      Break;
    end;
    try
      WriteFile(FileHandle, LineText[1], Length(LineText), WrittenLen, nil);
    finally
      CloseHandle(FileHandle);
    end;
    Inc(Written);
    LastName := FileName;
    if (Host.Password <> '') and not Host.AskPassword then
      Inc(WithPass);
  end;
  if Written = 0 then
    Exit;
  Other.Reread;
  if LastName <> '' then
  begin
    ItemIdx := Other.IndexOfName(LastName);
    if ItemIdx >= 0 then
      Other.Cursor := ItemIdx;
  end;
  EnsureVisible(Other);
  if WithPass > 0 then
    Status(FarProduct + ': FTP - адресов записано в файлы: ' +
      IntToStr(Written) + ' (' + string(Other.Path) + '), с паролем: ' +
      IntToStr(WithPass) + ' - открытым текстом')
  else
    Status(FarProduct + ': FTP - адресов записано в файлы: ' +
      IntToStr(Written) + ' (' + string(Other.Path) + ')');
  Invalidate;
end;

// Клавиши панели на FTP. True - клавиша обработана; False - обычная
// (стрелки, Insert, Tab, сортировка, Alt+F1 / Alt+F2 и т.п.)
function TFarView.FtpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  Panel: TFarPanel;
  Plain: Boolean;
begin
  Result := True;
  Panel := ActivePanel;
  Plain := not ACtrl and not AAlt;
  // Esc - прервать операцию с файлами
  if (AKey = VK_ESCAPE) and (FFtpJob <> nil) then
  begin
    FFtpJob.Cancel;
    Status(FarProduct + ': FTP - прерываю...');
    Exit;
  end;
  // Esc при соединении - сначала спросить (как FAR)
  if (AKey = VK_ESCAPE) and (FFtpThread[FActive] <> nil) and
     (FFtpConnPanel = FActive) then
  begin
    FtpAbortAsk;
    Exit;
  end;
  // Esc - прервать запрос к серверу
  if (AKey = VK_ESCAPE) and (FFtpThread[FActive] <> nil) then
  begin
    FFtpThread[FActive].Cancel;
    Status(FarProduct + ': FTP - прерываю...');
    Exit;
  end;
  if Plain and (AKey = VK_RETURN) then
  begin
    FtpEnter(FActive);
    Exit;
  end;
  if ACtrl and not AAlt and not AShift then
    case AKey of
      VK_NEXT:
        begin
          FtpEnter(FActive);
          Exit;
        end;
      VK_PRIOR:
        begin
          if Panel.FFtpMode = 2 then
            FtpUp(FActive)
          else
            FtpExit(Panel);
          Exit;
        end;
      Ord('R'):
        begin
          if Panel.FFtpMode = 2 then
            FtpStartList(FActive, Panel.FFtpHost, Panel.FFtpHostIdx,
              Panel.FFtpDir, Panel.FItems[Panel.Cursor].FtpRaw)
          else
            FtpFillHosts(Panel, Panel.FItems[Panel.Cursor].OrigIndex);
          Exit;
        end;
      FarVkBackslash, FarVkBackslash2:
        begin
          if Panel.FFtpMode = 2 then
            FtpStartList(FActive, Panel.FFtpHost, Panel.FFtpHostIdx, '/', '');
          Exit;
        end;
    end;
  // Список адресов: Shift+F4 - новый, F4 - изменить, F8 / Del - удалить,
  // F5 - адреса в файлы в папку другой панели
  if (Panel.FFtpMode = 1) and Plain and not AShift and (AKey = VK_F5) then
  begin
    FtpExportHosts;
    Exit;
  end;
  if (Panel.FFtpMode = 1) and Plain then
    case AKey of
      VK_F4:
        begin
          if AShift or (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) or
             Panel.FItems[Panel.Cursor].IsUp then
            FtpEditHost(FActive, -1)
          else
            FtpEditHost(FActive, Panel.FItems[Panel.Cursor].OrigIndex);
          Exit;
        end;
      VK_F8, VK_DELETE:
        begin
          FtpDeleteHost(FActive);
          Exit;
        end;
    end;
  // Файлы на сервере
  if (Panel.FFtpMode = 2) and Plain and not AShift then
    case AKey of
      VK_F3:
        begin
          FtpViewEdit(False);
          Exit;
        end;
      VK_F4:
        begin
          FtpViewEdit(True);
          Exit;
        end;
      VK_F5:
        begin
          FtpStartCopyFrom(False, False);
          Exit;
        end;
      VK_F6:
        begin
          FtpStartCopyFrom(True, False);
          Exit;
        end;
      VK_F7:
        begin
          FtpAskMkDir;
          Exit;
        end;
      VK_F8, VK_DELETE:
        begin
          FtpAskDelete;
          Exit;
        end;
    end;
  if (Panel.FFtpMode = 2) and Plain and AShift and (AKey = VK_F6) then
  begin
    FtpStartCopyFrom(True, True);
    Exit;
  end;
  // Остального на FTP нет: архивы, поиск, F3 / F5 в списке адресов
  if (Plain and ((AKey = VK_F3) or (AKey = VK_F5) or (AKey = VK_F6) or
     (AKey = VK_F7))) or (Plain and AShift and (AKey = VK_F1)) or
     (AAlt and not ACtrl and (AKey = VK_F7)) then
  begin
    Status(FarProduct + ': FTP - здесь эта клавиша не работает');
    Exit;
  end;
  Result := False;
end;
// Список адресов FTP: заголовки и строки Host | Home | User
procedure TFarView.DrawFtpHosts(APanel: TFarPanel; APanelX, APanelW: Integer;
  AIsActive: Boolean);
var
  HostW, HomeW, UserW, RowIndex, ItemIndex, HostIdx, RowY: Integer;
  Fore, Back: TColor;
  HostText, HomeText, UserText: WideString;
begin
  FtpHostColumns(APanelW, HostW, HomeW, UserW);
  PutCentered(APanelX + 1, 1, HostW, 'Host', FPal[fpPanelHeader],
    FPal[fpPanelBack]);
  PutCentered(APanelX + 2 + HostW, 1, HomeW, 'Home', FPal[fpPanelHeader],
    FPal[fpPanelBack]);
  PutCentered(APanelX + 3 + HostW + HomeW, 1, UserW, 'User',
    FPal[fpPanelHeader], FPal[fpPanelBack]);
  for RowIndex := 0 to FileRows - 1 do
  begin
    ItemIndex := APanel.TopIndex + RowIndex;
    if ItemIndex >= APanel.Count then
      Break;
    RowY := 2 + RowIndex;
    with APanel.FItems[ItemIndex] do
    begin
      Back := FPal[fpPanelBack];
      if Selected then
        Fore := FPal[fpPanelSelected]
      else if IsUp then
        Fore := FPal[fpPanelDir]
      else
        Fore := FPal[fpPanelText];
      if AIsActive and (ItemIndex = APanel.Cursor) then
      begin
        Back := FPal[fpPanelCursorBack];
        if not Selected then
          Fore := FPal[fpPanelCursorText];
        // Курсор - во всю строку (и под границами колонок)
        FillCells(APanelX + 1, RowY, APanelW - 2, Back);
      end;
      HostIdx := OrigIndex;
      if IsUp or (HostIdx < 0) or (HostIdx > High(FFtpHosts)) then
      begin
        HostText := '..';
        HomeText := '..';
        UserText := '..';
      end
      else
      begin
        HostText := Name;
        HomeText := FFtpHosts[HostIdx].Home;
        UserText := FFtpHosts[HostIdx].User;
        if UserText = '' then
          UserText := 'anonymous';
      end;
      PutText(APanelX + 1, RowY, HostW, FarFitName(HostText, HostW), Fore,
        Back);
      PutText(APanelX + 2 + HostW, RowY, HomeW, FarFitName(HomeText, HomeW),
        Fore, Back);
      PutText(APanelX + 3 + HostW + HomeW, RowY, UserW,
        FarFitName(UserText, UserW), Fore, Back);
    end;
  end;
end;

// ---------------------------------------------------------------------------
//  Редактор unIDE FAR (F4). Текст, каретка, откат, файл - TFarEditor
//  (FarEdit); здесь - место на экране, отрисовка, клавиши и диалоги.
//
//  Редактор занимает одну панель (другую - ту, где был файл, - видно
//  рядом) или обе на всю ширину (F5). Tab в редакторе - символ табуляции;
//  Ctrl+Tab - в другую панель, Tab / Ctrl+Tab оттуда - обратно.
//  Подсветка - схема .clr файла (OnGetScheme - Unit1, та же, что у
//  основного редактора), её цвета текста и фона. Шаг табуляции -
//  editor.ini [Editor] TabChars, как в основном редакторе.
//
//  Клавиши (как в редакторе FAR): стрелки, Home / End, PgUp / PgDn,
//  Ctrl+Home / End (и Ctrl+PgUp / PgDn) - начало / конец текста,
//  Ctrl+стрелки - по словам, Shift+ - выделение; Ctrl+A - всё;
//  Ctrl+C / Ctrl+Ins - копировать, Ctrl+X / Shift+Del - вырезать,
//  Ctrl+V / Shift+Ins - вставить; Ctrl+Z - откат, Ctrl+Shift+Z - повтор;
//  Ctrl+Y - удалить строку; Ctrl+Backspace / Ctrl+Del - слово;
//  F2 - записать, Shift+F2 - записать как; F7 - поиск, Shift+F7 - дальше;
//  Alt+F8 - к строке; F5 - на всю ширину / в панель; Esc / F10 - закрыть.
// ---------------------------------------------------------------------------

// Панель занята редактором (F4) или просмотром (F3)
function TFarView.EditorShown(APanelIndex: Integer): Boolean;
begin
  Result := DocOpen and (FEditWide or (APanelIndex = FEditPanel));
end;

function TFarView.EditorActive: Boolean;
begin
  Result := (FEditor <> nil) and not FPanelsHidden and
    (FEditWide or (FActive = FEditPanel));
end;

procedure TFarView.EditBounds(var AX0, AWidth: Integer);
begin
  if FEditWide then
  begin
    AX0 := 0;
    AWidth := FCols;
  end
  else
    PanelBounds(FEditPanel, AX0, AWidth);
end;

// Ширина полосы номеров строк: цифры последнего номера (не меньше трёх)
// и пробел
function TFarView.EditGutterW: Integer;
var
  Digits: Integer;
begin
  Result := 0;
  if FEditor = nil then
    Exit;
  Digits := Length(IntToStr(FEditor.Count));
  if Digits < 3 then
    Digits := 3;
  Result := Digits + 1;
end;

// Место текста редактора: без полосы номеров строк (узкое окно - без неё)
procedure TFarView.EditTextBounds(var AX0, AWidth: Integer);
var
  GutterW: Integer;
begin
  EditBounds(AX0, AWidth);
  GutterW := EditGutterW;
  if FEditLineNumbers and (AWidth - GutterW >= 8) then
  begin
    Inc(AX0, GutterW);
    Dec(AWidth, GutterW);
  end;
end;

// Строк текста: панель без строки заголовка
function TFarView.EditTextRows: Integer;
begin
  Result := DocHeight - 1;
  if Result < 1 then
    Result := 1;
end;

// Каретка - в видимой части
procedure TFarView.EditEnsureVisible;
var
  EditX, EditW, Rows, ScreenPos: Integer;
begin
  if FEditor = nil then
    Exit;
  EditTextBounds(EditX, EditW);
  Rows := EditTextRows;
  if FEditor.Row < FEditor.TopRow then
    FEditor.TopRow := FEditor.Row;
  if FEditor.Row >= FEditor.TopRow + Rows then
    FEditor.TopRow := FEditor.Row - Rows + 1;
  if FEditor.TopRow < 0 then
    FEditor.TopRow := 0;
  ScreenPos := FEditor.ScreenCol(FEditor.Row, FEditor.Col);
  if ScreenPos < FEditor.LeftCol then
    FEditor.LeftCol := ScreenPos;
  if (EditW > 1) and (ScreenPos >= FEditor.LeftCol + EditW) then
    FEditor.LeftCol := ScreenPos - EditW + 1;
  if FEditor.LeftCol < 0 then
    FEditor.LeftCol := 0;
end;

// F4: файл - в свой редактор
procedure TFarView.OpenEditor(const AFileName: WideString);
var
  Editor: TFarEditor;
  ErrorText: string;
  Scheme: TClrScheme;
  FromViewer, SlotWide: Boolean;
  SlotPanel: Integer;
begin
  FromViewer := False;
  SlotWide := False;
  SlotPanel := FEditPanel;
  if FEditor <> nil then
  begin
    if FarSameName(FEditor.FileName, AFileName) then
    begin
      FActive := FEditPanel;
      Invalidate;
      Exit;
    end;
    if FEditor.Modified then
    begin
      FActive := FEditPanel;
      Status(FarProduct + ': в редакторе изменён ' +
        string(ExtractFileName(string(FEditor.FileName))) +
        ' - сначала запишите (F2) или закройте (Esc)');
      Invalidate;
      Exit;
    end;
    FreeAndNil(FEditor);
  end;
  Editor := TFarEditor.Create;
  if not Editor.LoadFromFile(AFileName, ErrorText) then
  begin
    Editor.Free;
    Status(FarProduct + ': файл не открыть: ' + ErrorText);
    Exit;
  end;
  // Открыт просмотр (F6 в нём или F4 в панели) - редактор на его место
  FromViewer := FViewer <> nil;
  if FromViewer then
  begin
    SlotPanel := FEditPanel;
    SlotWide := FEditWide;
    FreeAndNil(FViewer);
  end;
  Editor.TabSize := FEditTabSize;
  Scheme := nil;
  if Assigned(FOnGetScheme) then
    Scheme := FOnGetScheme(AFileName);
  // Без схемы - цвета панели FAR
  Editor.SetScheme(Scheme, FPal[fpPanelText], FPal[fpPanelBack]);
  FEditor := Editor;
  // Режим F4 основного редактора (одна панель) - снова обе панели
  if (FSingle >= 0) and Assigned(FOnShowPanels) then
    FOnShowPanels(Self);
  // Редактор - в другой панели: файл, откуда открыли, остаётся виден
  if FromViewer then
  begin
    FEditPanel := SlotPanel;
    FEditWide := SlotWide;
  end
  else
  begin
    if FSingle >= 0 then
      FEditPanel := FSingle
    else
      FEditPanel := 1 - FActive;
    FEditWide := FEditWideDefault and (FSingle < 0);
  end;
  FActive := FEditPanel;
  FEditQuitAfterSave := False;
  if FEditWide then
    Status(FarProduct + ': редактор - ' + string(AFileName) + ' (F2 - ' +
      'записать, Esc - закрыть, F5 - в половину окна)')
  else
    Status(FarProduct + ': редактор - ' + string(AFileName) + ' (F2 - ' +
      'записать, Esc - закрыть, F5 - на всю ширину)');
  Invalidate;
end;

procedure TFarView.CloseEditor;
var
  PanelIndex: Integer;
begin
  if FEditor = nil then
    Exit;
  FreeAndNil(FEditor);
  FEditWide := False;
  FEditQuitAfterSave := False;
  if FSingle < 0 then
    FActive := 1 - FEditPanel;
  // Файл мог измениться - размер и время в панелях
  for PanelIndex := 0 to 1 do
  begin
    FPanels[PanelIndex].Reread;
    EnsureVisible(FPanels[PanelIndex]);
  end;
  Status(FarProduct + ': редактор закрыт');
  // Открыт из окна найденного (F4) - снова к нему
  if FFindSuspended and (FViewer = nil) then
  begin
    FFindSuspended := False;
    FFindOpen := True;
  end;
  Invalidate;
end;

// Esc / F10: изменён - спросить
procedure TFarView.EditQuit;
begin
  if FEditor = nil then
    Exit;
  if not FEditor.Modified then
  begin
    CloseEditor;
    Exit;
  end;
  DlgOpen(fdEditQuit, 'Editor', ['File has been modified',
    FarFitPath(FEditor.FileName, 60), 'Save changes?'], True, True, False, '',
    ['Save', 'Don''t save', 'Cancel']);
end;

// Записать в AFileName; в кодировке Windows не все символы - спросить
procedure TFarView.EditSave(const AFileName: WideString;
  AEncoding: TFarEditEncoding; AAllowLossy: Boolean);
var
  Lossy: Boolean;
  ErrorText: string;
  PanelIndex: Integer;
begin
  if FEditor = nil then
    Exit;
  if not FEditor.SaveToFile(AFileName, AEncoding, AAllowLossy, Lossy,
     ErrorText) then
  begin
    if Lossy then
    begin
      FEditSaveName := AFileName;
      DlgOpen(fdEditEncode, 'Save', ['Some characters cannot be saved in ' +
        'the Windows code page.', 'UTF-8 - keep them, ANSI - replace them ' +
        'with "?"'], True, True, False, '', ['UTF-8', 'ANSI', 'Cancel']);
      Exit;
    end;
    FEditQuitAfterSave := False;
    DlgOpen(fdEditError, 'Editor', ['Cannot save the file',
      FarFitPath(AFileName, 60), WideString(ErrorText)], True, True, False,
      '', ['OK']);
    Status(FarProduct + ': файл не записан: ' + ErrorText);
    Exit;
  end;
  Status(FarProduct + ': записан ' + string(AFileName) + ' (' +
    FarEditEncodingName(FEditor.Encoding) + ')');
  // Файл с сервера (F4 в панели FTP) - отправить обратно
  if (FEditFtpTemp <> '') and FarSameName(AFileName, FEditFtpTemp) then
    FtpUploadEdited;
  // Файл из архива (F4 в панели архива) - обратно в архив
  if (FEditArcTemp <> '') and FarSameName(AFileName, FEditArcTemp) then
    ArcUploadEdited;
  // Панели, где этот файл, - перечитать (кроме той, где редактор)
  for PanelIndex := 0 to 1 do
    if not EditorShown(PanelIndex) then
    begin
      FPanels[PanelIndex].Reread;
      EnsureVisible(FPanels[PanelIndex]);
    end;
  if FEditQuitAfterSave then
    CloseEditor;
  Invalidate;
end;

// Shift+F8: кодировка, в которой F2 запишет файл. Текст в редакторе -
// Unicode, перекодируется при записи. Не та, что у файла на диске, - файл
// считается изменённым (звёздочка в заголовке). Символов нет в кодировке
// Windows - при записи в ANSI спросит (UTF-8 / ANSI с '?' / отмена)
procedure TFarView.EditEncodingMenu;
const
  MenuEncodings: array[0..3] of TFarEditEncoding =
    (feAnsi, feUtf8, feUtf8Bom, feUtf16);
  MenuHotkeys: array[0..3] of string = ('&1', '&2', '&3', '&4');
var
  Items: TFarMenuItems;
  ItemIdx, CursorIdx: Integer;
begin
  if FEditor = nil then
    Exit;
  SetLength(Items, Length(MenuEncodings));
  CursorIdx := 0;
  for ItemIdx := 0 to High(MenuEncodings) do
  begin
    Items[ItemIdx].Text := WideString(MenuHotkeys[ItemIdx] + ' ' +
      FarEditEncodingTitle(MenuEncodings[ItemIdx]));
    Items[ItemIdx].RightText := '';
    Items[ItemIdx].Separator := False;
    Items[ItemIdx].Tag := Ord(MenuEncodings[ItemIdx]);
    if MenuEncodings[ItemIdx] = FEditor.Encoding then
    begin
      Items[ItemIdx].Mark := FarCheckMark;
      CursorIdx := ItemIdx;
    end
    else
      Items[ItemIdx].Mark := ' ';
  end;
  MenuOpen(fmEditEncoding, 'Save encoding', Items, CursorIdx, FEditPanel);
end;

procedure TFarView.EditGoto(const AText: WideString);
var
  LineNo: Integer;
begin
  if FEditor = nil then
    Exit;
  LineNo := StrToIntDef(Trim(string(AText)), 0);
  if (LineNo < 1) or (LineNo > FEditor.Count) then
  begin
    Status(FarProduct + ': строки ' + string(AText) + ' нет (1..' +
      IntToStr(FEditor.Count) + ')');
    Exit;
  end;
  FEditor.MoveTo(LineNo - 1, 0, False);
  // Строка - в середину окна
  FEditor.TopRow := LineNo - 1 - EditTextRows div 2;
  EditEnsureVisible;
  Invalidate;
end;

// Символ с клавиатуры
procedure TFarView.EditChar(ACh: WideChar);
begin
  if FEditor = nil then
    Exit;
  FEditor.InsertText(ACh, True);
  EditEnsureVisible;
  Invalidate;
end;

// Клавиши редактора. True - обработана; False - символ (придёт WM_CHAR)
function TFarView.EditKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  Ed: TFarEditor;
  Plain: Boolean;
  ClipText: WideString;
begin
  Result := True;
  Ed := FEditor;
  Plain := not ACtrl and not AAlt;
  // F-клавиши
  if (AKey >= VK_F1) and (AKey <= VK_F12) then
  begin
    if Plain and not AShift then
      case AKey of
        VK_F2:
          EditSave(Ed.FileName, Ed.Encoding, False);
        VK_F5:
          begin
            FEditWide := not FEditWide;
            if FEditWide then
              FActive := FEditPanel;
            EditEnsureVisible;
          end;
        VK_F7:
          EditFindDialog(False);
        VK_F10:
          EditQuit;
      else
        Status(FarProduct + ': в редакторе ' + KeyName(AKey, AShift, ACtrl, AAlt) +
          ' не используется');
      end
    else if Plain and AShift and (AKey = VK_F2) then
      DlgOpen(fdEditSave, 'Save file as', ['Save file as:'], False, False,
        True, Ed.FileName, ['Save', 'Cancel'])
    else if Plain and AShift and (AKey = VK_F7) then
      EditFindNext
    else if ACtrl and not AAlt and not AShift and (AKey = VK_F7) then
      EditFindDialog(True)
    else if Plain and AShift and (AKey = VK_F8) then
      EditEncodingMenu
    else if AAlt and not ACtrl and not AShift and (AKey = VK_F8) then
      DlgOpen(fdEditGoto, 'Go to', ['Line number (1..' + IntToStr(Ed.Count) +
        '):'], False, False, True, IntToStr(Ed.Row + 1), ['Go', 'Cancel'])
    else
      Status(FarProduct + ': в редакторе ' + KeyName(AKey, AShift, ACtrl, AAlt) +
        ' не используется');
    Invalidate;
    Exit;
  end;
  if AAlt then
  begin
    Result := False;
    Exit;
  end;
  if not ACtrl then
    case AKey of
      VK_LEFT:
        if Ed.Col > 0 then
          Ed.MoveTo(Ed.Row, Ed.Col - 1, AShift)
        else if Ed.Row > 0 then
          Ed.MoveTo(Ed.Row - 1, Length(Ed.Lines[Ed.Row - 1]), AShift)
        else
          Ed.MoveTo(0, 0, AShift);
      VK_RIGHT:
        if Ed.Col < Length(Ed.Lines[Ed.Row]) then
          Ed.MoveTo(Ed.Row, Ed.Col + 1, AShift)
        else if Ed.Row < Ed.Count - 1 then
          Ed.MoveTo(Ed.Row + 1, 0, AShift)
        else
          Ed.MoveTo(Ed.Row, Ed.Col, AShift);
      VK_UP:
        Ed.MoveVert(-1, AShift);
      VK_DOWN:
        Ed.MoveVert(1, AShift);
      VK_PRIOR:
        begin
          Ed.TopRow := Ed.TopRow - (EditTextRows - 1);
          Ed.MoveVert(-(EditTextRows - 1), AShift);
        end;
      VK_NEXT:
        begin
          Ed.TopRow := Ed.TopRow + (EditTextRows - 1);
          if Ed.TopRow > Ed.Count - EditTextRows then
            Ed.TopRow := Ed.Count - EditTextRows;
          Ed.MoveVert(EditTextRows - 1, AShift);
        end;
      VK_HOME:
        Ed.MoveTo(Ed.Row, 0, AShift);
      VK_END:
        Ed.MoveTo(Ed.Row, Length(Ed.Lines[Ed.Row]), AShift);
      VK_RETURN:
        Ed.NewLine;
      VK_TAB:
        Ed.InsertText(#9);
      VK_BACK:
        Ed.Backspace;
      VK_DELETE:
        if AShift then
        begin
          // Shift+Del - вырезать
          if Ed.HasSelection then
          begin
            FarCopyToClipboard(Handle, Ed.SelectedText);
            Ed.DeleteSelection;
          end;
        end
        else
          Ed.DeleteChar;
      VK_INSERT:
        if AShift then
        begin
          ClipText := FarClipboardText;
          if ClipText <> '' then
            Ed.InsertText(ClipText);
        end;
      VK_ESCAPE:
        EditQuit;
    else
      Result := False;   // символ - придёт WM_CHAR
    end
  else
    case AKey of
      VK_LEFT:
        Ed.WordLeft(AShift);
      VK_RIGHT:
        Ed.WordRight(AShift);
      VK_UP:
        if Ed.TopRow > 0 then
          Ed.TopRow := Ed.TopRow - 1;
      VK_DOWN:
        if Ed.TopRow < Ed.Count - 1 then
          Ed.TopRow := Ed.TopRow + 1;
      VK_HOME, VK_PRIOR:
        Ed.MoveTo(0, 0, AShift);
      VK_END, VK_NEXT:
        Ed.MoveTo(Ed.Count - 1, Length(Ed.Lines[Ed.Count - 1]), AShift);
      VK_BACK:
        Ed.DeleteWordLeft;
      VK_DELETE:
        Ed.DeleteWordRight;
      VK_INSERT, Ord('C'):
        if Ed.HasSelection then
          FarCopyToClipboard(Handle, Ed.SelectedText);
      Ord('X'):
        if Ed.HasSelection then
        begin
          FarCopyToClipboard(Handle, Ed.SelectedText);
          Ed.DeleteSelection;
        end;
      Ord('V'):
        begin
          ClipText := FarClipboardText;
          if ClipText <> '' then
            Ed.InsertText(ClipText);
        end;
      Ord('A'):
        Ed.SelectAll;
      Ord('Z'):
        if AShift then
          Ed.Redo
        else
          Ed.Undo;
      Ord('Y'):
        Ed.DeleteLine;
      VK_TAB:
        // В другую панель (редактор - в своей)
        if not FEditWide and (FSingle < 0) then
          FActive := 1 - FEditPanel;
    else
      // Прочие Ctrl+буква в редакторе - ничего (не в командную строку)
      Result := True;
    end;
  // Ctrl+стрелки вверх-вниз прокручивают окно, не двигая каретку
  if not (ACtrl and ((AKey = VK_UP) or (AKey = VK_DOWN))) then
    EditEnsureVisible;
  Invalidate;
end;

// Щелчок / протяжка мышью в тексте редактора
procedure TFarView.EditMouse(AX, AY: Integer; AShiftDown, ADrag: Boolean);
var
  EditX, EditW, CellCol, CellRow, LineIdx: Integer;
begin
  if FEditor = nil then
    Exit;
  EditTextBounds(EditX, EditW);
  CellCol := AX div FCellW - EditX;
  CellRow := AY div FCellH;
  if CellCol < 0 then
    CellCol := 0;
  if CellRow < 1 then
    CellRow := 1;
  if CellRow > EditTextRows then
    CellRow := EditTextRows;
  LineIdx := FEditor.TopRow + CellRow - 1;
  if LineIdx >= FEditor.Count then
    LineIdx := FEditor.Count - 1;
  FEditor.MoveTo(LineIdx, FEditor.ColAtScreen(LineIdx,
    FEditor.LeftCol + CellCol), AShiftDown or ADrag);
  EditEnsureVisible;
  Invalidate;
end;

procedure TFarView.DrawEditor;
var
  Ed: TFarEditor;
  EditX, EditW, PanelH, ScreenRow, LineIdx, CharIdx, ScreenPos, NextPos: Integer;
  CellIdx, RunIdx, RunPos, RunCount, State, GroupStart: Integer;
  Row1, Col1, Row2, Col2: Integer;
  HasSel, InSel: Boolean;
  Line, CellText, Title, RightText: WideString;
  CharFg, CharBg: array of TColor;
  CellFg, CellBg: array of TColor;
  Runs: TSchemeRuns;
  TextFg, PageBg, SelFg, SelBg, RunFg, RunBg: TColor;
  SchemeFg, SchemeBg: TColor;
  CaretX, CaretRow: Integer;
  ShownCh: WideChar;
  GutterX, GutterW: Integer;
  GutterFg: TColor;
  NumText: WideString;
  CaretFg, CaretBg: TColor;
begin
  Ed := FEditor;
  EditBounds(EditX, EditW);
  PanelH := DocHeight;
  if (EditW < 4) or (PanelH < 2) then
    Exit;
  // Заголовок: имя файла; справа - изменён, строка / всего, колонка,
  // кодировка
  FillCells(EditX, 0, EditW, FPal[fpEditTitleBack]);
  if Ed.Modified then
    RightText := '*'
  else
    RightText := ' ';
  RightText := ' ' + RightText + ' ' + IntToStr(Ed.Row + 1) + '/' +
    IntToStr(Ed.Count) + '  ' + IntToStr(Ed.ScreenCol(Ed.Row, Ed.Col) + 1) +
    '  ' + WideString(FarEditEncodingName(Ed.Encoding)) + ' ';
  if Length(RightText) > EditW - 8 then
    RightText := '';
  Title := ' ' + FarFitPath(Ed.FileName, EditW - Length(RightText) - 2);
  PutText(EditX, 0, EditW - Length(RightText), Title, FPal[fpEditTitleText],
    FPal[fpEditTitleBack]);
  if RightText <> '' then
    PutText(EditX + EditW - Length(RightText), 0, Length(RightText), RightText,
      FPal[fpEditTitleText], FPal[fpEditTitleBack]);

  // Цвета текста и фона: заданы в палитре (F9 - Colors - Редактор) - они,
  // нет - схемы. Куски схемы цветом её текста / фона - тоже цветом палитры
  SchemeFg := ColorToRGB(Ed.Colorizer.TextFg);
  SchemeBg := ColorToRGB(Ed.Colorizer.PageBg);
  TextFg := SchemeFg;
  PageBg := SchemeBg;
  if FPal[fpEditText] <> clNone then
    TextFg := ColorToRGB(FPal[fpEditText]);
  if FPal[fpEditBack] <> clNone then
    PageBg := ColorToRGB(FPal[fpEditBack]);
  SelFg := FPal[fpEditSelText];
  SelBg := FPal[fpEditSelBack];
  HasSel := Ed.SelRange(Row1, Col1, Row2, Col2);
  // Номера строк: полоса слева, текст - правее (EditTextBounds)
  GutterX := EditX;
  EditTextBounds(EditX, EditW);
  GutterW := EditX - GutterX;
  // Цвет номеров - между цветом текста и фона
  GutterFg := RGB((GetRValue(TextFg) + GetRValue(PageBg)) div 2,
    (GetGValue(TextFg) + GetGValue(PageBg)) div 2,
    (GetBValue(TextFg) + GetBValue(PageBg)) div 2);
  SetLength(CellFg, EditW);
  SetLength(CellBg, EditW);
  Runs := nil;
  for ScreenRow := 1 to PanelH - 1 do
  begin
    LineIdx := Ed.TopRow + ScreenRow - 1;
    if GutterW > 0 then
    begin
      FillCells(GutterX, ScreenRow, GutterW, PageBg);
      if LineIdx < Ed.Count then
      begin
        NumText := WideString(IntToStr(LineIdx + 1));
        if LineIdx = Ed.Row then
          PutText(GutterX + GutterW - 1 - Length(NumText), ScreenRow,
            Length(NumText), NumText, TextFg, PageBg)
        else
          PutText(GutterX + GutterW - 1 - Length(NumText), ScreenRow,
            Length(NumText), NumText, GutterFg, PageBg);
      end;
    end;
    if LineIdx >= Ed.Count then
    begin
      FillCells(EditX, ScreenRow, EditW, PageBg);
      Continue;
    end;
    Line := Ed.Lines[LineIdx];
    // Цвет каждого символа - по кускам схемы
    SetLength(CharFg, Length(Line) + 1);
    SetLength(CharBg, Length(Line) + 1);
    for CharIdx := 1 to Length(Line) do
    begin
      CharFg[CharIdx] := TextFg;
      CharBg[CharIdx] := PageBg;
    end;
    State := Ed.LineState(LineIdx);
    Ed.Colorizer.ColorLine(Ed.AnsiLine(LineIdx), State, Runs, RunCount);
    for RunIdx := 0 to RunCount - 1 do
    begin
      RunFg := Runs[RunIdx].Fg;
      RunBg := Runs[RunIdx].Bg;
      if (RunFg = clNone) or (RunFg = clDefault) or
         (ColorToRGB(RunFg) = SchemeFg) then
        RunFg := TextFg
      else
        RunFg := ColorToRGB(RunFg);
      if (RunBg = clNone) or (RunBg = clDefault) or
         (ColorToRGB(RunBg) = SchemeBg) then
        RunBg := PageBg
      else
        RunBg := ColorToRGB(RunBg);
      for RunPos := Runs[RunIdx].Start to Runs[RunIdx].Start +
          Runs[RunIdx].Len - 1 do
        if (RunPos >= 1) and (RunPos <= Length(Line)) then
        begin
          CharFg[RunPos] := RunFg;
          CharBg[RunPos] := RunBg;
        end;
    end;
    // Клетки экрана: табуляции раскрыты, сдвиг LeftCol
    CellText := StringOfChar(' ', EditW);
    for CellIdx := 0 to EditW - 1 do
    begin
      CellFg[CellIdx] := TextFg;
      CellBg[CellIdx] := PageBg;
    end;
    ScreenPos := 0;
    for CharIdx := 1 to Length(Line) do
    begin
      if Line[CharIdx] = #9 then
        NextPos := (ScreenPos div Ed.TabSize + 1) * Ed.TabSize
      else
        NextPos := ScreenPos + 1;
      InSel := HasSel and
        ((LineIdx > Row1) or ((LineIdx = Row1) and (CharIdx - 1 >= Col1))) and
        ((LineIdx < Row2) or ((LineIdx = Row2) and (CharIdx - 1 < Col2)));
      ShownCh := Line[CharIdx];
      if Ord(ShownCh) < 32 then
        ShownCh := ' ';
      while ScreenPos < NextPos do
      begin
        CellIdx := ScreenPos - Ed.LeftCol;
        if (CellIdx >= 0) and (CellIdx < EditW) then
        begin
          CellText[CellIdx + 1] := ShownCh;
          if InSel then
          begin
            CellFg[CellIdx] := SelFg;
            CellBg[CellIdx] := SelBg;
          end
          else
          begin
            CellFg[CellIdx] := CharFg[CharIdx];
            CellBg[CellIdx] := CharBg[CharIdx];
          end;
        end;
        Inc(ScreenPos);
      end;
      if ScreenPos >= Ed.LeftCol + EditW then
        Break;
    end;
    // Выделен перевод строки - одна клетка за концом строки
    if HasSel and (LineIdx >= Row1) and (LineIdx < Row2) then
    begin
      CellIdx := ScreenPos - Ed.LeftCol;
      if (CellIdx >= 0) and (CellIdx < EditW) and
         (ScreenPos = Ed.ScreenCol(LineIdx, Length(Line))) then
      begin
        CellFg[CellIdx] := SelFg;
        CellBg[CellIdx] := SelBg;
      end;
    end;
    // Символ под кареткой - цветами раздела CaretChar схемы
    if (LineIdx = Ed.Row) and EditorActive then
    begin
      CellIdx := Ed.ScreenCol(Ed.Row, Ed.Col) - Ed.LeftCol;
      if (CellIdx >= 0) and (CellIdx < EditW) then
      begin
        CaretFg := clNone;
        CaretBg := clNone;
        if Ed.Scheme <> nil then
        begin
          CaretFg := Ed.Scheme.FCaretFG;
          CaretBg := Ed.Scheme.FCaretBG;
        end;
        if (CaretFg <> clNone) and (CaretFg <> clDefault) then
          CellFg[CellIdx] := ColorToRGB(CaretFg);
        if (CaretBg <> clNone) and (CaretBg <> clDefault) then
          CellBg[CellIdx] := ColorToRGB(CaretBg)
        else
          CellBg[CellIdx] := FarBlend(CellBg[CellIdx], CellFg[CellIdx], 30);
      end;
    end;
    // Вывод - кусками одного цвета
    GroupStart := 0;
    for CellIdx := 1 to EditW do
      if (CellIdx = EditW) or (CellFg[CellIdx] <> CellFg[GroupStart]) or
         (CellBg[CellIdx] <> CellBg[GroupStart]) then
      begin
        PutText(EditX + GroupStart, ScreenRow, CellIdx - GroupStart,
          Copy(CellText, GroupStart + 1, CellIdx - GroupStart),
          CellFg[GroupStart], CellBg[GroupStart]);
        GroupStart := CellIdx;
      end;
  end;
  // Каретка - полоса внизу клетки, когда редактор активен и окно в фокусе;
  // мигает (FCaretOn)
  if EditorActive and Focused and FCaretOn and (FDlgKind = fdNone) and
     (FMenuKind = fmNone) and not FFindOpen then
  begin
    CaretRow := Ed.Row - Ed.TopRow + 1;
    CaretX := Ed.ScreenCol(Ed.Row, Ed.Col) - Ed.LeftCol;
    if (CaretRow >= 1) and (CaretRow < PanelH) and (CaretX >= 0) and
       (CaretX < EditW) then
    begin
      FBuffer.Canvas.Brush.Style := bsSolid;
      FBuffer.Canvas.Brush.Color := TextFg;
      FBuffer.Canvas.FillRect(Rect((EditX + CaretX) * FCellW,
        (CaretRow + 1) * FCellH - 3, (EditX + CaretX + 1) * FCellW,
        (CaretRow + 1) * FCellH - 1));
    end;
  end;
end;

// ---------------------------------------------------------------------------
//  Просмотр (F3) - модель TFarViewer (FarViewer.pas), здесь клавиши и
//  отрисовка. Место - то же, что у редактора: другая панель, F5 - вся
//  ширина. Файл не читается целиком: годится и для больших файлов.
//
//  Клавиши (как в просмотре FAR): стрелки, PgUp / PgDn, Home / End (и
//  Ctrl+Home / End) - начало / конец, Left / Right (без переноса) - сдвиг,
//  Ctrl+Left / Right - на 20 колонок; F2 - перенос строк, F4 - hex / текст,
//  F8 - кодировка (ANSI, OEM, UTF-8, UTF-16); F7 - поиск, Shift+F7 -
//  дальше; Alt+F8 - к позиции (смещение или процент); F6 - редактор;
//  Ctrl+R - перечитать; Esc / F10 / F3 - закрыть.
// ---------------------------------------------------------------------------

function TFarView.DocOpen: Boolean;
begin
  Result := (FEditor <> nil) or (FViewer <> nil);
end;

function TFarView.ViewerActive: Boolean;
begin
  Result := (FViewer <> nil) and not FPanelsHidden and
    (FEditWide or (FActive = FEditPanel));
end;

function TFarView.ViewTextRows: Integer;
begin
  Result := DocHeight - 1;
  if Result < 1 then
    Result := 1;
end;

procedure TFarView.ViewCurrent;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor < 0) or
     (Panel.Cursor >= Panel.Count) then
    Exit;
  // Файл из архива - во временную папку и в просмотр
  if Panel.IsArchive then
  begin
    if Panel.FItems[Panel.Cursor].IsDir then
      Status(FarProduct + ': F3 в архиве - просмотр файла')
    else
      ArcOpenFile(1, False);
    Exit;
  end;
  if Panel.FItems[Panel.Cursor].IsUp then
  begin
    Status(FarProduct + ': F3 - просмотр файла или размер папки');
    Exit;
  end;
  if Panel.FItems[Panel.Cursor].IsDir then
  begin
    StartDirSize;
    Exit;
  end;
  OpenViewer(Panel.Path + Panel.FItems[Panel.Cursor].Name);
end;

procedure TFarView.OpenViewer(const AFileName: WideString);
var
  Viewer: TFarViewer;
  ErrorText: string;
  FromEditor: Boolean;
begin
  FromEditor := False;
  if FViewer <> nil then
  begin
    if FarSameName(FViewer.FileName, AFileName) then
    begin
      FActive := FEditPanel;
      Invalidate;
      Exit;
    end;
  end;
  // Редактор: изменённый не трогаем; нет - просмотр на его место
  if FEditor <> nil then
  begin
    if FEditor.Modified then
    begin
      FActive := FEditPanel;
      Status(FarProduct + ': в редакторе изменён ' +
        string(ExtractFileName(string(FEditor.FileName))) +
        ' - сначала запишите (F2) или закройте (Esc)');
      Invalidate;
      Exit;
    end;
    FromEditor := True;
  end;
  Viewer := TFarViewer.Create;
  if not Viewer.Open(AFileName, ErrorText) then
  begin
    Viewer.Free;
    Status(FarProduct + ': файл не открыть: ' + ErrorText);
    Exit;
  end;
  Viewer.TabSize := FEditTabSize;
  if FromEditor then
    FreeAndNil(FEditor)
  else if FViewer = nil then
  begin
    // Режим F4 основного редактора (одна панель) - снова обе панели
    if (FSingle >= 0) and Assigned(FOnShowPanels) then
      FOnShowPanels(Self);
    if FSingle >= 0 then
      FEditPanel := FSingle
    else
      FEditPanel := 1 - FActive;
    FEditWide := False;
  end;
  FreeAndNil(FViewer);
  FViewer := Viewer;
  FActive := FEditPanel;
  Status(FarProduct + ': просмотр - ' + string(AFileName) + ' (' +
    FarViewEncodingName(Viewer.Encoding) + '; F8 - кодировка, F4 - hex, ' +
    'Esc - закрыть)');
  Invalidate;
end;

procedure TFarView.CloseViewer;
begin
  if FViewer = nil then
    Exit;
  FreeAndNil(FViewer);
  FEditWide := False;
  if FSingle < 0 then
    FActive := 1 - FEditPanel;
  Status('');
  // Открыт из окна найденного (F3) - снова к нему
  if FFindSuspended and (FEditor = nil) then
  begin
    FFindSuspended := False;
    FFindOpen := True;
  end;
  Invalidate;
end;

procedure TFarView.ViewFindConfirm;
begin
  if Length(FDlgRows) < 2 then
    Exit;
  FViewFind := FDlgRows[0].Text;
  FViewFindCase := FDlgRows[1].Index = 1;
  DlgClose;
  // Новый поиск - от верха экрана
  ViewFindNext;
end;

// Поиск: после найденного в прошлый раз, если оно на экране или ниже;
// иначе - от верха экрана
procedure TFarView.ViewFindNext;
var
  ViewX, ViewW: Integer;
  FromPos: Int64;
begin
  if (FViewer = nil) or (FViewFind = '') then
    Exit;
  EditBounds(ViewX, ViewW);
  FromPos := FViewer.Top;
  if FViewer.FoundPos >= FViewer.Top then
    FromPos := FViewer.FoundPos + 1;
  if FViewer.FindNext(FViewFind, FViewFindCase, FromPos, ViewW,
     ViewTextRows) then
    Status(FarProduct + ': найдено - позиция ' + IntToStr(FViewer.FoundPos) +
      ' (Shift+F7 - дальше)')
  else
    Status(FarProduct + ': не найдено: ' + string(FViewFind));
  Invalidate;
end;

procedure TFarView.ViewGoto(const AText: WideString);
var
  ViewX, ViewW: Integer;
  Target: Int64;
begin
  if FViewer = nil then
    Exit;
  if not FarViewParsePos(string(AText), FViewer.Size, Target) then
  begin
    Status(FarProduct + ': позиция не понята: ' + string(AText) +
      ' (число, 0x1F00 или 50%)');
    Exit;
  end;
  EditBounds(ViewX, ViewW);
  FViewer.GoToPos(Target, ViewW);
  Invalidate;
end;

function TFarView.ViewKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  Viewer: TFarViewer;
  ViewX, ViewW, Rows: Integer;
  Plain: Boolean;
begin
  Result := True;
  Viewer := FViewer;
  EditBounds(ViewX, ViewW);
  Rows := ViewTextRows;
  Plain := not ACtrl and not AAlt;
  if (AKey >= VK_F1) and (AKey <= VK_F12) then
  begin
    if Plain and not AShift then
      case AKey of
        VK_F2:
          Viewer.Wrap := not Viewer.Wrap;
        VK_F3, VK_F10:
          begin
            CloseViewer;
            Exit;
          end;
        VK_F4:
          Viewer.Hex := not Viewer.Hex;
        VK_F5:
          begin
            FEditWide := not FEditWide;
            if FEditWide then
              FActive := FEditPanel;
          end;
        VK_F6:
          begin
            OpenEditor(Viewer.FileName);
            Exit;
          end;
        VK_F7:
          begin
            DlgOpen(fdViewFind, 'Search', ['Search in the file'], False,
              False, False, '', ['Find', 'Cancel']);
            DlgAddRow('Search for:', False, False, FViewFind, [], 0);
            DlgAddCheck('Case sensitive', FViewFindCase);
            FDlgRow := 0;
          end;
        VK_F8:
          begin
            Viewer.Encoding := Viewer.NextEncoding;
            Status(FarProduct + ': кодировка ' +
              FarViewEncodingName(Viewer.Encoding));
          end;
      else
        Status(FarProduct + ': в просмотре ' +
          KeyName(AKey, AShift, ACtrl, AAlt) + ' не используется');
      end
    else if Plain and AShift and (AKey = VK_F7) then
      ViewFindNext
    else if AAlt and not ACtrl and not AShift and (AKey = VK_F8) then
      DlgOpen(fdViewGoto, 'Go to', ['Position: offset (12345, 0x3039) ' +
        'or percent (50%)'], False, False, True, '', ['Go', 'Cancel'])
    else
      Status(FarProduct + ': в просмотре ' +
        KeyName(AKey, AShift, ACtrl, AAlt) + ' не используется');
    Invalidate;
    Exit;
  end;
  if AAlt then
  begin
    Result := False;
    Exit;
  end;
  if not ACtrl then
    case AKey of
      VK_UP:
        Viewer.LineUp(ViewW);
      VK_DOWN:
        Viewer.LineDown(ViewW, Rows);
      VK_PRIOR:
        Viewer.PageUp(ViewW, Rows);
      VK_NEXT:
        Viewer.PageDown(ViewW, Rows);
      VK_HOME:
        Viewer.GoHome;
      VK_END:
        Viewer.GoEnd(ViewW, Rows);
      VK_LEFT:
        if not Viewer.Wrap and not Viewer.Hex then
          Viewer.LeftCol := Viewer.LeftCol - 1;
      VK_RIGHT:
        if not Viewer.Wrap and not Viewer.Hex then
          Viewer.LeftCol := Viewer.LeftCol + 1;
      VK_ESCAPE:
        begin
          CloseViewer;
          Exit;
        end;
      VK_TAB:
        if not FEditWide and (FSingle < 0) then
          FActive := 1 - FEditPanel;
    else
      Result := False;
    end
  else
    case AKey of
      VK_HOME, VK_PRIOR:
        Viewer.GoHome;
      VK_END, VK_NEXT:
        Viewer.GoEnd(ViewW, Rows);
      VK_LEFT:
        if not Viewer.Wrap and not Viewer.Hex then
          Viewer.LeftCol := Viewer.LeftCol - 20;
      VK_RIGHT:
        if not Viewer.Wrap and not Viewer.Hex then
          Viewer.LeftCol := Viewer.LeftCol + 20;
      Ord('R'):
        begin
          Viewer.Reread;
          Status(FarProduct + ': перечитан, ' + IntToStr(Viewer.Size) +
            ' байт');
        end;
      VK_TAB:
        if not FEditWide and (FSingle < 0) then
          FActive := 1 - FEditPanel;
    else
      // Прочие Ctrl+клавиши в просмотре - ничего
      Result := True;
    end;
  Invalidate;
end;

function TFarView.ViewKeyLabel(AKeyIndex: Integer; AShift, ACtrl,
  AAlt: Boolean): string;
begin
  Result := '';
  if AAlt then
  begin
    if AKeyIndex = 7 then
      Result := 'Goto';
    Exit;
  end;
  if ACtrl then
    Exit;
  if AShift then
  begin
    if AKeyIndex = 6 then
      Result := 'Next';
    Exit;
  end;
  case AKeyIndex of
    0:
      Result := 'Help';
    1:
      if FViewer.Wrap then
        Result := 'Unwrap'
      else
        Result := 'Wrap';
    2, 9:
      Result := 'Quit';
    3:
      if FViewer.Hex then
        Result := 'Text'
      else
        Result := 'Hex';
    4:
      Result := 'Wide';
    5:
      Result := 'Edit';
    6:
      Result := 'Search';
    7:
      case FViewer.NextEncoding of
        fvAnsi: Result := 'ANSI';
        fvOem: Result := 'OEM';
        fvUtf8: Result := 'UTF-8';
      else
        Result := 'UTF-16';
      end;
  end;
end;

procedure TFarView.DrawViewer;
var
  ViewX, ViewW, PanelH, TextRows, RowIdx, Row, HlStart, HlLen: Integer;
  Shown: TFarViewRows;
  TextFg, PageBg, HlFg, HlBg: TColor;
  Title, RightText, LineText: WideString;
  Pct: Integer;
begin
  EditBounds(ViewX, ViewW);
  PanelH := DocHeight;
  if (ViewW < 4) or (PanelH < 2) then
    Exit;
  TextRows := PanelH - 1;
  Shown := FViewer.Rows(FViewer.Top, ViewW, TextRows);
  // Заголовок: имя файла; справа - процент (до конца экрана), кодировка,
  // режим
  if Length(Shown) > 0 then
    Pct := FViewer.Percent(Shown[High(Shown)].Stop)
  else
    Pct := 100;
  RightText := ' ' + IntToStr(Pct) + '%  ' +
    WideString(FarViewEncodingName(FViewer.Encoding));
  if FViewer.Hex then
    RightText := RightText + '  Hex'
  else if not FViewer.Wrap and (FViewer.LeftCol > 0) then
    RightText := RightText + '  Col ' + IntToStr(FViewer.LeftCol + 1);
  RightText := RightText + ' ';
  if Length(RightText) > ViewW - 8 then
    RightText := '';
  FillCells(ViewX, 0, ViewW, FPal[fpEditTitleBack]);
  Title := ' ' + FarFitPath(FViewer.FileName, ViewW - Length(RightText) - 2);
  PutText(ViewX, 0, ViewW - Length(RightText), Title, FPal[fpEditTitleText],
    FPal[fpEditTitleBack]);
  if RightText <> '' then
    PutText(ViewX + ViewW - Length(RightText), 0, Length(RightText),
      RightText, FPal[fpEditTitleText], FPal[fpEditTitleBack]);
  // Цвета: заданы для редактора в палитре - они, нет - цвета панели
  TextFg := FPal[fpPanelText];
  PageBg := FPal[fpPanelBack];
  if FPal[fpEditText] <> clNone then
    TextFg := FPal[fpEditText];
  if FPal[fpEditBack] <> clNone then
    PageBg := FPal[fpEditBack];
  HlFg := FPal[fpEditSelText];
  HlBg := FPal[fpEditSelBack];
  for RowIdx := 0 to TextRows - 1 do
  begin
    Row := RowIdx + 1;
    if RowIdx > High(Shown) then
    begin
      FillCells(ViewX, Row, ViewW, PageBg);
      Continue;
    end;
    LineText := Shown[RowIdx].Text;
    PutText(ViewX, Row, ViewW, LineText, TextFg, PageBg);
    HlStart := Shown[RowIdx].HlStart;
    HlLen := Shown[RowIdx].HlLen;
    if HlStart >= ViewW then
      HlLen := 0;
    if HlStart + HlLen > ViewW then
      HlLen := ViewW - HlStart;
    if HlLen > 0 then
      PutText(ViewX + HlStart, Row, HlLen, Copy(LineText, HlStart + 1, HlLen),
        HlFg, HlBg);
  end;
end;

// Закрытие unIDE: текст в редакторе FAR изменён - спросить (окном
// Windows: окна FAR может быть не видно). False - не закрывать
function TFarView.EditorCanClose: Boolean;
var
  Answer: Integer;
  Prompt: WideString;
  Lossy: Boolean;
  ErrorText: string;
  Encoding: TFarEditEncoding;
begin
  Result := True;
  if (FEditor = nil) or not FEditor.Modified then
    Exit;
  Prompt := 'Файл ' + FEditor.FileName + ' изменён в редакторе ' +
    WideString(FarProduct) + '.'#13#10'Записать изменения?';
  Answer := FarMessageBox(GetParentFormHandle, PWideChar(Prompt),
    PWideChar(WideString(FarProduct)), MB_YESNOCANCEL or MB_ICONQUESTION);
  if Answer = IDNO then
    Exit;
  if Answer <> IDYES then
  begin
    Result := False;
    Exit;
  end;
  Encoding := FEditor.Encoding;
  if not FEditor.SaveToFile(FEditor.FileName, Encoding, False, Lossy,
     ErrorText) and Lossy then
  begin
    Prompt := 'В кодировке Windows нет некоторых символов текста.'#13#10 +
      'Да - записать в UTF-8, Нет - заменить их на "?".';
    Answer := FarMessageBox(GetParentFormHandle, PWideChar(Prompt),
      PWideChar(WideString(FarProduct)), MB_YESNOCANCEL or MB_ICONQUESTION);
    if Answer = IDYES then
      FEditor.SaveToFile(FEditor.FileName, feUtf8, False, Lossy, ErrorText)
    else if Answer = IDNO then
      FEditor.SaveToFile(FEditor.FileName, Encoding, True, Lossy, ErrorText)
    else
    begin
      Result := False;
      Exit;
    end;
  end;
  if FEditor.Modified then
  begin
    Prompt := 'Файл не записан: ' + WideString(ErrorText);
    FarMessageBox(GetParentFormHandle, PWideChar(Prompt),
      PWideChar(WideString(FarProduct)), MB_OK or MB_ICONERROR);
    Result := False;
  end;
end;

// Окно верхнего уровня, в котором FAR (форма unIDE, главное окно uniFAR) -
// владелец окон Windows (сообщения, ход операции, ShellExecute)
function TFarView.GetParentFormHandle: HWND;
begin
  Result := FarGetAncestor(Handle, FarGaRoot);
  if Result = 0 then
    Result := Handle;
end;

procedure TFarView.SelectDrive(APanelIndex: Integer; ALetter: WideChar);
var
  Root, Target: WideString;
  DriveIndex: Integer;
  OldMode: UINT;
begin
  Root := WideString(ALetter) + ':\';
  DriveIndex := FarDriveIndex(Root);
  if DriveIndex < 0 then
    Exit;
  OldMode := FarSetErrorMode(FarSemFailCritical);
  try
    if not FarDirExists(Root) then
    begin
      Status(FarProduct + ': диск ' + Root + ' не готов');
      Exit;
    end;
    // Куда вести:
    //  - другая панель на этом диске - в её папку;
    //  - эта панель уже на этом диске - папка не меняется;
    //  - иначе - последняя папка на этом диске, нет её - корень.
    // Активная панель не меняется.
    Target := '';
    if FarDriveIndex(FPanels[1 - APanelIndex].Path) = DriveIndex then
      Target := FPanels[1 - APanelIndex].Path
    else if FarDriveIndex(FPanels[APanelIndex].Path) = DriveIndex then
      Target := FPanels[APanelIndex].Path
    else
      Target := FDriveLast[DriveIndex];
    if (Target = '') or not FarDirExists(Target) then
      Target := Root;
    ChangeDir(FPanels[APanelIndex], Target, '');
  finally
    FarSetErrorMode(OldMode);
  end;
end;

// ---------------------------------------------------------------------------
//  История папок (Alt+F12): общая для обеих панелей, до FarHistoryMax
// ---------------------------------------------------------------------------

function TFarView.HistoryFind(const APath: WideString): Integer;
begin
  Result := High(FHistory);
  while (Result >= 0) and not FarSameName(FHistory[Result], APath) do
    Dec(Result);
end;

procedure TFarView.HistoryDelete(AIndex: Integer);
var
  MoveIndex: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FHistory)) then
    Exit;
  for MoveIndex := AIndex to High(FHistory) - 1 do
  begin
    FHistory[MoveIndex] := FHistory[MoveIndex + 1];
    FHistoryLock[MoveIndex] := FHistoryLock[MoveIndex + 1];
  end;
  SetLength(FHistory, Length(FHistory) - 1);
  SetLength(FHistoryLock, Length(FHistory));
end;

procedure TFarView.HistoryClearUnlocked;
var
  HistoryIndex: Integer;
begin
  for HistoryIndex := High(FHistory) downto 0 do
    if not FHistoryLock[HistoryIndex] then
      HistoryDelete(HistoryIndex);
end;

// Папка уходит в конец списка (закрепление сохраняется). При переполнении
// вытесняются самые старые незакреплённые
procedure TFarView.HistoryAdd(const APath: WideString);
var
  HistoryIndex: Integer;
  WasLocked: Boolean;
begin
  if APath = '' then
    Exit;
  SetLength(FHistoryLock, Length(FHistory));
  WasLocked := False;
  HistoryIndex := HistoryFind(APath);
  while HistoryIndex >= 0 do
  begin
    WasLocked := WasLocked or FHistoryLock[HistoryIndex];
    HistoryDelete(HistoryIndex);
    HistoryIndex := HistoryFind(APath);
  end;
  SetLength(FHistory, Length(FHistory) + 1);
  SetLength(FHistoryLock, Length(FHistory));
  FHistory[High(FHistory)] := APath;
  FHistoryLock[High(FHistory)] := WasLocked;
  while Length(FHistory) > FarHistoryMax do
  begin
    HistoryIndex := 0;
    while (HistoryIndex < High(FHistory)) and FHistoryLock[HistoryIndex] do
      Inc(HistoryIndex);
    if HistoryIndex >= High(FHistory) then
      Break;
    HistoryDelete(HistoryIndex);
  end;
end;

// Меню истории: Enter - перейти, Ins - закрепить, Shift+Del - убрать
// папку, Del - очистить (закреплённые остаются)
procedure TFarView.ShowHistoryMenu(ACursor: Integer);
var
  Items: TFarMenuItems;
  HistoryIndex: Integer;
  ShownPath: WideString;
begin
  SetLength(FHistoryLock, Length(FHistory));
  if Length(FHistory) = 0 then
  begin
    Status(FarProduct + ': история папок пуста');
    Exit;
  end;
  SetLength(Items, Length(FHistory));
  for HistoryIndex := 0 to High(FHistory) do
  begin
    ShownPath := FHistory[HistoryIndex];
    ShownPath := FarStripSlash(ShownPath);
    Items[HistoryIndex].Text := FarEscapeAmp(ShownPath);
    Items[HistoryIndex].RightText := '';
    if FHistoryLock[HistoryIndex] then
      Items[HistoryIndex].Mark := FarCheckMark
    else
      Items[HistoryIndex].Mark := ' ';
    Items[HistoryIndex].Separator := False;
    Items[HistoryIndex].Data := FHistory[HistoryIndex];
    Items[HistoryIndex].Tag := HistoryIndex;
  end;
  if (ACursor < 0) or (ACursor > High(Items)) then
    ACursor := High(Items);
  MenuOpen(fmHistory, 'Folders history', Items, ACursor, FActive);
end;

// ---------------------------------------------------------------------------
//  Командная строка (над кейбаром) и вывод команд (под панелями)
// ---------------------------------------------------------------------------

function TFarView.CmdRow: Integer;
begin
  Result := FRows - KeyBarRows - 1;
end;

// Последняя строка вывода команд (и панелей): над командной строкой, а
// есть строка сообщений - над ней
function TFarView.OutBottom: Integer;
begin
  Result := CmdRow - 1;
  if FMessageLine then
    Dec(Result);
end;

procedure TFarView.SetMessageLine(AValue: Boolean);
begin
  if AValue = FMessageLine then
    Exit;
  FMessageLine := AValue;
  EnsureVisible(FPanels[0]);
  EnsureVisible(FPanels[1]);
  Invalidate;
end;

// Строка сообщений: цвета строки вывода команд
procedure TFarView.DrawMessageLine;
var
  Row: Integer;
  Shown: WideString;
begin
  Row := CmdRow - 1;
  if Row < 0 then
    Exit;
  FillCells(0, Row, FCols, FPal[fpCmdBack]);
  Shown := FMessageText;
  if Length(Shown) > FCols then
    Shown := Copy(Shown, 1, FCols - 3) + '...';
  PutText(0, Row, Length(Shown), Shown, FPal[fpOutText], FPal[fpCmdBack]);
end;

// Приглашение: путь активной панели и '>' (как у cmd.exe)
function TFarView.PromptText: WideString;
begin
  Result := ActivePanel.Path;
  Result := FarStripSlash(Result);
  Result := Result + {$IFDEF UNIX}'$'{$ELSE}'>'{$ENDIF};
end;

// Ширина приглашения на экране - как в DrawCmdLine
function TFarView.PromptClickAt(AX, AY: Integer): Boolean;
var
  Prompt: WideString;
  Col: Integer;
begin
  Result := False;
  if (CmdRow < 0) or (AY div FCellH <> CmdRow) then
    Exit;
  Prompt := PromptText;
  if Length(Prompt) > FCols * 2 div 3 then
    Prompt := FarFitPath(Prompt, FCols * 2 div 3);
  Col := AX div FCellW;
  // '>' в конце - не путь
  Result := (Col >= 0) and (Col < Length(Prompt) - 1);
end;

// Заголовок панели - в строке 0, по центру, как в DrawPanel
function TFarView.TitleClickAt(AX, AY: Integer;
  var APanelIndex: Integer): Boolean;
var
  Col, PanelX, PanelW, TitleLen, TitleX: Integer;
  Title: WideString;
begin
  Result := False;
  if FPanelsHidden or (AY div FCellH <> 0) then
    Exit;
  Col := AX div FCellW;
  if FSingle >= 0 then
    APanelIndex := FSingle
  else if Col < LeftPanelWidth then
    APanelIndex := 0
  else
    APanelIndex := 1;
  PanelBounds(APanelIndex, PanelX, PanelW);
  if PanelW <= 0 then
    Exit;
  Title := FarStripSlash(FPanels[APanelIndex].DisplayPath);
  Title := ' ' + FarFitPath(Title, PanelW - 6) + ' ';
  TitleLen := Length(Title);
  if TitleLen > PanelW then
    TitleLen := PanelW;
  TitleX := PanelX + (PanelW - TitleLen) div 2;
  Result := (Col >= TitleX) and (Col < TitleX + TitleLen);
end;

procedure TFarView.CmdSetText(const AText: WideString);
begin
  FCmdText := AText;
  FCmdPos := Length(FCmdText);
  Invalidate;
end;

procedure TFarView.CmdInsert(const AText: WideString);
var
  Clean: WideString;
  CharIndex: Integer;
begin
  // Переводы строк из буфера обмена - пробелами: строка одна
  Clean := AText;
  for CharIndex := 1 to Length(Clean) do
    if (Clean[CharIndex] = #13) or (Clean[CharIndex] = #10) or
       (Clean[CharIndex] = #9) then
      Clean[CharIndex] := ' ';
  if FCmdPos > Length(FCmdText) then
    FCmdPos := Length(FCmdText);
  Insert(Clean, FCmdText, FCmdPos + 1);
  Inc(FCmdPos, Length(Clean));
  FCmdHistPos := Length(FCmdHistory);
  Invalidate;
end;

procedure TFarView.CopyToClipboard(const AText: WideString);
begin
  if FarCopyToClipboard(Handle, AText) then
    Status('В буфере: ' + string(AText))
  else
    Status(FarProduct + ': буфер обмена занят - не скопировано');
end;

procedure TFarView.CopyPathToClipboard(const AText: WideString);
begin
  CopyToClipboard(AText);
  FPathCopyTick := GetTickCount;
  FPathCopyValid := True;
end;

function TFarView.PathCopyGuard(AKey: Word; AShift, ACtrl,
  AAlt: Boolean): Boolean;
var
  Elapsed: Cardinal;
  IsClipKey: Boolean;
begin
  Result := False;
  if not FPathCopyValid or AAlt or (FPathCopyPauseMs <= 0) then
    Exit;
  // Ctrl+Ins / Ctrl+C - копировать, Shift+Ins / Ctrl+V - вставить,
  // Ctrl+X / Shift+Del - вырезать (Ctrl+Shift+Ins - тоже)
  IsClipKey :=
    (ACtrl and ((AKey = VK_INSERT) or (AKey = Ord('C')) or
      (AKey = Ord('V')) or (AKey = Ord('X')))) or
    (AShift and not ACtrl and ((AKey = VK_INSERT) or (AKey = VK_DELETE)));
  if not IsClipKey then
    Exit;
  // Беззнаковая разность - верна и при переходе GetTickCount через 0
  {$IFOPT Q+}{$DEFINE FarGuardQ}{$Q-}{$ENDIF}
  {$IFOPT R+}{$DEFINE FarGuardR}{$R-}{$ENDIF}
  Elapsed := Cardinal(GetTickCount - FPathCopyTick);
  {$IFDEF FarGuardR}{$R+}{$UNDEF FarGuardR}{$ENDIF}
  {$IFDEF FarGuardQ}{$Q+}{$UNDEF FarGuardQ}{$ENDIF}
  if Elapsed >= Cardinal(FPathCopyPauseMs) then
  begin
    FPathCopyValid := False;
    Exit;
  end;
  Result := True;
  Status(FarProduct + ': путь только что скопирован - клавиша пропущена (' +
    IntToStr(FPathCopyPauseMs) + ' мс, F9 - Options - Panel settings)');
end;

function TFarView.CursorFullName: WideString;
var
  Panel: TFarPanel;
  BaseDir: WideString;
begin
  Result := '';
  Panel := ActivePanel;
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) then
    Exit;
  if Panel.FFtpMode = 2 then
  begin
    // 'ftp://user@host/dir/' + имя
    BaseDir := Panel.DisplayPath;
    if (BaseDir <> '') and (BaseDir[Length(BaseDir)] <> '/') then
      BaseDir := BaseDir + '/';
  end
  else if Panel.FFtpMode = 1 then
    BaseDir := ''
  else if Panel.IsArchive then
    BaseDir := Panel.DisplayPath + FarSep
  else
    BaseDir := Panel.Path;
  if Panel.FItems[Panel.Cursor].IsUp then
  begin
    Result := BaseDir;
    // 'D:\a\' -> 'D:\a' (корень диска 'D:\' - как есть)
    Result := FarStripSlash(Result);
  end
  else
    Result := BaseDir + Panel.FItems[Panel.Cursor].Name;
end;

// Клавиши командной строки. True - клавиша её (AHandled - забрать ли
// нажатие: False - пусть придёт символом WM_CHAR); False - не её, дальше
// панелям. Пока строка не пуста, Enter, Esc, Backspace, Del, Home и End -
// её: Del не удаляет файлы, Home / End двигают каретку, а не курсор панели
function TFarView.CmdKey(AKey: Word; AShift, ACtrl, AAlt: Boolean;
  var AHandled: Boolean): Boolean;
var
  Panel: TFarPanel;
  Insertion: WideString;
begin
  Result := True;
  AHandled := True;
  if AAlt then
  begin
    Result := False;
    Exit;
  end;
  if ACtrl then
  begin
    case AKey of
      Ord('O'):                       // спрятать / показать панели
        begin
          FPanelsHidden := not FPanelsHidden;
          FOutScroll := 0;
          Invalidate;
        end;
      Ord('E'), Ord('X'):             // история: старше / новее
        begin
          if Length(FCmdHistory) = 0 then
            Exit;
          if AKey = Ord('E') then
          begin
            if FCmdHistPos > 0 then
              Dec(FCmdHistPos);
          end
          else if FCmdHistPos < Length(FCmdHistory) then
            Inc(FCmdHistPos);
          if FCmdHistPos < Length(FCmdHistory) then
            CmdSetText(FCmdHistory[FCmdHistPos])
          else
            CmdSetText('');
        end;
      Ord('Y'):                       // очистить
        CmdSetText('');
      Ord('S'):                       // каретка влево
        begin
          if FCmdPos > 0 then
            Dec(FCmdPos);
          Invalidate;
        end;
      Ord('D'):                       // каретка вправо
        begin
          if FCmdPos < Length(FCmdText) then
            Inc(FCmdPos);
          Invalidate;
        end;
      VK_LEFT, VK_RIGHT:              // каретка на слово; строка пуста -
        if FCmdText = '' then         // ширина панелей (дальше, панелям)
          Result := False
        else
        begin
          if AKey = VK_LEFT then
          begin
            while (FCmdPos > 0) and (FCmdText[FCmdPos] = ' ') do
              Dec(FCmdPos);
            while (FCmdPos > 0) and (FCmdText[FCmdPos] <> ' ') do
              Dec(FCmdPos);
          end
          else
          begin
            while (FCmdPos < Length(FCmdText)) and
                  (FCmdText[FCmdPos + 1] <> ' ') do
              Inc(FCmdPos);
            while (FCmdPos < Length(FCmdText)) and
                  (FCmdText[FCmdPos + 1] = ' ') do
              Inc(FCmdPos);
          end;
          Invalidate;
        end;
      Ord('V'):                       // вставить
        if FarClipboardHasText then
          CmdInsert(FarClipboardText);
      VK_RETURN:                      // имя файла под курсором
        begin
          Panel := ActivePanel;
          if (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) then
            CmdInsert(FarQuoteName(Panel.FItems[Panel.Cursor].Name) + ' ');
        end;
      FarVkLeftBracket, FarVkRightBracket:  // путь левой / правой панели
        begin
          if AKey = FarVkLeftBracket then
            Insertion := FPanels[0].Path
          else
            Insertion := FPanels[1].Path;
          CmdInsert(FarQuoteName(Insertion) + ' ');
          CopyPathToClipboard(Insertion);
        end;
      Ord('F'):                       // полный путь файла под курсором
        begin
          Insertion := CursorFullName;
          if Insertion <> '' then
          begin
            CmdInsert(FarQuoteName(Insertion) + ' ');
            CopyPathToClipboard(Insertion);
          end;
        end;
      VK_INSERT:                      // имя файла под курсором - в буфер
        begin
          Panel := ActivePanel;
          if (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) and
             not Panel.FItems[Panel.Cursor].IsUp then
            CopyToClipboard(Panel.FItems[Panel.Cursor].Name)
          else
            Status(FarProduct + ': курсор на "..", имени для буфера нет');
        end;
      VK_CANCEL:                      // Ctrl+Break - прервать команду
        if FCmdProc <> nil then
        begin
          ProcFinish(True);
          OutLine('^C');
          Invalidate;
        end
        else if FArcProc <> nil then  // или 7z.exe (список архива)
        begin
          ArcFinish(True);
          Invalidate;
        end;
    else
      Result := False;
    end;
    Exit;
  end;

  // Без Ctrl и Alt
  case AKey of
    VK_RETURN:
      if FCmdText <> '' then
        CmdExecute
      else
        Result := False;
    VK_ESCAPE:
      if FCmdText <> '' then
        CmdSetText('')
      else
        Result := False;
    VK_BACK:
      if FCmdText <> '' then
      begin
        if FCmdPos > 0 then
        begin
          Delete(FCmdText, FCmdPos, 1);
          Dec(FCmdPos);
        end;
        Invalidate;
      end
      else
        Result := False;
    VK_DELETE:
      if FCmdText <> '' then
      begin
        if FCmdPos < Length(FCmdText) then
          Delete(FCmdText, FCmdPos + 1, 1);
        Invalidate;
      end
      else
        Result := False;
    VK_HOME, VK_END:                  // каретка в начало / конец строки;
      if (FCmdText <> '') and not AShift then  // пуста - панелям
      begin
        if AKey = VK_HOME then
          FCmdPos := 0
        else
          FCmdPos := Length(FCmdText);
        Invalidate;
      end
      else
        Result := False;
    VK_INSERT:
      if AShift then
      begin
        if FarClipboardHasText then
          CmdInsert(FarClipboardText);
      end
      else
        Result := False;
  else
    Result := False;
  end;
end;

procedure TFarView.CmdHistoryAdd(const ACommand: WideString);
var
  HistoryIndex, MoveIndex: Integer;
begin
  for HistoryIndex := High(FCmdHistory) downto 0 do
    if FCmdHistory[HistoryIndex] = ACommand then
    begin
      for MoveIndex := HistoryIndex to High(FCmdHistory) - 1 do
        FCmdHistory[MoveIndex] := FCmdHistory[MoveIndex + 1];
      SetLength(FCmdHistory, Length(FCmdHistory) - 1);
    end;
  SetLength(FCmdHistory, Length(FCmdHistory) + 1);
  FCmdHistory[High(FCmdHistory)] := ACommand;
  if Length(FCmdHistory) > FarCmdHistoryMax then
  begin
    for MoveIndex := 0 to FarCmdHistoryMax - 1 do
      FCmdHistory[MoveIndex] := FCmdHistory[MoveIndex + Length(FCmdHistory) -
        FarCmdHistoryMax];
    SetLength(FCmdHistory, FarCmdHistoryMax);
  end;
  FCmdHistPos := Length(FCmdHistory);
end;

// Enter: команда - в вывод (с приглашением) и в историю; своя (cd, X:,
// cls) - выполняется здесь, остальные - cmd.exe
procedure TFarView.CmdExecute;
var
  Command: WideString;
begin
  Command := FarTrimW(FCmdText);
  if Command = '' then
    Exit;
  if FCmdProc <> nil then
  begin
    // Строка занята (программа ещё работает): cd, X:, cls - здесь же,
    // остальное - в своём окне консоли
    CmdHistoryAdd(Command);
    CmdSetText('');
    FOutScroll := 0;
    OutLine(PromptText + Command);
    if CmdBuiltin(Command) then
    begin
      Invalidate;
      Exit;
    end;
{$IFDEF UNIX}
    Status(FarProduct + ': прежняя команда ещё выполняется (Ctrl+Break - ' +
      'прервать)');
    CmdSetText(Command);
{$ELSE}
    if CmdRunSeparate(Command) then
      Status(FarProduct + ': прежняя команда ещё выполняется - новая ' +
        'запущена в своём окне (Ctrl+Break - прервать прежнюю)');
{$ENDIF}
    Invalidate;
    Exit;
  end;
  CmdHistoryAdd(Command);
  CmdSetText('');
  FOutScroll := 0;
  OutLine(PromptText + Command);
  if not CmdBuiltin(Command) then
    CmdRun(Command);
  // Вывода не видно (панели во всё окно) - подсказка
  if not FPanelsHidden and (PanelHeight > OutBottom) then
    Status(FarProduct + ': вывод команды - Ctrl+O или Ctrl+Up');
  Invalidate;
end;

// Свои команды: смена папки и диска панели, очистка вывода. True -
// выполнена здесь
function TFarView.CmdBuiltin(const ACommand: WideString): Boolean;
var
  Lower, Arg, Target, ParentDir, ChildName: WideString;
  FullBuffer: array[0..MAX_PATH] of WideChar;
  FullLen: DWORD;
  Code: Integer;
begin
  Result := False;
  Lower := WideLowerCase(ACommand);

  // X: - диск
  if (Length(ACommand) = 2) and (ACommand[2] = ':') then
  begin
    Code := Ord(Lower[1]);
    if (Code >= Ord('a')) and (Code <= Ord('z')) then
    begin
      SelectDrive(FActive, WideChar(Code - 32));
      Result := True;
    end;
    Exit;
  end;

  if Lower = 'cls' then
  begin
    FOutLines := nil;
    FOutOpen := False;
    Result := True;
    Exit;
  end;

  // cd путь, cd.., cd\, chdir путь, cd /d путь
  Arg := '';
  if Copy(Lower, 1, 5) = 'chdir' then
  begin
    if (Length(Lower) > 5) and not ((Lower[6] = ' ') or (Lower[6] = '.') or
       (Lower[6] = '\') or (Lower[6] = '/')) then
      Exit;
    Arg := Copy(ACommand, 6, MaxInt);
  end
  else if Copy(Lower, 1, 2) = 'cd' then
  begin
    if (Length(Lower) > 2) and not ((Lower[3] = ' ') or (Lower[3] = '.') or
       (Lower[3] = '\') or (Lower[3] = '/')) then
      Exit;
    Arg := Copy(ACommand, 3, MaxInt);
  end
  else
    Exit;
  Result := True;
  Arg := FarTrimW(Arg);
  if WideLowerCase(Copy(Arg, 1, 3)) = '/d ' then
    Arg := FarTrimW(Copy(Arg, 4, MaxInt));
  if (Length(Arg) >= 2) and (Arg[1] = '"') and (Arg[Length(Arg)] = '"') then
    Arg := Copy(Arg, 2, Length(Arg) - 2);
  if Arg = '' then
  begin
    OutLine(Copy(PromptText, 1, Length(PromptText) - 1));
    Exit;
  end;
  Target := FarFullPath(ActivePanel.Path, Arg);
  // '..' и '.' в пути - полным путём Windows
  FullLen := FarGetFullPath(PWideChar(Target), MAX_PATH + 1, FullBuffer, nil);
  if (FullLen > 0) and (FullLen <= MAX_PATH) then
    Target := PWideChar(@FullBuffer[0]);
  if FarDirExists(Target) then
  begin
    ChangeDir(ActivePanel, Target, '');
    Exit;
  end;
  // Нет папки - папка на уровень выше (без последней папки пути)
  ParentDir := FarParentOf(FarWithSlash(Target), ChildName);
  if (ParentDir <> '') and FarDirExists(ParentDir) then
  begin
    OutLine('Папка ' + FarStripSlash(Target) + ' не существует - открыта ' +
      FarStripSlash(ParentDir));
    Status(FarProduct + ': папка ' + string(FarStripSlash(Target)) +
      ' не существует - открыта папка выше');
    ChangeDir(ActivePanel, ParentDir, '');
    Exit;
  end;
  // Нет и её - сообщение, команда - снова в строке ввода: поправить и
  // повторить
  OutLine('Папка ' + FarStripSlash(Target) + ' не существует');
  Status(FarProduct + ': папка ' + string(FarStripSlash(Target)) +
    ' не существует - поправьте путь и нажмите Enter');
  CmdSetText(FarTrimW(ACommand));
end;

// Внешняя команда: cmd.exe /C в папке активной панели, вывод (stdout и
// stderr) - в трубу, ввода нет (программа, ждущая ввода, получит конец
// файла). Окна консоли нет. Вывод читает ProcTick.
procedure TFarView.CmdRun(const ACommand: WideString);
var
  ComSpec: WideString;
  EnvBuffer: array[0..MAX_PATH] of WideChar;
  EnvLen: DWORD;
begin
{$IFDEF UNIX}
  // Linux: StartProcess запускает строку через /bin/sh -c
  ComSpec := '';
  EnvLen := 0;
  EnvBuffer[0] := #0;
  StartProcess(ACommand, ActivePanel.Path, False);
{$ELSE}
  EnvLen := FarGetEnvVar('ComSpec', EnvBuffer, MAX_PATH + 1);
  if (EnvLen > 0) and (EnvLen <= MAX_PATH) then
    ComSpec := PWideChar(@EnvBuffer[0])
  else
    ComSpec := 'cmd.exe';
  StartProcess(WideString('"') + ComSpec + WideString('" /C ') + ACommand,
    ActivePanel.Path, False);
{$ENDIF}
end;

// Команда в своём окне консоли (командная строка занята прежней):
// cmd.exe /K в папке активной панели - окно остаётся открытым после конца
// программы, вывод виден. False - не запустить (причина - в строке
// состояния)
function TFarView.CmdRunSeparate(const ACommand: WideString): Boolean;
var
  ComSpec, Params, WorkDir: WideString;
  EnvBuffer: array[0..MAX_PATH] of WideChar;
  EnvLen: DWORD;
  ResultCode: Integer;
begin
{$IFDEF UNIX}
  Result := False;
  EnvLen := 0;
  EnvBuffer[0] := #0;
  ComSpec := '';
  Params := ACommand;
  WorkDir := '';
  ResultCode := 0;
{$ELSE}
  EnvLen := FarGetEnvVar('ComSpec', EnvBuffer, MAX_PATH + 1);
  if (EnvLen > 0) and (EnvLen <= MAX_PATH) then
    ComSpec := PWideChar(@EnvBuffer[0])
  else
    ComSpec := 'cmd.exe';
  Params := WideString('/K ') + ACommand;
  WorkDir := ActivePanel.Path;
  ResultCode := Integer(FarShellExecute(GetParentFormHandle, nil,
    PWideChar(ComSpec), PWideChar(Params), PWideChar(WorkDir),
    SW_SHOWNORMAL));
  Result := ResultCode > 32;
  if not Result then
    Status(FarProduct + ': команду не запустить в своём окне: ' +
      SysErrorMessage(ResultCode));
{$ENDIF}
end;

// Процесс без окна консоли: stdout и stderr - в трубу, ввода нет (конец
// файла). ACapture - 7z.exe: процесс FArcProc, вывод в буфер FProcRaw
// (читает ArcTick, конец - ArcFinish); иначе - команда FCmdProc, вывод в
// окно вывода (OEM; читает ProcTick, конец - ProcFinish)
function TFarView.StartProcess(const ACommandLine, AWorkDir: WideString;
  ACapture: Boolean): Boolean;
var
  Proc: TProcRun;
begin
  Result := False;
  Proc := TProcRun.Create;
{$IFDEF UNIX}
  Proc.ShellCommandW := ACommandLine;
{$ELSE}
  Proc.CommandLineW := ACommandLine;
{$ENDIF}
  Proc.DirW := AWorkDir;
  Proc.Window := pwHidden;
  Proc.Console := pcNoWindow;
  Proc.CaptureOutput := True;
  // Вход - канал, закрытый сразу после запуска: конец файла
  Proc.PipeInput := True;
  // Список большого архива - мегабайты: канал побольше
  if ACapture then
    Proc.PipeSize := 1024 * 1024;
  if not Proc.Start then
  begin
    OutLine(FarProduct + ': ' + Proc.ErrorText);
    Proc.Free;
    Exit;
  end;
  Proc.CloseInput;
  if ACapture then
  begin
    // 7z.exe - свой процесс и свой таймер (ArcTick)
    FArcProc := Proc;
    FProcRaw := '';
    FArcTimer.Enabled := True;
  end
  else
  begin
    FCmdProc := Proc;
    FProcTail := '';
    FProcTimer.Enabled := True;
  end;
  Result := True;
end;

// Вывод процесса: что есть в трубе - прочитать (OEM -> Unicode); процесс
// закончился и труба пуста - закрыть
procedure TFarView.ProcTick(Sender: TObject);
var
  Chunk: string;
  WideBuffer: array of WideChar;
  ReadCount, WideLen, MaxBytes: Integer;
  {$IFDEF UNIX}TailPos: Integer;{$ENDIF}
  Text: WideString;
  Changed, Closed: Boolean;
begin
  if FCmdProc = nil then
  begin
    FProcTimer.Enabled := False;
    Exit;
  end;
  Changed := False;
  // В окно вывода - не больше 128 КБ за раз: окно не замирает
  MaxBytes := 128 * 1024;
  Chunk := '';
  ReadCount := FCmdProc.Read(Chunk, MaxBytes);
  // -1 - программа закрыла свой конец канала и всё прочитано
  Closed := ReadCount < 0;
  if ReadCount > 0 then
  begin
{$IFDEF UNIX}
    // UTF-8: неполный символ в конце - до следующего куска
    Chunk := FProcTail + Chunk;
    FProcTail := '';
    TailPos := Length(Chunk);
    while (TailPos > 0) and (Length(Chunk) - TailPos < 4) and
          (Ord(Chunk[TailPos]) and $C0 = $80) do
      Dec(TailPos);
    if (TailPos > 0) and (Ord(Chunk[TailPos]) >= $C0) then
    begin
      if ((Ord(Chunk[TailPos]) >= $F0) and (Length(Chunk) - TailPos < 3)) or
         ((Ord(Chunk[TailPos]) >= $E0) and (Length(Chunk) - TailPos < 2)) or
         (Length(Chunk) - TailPos < 1) then
      begin
        FProcTail := Copy(Chunk, TailPos, MaxInt);
        SetLength(Chunk, TailPos - 1);
      end;
    end;
    ReadCount := Length(Chunk);
    SetLength(WideBuffer, ReadCount + 1);
    WideLen := 0;
    if ReadCount > 0 then
      WideLen := FarMultiToWide(CP_UTF8, 0, PAnsiChar(Chunk), ReadCount,
        @WideBuffer[0], ReadCount);
{$ELSE}
    SetLength(WideBuffer, ReadCount + 1);
    WideLen := FarMultiToWide(FarCpOem, 0, PAnsiChar(Chunk), ReadCount,
      @WideBuffer[0], ReadCount);
{$ENDIF}
    if WideLen > 0 then
    begin
      SetLength(Text, WideLen);
      Move(WideBuffer[0], Text[1], WideLen * SizeOf(WideChar));
      OutAppend(Text);
      Changed := True;
    end;
  end;
  // Программа вышла и канал пуст - конец
  if (Closed or (ReadCount = 0)) and FCmdProc.WaitFor(0) and
     (FCmdProc.Available = 0) then
  begin
    ProcFinish(False);
    Changed := True;
  end;
  if Changed then
    Invalidate;
end;

// Вывод 7z.exe: всё, что есть в трубе, - в буфер FProcRaw (список архива
// бывает большим), ход - в окно хода; 7z.exe закончил и труба пуста -
// ArcFinish
procedure TFarView.ArcTick(Sender: TObject);
var
  Chunk: string;
  ReadCount: Integer;
  Closed: Boolean;
begin
  if FArcProc = nil then
  begin
    FArcTimer.Enabled := False;
    Exit;
  end;
  Chunk := '';
  ReadCount := FArcProc.Read(Chunk, 32 * 1024 * 1024);
  // -1 - программа закрыла свой конец канала и всё прочитано
  Closed := ReadCount < 0;
  if ReadCount > 0 then
  begin
    FProcRaw := FProcRaw + Chunk;
    if FArcAction in [aaAdd, aaExtract, aaOpenFile, aaPut, aaDelete,
       aaRename] then
      ArcAddProgress;
  end;
  // Esc в окне хода распаковки / упаковки - прервать 7z.exe
  if (FArcProgress <> nil) and FArcProgress.Active and
     FArcProgress.Cancelled then
  begin
    ArcFinish(True);
    Invalidate;
    Exit;
  end;
  if (Closed or (ReadCount = 0)) and FArcProc.WaitFor(0) and
     (FArcProc.Available = 0) then
  begin
    ArcFinish(False);
    Invalidate;
  end;
end;

// Конец команды (AKill - прервать): закрыть процесс и трубу; ненулевой
// код выхода - в строку состояния
procedure TFarView.ProcFinish(AKill: Boolean);
var
  ProcExitCode: DWORD;
begin
  FProcTimer.Enabled := False;
  if FCmdProc <> nil then
  begin
    if AKill then
      FCmdProc.Terminate(1)
    else if FCmdProc.WaitFor(0) and (FCmdProc.ExitCode > 0) then
    begin
      ProcExitCode := DWORD(FCmdProc.ExitCode);
      Status(FarProduct + ': команда завершилась с кодом ' +
        IntToStr(ProcExitCode));
    end;
    FreeAndNil(FCmdProc);
  end;
  FOutOpen := False;
end;

// Конец 7z.exe (AKill - прервать): закрыть процесс, дальше - по работе с
// архивом (ArcDone)
procedure TFarView.ArcFinish(AKill: Boolean);
var
  ProcExitCode: DWORD;
begin
  FArcTimer.Enabled := False;
  // Окно хода - закрыть до переноса файлов на место (у того своё окно)
  if FArcProgress <> nil then
    FArcProgress.Stop;
  ProcExitCode := 0;
  if FArcProc <> nil then
  begin
    if AKill then
      FArcProc.Terminate(1)
    else if FArcProc.WaitFor(0) and (FArcProc.ExitCode > 0) then
      ProcExitCode := DWORD(FArcProc.ExitCode);
    FreeAndNil(FArcProc);
  end;
  if FArcAction <> aaNone then
  begin
    if AKill then
    begin
      ArcCleanupTemp;
      ArcCleanupStage;
      // Упаковку в новый архив прервали - недописанный архив удалить
      if (FArcAction = aaAdd) and not FArcJobExists then
        FarDeleteFile(PWideChar(FArcJobFile));
      FArcAction := aaNone;
      Status(FarProduct + ': работа с архивом прервана');
    end
    else
      ArcDone(ProcExitCode);
  end;
end;

// Текст вывода: переводы строк - новые строки, табуляция - пробелами до
// 8, прочие управляющие символы пропускаются
procedure TFarView.OutAppend(const AText: WideString);
var
  CharIndex, DropCount, MoveIndex: Integer;
  Current: WideString;
  Ch: WideChar;
begin
  if FOutOpen and (Length(FOutLines) > 0) then
    Current := FOutLines[High(FOutLines)]
  else
    Current := '';
  for CharIndex := 1 to Length(AText) do
  begin
    Ch := AText[CharIndex];
    if Ch = #10 then
    begin
      if FOutOpen and (Length(FOutLines) > 0) then
        FOutLines[High(FOutLines)] := Current
      else
      begin
        SetLength(FOutLines, Length(FOutLines) + 1);
        FOutLines[High(FOutLines)] := Current;
      end;
      FOutOpen := False;
      Current := '';
      Continue;
    end;
    if Ch = #13 then
      Continue;
    if not FOutOpen then
    begin
      SetLength(FOutLines, Length(FOutLines) + 1);
      FOutOpen := True;
      Current := '';
    end;
    if Ch = #9 then
      repeat
        Current := Current + ' ';
      until Length(Current) mod 8 = 0
    else if Ord(Ch) >= 32 then
      Current := Current + Ch;
  end;
  if FOutOpen and (Length(FOutLines) > 0) then
    FOutLines[High(FOutLines)] := Current;
  // Старые строки - прочь
  if Length(FOutLines) > FarOutMaxLines then
  begin
    DropCount := Length(FOutLines) - FarOutMaxLines + FarOutMaxLines div 4;
    for MoveIndex := 0 to Length(FOutLines) - DropCount - 1 do
      FOutLines[MoveIndex] := FOutLines[MoveIndex + DropCount];
    SetLength(FOutLines, Length(FOutLines) - DropCount);
  end;
end;

// Целая строка вывода (приглашение с командой, сообщение)
procedure TFarView.OutLine(const AText: WideString);
begin
  FOutOpen := False;
  OutAppend(AText + #10);
end;

// Вывод в строках ATopRow..ABottomRow: последние строки внизу (как в
// консоли), длинные переносятся, FOutScroll - сдвиг вверх
procedure TFarView.DrawOutput(ATopRow, ABottomRow: Integer);
var
  Rows, Need, LineIndex, ChunkCount, ChunkIndex, RowIndex, VisIndex: Integer;
  Visual: TFarNames;
  VisCount: Integer;
  Line: WideString;
begin
  Rows := ABottomRow - ATopRow + 1;
  if (Rows <= 0) or (FCols <= 0) then
    Exit;
  for RowIndex := ATopRow to ABottomRow do
    FillCells(0, RowIndex, FCols, FPal[fpCmdBack]);
  Need := Rows + FOutScroll;
  SetLength(Visual, Need);
  VisCount := 0;
  // Экранные строки с конца: Visual[0] - самая нижняя
  LineIndex := High(FOutLines);
  while (LineIndex >= 0) and (VisCount < Need) do
  begin
    Line := FOutLines[LineIndex];
    ChunkCount := (Length(Line) + FCols - 1) div FCols;
    if ChunkCount < 1 then
      ChunkCount := 1;
    ChunkIndex := ChunkCount - 1;
    while (ChunkIndex >= 0) and (VisCount < Need) do
    begin
      Visual[VisCount] := Copy(Line, ChunkIndex * FCols + 1, FCols);
      Inc(VisCount);
      Dec(ChunkIndex);
    end;
    Dec(LineIndex);
  end;
  // Прокрутили дальше начала - к началу
  if (LineIndex < 0) and (FOutScroll > VisCount - Rows) then
  begin
    FOutScroll := VisCount - Rows;
    if FOutScroll < 0 then
      FOutScroll := 0;
  end;
  for RowIndex := 0 to Rows - 1 do
  begin
    VisIndex := FOutScroll + RowIndex;
    if VisIndex >= VisCount then
      Break;
    PutText(0, ABottomRow - RowIndex, FCols, Visual[VisIndex], FPal[fpOutText],
      FPal[fpCmdBack]);
  end;
end;

// Командная строка: приглашение и текст, каретка - подчёркиванием (когда
// у окна фокус и нет диалога и меню)
procedure TFarView.DrawCmdLine;
var
  Row, PromptW, TextW, ScrollPos, CaretCol: Integer;
  Prompt, Shown: WideString;
begin
  Row := CmdRow;
  if Row < 0 then
    Exit;
  FillCells(0, Row, FCols, FPal[fpCmdBack]);
  Prompt := PromptText;
  // Длинный путь - его конец, на текст остаётся не меньше трети строки
  if Length(Prompt) > FCols * 2 div 3 then
    Prompt := FarFitPath(Prompt, FCols * 2 div 3);
  PromptW := Length(Prompt);
  TextW := FCols - PromptW - 1;
  if TextW < 1 then
    Exit;
  ScrollPos := 0;
  if FCmdPos > TextW then
    ScrollPos := FCmdPos - TextW;
  Shown := Copy(FCmdText, ScrollPos + 1, TextW);
  PutText(0, Row, PromptW, Prompt, FPal[fpCmdPrompt],
    FPal[fpCmdBack]);
  PutText(PromptW, Row, Length(Shown), Shown, FPal[fpCmdText],
    FPal[fpCmdBack]);
  if Focused and FCaretOn and (FDlgKind = fdNone) and
     (FMenuKind = fmNone) then
  begin
    CaretCol := PromptW + FCmdPos - ScrollPos;
    FBuffer.Canvas.Brush.Style := bsSolid;
    FBuffer.Canvas.Brush.Color := FPal[fpCmdPrompt];
    FBuffer.Canvas.FillRect(Rect(CaretCol * FCellW, (Row + 1) * FCellH - 3,
      (CaretCol + 1) * FCellW, (Row + 1) * FCellH - 1));
  end;
end;

// ---------------------------------------------------------------------------
//  Архивы: 7z.exe (7-Zip) из папки tools\7zip рядом с exe unIDE.
//  Список - 7z l -slt -sccUTF-8 (в буфер, разбор - FarParseSlt);
//  распаковка - 7z x во временную папку и перенос на место (7z x кладёт
//  файлы с полным путём из архива). Всё - асинхронно, через StartProcess /
//  ProcTick / ProcFinish -> ArcDone.
// ---------------------------------------------------------------------------

// Подстрока в WideString (точно, с учётом регистра); 0 - нет
function FarPosText(const ASub, AText: WideString): Integer;
var
  StartIndex, SubIndex: Integer;
begin
  Result := 0;
  if (ASub = '') or (Length(ASub) > Length(AText)) then
    Exit;
  for StartIndex := 1 to Length(AText) - Length(ASub) + 1 do
  begin
    SubIndex := 1;
    while (SubIndex <= Length(ASub)) and
          (AText[StartIndex + SubIndex - 1] = ASub[SubIndex]) do
      Inc(SubIndex);
    if SubIndex > Length(ASub) then
    begin
      Result := StartIndex;
      Exit;
    end;
  end;
end;

// 'ГГГГ-ММ-ДД ЧЧ:ММ:СС[.ддддддд]' (местное время, как печатает 7z) -> UTC
function FarParseArcTime(const AText: WideString; var ATime: TFileTime): Boolean;
var
  SysTime: Windows.TSystemTime;
  LocalTime: TFileTime;
  Text: string;
begin
  Result := False;
  FillChar(ATime, SizeOf(ATime), 0);
  Text := Trim(string(AText));
  if Length(Text) < 19 then
    Exit;
  FillChar(SysTime, SizeOf(SysTime), 0);
  SysTime.wYear := StrToIntDef(Copy(Text, 1, 4), 0);
  SysTime.wMonth := StrToIntDef(Copy(Text, 6, 2), 0);
  SysTime.wDay := StrToIntDef(Copy(Text, 9, 2), 0);
  SysTime.wHour := StrToIntDef(Copy(Text, 12, 2), 0);
  SysTime.wMinute := StrToIntDef(Copy(Text, 15, 2), 0);
  SysTime.wSecond := StrToIntDef(Copy(Text, 18, 2), 0);
  if (SysTime.wYear < 1601) or (SysTime.wMonth < 1) or (SysTime.wDay < 1) then
    Exit;
  if not SystemTimeToFileTime(SysTime, LocalTime) then
    Exit;
  Result := LocalFileTimeToFileTime(LocalTime, ATime);
end;

// Разбор 7z l -slt: после строки '----------' - записи, по строке
// 'Ключ = значение', записи разделены пустой строкой. False - списка нет
// (не архив, ошибка)
function FarParseSlt(const AText: WideString;
  var AEntries: TFarArcEntries): Boolean;
var
  LineStart, LineEnd, EqPos, Count: Integer;
  Line, Key, Value: WideString;
  InList, HasPath, HasFolder: Boolean;
  Current: TFarArcEntry;
  CharIndex: Integer;

  procedure Flush;
  begin
    if HasPath and (Current.Path <> '') then
    begin
      if Count >= Length(AEntries) then
        SetLength(AEntries, Length(AEntries) * 2 + 64);
      AEntries[Count] := Current;
      Inc(Count);
    end;
    HasPath := False;
    HasFolder := False;
    Current.Path := '';
    Current.IsDir := False;
    Current.Size := 0;
    FillChar(Current.Time, SizeOf(Current.Time), 0);
  end;

begin
  SetLength(AEntries, 0);
  Count := 0;
  InList := False;
  HasPath := False;
  HasFolder := False;
  Current.Path := '';
  Current.IsDir := False;
  Current.Size := 0;
  FillChar(Current.Time, SizeOf(Current.Time), 0);
  LineStart := 1;
  while LineStart <= Length(AText) do
  begin
    LineEnd := LineStart;
    while (LineEnd <= Length(AText)) and (AText[LineEnd] <> #10) do
      Inc(LineEnd);
    Line := Copy(AText, LineStart, LineEnd - LineStart);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      SetLength(Line, Length(Line) - 1);
    LineStart := LineEnd + 1;

    if not InList then
    begin
      if Line = '----------' then
        InList := True;
      Continue;
    end;
    if Line = '' then
    begin
      Flush;
      Continue;
    end;
    EqPos := FarPosText(' = ', Line);
    if EqPos = 0 then
    begin
      // 'Ключ =' без значения
      if (Length(Line) >= 2) and (Copy(Line, Length(Line) - 1, 2) = ' =') then
      begin
        Key := Copy(Line, 1, Length(Line) - 2);
        Value := '';
      end
      else
        Continue;
    end
    else
    begin
      Key := Copy(Line, 1, EqPos - 1);
      Value := Copy(Line, EqPos + 3, MaxInt);
    end;
    if Key = 'Path' then
    begin
      Flush;
      for CharIndex := 1 to Length(Value) do
        if Value[CharIndex] = '/' then
          Value[CharIndex] := '\';
      while (Value <> '') and (Value[Length(Value)] = '\') do
        SetLength(Value, Length(Value) - 1);
      Current.Path := Value;
      HasPath := True;
    end
    else if Key = 'Folder' then
    begin
      Current.IsDir := Value = '+';
      HasFolder := True;
    end
    else if Key = 'Size' then
      Current.Size := StrToInt64Def(string(Value), 0)
    else if Key = 'Modified' then
      FarParseArcTime(Value, Current.Time)
    else if (Key = 'Attributes') and not HasFolder and (Value <> '') and
            (Value[1] = 'D') then
      Current.IsDir := True;
  end;
  Flush;
  SetLength(AEntries, Count);
  Result := InList;
end;

// 7z.exe своего 7-Zip unIDE (SzSetup: tools\7zip у exe или в профиле);
// нет - ''
function TFarView.SevenZipPath: WideString;
{$IFDEF UNIX}
var
  ToolName: string;
  FoundPath: string;
{$ENDIF}
begin
{$IFDEF UNIX}
  // Linux: свой 7zz в tools/7zip у программы (папка поставки) или в
  // ~/.local/share/unIDE/tools/7zip; иначе 7zz (7-Zip), 7z / 7za (p7zip)
  // из PATH
  Result := SzLocalExe;
  if Result <> '' then
    Exit;
  for ToolName in ['7zz', '7z', '7za'] do
  begin
    FoundPath := ExeSearch(ToolName, GetEnvironmentVariable('PATH'));
    if FoundPath <> '' then
    begin
      Result := WideString(UTF8Decode(FoundPath));
      Exit;
    end;
  end;
{$ELSE}
  Result := SzLocalExe;
{$ENDIF}
end;

function TFarView.IsArchiveName(const AName: WideString): Boolean;
var
  Ext: WideString;
begin
  Ext := WideLowerCase(FarNameExt(AName));
  Result := (Ext <> '') and
            (FarPosText(' ' + Ext + ' ', WideString(FarArcExts)) > 0);
end;

// Операция, которой в архиве пока нет: сообщение, True
function TFarView.ArcBlocked: Boolean;
begin
  Result := ActivePanel.IsArchive;
  if Result then
    Status(FarProduct + ': в архиве этого нет (есть Enter, F3, F4, F5, F6, ' +
      'F7, F8, Shift+F6)');
end;

// Открыть архив AFile в панели APanelIndex (ANested - внутри текущего
// архива этой панели). Сначала - список (асинхронно), панель меняется в
// ArcApplyList
procedure TFarView.OpenArchive(APanelIndex: Integer; const AFile,
  ATitle: WideString; ANested: Boolean; const APassword: WideString);
begin
  // 7z.exe уже работает (другой архив) - подождать. Команда командной
  // строки (FCmdProc) не мешает: у 7z.exe свой процесс
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - подождите');
    Exit;
  end;
  FArcAction := aaList;
  FArcJobReread := False;
  FArcJobPanel := APanelIndex;
  FArcJobFile := AFile;
  FArcJobTitle := ATitle;
  FArcJobNested := ANested;
  FArcJobStart := FPanels[APanelIndex].DisplayPath;
  FArcJobPassword := APassword;
  FArcJobTemp := '';
  ArcRun;
end;

// Запуск 7z.exe для FArcAction (повтор с паролем - тоже сюда)
procedure TFarView.ArcRun;
var
  SevenZip, Command, ListFile, WorkDir: WideString;
  ListText: UTF8String;
  ListHandle: THandle;
  NameIndex: Integer;
  Written: DWORD;
  ListOk: Boolean;
begin
  SevenZip := SevenZipPath;
  if SevenZip = '' then
  begin
{$IFDEF UNIX}
    // Linux: 7-Zip ставится пакетом системы
    Status(FarProduct + ': нет 7-Zip (7zz, 7z) - установите пакет 7zip ' +
      '(sudo apt install 7zip) или p7zip-full');
    FArcAction := aaNone;
{$ELSE}
    // Нет 7-Zip - предложить скачать; работа с архивом (FArcAction и
    // остальное) ждёт и продолжится после установки
    SzOffer;
{$ENDIF}
    Exit;
  end;
  Command := FarArg(SevenZip);
  if FArcAction = aaList then
  begin
    Command := Command + ' l -slt -sccUTF-8';
    if FArcJobPassword <> '' then
      Command := Command + ' ' + FarArg('-p' + FArcJobPassword);
    Command := Command + ' ' + FarArg(FArcJobFile);
    Status(FarProduct + ': открываю архив...');
  end
  else
  begin
    // Распаковка: что - списком в файле (UTF-8), куда - во временную папку
    ListFile := FArcJobTemp + '~unide_list.txt';
    if not FarForceDirs(FArcJobTemp) then
    begin
      Status(FarProduct + ': временную папку не создать: ' +
        SysErrorMessage(GetLastError));
      FArcAction := aaNone;
      Exit;
    end;
    ListText := '';
    for NameIndex := 0 to High(FArcJobNames) do
    begin
      if FArcJobPrefix <> '' then
        ListText := ListText + UTF8Encode(FarArcToDisk(FArcJobPrefix + '\' +
          FArcJobNames[NameIndex])) + #13#10
      else
        ListText := ListText + UTF8Encode(FarArcToDisk(
          FArcJobNames[NameIndex])) + #13#10;
    end;
    // Файл списка - W-функцией: в пути могут быть символы вне cp1251
    ListOk := False;
    ListHandle := FarCreateFile(PWideChar(ListFile), GENERIC_WRITE, 0, nil,
      CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
    if ListHandle <> INVALID_HANDLE_VALUE then
    begin
      Written := 0;
      ListOk := (ListText = '') or
        (WriteFile(ListHandle, ListText[1], Length(ListText), Written, nil) and
         (Integer(Written) = Length(ListText)));
      CloseHandle(ListHandle);
    end;
    if not ListOk then
    begin
      Status(FarProduct + ': список для 7-Zip не записать');
      ArcCleanupTemp;
      FArcAction := aaNone;
      Exit;
    end;
    if FArcAction = aaAdd then
    begin
      // Упаковка: имена из списка - относительно папки панели (рабочая
      // папка процесса); папки - со всем содержимым. -bsp1 - ход (проценты)
      Command := Command + ' a -t' + FarArcAddTypes[FArcJobFormat] +
        ' -mx=' + IntToStr(FArcJobLevel) +
        ' -sccUTF-8 -scsUTF-8 -bso0 -bsp1';
      if FArcJobPassword <> '' then
      begin
        Command := Command + ' ' + FarArg('-p' + FArcJobPassword);
        // 7z - шифровать и имена файлов; ZIP - AES-256 (не ZipCrypto)
        if FArcJobFormat = 1 then
          Command := Command + ' -mhe=on'
        else
          Command := Command + ' -mem=AES256';
      end;
      Command := Command + ' ' + FarArg(FArcJobFile) + ' ' +
        FarArg('@' + ListFile);
      Status(FarProduct + ': упаковка... (Ctrl+Break - прервать)');
    end
    else if FArcAction in [aaPut, aaDelete, aaRename] then
    begin
      // Изменение открытого архива: формат и сжатие - как у архива (7-Zip
      // берёт их из него). a - имена в списке от рабочей папки (с путём в
      // архиве), d - пути в архиве (-r- - только эти пути, папка - со
      // всем содержимым), rn - старый и новый путь
      case FArcAction of
        aaPut:
          Command := Command + ' a';
        aaDelete:
          Command := Command + ' d -r-';
      else
        Command := Command + ' rn';
      end;
      Command := Command + ' -sccUTF-8 -scsUTF-8 -bso0 -bsp1';
      if FArcJobPassword <> '' then
      begin
        Command := Command + ' ' + FarArg('-p' + FArcJobPassword);
        // Новые файлы - тоже с паролем: 7z - и имена, ZIP - AES-256
        if FArcAction = aaPut then
        begin
          if WideLowerCase(FarNameExt(FArcJobFile)) = '7z' then
            Command := Command + ' -mhe=on'
          else if WideLowerCase(FarNameExt(FArcJobFile)) = 'zip' then
            Command := Command + ' -mem=AES256';
        end;
      end;
      Command := Command + ' ' + FarArg(FArcJobFile);
      if FArcAction = aaRename then
        Command := Command + ' ' + FarArg(FarArcToDisk(FArcJobNames[0])) +
          ' ' + FarArg(FarArcToDisk(FArcJobNewName))
      else
        Command := Command + ' ' + FarArg('@' + ListFile);
      case FArcAction of
        aaPut:
          Status(FarProduct + ': добавление в архив... (Ctrl+Break - ' +
            'прервать)');
        aaDelete:
          Status(FarProduct + ': удаление из архива...');
      else
        Status(FarProduct + ': переименование в архиве...');
      end;
    end
    else
    begin
      // -bsp1 - ход (проценты и имя файла) - в окно хода
      Command := Command + ' x -y -sccUTF-8 -scsUTF-8 -bso0 -bsp1';
      // Без пароля -p не ставим: '-p' без значения - вопрос пароля
      if FArcJobPassword <> '' then
        Command := Command + ' ' + FarArg('-p' + FArcJobPassword);
      Command := Command + ' ' +
        FarArg('-o' + Copy(FArcJobTemp, 1, Length(FArcJobTemp) - 1)) + ' ' +
        FarArg(FArcJobFile) + ' ' + FarArg('@' + ListFile);
      Status(FarProduct + ': распаковка...');
    end;
  end;
  // Рабочая папка: aaPut - откуда имена списка, иначе - папка панели
  if (FArcAction = aaPut) and (FArcJobWorkDir <> '') then
    WorkDir := FArcJobWorkDir
  else
    WorkDir := FPanels[FArcJobPanel].Path;
  if not StartProcess(Command, WorkDir, True) then
  begin
    ArcCleanupTemp;
    ArcCleanupStage;
    FArcAction := aaNone;
  end
  else if FArcAction in [aaExtract, aaOpenFile, aaAdd, aaPut, aaDelete,
    aaRename] then
    ArcProgressStart;
end;

// Окно хода распаковки / упаковки (своё, DrawOpProgress); Esc в нём - как
// Ctrl+Break (ArcTick)
procedure TFarView.ArcProgressStart;
var
  ParentWnd: HWND;
  Title, Line1: WideString;
begin
  if FArcProgress = nil then
    FArcProgress := TFarProgress.Create;
  ParentWnd := GetParentFormHandle;
  case FArcAction of
    aaAdd, aaPut:
      begin
        Title := FarProduct + ' - упаковка';
        Line1 := 'В архив ' + FArcJobFile;
      end;
    aaDelete:
      begin
        Title := FarProduct + ' - удаление из архива';
        Line1 := 'Архив ' + FArcJobFile;
      end;
    aaRename:
      begin
        Title := FarProduct + ' - переименование в архиве';
        Line1 := 'Архив ' + FArcJobFile;
      end;
  else
    begin
      Title := FarProduct + ' - распаковка';
      Line1 := 'Из архива ' + FArcJobFile;
    end;
  end;
  FArcAddPercent := -1;
  FArcProgress.OnChange := ProgressChanged;
  FArcProgress.Start(ParentWnd, Title, Line1);
end;

// Сообщение об ошибке 7-Zip: первая строка с ERROR / Error / Wrong
procedure TFarView.ArcError(const AOutput: WideString);
var
  LineStart, LineEnd: Integer;
  Line, Found: WideString;
begin
  Found := '';
  LineStart := 1;
  while (LineStart <= Length(AOutput)) and (Found = '') do
  begin
    LineEnd := LineStart;
    while (LineEnd <= Length(AOutput)) and (AOutput[LineEnd] <> #10) do
      Inc(LineEnd);
    Line := FarTrimW(Copy(AOutput, LineStart, LineEnd - LineStart));
    LineStart := LineEnd + 1;
    if (FarPosText('ERROR', Line) > 0) or (FarPosText('Error', Line) > 0) or
       (FarPosText('Is not archive', Line) > 0) or
       (FarPosText('Wrong password', Line) > 0) then
      Found := Line;
  end;
  if Found = '' then
    Found := 'архив не открыть';
  Status(FarProduct + ': 7-Zip: ' + string(Found));
  // Весь ответ 7-Zip - в вывод под панелями
  OutLine('7-Zip: ' + FArcJobFile);
  OutAppend(AOutput);
  OutLine('');
end;

procedure TFarView.ArcCleanupTemp;
begin
  if FArcJobTemp = '' then
    Exit;
  FarDeleteTree(FArcJobTemp);
  FArcJobTemp := '';
end;

// ---------------------------------------------------------------------------
//  Изменение открытого архива (7z.exe a / d / rn): F5 / F6 из обычной папки
//  в архив, F7 (новая папка), F8 / Shift+Del, Shift+F6, F6 из архива
//  (распаковать и удалить), запись F2 файла, открытого F4 из архива. 7-Zip
//  меняет только 7z, zip, tar, wim; вложенный архив (копия во временной
//  папке) не меняется. После изменения архив перечитывается, папка в нём
//  остаётся.
//  В папку архива (не в корень) 7z.exe a кладёт файлы только с тем путём,
//  что в списке, поэтому сначала - заготовка: папка с путём из архива,
//  в ней файлы жёсткими ссылками (на том же диске - без копирования), а
//  где ссылка не выходит - копией.
// ---------------------------------------------------------------------------

// Расширение файла архива (строчными, без точки) - по имени, без папок
function FarArcFileExt(const AArcFile: WideString): WideString;
var
  SlashPos: Integer;
begin
  SlashPos := Length(AArcFile);
  while (SlashPos > 0) and (AArcFile[SlashPos] <> '\') and
        (AArcFile[SlashPos] <> '/') do
    Dec(SlashPos);
  Result := WideLowerCase(FarNameExt(Copy(AArcFile, SlashPos + 1, MaxInt)));
end;

// Путь в архиве из того, что ввели: '/' -> '\', без '\' в конце; '\' в
// начале - от корня архива, иначе - от папки AArcDir. '' - нельзя (пусто,
// '.' или '..' в пути)
function FarArcNewPath(const AArcDir, AText: WideString): WideString;
var
  Text, Part: WideString;
  CharIndex, PartStart: Integer;
  FromRoot: Boolean;
begin
  Result := '';
  Text := FarTrimW(AText);
  for CharIndex := 1 to Length(Text) do
    if Text[CharIndex] = '/' then
      Text[CharIndex] := '\';
  FromRoot := (Text <> '') and (Text[1] = '\');
  while (Text <> '') and (Text[1] = '\') do
    Delete(Text, 1, 1);
  while (Text <> '') and (Text[Length(Text)] = '\') do
    SetLength(Text, Length(Text) - 1);
  if Text = '' then
    Exit;
  // Части пути: пустые, '.' и '..' - нельзя
  PartStart := 1;
  for CharIndex := 1 to Length(Text) + 1 do
    if (CharIndex > Length(Text)) or (Text[CharIndex] = '\') then
    begin
      Part := FarTrimW(Copy(Text, PartStart, CharIndex - PartStart));
      if (Part = '') or (Part = '.') or (Part = '..') then
        Exit;
      PartStart := CharIndex + 1;
    end;
  if FromRoot or (AArcDir = '') then
    Result := Text
  else
    Result := AArcDir + '\' + Text;
end;

// Есть ли в архиве запись APath или записи в папке APath
function FarArcPathExists(const AEntries: TFarArcEntries;
  const APath: WideString): Boolean;
var
  EntryIndex: Integer;
begin
  Result := True;
  for EntryIndex := 0 to High(AEntries) do
    if (AEntries[EntryIndex].Path = APath) or
       (Copy(AEntries[EntryIndex].Path, 1, Length(APath) + 1) =
        APath + '\') then
      Exit;
  Result := False;
end;

// Папки, в которой стоит панель, в архиве больше нет (удалили,
// переименовали) - выше, до той, что есть
procedure FarArcFixDir(APanel: TFarPanel);
var
  SlashPos: Integer;
begin
  while (APanel.FArcDir <> '') and
        not FarArcPathExists(APanel.FArcEntries, APanel.FArcDir) do
  begin
    SlashPos := Length(APanel.FArcDir);
    while (SlashPos > 0) and (APanel.FArcDir[SlashPos] <> '\') do
      Dec(SlashPos);
    if SlashPos > 0 then
      APanel.FArcDir := Copy(APanel.FArcDir, 1, SlashPos - 1)
    else
      APanel.FArcDir := '';
  end;
end;

{$IFNDEF UNIX}
function FarCreateHardLink(ANewName, AExisting: PWideChar;
  ASecurity: Pointer): BOOL; stdcall;
  external 'kernel32.dll' name 'CreateHardLinkW';
{$ENDIF}

// Заготовка для упаковки: ASource (файл или папка со всем содержимым) под
// именем ADest. Папки создаются, файлы - жёсткой ссылкой (тот же диск; не
// для файлов только для чтения, скрытых и системных: удаление заготовки
// сняло бы этот атрибут и у самого файла), иначе - копией. False - не
// вышло (код - GetLastError)
function FarStageItem(const ASource, ADest: WideString): Boolean;
var
  Attr: DWORD;
  FindHandle: THandle;
  FindData: TFarFindData;
  FoundName: WideString;
begin
  Result := False;
  Attr := FarGetAttributes(PWideChar(ASource));
  if Attr = FarInvalidAttr then
    Exit;
  if Attr and FILE_ATTRIBUTE_DIRECTORY <> 0 then
  begin
    if not FarForceDirs(ADest) then
      Exit;
    Result := True;
    // Ссылка на папку (junction) - пустой папкой, без обхода
    if Attr and $400 <> 0 then
      Exit;
    FindHandle := FarFindFirst(PWideChar(ASource + FarSep + '*'), FindData);
    if FindHandle = INVALID_HANDLE_VALUE then
      Exit;
    try
      repeat
        FoundName := PWideChar(@FindData.cFileName[0]);
        if (FoundName <> '.') and (FoundName <> '..') then
          if not FarStageItem(ASource + FarSep + FoundName,
             ADest + FarSep + FoundName) then
          begin
            Result := False;
            Exit;
          end;
      until not FarFindNext(FindHandle, FindData);
    finally
      Windows.FindClose(FindHandle);
    end;
    Exit;
  end;
{$IFNDEF UNIX}
  if (Attr and (FILE_ATTRIBUTE_READONLY or FILE_ATTRIBUTE_HIDDEN or
     FILE_ATTRIBUTE_SYSTEM) = 0) and
     FarCreateHardLink(PWideChar(ADest), PWideChar(ASource), nil) then
  begin
    Result := True;
    Exit;
  end;
{$ENDIF}
  Result := CopyFileW(PWideChar(ASource), PWideChar(ADest), True);
end;

// Можно ли менять архив панели (иначе - причина в строку состояния)
function TFarView.ArcCanChange(APanel: TFarPanel): Boolean;
var
  Ext: WideString;
begin
  Result := False;
  if not APanel.IsArchive then
    Exit;
  if Length(APanel.FArcLevels) > 0 then
  begin
    Status(FarProduct + ': архив внутри архива - только просмотр и ' +
      'распаковка');
    Exit;
  end;
  Ext := FarArcFileExt(APanel.FArcFile);
  if (Ext = '') or
     (FarPosText(' ' + Ext + ' ', WideString(FarArcUpdExts)) = 0) then
  begin
    Status(FarProduct + ': архив ' + UpperCase(string(Ext)) + ' 7-Zip ' +
      'только читает - менять можно 7z, zip, tar, wim');
    Exit;
  end;
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - подождите');
    Exit;
  end;
  Result := True;
end;

// Своя папка во временной папке Windows: %TEMP%\unIDE_far\<APrefix><метка>\;
// '' - временной папки нет (сообщение - в строку состояния)
function TFarView.ArcJobTempDir(const APrefix: WideString): WideString;
var
  TempBuffer: array[0..MAX_PATH] of WideChar;
  TempLen: DWORD;
begin
  Result := '';
  TempLen := FarGetTempPath(MAX_PATH + 1, TempBuffer);
  if (TempLen = 0) or (TempLen > MAX_PATH) then
  begin
    Status(FarProduct + ': нет временной папки Windows');
    Exit;
  end;
  Result := FarWithSlash(PWideChar(@TempBuffer[0])) + FarArcTempDir +
    FarSep + APrefix + IntToHex(GetTickCount, 8) + FarSep;
end;

procedure TFarView.ArcCleanupStage;
begin
  if FArcJobStage = '' then
    Exit;
  FarDeleteTree(FArcJobStage);
  FArcJobStage := '';
end;

// Перечитать архив панели APanelIndex (после изменения): курсор - на AFocus
// ('' - на прежний файл); итог (FArcJobReport) - в строку состояния после
procedure TFarView.ArcReread(APanelIndex: Integer; const AFocus: WideString);
var
  Panel: TFarPanel;
  FocusName: WideString;
begin
  FocusName := AFocus;
  Panel := FPanels[APanelIndex];
  FArcAction := aaList;
  FArcJobReread := True;
  FArcJobNested := False;
  FArcJobPanel := APanelIndex;
  FArcJobFile := Panel.FArcFile;
  FArcJobTitle := Panel.FArcTitle;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPassword := Panel.FArcPassword;
  FArcJobFocus := FocusName;
  FArcJobTemp := '';
  FArcJobStage := '';
  ArcRun;
end;

// 7z.exe a / d / rn закончил: заготовку и список - убрать, F6 в архив -
// удалить перенесённое, архив - перечитать (в той панели, где он открыт)
procedure TFarView.ArcChangeDone(AAction: TFarArcAction; AExitCode: DWORD;
  const AOutput: WideString);
var
  PanelIndex, ArcPanel, NameIndex, ItemIndex, FailCount: Integer;
  ItemPath: WideString;
  Attr: DWORD;
  Source: TFarPanel;

  function ShowsArchive(AIndex: Integer): Boolean;
  begin
    Result := (AIndex >= 0) and (AIndex <= 1) and FPanels[AIndex].IsArchive and
      (Length(FPanels[AIndex].FArcLevels) = 0) and
      FarSameName(FPanels[AIndex].FArcFile, FArcJobFile);
  end;

begin
  ArcCleanupTemp;
  ArcCleanupStage;
  if AExitCode >= 2 then
  begin
    // Ошибка: архив 7-Zip не меняет (пишет новый рядом и подменяет в конце)
    ArcError(AOutput);
    FArcJobReport := '';
  end
  else
  begin
    if AExitCode = 1 then
    begin
      ArcError(AOutput);
      FArcJobReport := FArcJobReport + ' (есть предупреждения - см. вывод ' +
        'Ctrl+O)';
    end;
    if AAction = aaPut then
    begin
      // Из какой панели добавляли: упакованное - без выделения; F6 -
      // удалить с диска (только если 7-Zip закончил без предупреждений)
      FailCount := 0;
      if FArcJobMoveIn and (AExitCode = 0) then
        for NameIndex := 0 to High(FArcJobSources) do
        begin
          ItemPath := FArcJobMoveFrom + FArcJobSources[NameIndex];
          Attr := FarGetAttributes(PWideChar(ItemPath));
          if Attr = FarInvalidAttr then
            Continue;
          if Attr and FILE_ATTRIBUTE_DIRECTORY <> 0 then
            FarDeleteTree(ItemPath)
          else
          begin
            if Attr and FILE_ATTRIBUTE_READONLY <> 0 then
              SetFileAttributesW(PWideChar(ItemPath),
                Attr and not FILE_ATTRIBUTE_READONLY);
            FarDeleteFile(PWideChar(ItemPath));
          end;
          if FarGetAttributes(PWideChar(ItemPath)) <> FarInvalidAttr then
            Inc(FailCount);
        end
      else if FArcJobMoveIn then
        FArcJobReport := FArcJobReport + '; с диска ничего не удалено';
      if FailCount > 0 then
        FArcJobReport := FArcJobReport + '; не удалено с диска: ' +
          IntToStr(FailCount);
      if (FArcJobSourcePanel >= 0) and (FArcJobSourcePanel <= 1) then
      begin
        Source := FPanels[FArcJobSourcePanel];
        if not Source.IsArchive and not Source.IsFtp and
           FarSameName(Source.Path, FArcJobMoveFrom) then
        begin
          if FArcJobMoveIn then
            Source.Reread
          else
            for NameIndex := 0 to High(FArcJobSources) do
            begin
              ItemIndex := Source.IndexOfName(FArcJobSources[NameIndex]);
              if ItemIndex >= 0 then
                Source.SetSelected(ItemIndex, False);
            end;
          EnsureVisible(Source);
        end;
      end;
    end
    else if AAction = aaDelete then
    begin
      // Удалили выделенное - выделение в панели архива снимается
      if ShowsArchive(FArcJobArcPanel) then
        for ItemIndex := 0 to FPanels[FArcJobArcPanel].Count - 1 do
          FPanels[FArcJobArcPanel].FItems[ItemIndex].Selected := False;
    end;
  end;
  // Архив - перечитать там, где он открыт
  ArcPanel := -1;
  if ShowsArchive(FArcJobArcPanel) then
    ArcPanel := FArcJobArcPanel
  else
    for PanelIndex := 0 to 1 do
      if ShowsArchive(PanelIndex) then
      begin
        ArcPanel := PanelIndex;
        Break;
      end;
  if ArcPanel < 0 then
  begin
    if FArcJobReport <> '' then
      Status(FArcJobReport);
    FArcJobReport := '';
    Invalidate;
    Exit;
  end;
  // Пароль, введённый по запросу, - архиву панели
  if (FArcJobPassword <> '') and (FPanels[ArcPanel].FArcPassword = '') then
    FPanels[ArcPanel].FArcPassword := FArcJobPassword;
  ArcReread(ArcPanel, FArcJobFocus);
end;

// F5 / F6 в архив другой панели: окно в стиле FAR (что, куда, что
// заменится)
procedure TFarView.StartArcPut(AMove: Boolean);
var
  Target: TFarPanel;
  Names: TFarNames;
  Lines: TFarNames;
  Subject: WideString;
  NameIndex, ReplaceCount: Integer;
begin
  Target := FPanels[1 - FActive];
  if ActivePanel.IsFtp or ActivePanel.IsArchive or (ActivePanel.Path = '') then
  begin
    Status(FarProduct + ': в архив - только из обычной папки');
    Exit;
  end;
  if not ArcCanChange(Target) then
    Exit;
  Names := CollectNames(False);
  if Length(Names) = 0 then
    Exit;
  // Сам архив (или папку с ним) - в него же нельзя
  for NameIndex := 0 to High(Names) do
    if FarSameName(ActivePanel.Path + Names[NameIndex], Target.FArcFile) or
       FarSameName(Copy(Target.FArcFile, 1, Length(ActivePanel.Path +
         Names[NameIndex]) + 1), ActivePanel.Path + Names[NameIndex] +
         FarSep) then
    begin
      Status(FarProduct + ': архив нельзя добавить в него самого');
      Exit;
    end;
  ReplaceCount := 0;
  for NameIndex := 0 to High(Names) do
    if Target.IndexOfName(Names[NameIndex]) >= 0 then
      Inc(ReplaceCount);
  FDlgNames := Names;
  FDlgArcMove := AMove;
  if Length(Names) = 1 then
    Subject := '"' + FarFitName(Names[0], 40) + '"'
  else
    Subject := IntToStr(Length(Names)) + ' items';
  SetLength(Lines, 2);
  if AMove then
    Lines[0] := 'Move ' + Subject + ' to the archive'
  else
    Lines[0] := 'Add ' + Subject + ' to the archive';
  Lines[1] := FarFitPath(Target.DisplayPath, 60);
  if ReplaceCount > 0 then
  begin
    SetLength(Lines, 3);
    if Length(Names) = 1 then
      Lines[2] := 'It is already in the archive and will be replaced'
    else
      Lines[2] := 'Already in the archive (will be replaced): ' +
        IntToStr(ReplaceCount);
  end;
  if AMove then
    DlgOpen(fdArcPut, FarDlgTitleMove, Lines, True, ReplaceCount > 0, False,
      '', ['Move', 'Cancel'])
  else
    DlgOpen(fdArcPut, FarDlgTitleCopy, Lines, True, ReplaceCount > 0, False,
      '', ['Add', 'Cancel']);
end;

// [ Add ] / [ Move ]: заготовка (если не в корень архива) и 7z.exe a
procedure TFarView.DoArcPut;
var
  Source, Target: TFarPanel;
  Names: TFarNames;
  Prefix, SourceDir, StageRoot, StageDir, ListTemp: WideString;
  NameIndex: Integer;
  MoveIn: Boolean;
begin
  Source := ActivePanel;
  Target := FPanels[1 - FActive];
  Names := FDlgNames;
  MoveIn := FDlgArcMove;
  FDlgNames := nil;
  FDlgArcMove := False;
  if (Length(Names) = 0) or Source.IsArchive or Source.IsFtp or
     not ArcCanChange(Target) then
    Exit;
  SourceDir := Source.Path;
  ListTemp := ArcJobTempDir('job_');
  if ListTemp = '' then
    Exit;
  Prefix := Target.FArcDir;
  StageRoot := '';
  if Prefix <> '' then
  begin
    // Заготовка - рядом с файлами (тот же диск: жёсткие ссылки); папку не
    // создать (только чтение) - во временной папке Windows, копиями
    StageRoot := SourceDir + '~unIDE_7z_' + IntToHex(GetTickCount, 8) +
      FarSep;
    StageDir := StageRoot + FarArcToDisk(Prefix) + FarSep;
    if not FarForceDirs(StageDir) then
    begin
      FarDeleteTree(StageRoot);
      StageRoot := ArcJobTempDir('stage_');
      StageDir := StageRoot + FarArcToDisk(Prefix) + FarSep;
      if (StageRoot = '') or not FarForceDirs(StageDir) then
      begin
        Status(FarProduct + ': папку для упаковки не создать: ' +
          SysErrorMessage(GetLastError));
        if StageRoot <> '' then
          FarDeleteTree(StageRoot);
        Exit;
      end;
    end;
    for NameIndex := 0 to High(Names) do
      if not FarStageItem(SourceDir + Names[NameIndex],
         StageDir + Names[NameIndex]) then
      begin
        Status(FarProduct + ': не подготовить к упаковке ' +
          string(Names[NameIndex]) + ': ' + SysErrorMessage(GetLastError));
        FarDeleteTree(StageRoot);
        Exit;
      end;
  end;
  FArcAction := aaPut;
  FArcJobPanel := 1 - FActive;
  FArcJobArcPanel := 1 - FActive;
  FArcJobSourcePanel := FActive;
  FArcJobFile := Target.FArcFile;
  FArcJobStart := Target.DisplayPath;
  FArcJobPassword := Target.FArcPassword;
  // Имена списка: с заготовкой - путь в архиве от её корня, иначе - имена
  // в папке панели
  FArcJobPrefix := Prefix;
  FArcJobNames := Names;
  FArcJobSources := Names;
  FArcJobMoveFrom := SourceDir;
  FArcJobMoveIn := MoveIn;
  if StageRoot <> '' then
    FArcJobWorkDir := StageRoot
  else
    FArcJobWorkDir := SourceDir;
  FArcJobStage := StageRoot;
  FArcJobTemp := ListTemp;
  FArcJobFocus := Names[0];
  if MoveIn then
    FArcJobReport := FarProduct + ': перенесено в архив: ' +
      IntToStr(Length(Names))
  else
    FArcJobReport := FarProduct + ': добавлено в архив: ' +
      IntToStr(Length(Names));
  ArcRun;
end;

// F8 / Shift+Del в архиве: окно Delete, как в FAR
procedure TFarView.StartArcDelete(ACurrentOnly: Boolean);
var
  Panel: TFarPanel;
  Names, Lines: TFarNames;
  ItemIndex: Integer;
begin
  Panel := ActivePanel;
  if not ArcCanChange(Panel) then
    Exit;
  Names := CollectNames(ACurrentOnly);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  if Length(Names) = 1 then
  begin
    SetLength(Lines, 4);
    Lines[0] := 'Do you wish to delete';
    ItemIndex := Panel.IndexOfName(Names[0]);
    if (ItemIndex >= 0) and Panel.FItems[ItemIndex].IsDir then
      Lines[1] := 'the folder'
    else
      Lines[1] := 'the file';
    Lines[2] := FarFitName(Names[0], 60);
    Lines[3] := 'from the archive';
  end
  else
  begin
    SetLength(Lines, 3);
    Lines[0] := 'Do you wish to delete';
    Lines[1] := IntToStr(Length(Names)) + ' items';
    Lines[2] := 'from the archive';
  end;
  DlgOpen(fdArcDelete, 'Delete', Lines, True, True, False, '',
    ['Delete', 'Cancel']);
end;

procedure TFarView.DoArcDelete;
var
  Panel: TFarPanel;
  Names: TFarNames;
begin
  Panel := ActivePanel;
  Names := FDlgNames;
  FDlgNames := nil;
  if (Length(Names) = 0) or not ArcCanChange(Panel) then
    Exit;
  ArcDeleteNames(FActive, Panel.FArcFile, Panel.FArcDir, Panel.FArcPassword,
    Names);
end;

// Удалить из архива AArcFile имена ANames папки APrefix (7z.exe d); курсор
// потом - на первый оставшийся после удалённого
procedure TFarView.ArcDeleteNames(APanelIndex: Integer; const AArcFile,
  APrefix, APassword: WideString; const ANames: TFarNames);
var
  Panel: TFarPanel;
  TempDir, FocusName: WideString;
  ItemIndex, NameIndex: Integer;
  Deleted: Boolean;
begin
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - подождите');
    Exit;
  end;
  TempDir := ArcJobTempDir('job_');
  if TempDir = '' then
    Exit;
  Panel := FPanels[APanelIndex];
  FocusName := '';
  if Panel.IsArchive and (Panel.FArcDir = APrefix) and
     FarSameName(Panel.FArcFile, AArcFile) and (Panel.Cursor >= 0) then
    for ItemIndex := Panel.Cursor to Panel.Count - 1 do
    begin
      if Panel.FItems[ItemIndex].IsUp then
        Continue;
      Deleted := False;
      for NameIndex := 0 to High(ANames) do
        if Panel.FItems[ItemIndex].Name = ANames[NameIndex] then
          Deleted := True;
      if not Deleted then
      begin
        FocusName := Panel.FItems[ItemIndex].Name;
        Break;
      end;
    end;
  FArcAction := aaDelete;
  FArcJobPanel := APanelIndex;
  FArcJobArcPanel := APanelIndex;
  FArcJobSourcePanel := -1;
  FArcJobFile := AArcFile;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPrefix := APrefix;
  FArcJobNames := ANames;
  FArcJobSources := nil;
  FArcJobMoveFrom := '';
  FArcJobMoveIn := False;
  FArcJobPassword := APassword;
  FArcJobWorkDir := '';
  FArcJobStage := '';
  FArcJobTemp := TempDir;
  FArcJobFocus := FocusName;
  FArcJobReport := FarProduct + ': удалено из архива: ' +
    IntToStr(Length(ANames));
  ArcRun;
end;

// Shift+F6 в архиве: новое имя файла или папки под курсором
procedure TFarView.StartArcRename;
var
  Panel: TFarPanel;
  Name: WideString;
begin
  Panel := ActivePanel;
  if not ArcCanChange(Panel) then
    Exit;
  if (Panel.Cursor < 0) or (Panel.Cursor >= Panel.Count) or
     Panel.FItems[Panel.Cursor].IsUp then
    Exit;
  Name := Panel.FItems[Panel.Cursor].Name;
  SetLength(FDlgNames, 1);
  FDlgNames[0] := Name;
  DlgOpen(fdArcRename, 'Rename', ['Rename "' + FarFitName(Name, 40) +
    '" to:'], False, False, True, Name, ['Rename', 'Cancel']);
end;

procedure TFarView.DoArcRename(const ANewName: WideString);
var
  Panel: TFarPanel;
  OldPath, NewPath, FocusName, TempDir: WideString;
  SlashPos: Integer;
begin
  Panel := ActivePanel;
  if (Length(FDlgNames) = 0) or not ArcCanChange(Panel) then
    Exit;
  OldPath := Panel.ArcInnerPath(FDlgNames[0]);
  FDlgNames := nil;
  NewPath := FarArcNewPath(Panel.FArcDir, ANewName);
  if NewPath = '' then
  begin
    Status(FarProduct + ': такое имя не подходит');
    Exit;
  end;
  if NewPath = OldPath then
    Exit;
  if Copy(NewPath, 1, Length(OldPath) + 1) = OldPath + '\' then
  begin
    Status(FarProduct + ': папку нельзя перенести внутрь неё самой');
    Exit;
  end;
  // Другой регистр того же имени - можно; другое имя, которое уже есть, -
  // нет (7-Zip сделал бы две записи с одним путём)
  if (WideLowerCase(NewPath) <> WideLowerCase(OldPath)) and
     FarArcPathExists(Panel.FArcEntries, NewPath) then
  begin
    Status(FarProduct + ': в архиве уже есть ' + string(NewPath));
    Exit;
  end;
  TempDir := ArcJobTempDir('job_');
  if TempDir = '' then
    Exit;
  // Курсор - на новое имя, если оно в той же папке
  FocusName := '';
  SlashPos := Length(NewPath);
  while (SlashPos > 0) and (NewPath[SlashPos] <> '\') do
    Dec(SlashPos);
  if Copy(NewPath, 1, SlashPos - 1) = Panel.FArcDir then
    FocusName := Copy(NewPath, SlashPos + 1, MaxInt);
  FArcAction := aaRename;
  FArcJobPanel := FActive;
  FArcJobArcPanel := FActive;
  FArcJobSourcePanel := -1;
  FArcJobFile := Panel.FArcFile;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPrefix := '';
  SetLength(FArcJobNames, 1);
  FArcJobNames[0] := OldPath;
  FArcJobNewName := NewPath;
  FArcJobSources := nil;
  FArcJobMoveFrom := '';
  FArcJobMoveIn := False;
  FArcJobPassword := Panel.FArcPassword;
  FArcJobWorkDir := '';
  FArcJobStage := '';
  FArcJobTemp := TempDir;
  FArcJobFocus := FocusName;
  FArcJobReport := FarProduct + ': переименовано в ' + string(NewPath);
  ArcRun;
end;

// F7 в архиве: пустая папка (заготовка во временной папке - 7z.exe a)
procedure TFarView.ArcMkDir(const AName: WideString);
var
  Panel: TFarPanel;
  NewPath, ListTemp, StageRoot, FocusName: WideString;
  SlashPos: Integer;
begin
  Panel := ActivePanel;
  if not ArcCanChange(Panel) then
    Exit;
  NewPath := FarArcNewPath(Panel.FArcDir, AName);
  if NewPath = '' then
  begin
    Status(FarProduct + ': такое имя папки не подходит');
    Exit;
  end;
  if FarArcPathExists(Panel.FArcEntries, NewPath) then
  begin
    Status(FarProduct + ': в архиве уже есть ' + string(NewPath));
    Exit;
  end;
  ListTemp := ArcJobTempDir('job_');
  StageRoot := ArcJobTempDir('stage_');
  if (ListTemp = '') or (StageRoot = '') then
    Exit;
  if not FarForceDirs(StageRoot + FarArcToDisk(NewPath)) then
  begin
    Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
    FarDeleteTree(StageRoot);
    Exit;
  end;
  // Курсор - на первую новую папку в текущей
  FocusName := Copy(NewPath, Length(Panel.FArcDir) + 1, MaxInt);
  if (FocusName <> '') and (FocusName[1] = '\') then
    Delete(FocusName, 1, 1);
  SlashPos := 1;
  while (SlashPos <= Length(FocusName)) and (FocusName[SlashPos] <> '\') do
    Inc(SlashPos);
  FocusName := Copy(FocusName, 1, SlashPos - 1);
  FArcAction := aaPut;
  FArcJobPanel := FActive;
  FArcJobArcPanel := FActive;
  FArcJobSourcePanel := -1;
  FArcJobFile := Panel.FArcFile;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPrefix := '';
  SetLength(FArcJobNames, 1);
  FArcJobNames[0] := NewPath;
  FArcJobSources := nil;
  FArcJobMoveFrom := '';
  FArcJobMoveIn := False;
  FArcJobPassword := Panel.FArcPassword;
  FArcJobWorkDir := StageRoot;
  FArcJobStage := StageRoot;
  FArcJobTemp := ListTemp;
  FArcJobFocus := FocusName;
  FArcJobReport := FarProduct + ': папка создана: ' + string(NewPath);
  ArcRun;
end;

// Записан (F2) файл, открытый F4 из архива: обратно в архив (7z.exe a из
// корня его временной папки - путь в архиве тот же)
procedure TFarView.ArcUploadEdited;
var
  ListTemp, FocusName: WideString;
  PanelIndex, SlashPos: Integer;
begin
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - файл записан только ' +
      'здесь (' + string(FEditArcTemp) + '), запишите ещё раз (F2) позже');
    Exit;
  end;
  if not FarFileExists(FEditArcFile) then
  begin
    Status(FarProduct + ': архива ' + string(FEditArcFile) + ' больше нет - ' +
      'файл записан только здесь: ' + string(FEditArcTemp));
    Exit;
  end;
  ListTemp := ArcJobTempDir('job_');
  if ListTemp = '' then
    Exit;
  FArcJobArcPanel := -1;
  for PanelIndex := 0 to 1 do
    if FPanels[PanelIndex].IsArchive and
       (Length(FPanels[PanelIndex].FArcLevels) = 0) and
       FarSameName(FPanels[PanelIndex].FArcFile, FEditArcFile) then
      FArcJobArcPanel := PanelIndex;
  SlashPos := Length(FEditArcInner);
  while (SlashPos > 0) and (FEditArcInner[SlashPos] <> '\') do
    Dec(SlashPos);
  FocusName := Copy(FEditArcInner, SlashPos + 1, MaxInt);
  FArcAction := aaPut;
  if FArcJobArcPanel >= 0 then
    FArcJobPanel := FArcJobArcPanel
  else
    FArcJobPanel := FActive;
  FArcJobSourcePanel := -1;
  FArcJobFile := FEditArcFile;
  FArcJobStart := '';
  FArcJobPrefix := '';
  SetLength(FArcJobNames, 1);
  FArcJobNames[0] := FEditArcInner;
  FArcJobSources := nil;
  FArcJobMoveFrom := '';
  FArcJobMoveIn := False;
  FArcJobPassword := FEditArcPassword;
  FArcJobWorkDir := FEditArcRoot;
  FArcJobStage := '';
  FArcJobTemp := ListTemp;
  FArcJobFocus := FocusName;
  FArcJobReport := FarProduct + ': записан в архив: ' + string(FEditArcInner);
  ArcRun;
end;

// ---------------------------------------------------------------------------
//  Нет своего 7-Zip unIDE (tools\7zip, SzSetup) - скачать: сборка по
//  Windows, установка в своём потоке (TSzInstall), окно хода; потом -
//  работа с архивом, ради которой 7-Zip понадобился. Системный 7-Zip не
//  используется и не меняется
// ---------------------------------------------------------------------------

procedure TFarView.SzOffer;
var
  OsInfo: TSzOsInfo;
  ToolFile: TSzFile;
  SizeText: string;
begin
  if (FSzThread <> nil) or SzInstallRunning then
  begin
    FArcAction := aaNone;
    Status(FarProduct + ': 7-Zip уже устанавливается');
    Exit;
  end;
  SzGetOsInfo(OsInfo);
  FSzOsName := OsInfo.Name;
  FSzTarget := SzChooseTargetDir;
  if not SzChoosePackage(OsInfo, FSzPackage) then
  begin
    FArcAction := aaNone;
    DlgOpen(fdSzFail, '7-Zip', ['Для архивов нужен 7-Zip, его нет в папке',
      FarFitPath(SzAppDir, 62), '', '7-Zip работает в Windows 2000 и новее,',
      'а здесь ' + WideString(OsInfo.Name) + '.'], True, True, False, '',
      ['OK', 'Сайт 7-Zip']);
    Exit;
  end;
  if FSzTarget = '' then
  begin
    FArcAction := aaNone;
    SzFail('Нет папки для 7-Zip: в ' + SzAppDir + ' и ' + SzUserDir +
      ' не записать.');
    Exit;
  end;
  SzToolFile(ToolFile);
  SizeText := FormatFloat('0.0', (ToolFile.Size + FSzPackage.Size) /
    (1024 * 1024));
  DlgOpen(fdSzOffer, '7-Zip', ['Для архивов нужен свой 7-Zip unIDE,',
    'его нет. Системный 7-Zip не используется и не меняется.', '',
    'Система: ' + WideString(OsInfo.Name),
    'Скачать 7-Zip ' + WideString(FSzPackage.Version) + ' (' +
    WideString(FSzPackage.Arch) + ') с github.com/ip7z/7zip (' +
    WideString(SizeText) + ' МБ)', 'и распаковать в', FarFitPath(FSzTarget,
    62)], True, False, False, '', ['Скачать', 'Отмена']);
end;

procedure TFarView.SzStartDownload;
begin
  if (FSzThread <> nil) or SzInstallRunning then
  begin
    FArcAction := aaNone;
    Status(FarProduct + ': 7-Zip уже устанавливается');
    Exit;
  end;
  if FSzTarget = '' then
  begin
    FArcAction := aaNone;
    Exit;
  end;
  FSzThread := TSzInstall.Create(FSzTarget,
    Sz7ZipPlan(FSzPackage, FSzOsName));
  FSzTimer.Enabled := True;
  SzProgress;
end;

// Окно хода: файл, полоса, килобайты; распаковка - строкой
procedure TFarView.SzProgress;
const
  BarWidth = 50;
var
  FileLine, BarLine, BytesLine: WideString;
  Filled, CellIndex, DoneBytes, TotalBytes: Integer;
begin
  if FSzThread = nil then
    Exit;
  if FSzThread.Stage = ssExtract then
  begin
    FileLine := 'Распаковка 7z.exe и 7z.dll из ' +
      WideString(FSzPackage.FileName);
    BarLine := '';
    BytesLine := '';
  end
  else
  begin
    DoneBytes := FSzThread.Done;
    TotalBytes := FSzThread.Total;
    if FSzThread.FileIndex = 0 then
      FileLine := SzToolName
    else
      FileLine := FSzPackage.FileName;
    FileLine := 'Файл ' + IntToStr(FSzThread.FileIndex + 1) + ' из 2: ' +
      FileLine;
    if TotalBytes <= 0 then
      TotalBytes := 1;
    Filled := Int64(DoneBytes) * BarWidth div TotalBytes;
    if Filled > BarWidth then
      Filled := BarWidth;
    BarLine := '';
    for CellIndex := 1 to BarWidth do
      if CellIndex <= Filled then
        BarLine := BarLine + WideChar($2588)
      else
        BarLine := BarLine + WideChar($2591);
    BytesLine := WideString(FarGroupDigits(DoneBytes div 1024)) + ' / ' +
      WideString(FarGroupDigits(TotalBytes div 1024)) + ' КБ';
  end;
  DlgOpen(fdSzProgress, 'Загрузка 7-Zip ' + WideString(FSzPackage.Version) +
    ' (' + WideString(FSzPackage.Arch) + ')', [FileLine, BarLine, BytesLine],
    True, False, False, '', ['Отмена']);
end;

procedure TFarView.SzTick(Sender: TObject);
var
  ErrorText: string;
  WasCancelled: Boolean;
begin
  if FSzThread = nil then
  begin
    FSzTimer.Enabled := False;
    Exit;
  end;
  if not FSzThread.Finished then
  begin
    if FDlgKind = fdSzProgress then
      SzProgress;
    Exit;
  end;
  FSzTimer.Enabled := False;
  FSzThread.WaitFor;
  ErrorText := FSzThread.ErrorText;
  WasCancelled := FSzThread.Cancelled;
  FSzThread.Free;
  FSzThread := nil;
  if FDlgKind = fdSzProgress then
    DlgClose;
  if WasCancelled or (ErrorText <> '') or (SzLocalExe = '') then
  begin
    FArcAction := aaNone;
    if WasCancelled then
      Status(FarProduct + ': установка 7-Zip отменена')
    else if ErrorText <> '' then
      SzFail('7-Zip не установить: ' + WideString(ErrorText))
    else
      SzFail('7-Zip не установить: 7z.exe после установки не найден.');
    Exit;
  end;
  Status(FarProduct + ': 7-Zip ' + FSzPackage.Version + ' (' + FSzPackage.Arch +
    ') установлен в ' + string(FSzTarget));
  // Работа с архивом, ради которой 7-Zip качали
  if FArcAction <> aaNone then
    ArcRun;
end;

// Отмена (окно хода закрыто): поток прервёт загрузку или 7zr.exe; конец -
// в SzTick
procedure TFarView.SzCancel;
begin
  if FSzThread <> nil then
    FSzThread.Cancel;
end;

// Не вышло: причина и как поставить 7-Zip руками
procedure TFarView.SzFail(const AText: WideString);
var
  Lines, Wrapped: TFarNames;
  LineIndex, Count: Integer;
begin
  Wrapped := FarWrapText(AText, 62);
  Count := Length(Wrapped);
  SetLength(Lines, Count + 4);
  for LineIndex := 0 to Count - 1 do
    Lines[LineIndex] := Wrapped[LineIndex];
  Lines[Count] := '';
  Lines[Count + 1] := 'Вручную: взять 7z.exe и 7z.dll из 7-Zip с www.7-zip.org';
  Lines[Count + 2] := '(той же разрядности) и положить в';
  Lines[Count + 3] := FarFitPath(SzAppDir, 62);
  DlgOpen(fdSzFail, '7-Zip', Lines, False, True, False, '',
    ['OK', 'Сайт 7-Zip']);
end;

// 7z.exe закончил: по FArcAction - список в панель, перенос распакованного
// на место или открытие файла; нужен пароль - спросить и повторить
procedure TFarView.ArcDone(AExitCode: DWORD);
var
  Output, SourceDir, OpenPath, TempRoot: WideString;
  NeedPassword: Boolean;
  NameIndex: Integer;
  Action: TFarArcAction;
begin
  Output := UTF8Decode(FProcRaw);
  FProcRaw := '';
  Action := FArcAction;
  NeedPassword := (FarPosText('Enter password', Output) > 0) or
    (FarPosText('Wrong password', Output) > 0) or
    (FarPosText('Can not open encrypted archive', Output) > 0) or
    (FarPosText('Cannot open encrypted archive', Output) > 0);
  if NeedPassword then
  begin
    // Временную папку - очистить, путь - оставить для повтора
    if Action <> aaList then
    begin
      SourceDir := FArcJobTemp;
      ArcCleanupTemp;
      FArcJobTemp := SourceDir;
    end;
    // FArcAction остаётся: повтор - из окна пароля (DlgActivate)
    DlgOpen(fdPassword, 'Password', ['Password for', FarFitName(
      ExtractFileName(string(FArcJobFile)), 60)], True, False, True, '',
      ['OK', 'Cancel']);
    FDlgRows[0].Masked := True;
    Status(FarProduct + ': архив защищён паролем');
    Exit;
  end;
  FArcAction := aaNone;
  case Action of
    aaList:
      ArcApplyList(Output);
    aaExtract, aaOpenFile:
      begin
        // 0 - всё хорошо, 1 - предупреждения, дальше - ошибки
        if AExitCode >= 2 then
        begin
          ArcError(Output);
          ArcCleanupTemp;
          Exit;
        end;
        if AExitCode = 1 then
          ArcError(Output);
        SourceDir := FArcJobTemp;
        if FArcJobPrefix <> '' then
          SourceDir := SourceDir + FarArcToDisk(FArcJobPrefix) + FarSep;
        if Action = aaOpenFile then
        begin
          // Файл - во временной папке unIDE_far, она остаётся до выхода
          OpenPath := SourceDir + FArcJobNames[0];
          if FPanels[FArcJobPanel].DisplayPath = FArcJobStart then
            FPanels[FArcJobPanel].FArcPassword := FArcJobPassword;
          TempRoot := FArcJobTemp;
          FArcJobTemp := '';
          case FArcJobOpenMode of
            1:
              OpenViewer(OpenPath);
            2:
              begin
                OpenEditor(OpenPath);
                // Редактор открыл файл: запись (F2) - обратно в архив,
                // если архив можно менять
                if (FEditor <> nil) and
                   FarSameName(FEditor.FileName, OpenPath) then
                begin
                  if (FPanels[FArcJobPanel].DisplayPath = FArcJobStart) and
                     ArcCanChange(FPanels[FArcJobPanel]) then
                  begin
                    FEditArcTemp := OpenPath;
                    FEditArcRoot := TempRoot;
                    if FArcJobPrefix <> '' then
                      FEditArcInner := FArcJobPrefix + '\' + FArcJobNames[0]
                    else
                      FEditArcInner := FArcJobNames[0];
                    FEditArcFile := FArcJobFile;
                    FEditArcPassword := FArcJobPassword;
                  end
                  else
                    Status(FarProduct + ': этот архив не меняется - запись ' +
                      '(F2) останется во временной папке');
                end;
              end;
          else
            if IsArchiveName(FArcJobNames[0]) or FArcJobForce then
              OpenArchive(FArcJobPanel, OpenPath,
                FPanels[FArcJobPanel].DisplayPath + FarSep + FArcJobNames[0],
                True, '')
            else
              ShellOpen(OpenPath, SourceDir);
          end;
          Exit;
        end;
        if FPanels[FArcJobPanel].DisplayPath = FArcJobStart then
          FPanels[FArcJobPanel].FArcPassword := FArcJobPassword;
        // Распаковка: верхние элементы - на место планом F5 / F6 (перенос):
        // что уже есть - своё окно Warning, как в FAR, а не окно Windows
        // о замене файлов и слиянии папок. Временная папка теперь - за
        // планом (CopyRun / CopyArcDrop удалят её)
        CopyArcDrop;
        FCopySteps := nil;
        FCopyDirs := nil;
        FCopyMove := True;
        FCopyFocus := '';
        FCopyAsk := 0;
        FCopyRemember := -1;
        FCopyMismatch := 0;
        FCopyArc := True;
        FCopyArcTemp := FArcJobTemp;
        FCopyArcDest := FarWithSlash(FArcJobDest);
        FCopyArcCount := Length(FArcJobNames);
        FCopyArcClean := AExitCode = 0;
        // F6 из архива: после переноса на место - удалить из архива
        FCopyArcMoveOut := FArcJobMoveOut;
        FCopyArcPanel := FArcJobPanel;
        FCopyArcFile := FArcJobFile;
        FCopyArcPrefix := FArcJobPrefix;
        FCopyArcNames := FArcJobNames;
        FCopyArcPassword := FArcJobPassword;
        FArcJobMoveOut := False;
        FArcJobTemp := '';
        for NameIndex := 0 to High(FArcJobNames) do
          CopyPlan(SourceDir + FArcJobNames[NameIndex],
            FCopyArcDest + FArcJobNames[NameIndex]);
        CopyAskNext;
        Invalidate;
      end;
    aaAdd:
      ArcAddDone(AExitCode, Output);
    aaPut, aaDelete, aaRename:
      ArcChangeDone(Action, AExitCode, Output);
  end;
end;

// Упаковка закончилась: ошибки - в строку состояния и вывод; панели с
// папкой архива - перечитать, в панели, откуда паковали, - снять выделение
// с упакованного и курсор на архив
procedure TFarView.ArcAddDone(AExitCode: DWORD; const AOutput: WideString);
var
  PanelIndex, NameIndex, ItemIndex: Integer;
  ArcDir, ArcName: WideString;
  Panel: TFarPanel;
  SizeText: string;
  FindHandle: THandle;
  FindData: TFarFindData;
begin
  ArcCleanupTemp;
  if AExitCode >= 2 then
  begin
    ArcError(AOutput);
    // 7-Zip не дописал новый архив - убрать то, что осталось
    if not FArcJobExists then
      FarDeleteFile(PWideChar(FArcJobFile));
    Invalidate;
    Exit;
  end;
  // 1 - предупреждения (файл занят, нет доступа): архив есть, но не полный
  if AExitCode = 1 then
    ArcError(AOutput);
  FarSplitPath(FArcJobFile, ArcDir, ArcName);
  for PanelIndex := 0 to 1 do
  begin
    Panel := FPanels[PanelIndex];
    if Panel.IsArchive then
      Continue;
    if (PanelIndex = FArcJobPanel) and FarSameName(Panel.Path, FArcJobDest) then
      for NameIndex := 0 to High(FArcJobNames) do
      begin
        ItemIndex := Panel.IndexOfName(FArcJobNames[NameIndex]);
        if ItemIndex >= 0 then
          Panel.SetSelected(ItemIndex, False);
      end;
    if FarSameName(Panel.Path, FarWithSlash(ArcDir)) then
    begin
      Panel.Reread;
      if PanelIndex = FArcJobPanel then
      begin
        ItemIndex := Panel.IndexOfName(ArcName);
        if ItemIndex >= 0 then
          Panel.Cursor := ItemIndex;
      end;
      EnsureVisible(Panel);
    end;
  end;
  if AExitCode = 0 then
  begin
    SizeText := '';
    FindHandle := FarFindFirst(PWideChar(FArcJobFile), FindData);
    if FindHandle <> INVALID_HANDLE_VALUE then
    begin
      SizeText := ', ' + FarGroupDigits(Int64(FindData.nFileSizeHigh) shl 32 +
        FindData.nFileSizeLow) + ' байт';
      Windows.FindClose(FindHandle);
    end;
    if FArcJobExists then
      Status(FarProduct + ': добавлено в архив ' + string(ArcName) + SizeText)
    else
      Status(FarProduct + ': архив создан: ' + string(ArcName) + SizeText);
  end;
  Invalidate;
end;

// Список архива готов: панель - в архив (вложенный - поверх текущего)
procedure TFarView.ArcApplyList(const AOutput: WideString);
var
  Entries: TFarArcEntries;
  Panel, Other: TFarPanel;
  Level, PanelIndex: Integer;
  FocusName: WideString;
begin
  Panel := FPanels[FArcJobPanel];
  // Панель за это время ушла в другую папку - не трогаем
  // (перечитывание после изменения - только итог в строку состояния)
  if Panel.DisplayPath <> FArcJobStart then
  begin
    if FArcJobReread and (FArcJobReport <> '') then
      Status(FArcJobReport)
    else if not FArcJobReread then
      Status(FarProduct + ': панель уже в другой папке - архив не открыт');
    FArcJobReread := False;
    FArcJobReport := '';
    Exit;
  end;
  if not FarParseSlt(AOutput, Entries) then
  begin
    FArcJobReread := False;
    FArcJobReport := '';
    ArcError(AOutput);
    Exit;
  end;
  // Перечитали открытый архив (после изменения): папка в нём и вложенность
  // остаются; другая панель с тем же архивом - тоже
  if FArcJobReread then
  begin
    FArcJobReread := False;
    for PanelIndex := 0 to 1 do
    begin
      Other := FPanels[PanelIndex];
      if not Other.IsArchive or (Length(Other.FArcLevels) > 0) or
         not FarSameName(Other.FArcFile, FArcJobFile) then
        Continue;
      Other.FArcEntries := Entries;
      FarArcFixDir(Other);
      if PanelIndex = FArcJobPanel then
        FocusName := FArcJobFocus
      else
        FocusName := '';
      if (FocusName = '') and (Other.Cursor >= 0) and
         (Other.Cursor < Other.Count) then
        FocusName := Other.FItems[Other.Cursor].Name;
      Other.BuildArcView(FocusName);
      EnsureVisible(Other);
    end;
    if FArcJobReport <> '' then
      Status(FArcJobReport);
    FArcJobReport := '';
    Invalidate;
    Exit;
  end;
  if FArcJobNested and Panel.IsArchive then
  begin
    Level := Length(Panel.FArcLevels);
    SetLength(Panel.FArcLevels, Level + 1);
    Panel.FArcLevels[Level].ArcFile := Panel.FArcFile;
    Panel.FArcLevels[Level].Title := Panel.FArcTitle;
    Panel.FArcLevels[Level].Dir := Panel.FArcDir;
    Panel.FArcLevels[Level].Password := Panel.FArcPassword;
    Panel.FArcLevels[Level].Entries := Panel.FArcEntries;
  end
  else
    Panel.FArcLevels := nil;
  Panel.FArcFile := FArcJobFile;
  Panel.FArcTitle := FArcJobTitle;
  Panel.FArcDir := '';
  Panel.FArcEntries := Entries;
  Panel.FArcPassword := FArcJobPassword;
  Panel.BuildArcView('');
  EnsureVisible(Panel);
  Status(FarProduct + ': ' + string(ExtractFileName(string(FArcJobFile))) +
    ' - записей: ' + IntToStr(Length(Entries)));
  Invalidate;
end;

// '..' в архиве: на папку выше; в корне вложенного - во внешний архив; в
// корне внешнего - выход из архива (курсор - на файл архива)
procedure TFarView.ArcUp(APanel: TFarPanel);
var
  ChildName, ArcName: WideString;
  SlashPos, Level: Integer;
begin
  if APanel.FArcDir <> '' then
  begin
    SlashPos := Length(APanel.FArcDir);
    while (SlashPos > 0) and (APanel.FArcDir[SlashPos] <> '\') do
      Dec(SlashPos);
    ChildName := Copy(APanel.FArcDir, SlashPos + 1, MaxInt);
    if SlashPos > 0 then
      APanel.FArcDir := Copy(APanel.FArcDir, 1, SlashPos - 1)
    else
      APanel.FArcDir := '';
    APanel.BuildArcView(ChildName);
    EnsureVisible(APanel);
    Invalidate;
    Exit;
  end;
  Level := High(APanel.FArcLevels);
  if Level >= 0 then
  begin
    // Имя вложенного архива - курсор на него во внешнем
    FarSplitPath(APanel.FArcFile, ChildName, ArcName);
    APanel.FArcFile := APanel.FArcLevels[Level].ArcFile;
    APanel.FArcTitle := APanel.FArcLevels[Level].Title;
    APanel.FArcDir := APanel.FArcLevels[Level].Dir;
    APanel.FArcPassword := APanel.FArcLevels[Level].Password;
    APanel.FArcEntries := APanel.FArcLevels[Level].Entries;
    SetLength(APanel.FArcLevels, Level);
    APanel.BuildArcView(ArcName);
    EnsureVisible(APanel);
    Invalidate;
    Exit;
  end;
  // Из архива - в его папку
  ArcName := APanel.FArcTitle;
  SlashPos := Length(ArcName);
  while (SlashPos > 0) and (ArcName[SlashPos] <> '\') do
    Dec(SlashPos);
  ArcName := Copy(ArcName, SlashPos + 1, MaxInt);
  ChangeDir(APanel, APanel.Path, ArcName);
end;

// Enter (Ctrl+PgDn - AForceArchive) в архиве: папка - войти, '..' - выше,
// файл - распаковать во временную папку и открыть (архив - вложенно)
procedure TFarView.ArcOpenItem(ASeparate, AForceArchive: Boolean);
var
  Panel: TFarPanel;
  Name: WideString;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor < 0) or
     (Panel.Cursor >= Panel.Count) then
    Exit;
  if ASeparate then
  begin
    ArcBlocked;
    Exit;
  end;
  Name := Panel.FItems[Panel.Cursor].Name;
  if Panel.FItems[Panel.Cursor].IsUp then
  begin
    ArcUp(Panel);
    Exit;
  end;
  if Panel.FItems[Panel.Cursor].IsDir then
  begin
    Panel.FArcDir := Panel.ArcInnerPath(Name);
    Panel.BuildArcView('');
    EnsureVisible(Panel);
    Invalidate;
    Exit;
  end;
  ArcOpenFile(0, AForceArchive);
end;

// Файл под курсором в архиве - во временную папку %TEMP%\unIDE_far\<метка>\
// (с путём из архива), потом по AMode: 0 - открыть (архив - вложенно),
// 1 - просмотр (F3), 2 - редактор (F4)
procedure TFarView.ArcOpenFile(AMode: Integer; AForceArchive: Boolean);
var
  Panel: TFarPanel;
  TempDir: WideString;
begin
  Panel := ActivePanel;
  if (Panel.Count = 0) or (Panel.Cursor < 0) or
     (Panel.Cursor >= Panel.Count) or Panel.FItems[Panel.Cursor].IsDir then
    Exit;
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - подождите');
    Exit;
  end;
  TempDir := ArcJobTempDir('');
  if TempDir = '' then
    Exit;
  FArcAction := aaOpenFile;
  FArcJobForce := AForceArchive;
  FArcJobOpenMode := AMode;
  FArcJobPanel := FActive;
  FArcJobFile := Panel.FArcFile;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPrefix := Panel.FArcDir;
  SetLength(FArcJobNames, 1);
  FArcJobNames[0] := Panel.FItems[Panel.Cursor].Name;
  FArcJobPassword := Panel.FArcPassword;
  FArcJobTemp := TempDir;
  ArcRun;
end;

// F5 из панели архива: окно «Extract to» с папкой другой панели; F6 (AMove)
// - то же, после распаковки выбранное удаляется из архива
procedure TFarView.StartArcExtract(AMove: Boolean);
var
  Names: TFarNames;
  Subject: WideString;
begin
  if AMove and not ArcCanChange(ActivePanel) then
    Exit;
  if FPanels[1 - FActive].IsArchive or FPanels[1 - FActive].IsFtp then
  begin
    Status(FarProduct + ': из архива - только в обычную папку');
    Exit;
  end;
  Names := CollectNames(False);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  if Length(Names) = 1 then
    Subject := '"' + Names[0] + '"'
  else
    Subject := IntToStr(Length(Names)) + ' items';
  FDlgArcMove := AMove;
  if AMove then
    DlgOpen(fdArcExtract, 'Move', ['Extract ' + Subject + ' and delete ' +
      'from the archive, to:'], False, False, True, FPanels[1 - FActive].Path,
      ['Move', 'Cancel'])
  else
    DlgOpen(fdArcExtract, 'Extract', ['Extract ' + Subject + ' to:'], False,
      False, True, FPanels[1 - FActive].Path, ['Extract', 'Cancel']);
end;

procedure TFarView.DoArcExtract(const ATarget: WideString);
var
  Panel: TFarPanel;
  Target: WideString;
begin
  Panel := ActivePanel;
  Target := FarTrimW(ATarget);
  if (Target = '') or (Length(FDlgNames) = 0) or not Panel.IsArchive then
    Exit;
  if FArcProc <> nil then
  begin
    Status(FarProduct + ': идёт работа с архивом - подождите');
    Exit;
  end;
  Target := FarWithSlash(FarFullPath(FPanels[1 - FActive].Path, Target));
  if not FarForceDirs(Target) then
  begin
    Status(FarProduct + ': папку не создать: ' + SysErrorMessage(GetLastError));
    Exit;
  end;
  FArcAction := aaExtract;
  FArcJobPanel := FActive;
  FArcJobFile := Panel.FArcFile;
  FArcJobStart := Panel.DisplayPath;
  FArcJobPrefix := Panel.FArcDir;
  FArcJobNames := FDlgNames;
  FArcJobDest := Target;
  FArcJobPassword := Panel.FArcPassword;
  FArcJobMoveOut := FDlgArcMove;
  FDlgArcMove := False;
  // Временная папка - в папке назначения: перенос оттуда - без копирования
  FArcJobTemp := Target + '~unIDE_7z_' + IntToHex(GetTickCount, 8) + FarSep;
  FDlgNames := nil;
  ArcRun;
end;

// ---------------------------------------------------------------------------
//  Окно с несколькими полями (Shift+F1): строки FDlgRows под текстом окна.
//  Фокус: FDlgRow >= 0 - строка, иначе - кнопка FDlgFocus
// ---------------------------------------------------------------------------

procedure TFarView.DlgAddRow(const ACaption: WideString; AIsChoice,
  AMasked: Boolean; const AText: WideString; const AValues: array of WideString;
  AIndex: Integer);
var
  RowIndex, ValueIndex: Integer;
begin
  RowIndex := Length(FDlgRows);
  SetLength(FDlgRows, RowIndex + 1);
  with FDlgRows[RowIndex] do
  begin
    Caption := ACaption;
    IsChoice := AIsChoice;
    Masked := AMasked;
    Text := AText;
    Pos := Length(AText);
    Scroll := 0;
    Fresh := AText <> '';
    SetLength(Values, Length(AValues));
    for ValueIndex := 0 to High(AValues) do
      Values[ValueIndex] := AValues[ValueIndex];
    Index := AIndex;
    if (Index < 0) or (Index > High(Values)) then
      Index := 0;
    IsCheck := False;
    Anchor := -1;
    IsCombo := False;
    History := nil;
    UndoText := AText;
    UndoPos := Length(AText);
    Typing := False;
    IsSep := False;
    FieldOfs := -1;
    CaptionRight := False;
  end;
  // Фокус - на первой строке
  FDlgRow := 0;
  FDlgFocus := -1;
  Invalidate;
end;

// Разделитель между группами полей: одинарная линия через всё окно
procedure TFarView.DlgAddSep;
begin
  DlgAddRow('', True, False, '', [''], 0);
  FDlgRows[High(FDlgRows)].IsSep := True;
end;

// Колонка начала поля строки (у строки может быть своя ширина подписи)
function TFarView.DlgRowFieldLeft(ARowIndex: Integer): Integer;
var
  FieldOfs: Integer;
begin
  FieldOfs := FDlgRows[ARowIndex].FieldOfs;
  if FieldOfs < 0 then
    FieldOfs := FarDlgCaptionW;
  Result := FDlgRowsInner + FieldOfs;
end;

function TFarView.DlgRowIsEdit: Boolean;
begin
  Result := (FDlgRow >= 0) and (FDlgRow < Length(FDlgRows)) and
    not FDlgRows[FDlgRow].IsChoice;
end;

// Колонка значения AValueIndex строки выбора: значения - ' значение ',
// между ними пробел
function TFarView.DlgChoiceCol(const ARow: TFarDlgRow;
  AValueIndex: Integer): Integer;
var
  ValueIndex: Integer;
begin
  Result := FDlgRowsLeft;
  for ValueIndex := 0 to AValueIndex - 1 do
    Inc(Result, Length(ARow.Values[ValueIndex]) + 3);
end;

procedure TFarView.DrawDialogRow(ARowIndex, ARow, AInnerLeft,
  AInnerW: Integer; AFore, ABack: TColor);
var
  FieldLeft, FieldW, ValueIndex, CharIndex, CaretX, ValueCol: Integer;
  SelFrom, SelTo, VisFrom, VisTo, ArrowX, ArrowY, ArrowHalf, LineIndex: Integer;
  ShownText, ValueText: WideString;
  Focused: Boolean;
  CaptionW, SepY: Integer;
begin
  CaptionW := FDlgRows[ARowIndex].FieldOfs;
  if CaptionW < 0 then
    CaptionW := FarDlgCaptionW;
  FieldLeft := AInnerLeft + CaptionW;
  FieldW := AInnerW - CaptionW;
  Focused := ARowIndex = FDlgRow;
  with FDlgRows[ARowIndex] do
  begin
    // Разделитель: одинарная линия от рамки до рамки
    if IsSep then
    begin
      SepY := ARow * FCellH + FCellH div 2;
      with FBuffer.Canvas do
      begin
        Pen.Color := AFore;
        MoveTo((AInnerLeft - 3) * FCellW + FCellW div 2 + 1, SepY);
        LineTo((AInnerLeft + AInnerW + 2) * FCellW + FCellW div 2, SepY);
      end;
      Exit;
    end;
    // Флажок: [x] подпись (с фокусом - [x] белым по чёрному)
    if IsCheck then
    begin
      if Index = 1 then
        ValueText := '[x]'
      else
        ValueText := '[ ]';
      if Focused then
        PutText(AInnerLeft, ARow, 3, ValueText, FPal[fpDlgSelText],
          FPal[fpDlgSelBack])
      else
        PutText(AInnerLeft, ARow, 3, ValueText, AFore, ABack);
      PutText(AInnerLeft + 4, ARow, AInnerW - 4, Caption, AFore, ABack);
      Exit;
    end;
    if CaptionRight and (Length(Caption) < CaptionW) then
      PutText(FieldLeft - Length(Caption), ARow, Length(Caption), Caption,
        AFore, ABack)
    else if CaptionW > 0 then
      PutText(AInnerLeft, ARow, CaptionW, Caption, AFore, ABack);
    if IsChoice then
    begin
      for ValueIndex := 0 to High(Values) do
      begin
        ValueText := ' ' + Values[ValueIndex] + ' ';
        ValueCol := DlgChoiceCol(FDlgRows[ARowIndex], ValueIndex);
        if ValueCol + Length(ValueText) > FieldLeft + FieldW then
          Break;
        if ValueIndex <> Index then
          PutText(ValueCol, ARow, Length(ValueText), ValueText, AFore, ABack)
        else if Focused then
          PutText(ValueCol, ARow, Length(ValueText), ValueText,
            FPal[fpDlgSelText], FPal[fpDlgSelBack])
        else
          PutText(ValueCol, ARow, Length(ValueText), ValueText,
            FPal[fpDlgEditText], FPal[fpDlgEditBack]);
      end;
    end
    else
    begin
      // Поле со списком: справа стрелка вниз (треугольник) на фоне окна
      if IsCombo then
      begin
        Dec(FieldW);
        FillCells(FieldLeft + FieldW, ARow, 1, ABack);
        ArrowHalf := (FCellW - 1) div 2;
        if ArrowHalf < 2 then
          ArrowHalf := 2;
        ArrowX := (FieldLeft + FieldW) * FCellW + FCellW div 2;
        ArrowY := ARow * FCellH + (FCellH - ArrowHalf) div 2;
        FBuffer.Canvas.Brush.Style := bsSolid;
        FBuffer.Canvas.Brush.Color := AFore;
        for LineIndex := 0 to ArrowHalf do
          FBuffer.Canvas.FillRect(Rect(ArrowX - ArrowHalf + LineIndex,
            ArrowY + LineIndex, ArrowX + ArrowHalf - LineIndex + 1,
            ArrowY + LineIndex + 1));
      end;
      if Pos < Scroll then
        Scroll := Pos;
      if Pos > Scroll + FieldW - 1 then
        Scroll := Pos - FieldW + 1;
      ShownText := Copy(Text, Scroll + 1, FieldW);
      if Masked then
        for CharIndex := 1 to Length(ShownText) do
          ShownText[CharIndex] := '*';
      FillCells(FieldLeft, ARow, FieldW, FPal[fpDlgEditBack]);
      PutText(FieldLeft, ARow, Length(ShownText), ShownText,
        FPal[fpDlgEditText], FPal[fpDlgEditBack]);
      // Выделение (нетронутый текст - весь) - белым по чёрному
      if Focused and DlgRowSel(FDlgRows[ARowIndex], SelFrom, SelTo) then
      begin
        VisFrom := SelFrom;
        if VisFrom < Scroll then
          VisFrom := Scroll;
        VisTo := SelTo;
        if VisTo > Scroll + Length(ShownText) then
          VisTo := Scroll + Length(ShownText);
        if VisTo > VisFrom then
          PutText(FieldLeft + VisFrom - Scroll, ARow, VisTo - VisFrom,
            Copy(ShownText, VisFrom - Scroll + 1, VisTo - VisFrom),
            FPal[fpDlgSelText], FPal[fpDlgSelBack]);
      end;
      if Focused then
      begin
        CaretX := (FieldLeft + Pos - Scroll) * FCellW;
        FBuffer.Canvas.Brush.Style := bsSolid;
        FBuffer.Canvas.Brush.Color := FPal[fpDlgEditText];
        FBuffer.Canvas.FillRect(Rect(CaretX, ARow * FCellH + 1, CaretX + 2,
          (ARow + 1) * FCellH - 1));
      end;
    end;
  end;
end;

// Вставка в поле с фокусом - на место выделения (нетронутый текст -
// заменяется весь)
procedure TFarView.DlgRowInsert(const AText: WideString);
begin
  if not DlgRowIsEdit then
    Exit;
  DlgRowDeleteSel;
  with FDlgRows[FDlgRow] do
  begin
    Insert(AText, Text, Pos + 1);
    Inc(Pos, Length(AText));
  end;
  Invalidate;
end;

// Выделение строки: [ASelFrom, ASelTo) в символах от 0; нетронутый текст -
// выделен весь
function TFarView.DlgRowSel(const ARow: TFarDlgRow; out ASelFrom,
  ASelTo: Integer): Boolean;
begin
  ASelFrom := 0;
  ASelTo := 0;
  if ARow.Fresh then
    ASelTo := Length(ARow.Text)
  else if (ARow.Anchor >= 0) and (ARow.Anchor <> ARow.Pos) then
  begin
    if ARow.Anchor < ARow.Pos then
    begin
      ASelFrom := ARow.Anchor;
      ASelTo := ARow.Pos;
    end
    else
    begin
      ASelFrom := ARow.Pos;
      ASelTo := ARow.Anchor;
    end;
    if ASelTo > Length(ARow.Text) then
      ASelTo := Length(ARow.Text);
  end;
  Result := ASelTo > ASelFrom;
end;

// Удалить выделенное в поле с фокусом; выделения после - нет
procedure TFarView.DlgRowDeleteSel;
var
  SelFrom, SelTo: Integer;
begin
  if not DlgRowIsEdit then
    Exit;
  if DlgRowSel(FDlgRows[FDlgRow], SelFrom, SelTo) then
    with FDlgRows[FDlgRow] do
    begin
      Delete(Text, SelFrom + 1, SelTo - SelFrom);
      Pos := SelFrom;
    end;
  FDlgRows[FDlgRow].Fresh := False;
  FDlgRows[FDlgRow].Anchor := -1;
end;

// Запомнить текст для Ctrl+Z. Набор символов подряд - один шаг отмены
procedure TFarView.DlgRowSaveUndo(ATyping: Boolean);
begin
  if not DlgRowIsEdit then
    Exit;
  with FDlgRows[FDlgRow] do
  begin
    if not (ATyping and Typing) then
    begin
      UndoText := Text;
      UndoPos := Pos;
    end;
    Typing := ATyping;
  end;
end;

// Поле со списком прежних значений: строка ввода + список по стрелке
procedure TFarView.DlgAddCombo(const ACaption, AText: WideString;
  const AHistory: TFarNames);
var
  RowIndex, HistIndex: Integer;
begin
  DlgAddRow(ACaption, False, False, AText, [], 0);
  RowIndex := High(FDlgRows);
  FDlgRows[RowIndex].IsCombo := True;
  SetLength(FDlgRows[RowIndex].History, Length(AHistory));
  for HistIndex := 0 to High(AHistory) do
    FDlgRows[RowIndex].History[HistIndex] := AHistory[HistIndex];
end;

// Значение - в начало списка прежних (повтор убирается), не больше AMax
procedure FarHistoryPush(var AList: TFarNames; const AValue: WideString;
  AMax: Integer);
var
  SrcIndex, DstIndex: Integer;
begin
  if AValue = '' then
    Exit;
  DstIndex := 1;
  SetLength(AList, Length(AList) + 1);
  for SrcIndex := High(AList) - 1 downto 0 do
    AList[SrcIndex + 1] := AList[SrcIndex];
  AList[0] := AValue;
  for SrcIndex := 1 to High(AList) do
    if AList[SrcIndex] <> AValue then
    begin
      AList[DstIndex] := AList[SrcIndex];
      Inc(DstIndex);
    end;
  if DstIndex > AMax then
    DstIndex := AMax;
  SetLength(AList, DstIndex);
end;

// [ OK ] в окне Select / Deselect: маска - в список прежних, выделение
procedure TFarView.SelectMaskConfirm;
var
  MaskText: WideString;
  DoSelect: Boolean;
begin
  MaskText := '';
  if Length(FDlgRows) > 0 then
    MaskText := FarTrimW(FDlgRows[0].Text);
  DoSelect := FDlgKind = fdSelectMask;
  DlgClose;
  if MaskText = '' then
    MaskText := '*.*';
  FarHistoryPush(FSelMaskHist, MaskText, FarFindHistoryMax);
  SelectByMask(MaskText, DoSelect);
end;

// Разделитель слов для Ctrl+стрелок и двойного щелчка
function FarDlgIsSep(AChar: WideChar): Boolean;
begin
  Result := (AChar = ' ') or (AChar = #9) or (AChar = ';') or
    (AChar = ',') or (AChar = '\') or (AChar = '/') or (AChar = '.') or
    (AChar = ':') or (AChar = '*') or (AChar = '?');
end;

// Первая строка текста (из буфера обмена в однострочное поле)
function FarFirstLine(const AText: WideString): WideString;
var
  CharIndex: Integer;
begin
  Result := AText;
  for CharIndex := 1 to Length(Result) do
    if (Result[CharIndex] = #13) or (Result[CharIndex] = #10) then
    begin
      Result := Copy(Result, 1, CharIndex - 1);
      Break;
    end;
  for CharIndex := 1 to Length(Result) do
    if Result[CharIndex] = #9 then
      Result[CharIndex] := ' ';
end;

// Клавиши поля ввода: как в редакторе - стрелки, Home / End (с Shift -
// выделение, с Ctrl - по словам), Ctrl+A, Ctrl+C / Ctrl+Ins, Ctrl+X /
// Shift+Del, Ctrl+V / Shift+Ins, Ctrl+Z, Ctrl+Y - очистить,
// Ctrl+Down / Alt+Down - список прежних значений. False - не своя клавиша
function TFarView.DlgRowEditKey(AKey: Word; AShift, ACtrl,
  AAlt: Boolean): Boolean;
var
  SelFrom, SelTo, NewPos: Integer;
  HasSel: Boolean;
  SwapText: WideString;
  SwapPos: Integer;

  // Каретку в NewPos: с Shift - выделение от прежнего места
  procedure MoveCaret(ANewPos: Integer);
  begin
    with FDlgRows[FDlgRow] do
    begin
      if ANewPos < 0 then
        ANewPos := 0;
      if ANewPos > Length(Text) then
        ANewPos := Length(Text);
      if AShift then
      begin
        if Fresh then
        begin
          Anchor := 0;
          Pos := Length(Text);
        end
        else if Anchor < 0 then
          Anchor := Pos;
      end
      else
        Anchor := -1;
      Fresh := False;
      Typing := False;
      Pos := ANewPos;
    end;
  end;

  function WordLeft(AFrom: Integer): Integer;
  begin
    Result := AFrom;
    with FDlgRows[FDlgRow] do
    begin
      while (Result > 0) and FarDlgIsSep(Text[Result]) do
        Dec(Result);
      while (Result > 0) and not FarDlgIsSep(Text[Result]) do
        Dec(Result);
    end;
  end;

  function WordRight(AFrom: Integer): Integer;
  begin
    Result := AFrom;
    with FDlgRows[FDlgRow] do
    begin
      while (Result < Length(Text)) and not FarDlgIsSep(Text[Result + 1]) do
        Inc(Result);
      while (Result < Length(Text)) and FarDlgIsSep(Text[Result + 1]) do
        Inc(Result);
    end;
  end;

  procedure CopySel;
  begin
    // Поле пароля в буфер не копируется
    if FDlgRows[FDlgRow].Masked then
      Exit;
    if HasSel then
      FarCopyToClipboard(Handle, Copy(FDlgRows[FDlgRow].Text, SelFrom + 1,
        SelTo - SelFrom))
    else if FDlgRows[FDlgRow].Text <> '' then
      FarCopyToClipboard(Handle, FDlgRows[FDlgRow].Text);
  end;

  procedure PasteClip;
  var
    PasteText: WideString;
  begin
    if not FarClipboardHasText then
      Exit;
    PasteText := FarFirstLine(FarClipboardText);
    // Окно адреса FTP: ftp://user:password@host:port/dir в любом поле -
    // разбирается по полям
    if FtpEditPasteUrl(PasteText) then
      Exit;
    DlgRowSaveUndo(False);
    DlgRowInsert(PasteText);
  end;

begin
  Result := True;
  HasSel := DlgRowSel(FDlgRows[FDlgRow], SelFrom, SelTo);
  case AKey of
    VK_LEFT:
      with FDlgRows[FDlgRow] do
        if ACtrl then
          MoveCaret(WordLeft(Pos))
        else if HasSel and not AShift and not Fresh then
          MoveCaret(SelFrom)
        else
          MoveCaret(Pos - 1);
    VK_RIGHT:
      with FDlgRows[FDlgRow] do
        if ACtrl then
          MoveCaret(WordRight(Pos))
        else if HasSel and not AShift and not Fresh then
          MoveCaret(SelTo)
        else
          MoveCaret(Pos + 1);
    VK_HOME:
      MoveCaret(0);
    VK_END:
      MoveCaret(Length(FDlgRows[FDlgRow].Text));
    VK_BACK:
      begin
        DlgRowSaveUndo(True);
        if HasSel then
          DlgRowDeleteSel
        else
          with FDlgRows[FDlgRow] do
          begin
            Fresh := False;
            if ACtrl then
              NewPos := WordLeft(Pos)
            else
              NewPos := Pos - 1;
            if NewPos < 0 then
              NewPos := 0;
            Delete(Text, NewPos + 1, Pos - NewPos);
            Pos := NewPos;
          end;
      end;
    VK_DELETE:
      if AShift and not ACtrl then
      begin
        // Shift+Del - вырезать
        if HasSel and not FDlgRows[FDlgRow].Masked then
        begin
          CopySel;
          DlgRowSaveUndo(False);
          DlgRowDeleteSel;
        end;
      end
      else
      begin
        DlgRowSaveUndo(True);
        if HasSel then
          DlgRowDeleteSel
        else
          with FDlgRows[FDlgRow] do
          begin
            if ACtrl then
              NewPos := WordRight(Pos)
            else
              NewPos := Pos + 1;
            if NewPos > Length(Text) then
              NewPos := Length(Text);
            Delete(Text, Pos + 1, NewPos - Pos);
          end;
      end;
    VK_INSERT:
      if ACtrl and not AShift then
        CopySel
      else if AShift and not ACtrl then
        PasteClip;
    VK_DOWN:
      if (ACtrl or AAlt) and FDlgRows[FDlgRow].IsCombo then
        DlgDropOpen
      else
        Result := False;
  else
    if ACtrl and not AAlt and (AKey = Ord('A')) then
      with FDlgRows[FDlgRow] do
      begin
        Fresh := False;
        Anchor := 0;
        Pos := Length(Text);
        Typing := False;
      end
    else if ACtrl and not AAlt and (AKey = Ord('C')) then
      CopySel
    else if ACtrl and not AAlt and (AKey = Ord('X')) then
    begin
      if HasSel and not FDlgRows[FDlgRow].Masked then
      begin
        CopySel;
        DlgRowSaveUndo(False);
        DlgRowDeleteSel;
      end;
    end
    else if ACtrl and not AAlt and (AKey = Ord('V')) then
      PasteClip
    else if ACtrl and not AAlt and (AKey = Ord('Z')) then
      // Отмена последней правки (повторное Ctrl+Z - возврат)
      with FDlgRows[FDlgRow] do
      begin
        SwapText := Text;
        SwapPos := Pos;
        Text := UndoText;
        Pos := UndoPos;
        UndoText := SwapText;
        UndoPos := SwapPos;
        if Pos > Length(Text) then
          Pos := Length(Text);
        Fresh := False;
        Anchor := -1;
        Typing := False;
      end
    else if ACtrl and not AAlt and (AKey = Ord('Y')) then
    begin
      DlgRowSaveUndo(False);
      with FDlgRows[FDlgRow] do
      begin
        Text := '';
        Pos := 0;
        Fresh := False;
        Anchor := -1;
      end;
    end
    else
      Result := False;
  end;
end;

// Открыть список прежних значений поля с фокусом; выбрано - текущее
// значение, если оно есть в списке
procedure TFarView.DlgDropOpen;
var
  HistIndex: Integer;
begin
  if not DlgRowIsEdit or not FDlgRows[FDlgRow].IsCombo then
    Exit;
  if Length(FDlgRows[FDlgRow].History) = 0 then
  begin
    Status(FarProduct + ': список прежних значений пуст');
    Exit;
  end;
  FDlgDrop := FDlgRow;
  FDlgDropIndex := 0;
  FDlgDropTop := 0;
  with FDlgRows[FDlgRow] do
    for HistIndex := 0 to High(History) do
      if History[HistIndex] = Text then
      begin
        FDlgDropIndex := HistIndex;
        Break;
      end;
  Invalidate;
end;

// Выбранное в списке - в поле (как нетронутый текст: ввод заменит его)
procedure TFarView.DlgDropChoose;
begin
  if FDlgDrop < 0 then
    Exit;
  FDlgRow := FDlgDrop;
  FDlgFocus := -1;
  with FDlgRows[FDlgDrop] do
    if (FDlgDropIndex >= 0) and (FDlgDropIndex <= High(History)) then
    begin
      UndoText := Text;
      UndoPos := Pos;
      Typing := False;
      Text := History[FDlgDropIndex];
      Pos := Length(Text);
      Scroll := 0;
      Anchor := -1;
      Fresh := True;
    end;
  FDlgDrop := -1;
  Invalidate;
end;

// Del в списке - убрать значение из прежних
procedure TFarView.DlgDropDelete;
var
  HistIndex: Integer;
begin
  if FDlgDrop < 0 then
    Exit;
  with FDlgRows[FDlgDrop] do
  begin
    if (FDlgDropIndex < 0) or (FDlgDropIndex > High(History)) then
      Exit;
    for HistIndex := FDlgDropIndex to High(History) - 1 do
      History[HistIndex] := History[HistIndex + 1];
    SetLength(History, Length(History) - 1);
    if FDlgDropIndex > High(History) then
      FDlgDropIndex := High(History);
  end;
  DlgHistoryStore(FDlgDrop);
  if Length(FDlgRows[FDlgDrop].History) = 0 then
    FDlgDrop := -1;
end;

// Список прежних значений строки - обратно владельцу (поиск: маски, текст)
procedure TFarView.DlgHistoryStore(ARowIndex: Integer);
var
  HistIndex: Integer;
  Target: TFarNames;
begin
  if (ARowIndex < 0) or (ARowIndex > High(FDlgRows)) then
    Exit;
  SetLength(Target, Length(FDlgRows[ARowIndex].History));
  for HistIndex := 0 to High(Target) do
    Target[HistIndex] := FDlgRows[ARowIndex].History[HistIndex];
  if FDlgKind = fdFind then
  begin
    if ARowIndex = 0 then
      FFindMaskHist := Target
    else if ARowIndex = 1 then
      FFindTextHist := Target;
  end;
end;

// Клавиши открытого списка: стрелки, PgUp / PgDn, Home / End, Enter -
// выбрать, Del - убрать значение, Esc - закрыть. Прочие - закрыть список
// и отдать клавишу полю
function TFarView.DlgDropKey(AKey: Word; AShift, ACtrl,
  AAlt: Boolean): Boolean;
var
  ItemCount: Integer;
begin
  Result := True;
  ItemCount := Length(FDlgRows[FDlgDrop].History);
  case AKey of
    VK_ESCAPE, VK_F10:
      FDlgDrop := -1;
    VK_RETURN:
      DlgDropChoose;
    VK_UP:
      if ACtrl or AAlt then
        FDlgDrop := -1
      else if FDlgDropIndex > 0 then
        Dec(FDlgDropIndex);
    VK_DOWN:
      if ACtrl or AAlt then
        FDlgDrop := -1
      else if FDlgDropIndex < ItemCount - 1 then
        Inc(FDlgDropIndex);
    VK_PRIOR:
      begin
        Dec(FDlgDropIndex, FarDlgDropRows - 1);
        if FDlgDropIndex < 0 then
          FDlgDropIndex := 0;
      end;
    VK_NEXT:
      begin
        Inc(FDlgDropIndex, FarDlgDropRows - 1);
        if FDlgDropIndex > ItemCount - 1 then
          FDlgDropIndex := ItemCount - 1;
      end;
    VK_HOME:
      FDlgDropIndex := 0;
    VK_END:
      FDlgDropIndex := ItemCount - 1;
    VK_DELETE:
      DlgDropDelete;
  else
    FDlgDrop := -1;
    Result := DlgRowsKey(AKey, AShift, ACtrl, AAlt);
  end;
  Invalidate;
end;

// Список прежних значений под полем (не влезает - над ним), рамкой
procedure TFarView.DrawDialogDrop;
var
  FieldRow, ListLeft, ListW, ItemIndex, RowIndex, ItemCount: Integer;
  ItemText: WideString;
  Fore, Back: TColor;
  FrameRectPx: TRect;
begin
  if (FDlgDrop < 0) or (FDlgDrop > High(FDlgRows)) then
    Exit;
  ItemCount := Length(FDlgRows[FDlgDrop].History);
  if ItemCount = 0 then
    Exit;
  FieldRow := FDlgRowsTop + FDlgDrop;
  ListLeft := FDlgRowsLeft;
  ListW := FDlgRowsW;
  FDlgDropH := ItemCount;
  if FDlgDropH > FarDlgDropRows then
    FDlgDropH := FarDlgDropRows;
  // Строки списка + рамка сверху и снизу
  if FieldRow + 1 + FDlgDropH + 2 <= PanelHeight then
    FDlgDropRow := FieldRow + 2
  else
    FDlgDropRow := FieldRow - FDlgDropH - 1;
  if FDlgDropRow < 1 then
    FDlgDropRow := 1;
  if FDlgDropIndex < FDlgDropTop then
    FDlgDropTop := FDlgDropIndex;
  if FDlgDropIndex >= FDlgDropTop + FDlgDropH then
    FDlgDropTop := FDlgDropIndex - FDlgDropH + 1;
  if FDlgDropTop > ItemCount - FDlgDropH then
    FDlgDropTop := ItemCount - FDlgDropH;
  if FDlgDropTop < 0 then
    FDlgDropTop := 0;
  for RowIndex := FDlgDropRow - 1 to FDlgDropRow + FDlgDropH do
    FillCells(ListLeft, RowIndex, ListW, FPal[fpMenuBack]);
  FrameRectPx := Rect(ListLeft * FCellW + FCellW div 2,
    (FDlgDropRow - 1) * FCellH + FCellH div 2,
    (ListLeft + ListW - 1) * FCellW + FCellW div 2,
    (FDlgDropRow + FDlgDropH) * FCellH + FCellH div 2);
  with FBuffer.Canvas do
  begin
    Pen.Color := FPal[fpMenuFrame];
    MoveTo(FrameRectPx.Left, FrameRectPx.Top);
    LineTo(FrameRectPx.Right, FrameRectPx.Top);
    LineTo(FrameRectPx.Right, FrameRectPx.Bottom);
    LineTo(FrameRectPx.Left, FrameRectPx.Bottom);
    LineTo(FrameRectPx.Left, FrameRectPx.Top);
  end;
  // Значения выше / ниже видимых - стрелки на рамке
  if FDlgDropTop > 0 then
    PutText(ListLeft + ListW - 3, FDlgDropRow - 1, 1, '^',
      FPal[fpMenuHotkey], FPal[fpMenuBack]);
  if FDlgDropTop + FDlgDropH < ItemCount then
    PutText(ListLeft + ListW - 3, FDlgDropRow + FDlgDropH, 1, 'v',
      FPal[fpMenuHotkey], FPal[fpMenuBack]);
  for RowIndex := 0 to FDlgDropH - 1 do
  begin
    ItemIndex := FDlgDropTop + RowIndex;
    if ItemIndex >= ItemCount then
      Break;
    Fore := FPal[fpMenuText];
    if ItemIndex = FDlgDropIndex then
      Back := FPal[fpMenuCursorBack]
    else
      Back := FPal[fpMenuBack];
    FillCells(ListLeft + 1, FDlgDropRow + RowIndex, ListW - 2, Back);
    ItemText := FarFitName(FDlgRows[FDlgDrop].History[ItemIndex], ListW - 4);
    PutText(ListLeft + 2, FDlgDropRow + RowIndex, ListW - 4, ItemText, Fore,
      Back);
  end;
end;

// Щелчок при открытом списке: по значению - выбрать, по стрелке поля -
// закрыть. False - щелчок мимо (список закроется, щелчок пойдёт окну)
function TFarView.DlgDropMouse(AX, AY: Integer): Boolean;
var
  ClickRow, ClickCol: Integer;
begin
  Result := False;
  ClickRow := AY div FCellH;
  ClickCol := AX div FCellW;
  if (ClickRow = FDlgRowsTop + FDlgDrop) and
     (ClickCol = FDlgRowsLeft + FDlgRowsW - 1) then
  begin
    FDlgDrop := -1;
    Result := True;
    Exit;
  end;
  if (ClickCol >= FDlgRowsLeft) and (ClickCol < FDlgRowsLeft + FDlgRowsW) and
     (ClickRow >= FDlgDropRow - 1) and (ClickRow <= FDlgDropRow + FDlgDropH) then
  begin
    Result := True;
    if (ClickRow >= FDlgDropRow) and (ClickRow < FDlgDropRow + FDlgDropH) and
       (FDlgDropTop + ClickRow - FDlgDropRow <=
        High(FDlgRows[FDlgDrop].History)) then
    begin
      FDlgDropIndex := FDlgDropTop + ClickRow - FDlgDropRow;
      DlgDropChoose;
    end;
  end;
end;

// Протяжка мышью по полю - выделение от места нажатия
procedure TFarView.DlgRowsMouseMove(AX: Integer);
var
  ClickCol, NewPos: Integer;
begin
  if (FDlgDragRow <> FDlgRow) or not DlgRowIsEdit then
    Exit;
  ClickCol := AX div FCellW;
  with FDlgRows[FDlgRow] do
  begin
    NewPos := Scroll + ClickCol - DlgRowFieldLeft(FDlgRow);
    if NewPos < 0 then
      NewPos := 0;
    if NewPos > Length(Text) then
      NewPos := Length(Text);
    if NewPos <> Pos then
    begin
      if Anchor < 0 then
        Anchor := Pos;
      Pos := NewPos;
      Fresh := False;
      Typing := False;
      Invalidate;
    end;
  end;
end;

// Двойной щелчок по полю - выделить слово под кареткой
procedure TFarView.DlgRowsDblClick;
var
  WordFrom, WordTo: Integer;
begin
  FDlgDragRow := -1;
  with FDlgRows[FDlgRow] do
  begin
    WordFrom := Pos;
    WordTo := Pos;
    while (WordFrom > 0) and not FarDlgIsSep(Text[WordFrom]) do
      Dec(WordFrom);
    while (WordTo < Length(Text)) and not FarDlgIsSep(Text[WordTo + 1]) do
      Inc(WordTo);
    if WordTo = WordFrom then
      Exit;
    Fresh := False;
    Typing := False;
    Anchor := WordFrom;
    Pos := WordTo;
  end;
  Invalidate;
end;

// Смена значения строки выбора (строка формата - ещё и расширение имени)
procedure FarDlgChoose(var ARow: TFarDlgRow; ANewIndex: Integer);
begin
  if ANewIndex < 0 then
    ANewIndex := 0;
  if ANewIndex > High(ARow.Values) then
    ANewIndex := High(ARow.Values);
  ARow.Index := ANewIndex;
end;

function TFarView.DlgRowsKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  ButtonCount, RowCount, OldIndex: Integer;
  InEdit, InChoice: Boolean;
begin
  Result := True;
  // Открыт список поля - клавиши ему
  if FDlgDrop >= 0 then
  begin
    Result := DlgDropKey(AKey, AShift, ACtrl, AAlt);
    Exit;
  end;
  ButtonCount := Length(FDlgButtons);
  RowCount := Length(FDlgRows);
  InEdit := DlgRowIsEdit;
  // Поле ввода: клавиши правки как в редакторе
  if InEdit and DlgRowEditKey(AKey, AShift, ACtrl, AAlt) then
  begin
    Invalidate;
    Exit;
  end;
  InChoice := (FDlgRow >= 0) and not InEdit;
  OldIndex := -1;
  if InChoice then
    OldIndex := FDlgRows[FDlgRow].Index;
  case AKey of
    VK_ESCAPE, VK_F10:
      // Окно Warning F5 / F6 / распаковки: Esc - Cancel
      if (FDlgKind in [fdOverwrite, fdOverRename]) and
         (Length(FDlgButtons) > 0) then
        DlgActivate(High(FDlgButtons))
      else
        DlgClose;
    VK_RETURN:
      if FDlgRow >= 0 then
        DlgActivate(0)
      else
        DlgActivate(FDlgFocus);
    VK_SPACE:
      if InChoice then
        // Пробел - следующее значение по кругу
        with FDlgRows[FDlgRow] do
          Index := (Index + 1) mod Length(Values)
      else if FDlgRow < 0 then
        DlgActivate(FDlgFocus)
      else
        Result := False;  // пробел - символ поля ввода (WM_CHAR)
    VK_TAB, VK_UP, VK_DOWN:
      // Разделители фокуса не получают - мимо них
      repeat
      if (AKey = VK_UP) or ((AKey = VK_TAB) and AShift) then
      begin
        if FDlgRow > 0 then
          Dec(FDlgRow)
        else if FDlgRow = 0 then
        begin
          FDlgRow := -1;
          FDlgFocus := ButtonCount - 1;
        end
        else if FDlgFocus > 0 then
          Dec(FDlgFocus)
        else
        begin
          FDlgRow := RowCount - 1;
          FDlgFocus := -1;
        end;
      end
      else
      begin
        if (FDlgRow >= 0) and (FDlgRow < RowCount - 1) then
          Inc(FDlgRow)
        else if FDlgRow >= 0 then
        begin
          FDlgRow := -1;
          FDlgFocus := 0;
        end
        else if FDlgFocus < ButtonCount - 1 then
          Inc(FDlgFocus)
        else
        begin
          FDlgRow := 0;
          FDlgFocus := -1;
        end;
      end;
      until (FDlgRow < 0) or not FDlgRows[FDlgRow].IsSep;
    VK_LEFT, VK_RIGHT:
      if InChoice then
      begin
        if AKey = VK_LEFT then
          FarDlgChoose(FDlgRows[FDlgRow], FDlgRows[FDlgRow].Index - 1)
        else
          FarDlgChoose(FDlgRows[FDlgRow], FDlgRows[FDlgRow].Index + 1);
      end
      else if ButtonCount > 0 then
      begin
        if AKey = VK_LEFT then
          FDlgFocus := (FDlgFocus + ButtonCount - 1) mod ButtonCount
        else
          FDlgFocus := (FDlgFocus + 1) mod ButtonCount;
      end;
    VK_HOME, VK_END:
      if InChoice then
      begin
        if AKey = VK_HOME then
          FarDlgChoose(FDlgRows[FDlgRow], 0)
        else
          FarDlgChoose(FDlgRows[FDlgRow], MaxInt);
      end;
  else
    if ACtrl or AAlt then
      Result := True   // сочетания в окне никуда не отдаём (ярлыки меню)
    else
      Result := False; // буквы, цифры - символы поля ввода (WM_CHAR)
  end;
  // Сменился формат архива - расширение в имени
  if InChoice and (FDlgKind = fdArcAdd) and (FDlgRow = 1) and
     (FDlgRows[FDlgRow].Index <> OldIndex) then
    ArcAddFormatChanged(OldIndex);
  Invalidate;
end;

// Щелчок по строке полей: фокус на неё; по значению выбора - выбрать его,
// по полю ввода - каретку туда
procedure TFarView.DlgRowsMouse(AX, AY: Integer);
var
  RowIndex, ValueIndex, ClickCol, OldIndex, ValueCol, FieldLeft: Integer;
begin
  RowIndex := AY div FCellH - FDlgRowsTop;
  if (RowIndex < 0) or (RowIndex > High(FDlgRows)) or
     FDlgRows[RowIndex].IsSep then
    Exit;
  FDlgRow := RowIndex;
  FDlgFocus := -1;
  ClickCol := AX div FCellW;
  FieldLeft := DlgRowFieldLeft(RowIndex);
  with FDlgRows[RowIndex] do
    if IsCheck then
      Index := 1 - Index
    else if IsChoice then
    begin
      OldIndex := Index;
      for ValueIndex := 0 to High(Values) do
      begin
        ValueCol := DlgChoiceCol(FDlgRows[RowIndex], ValueIndex);
        if (ClickCol >= ValueCol) and
           (ClickCol < ValueCol + Length(Values[ValueIndex]) + 2) then
          Index := ValueIndex;
      end;
      if (FDlgKind = fdArcAdd) and (RowIndex = 1) and (Index <> OldIndex) then
        ArcAddFormatChanged(OldIndex);
    end
    else if IsCombo and (ClickCol = FDlgRowsLeft + FDlgRowsW - 1) then
      // Стрелка поля - список прежних значений
      DlgDropOpen
    else if ClickCol >= FieldLeft then
    begin
      // С Shift - выделение от прежнего места каретки
      if GetKeyState(VK_SHIFT) < 0 then
      begin
        if Fresh then
          Anchor := 0
        else if Anchor < 0 then
          Anchor := Pos;
      end
      else
        Anchor := -1;
      Fresh := False;
      Typing := False;
      Pos := Scroll + ClickCol - FieldLeft;
      if Pos > Length(Text) then
        Pos := Length(Text);
      FDlgDragRow := RowIndex;
    end;
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Shift+F1: упаковка выделенного (или файла под курсором) в ZIP / 7z
//  (7z.exe a). Архив - в папку панели, если в имени нет своего пути
// ---------------------------------------------------------------------------

procedure TFarView.StartArcAdd;
var
  Panel: TFarPanel;
  Names: TFarNames;
  BaseName, Subject, ParentDir: WideString;
  ItemIndex: Integer;
begin
  if ArcBlocked then
    Exit;
  Panel := ActivePanel;
  if Panel.Path = '' then
    Exit;
  Names := CollectNames(False);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  // Имя архива: один элемент - его имя (у файла - без расширения), иначе -
  // имя папки панели
  BaseName := '';
  if Length(Names) = 1 then
  begin
    BaseName := Names[0];
    ItemIndex := Panel.IndexOfName(Names[0]);
    if (ItemIndex >= 0) and not Panel.FItems[ItemIndex].IsDir and
       (FarNameExt(BaseName) <> '') then
      SetLength(BaseName, Length(BaseName) - Length(FarNameExt(BaseName)) - 1);
  end;
  if BaseName = '' then
  begin
    ParentDir := FarParentOf(Panel.Path, BaseName);
    if ParentDir = '' then
      BaseName := '';   // корень диска
  end;
  if BaseName = '' then
    BaseName := 'archive';
  if (FArcAddFormat < 0) or (FArcAddFormat > High(FarArcAddExts)) then
    FArcAddFormat := 0;
  if (FArcAddLevel < 0) or (FArcAddLevel > High(FarArcAddLevels)) then
    FArcAddLevel := 3;
  if Length(Names) = 1 then
    Subject := '"' + FarFitName(Names[0], 40) + '"'
  else
    Subject := IntToStr(Length(Names)) + ' items';
  DlgOpen(fdArcAdd, 'Add to archive', ['Add ' + Subject + ' to archive:'],
    False, False, False, '', ['Add', 'Cancel']);
  DlgAddRow('Archive:', False, False,
    BaseName + WideString(FarArcAddExts[FArcAddFormat]), [], 0);
  DlgAddRow('Format:', True, False, '', ['ZIP', '7z'], FArcAddFormat);
  DlgAddRow('Level:', True, False, '', ['Store', 'Fastest', 'Fast', 'Normal',
    'Maximum', 'Ultra'], FArcAddLevel);
  DlgAddRow('Password:', False, True, '', [], 0);
  DlgAddRow('Confirm:', False, True, '', [], 0);
  FDlgRow := 0;
end;

// Формат сменился: имя кончается на прежнее расширение - заменить
procedure TFarView.ArcAddFormatChanged(AOldFormat: Integer);
var
  OldExt, NewExt: WideString;
  NewFormat: Integer;
begin
  if (Length(FDlgRows) < 2) or (AOldFormat < 0) or
     (AOldFormat > High(FarArcAddExts)) then
    Exit;
  NewFormat := FDlgRows[1].Index;
  OldExt := FarArcAddExts[AOldFormat];
  NewExt := FarArcAddExts[NewFormat];
  with FDlgRows[0] do
    if (Length(Text) > Length(OldExt)) and FarSameName(Copy(Text,
       Length(Text) - Length(OldExt) + 1, MaxInt), OldExt) then
    begin
      Text := Copy(Text, 1, Length(Text) - Length(OldExt)) + NewExt;
      Pos := Length(Text);
      Fresh := False;
    end;
end;

// [ Add ]: проверить поля, закрыть окно, запустить 7z.exe a
procedure TFarView.ArcAddConfirm;
var
  Panel: TFarPanel;
  Name, Password, Confirm, Target, TempDir: WideString;
  FormatIndex, LevelIndex, CharIndex: Integer;
  TempBuffer: array[0..MAX_PATH] of WideChar;
  TempLen: DWORD;
  Attr: DWORD;

  procedure FocusRow(ARow: Integer; const AMessage: string);
  begin
    FDlgRow := ARow;
    FDlgFocus := -1;
    Status(FarProduct + ': ' + AMessage);
    Invalidate;
  end;

begin
  Name := FarTrimW(FDlgRows[0].Text);
  FormatIndex := FDlgRows[1].Index;
  LevelIndex := FDlgRows[2].Index;
  Password := FDlgRows[3].Text;
  Confirm := FDlgRows[4].Text;
  if Name = '' then
  begin
    FocusRow(0, 'нет имени архива');
    Exit;
  end;
  if Password <> Confirm then
  begin
    FocusRow(4, 'пароль и повтор не совпадают');
    Exit;
  end;
  for CharIndex := 1 to Length(Password) do
  begin
    // В командной строке 7-Zip кавычку в пароль не передать
    if Password[CharIndex] = '"' then
    begin
      FocusRow(3, 'кавычка " в пароле не допускается');
      Exit;
    end;
    // ZIP (AES-256): 7-Zip берёт пароль только из символов ASCII
    if (FormatIndex = 0) and (Ord(Password[CharIndex]) > 126) then
    begin
      FocusRow(3, 'пароль ZIP - только латиница, цифры и знаки ASCII ' +
        '(с кириллицей - формат 7z)');
      Exit;
    end;
  end;
  Panel := ActivePanel;
  Target := FarFullPath(Panel.Path, Name);
  if FarNameExt(Target) = '' then
    Target := Target + WideString(FarArcAddExts[FormatIndex]);
  Attr := FarGetAttributes(PWideChar(Target));
  if (Attr <> FarInvalidAttr) and (Attr and FILE_ATTRIBUTE_DIRECTORY <> 0) then
  begin
    FocusRow(0, 'это имя папки');
    Exit;
  end;
  if FArcProc <> nil then
  begin
    FocusRow(0, 'идёт работа с архивом - подождите');
    Exit;
  end;
  TempLen := FarGetTempPath(MAX_PATH + 1, TempBuffer);
  if (TempLen = 0) or (TempLen > MAX_PATH) then
  begin
    FocusRow(0, 'нет временной папки Windows');
    Exit;
  end;
  TempDir := FarWithSlash(PWideChar(@TempBuffer[0])) + FarArcTempDir +
    FarSep + 'add_' + IntToHex(GetTickCount, 8) + FarSep;
  // Всё верно: выбор формата и уровня - на следующий раз
  FArcAddFormat := FormatIndex;
  FArcAddLevel := LevelIndex;
  DlgClose;
  FArcAction := aaAdd;
  FArcJobPanel := FActive;
  FArcJobFile := Target;
  FArcJobTitle := '';
  FArcJobStart := Panel.Path;
  FArcJobPrefix := '';
  FArcJobNames := FDlgNames;
  FArcJobDest := Panel.Path;
  FArcJobPassword := Password;
  FArcJobFormat := FormatIndex;
  FArcJobLevel := FarArcAddLevels[LevelIndex];
  FArcJobExists := Attr <> FarInvalidAttr;
  FArcJobTemp := TempDir;
  FArcAddPercent := -1;
  FDlgNames := nil;
  ArcRun;
end;

// Ход распаковки / упаковки - из вывода 7z.exe -bsp1 ('  42% 3 - имя'):
// последний процент и имя файла - в окно хода и в строку состояния
procedure TFarView.ArcAddProgress;
var
  Percent: Integer;
  FileName: string;
  Verb: string;
begin
  if not FarParse7zProgress(FProcRaw, Percent, FileName) then
    Exit;
  if (FileName <> '') and (FArcProgress <> nil) then
    FArcProgress.SetLine2(UTF8Decode(FileName));
  if Percent = FArcAddPercent then
    Exit;
  FArcAddPercent := Percent;
  if FArcProgress <> nil then
    FArcProgress.SetPercent(Percent);
  case FArcAction of
    aaAdd, aaPut:
      Verb := 'упаковка';
    aaDelete:
      Verb := 'удаление из архива';
    aaRename:
      Verb := 'переименование в архиве';
  else
    Verb := 'распаковка';
  end;
  Status(FarProduct + ': ' + Verb + ' ' + IntToStr(Percent) + '% (Ctrl+Break - ' +
    'прервать)');
end;

// ---------------------------------------------------------------------------
//  Раскраска файлов и меню Options (F9)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
//  Alt+F7: поиск файлов (FarFind - обход в своём потоке). Окно Find file
//  (маски, текст, кодировка, флажки, где искать), затем окно найденного
//  поверх панелей: папка - строкой, под ней файлы (дата, размер, имя).
//  Enter / Go to - панель на найденный файл; F4 - файл в редактор (FAR -
//  одной панелью, редактор рядом), окно найденного остаётся; Esc - стоп,
//  потом закрыть; New search / Alt+F7 - снова окно Find file
// ---------------------------------------------------------------------------

procedure TFarView.DlgAddCheck(const ACaption: WideString; AChecked: Boolean);
var
  RowIndex: Integer;
begin
  // Флажок - выбор из двух значений (0 - снят, 1 - стоит), рисуется [x]
  if AChecked then
    DlgAddRow(ACaption, True, False, '', ['off', 'on'], 1)
  else
    DlgAddRow(ACaption, True, False, '', ['off', 'on'], 0);
  RowIndex := High(FDlgRows);
  FDlgRows[RowIndex].IsCheck := True;
end;

procedure TFarView.StartFind;
var
  Panel: TFarPanel;
begin
  Panel := ActivePanel;
  if Panel.IsArchive then
  begin
    Status(FarProduct + ': поиск в архиве пока не делается - выйдите из архива');
    Exit;
  end;
  if Panel.Path = '' then
    Exit;
  if FFindMask = '' then
    FFindMask := '*.*';
  DlgOpen(fdFind, 'Find file', ['Search in ' + FarFitPath(Panel.Path, 50)],
    False, False, False, '', ['Find', 'Cancel']);
  DlgAddCombo('Masks:', FFindMask, FFindMaskHist);
  DlgAddCombo('Text:', FFindText, FFindTextHist);
  DlgAddRow('Code page:', True, False, '', ['All', 'ANSI', 'OEM', 'UTF-8',
    'UTF-16'], FFindCodePage);
  DlgAddCheck('Case sensitive', FFindCase);
  DlgAddCheck('Whole words', FFindWhole);
  DlgAddCheck('Search for folders', FFindFolders);
  DlgAddRow('Area:', True, False, '', ['With subfolders', 'This folder',
    'Whole drive'], FFindArea);
  FDlgRow := 0;
end;

// [ Find ]: поля - в память (и в editor.ini при закрытии FAR), окно -
// закрыть, начать поиск
procedure TFarView.FindConfirm;
var
  Options: TFarFindOptions;
  Panel: TFarPanel;
begin
  if Length(FDlgRows) < 7 then
    Exit;
  FFindMask := FarTrimW(FDlgRows[0].Text);
  if FFindMask = '' then
    FFindMask := '*.*';
  FFindText := FDlgRows[1].Text;
  FarHistoryPush(FFindMaskHist, FFindMask, FarFindHistoryMax);
  FarHistoryPush(FFindTextHist, FFindText, FarFindHistoryMax);
  FFindCodePage := FDlgRows[2].Index;
  FFindCase := FDlgRows[3].Index = 1;
  FFindWhole := FDlgRows[4].Index = 1;
  FFindFolders := FDlgRows[5].Index = 1;
  FFindArea := FDlgRows[6].Index;
  DlgClose;
  Panel := ActivePanel;
  Options.Root := Panel.Path;
  if FFindArea = 2 then
    Options.Root := FarRootOf(Panel.Path);
  Options.Masks := FFindMask;
  Options.Text := FFindText;
  Options.CodePage := TFarFindCodePage(FFindCodePage);
  Options.CaseSensitive := FFindCase;
  Options.WholeWords := FFindWhole;
  Options.Folders := FFindFolders;
  Options.Recursive := FFindArea <> 1;
  FindBegin(Options);
end;

procedure TFarView.FindBegin(const AOptions: TFarFindOptions);
begin
  FindStopThread;
  FFindOptions := AOptions;
  SetLength(FFindItems, 0);
  SetLength(FFindRows, 0);
  FFindCursor := -1;
  FFindTop := 0;
  FFindFocus := -1;
  FFindDone := False;
  FFindOpen := True;
  FFindSuspended := False;
  FFindThread := TFarFindThread.Create(AOptions);
  if FFindTimer = nil then
  begin
    FFindTimer := TTimer.Create(Self);
    FFindTimer.Interval := 150;
    FFindTimer.OnTimer := FindTick;
  end;
  FFindTimer.Enabled := True;
  Invalidate;
end;

// Остановить поток и освободить (ждёт его конца)
procedure TFarView.FindStopThread;
begin
  if FFindTimer <> nil then
    FFindTimer.Enabled := False;
  if FFindThread <> nil then
  begin
    FFindThread.Cancel;
    FFindThread.WaitFor;
    FindTakeFound;
    FFindThread.Free;
    FFindThread := nil;
  end;
  FFindDone := True;
end;

procedure TFarView.FindQuit;
begin
  FindStopThread;
  FFindOpen := False;
  FFindSuspended := False;
  SetLength(FFindItems, 0);
  SetLength(FFindRows, 0);
  Invalidate;
end;

// Найденное потоком - в список: новая папка - строкой-заголовком
procedure TFarView.FindTakeFound;
var
  OldCount, ItemIdx, RowCount: Integer;
  LastDir: WideString;
begin
  if FFindThread = nil then
    Exit;
  OldCount := Length(FFindItems);
  if FFindThread.TakeFound(FFindItems) = 0 then
    Exit;
  LastDir := '';
  if OldCount > 0 then
    LastDir := FFindItems[OldCount - 1].Dir;
  RowCount := Length(FFindRows);
  SetLength(FFindRows, RowCount + 2 * (Length(FFindItems) - OldCount));
  for ItemIdx := OldCount to High(FFindItems) do
  begin
    if FFindItems[ItemIdx].Dir <> LastDir then
    begin
      LastDir := FFindItems[ItemIdx].Dir;
      FFindRows[RowCount].IsHeader := True;
      FFindRows[RowCount].Item := ItemIdx;
      Inc(RowCount);
    end;
    FFindRows[RowCount].IsHeader := False;
    FFindRows[RowCount].Item := ItemIdx;
    Inc(RowCount);
  end;
  SetLength(FFindRows, RowCount);
  // Первый найденный - под курсор
  if FFindCursor < 0 then
    FindMove(1);
end;

procedure TFarView.FindTick(Sender: TObject);
begin
  if FFindThread = nil then
  begin
    FFindTimer.Enabled := False;
    Exit;
  end;
  FindTakeFound;
  if FFindThread.Finished then
  begin
    FindTakeFound;
    FFindTimer.Enabled := False;
    FFindDone := True;
  end;
  Invalidate;
end;

// Строк списка в окне
function TFarView.FindListRows: Integer;
begin
  Result := PanelHeight - 6;
  if Result < 1 then
    Result := 1;
end;

// Курсор на ADelta строк (заголовки папок пропускаются)
procedure TFarView.FindMove(ADelta: Integer);
var
  Target, Step: Integer;
begin
  if Length(FFindRows) = 0 then
    Exit;
  Target := FFindCursor + ADelta;
  if Target < 0 then
    Target := 0;
  if Target > High(FFindRows) then
    Target := High(FFindRows);
  if ADelta >= 0 then
    Step := 1
  else
    Step := -1;
  while (Target >= 0) and (Target <= High(FFindRows)) and
        FFindRows[Target].IsHeader do
    Inc(Target, Step);
  // У края - в другую сторону
  if (Target < 0) or (Target > High(FFindRows)) then
  begin
    Target := FFindCursor;
    if (Target < 0) or (Target > High(FFindRows)) or
       FFindRows[Target].IsHeader then
    begin
      Target := 0;
      while (Target <= High(FFindRows)) and FFindRows[Target].IsHeader do
        Inc(Target);
      if Target > High(FFindRows) then
        Exit;
    end;
  end;
  FFindCursor := Target;
  // Видимость; заголовок папки над первым файлом - тоже
  if FFindCursor < FFindTop then
    FFindTop := FFindCursor;
  if (FFindTop > 0) and (FFindCursor = FFindTop) and
     FFindRows[FFindTop - 1].IsHeader then
    Dec(FFindTop);
  if FFindCursor >= FFindTop + FindListRows then
    FFindTop := FFindCursor - FindListRows + 1;
end;

// Файл под курсором; нет - False
function TFarView.FindCurrent(var AItem: TFarFindItem): Boolean;
begin
  Result := (FFindCursor >= 0) and (FFindCursor <= High(FFindRows)) and
    not FFindRows[FFindCursor].IsHeader;
  if Result then
    AItem := FFindItems[FFindRows[FFindCursor].Item];
end;

// Go to: панель - в папку найденного, курсор на него; окно закрывается
procedure TFarView.FindGoTo;
var
  Item: TFarFindItem;
begin
  if not FindCurrent(Item) then
    Exit;
  FindQuit;
  ChangeDir(ActivePanel, Item.Dir, Item.Name);
end;

// F4: файл в редактор (как F4 в панели), окно найденного остаётся
procedure TFarView.FindEdit;
var
  Item: TFarFindItem;
begin
  if not FindCurrent(Item) then
    Exit;
  if Item.IsDir then
  begin
    Status(FarProduct + ': это папка - Enter перейдёт в неё');
    Exit;
  end;
  OpenEditor(Item.Dir + Item.Name);
  // Редактор открылся - окно найденного спрятать до его закрытия
  if (FEditor <> nil) and FarSameName(FEditor.FileName, Item.Dir + Item.Name) then
  begin
    FFindOpen := False;
    FFindSuspended := True;
  end;
end;

// F3 в окне найденного: просмотр файла под курсором
procedure TFarView.FindView;
var
  Item: TFarFindItem;
begin
  if not FindCurrent(Item) then
    Exit;
  if Item.IsDir then
  begin
    Status(FarProduct + ': это папка - Enter перейдёт в неё');
    Exit;
  end;
  OpenViewer(Item.Dir + Item.Name);
  if (FViewer <> nil) and FarSameName(FViewer.FileName, Item.Dir + Item.Name) then
  begin
    FFindOpen := False;
    FFindSuspended := True;
  end;
end;

// Кнопки окна найденного: New search, Go to, Edit, Stop / Cancel
procedure TFarView.FindButton(AIndex: Integer);
begin
  case AIndex of
    0: StartFind;
    1: FindGoTo;
    2: FindEdit;
    3: if not FFindDone then
         FindStopThread
       else
         FindQuit;
  end;
  Invalidate;
end;

function TFarView.FindKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
begin
  Result := True;
  if AAlt and (AKey = VK_F7) then
  begin
    StartFind;
    Exit;
  end;
  case AKey of
    VK_ESCAPE, VK_F10:
      if not FFindDone then
        FindStopThread
      else
        FindQuit;
    VK_CANCEL:                      // Ctrl+Break - остановить
      FindStopThread;
    VK_UP:
      FindMove(-1);
    VK_DOWN:
      FindMove(1);
    VK_PRIOR:
      FindMove(-(FindListRows - 1));
    VK_NEXT:
      FindMove(FindListRows - 1);
    VK_HOME:
      begin
        FFindCursor := -1;
        FFindTop := 0;
        FindMove(1);
      end;
    VK_END:
      FindMove(Length(FFindRows));
    VK_TAB, VK_LEFT, VK_RIGHT:
      begin
        // Фокус: список -> кнопки по кругу
        if (AKey = VK_LEFT) or ((AKey = VK_TAB) and AShift) then
          Dec(FFindFocus)
        else
          Inc(FFindFocus);
        if FFindFocus > 3 then
          FFindFocus := -1;
        if FFindFocus < -1 then
          FFindFocus := 3;
      end;
    VK_RETURN:
      if FFindFocus < 0 then
        FindGoTo
      else
        FindButton(FFindFocus);
    VK_F4:
      FindEdit;
    VK_F3:
      FindView;
  else
    // Остальное не отдаём панелям и меню IDE
    Result := True;
  end;
  Invalidate;
end;

// Строка списка ARowIdx в клетках AWidth: заголовок - путь папки, файл -
// дата, размер (папка - <Folder>), имя
function TFarView.FindRowText(ARowIdx, AWidth: Integer): WideString;
var
  Item: TFarFindItem;
  SizeText: string;
  NameW: Integer;
begin
  Item := FFindItems[FFindRows[ARowIdx].Item];
  if FFindRows[ARowIdx].IsHeader then
  begin
    Result := FarFitPath(Item.Dir, AWidth);
    Exit;
  end;
  if Item.IsDir then
    SizeText := '<Folder>'
  else
    SizeText := FarGroupDigits(Item.Size);
  while Length(SizeText) < 14 do
    SizeText := ' ' + SizeText;
  NameW := AWidth - 2 - 14 - 1 - 14 - 2;
  Result := '  ' + WideString(FarFileDate(Item.Time)) + ' ' +
    WideString(SizeText) + '  ' + FarFitName(Item.Name, NameW);
end;

procedure TFarView.DrawFind;
const
  ButtonTexts: array[0..2] of string = ('New search', 'Go to', 'Edit');
var
  BoxW, BoxH, InnerLeft, InnerW, ListRows, Row, RowIdx, SepY: Integer;
  ButtonIdx, ButtonsW, ButtonCol: Integer;
  Title, StatusText, ButtonText, LastText: WideString;
  Fore, Back: TColor;
begin
  BoxW := FCols;
  BoxH := PanelHeight;
  if (BoxW < 30) or (BoxH < 10) then
    Exit;
  Fore := FPal[fpDlgText];
  Back := FPal[fpDlgBack];
  for Row := 0 to BoxH - 1 do
    FillCells(0, Row, BoxW, Back);
  DrawBox(1, 0, BoxW - 2, BoxH - 1, Fore);
  Title := ' Find file: ' + FFindOptions.Masks;
  if FFindOptions.Text <> '' then
    Title := Title + ' containing "' + FFindOptions.Text + '"';
  Title := FarFitName(Title, BoxW - 8) + ' ';
  PutCentered(0, 0, BoxW, Title, Fore, Back);
  InnerLeft := 3;
  InnerW := BoxW - 6;
  ListRows := FindListRows;
  FFindListTop := 1;
  // Список
  for Row := 0 to ListRows - 1 do
  begin
    RowIdx := FFindTop + Row;
    if RowIdx > High(FFindRows) then
      Break;
    if RowIdx = FFindCursor then
    begin
      if FFindFocus < 0 then
      begin
        FillCells(InnerLeft - 1, 1 + Row, InnerW + 2, FPal[fpDlgSelBack]);
        PutText(InnerLeft, 1 + Row, InnerW, FindRowText(RowIdx, InnerW),
          FPal[fpDlgSelText], FPal[fpDlgSelBack]);
      end
      else
      begin
        FillCells(InnerLeft - 1, 1 + Row, InnerW + 2, FPal[fpDlgFocusBack]);
        PutText(InnerLeft, 1 + Row, InnerW, FindRowText(RowIdx, InnerW),
          FPal[fpDlgFocusText], FPal[fpDlgFocusBack]);
      end;
    end
    else
      PutText(InnerLeft, 1 + Row, InnerW, FindRowText(RowIdx, InnerW), Fore,
        Back);
  end;
  // Разделитель, строка хода, разделитель, кнопки
  Row := BoxH - 5;
  SepY := Row * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Color := Fore;
    MoveTo(1 * FCellW + FCellW div 2 + 1, SepY);
    LineTo((BoxW - 2) * FCellW + FCellW div 2, SepY);
  end;
  if FFindDone then
    StatusText := 'Search done. Found files: ' + IntToStr(FileCountOf) +
      ', folders: ' + IntToStr(DirCountOf)
  else if FFindThread <> nil then
    StatusText := 'Found files: ' + IntToStr(FileCountOf) + ', folders: ' +
      IntToStr(DirCountOf) + '. Searching in: ' + FFindThread.CurrentDir
  else
    StatusText := '';
  PutText(InnerLeft, BoxH - 4, InnerW, FarFitPath(StatusText, InnerW), Fore,
    Back);
  Row := BoxH - 3;
  SepY := Row * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    MoveTo(1 * FCellW + FCellW div 2 + 1, SepY);
    LineTo((BoxW - 2) * FCellW + FCellW div 2, SepY);
  end;
  if FFindDone then
    LastText := 'Cancel'
  else
    LastText := 'Stop';
  ButtonsW := 0;
  for ButtonIdx := 0 to 2 do
    Inc(ButtonsW, Length(ButtonTexts[ButtonIdx]) + 5);
  Inc(ButtonsW, Length(LastText) + 4);
  ButtonCol := (BoxW - ButtonsW) div 2;
  FFindButtonRow := BoxH - 2;
  for ButtonIdx := 0 to 3 do
  begin
    if ButtonIdx < 3 then
      ButtonText := '[ ' + ButtonTexts[ButtonIdx] + ' ]'
    else
      ButtonText := '[ ' + LastText + ' ]';
    FFindButtonCol[ButtonIdx] := ButtonCol;
    FFindButtonLen[ButtonIdx] := Length(ButtonText);
    if ButtonIdx = FFindFocus then
      PutText(ButtonCol, BoxH - 2, Length(ButtonText), ButtonText,
        FPal[fpDlgFocusText], FPal[fpDlgFocusBack])
    else
      PutText(ButtonCol, BoxH - 2, Length(ButtonText), ButtonText, Fore, Back);
    Inc(ButtonCol, Length(ButtonText) + 1);
  end;
end;

function TFarView.FileCountOf: Integer;
var
  ItemIdx: Integer;
begin
  Result := 0;
  for ItemIdx := 0 to High(FFindItems) do
    if not FFindItems[ItemIdx].IsDir then
      Inc(Result);
end;

function TFarView.DirCountOf: Integer;
begin
  Result := Length(FFindItems) - FileCountOf;
end;

// Мышь в окне найденного: строка - курсор, кнопка - нажать
procedure TFarView.FindMouse(AX, AY: Integer);
var
  Row, Col, RowIdx, ButtonIdx: Integer;
begin
  Row := AY div FCellH;
  Col := AX div FCellW;
  if Row = FFindButtonRow then
  begin
    for ButtonIdx := 0 to 3 do
      if (Col >= FFindButtonCol[ButtonIdx]) and
         (Col < FFindButtonCol[ButtonIdx] + FFindButtonLen[ButtonIdx]) then
      begin
        FFindFocus := ButtonIdx;
        FindButton(ButtonIdx);
        Exit;
      end;
    Exit;
  end;
  RowIdx := FFindTop + Row - FFindListTop;
  if (Row >= FFindListTop) and (Row < FFindListTop + FindListRows) and
     (RowIdx >= 0) and (RowIdx <= High(FFindRows)) and
     not FFindRows[RowIdx].IsHeader then
  begin
    FFindCursor := RowIdx;
    FFindFocus := -1;
  end;
  Invalidate;
end;

procedure TFarView.SetColorRules(const ARules: TFarColorRules);
var
  RuleIndex: Integer;
begin
  FarCopyRules(ARules, FColorRules);
  SetLength(FColorExt, Length(FColorRules));
  for RuleIndex := 0 to High(FColorRules) do
    FColorExt[RuleIndex] := FColorRules[RuleIndex].Ext;
  Invalidate;
end;

procedure TFarView.SetPalette(const APalette: TFarPalette);
begin
  FPal := APalette;
  FarCurPanelBack := FPal[fpPanelBack];
  Color := FPal[fpPanelBack];
  Invalidate;
end;

function TFarView.Palette: TFarPalette;
begin
  Result := FPal;
end;

function TFarView.ColorRules: TFarColorRules;
begin
  FarCopyRules(FColorRules, Result);
end;

// Цвета файла AName по его расширению; False - правила нет (или выключено)
function TFarView.RuleColors(const AName: WideString;
  var AFore, ABack: TColor): Boolean;
var
  Ext: WideString;
  RuleIndex: Integer;
begin
  Result := False;
  if Length(FColorRules) = 0 then
    Exit;
  Ext := FarNameExt(AName);
  if Ext = '' then
    Exit;
  for RuleIndex := 0 to High(FColorRules) do
    if FColorRules[RuleIndex].Enabled and
       FarSameName(Ext, FColorExt[RuleIndex]) then
    begin
      AFore := FColorRules[RuleIndex].Fore;
      ABack := FColorRules[RuleIndex].Back;
      // На фоне панели - читаемым (правила под синий фон на светлой теме)
      if ABack = clNone then
        AFore := FarReadable(AFore, FPal[fpPanelBack]);
      Result := True;
      Exit;
    end;
end;

// ---------------------------------------------------------------------------
//  F9 - Options - Colors и Files highlighting своими окнами (без VCL): для
//  uniFAR. В unIDE эти пункты открывают окна DlgFarPalette и DlgFarColors
//  (OnPaletteDialog, OnColorsDialog), если они заданы.
//
//  Themes: Classic, FarDark 2026, FarLight 2026 и импорт темы FAR Manager
//  (.farconfig) - вся палитра сразу. Colors: меню групп палитры -> меню
//  элементов группы (справа - цвет); Enter - окно выбора цвета Windows (в
//  цветах палитры: на тёмной теме тёмное), Del - стандартный цвет. Files
//  highlighting: меню правил раскраски (образец - цветами правила); Enter /
//  F4 - изменить, Ins - новое, Del - удалить, пробел - вкл / выкл, Ctrl+Up
//  / Ctrl+Down - выше / ниже (действует первое подходящее правило).
//  Изменения записываются в ini сразу (как OK в окнах unIDE).
// ---------------------------------------------------------------------------

// Меню групп палитры; ACursor - группа под курсором
procedure TFarView.ShowPalGroups(ACursor: Integer);
var
  Items: TFarMenuItems;
  Item: TFarPalItem;
  GroupName: string;
  GroupCount: Integer;
begin
  SetLength(Items, 0);
  GroupCount := 0;
  GroupName := '';
  for Item := Low(TFarPalItem) to High(TFarPalItem) do
    if FarPalGroup(Item) <> GroupName then
    begin
      GroupName := FarPalGroup(Item);
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)].Text := WideString(GroupName);
      Items[High(Items)].Mark := ' ';
      Items[High(Items)].Tag := Ord(Item);   // первый элемент группы
      Inc(GroupCount);
    end;
  SetLength(Items, Length(Items) + 2);
  Items[High(Items) - 1].Separator := True;
  Items[High(Items)].Text := '&Default colors';
  Items[High(Items)].Mark := ' ';
  Items[High(Items)].Tag := -1;
  if (ACursor < 0) or (ACursor >= GroupCount) then
    ACursor := 0;
  MenuOpen(fmPalGroups, 'Colors', Items, ACursor, FActive);
end;

// Меню элементов группы, где элемент AFirst (первый в группе); справа -
// цвет. ACursor - элемент под курсором
procedure TFarView.ShowPalItems(AFirst: TFarPalItem; ACursor: TFarPalItem);
var
  Items: TFarMenuItems;
  Item: TFarPalItem;
  GroupName: string;
  CursorIdx: Integer;
begin
  FPalGroupFirst := AFirst;
  GroupName := FarPalGroup(AFirst);
  SetLength(Items, 0);
  CursorIdx := 0;
  for Item := AFirst to High(TFarPalItem) do
  begin
    if FarPalGroup(Item) <> GroupName then
      Break;
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)].Text := WideString(FarPalCaption(Item));
    Items[High(Items)].Mark := ' ';
    Items[High(Items)].Tag := Ord(Item);
    if FPal[Item] = clNone then
      Items[High(Items)].RightText := 'нет'
    else
    begin
      Items[High(Items)].SwatchCount := 1;
      Items[High(Items)].Swatch1 := FPal[Item];
    end;
    // Образец: справа цветом элемента
    Items[High(Items)].HasColors := True;
    if FarPalIsBack(Item) then
    begin
      Items[High(Items)].Fore := FPal[FarPalPair(Item)];
      Items[High(Items)].Back := FPal[Item];
    end
    else
    begin
      Items[High(Items)].Fore := FPal[Item];
      Items[High(Items)].Back := FPal[FarPalPair(Item)];
    end;
    if Item = ACursor then
      CursorIdx := High(Items);
  end;
  MenuOpen(fmPalItems, WideString(GroupName), Items, CursorIdx, FActive);
  Status(FarProduct + ': Enter - выбрать цвет, Del - стандартный, Esc - ' +
    'к группам');
end;

// Элемент палитры: цвет - окном выбора цвета Windows
procedure TFarView.PalItemChoose(AItem: TFarPalItem);
var
  NewColor: TColor;
begin
  NewColor := FPal[AItem];
  if ChooseColor(NewColor, WideString(FarPalGroup(AItem) + ': ' +
     FarPalCaption(AItem))) then
  begin
    FPal[AItem] := NewColor;
    SetPalette(FPal);
    if FIniName <> '' then
      FarPaletteSave(FIniName, FPal);
  end;
  ShowPalItems(FPalGroupFirst, AItem);
end;

// Del в меню элементов: стандартный цвет элемента
procedure TFarView.PalItemDefault(AItem: TFarPalItem);
begin
  FPal[AItem] := FarPalDefault(AItem);
  SetPalette(FPal);
  if FIniName <> '' then
    FarPaletteSave(FIniName, FPal);
  ShowPalItems(FPalGroupFirst, AItem);
end;

// Меню правил раскраски; ACursor - правило под курсором
procedure TFarView.ShowHiRules(ACursor: Integer);
var
  Items: TFarMenuItems;
  RuleIdx: Integer;
begin
  SetLength(Items, Length(FColorRules));
  for RuleIdx := 0 to High(FColorRules) do
  begin
    Items[RuleIdx].Text := WideString('*.' + FColorRules[RuleIdx].Ext);
    if FColorRules[RuleIdx].Enabled then
      Items[RuleIdx].Mark := FarCheckMark
    else
      Items[RuleIdx].Mark := ' ';
    // Справа - цвет текста и цвет фона (нет фона - фон панели)
    Items[RuleIdx].SwatchCount := 2;
    Items[RuleIdx].Swatch1 := FColorRules[RuleIdx].Fore;
    Items[RuleIdx].Swatch2 := FColorRules[RuleIdx].Back;
    Items[RuleIdx].Tag := RuleIdx;
    Items[RuleIdx].HasColors := True;
    Items[RuleIdx].Fore := FColorRules[RuleIdx].Fore;
    Items[RuleIdx].Back := FColorRules[RuleIdx].Back;
  end;
  if Length(Items) = 0 then
  begin
    // Пустой список: один пункт - добавить
    SetLength(Items, 1);
    Items[0].Text := '(нет правил - Ins: добавить)';
    Items[0].Mark := ' ';
    Items[0].Tag := -1;
  end;
  MenuOpen(fmHiRules, 'Files highlighting', Items, ACursor, FActive);
  Status(FarProduct + ': Enter / F4 - изменить, Ins - добавить, Del - ' +
    'удалить, пробел - вкл/выкл, Ctrl+Up/Down - порядок');
end;

// Правила изменены: в окно и в ini
procedure TFarView.HiRulesApply(ACursor: Integer);
var
  Rules: TFarColorRules;
begin
  FarCopyRules(FColorRules, Rules);
  SetColorRules(Rules);
  if FIniName <> '' then
    FarColorsSave(FIniName, FColorRules);
  ShowHiRules(ACursor);
end;

// Клавиши меню правил сверх обычных. True - разобрана
function TFarView.HiRulesKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  RuleIdx: Integer;
  Swap: TFarColorRule;
begin
  Result := True;
  RuleIdx := -1;
  if (FMenuCursor >= 0) and (FMenuCursor <= High(FMenuItems)) then
    RuleIdx := FMenuItems[FMenuCursor].Tag;
  if (RuleIdx > High(FColorRules)) then
    RuleIdx := -1;
  if (AKey = VK_INSERT) and not ACtrl and not AAlt then
  begin
    MenuClose;
    PickOpenRule(-1);
  end
  else if ((AKey = VK_F4) or (AKey = VK_RETURN)) and not ACtrl and
          not AAlt then
  begin
    MenuClose;
    PickOpenRule(RuleIdx);
  end
  else if (AKey = VK_DELETE) and (RuleIdx >= 0) then
  begin
    FHiDelIdx := RuleIdx;
    MenuClose;
    DlgOpen(fdHiDelete, 'Files highlighting', ['Delete highlighting for',
      WideString('*.' + FColorRules[RuleIdx].Ext) + '?'], True, True, False,
      '', ['Delete', 'Cancel']);
  end
  else if (AKey = VK_SPACE) and (RuleIdx >= 0) then
  begin
    FColorRules[RuleIdx].Enabled := not FColorRules[RuleIdx].Enabled;
    HiRulesApply(FMenuCursor);
  end
  else if ACtrl and ((AKey = VK_UP) or (AKey = VK_DOWN)) and
          (RuleIdx >= 0) then
  begin
    if (AKey = VK_UP) and (RuleIdx > 0) then
    begin
      Swap := FColorRules[RuleIdx - 1];
      FColorRules[RuleIdx - 1] := FColorRules[RuleIdx];
      FColorRules[RuleIdx] := Swap;
      HiRulesApply(RuleIdx - 1);
    end
    else if (AKey = VK_DOWN) and (RuleIdx < High(FColorRules)) then
    begin
      Swap := FColorRules[RuleIdx + 1];
      FColorRules[RuleIdx + 1] := FColorRules[RuleIdx];
      FColorRules[RuleIdx] := Swap;
      HiRulesApply(RuleIdx + 1);
    end;
  end
  else
    Result := False;
end;

procedure TFarView.HiDeleteRule(AIndex: Integer);
var
  RuleIdx: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FColorRules)) then
    Exit;
  for RuleIdx := AIndex to High(FColorRules) - 1 do
    FColorRules[RuleIdx] := FColorRules[RuleIdx + 1];
  SetLength(FColorRules, Length(FColorRules) - 1);
  if AIndex > High(FColorRules) then
    AIndex := High(FColorRules);
  HiRulesApply(AIndex);
end;

// ---------------------------------------------------------------------------
//  Темы и выбор цвета
// ---------------------------------------------------------------------------

// Окно выбора цвета Windows: AColor - начальный и выбранный цвет (clNone -
// начать с фона панели). False - отказались
function TFarView.ChooseColor(var AColor: TColor;
  const ATitle: WideString): Boolean;
var
  Choose: TFarChooseColor;
begin
  FarCcBack := FPal[fpDlgBack];
  FarCcText := FPal[fpDlgText];
  FarCcEditBack := FPal[fpDlgEditBack];
  FarCcEditText := FPal[fpDlgEditText];
  FarCcBtnBack := FarBlend(FPal[fpDlgBack], FPal[fpDlgText], 12);
  FarCcBtnFocus := FPal[fpDlgFocusBack];
  FarCcBtnFocusText := FPal[fpDlgFocusText];
  FarCcBackBrush := CreateSolidBrush(ColorToRGB(FarCcBack));
  FarCcEditBrush := CreateSolidBrush(ColorToRGB(FarCcEditBack));
  FarCcTitle := ATitle;
  FillChar(Choose, SizeOf(Choose), 0);
  Choose.lStructSize := SizeOf(Choose);
  Choose.hWndOwner := GetParentFormHandle;
  if AColor = clNone then
    Choose.rgbResult := ColorToRGB(FPal[fpPanelBack])
  else
    Choose.rgbResult := ColorToRGB(AColor);
  Choose.lpCustColors := @FCustColors[0];
  Choose.Flags := FarCcRgbInit or FarCcFullOpen or FarCcAnyColor or
    FarCcEnableHook;
  Choose.lpfnHook := @FarCcHook;
  try
    Result := FarChooseColorW(Choose);
  finally
    DeleteObject(FarCcBackBrush);
    DeleteObject(FarCcEditBrush);
    FarCcBackBrush := 0;
    FarCcEditBrush := 0;
  end;
  if Result then
    AColor := TColor(Choose.rgbResult and $FFFFFF);
  // Свои цвета окна (16 ячеек) - до следующего раза
  SaveThemeState;
end;

// [FarTheme]: имя темы и свои цвета окна выбора цвета
procedure TFarView.SaveThemeState;
var
  Ini: TBufIniFile;
  ColorIdx: Integer;
  ColorList: string;
begin
  if FIniName = '' then
    Exit;
  ColorList := '';
  for ColorIdx := 0 to 15 do
  begin
    if ColorIdx > 0 then
      ColorList := ColorList + ',';
    ColorList := ColorList + FarColorToText(TColor(FCustColors[ColorIdx]));
  end;
  Ini := TBufIniFile.Create(FIniName);
  try
    Ini.WriteString(FarThemeSection, 'Name', FThemeName);
    Ini.WriteString(FarThemeSection, 'CustomColors', ColorList);
  finally
    Ini.Free;
  end;
end;

procedure TFarView.LoadThemeState(const AIniName: string);
var
  Ini: TBufIniFile;
  ColorIdx, CommaPos: Integer;
  ColorList, Part: string;
begin
  for ColorIdx := 0 to 15 do
    FCustColors[ColorIdx] := FarConColors[ColorIdx];
  FThemeName := '';
  Ini := TBufIniFile.Create(AIniName);
  try
    FThemeName := Ini.ReadString(FarThemeSection, 'Name', '');
    ColorList := Ini.ReadString(FarThemeSection, 'CustomColors', '');
  finally
    Ini.Free;
  end;
  ColorIdx := 0;
  while (ColorList <> '') and (ColorIdx <= 15) do
  begin
    CommaPos := Pos(',', ColorList);
    if CommaPos > 0 then
    begin
      Part := Copy(ColorList, 1, CommaPos - 1);
      ColorList := Copy(ColorList, CommaPos + 1, MaxInt);
    end
    else
    begin
      Part := ColorList;
      ColorList := '';
    end;
    FCustColors[ColorIdx] := COLORREF(FarTextToColor(Part,
      FarConColors[ColorIdx]));
    Inc(ColorIdx);
  end;
end;

// F9 - Options - Themes
procedure TFarView.ShowThemesMenu;
var
  Items: TFarMenuItems;
  ThemeIdx, CursorIdx: Integer;
begin
  SetLength(Items, FarThemeCount + 2);
  CursorIdx := 0;
  for ThemeIdx := 0 to FarThemeCount - 1 do
  begin
    Items[ThemeIdx].Text := WideString(FarThemeNames[ThemeIdx]);
    Items[ThemeIdx].Tag := ThemeIdx;
    if CompareText(FThemeName, FarThemeNames[ThemeIdx]) = 0 then
    begin
      Items[ThemeIdx].Mark := FarCheckMark;
      CursorIdx := ThemeIdx;
    end
    else
      Items[ThemeIdx].Mark := ' ';
  end;
  Items[FarThemeCount].Separator := True;
  Items[FarThemeCount + 1].Text := '&Import .farconfig...';
  Items[FarThemeCount + 1].Mark := ' ';
  Items[FarThemeCount + 1].Tag := 100;
  // Тема из файла - её имя последней строкой
  if (FThemeName <> '') and (CursorIdx = 0) and
     (CompareText(FThemeName, FarThemeNames[0]) <> 0) then
    Items[FarThemeCount + 1].RightText := WideString(FThemeName);
  MenuOpen(fmThemes, 'Themes', Items, CursorIdx, FActive);
end;

// Палитра темы - в окно и в ini
procedure TFarView.ApplyTheme(const AName: string;
  const APalette: TFarPalette);
begin
  FThemeName := AName;
  SetPalette(APalette);
  if FIniName <> '' then
  begin
    FarPaletteSave(FIniName, FPal);
    SaveThemeState;
  end;
  Status(FarProduct + ': тема ' + AName);
end;

// Импорт .farconfig (тема FAR Manager 3): окно выбора файла
procedure TFarView.ThemeImport;
var
  Open: TFarOpenFileName;
  FileBuf: array[0..MAX_PATH * 2] of WideChar;
  Filter, InitialDir, FileName, Title: WideString;
  Pal: TFarPalette;
  ErrorText: string;
begin
  FillChar(Open, SizeOf(Open), 0);
  FillChar(FileBuf, SizeOf(FileBuf), 0);
  Filter := 'Far Manager themes (*.farconfig)'#0'*.farconfig'#0 +
    'All files (*.*)'#0'*.*'#0#0;
  InitialDir := ActivePanel.Path;
  Open.lStructSize := SizeOf(Open);
  Open.hWndOwner := GetParentFormHandle;
  Open.lpstrFilter := PWideChar(Filter);
  Open.nFilterIndex := 1;
  Open.lpstrFile := FileBuf;
  Open.nMaxFile := Length(FileBuf) - 1;
  if InitialDir <> '' then
    Open.lpstrInitialDir := PWideChar(InitialDir);
  Title := 'Import Far Manager theme';
  Open.lpstrTitle := PWideChar(Title);
  Open.Flags := FarOfnFileMustExist or FarOfnPathMustExist or
    FarOfnHideReadOnly or FarOfnNoChangeDir;
  if not FarGetOpenFileNameW(Open) then
    Exit;
  FileName := FileBuf;
  // Цветов, которых нет в файле, - как в текущей палитре
  Pal := FPal;
  if not FarPaletteFromFarconfig(FileName, Pal, ErrorText) then
  begin
    Status(FarProduct + ': тема не прочитана: ' + ErrorText);
    Exit;
  end;
  ApplyTheme(ChangeFileExt(ExtractFileName(string(FileName)), ''), Pal);
end;

// ---------------------------------------------------------------------------
//  Окно правила раскраски (Files highlighting): расширение, цвет текста и
//  фона (Enter или щелчок - окно выбора цвета Windows), Panel - фон
//  панели, образец. Tab / Shift+Tab - между полями, Enter - OK (на цвете -
//  выбор цвета), Esc - отмена
// ---------------------------------------------------------------------------

procedure TFarView.PickOpenRule(AIndex: Integer);
begin
  FPickOpen := True;
  FPickRuleIdx := AIndex;
  if (AIndex >= 0) and (AIndex <= High(FColorRules)) then
  begin
    FPickExt := WideString(FColorRules[AIndex].Ext);
    FPickFore := FColorRules[AIndex].Fore;
    FPickBack := FColorRules[AIndex].Back;
    FPickFocus := pfFore;
  end
  else
  begin
    FPickRuleIdx := -1;
    FPickExt := '';
    FPickFore := FPal[fpPanelText];
    FPickBack := clNone;
    FPickFocus := pfExt;
  end;
  FPickExtPos := Length(FPickExt);
  Invalidate;
end;

// Закрыть; вернуться в список правил
procedure TFarView.PickClose;
begin
  FPickOpen := False;
  if FPickRuleIdx >= 0 then
    ShowHiRules(FPickRuleIdx)
  else
    ShowHiRules(High(FColorRules));
  Invalidate;
end;

function TFarView.PickButtonText(AIndex: Integer): WideString;
begin
  if AIndex = 0 then
    Result := 'OK'
  else
    Result := 'Cancel';
end;

procedure TFarView.PickMoveFocus(ADelta: Integer);
const
  FocusCount = pfBtn + 2;
begin
  FPickFocus := (FPickFocus + ADelta + FocusCount) mod FocusCount;
end;

// Цвет текста (ABack = False) или фона - окном выбора цвета
procedure TFarView.PickChooseColor(ABack: Boolean);
var
  NewColor: TColor;
  Title: WideString;
begin
  if ABack then
  begin
    NewColor := FPickBack;
    Title := 'Background: *.' + FPickExt;
  end
  else
  begin
    NewColor := FPickFore;
    Title := 'Foreground: *.' + FPickExt;
  end;
  if not ChooseColor(NewColor, Title) then
    Exit;
  if ABack then
    FPickBack := NewColor
  else
    FPickFore := NewColor;
end;

procedure TFarView.PickButton(AIndex: Integer);
var
  Ext: string;
  RuleIdx: Integer;
begin
  if AIndex <> 0 then
  begin
    PickClose;
    Exit;
  end;
  Ext := FarNormalizeExt(string(FPickExt));
  if Ext = '' then
  begin
    Status(FarProduct + ': расширение не задано (pas, *.pas, .pas)');
    FPickFocus := pfExt;
    Exit;
  end;
  for RuleIdx := 0 to High(FColorRules) do
    if (RuleIdx <> FPickRuleIdx) and
       (CompareText(FColorRules[RuleIdx].Ext, Ext) = 0) then
    begin
      Status(FarProduct + ': правило для *.' + Ext + ' уже есть');
      FPickFocus := pfExt;
      Exit;
    end;
  if FPickRuleIdx < 0 then
  begin
    SetLength(FColorRules, Length(FColorRules) + 1);
    FPickRuleIdx := High(FColorRules);
    FColorRules[FPickRuleIdx].Enabled := True;
  end;
  FColorRules[FPickRuleIdx].Ext := Ext;
  FColorRules[FPickRuleIdx].Fore := FPickFore;
  FColorRules[FPickRuleIdx].Back := FPickBack;
  FPickOpen := False;
  HiRulesApply(FPickRuleIdx);
end;

// Правка поля расширения: символ AChar (#0 - клавиша AKey)
procedure TFarView.PickEditKey(var AText: WideString; var APos: Integer;
  AKey: Word; AChar: WideChar);
begin
  if APos > Length(AText) then
    APos := Length(AText);
  if AChar <> #0 then
  begin
    Insert(WideString(AChar), AText, APos + 1);
    Inc(APos);
    Exit;
  end;
  case AKey of
    VK_BACK:
      if APos > 0 then
      begin
        Delete(AText, APos, 1);
        Dec(APos);
      end;
    VK_DELETE:
      if APos < Length(AText) then
        Delete(AText, APos + 1, 1);
    VK_LEFT:
      if APos > 0 then
        Dec(APos);
    VK_RIGHT:
      if APos < Length(AText) then
        Inc(APos);
    VK_HOME:
      APos := 0;
    VK_END:
      APos := Length(AText);
  end;
end;

function TFarView.PickKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
begin
  Result := True;
  case AKey of
    VK_ESCAPE, VK_F10:
      begin
        PickClose;
        Exit;
      end;
    VK_TAB:
      begin
        if AShift then
          PickMoveFocus(-1)
        else
          PickMoveFocus(1);
        Exit;
      end;
    VK_RETURN:
      begin
        case FPickFocus of
          pfFore:
            PickChooseColor(False);
          pfBack:
            PickChooseColor(True);
          pfPanel:
            PickButton(0);
        else
          if FPickFocus >= pfBtn then
            PickButton(FPickFocus - pfBtn)
          else
            PickButton(0);
        end;
        Exit;
      end;
  end;
  case FPickFocus of
    pfExt:
      if (AKey = VK_UP) or (AKey = VK_DOWN) then
        PickMoveFocus(Ord(AKey = VK_DOWN) * 2 - 1)
      else
        PickEditKey(FPickExt, FPickExtPos, AKey, #0);
    pfFore, pfBack, pfPanel:
      if (AKey = VK_UP) or (AKey = VK_LEFT) then
        PickMoveFocus(-1)
      else if (AKey = VK_DOWN) or (AKey = VK_RIGHT) then
        PickMoveFocus(1)
      else if AKey = VK_SPACE then
      begin
        if FPickFocus = pfPanel then
        begin
          // Panel: фон панели или свой цвет (последний выбранный)
          if FPickBack = clNone then
            PickChooseColor(True)
          else
            FPickBack := clNone;
        end
        else
          PickChooseColor(FPickFocus = pfBack);
      end;
  else
    // Кнопки: стрелки - между ними, пробел - нажать
    if (AKey = VK_LEFT) or (AKey = VK_UP) then
      PickMoveFocus(-1)
    else if (AKey = VK_RIGHT) or (AKey = VK_DOWN) then
      PickMoveFocus(1)
    else if AKey = VK_SPACE then
      PickButton(FPickFocus - pfBtn);
  end;
end;

procedure TFarView.PickChar(ACh: WideChar);
begin
  if FPickFocus = pfExt then
    PickEditKey(FPickExt, FPickExtPos, 0, ACh);
end;

procedure TFarView.DrawPick;
var
  BoxW, BoxH, BoxLeft, BoxTop, Inner, Row, SepY, ButtonIdx, ButtonsW: Integer;
  ButtonCol, EditW, CaretX, Scroll: Integer;
  Back, Fore, SampleBack, CapFore, CapBack: TColor;
  SampleText, ButtonText, Shown, Caption: WideString;

  // Подпись поля: с фокусом - цветом фокуса
  procedure PutCaption(ACol, ARow: Integer; const AText: WideString;
    AFocused: Boolean);
  begin
    if AFocused then
    begin
      CapFore := FPal[fpDlgFocusText];
      CapBack := FPal[fpDlgFocusBack];
    end
    else
    begin
      CapFore := Fore;
      CapBack := Back;
    end;
    PutText(ACol, ARow, Length(AText), AText, CapFore, CapBack);
  end;

begin
  BoxW := 56;
  if BoxW > FCols - 2 then
    BoxW := FCols - 2;
  BoxH := 13;
  if (BoxW < 40) or (PanelHeight < BoxH) then
    Exit;
  BoxLeft := (FCols - BoxW) div 2;
  BoxTop := (PanelHeight - BoxH) div 2;
  if BoxTop < 0 then
    BoxTop := 0;
  Inner := BoxLeft + 5;
  Back := FPal[fpDlgBack];
  Fore := FPal[fpDlgText];
  for Row := BoxTop to BoxTop + BoxH - 1 do
    FillCells(BoxLeft, Row, BoxW, Back);
  DrawBox(BoxLeft + 2, BoxTop + 1, BoxLeft + BoxW - 3, BoxTop + BoxH - 2, Fore);
  PutCentered(BoxLeft, BoxTop + 1, BoxW, ' Files highlighting ', Fore, Back);

  // Расширение
  Row := BoxTop + 2;
  FPickExtRow := Row;
  FPickExtCol := Inner + 12;
  PutCaption(Inner, Row, 'Extension:', FPickFocus = pfExt);
  EditW := BoxW - 10 - 12;
  Scroll := 0;
  if FPickExtPos > EditW - 1 then
    Scroll := FPickExtPos - EditW + 1;
  Shown := Copy(FPickExt, Scroll + 1, EditW);
  PutText(FPickExtCol, Row, EditW, Shown, FPal[fpDlgEditText],
    FPal[fpDlgEditBack]);
  if FPickFocus = pfExt then
  begin
    CaretX := (FPickExtCol + FPickExtPos - Scroll) * FCellW;
    FBuffer.Canvas.Brush.Style := bsSolid;
    FBuffer.Canvas.Brush.Color := FPal[fpDlgEditText];
    FBuffer.Canvas.FillRect(Rect(CaretX, Row * FCellH + 1, CaretX + 2,
      (Row + 1) * FCellH - 1));
  end;

  // Цвет текста: квадратик с цветом (Enter, щелчок - окно выбора цвета)
  Inc(Row, 2);
  FPickForeRow := Row;
  PutCaption(Inner, Row, 'Foreground:', FPickFocus = pfFore);
  PutText(Inner + 12, Row, 6, '', Fore, FPickFore);
  PutText(Inner + 19, Row, 20, '(Enter - выбрать)', Fore, Back);

  // Цвет фона
  Inc(Row);
  FPickBackRow := Row;
  PutCaption(Inner, Row, 'Background:', FPickFocus = pfBack);
  if FPickBack = clNone then
  begin
    PutText(Inner + 12, Row, 6, '', Fore, FPal[fpPanelBack]);
    Caption := 'фон панели';
  end
  else
  begin
    PutText(Inner + 12, Row, 6, '', Fore, FPickBack);
    Caption := '(Enter - выбрать)';
  end;
  PutText(Inner + 19, Row, 20, Caption, Fore, Back);

  // Panel: фон панели вместо своего
  Inc(Row);
  FPickPanelRow := Row;
  if FPickBack = clNone then
    Caption := '[x] Panel background'
  else
    Caption := '[ ] Panel background';
  PutCaption(Inner + 12, Row, Caption, FPickFocus = pfPanel);

  // Образец
  Inc(Row, 2);
  if FPickBack = clNone then
    SampleBack := FPal[fpPanelBack]
  else
    SampleBack := FPickBack;
  if FPickExt <> '' then
    SampleText := ' file.' + FPickExt + ' '
  else
    SampleText := ' file.ext ';
  PutText(Inner, Row, 8, 'Sample:', Fore, Back);
  PutText(Inner + 12, Row, Length(SampleText), SampleText, FPickFore,
    SampleBack);
  Inc(Row);

  // Разделитель и кнопки
  SepY := Row * FCellH + FCellH div 2;
  with FBuffer.Canvas do
  begin
    Pen.Color := Fore;
    MoveTo((BoxLeft + 2) * FCellW + FCellW div 2 + 1, SepY);
    LineTo((BoxLeft + BoxW - 3) * FCellW + FCellW div 2, SepY);
  end;
  Inc(Row);
  ButtonsW := 0;
  for ButtonIdx := 0 to 1 do
    Inc(ButtonsW, Length(PickButtonText(ButtonIdx)) + 5);
  Dec(ButtonsW);
  ButtonCol := BoxLeft + (BoxW - ButtonsW) div 2;
  FPickBtnRow := Row;
  for ButtonIdx := 0 to 1 do
  begin
    ButtonText := '[ ' + PickButtonText(ButtonIdx) + ' ]';
    FPickBtnCol[ButtonIdx] := ButtonCol;
    PutCaption(ButtonCol, Row, ButtonText, FPickFocus = pfBtn + ButtonIdx);
    Inc(ButtonCol, Length(ButtonText) + 1);
  end;
end;

// Щелчок в окне правила
procedure TFarView.PickMouse(AX, AY: Integer);
var
  Col, Row, ButtonIdx: Integer;
begin
  Col := AX div FCellW;
  Row := AY div FCellH;
  if (Row = FPickExtRow) and (Col >= FPickExtCol) then
    FPickFocus := pfExt
  else if Row = FPickForeRow then
  begin
    FPickFocus := pfFore;
    PickChooseColor(False);
  end
  else if Row = FPickBackRow then
  begin
    FPickFocus := pfBack;
    PickChooseColor(True);
  end
  else if Row = FPickPanelRow then
  begin
    FPickFocus := pfPanel;
    if FPickBack = clNone then
      PickChooseColor(True)
    else
      FPickBack := clNone;
  end
  else if Row = FPickBtnRow then
    for ButtonIdx := 0 to 1 do
      if (Col >= FPickBtnCol[ButtonIdx]) and (Col < FPickBtnCol[ButtonIdx] +
         Length(PickButtonText(ButtonIdx)) + 4) then
      begin
        FPickFocus := pfBtn + ButtonIdx;
        PickButton(ButtonIdx);
        Exit;
      end;
end;

// F9 - Options - Panel settings. Пока одно поле: сколько мс после
// копирования полного пути (Ctrl+F, Ctrl+[, Ctrl+], щелчок по пути) не
// работают Ctrl+Ins, Ctrl+C, Shift+Ins, Ctrl+V, Ctrl+X, Shift+Del
procedure TFarView.ShowPanelSettings;
begin
  DlgOpen(fdPanelSettings, 'Panel settings',
    ['Copy/paste keys are ignored after Ctrl+F, Ctrl+[, Ctrl+]',
     'and a click on a path (milliseconds, 0 - off)'], False, False, False,
    '', ['OK', 'Cancel']);
  DlgAddRow('Pause, ms:', False, False,
    WideString(IntToStr(FPathCopyPauseMs)), [], 0);
  FDlgRow := 0;
end;

procedure TFarView.PanelSettingsConfirm;
var
  PauseMs: Integer;
begin
  if Length(FDlgRows) < 1 then
    Exit;
  PauseMs := StrToIntDef(Trim(string(FDlgRows[0].Text)), -1);
  if (PauseMs < 0) or (PauseMs > FarPathCopyPauseMax) then
  begin
    Status(FarProduct + ': пауза - число мс от 0 до ' +
      IntToStr(FarPathCopyPauseMax));
    Exit;
  end;
  FPathCopyPauseMs := PauseMs;
  DlgClose;
  if FIniName <> '' then
    SaveState(FIniName);
  if PauseMs = 0 then
    Status(FarProduct + ': пауза после копирования пути выключена')
  else
    Status(FarProduct + ': пауза после копирования пути - ' +
      IntToStr(PauseMs) + ' мс');
end;

// F9: меню Options (только оно - решено). Что ещё не сделано - серым
procedure TFarView.ShowOptionsMenu;
const
  ItemTexts: array[0..10] of string = ('C&ompare folders', '',
    '&Panel settings', 'Con&firmations', '', '&Themes', '&Colors',
    'Files &highlighting', 'Sche&mes', '', '&Save setup');
  ItemTags: array[0..10] of Integer = (6, 0, 7, 0, 0, 4, 3, 1, 5, 0, 2);
var
  Items: TFarMenuItems;
  ItemIndex: Integer;
begin
  SetLength(Items, 11);
  for ItemIndex := 0 to 10 do
  begin
    Items[ItemIndex].Text := ItemTexts[ItemIndex];
    Items[ItemIndex].RightText := '';
    Items[ItemIndex].Mark := ' ';
    Items[ItemIndex].Separator := ItemTexts[ItemIndex] = '';
    Items[ItemIndex].Disabled := (ItemTags[ItemIndex] = 0) and
      not Items[ItemIndex].Separator;
    Items[ItemIndex].Data := '';
    Items[ItemIndex].Tag := ItemTags[ItemIndex];
  end;
  Items[10].RightText := 'Shift+F9';
  // Schemes: нет ни окна unIDE, ни папки схем - серым
  Items[8].Disabled := (FSchemesDir = '') and not Assigned(FOnSchemesDialog);
  MenuOpen(fmOptions, 'Options', Items, 5, FActive);
end;

// ---------------------------------------------------------------------------
//  F9 - Options - Schemes (uniFAR): окно настроек вместо окна IDE Options
//  unIDE. Вкладки Color schemes, Editor options, File types; кнопки
//  Save & Exit и Cancel. Окно закрывается только ими: Esc отменяет правку
//  поля или закрывает список, иначе ставит фокус на Cancel.
//
//  Color schemes: файл схемы (при открытии - схема файла под курсором,
//  по расширению; в редакторе - схема его файла), таблица разделов:
//  подпись (цветами раздела), Text, Back, Data; под таблицей - строка
//  данных раздела под курсором целиком, в ней она и правится. Изменения
//  копятся в памяти (схем может быть несколько) и пишутся в файлы .clr по
//  Save & Exit.
//  Editor options: шаг табуляции, номера строк.
//  File types: расширение - схема (schemes\alias.ini).
// ---------------------------------------------------------------------------

const
  swzTabs = 0;      // строка вкладок
  swzField = 1;     // файл схемы / шаг табуляции
  swzGrid = 2;      // таблица разделов / номера строк / таблица типов
  swzLine = 3;      // строка данных / новое расширение
  swzSave = 4;
  swzCancel = 5;
  SwTabTexts: array[0..2] of string = ('Color schemes', 'Editor options',
    'File types');
  SwButtonTexts: array[0..1] of string = ('Save & Exit', 'Cancel');

function SchemeKeyTitle(const AKey: string): WideString;
begin
  if AKey = '' then
    Result := WideString(#$2022) + 'default' + WideString(#$2022) + '.clr'
  else
    Result := WideString(AKey + '.clr');
end;

// Фон раздела для показа: clNone - фон текста схемы (или редактора)
function TFarView.SchemeShownBack(AColor: TColor): TColor;
var
  Scheme: TClrScheme;
begin
  Result := AColor;
  if Result <> clNone then
    Exit;
  Scheme := SwScheme;
  if (Scheme <> nil) and (Scheme.FTextBG <> clNone) then
    Result := Scheme.FTextBG
  else
    Result := FSchemeBgColor;
end;

procedure TFarView.SchemeIniWrite(const ASection, AKey, AValue: string);
var
  Ini: TBufIniFile;
begin
  if FIniName = '' then
    Exit;
  Ini := TBufIniFile.Create(FIniName);
  try
    Ini.WriteString(ASection, AKey, AValue);
  finally
    Ini.Free;
  end;
end;

procedure TFarView.SchemeReloadEditor;
var
  Scheme: TClrScheme;
begin
  if (FEditor = nil) or not Assigned(FOnGetScheme) then
    Exit;
  Scheme := FOnGetScheme(FEditor.FileName);
  FEditor.SetScheme(Scheme, FPal[fpPanelText], FPal[fpPanelBack]);
  Invalidate;
end;

function TFarView.SwScheme: TClrScheme;
begin
  Result := nil;
  if (FSwCur >= 0) and (FSwCur <= High(FSwSchemes)) then
    Result := FSwSchemes[FSwCur].Scheme;
end;

procedure TFarView.SwFreeAll;
var
  SchemeIdx: Integer;
begin
  for SchemeIdx := 0 to High(FSwSchemes) do
    FreeAndNil(FSwSchemes[SchemeIdx].Scheme);
  SetLength(FSwSchemes, 0);
  FSwCur := -1;
  FreeAndNil(FSwNames);
  FreeAndNil(FSwSections);
  FreeAndNil(FSwTypesDel);
  SetLength(FSwTypes, 0);
  SetLength(FSwDropItems, 0);
end;

// Ключ схемы для файла: своя <ext>.clr или по соответствию; нет файла
// схемы - '' (•default•.clr)
function TFarView.SwKeyForFile(const AFileName: WideString): string;
begin
  Result := '';
  if (FSchemesDir = '') or (AFileName = '') then
    Exit;
  Result := SchemeKeyForFile(FSchemesDir, string(AFileName), False);
  if (Result <> '') and not FileExists(FSchemesDir + Result + '.clr') then
    Result := '';
end;

procedure TFarView.OpenSchemeWindow;
var
  StartKey, FileExt: string;
  CursorName: WideString;
  Panel: TFarPanel;
begin
  if FSchemesDir = '' then
  begin
    Status(FarProduct + ': папка schemes не найдена');
    Exit;
  end;
  SwFreeAll;
  FSwNames := TStringList.Create;
  SchemeNameList(FSchemesDir, FSwNames);
  FSwNames.Sorted := False;
  FSwNames.Insert(0, '');   // •default•.clr - первым
  FSwSections := TStringList.Create;
  FSwTypesDel := TStringList.Create;
  FSwTypesLoaded := False;
  FSwTypeRow := 0;
  FSwTypeTop := 0;
  FSwAdding := False;
  FSwDropOpen := False;
  FSwEditing := False;
  // Схема файла в редакторе, иначе файла под курсором активной панели
  CursorName := '';
  if (FEditor <> nil) and EditorShown(FActive) then
    CursorName := FEditor.FileName
  else
  begin
    Panel := ActivePanel;
    if (Panel.Cursor >= 0) and (Panel.Cursor < Panel.Count) and
       not Panel.FItems[Panel.Cursor].IsDir then
      CursorName := Panel.FItems[Panel.Cursor].Name;
  end;
  StartKey := SwKeyForFile(CursorName);
  FSwTabText := WideString(IntToStr(FEditTabSize));
  FSwLineNumbers := FEditLineNumbers;
  FSwPage := 0;
  FSwFocus := swzGrid;
  FSwOpen := True;
  SwSelectScheme(StartKey);
  FileExt := LowerCase(ExtractFileExt(string(CursorName)));
  if (StartKey = '') and (FileExt <> '') then
    Status(FarProduct + ': для *' + FileExt + ' своей схемы нет - ' +
      string(SchemeKeyTitle('')))
  else
    SwHint;
  Invalidate;
end;

// Схема AKey - в таблицу; прочитана раньше - из памяти, с правками
procedure TFarView.SwSelectScheme(const AKey: string);
var
  SchemeIdx, SecIdx: Integer;
  Scheme: TClrScheme;
begin
  FSwCur := -1;
  for SchemeIdx := 0 to High(FSwSchemes) do
    if FSwSchemes[SchemeIdx].Key = AKey then
      FSwCur := SchemeIdx;
  if FSwCur < 0 then
  begin
    Scheme := SchemeLoadForEdit(FSchemesDir, AKey, FSchemeTheme,
      FSchemeFontColor, FSchemeBgColor);
    if Scheme = nil then
    begin
      Status(FarProduct + ': схема не прочитана: ' +
        string(SchemeKeyTitle(AKey)));
      if AKey <> '' then
        SwSelectScheme('');
      Exit;
    end;
    SetLength(FSwSchemes, Length(FSwSchemes) + 1);
    FSwCur := High(FSwSchemes);
    FSwSchemes[FSwCur].Key := AKey;
    FSwSchemes[FSwCur].Scheme := Scheme;
    FSwSchemes[FSwCur].Dirty := False;
    if Scheme.FLoadError <> '' then
      Status(FarProduct + ': ' + Scheme.FLoadError);
  end;
  FSwSections.Clear;
  Scheme := FSwSchemes[FSwCur].Scheme;
  for SecIdx := 0 to Scheme.SchemaSections.Count - 1 do
    if not SchemeSectionHidden(Scheme.SchemaSections[SecIdx]) then
      FSwSections.Add(Scheme.SchemaSections[SecIdx]);
  FSwRow := 0;
  FSwTop := 0;
  FSwCol := 0;
  if FSwSections.Count > 0 then
    SwFixCol(1);
end;

function TFarView.SwSection: string;
begin
  Result := '';
  if (FSwSections <> nil) and (FSwRow >= 0) and (FSwRow < FSwSections.Count) then
    Result := FSwSections[FSwRow];
end;

// Есть ли у раздела ячейка: 0 - Text, 1 - Back, 2 - Data
function TFarView.SwCellOk(const ASec: string; ACol: Integer): Boolean;
var
  FgColor, BgColor: TColor;
  DataText: string;
begin
  Result := False;
  if (ASec = '') or (SwScheme = nil) then
    Exit;
  if ACol < 2 then
    Result := SchemeSectionHasColors(ASec) and
      SwScheme.SectionColors(ASec, FgColor, BgColor)
  else
    Result := SchemeSectionData(SwScheme, ASec, DataText);
end;

// Столбец под курсором - тот, что есть у раздела; ищем в сторону ADir
procedure TFarView.SwFixCol(ADir: Integer);
var
  Tries: Integer;
begin
  for Tries := 0 to 2 do
  begin
    if SwCellOk(SwSection, FSwCol) then
      Exit;
    FSwCol := (FSwCol + ADir + 3) mod 3;
  end;
end;

function TFarView.SwZoneOk(AZone: Integer): Boolean;
begin
  case AZone of
    swzField:
      Result := FSwPage <> 2;
    swzLine:
      if FSwPage = 0 then
        Result := SwCellOk(SwSection, 2)
      else
        Result := (FSwPage = 2) and FSwAdding;
  else
    Result := True;
  end;
end;

// Фокус - на AZone: строка данных начинает правку, уход с неё - запись
procedure TFarView.SwSetFocus(AZone: Integer);
var
  DataText: string;
begin
  if (FSwFocus = swzLine) and (AZone <> swzLine) and FSwEditing then
    SwCommitLine;
  FSwFocus := AZone;
  if (AZone = swzLine) and (FSwPage = 0) and not FSwEditing and
     (SwScheme <> nil) and
     SchemeSectionData(SwScheme, SwSection, DataText) then
  begin
    FSwEditText := WideString(DataText);
    FSwEditPos := Length(FSwEditText);
    FSwEditing := True;
  end;
  if AZone = swzField then
    FSwTabPos := Length(FSwTabText);
  SwHint;
end;

procedure TFarView.SwMoveFocus(ADelta: Integer);
var
  Zone, Tries: Integer;
begin
  Zone := FSwFocus;
  for Tries := 0 to 6 do
  begin
    Zone := (Zone + ADelta + 6) mod 6;
    if SwZoneOk(Zone) then
      Break;
  end;
  SwSetFocus(Zone);
end;

// Строка данных: правку - в схему
procedure TFarView.SwCommitLine;
var
  OldText: string;
begin
  FSwEditing := False;
  if FSwPage = 0 then
  begin
    if (SwScheme = nil) or not SchemeSectionData(SwScheme, SwSection,
       OldText) then
      Exit;
    if string(FSwEditText) <> OldText then
    begin
      SchemeSetSectionData(SwScheme, SwSection, string(FSwEditText));
      FSwSchemes[FSwCur].Dirty := True;
    end;
  end;
end;

procedure TFarView.SwHint;
begin
  case FSwFocus of
    swzTabs:
      Status(FarProduct + ': Left/Right - вкладка, Tab - дальше');
    swzField:
      if FSwPage = 0 then
        Status(FarProduct + ': Enter - список схем, Left/Right - ' +
          'предыдущая/следующая')
      else
        Status(FarProduct + ': шаг табуляции, 1..32');
    swzGrid:
      case FSwPage of
        0:
          Status(FarProduct + ': Enter - цвет / строка данных, F4 - строка ' +
            'данных, Left/Right - столбец');
        1:
          Status(FarProduct + ': пробел - вкл/выкл');
      else
        Status(FarProduct + ': Enter - выбрать схему, F4 - править схему, ' +
          'F5 - своя копия, Ins - добавить, Del - удалить (alias.ini)');
      end;
    swzLine:
      if FSwPage = 0 then
        Status(FarProduct + ': Enter - принять, Esc - отменить правку')
      else
        Status(FarProduct + ': расширение без точки, Enter - выбрать схему');
    swzSave:
      Status(FarProduct + ': записать изменения и закрыть');
    swzCancel:
      Status(FarProduct + ': закрыть без записи');
  end;
end;

procedure TFarView.SwSetPage(APage: Integer);
begin
  if FSwEditing then
    SwCommitLine;
  FSwAdding := False;
  FSwPage := (APage + 3) mod 3;
  if (FSwPage = 2) and not FSwTypesLoaded then
    SwLoadTypes;
  FSwFocus := swzTabs;
  SwHint;
end;

procedure TFarView.SwChooseColor(ABack: Boolean);
var
  FgColor, BgColor, NewColor: TColor;
  Title: WideString;
begin
  if (SwScheme = nil) or not SwScheme.SectionColors(SwSection, FgColor,
     BgColor) then
    Exit;
  if ABack then
  begin
    NewColor := SchemeShownBack(BgColor);
    Title := 'Background: ';
  end
  else
  begin
    NewColor := FgColor;
    Title := 'Foreground: ';
  end;
  Title := Title + WideString(SchemeSectionCaption(SwSection));
  if not ChooseColor(NewColor, Title) then
    Exit;
  if ABack then
    BgColor := NewColor
  else
    FgColor := NewColor;
  SwScheme.SetSectionColors(SwSection, FgColor, BgColor);
  FSwSchemes[FSwCur].Dirty := True;
end;

// Таблица File types из alias.ini, встроенных соответствий и своих схем
procedure TFarView.SwLoadTypes;
var
  Rows: TStringList;
  RowIdx, TabPos: Integer;
  ExtName, Rest: string;
begin
  FSwTypesLoaded := True;
  Rows := TStringList.Create;
  try
    SchemeAliasRows(FSchemesDir, Rows);
    SetLength(FSwTypes, Rows.Count);
    for RowIdx := 0 to Rows.Count - 1 do
    begin
      ExtName := Rows.Names[RowIdx];
      Rest := Copy(Rows[RowIdx], Length(ExtName) + 2, MaxInt);
      TabPos := Pos(#9, Rest);
      FSwTypes[RowIdx].Ext := ExtName;
      FSwTypes[RowIdx].Scheme := Copy(Rest, 1, TabPos - 1);
      FSwTypes[RowIdx].From := Copy(Rest, TabPos + 1, MaxInt);
      if FSwTypes[RowIdx].From = SchemeFromAlias then
        FSwTypes[RowIdx].Kind := 0
      else if FSwTypes[RowIdx].From = SchemeFromBuiltin then
        FSwTypes[RowIdx].Kind := 1
      else
        FSwTypes[RowIdx].Kind := 2;
      FSwTypes[RowIdx].Changed := False;
    end;
  finally
    Rows.Free;
  end;
end;

// Список под полем: файлы схем (вкладка 1) или схема для типа (вкладка 3)
procedure TFarView.SwOpenDrop;
var
  NameIdx, StartIdx: Integer;
  Current: string;
begin
  SetLength(FSwDropItems, 0);
  FSwDropIdx := 0;
  FSwDropTop := 0;
  if FSwPage = 0 then
  begin
    if FSwCur < 0 then
      Exit;
    StartIdx := 0;
    Current := FSwSchemes[FSwCur].Key;
  end
  else
  begin
    if (FSwTypeRow < 0) or (FSwTypeRow > High(FSwTypes)) then
      Exit;
    StartIdx := 1;   // без •default•.clr
    Current := FSwTypes[FSwTypeRow].Scheme;
  end;
  for NameIdx := StartIdx to FSwNames.Count - 1 do
  begin
    SetLength(FSwDropItems, Length(FSwDropItems) + 1);
    FSwDropItems[High(FSwDropItems)] := FSwNames[NameIdx];
    if FSwNames[NameIdx] = Current then
      FSwDropIdx := High(FSwDropItems);
  end;
  FSwDropOpen := Length(FSwDropItems) > 0;
  if not FSwDropOpen then
    Status(FarProduct + ': в папке схем нет файлов .clr');
end;

procedure TFarView.SwDropChoose;
var
  Chosen: string;
begin
  FSwDropOpen := False;
  if (FSwDropIdx < 0) or (FSwDropIdx > High(FSwDropItems)) then
    Exit;
  Chosen := FSwDropItems[FSwDropIdx];
  if FSwPage = 0 then
    SwSelectScheme(Chosen)
  else if (FSwTypeRow >= 0) and (FSwTypeRow <= High(FSwTypes)) then
  begin
    FSwTypes[FSwTypeRow].Scheme := Chosen;
    FSwTypes[FSwTypeRow].Changed := True;
    FSwTypes[FSwTypeRow].Kind := 0;
    FSwTypes[FSwTypeRow].From := SchemeFromAlias;
    if FSwTypesDel.IndexOf(FSwTypes[FSwTypeRow].Ext) >= 0 then
      FSwTypesDel.Delete(FSwTypesDel.IndexOf(FSwTypes[FSwTypeRow].Ext));
  end;
end;

// Список закрыт без выбора: новая строка типа без схемы - убрать
procedure TFarView.SwDropCancel;
var
  RowIdx: Integer;
begin
  FSwDropOpen := False;
  if (FSwPage = 2) and (FSwTypeRow >= 0) and (FSwTypeRow <= High(FSwTypes)) and
     (FSwTypes[FSwTypeRow].Scheme = '') then
  begin
    for RowIdx := FSwTypeRow to High(FSwTypes) - 1 do
      FSwTypes[RowIdx] := FSwTypes[RowIdx + 1];
    SetLength(FSwTypes, Length(FSwTypes) - 1);
    if FSwTypeRow > High(FSwTypes) then
      FSwTypeRow := High(FSwTypes);
    if FSwTypeRow < 0 then
      FSwTypeRow := 0;
  end;
end;

// File types: новое расширение принято - строка и список схем для неё
procedure TFarView.SwAddTypeDone;
var
  ExtName: string;
  RowIdx, Place: Integer;
begin
  FSwAdding := False;
  ExtName := LowerCase(Trim(string(FSwEditText)));
  if Copy(ExtName, 1, 2) = '*.' then
    Delete(ExtName, 1, 2);
  if (ExtName <> '') and (ExtName[1] = '.') then
    Delete(ExtName, 1, 1);
  FSwFocus := swzGrid;
  if (ExtName = '') or (Pos('=', ExtName) > 0) or (Pos('.', ExtName) > 0) or
     (Pos(' ', ExtName) > 0) then
  begin
    Status(FarProduct + ': расширение - без точки внутри и без "=", ' +
      'например: inc');
    Exit;
  end;
  for RowIdx := 0 to High(FSwTypes) do
    if FSwTypes[RowIdx].Ext = ExtName then
    begin
      FSwTypeRow := RowIdx;
      if FSwTypes[RowIdx].Kind = 2 then
        Status(FarProduct + ': у *.' + ExtName + ' своя схема ' + ExtName +
          '.clr')
      else
        SwOpenDrop;
      Exit;
    end;
  Place := 0;
  while (Place <= High(FSwTypes)) and (FSwTypes[Place].Ext < ExtName) do
    Inc(Place);
  SetLength(FSwTypes, Length(FSwTypes) + 1);
  for RowIdx := High(FSwTypes) downto Place + 1 do
    FSwTypes[RowIdx] := FSwTypes[RowIdx - 1];
  FSwTypes[Place].Ext := ExtName;
  FSwTypes[Place].Scheme := '';
  FSwTypes[Place].From := SchemeFromAlias;
  FSwTypes[Place].Kind := 0;
  FSwTypes[Place].Changed := True;
  FSwTypeRow := Place;
  SwOpenDrop;
end;

procedure TFarView.SwDeleteType;
var
  RowIdx: Integer;
begin
  if (FSwTypeRow < 0) or (FSwTypeRow > High(FSwTypes)) then
    Exit;
  if FSwTypes[FSwTypeRow].Kind <> 0 then
  begin
    Status(FarProduct + ': удаляются только строки alias.ini; ' +
      'встроенное соответствие можно переназначить (Enter)');
    Exit;
  end;
  if FSwTypesDel.IndexOf(FSwTypes[FSwTypeRow].Ext) < 0 then
    FSwTypesDel.Add(FSwTypes[FSwTypeRow].Ext);
  for RowIdx := FSwTypeRow to High(FSwTypes) - 1 do
    FSwTypes[RowIdx] := FSwTypes[RowIdx + 1];
  SetLength(FSwTypes, Length(FSwTypes) - 1);
  if FSwTypeRow > High(FSwTypes) then
    FSwTypeRow := High(FSwTypes);
  if FSwTypeRow < 0 then
    FSwTypeRow := 0;
end;

// Расширения, подсвеченные схемой AKey: '*.bas, *.cfg'
function TFarView.SwTypeUsers(const AKey: string): string;
var
  RowIdx: Integer;
begin
  Result := '';
  for RowIdx := 0 to High(FSwTypes) do
    if (FSwTypes[RowIdx].Scheme = AKey) and
       ((FSwTypes[RowIdx].Kind = 2) or
        not FileExists(FSchemesDir + FSwTypes[RowIdx].Ext + '.clr')) then
    begin
      if Result <> '' then
        Result := Result + ', ';
      Result := Result + '*.' + FSwTypes[RowIdx].Ext;
    end;
end;

// File types, F4: схема строки - на вкладку Color schemes
procedure TFarView.SwEditTypeScheme;
var
  SchemeKey, Users: string;
begin
  if (FSwTypeRow < 0) or (FSwTypeRow > High(FSwTypes)) or
     (FSwTypes[FSwTypeRow].Scheme = '') then
    Exit;
  SchemeKey := FSwTypes[FSwTypeRow].Scheme;
  SwSelectScheme(SchemeKey);
  if FSwCur < 0 then
    Exit;
  FSwPage := 0;
  FSwFocus := swzGrid;
  Users := SwTypeUsers(SchemeKey);
  if Pos(',', Users) > 0 then
    Status(FarProduct + ': ' + SchemeKey + '.clr - общая для ' + Users +
      '; своя схема для одного расширения - F5 на вкладке File types')
  else
    SwHint;
end;

// File types, F5: своя схема <ext>.clr - копия схемы строки. В памяти,
// пишется по Save & Exit; строка alias.ini расширения - на удаление
procedure TFarView.SwCopyTypeScheme;
var
  ExtName, SourceKey: string;
  Scheme: TClrScheme;
  NameIdx: Integer;
begin
  if (FSwTypeRow < 0) or (FSwTypeRow > High(FSwTypes)) then
    Exit;
  ExtName := FSwTypes[FSwTypeRow].Ext;
  SourceKey := FSwTypes[FSwTypeRow].Scheme;
  if (FSwTypes[FSwTypeRow].Kind = 2) or (SourceKey = ExtName) then
  begin
    Status(FarProduct + ': у *.' + ExtName + ' уже своя схема ' + ExtName +
      '.clr - F4 - править');
    Exit;
  end;
  if FileExists(FSchemesDir + ExtName + '.clr') then
  begin
    Status(FarProduct + ': файл ' + ExtName + '.clr уже есть - он и ' +
      'действует для *.' + ExtName);
    Exit;
  end;
  if SourceKey = '' then
  begin
    Status(FarProduct + ': у строки нет схемы - Enter - выбрать');
    Exit;
  end;
  // Источник - с правками, если уже открыт в окне
  Scheme := SchemeLoadForEdit(FSchemesDir, SourceKey, FSchemeTheme,
    FSchemeFontColor, FSchemeBgColor);
  if Scheme = nil then
  begin
    Status(FarProduct + ': схема не прочитана: ' + SourceKey + '.clr');
    Exit;
  end;
  for NameIdx := 0 to High(FSwSchemes) do
    if (FSwSchemes[NameIdx].Key = SourceKey) and
       FSwSchemes[NameIdx].Dirty then
    begin
      // Несохранённые правки источника переходят в копию: источник
      // пишется в <ext>.clr, читается как схема расширения, файл убирается
      // (запишется по Save & Exit)
      FreeAndNil(Scheme);
      try
        FSwSchemes[NameIdx].Scheme.SaveClrSchemaTo(FSchemesDir + ExtName +
          '.clr');
        Scheme := SchemeLoadForEdit(FSchemesDir, ExtName, FSchemeTheme,
          FSchemeFontColor, FSchemeBgColor);
      except
        Scheme := nil;
      end;
      SysUtils.DeleteFile(FSchemesDir + ExtName + '.clr');
      if Scheme = nil then
      begin
        Status(FarProduct + ': копия не прочитана: ' + ExtName + '.clr');
        Exit;
      end;
      Break;
    end;
  SetLength(FSwSchemes, Length(FSwSchemes) + 1);
  FSwSchemes[High(FSwSchemes)].Key := ExtName;
  FSwSchemes[High(FSwSchemes)].Scheme := Scheme;
  FSwSchemes[High(FSwSchemes)].Dirty := True;
  // В список файлов схем - по алфавиту, после •default•.clr
  if FSwNames.IndexOf(ExtName) < 0 then
  begin
    NameIdx := 1;
    while (NameIdx < FSwNames.Count) and (FSwNames[NameIdx] < ExtName) do
      Inc(NameIdx);
    FSwNames.Insert(NameIdx, ExtName);
  end;
  if (FSwTypes[FSwTypeRow].Kind = 0) and
     (FSwTypesDel.IndexOf(ExtName) < 0) then
    FSwTypesDel.Add(ExtName);
  FSwTypes[FSwTypeRow].Scheme := ExtName;
  FSwTypes[FSwTypeRow].Kind := 2;
  FSwTypes[FSwTypeRow].From := SchemeFromOwn;
  FSwTypes[FSwTypeRow].Changed := True;
  SwSelectScheme(ExtName);
  FSwPage := 0;
  FSwFocus := swzGrid;
  Status(FarProduct + ': ' + ExtName + '.clr - копия ' + SourceKey +
    '.clr для *.' + ExtName + '; запишется по Save & Exit');
end;

procedure TFarView.SwClose;
begin
  FSwOpen := False;
  FSwDropOpen := False;
  FSwEditing := False;
  SwFreeAll;
  Invalidate;
end;

// Save & Exit: схемы, alias.ini, настройки редактора. Ошибка - окно
// остаётся открытым
procedure TFarView.SwSaveExit;
var
  TabValue, SchemeIdx, RowIdx, Saved: Integer;
  FailText: string;
begin
  if FSwEditing then
    SwCommitLine;
  TabValue := StrToIntDef(Trim(string(FSwTabText)), 0);
  if (TabValue < 1) or (TabValue > 32) then
  begin
    SwSetPage(1);
    SwSetFocus(swzField);
    Status(FarProduct + ': шаг табуляции - от 1 до 32');
    Exit;
  end;
  Saved := 0;
  FailText := '';
  for SchemeIdx := 0 to High(FSwSchemes) do
    if FSwSchemes[SchemeIdx].Dirty then
    try
      FSwSchemes[SchemeIdx].Scheme.SaveClrSchemaTo(SchemeEditPath(FSchemesDir,
        FSwSchemes[SchemeIdx].Key));
      FSwSchemes[SchemeIdx].Dirty := False;
      Inc(Saved);
    except
      on Err: Exception do
        FailText := string(SchemeKeyTitle(FSwSchemes[SchemeIdx].Key)) + ': ' +
          Err.Message;
    end;
  for RowIdx := 0 to FSwTypesDel.Count - 1 do
    if not SchemeAliasSet(FSchemesDir, FSwTypesDel[RowIdx], '') then
      FailText := 'alias.ini';
  for RowIdx := 0 to High(FSwTypes) do
    if FSwTypes[RowIdx].Changed and (FSwTypes[RowIdx].Scheme <> '') and
       (FSwTypes[RowIdx].Kind = 0) then
    begin
      if SchemeAliasSet(FSchemesDir, FSwTypes[RowIdx].Ext,
         FSwTypes[RowIdx].Scheme) then
        FSwTypes[RowIdx].Changed := False
      else
        FailText := 'alias.ini';
    end;
  FSwTypesDel.Clear;
  if FailText <> '' then
  begin
    Status(FarProduct + ': не записано: ' + FailText);
    Exit;
  end;
  if TabValue <> FEditTabSize then
  begin
    FEditTabSize := TabValue;
    if FEditor <> nil then
      FEditor.TabSize := TabValue;
    if FViewer <> nil then
      FViewer.TabSize := TabValue;
    SchemeIniWrite('Editor', 'TabChars', IntToStr(TabValue));
  end;
  if FSwLineNumbers <> FEditLineNumbers then
  begin
    FEditLineNumbers := FSwLineNumbers;
    SchemeIniWrite(FarIniSection, 'EditLineNumbers',
      IntToStr(Ord(FEditLineNumbers)));
  end;
  SwClose;
  SchemeReloadEditor;
  if FEditor <> nil then
    EditEnsureVisible;
  Status(FarProduct + ': Schemes - записано (схем: ' + IntToStr(Saved) + ')');
end;

procedure TFarView.SwButton(AIndex: Integer);
begin
  if AIndex = 0 then
    SwSaveExit
  else
  begin
    SwClose;
    Status(FarProduct + ': Schemes - изменения не записаны');
  end;
end;

// Строк в таблице: столько поместилось при последней отрисовке
function TFarView.SwRowCount: Integer;
begin
  if FSwPage = 0 then
    Result := FSwSections.Count
  else
    Result := Length(FSwTypes);
end;

procedure TFarView.SwMoveRow(ADelta: Integer);
var
  RowNo: Integer;
begin
  if FSwPage = 0 then
    RowNo := FSwRow
  else
    RowNo := FSwTypeRow;
  Inc(RowNo, ADelta);
  if RowNo > SwRowCount - 1 then
    RowNo := SwRowCount - 1;
  if RowNo < 0 then
    RowNo := 0;
  if FSwPage = 0 then
  begin
    FSwRow := RowNo;
    SwFixCol(1);
  end
  else
    FSwTypeRow := RowNo;
end;

function TFarView.SwDropKey(AKey: Word): Boolean;
var
  ItemCount: Integer;
begin
  Result := True;
  ItemCount := Length(FSwDropItems);
  case AKey of
    VK_ESCAPE, VK_F10:
      SwDropCancel;
    VK_RETURN, VK_SPACE:
      SwDropChoose;
    VK_UP:
      if FSwDropIdx > 0 then
        Dec(FSwDropIdx);
    VK_DOWN:
      if FSwDropIdx < ItemCount - 1 then
        Inc(FSwDropIdx);
    VK_PRIOR:
      FSwDropIdx := FSwDropIdx - FSwDropRows + 1;
    VK_NEXT:
      FSwDropIdx := FSwDropIdx + FSwDropRows - 1;
    VK_HOME:
      FSwDropIdx := 0;
    VK_END:
      FSwDropIdx := ItemCount - 1;
  end;
  if FSwDropIdx > ItemCount - 1 then
    FSwDropIdx := ItemCount - 1;
  if FSwDropIdx < 0 then
    FSwDropIdx := 0;
end;

// Клавиши окна Schemes. False - клавиша - символ поля ввода (WM_CHAR)
function TFarView.SwKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
var
  IsEditKey: Boolean;
  EditText: WideString;
  EditPos: Integer;
begin
  Result := True;
  if FSwDropOpen then
  begin
    SwDropKey(AKey);
    Exit;
  end;
  // Вкладки: Ctrl+Tab, Ctrl+PgDn / Ctrl+PgUp
  if ACtrl and ((AKey = VK_TAB) or (AKey = VK_NEXT) or (AKey = VK_PRIOR)) then
  begin
    if (AKey = VK_PRIOR) or ((AKey = VK_TAB) and AShift) then
      SwSetPage(FSwPage - 1)
    else
      SwSetPage(FSwPage + 1);
    Exit;
  end;
  if AKey = VK_TAB then
  begin
    if AShift then
      SwMoveFocus(-1)
    else
      SwMoveFocus(1);
    Exit;
  end;
  // Поля ввода: строка данных, новое расширение, шаг табуляции
  IsEditKey := (FSwFocus = swzLine) or ((FSwFocus = swzField) and
    (FSwPage = 1));
  if IsEditKey then
  begin
    case AKey of
      VK_ESCAPE:
        if FSwFocus = swzLine then
        begin
          // Отмена правки
          FSwEditing := False;
          if FSwPage = 2 then
            FSwAdding := False;
          FSwFocus := swzGrid;
          SwHint;
        end
        else
          SwSetFocus(swzCancel);
      VK_RETURN:
        if FSwFocus = swzLine then
        begin
          if FSwPage = 2 then
            SwAddTypeDone
          else
          begin
            SwCommitLine;
            FSwFocus := swzGrid;
            SwHint;
          end;
        end
        else
          SwMoveFocus(1);
      VK_UP:
        SwMoveFocus(-1);
      VK_DOWN:
        SwMoveFocus(1);
      VK_BACK, VK_DELETE, VK_LEFT, VK_RIGHT, VK_HOME, VK_END:
        begin
          if FSwFocus = swzLine then
          begin
            EditText := FSwEditText;
            EditPos := FSwEditPos;
            PickEditKey(EditText, EditPos, AKey, #0);
            FSwEditText := EditText;
            FSwEditPos := EditPos;
          end
          else
          begin
            EditText := FSwTabText;
            EditPos := FSwTabPos;
            PickEditKey(EditText, EditPos, AKey, #0);
            FSwTabText := EditText;
            FSwTabPos := EditPos;
          end;
        end;
    else
      // Символ - придёт WM_CHAR
      if not ((AKey >= VK_F1) and (AKey <= VK_F12)) then
        Result := False;
    end;
    Exit;
  end;
  if (AKey = VK_ESCAPE) or (AKey = VK_F10) then
  begin
    // Окно закрывают только кнопки: Esc - к кнопке Cancel
    SwSetFocus(swzCancel);
    Status(FarProduct + ': Enter - Cancel (закрыть без записи), ' +
      'Save & Exit - записать');
    Exit;
  end;
  case FSwFocus of
    swzTabs:
      case AKey of
        VK_LEFT:
          SwSetPage(FSwPage - 1);
        VK_RIGHT:
          SwSetPage(FSwPage + 1);
        VK_DOWN, VK_RETURN:
          SwMoveFocus(1);
        VK_UP:
          SwMoveFocus(-1);
      end;
    swzField:
      // Вкладка 1: файл схемы
      case AKey of
        VK_RETURN, VK_SPACE, VK_F4:
          SwOpenDrop;
        VK_LEFT, VK_RIGHT:
          if (FSwNames.Count > 0) and (FSwCur >= 0) then
          begin
            EditPos := FSwNames.IndexOf(FSwSchemes[FSwCur].Key);
            if AKey = VK_LEFT then
              EditPos := (EditPos - 1 + FSwNames.Count) mod FSwNames.Count
            else
              EditPos := (EditPos + 1) mod FSwNames.Count;
            SwSelectScheme(FSwNames[EditPos]);
          end;
        VK_DOWN:
          if AAlt then
            SwOpenDrop
          else
            SwMoveFocus(1);
        VK_UP:
          SwMoveFocus(-1);
      end;
    swzGrid:
      if FSwPage = 1 then
        case AKey of
          VK_SPACE, VK_RETURN:
            FSwLineNumbers := not FSwLineNumbers;
          VK_UP:
            SwMoveFocus(-1);
          VK_DOWN:
            SwMoveFocus(1);
        end
      else
        case AKey of
          VK_UP:
            if (FSwPage = 0) and (FSwRow = 0) or
               (FSwPage = 2) and (FSwTypeRow = 0) then
              SwMoveFocus(-1)
            else
              SwMoveRow(-1);
          VK_DOWN:
            SwMoveRow(1);
          VK_PRIOR:
            SwMoveRow(-FSwGridRows + 1);
          VK_NEXT:
            SwMoveRow(FSwGridRows - 1);
          VK_HOME:
            SwMoveRow(-MaxInt div 2);
          VK_END:
            SwMoveRow(MaxInt div 2);
          VK_LEFT, VK_RIGHT:
            if FSwPage = 0 then
            begin
              if AKey = VK_LEFT then
                FSwCol := (FSwCol + 2) mod 3
              else
                FSwCol := (FSwCol + 1) mod 3;
              if AKey = VK_LEFT then
                SwFixCol(-1)
              else
                SwFixCol(1);
            end;
          VK_F5:
            if FSwPage = 2 then
              SwCopyTypeScheme;
          VK_RETURN, VK_SPACE, VK_F4:
            if (FSwPage = 2) and (AKey = VK_F4) then
              SwEditTypeScheme
            else if FSwPage = 0 then
            begin
              if (AKey <> VK_F4) and (FSwCol < 2) and SwCellOk(SwSection,
                 FSwCol) then
                SwChooseColor(FSwCol = 1)
              else if SwCellOk(SwSection, 2) then
                SwSetFocus(swzLine)
              else
                Status(FarProduct + ': у раздела нет строки данных');
            end
            else if (FSwTypeRow >= 0) and (FSwTypeRow <= High(FSwTypes)) then
            begin
              if FSwTypes[FSwTypeRow].Kind = 2 then
                Status(FarProduct + ': у *.' + FSwTypes[FSwTypeRow].Ext +
                  ' своя схема - она важнее соответствия')
              else
                SwOpenDrop;
            end;
          VK_INSERT:
            if FSwPage = 2 then
            begin
              FSwAdding := True;
              FSwEditText := '';
              FSwEditPos := 0;
              FSwFocus := swzLine;
              SwHint;
            end;
          VK_DELETE:
            if FSwPage = 2 then
              SwDeleteType;
        end;
    swzSave, swzCancel:
      case AKey of
        VK_RETURN, VK_SPACE:
          SwButton(FSwFocus - swzSave);
        VK_LEFT, VK_UP:
          SwMoveFocus(-1);
        VK_RIGHT, VK_DOWN:
          SwMoveFocus(1);
      end;
  end;
end;

procedure TFarView.SwChar(ACh: WideChar);
begin
  if FSwDropOpen then
    Exit;
  if FSwFocus = swzLine then
  begin
    Insert(WideString(ACh), FSwEditText, FSwEditPos + 1);
    Inc(FSwEditPos);
  end
  else if (FSwFocus = swzField) and (FSwPage = 1) then
  begin
    Insert(WideString(ACh), FSwTabText, FSwTabPos + 1);
    Inc(FSwTabPos);
  end;
end;

procedure TFarView.SwWheel(ADelta: Integer);
begin
  if FSwDropOpen then
  begin
    FSwDropIdx := FSwDropIdx + ADelta;
    if FSwDropIdx > High(FSwDropItems) then
      FSwDropIdx := High(FSwDropItems);
    if FSwDropIdx < 0 then
      FSwDropIdx := 0;
  end
  else if FSwPage <> 1 then
    SwMoveRow(ADelta);
end;

// Поле ввода с кареткой: AText с позиции прокрутки, каретка - если фокус
procedure TFarView.SwPutEdit(ACol, ARow, AWidth: Integer;
  const AText: WideString; APos: Integer; AFocused: Boolean);
var
  Scroll, CaretX: Integer;
begin
  Scroll := 0;
  if AFocused and (APos > AWidth - 1) then
    Scroll := APos - AWidth + 1;
  PutText(ACol, ARow, AWidth, Copy(AText, Scroll + 1, AWidth),
    FPal[fpDlgEditText], FPal[fpDlgEditBack]);
  if AFocused then
  begin
    CaretX := (ACol + APos - Scroll) * FCellW;
    FBuffer.Canvas.Brush.Style := bsSolid;
    FBuffer.Canvas.Brush.Color := FPal[fpDlgEditText];
    FBuffer.Canvas.FillRect(Rect(CaretX, ARow * FCellH + 1, CaretX + 2,
      (ARow + 1) * FCellH - 1));
  end;
end;

procedure TFarView.DrawSchemeWin;
var
  BoxW, BoxH, BoxLeft, BoxTop, Inner, InnerW, Row, SepY, TabIdx, ColPos: Integer;
  PageTop, PageBottom, RowIdx, ShowIdx, ButtonIdx, ButtonsW, CapW: Integer;
  Back, Fore, CellFore, CellBack, FgColor, BgColor, SampleFore: TColor;
  Caption, ShownText: WideString;
  SecName, DataText: string;
  Scheme: TClrScheme;
  IsCursor, HasColors: Boolean;

  procedure HLine(ARow: Integer);
  begin
    SepY := ARow * FCellH + FCellH div 2;
    with FBuffer.Canvas do
    begin
      Pen.Color := Fore;
      MoveTo((BoxLeft + 2) * FCellW + FCellW div 2 + 1, SepY);
      LineTo((BoxLeft + BoxW - 3) * FCellW + FCellW div 2, SepY);
    end;
  end;

  // Подпись или кнопка: с фокусом - цветом фокуса
  procedure PutFocused(ACol, ARow: Integer; const AText: WideString;
    AFocused: Boolean);
  begin
    if AFocused then
      PutText(ACol, ARow, Length(AText), AText, FPal[fpDlgFocusText],
        FPal[fpDlgFocusBack])
    else
      PutText(ACol, ARow, Length(AText), AText, Fore, Back);
  end;

  // Квадратик цвета в ячейке таблицы; ячейка под курсором - в скобках
  procedure PutSwatchCell(ACol, ARow: Integer; AColor: TColor;
    ASelected: Boolean);
  begin
    if ASelected then
    begin
      PutText(ACol - 1, ARow, 1, '[', FPal[fpDlgFocusText],
        FPal[fpDlgFocusBack]);
      PutText(ACol + FarSwatchCells, ARow, 1, ']', FPal[fpDlgFocusText],
        FPal[fpDlgFocusBack]);
    end;
    DrawSwatch(ACol, ARow, AColor, Fore);
  end;

begin
  BoxW := FCols - 4;
  if BoxW > 110 then
    BoxW := 110;
  BoxH := PanelHeight - 2;
  if BoxH > 34 then
    BoxH := 34;
  if (BoxW < 50) or (BoxH < 14) then
    Exit;
  BoxLeft := (FCols - BoxW) div 2;
  BoxTop := (PanelHeight - BoxH) div 2;
  if BoxTop < 0 then
    BoxTop := 0;
  Inner := BoxLeft + 4;
  InnerW := BoxW - 8;
  Back := FPal[fpDlgBack];
  Fore := FPal[fpDlgText];
  for Row := BoxTop to BoxTop + BoxH - 1 do
    FillCells(BoxLeft, Row, BoxW, Back);
  DrawBox(BoxLeft + 2, BoxTop + 1, BoxLeft + BoxW - 3, BoxTop + BoxH - 2, Fore);
  PutCentered(BoxLeft, BoxTop + 1, BoxW, ' Schemes ', Fore, Back);

  // Вкладки
  Row := BoxTop + 2;
  FSwTabsRow := Row;
  ColPos := Inner;
  for TabIdx := 0 to 2 do
  begin
    Caption := WideString(' ' + SwTabTexts[TabIdx] + ' ');
    FSwTabCol[TabIdx] := ColPos;
    if TabIdx = FSwPage then
    begin
      if FSwFocus = swzTabs then
        PutText(ColPos, Row, Length(Caption), Caption, FPal[fpDlgFocusText],
          FPal[fpDlgFocusBack])
      else
        PutText(ColPos, Row, Length(Caption), Caption, FPal[fpDlgEditText],
          FPal[fpDlgEditBack]);
    end
    else
      PutText(ColPos, Row, Length(Caption), Caption, Fore, Back);
    Inc(ColPos, Length(Caption) + 1);
  end;
  FSwTabCol[3] := ColPos;
  HLine(Row + 1);

  PageTop := Row + 2;
  PageBottom := BoxTop + BoxH - 5;   // последняя строка страницы
  FSwBtnRow := BoxTop + BoxH - 3;
  HLine(FSwBtnRow - 1);
  FSwGridRows := 1;
  Scheme := SwScheme;

  case FSwPage of
    0:
      begin
        // Файл схемы
        Row := PageTop;
        FSwFieldRow := Row;
        FSwFieldCol := Inner + 8;
        PutText(Inner, Row, 7, 'Scheme:', Fore, Back);
        if FSwCur >= 0 then
          Caption := ' ' + SchemeKeyTitle(FSwSchemes[FSwCur].Key)
        else
          Caption := '';
        if (FSwCur >= 0) and FSwSchemes[FSwCur].Dirty then
          Caption := Caption + ' *';
        if FSwFocus = swzField then
          PutText(FSwFieldCol, Row, 26, Caption, FPal[fpDlgFocusText],
            FPal[fpDlgFocusBack])
        else
          PutText(FSwFieldCol, Row, 26, Caption, FPal[fpDlgEditText],
            FPal[fpDlgEditBack]);
        // Delphi 7: '[' + WideChar - Incompatible types, WideString явно
        PutText(FSwFieldCol + 26, Row, 3,
          WideString('[') + WideChar($2193) + WideString(']'), Fore,
          Back);
        PutText(FSwFieldCol + 31, Row, InnerW - 39, '* - есть изменения',
          FarBlend(Fore, Back, 40), Back);

        // Заголовок таблицы
        Row := PageTop + 2;
        CapW := 32;
        if CapW > InnerW - 30 then
          CapW := InnerW - 30;
        FSwColText := Inner + CapW + 2;
        FSwColBack := FSwColText + FarSwatchCells + 3;
        FSwColData := FSwColBack + FarSwatchCells + 3;
        PutText(Inner, Row, CapW, 'Section', Fore, Back);
        PutText(FSwColText, Row, 4, 'Text', Fore, Back);
        PutText(FSwColBack, Row, 4, 'Back', Fore, Back);
        PutText(FSwColData, Row, 4, 'Data', Fore, Back);

        // Строки разделов; под таблицей - строка данных целиком
        FSwGridTop := Row + 1;
        FSwLineRow := PageBottom;
        FSwGridRows := FSwLineRow - 1 - FSwGridTop;
        if FSwGridRows < 1 then
          FSwGridRows := 1;
        if FSwRow < FSwTop then
          FSwTop := FSwRow;
        if FSwRow >= FSwTop + FSwGridRows then
          FSwTop := FSwRow - FSwGridRows + 1;
        if FSwTop < 0 then
          FSwTop := 0;
        for RowIdx := 0 to FSwGridRows - 1 do
        begin
          ShowIdx := FSwTop + RowIdx;
          if (Scheme = nil) or (ShowIdx >= FSwSections.Count) then
            Break;
          Row := FSwGridTop + RowIdx;
          SecName := FSwSections[ShowIdx];
          IsCursor := ShowIdx = FSwRow;
          if IsCursor then
            FillCells(Inner - 1, Row, InnerW + 2, FarBlend(Back, Fore, 18));
          Caption := WideString(SchemeSectionCaption(SecName));
          HasColors := SchemeSectionHasColors(SecName) and
            Scheme.SectionColors(SecName, FgColor, BgColor);
          if HasColors then
          begin
            // Подпись - цветами раздела, как в тексте
            SampleFore := FgColor;
            if SampleFore = clNone then
              SampleFore := FSchemeFontColor;
            PutText(Inner, Row, Length(Caption), Caption, SampleFore,
              SchemeShownBack(BgColor));
            PutSwatchCell(FSwColText, Row, FgColor, IsCursor and
              (FSwFocus = swzGrid) and (FSwCol = 0));
            PutSwatchCell(FSwColBack, Row, SchemeShownBack(BgColor),
              IsCursor and (FSwFocus = swzGrid) and (FSwCol = 1));
          end
          else if IsCursor then
            PutText(Inner, Row, Length(Caption), Caption, Fore,
              FarBlend(Back, Fore, 18))
          else
            PutText(Inner, Row, Length(Caption), Caption, Fore, Back);
          if SchemeSectionData(Scheme, SecName, DataText) then
          begin
            ShownText := WideString(DataText);
            if ShownText = '' then
              ShownText := '-';
            if IsCursor and (FSwFocus = swzGrid) and (FSwCol = 2) then
            begin
              CellFore := FPal[fpDlgFocusText];
              CellBack := FPal[fpDlgFocusBack];
            end
            else
            begin
              CellFore := Fore;
              if IsCursor then
                CellBack := FarBlend(Back, Fore, 18)
              else
                CellBack := Back;
            end;
            ColPos := Inner + InnerW - FSwColData;
            if Length(ShownText) > ColPos then
              ShownText := Copy(ShownText, 1, ColPos - 3) + '...';
            PutText(FSwColData, Row, Length(ShownText), ShownText, CellFore,
              CellBack);
          end;
        end;

        // Строка данных раздела под курсором
        Row := FSwLineRow;
        PutText(Inner, Row, 6, 'Data:', Fore, Back);
        if FSwEditing then
          SwPutEdit(Inner + 6, Row, InnerW - 6, FSwEditText, FSwEditPos,
            FSwFocus = swzLine)
        else if (Scheme <> nil) and SchemeSectionData(Scheme, SwSection,
           DataText) then
          PutText(Inner + 6, Row, InnerW - 6, WideString(DataText),
            FPal[fpDlgEditText], FPal[fpDlgEditBack])
        else
          PutText(Inner + 6, Row, InnerW - 6, '(у раздела нет строки данных)',
            FarBlend(Fore, Back, 40), Back);
      end;
    1:
      begin
        Row := PageTop + 1;
        FSwFieldRow := Row;
        FSwFieldCol := Inner + 18;
        PutFocused(Inner, Row, 'Tab size:', False);
        SwPutEdit(FSwFieldCol, Row, 6, FSwTabText, FSwTabPos,
          FSwFocus = swzField);
        PutText(FSwFieldCol + 8, Row, 20, '(1..32)', FarBlend(Fore, Back, 40),
          Back);
        Row := PageTop + 3;
        FSwGridTop := Row;
        if FSwLineNumbers then
          Caption := '[x] Line numbers'
        else
          Caption := '[ ] Line numbers';
        PutFocused(Inner, Row, Caption, FSwFocus = swzGrid);
        PutText(Inner + 18, Row, 40, '(номера строк слева в редакторе F4)',
          FarBlend(Fore, Back, 40), Back);
      end;
    2:
      begin
        Row := PageTop;
        CapW := 16;
        FSwColText := Inner + CapW;
        FSwColBack := FSwColText + 18;
        PutText(Inner, Row, CapW, 'Extension', Fore, Back);
        PutText(FSwColText, Row, 10, 'Scheme', Fore, Back);
        PutText(FSwColBack, Row, 10, 'Source', Fore, Back);
        FSwGridTop := Row + 1;
        FSwLineRow := PageBottom;
        FSwGridRows := FSwLineRow - 1 - FSwGridTop;
        if FSwGridRows < 1 then
          FSwGridRows := 1;
        if FSwTypeRow < FSwTypeTop then
          FSwTypeTop := FSwTypeRow;
        if FSwTypeRow >= FSwTypeTop + FSwGridRows then
          FSwTypeTop := FSwTypeRow - FSwGridRows + 1;
        if FSwTypeTop < 0 then
          FSwTypeTop := 0;
        for RowIdx := 0 to FSwGridRows - 1 do
        begin
          ShowIdx := FSwTypeTop + RowIdx;
          if ShowIdx > High(FSwTypes) then
            Break;
          Row := FSwGridTop + RowIdx;
          IsCursor := ShowIdx = FSwTypeRow;
          if IsCursor and (FSwFocus = swzGrid) then
          begin
            CellFore := FPal[fpDlgFocusText];
            CellBack := FPal[fpDlgFocusBack];
          end
          else if IsCursor then
          begin
            CellFore := Fore;
            CellBack := FarBlend(Back, Fore, 18);
          end
          else
          begin
            CellFore := Fore;
            CellBack := Back;
          end;
          FillCells(Inner - 1, Row, InnerW + 2, CellBack);
          PutText(Inner, Row, CapW, WideString('*.' + FSwTypes[ShowIdx].Ext),
            CellFore, CellBack);
          if FSwTypes[ShowIdx].Scheme <> '' then
            PutText(FSwColText, Row, 18, WideString(FSwTypes[ShowIdx].Scheme +
              '.clr'), CellFore, CellBack);
          DataText := FSwTypes[ShowIdx].From;
          if FSwTypes[ShowIdx].Changed then
            DataText := DataText + ' *';
          if (FSwTypes[ShowIdx].Kind <> 2) and
             FileExists(FSchemesDir + FSwTypes[ShowIdx].Ext + '.clr') then
            DataText := DataText + ' (не действует: есть своя ' +
              FSwTypes[ShowIdx].Ext + '.clr)';
          PutText(FSwColBack, Row, Inner + InnerW - FSwColBack,
            WideString(DataText), CellFore, CellBack);
        end;
        Row := FSwLineRow;
        if FSwAdding then
        begin
          PutText(Inner, Row, 15, 'New extension:', Fore, Back);
          SwPutEdit(Inner + 15, Row, 16, FSwEditText, FSwEditPos,
            FSwFocus = swzLine);
        end
        else
          PutText(Inner, Row, InnerW, 'Enter - схема, F4 - править, ' +
            'F5 - своя копия, Ins - добавить, Del - удалить',
            FarBlend(Fore, Back, 40), Back);
      end;
  end;

  // Кнопки
  ButtonsW := 0;
  for ButtonIdx := 0 to 1 do
    Inc(ButtonsW, Length(SwButtonTexts[ButtonIdx]) + 5);
  Dec(ButtonsW);
  ColPos := BoxLeft + (BoxW - ButtonsW) div 2;
  for ButtonIdx := 0 to 1 do
  begin
    Caption := WideString('[ ' + SwButtonTexts[ButtonIdx] + ' ]');
    FSwBtnCol[ButtonIdx] := ColPos;
    PutFocused(ColPos, FSwBtnRow, Caption, FSwFocus = swzSave + ButtonIdx);
    Inc(ColPos, Length(Caption) + 1);
  end;

  // Список схем - под полем (вкладка 1) или у строки типа (вкладка 3)
  if FSwDropOpen then
  begin
    FSwDropW := 28;
    if FSwPage = 0 then
    begin
      FSwDropLeft := FSwFieldCol;
      FSwDropTopRow := FSwFieldRow + 1;
    end
    else
    begin
      FSwDropLeft := FSwColText;
      FSwDropTopRow := FSwGridTop + FSwTypeRow - FSwTypeTop + 1;
    end;
    FSwDropRows := Length(FSwDropItems);
    if FSwDropTopRow + FSwDropRows + 2 > BoxTop + BoxH - 1 then
      FSwDropRows := BoxTop + BoxH - 3 - FSwDropTopRow;
    if FSwDropRows < 3 then
    begin
      // Мало места внизу - список выше строки
      FSwDropRows := Length(FSwDropItems);
      if FSwDropRows > 12 then
        FSwDropRows := 12;
      FSwDropTopRow := FSwDropTopRow - FSwDropRows - 3;
      if FSwDropTopRow < BoxTop then
        FSwDropTopRow := BoxTop;
    end;
    if FSwDropIdx < FSwDropTop then
      FSwDropTop := FSwDropIdx;
    if FSwDropIdx >= FSwDropTop + FSwDropRows then
      FSwDropTop := FSwDropIdx - FSwDropRows + 1;
    if FSwDropTop < 0 then
      FSwDropTop := 0;
    for Row := FSwDropTopRow to FSwDropTopRow + FSwDropRows + 1 do
      FillCells(FSwDropLeft, Row, FSwDropW, FPal[fpMenuBack]);
    DrawBox(FSwDropLeft, FSwDropTopRow, FSwDropLeft + FSwDropW - 1,
      FSwDropTopRow + FSwDropRows + 1, FPal[fpMenuFrame]);
    for RowIdx := 0 to FSwDropRows - 1 do
    begin
      ShowIdx := FSwDropTop + RowIdx;
      if ShowIdx > High(FSwDropItems) then
        Break;
      Caption := ' ' + SchemeKeyTitle(FSwDropItems[ShowIdx]);
      if ShowIdx = FSwDropIdx then
        PutText(FSwDropLeft + 1, FSwDropTopRow + 1 + RowIdx, FSwDropW - 2,
          Caption, FPal[fpMenuText], FPal[fpMenuCursorBack])
      else
        PutText(FSwDropLeft + 1, FSwDropTopRow + 1 + RowIdx, FSwDropW - 2,
          Caption, FPal[fpMenuText], FPal[fpMenuBack]);
    end;
  end;
end;

// Щелчок в окне Schemes
procedure TFarView.SwMouse(AX, AY: Integer);
var
  Col, Row, TabIdx, ButtonIdx, ShowIdx: Integer;
begin
  Col := AX div FCellW;
  Row := AY div FCellH;
  if FSwDropOpen then
  begin
    ShowIdx := FSwDropTop + Row - FSwDropTopRow - 1;
    if (Col > FSwDropLeft) and (Col < FSwDropLeft + FSwDropW - 1) and
       (Row > FSwDropTopRow) and (Row <= FSwDropTopRow + FSwDropRows) and
       (ShowIdx <= High(FSwDropItems)) then
    begin
      FSwDropIdx := ShowIdx;
      SwDropChoose;
    end
    else
      SwDropCancel;
    Exit;
  end;
  if Row = FSwTabsRow then
  begin
    for TabIdx := 0 to 2 do
      if (Col >= FSwTabCol[TabIdx]) and (Col < FSwTabCol[TabIdx + 1] - 1) then
        SwSetPage(TabIdx);
    Exit;
  end;
  if Row = FSwBtnRow then
  begin
    for ButtonIdx := 0 to 1 do
      if (Col >= FSwBtnCol[ButtonIdx]) and (Col < FSwBtnCol[ButtonIdx] +
         Length(SwButtonTexts[ButtonIdx]) + 4) then
      begin
        SwSetFocus(swzSave + ButtonIdx);
        SwButton(ButtonIdx);
        Exit;
      end;
    Exit;
  end;
  case FSwPage of
    0:
      if Row = FSwFieldRow then
      begin
        SwSetFocus(swzField);
        SwOpenDrop;
      end
      else if Row = FSwLineRow then
      begin
        if SwCellOk(SwSection, 2) then
          SwSetFocus(swzLine);
      end
      else if (Row >= FSwGridTop) and (Row < FSwGridTop + FSwGridRows) and
              (FSwTop + Row - FSwGridTop < FSwSections.Count) then
      begin
        if FSwEditing then
          SwCommitLine;
        FSwRow := FSwTop + Row - FSwGridTop;
        FSwFocus := swzGrid;
        // Щелчок по квадратику - сразу окно выбора цвета
        if (Col >= FSwColText) and (Col < FSwColText + FarSwatchCells) and
           SwCellOk(SwSection, 0) then
        begin
          FSwCol := 0;
          SwChooseColor(False);
        end
        else if (Col >= FSwColBack) and (Col < FSwColBack + FarSwatchCells) and
                SwCellOk(SwSection, 1) then
        begin
          FSwCol := 1;
          SwChooseColor(True);
        end
        else if (Col >= FSwColData) and SwCellOk(SwSection, 2) then
          FSwCol := 2
        else
          SwFixCol(1);
        SwHint;
      end;
    1:
      if Row = FSwFieldRow then
        SwSetFocus(swzField)
      else if Row = FSwGridTop then
      begin
        SwSetFocus(swzGrid);
        FSwLineNumbers := not FSwLineNumbers;
      end;
    2:
      if (Row >= FSwGridTop) and (Row < FSwGridTop + FSwGridRows) and
         (FSwTypeTop + Row - FSwGridTop <= High(FSwTypes)) then
      begin
        FSwTypeRow := FSwTypeTop + Row - FSwGridTop;
        FSwAdding := False;
        SwSetFocus(swzGrid);
      end;
  end;
end;

// ---------------------------------------------------------------------------
//  Редактор F4: поиск (F7) и замена (Ctrl+F7) - как в FAR.
//  Search for / Replace with - поля со списком прежних значений (стрелка
//  вниз), флажки Case sensitive, Whole words, Reverse search, Regular
//  expressions. Выделение в одной строке - сразу в поле поиска.
//  [ Search ] - следующее вхождение, [ All ] - список всех вхождений
//  (Enter - к вхождению). Замена спрашивает про каждое вхождение:
//  Replace / All / Skip / Cancel. Регулярные выражения - TRegExpr (только
//  сборка Free Pascal); в замене $1..$9 - группы.
// ---------------------------------------------------------------------------

function FarEdWordChar(ACh: WideChar): Boolean;
begin
  Result := ((ACh >= 'a') and (ACh <= 'z')) or ((ACh >= 'A') and (ACh <= 'Z')) or
    ((ACh >= '0') and (ACh <= '9')) or (ACh = '_') or (Ord(ACh) >= 192);
end;

// Окно поиска или замены
procedure TFarView.EditFindDialog(AReplace: Boolean);
var
  Ed: TFarEditor;
  Row1, Col1, Row2, Col2: Integer;
  SearchText: WideString;
begin
  Ed := FEditor;
  if Ed = nil then
    Exit;
  SearchText := FEditFind;
  // Выделение в одной строке - то, что ищем
  if Ed.SelRange(Row1, Col1, Row2, Col2) and (Row1 = Row2) and
     (Col2 > Col1) then
    SearchText := Ed.SelectedText;
  if AReplace then
    DlgOpen(fdEditReplace, 'Replace', ['Replace in the text'], False, False, False, '',
      ['Replace', 'Cancel'])
  else
    DlgOpen(fdEditFind, 'Search', ['Search in the text'], False, False, False, '',
      ['Search', 'All', 'Cancel']);
  DlgAddCombo('Search for:', SearchText, FEditFindHist);
  if AReplace then
    DlgAddCombo('Replace with:', FEditReplace, FEditReplHist);
  DlgAddCheck('Case sensitive', FEditFindCase);
  DlgAddCheck('Whole words', FEditFindWhole);
  DlgAddCheck('Reverse search', FEditFindReverse);
  DlgAddCheck('Regular expressions', FEditFindRegex);
  FDlgRow := 0;
end;

// Поля окна поиска / замены - в настройки поиска. False - искать нечего
function TFarView.EditFindTakeRows: Boolean;
var
  FirstCheck: Integer;
begin
  Result := False;
  if Length(FDlgRows) < 5 then
    Exit;
  FEditFind := FDlgRows[0].Text;
  FirstCheck := 1;
  if FDlgKind = fdEditReplace then
  begin
    FEditReplace := FDlgRows[1].Text;
    FarHistoryPush(FEditReplHist, FEditReplace, FarFindHistoryMax);
    FirstCheck := 2;
  end;
  if Length(FDlgRows) < FirstCheck + 4 then
    Exit;
  FEditFindCase := FDlgRows[FirstCheck].Index = 1;
  FEditFindWhole := FDlgRows[FirstCheck + 1].Index = 1;
  FEditFindReverse := FDlgRows[FirstCheck + 2].Index = 1;
  FEditFindRegex := FDlgRows[FirstCheck + 3].Index = 1;
  FarHistoryPush(FEditFindHist, FEditFind, FarFindHistoryMax);
  Result := FEditFind <> '';
  {$IFNDEF FPC}
  if FEditFindRegex then
  begin
    FEditFindRegex := False;
    Status(FarProduct + ': регулярные выражения есть только в uniFAR - ' +
      'ищется как текст');
  end;
  {$ENDIF}
end;

// Готовит поиск: текст в верхнем регистре или регулярное выражение.
// False - выражение с ошибкой
function TFarView.EditFindPrepare: Boolean;
begin
  Result := True;
  if FEditFindCase then
    FEditNeedle := FEditFind
  else
    FEditNeedle := WideUpperCase(FEditFind);
  {$IFDEF FPC}
  FreeAndNil(FEditRegex);
  if FEditFindRegex then
  begin
    FEditRegex := TRegExpr.Create;
    try
      if FEditFindWhole then
        FEditRegex.Expression := '\b(?:' + UnicodeString(FEditFind) + ')\b'
      else
        FEditRegex.Expression := UnicodeString(FEditFind);
      FEditRegex.ModifierI := not FEditFindCase;
      FEditRegex.Compile;
    except
      on Err: Exception do
      begin
        FreeAndNil(FEditRegex);
        Status(FarProduct + ': ошибка в выражении: ' + Err.Message);
        Result := False;
      end;
    end;
  end;
  {$ENDIF}
end;

// Вхождение в строке ALine, начиная с символа AFrom (с 1). ALast - взять
// последнее вхождение, которое начинается до ABefore (с 1; 0 - до конца)
function TFarView.EditMatchLine(const ALine: WideString; AFrom: Integer;
  ALast: Boolean; ABefore: Integer; var APos, ALen: Integer): Boolean;
var
  Hay: WideString;
  SearchPos, FoundPos, FoundLen, NeedleLen: Integer;
  WholeOk: Boolean;
begin
  Result := False;
  if AFrom < 1 then
    AFrom := 1;
  {$IFDEF FPC}
  if FEditRegex <> nil then
  begin
    if AFrom > Length(ALine) + 1 then
      Exit;
    FEditRegex.InputString := UnicodeString(ALine);
    SearchPos := AFrom;
    while (SearchPos <= Length(ALine)) and FEditRegex.ExecPos(SearchPos) do
    begin
      FoundPos := FEditRegex.MatchPos[0];
      FoundLen := FEditRegex.MatchLen[0];
      if (ABefore > 0) and (FoundPos >= ABefore) then
        Break;
      if FoundLen > 0 then
      begin
        APos := FoundPos;
        ALen := FoundLen;
        Result := True;
        if not ALast then
          Exit;
        SearchPos := FoundPos + 1;
      end
      else
        SearchPos := FoundPos + 1;
    end;
    Exit;
  end;
  {$ENDIF}
  NeedleLen := Length(FEditNeedle);
  if NeedleLen = 0 then
    Exit;
  if FEditFindCase then
    Hay := ALine
  else
    Hay := WideUpperCase(ALine);
  SearchPos := AFrom;
  while SearchPos <= Length(Hay) - NeedleLen + 1 do
  begin
    FoundPos := Pos(FEditNeedle, Copy(Hay, SearchPos, MaxInt));
    if FoundPos = 0 then
      Break;
    FoundPos := FoundPos + SearchPos - 1;
    if (ABefore > 0) and (FoundPos >= ABefore) then
      Break;
    WholeOk := True;
    if FEditFindWhole then
      WholeOk := ((FoundPos = 1) or not FarEdWordChar(Hay[FoundPos - 1])) and
        ((FoundPos + NeedleLen > Length(Hay)) or
         not FarEdWordChar(Hay[FoundPos + NeedleLen]));
    if WholeOk then
    begin
      APos := FoundPos;
      ALen := NeedleLen;
      Result := True;
      if not ALast then
        Exit;
    end;
    SearchPos := FoundPos + 1;
  end;
end;

// Следующее вхождение от каретки (назад - Reverse search); AWrap - по
// кругу. Найдено - выделено
function TFarView.EditFindStep(AWrap: Boolean): Boolean;
var
  Ed: TFarEditor;
  Row1, Col1, Row2, Col2, StartRow, StartCol, RowIdx, Pass: Integer;
  FoundPos, FoundLen: Integer;
  Found: Boolean;
begin
  Result := False;
  Ed := FEditor;
  if (Ed = nil) or (Ed.Count = 0) then
    Exit;
  if Ed.SelRange(Row1, Col1, Row2, Col2) then
  begin
    if FEditFindReverse then
    begin
      StartRow := Row1;
      StartCol := Col1;
    end
    else
    begin
      StartRow := Row2;
      StartCol := Col2;
    end;
  end
  else
  begin
    StartRow := Ed.Row;
    StartCol := Ed.Col;
  end;
  for Pass := 0 to Ord(AWrap) do
  begin
    if not FEditFindReverse then
    begin
      for RowIdx := 0 to Ed.Count - 1 do
      begin
        if (Pass = 0) and (RowIdx < StartRow) then
          Continue;
        if (Pass = 1) and (RowIdx > StartRow) then
          Break;
        if (Pass = 0) and (RowIdx = StartRow) then
          Found := EditMatchLine(Ed.Lines[RowIdx], StartCol + 1, False, 0,
            FoundPos, FoundLen)
        else
          Found := EditMatchLine(Ed.Lines[RowIdx], 1, False, 0, FoundPos,
            FoundLen);
        if Found then
        begin
          Ed.MoveTo(RowIdx, FoundPos - 1, False);
          Ed.MoveTo(RowIdx, FoundPos - 1 + FoundLen, True);
          Result := True;
          Exit;
        end;
      end;
    end
    else
    begin
      for RowIdx := Ed.Count - 1 downto 0 do
      begin
        if (Pass = 0) and (RowIdx > StartRow) then
          Continue;
        if (Pass = 1) and (RowIdx < StartRow) then
          Break;
        if (Pass = 0) and (RowIdx = StartRow) then
        begin
          if StartCol <= 0 then
            Continue;
          Found := EditMatchLine(Ed.Lines[RowIdx], 1, True, StartCol + 1,
            FoundPos, FoundLen);
        end
        else
          Found := EditMatchLine(Ed.Lines[RowIdx], 1, True, 0, FoundPos,
            FoundLen);
        if Found then
        begin
          // Назад: каретка - в начале вхождения
          Ed.MoveTo(RowIdx, FoundPos - 1 + FoundLen, False);
          Ed.MoveTo(RowIdx, FoundPos - 1, True);
          Result := True;
          Exit;
        end;
      end;
    end;
  end;
end;

// [ Search ] / [ All ] в окне поиска
procedure TFarView.EditFindConfirm(AAll: Boolean);
var
  Ok: Boolean;
begin
  Ok := EditFindTakeRows;
  DlgClose;
  if not Ok or not EditFindPrepare then
    Exit;
  if AAll then
    EditFindAll
  else
    EditFindNext;
end;

// Shift+F7, [ Search ]: дальше в ту же сторону
procedure TFarView.EditFindNext;
begin
  if (FEditor = nil) or (FEditFind = '') then
    Exit;
  if (FEditNeedle = '') and not EditFindPrepare then
    Exit;
  if EditFindStep(True) then
  begin
    EditEnsureVisible;
    Status(FarProduct + ': найдено - строка ' + IntToStr(FEditor.Row + 1) +
      ' (Shift+F7 - дальше)');
  end
  else
    Status(FarProduct + ': не найдено: ' + string(FEditFind));
  Invalidate;
end;

// [ All ]: все вхождения - меню 'строка:колонка  текст строки'
procedure TFarView.EditFindAll;
var
  Ed: TFarEditor;
  Items: TFarMenuItems;
  RowIdx, FromPos, FoundPos, FoundLen, LineCount, HitIdx, CharIdx: Integer;
  LineText, PlaceText: WideString;
  LineCounted: Boolean;
begin
  Ed := FEditor;
  if Ed = nil then
    Exit;
  SetLength(FEditHits, 0);
  LineCount := 0;
  for RowIdx := 0 to Ed.Count - 1 do
  begin
    FromPos := 1;
    LineCounted := False;
    while EditMatchLine(Ed.Lines[RowIdx], FromPos, False, 0, FoundPos,
          FoundLen) do
    begin
      SetLength(FEditHits, Length(FEditHits) + 1);
      FEditHits[High(FEditHits)].Row := RowIdx;
      FEditHits[High(FEditHits)].Col := FoundPos - 1;
      FEditHits[High(FEditHits)].Len := FoundLen;
      if not LineCounted then
      begin
        Inc(LineCount);
        LineCounted := True;
      end;
      FromPos := FoundPos + FoundLen;
      if Length(FEditHits) >= 5000 then
        Break;
    end;
    if Length(FEditHits) >= 5000 then
      Break;
  end;
  if Length(FEditHits) = 0 then
  begin
    Status(FarProduct + ': не найдено: ' + string(FEditFind));
    Exit;
  end;
  SetLength(Items, Length(FEditHits));
  for HitIdx := 0 to High(FEditHits) do
  begin
    LineText := Ed.Lines[FEditHits[HitIdx].Row];
    for CharIdx := 1 to Length(LineText) do
      if Ord(LineText[CharIdx]) < 32 then
        LineText[CharIdx] := ' ';
    PlaceText := WideString(IntToStr(FEditHits[HitIdx].Row + 1) + ':' +
      IntToStr(FEditHits[HitIdx].Col + 1));
    while Length(PlaceText) < 9 do
      PlaceText := PlaceText + ' ';
    Items[HitIdx].Text := PlaceText + '| ' + LineText;
    Items[HitIdx].Mark := ' ';
    Items[HitIdx].Tag := HitIdx;
  end;
  MenuOpen(fmEditFindAll, WideString('Occurrences: ' +
    IntToStr(Length(FEditHits)) + ', lines: ' + IntToStr(LineCount)), Items,
    0, FEditPanel);
  Status(FarProduct + ': Enter - к вхождению, Esc - закрыть');
end;

// Меню всех вхождений: Enter - к вхождению (выделено)
procedure TFarView.EditGoHit(AIndex: Integer);
begin
  if (FEditor = nil) or (AIndex < 0) or (AIndex > High(FEditHits)) then
    Exit;
  FEditor.MoveTo(FEditHits[AIndex].Row, FEditHits[AIndex].Col, False);
  FEditor.MoveTo(FEditHits[AIndex].Row, FEditHits[AIndex].Col +
    FEditHits[AIndex].Len, True);
  EditEnsureVisible;
end;

// Текст замены найденного: в регулярном выражении $1..$9 - группы
function TFarView.EditReplacement: WideString;
{$IFDEF FPC}
var
  Row1, Col1, Row2, Col2: Integer;
{$ENDIF}
begin
  Result := FEditReplace;
  {$IFDEF FPC}
  if (FEditRegex <> nil) and (FEditor <> nil) and
     FEditor.SelRange(Row1, Col1, Row2, Col2) and (Row1 = Row2) then
  begin
    FEditRegex.InputString := UnicodeString(FEditor.Lines[Row1]);
    if FEditRegex.ExecPos(Col1 + 1) and (FEditRegex.MatchPos[0] = Col1 + 1) then
      Result := WideString(FEditRegex.Substitute(UnicodeString(FEditReplace)));
  end;
  {$ENDIF}
end;

// [ Replace ] в окне замены: первое вхождение и вопрос о нём
procedure TFarView.EditReplaceConfirm;
var
  Ok: Boolean;
  Row1, Col1, Row2, Col2: Integer;
begin
  Ok := EditFindTakeRows;
  DlgClose;
  if not Ok or not EditFindPrepare then
    Exit;
  FEditReplCount := 0;
  // Вхождение, которое уже выделено, - тоже под замену: каретку - в его
  // начало (назад - в конец)
  if FEditor.SelRange(Row1, Col1, Row2, Col2) then
  begin
    if FEditFindReverse then
      FEditor.MoveTo(Row2, Col2, False)
    else
      FEditor.MoveTo(Row1, Col1, False);
  end;
  EditReplaceAsk;
end;

// Найти следующее и спросить: Replace / All / Skip / Cancel
procedure TFarView.EditReplaceAsk;
begin
  if not EditFindStep(False) then
  begin
    EditReplaceDone;
    Exit;
  end;
  EditEnsureVisible;
  DlgOpen(fdEditReplAsk, 'Replace', ['Replace', '"' + FEditor.SelectedText +
    '"', 'with', '"' + EditReplacement + '"'], True, False, False, '',
    ['Replace', 'All', 'Skip', 'Cancel']);
end;

procedure TFarView.EditReplaceDone;
begin
  if FEditReplCount > 0 then
    Status(FarProduct + ': заменено: ' + IntToStr(FEditReplCount))
  else
    Status(FarProduct + ': не найдено: ' + string(FEditFind));
  Invalidate;
end;

// Выделенное вхождение - на текст замены; каретка - куда искать дальше
procedure TFarView.EditReplaceOne;
var
  Row1, Col1, Row2, Col2: Integer;
  NewText: WideString;
begin
  if not FEditor.SelRange(Row1, Col1, Row2, Col2) then
    Exit;
  NewText := EditReplacement;
  FEditor.InsertText(NewText);
  Inc(FEditReplCount);
  if FEditFindReverse then
    FEditor.MoveTo(Row1, Col1, False);
end;

// Ответ на вопрос о замене (кнопка AButton)
procedure TFarView.EditReplaceAnswer(AButton: Integer);
var
  Guard: Integer;
begin
  DlgClose;
  case AButton of
    0:
      begin
        EditReplaceOne;
        EditReplaceAsk;
      end;
    1:
      begin
        // Все оставшиеся - без вопросов, до конца (назад - до начала)
        EditReplaceOne;
        Guard := 0;
        while EditFindStep(False) and (Guard < 100000) do
        begin
          EditReplaceOne;
          Inc(Guard);
        end;
        EditEnsureVisible;
        EditReplaceDone;
      end;
    2:
      // Skip: поиск - за выделенным вхождением (назад - перед ним)
      EditReplaceAsk;
  else
    begin
      FEditor.ClearSelection;
      EditReplaceDone;
    end;
  end;
end;

// Save setup (Shift+F9): папки панелей, сортировка, история - в editor.ini
procedure TFarView.SaveSetup;
begin
  if FIniName = '' then
    Exit;
  SaveState(FIniName);
  Status(FarProduct + ': настройки записаны в ' + ExtractFileName(FIniName));
end;

// ---------------------------------------------------------------------------
//  Состояние в editor.ini, раздел [Far]
// ---------------------------------------------------------------------------

procedure TFarView.LoadState(const AIniName: string;
  const ADefaultDir: WideString);
const
  PathKeys: array[0..1] of string = ('LeftPath', 'RightPath');
  FileKeys: array[0..1] of string = ('LeftFile', 'RightFile');
  SidePrefix: array[0..1] of string = ('Left', 'Right');
var
  Ini: TBufIniFile;
  PanelIndex, DriveIndex, HistoryCount, HistoryIndex, SortIndex: Integer;
  SavedPath, SavedFile, ChildName: WideString;
  ErrorText: string;
  Rules: TFarColorRules;
  Pal: TFarPalette;
begin
  Ini := TBufIniFile.Create(AIniName);
  try
    // Последние папки дисков и история папок
    for DriveIndex := 0 to 25 do
      FDriveLast[DriveIndex] := FarDecodePath(Ini.ReadString(FarIniSection,
        'Drive' + Chr(Ord('A') + DriveIndex), ''));
    HistoryCount := Ini.ReadInteger(FarHistorySection, 'Count', 0);
    if HistoryCount > FarHistoryMax then
      HistoryCount := FarHistoryMax;
    if HistoryCount < 0 then
      HistoryCount := 0;
    SetLength(FHistory, 0);
    SetLength(FHistoryLock, 0);
    for HistoryIndex := 1 to HistoryCount do
    begin
      SavedPath := FarDecodePath(Ini.ReadString(FarHistorySection,
        'Folder' + IntToStr(HistoryIndex), ''));
      if SavedPath <> '' then
      begin
        SetLength(FHistory, Length(FHistory) + 1);
        SetLength(FHistoryLock, Length(FHistory));
        FHistory[High(FHistory)] := SavedPath;
        FHistoryLock[High(FHistory)] := Ini.ReadBool(FarHistorySection,
          'Lock' + IntToStr(HistoryIndex), False);
      end;
    end;

    for PanelIndex := 0 to 1 do
    begin
      // Сортировка панели - до чтения папки
      SortIndex := Ini.ReadInteger(FarIniSection,
        SidePrefix[PanelIndex] + 'Sort', 0);
      if (SortIndex < Ord(Low(TFarSortMode))) or
         (SortIndex > Ord(High(TFarSortMode))) then
        SortIndex := 0;
      FPanels[PanelIndex].FSortMode := TFarSortMode(SortIndex);
      FPanels[PanelIndex].FSortReverse := Ini.ReadInteger(FarIniSection,
        SidePrefix[PanelIndex] + 'SortReverse', 0) <> 0;
      FPanels[PanelIndex].FDirsFirst := Ini.ReadInteger(FarIniSection,
        SidePrefix[PanelIndex] + 'DirsFirst', 1) <> 0;
      FPanels[PanelIndex].FSelFirst := Ini.ReadInteger(FarIniSection,
        SidePrefix[PanelIndex] + 'SelFirst', 0) <> 0;

      SavedPath := FarDecodePath(Ini.ReadString(FarIniSection,
        PathKeys[PanelIndex], ''));
      SavedFile := FarDecodePath(Ini.ReadString(FarIniSection,
        FileKeys[PanelIndex], ''));
      // Папки нет - ближайшая существующая выше
      while (SavedPath <> '') and not FarDirExists(SavedPath) do
      begin
        SavedPath := FarParentOf(FarWithSlash(SavedPath), ChildName);
        SavedFile := '';
      end;
      if SavedPath = '' then
        SavedPath := ADefaultDir;
      if not FPanels[PanelIndex].ReadDir(SavedPath, SavedFile, ErrorText) then
        FPanels[PanelIndex].ReadDir(ADefaultDir, '', ErrorText);
    end;
    FHalfWidth := Ini.ReadInteger(FarIniSection, 'HalfWidth', 0);
    FIniName := AIniName;
    FPanelCut := Ini.ReadInteger(FarIniSection, 'PanelCut', 0);
    FPanelShift := Ini.ReadInteger(FarIniSection, 'PanelShift', 0);
    // Shift+F1: формат (0 - ZIP, 1 - 7z) и уровень сжатия (0..5, 3 - Normal)
    FArcAddFormat := Ini.ReadInteger(FarIniSection, 'ArcFormat', 0);
    FArcAddLevel := Ini.ReadInteger(FarIniSection, 'ArcLevel', 3);
    // Alt+F7: что искали
    FFindMask := FarDecodePath(Ini.ReadString(FarIniSection, 'FindMask',
      '*.*'));
    FFindText := FarDecodePath(Ini.ReadString(FarIniSection, 'FindText', ''));
    FFindCodePage := Ini.ReadInteger(FarIniSection, 'FindCodePage', 0);
    if (FFindCodePage < 0) or (FFindCodePage > 4) then
      FFindCodePage := 0;
    FFindCase := Ini.ReadInteger(FarIniSection, 'FindCase', 0) = 1;
    FFindWhole := Ini.ReadInteger(FarIniSection, 'FindWhole', 0) = 1;
    FFindFolders := Ini.ReadInteger(FarIniSection, 'FindFolders', 1) = 1;
    FFindArea := Ini.ReadInteger(FarIniSection, 'FindArea', 0);
    FPathCopyPauseMs := Ini.ReadInteger(FarIniSection, 'PathCopyPauseMs',
      FarPathCopyPauseDefault);
    if (FPathCopyPauseMs < 0) or (FPathCopyPauseMs > FarPathCopyPauseMax) then
      FPathCopyPauseMs := FarPathCopyPauseDefault;
    if (FFindArea < 0) or (FFindArea > 2) then
      FFindArea := 0;
    // История командной строки
    HistoryCount := Ini.ReadInteger(FarCmdHistorySection, 'Count', 0);
    if HistoryCount > FarCmdHistoryMax then
      HistoryCount := FarCmdHistoryMax;
    SetLength(FCmdHistory, 0);
    for HistoryIndex := 1 to HistoryCount do
    begin
      SavedPath := FarDecodePath(Ini.ReadString(FarCmdHistorySection,
        'Cmd' + IntToStr(HistoryIndex), ''));
      if SavedPath <> '' then
      begin
        SetLength(FCmdHistory, Length(FCmdHistory) + 1);
        FCmdHistory[High(FCmdHistory)] := SavedPath;
      end;
    end;
    FCmdHistPos := Length(FCmdHistory);
    // Alt+F7: прежние маски и тексты (списки полей)
    SetLength(FFindMaskHist, 0);
    SetLength(FFindTextHist, 0);
    for HistoryIndex := FarFindHistoryMax downto 1 do
    begin
      FarHistoryPush(FFindMaskHist, FarDecodePath(Ini.ReadString(
        FarFindHistorySection, 'Mask' + IntToStr(HistoryIndex), '')),
        FarFindHistoryMax);
      FarHistoryPush(FFindTextHist, FarDecodePath(Ini.ReadString(
        FarFindHistorySection, 'Text' + IntToStr(HistoryIndex), '')),
        FarFindHistoryMax);
      FarHistoryPush(FEditFindHist, FarDecodePath(Ini.ReadString(
        FarFindHistorySection, 'EdFind' + IntToStr(HistoryIndex), '')),
        FarFindHistoryMax);
      FarHistoryPush(FEditReplHist, FarDecodePath(Ini.ReadString(
        FarFindHistorySection, 'EdRepl' + IntToStr(HistoryIndex), '')),
        FarFindHistoryMax);
      FarHistoryPush(FSelMaskHist, FarDecodePath(Ini.ReadString(
        FarFindHistorySection, 'SelMask' + IntToStr(HistoryIndex), '')),
        FarFindHistoryMax);
    end;
    if Length(FEditFindHist) > 0 then
      FEditFind := FEditFindHist[0];
    if Length(FEditReplHist) > 0 then
      FEditReplace := FEditReplHist[0];
    if Length(FSelMaskHist) > 0 then
      FSelMask := FSelMaskHist[0];
    FEditFindCase := Ini.ReadInteger(FarIniSection, 'EdFindCase', 0) = 1;
    FEditFindWhole := Ini.ReadInteger(FarIniSection, 'EdFindWhole', 0) = 1;
    FEditFindReverse := Ini.ReadInteger(FarIniSection, 'EdFindReverse', 0) = 1;
    FEditFindRegex := Ini.ReadInteger(FarIniSection, 'EdFindRegex', 0) = 1;
    if Length(FFindMaskHist) = 0 then
      FarHistoryPush(FFindMaskHist, FFindMask, FarFindHistoryMax);
    if Length(FFindTextHist) = 0 then
      FarHistoryPush(FFindTextHist, FFindText, FarFindHistoryMax);
    FActive := Ini.ReadInteger(FarIniSection, 'Active', 0);
    if (FActive < 0) or (FActive > 1) then
      FActive := 0;
  finally
    Ini.Free;
  end;
  FarColorsLoad(AIniName, Rules);
  SetColorRules(Rules);
  FarFtpHostsLoad(AIniName, FFtpHosts);
  // Шаг табуляции редактора - как у основного ([Editor] TabChars)
  FEditTabSize := 4;
  Ini := TBufIniFile.Create(AIniName);
  try
    FEditTabSize := StrToIntDef(Ini.ReadString('Editor', 'TabChars', '4'), 4);
    FEditLineNumbers := Ini.ReadString(FarIniSection, 'EditLineNumbers',
      '1') <> '0';
  finally
    Ini.Free;
  end;
  if (FEditTabSize < 1) or (FEditTabSize > 32) then
    FEditTabSize := 4;
  FarPaletteLoad(AIniName, Pal);
  SetPalette(Pal);
  LoadThemeState(AIniName);
  UpdateGrid;
  Invalidate;
end;

procedure TFarView.SaveState(const AIniName: string);
const
  PathKeys: array[0..1] of string = ('LeftPath', 'RightPath');
  FileKeys: array[0..1] of string = ('LeftFile', 'RightFile');
  SidePrefix: array[0..1] of string = ('Left', 'Right');
var
  Ini: TBufIniFile;
  PanelIndex, DriveIndex, HistoryIndex: Integer;
  CurrentName: WideString;
  DriveKey: string;
begin
  Ini := TBufIniFile.Create(AIniName);
  try
    for DriveIndex := 0 to 25 do
    begin
      DriveKey := 'Drive' + Chr(Ord('A') + DriveIndex);
      if FDriveLast[DriveIndex] <> '' then
        Ini.WriteString(FarIniSection, DriveKey,
          FarEncodePath(FDriveLast[DriveIndex]))
      else if Ini.ReadString(FarIniSection, DriveKey, '') <> '' then
        Ini.DeleteKey(FarIniSection, DriveKey);
      // Ключи сборки b.5 (память у каждой панели своя) - не нужны
      for PanelIndex := 0 to 1 do
      begin
        DriveKey := SidePrefix[PanelIndex] + 'Drive' + Chr(Ord('A') + DriveIndex);
        if Ini.ReadString(FarIniSection, DriveKey, '') <> '' then
          Ini.DeleteKey(FarIniSection, DriveKey);
      end;
    end;
    Ini.EraseSection(FarHistorySection);
    Ini.WriteInteger(FarHistorySection, 'Count', Length(FHistory));
    SetLength(FHistoryLock, Length(FHistory));
    for HistoryIndex := 0 to High(FHistory) do
    begin
      Ini.WriteString(FarHistorySection, 'Folder' + IntToStr(HistoryIndex + 1),
        FarEncodePath(FHistory[HistoryIndex]));
      if FHistoryLock[HistoryIndex] then
        Ini.WriteBool(FarHistorySection, 'Lock' + IntToStr(HistoryIndex + 1),
          True);
    end;
    for PanelIndex := 0 to 1 do
    begin
      Ini.WriteInteger(FarIniSection, SidePrefix[PanelIndex] + 'Sort',
        Ord(FPanels[PanelIndex].FSortMode));
      Ini.WriteInteger(FarIniSection, SidePrefix[PanelIndex] + 'SortReverse',
        Ord(FPanels[PanelIndex].FSortReverse));
      Ini.WriteInteger(FarIniSection, SidePrefix[PanelIndex] + 'DirsFirst',
        Ord(FPanels[PanelIndex].FDirsFirst));
      Ini.WriteInteger(FarIniSection, SidePrefix[PanelIndex] + 'SelFirst',
        Ord(FPanels[PanelIndex].FSelFirst));

      Ini.WriteString(FarIniSection, PathKeys[PanelIndex],
        FarEncodePath(FPanels[PanelIndex].Path));
      CurrentName := '';
      with FPanels[PanelIndex] do
        if (Cursor >= 0) and (Cursor < Count) and not FItems[Cursor].IsUp then
          CurrentName := FItems[Cursor].Name;
      Ini.WriteString(FarIniSection, FileKeys[PanelIndex],
        FarEncodePath(CurrentName));
    end;
    Ini.WriteInteger(FarIniSection, 'Active', FActive);
    Ini.WriteInteger(FarIniSection, 'PanelCut', FPanelCut);
    Ini.WriteInteger(FarIniSection, 'PanelShift', FPanelShift);
    Ini.WriteInteger(FarIniSection, 'ArcFormat', FArcAddFormat);
    Ini.WriteInteger(FarIniSection, 'ArcLevel', FArcAddLevel);
    Ini.WriteString(FarIniSection, 'FindMask', FarEncodePath(FFindMask));
    Ini.WriteString(FarIniSection, 'FindText', FarEncodePath(FFindText));
    Ini.WriteInteger(FarIniSection, 'FindCodePage', FFindCodePage);
    Ini.WriteInteger(FarIniSection, 'FindCase', Ord(FFindCase));
    Ini.WriteInteger(FarIniSection, 'FindWhole', Ord(FFindWhole));
    Ini.WriteInteger(FarIniSection, 'FindFolders', Ord(FFindFolders));
    Ini.WriteInteger(FarIniSection, 'FindArea', FFindArea);
    Ini.WriteInteger(FarIniSection, 'PathCopyPauseMs', FPathCopyPauseMs);
    Ini.EraseSection(FarCmdHistorySection);
    Ini.WriteInteger(FarCmdHistorySection, 'Count', Length(FCmdHistory));
    for HistoryIndex := 0 to High(FCmdHistory) do
      Ini.WriteString(FarCmdHistorySection, 'Cmd' + IntToStr(HistoryIndex + 1),
        FarEncodePath(FCmdHistory[HistoryIndex]));
    Ini.EraseSection(FarFindHistorySection);
    for HistoryIndex := 0 to High(FFindMaskHist) do
      Ini.WriteString(FarFindHistorySection, 'Mask' +
        IntToStr(HistoryIndex + 1), FarEncodePath(FFindMaskHist[HistoryIndex]));
    for HistoryIndex := 0 to High(FFindTextHist) do
      Ini.WriteString(FarFindHistorySection, 'Text' +
        IntToStr(HistoryIndex + 1), FarEncodePath(FFindTextHist[HistoryIndex]));
    // Редактор F4: поиск и замена
    for HistoryIndex := 0 to High(FEditFindHist) do
      Ini.WriteString(FarFindHistorySection, 'EdFind' +
        IntToStr(HistoryIndex + 1), FarEncodePath(FEditFindHist[HistoryIndex]));
    for HistoryIndex := 0 to High(FEditReplHist) do
      Ini.WriteString(FarFindHistorySection, 'EdRepl' +
        IntToStr(HistoryIndex + 1), FarEncodePath(FEditReplHist[HistoryIndex]));
    // Gray+ / Gray-: маски выделения
    for HistoryIndex := 0 to High(FSelMaskHist) do
      Ini.WriteString(FarFindHistorySection, 'SelMask' +
        IntToStr(HistoryIndex + 1), FarEncodePath(FSelMaskHist[HistoryIndex]));
    Ini.WriteInteger(FarIniSection, 'EdFindCase', Ord(FEditFindCase));
    Ini.WriteInteger(FarIniSection, 'EdFindWhole', Ord(FEditFindWhole));
    Ini.WriteInteger(FarIniSection, 'EdFindReverse', Ord(FEditFindReverse));
    Ini.WriteInteger(FarIniSection, 'EdFindRegex', Ord(FEditFindRegex));
    if FHalfWidth > 0 then
      Ini.WriteInteger(FarIniSection, 'HalfWidth', FHalfWidth);
  finally
    Ini.Free;
  end;
end;

// ---------------------------------------------------------------------------
//  Справка (F1): текст и ссылки - FarHelp, здесь окно и клавиши
// ---------------------------------------------------------------------------

// Тема справки о том месте, где нажали F1
function TFarView.HelpContext: string;
begin
  case FMenuKind of
    fmDrive:
      Result := FarHelpDrives;
    fmOptions, fmPalGroups, fmPalItems, fmHiRules, fmThemes:
      Result := FarHelpOptions;
    fmEditEncoding, fmEditFindAll:
      Result := FarHelpEditor;
    fmSort, fmHistory:
      Result := FarHelpPanels;
  else
    Result := '';
  end;
  if Result <> '' then
    Exit;
  if FPickOpen or FSwOpen then
    Result := FarHelpOptions
  else
    case FDlgKind of
      fdArcExtract, fdPassword, fdSzOffer, fdSzProgress, fdSzFail, fdArcAdd,
      fdArcPut, fdArcDelete, fdArcRename:
        Result := FarHelpArchives;
      fdFind:
        Result := FarHelpFind;
      fdFtpEdit, fdFtpPassword, fdFtpDelete, fdFtpError, fdFtpCopy,
      fdFtpMkDir, fdFtpDelFiles, fdFtpOverwrite, fdFtpAbort:
        Result := FarHelpFtp;
      fdEditQuit, fdEditSave, fdEditEncode, fdEditFind, fdEditGoto,
      fdEditReplace, fdEditReplAsk,
      fdEditError:
        Result := FarHelpEditor;
      fdViewFind, fdViewGoto:
        Result := FarHelpViewer;
      fdHiDelete:
        Result := FarHelpOptions;
      fdCopy, fdMove, fdMkDir, fdDelete, fdEditNew, fdOverwrite,
      fdDelFolder, fdDelReadOnly,
      fdOverRename:
        Result := FarHelpFiles;
      fdHistClear, fdSelectMask, fdDeselectMask:
        Result := FarHelpPanels;
      fdPanelSettings:
        Result := FarHelpOptions;
      fdAttr:
        Result := FarHelpFiles;
    end;
  if Result <> '' then
    Exit;
  if FFindOpen then
    Result := FarHelpFind
  else if ViewerActive then
    Result := FarHelpViewer
  else if EditorActive then
    Result := FarHelpEditor
  else if ActivePanel.IsFtp or (ActivePanel.FFtpMode = 1) then
    Result := FarHelpFtp
  else if ActivePanel.IsArchive then
    Result := FarHelpArchives
  else if FCmdText <> '' then
    Result := FarHelpCmdLine
  else
    Result := FarHelpPanels;
end;

procedure TFarView.OpenHelp(const ATopic: string);
begin
  if FHelp = nil then
    FHelp := TFarHelp.Create;
  FHelp.Open(ATopic, False);
  Invalidate;
end;

procedure TFarView.CloseHelp;
begin
  FreeAndNil(FHelp);
  Invalidate;
end;

// Место окна справки: почти весь экран над кейбаром, не шире 80 клеток
procedure TFarView.HelpLayout;
var
  FreeRows: Integer;
begin
  FreeRows := FRows - KeyBarRows;
  FHelpBoxW := FCols - 4;
  if FHelpBoxW > 80 then
    FHelpBoxW := 80;
  if FHelpBoxW < 20 then
    FHelpBoxW := FCols;
  FHelpBoxH := FreeRows - 2;
  if FHelpBoxH < 5 then
    FHelpBoxH := FreeRows;
  FHelpBoxLeft := (FCols - FHelpBoxW) div 2;
  FHelpBoxTop := (FreeRows - FHelpBoxH) div 2;
  FHelpTextRows := FHelpBoxH - 2;
  if FHelpTextRows < 1 then
    FHelpTextRows := 1;
end;

function TFarView.HelpKey(AKey: Word; AShift, ACtrl, AAlt: Boolean): Boolean;
begin
  Result := True;
  if FHelp = nil then
    Exit;
  HelpLayout;
  if AAlt then
  begin
    // Alt+F1 - назад
    if (AKey = VK_F1) and not ACtrl and not AShift then
      FHelp.Back;
    Exit;
  end;
  case AKey of
    VK_ESCAPE, VK_F10:
      CloseHelp;
    VK_F1:
      FHelp.Open(FarHelpContents, True);
    VK_UP:
      FHelp.Scroll(-1, FHelpTextRows);
    VK_DOWN:
      FHelp.Scroll(1, FHelpTextRows);
    VK_PRIOR:
      FHelp.Scroll(-FHelpTextRows, FHelpTextRows);
    VK_NEXT:
      FHelp.Scroll(FHelpTextRows, FHelpTextRows);
    VK_HOME:
      FHelp.GoHome;
    VK_END:
      FHelp.GoEnd(FHelpTextRows);
    VK_TAB:
      if AShift then
        FHelp.NextLink(-1, FHelpTextRows)
      else
        FHelp.NextLink(1, FHelpTextRows);
    VK_RIGHT:
      FHelp.NextLink(1, FHelpTextRows);
    VK_LEFT:
      FHelp.NextLink(-1, FHelpTextRows);
    VK_RETURN:
      FHelp.Follow(-1);
    VK_BACK:
      FHelp.Back;
  end;
  // Остальные клавиши - никому: справка поверх всего
end;

// Щелчок: по ссылке - перейти, вне окна - закрыть справку
procedure TFarView.HelpMouse(AX, AY: Integer);
var
  Col, Row, LinkIdx: Integer;
begin
  if FHelp = nil then
    Exit;
  HelpLayout;
  Col := AX div FCellW;
  Row := AY div FCellH;
  if (Col < FHelpBoxLeft) or (Col >= FHelpBoxLeft + FHelpBoxW) or
     (Row < FHelpBoxTop) or (Row >= FHelpBoxTop + FHelpBoxH) then
  begin
    CloseHelp;
    Exit;
  end;
  LinkIdx := FHelp.LinkAt(FHelp.Top + Row - FHelpBoxTop - 1,
    Col - FHelpBoxLeft - 3);
  if LinkIdx >= 0 then
    FHelp.Follow(LinkIdx);
end;

procedure TFarView.DrawHelp;
var
  Row, LineIdx, SpanIdx, TextLeft, TextW, SpanLen: Integer;
  Span: TFarHelpSpan;
  Fore, Back, MarkFore, LinkFore: TColor;
  Title, Marker: WideString;
begin
  HelpLayout;
  // Цвета как у справки FAR: текст чёрный, выделенное белое, ссылки жёлтые
  // на бирюзовом - из палитры меню и диалогов
  Fore := FPal[fpDlgText];
  Back := FPal[fpMenuBack];
  MarkFore := FPal[fpMenuText];
  LinkFore := FPal[fpMenuHotkey];
  for Row := FHelpBoxTop to FHelpBoxTop + FHelpBoxH - 1 do
    FillCells(FHelpBoxLeft, Row, FHelpBoxW, Back);
  DrawBox(FHelpBoxLeft + 1, FHelpBoxTop, FHelpBoxLeft + FHelpBoxW - 2,
    FHelpBoxTop + FHelpBoxH - 1, FPal[fpMenuFrame]);
  Title := ' ' + FHelp.Title + ' ';
  PutCentered(FHelpBoxLeft, FHelpBoxTop, FHelpBoxW, Title, MarkFore, Back);
  TextLeft := FHelpBoxLeft + 3;
  TextW := FHelpBoxW - 6;
  if TextW < 1 then
    Exit;
  for Row := 0 to FHelpTextRows - 1 do
  begin
    LineIdx := FHelp.Top + Row;
    if LineIdx >= FHelp.LineCount then
      Break;
    PutText(TextLeft, FHelpBoxTop + 1 + Row, TextW, FHelp.Lines[LineIdx],
      Fore, Back);
  end;
  // Выделенный текст и ссылки - поверх строк своими цветами
  for SpanIdx := 0 to FHelp.MarkCount + FHelp.LinkCount - 1 do
  begin
    if SpanIdx < FHelp.MarkCount then
      Span := FHelp.Marks[SpanIdx]
    else
      Span := FHelp.Links[SpanIdx - FHelp.MarkCount];
    if (Span.Row < FHelp.Top) or (Span.Row >= FHelp.Top + FHelpTextRows) or
       (Span.Col >= TextW) then
      Continue;
    SpanLen := Span.Len;
    if Span.Col + SpanLen > TextW then
      SpanLen := TextW - Span.Col;
    if SpanLen <= 0 then
      Continue;
    Row := FHelpBoxTop + 1 + Span.Row - FHelp.Top;
    if SpanIdx < FHelp.MarkCount then
      PutText(TextLeft + Span.Col, Row, SpanLen,
        Copy(FHelp.Lines[Span.Row], Span.Col + 1, SpanLen), MarkFore, Back)
    else if SpanIdx - FHelp.MarkCount = FHelp.Link then
      PutText(TextLeft + Span.Col, Row, SpanLen,
        Copy(FHelp.Lines[Span.Row], Span.Col + 1, SpanLen), FPal[fpMenuText],
        FPal[fpMenuCursorBack])
    else
      PutText(TextLeft + Span.Col, Row, SpanLen,
        Copy(FHelp.Lines[Span.Row], Span.Col + 1, SpanLen), LinkFore, Back);
  end;
  // Текст длиннее окна: стрелки на рамке справа
  if FHelp.Top > 0 then
  begin
    Marker := '^';
    PutText(FHelpBoxLeft + FHelpBoxW - 2, FHelpBoxTop + 1, 1, Marker,
      LinkFore, Back);
  end;
  if FHelp.Top + FHelpTextRows < FHelp.LineCount then
  begin
    Marker := 'v';
    PutText(FHelpBoxLeft + FHelpBoxW - 2, FHelpBoxTop + FHelpBoxH - 2, 1,
      Marker, LinkFore, Back);
  end;
end;

// ---------------------------------------------------------------------------
//  Размер папок (F3 на папке)
// ---------------------------------------------------------------------------

const
  FarAttrReparse = $400;   // FILE_ATTRIBUTE_REPARSE_POINT: ссылка на папку

constructor TFarDirSizeThread.Create(const APaths: TFarNames);
var
  PathIdx: Integer;
begin
  SetLength(FPaths, Length(APaths));
  for PathIdx := 0 to High(APaths) do
    FPaths[PathIdx] := APaths[PathIdx];
  SetLength(FSizes, Length(APaths));
  SetLength(FFileCounts, Length(APaths));
  SetLength(FDirCounts, Length(APaths));
  InitializeCriticalSection(FLock);
  FDone := 0;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TFarDirSizeThread.Destroy;
begin
  FCancelled := True;
  inherited Destroy;   // ждёт конца Execute
  DeleteCriticalSection(FLock);
end;

procedure TFarDirSizeThread.Cancel;
begin
  FCancelled := True;
end;

function TFarDirSizeThread.Done: Boolean;
begin
  Result := FDone <> 0;
end;

procedure TFarDirSizeThread.Progress(var ABytes: Int64;
  var AFiles, ADirs: Integer);
begin
  EnterCriticalSection(FLock);
  try
    ABytes := FBytes;
    AFiles := FFiles;
    ADirs := FDirs;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function TFarDirSizeThread.PathSize(AIndex: Integer): Int64;
begin
  Result := 0;
  if (AIndex >= 0) and (AIndex <= High(FSizes)) then
    Result := FSizes[AIndex];
end;

function TFarDirSizeThread.PathFiles(AIndex: Integer): Integer;
begin
  Result := 0;
  if (AIndex >= 0) and (AIndex <= High(FFileCounts)) then
    Result := FFileCounts[AIndex];
end;

function TFarDirSizeThread.PathDirs(AIndex: Integer): Integer;
begin
  Result := 0;
  if (AIndex >= 0) and (AIndex <= High(FDirCounts)) then
    Result := FDirCounts[AIndex];
end;

procedure TFarDirSizeThread.ScanDir(const ADir: WideString; var ASize: Int64);
var
  FindHandle: THandle;
  FindData: TFarFindData;
  FoundName: WideString;
  FileSize: Int64;
begin
  FindHandle := FarFindFirst(PWideChar(ADir + '*'), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    repeat
      if FCancelled then
        Exit;
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName = '.') or (FoundName = '..') then
        Continue;
      if FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY <> 0 then
      begin
        EnterCriticalSection(FLock);
        Inc(FDirs);
        LeaveCriticalSection(FLock);
        if FindData.dwFileAttributes and FarAttrReparse = 0 then
          ScanDir(ADir + FoundName + '\', ASize);
      end
      else
      begin
        FileSize := Int64(FindData.nFileSizeHigh) shl 32 +
          FindData.nFileSizeLow;
        Inc(ASize, FileSize);
        EnterCriticalSection(FLock);
        Inc(FFiles);
        Inc(FBytes, FileSize);
        LeaveCriticalSection(FLock);
      end;
    until not FarFindNext(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;
end;

procedure TFarDirSizeThread.Execute;
var
  PathIdx, FilesBefore, DirsBefore: Integer;
  DirSize: Int64;
begin
  try
    for PathIdx := 0 to High(FPaths) do
    begin
      if FCancelled then
        Break;
      DirSize := 0;
      // FFiles / FDirs пишет только этот поток - читать можно без FLock
      FilesBefore := FFiles;
      DirsBefore := FDirs;
      ScanDir(FPaths[PathIdx], DirSize);
      FSizes[PathIdx] := DirSize;
      FFileCounts[PathIdx] := FFiles - FilesBefore;
      FDirCounts[PathIdx] := FDirs - DirsBefore;
    end;
  except
    // ошибка обхода - подсчёт просто кончается
  end;
  InterlockedExchange(FDone, 1);
end;

// F3 на папке: посчитать размер выделенных папок активной панели, нет
// выделенных - папки под курсором
procedure TFarView.StartDirSize;
var
  Panel: TFarPanel;
  BasePath: WideString;
  Paths: TFarNames;
  ItemIdx, DirCount: Integer;
begin
  DirSizeStop;
  Panel := ActivePanel;
  BasePath := Panel.Path;
  if (BasePath <> '') and (BasePath[Length(BasePath)] <> '\') then
    BasePath := BasePath + '\';
  SetLength(FDirSizeNames, 0);
  DirCount := 0;
  for ItemIdx := 0 to Panel.Count - 1 do
    if Panel.FItems[ItemIdx].Selected and Panel.FItems[ItemIdx].IsDir and
       not Panel.FItems[ItemIdx].IsUp then
    begin
      SetLength(FDirSizeNames, DirCount + 1);
      FDirSizeNames[DirCount] := Panel.FItems[ItemIdx].Name;
      Inc(DirCount);
    end;
  if DirCount = 0 then
  begin
    SetLength(FDirSizeNames, 1);
    FDirSizeNames[0] := Panel.FItems[Panel.Cursor].Name;
    DirCount := 1;
  end;
  SetLength(Paths, DirCount);
  for ItemIdx := 0 to DirCount - 1 do
    Paths[ItemIdx] := BasePath + FDirSizeNames[ItemIdx] + '\';
  FDirSizePanel := FActive;
  FDirSizePath := Panel.Path;
  FDirSizeThread := TFarDirSizeThread.Create(Paths);
  if FDirSizeTimer = nil then
  begin
    FDirSizeTimer := TTimer.Create(Self);
    FDirSizeTimer.Interval := 150;
    FDirSizeTimer.OnTimer := DirSizeTick;
  end;
  FDirSizeTimer.Enabled := True;
  Status(FarProduct + ': считаю размер... (Esc - прервать)');
end;

// Остановить подсчёт и освободить поток (ждёт его конца)
procedure TFarView.DirSizeStop;
begin
  if FDirSizeTimer <> nil then
    FDirSizeTimer.Enabled := False;
  if FDirSizeThread <> nil then
  begin
    FDirSizeThread.Cancel;
    FDirSizeThread.WaitFor;
    FDirSizeThread.Free;
    FDirSizeThread := nil;
  end;
end;

procedure TFarView.DirSizeTick(Sender: TObject);
var
  Bytes: Int64;
  Files, Dirs: Integer;
begin
  if FDirSizeThread = nil then
  begin
    FDirSizeTimer.Enabled := False;
    Exit;
  end;
  if FDirSizeThread.Done then
  begin
    FDirSizeTimer.Enabled := False;
    DirSizeApply;
    Exit;
  end;
  FDirSizeThread.Progress(Bytes, Files, Dirs);
  Status(FarProduct + ': считаю размер: ' + FarGroupDigits(Bytes) +
    ' байт, файлов ' + IntToStr(Files) + ', папок ' + IntToStr(Dirs) +
    ' (Esc - прервать)');
end;

// Подсчёт кончился: размеры - папкам панели (если она всё в той же
// папке), итог - в строку сообщений
procedure TFarView.DirSizeApply;
var
  Panel: TFarPanel;
  Bytes: Int64;
  Files, Dirs, NameIdx, ItemIdx: Integer;
  Text: string;
begin
  if FDirSizeThread = nil then
    Exit;
  FDirSizeThread.Progress(Bytes, Files, Dirs);
  Panel := FPanels[FDirSizePanel];
  if Panel.Path = FDirSizePath then
    for NameIdx := 0 to High(FDirSizeNames) do
    begin
      ItemIdx := Panel.IndexOfName(FDirSizeNames[NameIdx]);
      if (ItemIdx >= 0) and Panel.FItems[ItemIdx].IsDir then
      begin
        Panel.FItems[ItemIdx].Size := FDirSizeThread.PathSize(NameIdx);
        Panel.FItems[ItemIdx].DirFiles := FDirSizeThread.PathFiles(NameIdx);
        Panel.FItems[ItemIdx].DirDirs := FDirSizeThread.PathDirs(NameIdx);
        Panel.FItems[ItemIdx].DirSizeKnown := True;
      end;
    end;
  // Одна папка: итог - в строке панели о ней; строка сообщений - пустая.
  // Несколько: общий итог - в строке сообщений
  if Length(FDirSizeNames) = 1 then
    Status('')
  else
  begin
    Text := 'папок ' + IntToStr(Length(FDirSizeNames));
    Status(FarProduct + ': ' + Text + ' - ' + FarGroupDigits(Bytes) +
      ' байт, файлов ' + IntToStr(Files) + ', папок внутри ' +
      IntToStr(Dirs));
  end;
  FDirSizeThread.Free;
  FDirSizeThread := nil;
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  Атрибуты (Ctrl+A)
// ---------------------------------------------------------------------------

const
  // Флажки окна по порядку строк и их биты атрибутов. Только эти атрибуты
  // ставит SetFileAttributes; сжатый, зашифрованный и т. п. - только
  // показываются строкой текста
  FarAttrBits: array[0..6] of DWORD = ($0001, $0020, $0002, $0004, $0100,
    $2000, $1000);
  FarAttrNames: array[0..6] of string = ('Read only', 'Archive', 'Hidden',
    'System', 'Temporary', 'Not content indexed', 'Offline');
  FarAttrSettable = $0001 or $0020 or $0002 or $0004 or $0100 or $2000 or
    $1000;
  FarAttrNormal = $0080;
  FarAttrCompressed = $0800;
  FarAttrEncrypted = $4000;
  FarAttrSparse = $0200;
  FarAttrReparsePt = $0400;
  FarWriteAttributes = $0100;      // FILE_WRITE_ATTRIBUTES
  FarBackupSemantics = $02000000;  // FILE_FLAG_BACKUP_SEMANTICS: папка

// Время файла (UTC) - 'ДД.ММ.ГГГГ чч:мм:сс' местного времени; нулевое - ''
function FarFormatFileTime(const ATime: TFileTime): WideString;
var
  LocalTime: TFileTime;
  SysTime: Windows.TSystemTime;
begin
  Result := '';
  if (ATime.dwLowDateTime = 0) and (ATime.dwHighDateTime = 0) then
    Exit;
  if not FileTimeToLocalFileTime(ATime, LocalTime) then
    Exit;
  if not FileTimeToSystemTime(LocalTime, SysTime) then
    Exit;
  Result := WideString(Format('%.2d.%.2d.%.4d %.2d:%.2d:%.2d',
    [SysTime.wDay, SysTime.wMonth, SysTime.wYear, SysTime.wHour,
     SysTime.wMinute, SysTime.wSecond]));
end;

// 'ДД.ММ.ГГГГ [чч:мм[:сс]]' местного времени - время файла (UTC). Числа
// разделяет любой не цифровой знак. False - не дата
function FarParseFileTime(const AText: WideString; var ATime: TFileTime): Boolean;
var
  Parts: array[0..5] of Integer;
  PartCount, CharIdx: Integer;
  InNumber: Boolean;
  SysTime: Windows.TSystemTime;
  LocalTime: TFileTime;
begin
  Result := False;
  for PartCount := 0 to 5 do
    Parts[PartCount] := 0;
  PartCount := 0;
  InNumber := False;
  for CharIdx := 1 to Length(AText) do
    if (AText[CharIdx] >= '0') and (AText[CharIdx] <= '9') then
    begin
      if not InNumber then
      begin
        if PartCount > 5 then
          Exit;
        Inc(PartCount);
        InNumber := True;
      end;
      Parts[PartCount - 1] := Parts[PartCount - 1] * 10 +
        Ord(AText[CharIdx]) - Ord('0');
      if Parts[PartCount - 1] > 9999 then
        Exit;
    end
    else
      InNumber := False;
  if PartCount < 3 then
    Exit;
  if (Parts[0] < 1) or (Parts[0] > 31) or (Parts[1] < 1) or
     (Parts[1] > 12) or (Parts[2] < 1601) or (Parts[3] > 23) or
     (Parts[4] > 59) or (Parts[5] > 59) then
    Exit;
  FillChar(SysTime, SizeOf(SysTime), 0);
  SysTime.wDay := Parts[0];
  SysTime.wMonth := Parts[1];
  SysTime.wYear := Parts[2];
  SysTime.wHour := Parts[3];
  SysTime.wMinute := Parts[4];
  SysTime.wSecond := Parts[5];
  if not SystemTimeToFileTime(SysTime, LocalTime) then
    Exit;
  Result := LocalFileTimeToFileTime(LocalTime, ATime);
end;

// Атрибуты и время одного файла или папки; ARecurse - и всего внутри
// папки. AErrors - сколько не вышло
procedure FarApplyAttr(const APath: WideString; ASetMask, AClearMask: DWORD;
  const ATimes: array of TFileTime; const ATimeSet: array of Boolean;
  ARecurse: Boolean; var ACount, AErrors: Integer);
var
  OldAttr, NewAttr: DWORD;
  FileHandle, FindHandle: THandle;
  FindData: TFarFindData;
  FoundName: WideString;
  TimePtr: array[0..2] of PFileTime;
  TimeIdx: Integer;
  AnyTime, Failed: Boolean;
begin
  Failed := False;
  OldAttr := FarGetAttributes(PWideChar(APath));
  if OldAttr = $FFFFFFFF then
  begin
    Inc(AErrors);
    Exit;
  end;
  // Время - сначала: у файла только для чтения после снятия флажка
  AnyTime := False;
  for TimeIdx := 0 to 2 do
    if ATimeSet[TimeIdx] then
    begin
      TimePtr[TimeIdx] := @ATimes[TimeIdx];
      AnyTime := True;
    end
    else
      TimePtr[TimeIdx] := nil;
  if AnyTime then
  begin
    FileHandle := CreateFileW(PWideChar(APath), FarWriteAttributes,
      FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE, nil,
      OPEN_EXISTING, FarBackupSemantics, 0);
    if FileHandle = INVALID_HANDLE_VALUE then
      Failed := True
    else
    begin
      // Порядок SetFileTime: создание, доступ, запись; в окне - запись,
      // создание, доступ
      if not SetFileTime(FileHandle, TimePtr[1], TimePtr[2], TimePtr[0]) then
        Failed := True;
      CloseHandle(FileHandle);
    end;
  end;
  NewAttr := ((OldAttr or ASetMask) and not AClearMask) and FarAttrSettable;
  if NewAttr <> (OldAttr and FarAttrSettable) then
  begin
    if NewAttr = 0 then
      NewAttr := FarAttrNormal;
    if not SetFileAttributesW(PWideChar(APath), NewAttr) then
      Failed := True;
  end;
  if Failed then
    Inc(AErrors)
  else
    Inc(ACount);
  if not ARecurse or (OldAttr and FILE_ATTRIBUTE_DIRECTORY = 0) or
     (OldAttr and FarAttrReparsePt <> 0) then
    Exit;
  FindHandle := FarFindFirst(PWideChar(APath + '\*'), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    repeat
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName <> '.') and (FoundName <> '..') then
        FarApplyAttr(APath + '\' + FoundName, ASetMask, AClearMask, ATimes,
          ATimeSet, True, ACount, AErrors);
    until not FarFindNext(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;
end;

// Ctrl+A: окно атрибутов выделенных файлов (нет выделенных - файла под
// курсором). Флажок стоит, если атрибут есть у всех; время - у одного
// файла его, у нескольких - пусто (вписанное - всем)
procedure TFarView.StartAttributes;
var
  Panel: TFarPanel;
  Names, Lines: TFarNames;
  NameIdx, ItemIdx, AttrIdx: Integer;
  AllSet: array[0..6] of Boolean;
  ShownOnly: WideString;
  Attr: DWORD;
begin
  Panel := ActivePanel;
  if ArcBlocked then
    Exit;
  if Panel.IsFtp or (Panel.FFtpMode = 1) then
  begin
    Status(FarProduct + ': атрибуты на FTP не меняются');
    Exit;
  end;
  Names := CollectNames(False);
  if Length(Names) = 0 then
    Exit;
  FDlgNames := Names;
  FAttrHasDir := False;
  for AttrIdx := 0 to 6 do
    AllSet[AttrIdx] := True;
  Attr := 0;
  for NameIdx := 0 to High(Names) do
  begin
    ItemIdx := Panel.IndexOfName(Names[NameIdx]);
    if ItemIdx < 0 then
      Continue;
    Attr := Panel.FItems[ItemIdx].Attr;
    if Panel.FItems[ItemIdx].IsDir then
      FAttrHasDir := True;
    for AttrIdx := 0 to 6 do
      if Attr and FarAttrBits[AttrIdx] = 0 then
        AllSet[AttrIdx] := False;
  end;
  for AttrIdx := 0 to 6 do
    FAttrInit[AttrIdx] := AllSet[AttrIdx];
  for AttrIdx := 0 to 2 do
    FAttrTimeInit[AttrIdx] := '';
  if Length(Names) = 1 then
  begin
    ItemIdx := Panel.IndexOfName(Names[0]);
    if ItemIdx >= 0 then
    begin
      FAttrTimeInit[0] := FarFormatFileTime(Panel.FItems[ItemIdx].WriteTime);
      FAttrTimeInit[1] := FarFormatFileTime(Panel.FItems[ItemIdx].CreateTime);
      FAttrTimeInit[2] := FarFormatFileTime(Panel.FItems[ItemIdx].AccessTime);
    end;
    // Атрибуты, которые здесь не меняются, - строкой
    ShownOnly := '';
    if Attr and FarAttrCompressed <> 0 then
      ShownOnly := ShownOnly + ', compressed';
    if Attr and FarAttrEncrypted <> 0 then
      ShownOnly := ShownOnly + ', encrypted';
    if Attr and FarAttrSparse <> 0 then
      ShownOnly := ShownOnly + ', sparse';
    if Attr and FarAttrReparsePt <> 0 then
      ShownOnly := ShownOnly + ', reparse point';
    SetLength(Lines, 2);
    Lines[0] := 'Change file attributes for';
    Lines[1] := FarFitName(Names[0], 50);
    if ShownOnly <> '' then
    begin
      SetLength(Lines, 3);
      Lines[2] := 'Also: ' + Copy(ShownOnly, 3, MaxInt);
    end;
  end
  else
  begin
    SetLength(Lines, 3);
    Lines[0] := 'Change file attributes for';
    Lines[1] := IntToStr(Length(Names)) + ' items';
    Lines[2] := 'Only switched boxes and entered times change';
  end;
  DlgOpen(fdAttr, 'Attributes', Lines, True, False, False, '',
    ['Set', 'Cancel']);
  for AttrIdx := 0 to 6 do
    DlgAddCheck(FarAttrNames[AttrIdx], FAttrInit[AttrIdx]);
  DlgAddRow('Written:', False, False, FAttrTimeInit[0], [], 0);
  DlgAddRow('Created:', False, False, FAttrTimeInit[1], [], 0);
  DlgAddRow('Accessed:', False, False, FAttrTimeInit[2], [], 0);
  if FAttrHasDir then
    DlgAddCheck('Process subfolders', False);
  FDlgRow := 0;
end;

// [ Set ]: время проверить (не дата - окно остаётся), атрибуты и время -
// файлам, панели перечитать
procedure TFarView.AttrConfirm;
var
  SetMask, ClearMask: DWORD;
  Times: array[0..2] of TFileTime;
  TimeSet: array[0..2] of Boolean;
  AttrIdx, NameIdx, DoneCount, ErrorCount: Integer;
  TimeText, BasePath: WideString;
  Recurse: Boolean;
  Names: TFarNames;
begin
  if Length(FDlgRows) < 10 then
    Exit;
  SetMask := 0;
  ClearMask := 0;
  for AttrIdx := 0 to 6 do
    if (FDlgRows[AttrIdx].Index = 1) <> FAttrInit[AttrIdx] then
    begin
      if FDlgRows[AttrIdx].Index = 1 then
        SetMask := SetMask or FarAttrBits[AttrIdx]
      else
        ClearMask := ClearMask or FarAttrBits[AttrIdx];
    end;
  for AttrIdx := 0 to 2 do
  begin
    TimeSet[AttrIdx] := False;
    FillChar(Times[AttrIdx], SizeOf(TFileTime), 0);
    TimeText := FarTrimW(FDlgRows[7 + AttrIdx].Text);
    if (TimeText = '') or (TimeText = FAttrTimeInit[AttrIdx]) then
      Continue;
    if not FarParseFileTime(TimeText, Times[AttrIdx]) then
    begin
      FDlgRow := 7 + AttrIdx;
      Status(FarProduct + ': ' + string(FDlgRows[7 + AttrIdx].Caption) +
        ' - не дата; нужно ДД.ММ.ГГГГ чч:мм:сс');
      Invalidate;
      Exit;
    end;
    TimeSet[AttrIdx] := True;
  end;
  Recurse := FAttrHasDir and (Length(FDlgRows) > 10) and
    (FDlgRows[10].Index = 1);
  Names := FDlgNames;
  DlgClose;
  if (SetMask = 0) and (ClearMask = 0) and not TimeSet[0] and
     not TimeSet[1] and not TimeSet[2] then
  begin
    Status(FarProduct + ': атрибуты не изменены');
    Exit;
  end;
  BasePath := ActivePanel.Path;
  if (BasePath <> '') and (BasePath[Length(BasePath)] = '\') then
    SetLength(BasePath, Length(BasePath) - 1);
  DoneCount := 0;
  ErrorCount := 0;
  for NameIdx := 0 to High(Names) do
    FarApplyAttr(BasePath + '\' + Names[NameIdx], SetMask, ClearMask, Times,
      TimeSet, Recurse, DoneCount, ErrorCount);
  ActivePanel.Reread;
  EnsureVisible(ActivePanel);
  if ErrorCount > 0 then
    Status(FarProduct + ': атрибуты изменены у ' + IntToStr(DoneCount) +
      ', не вышло у ' + IntToStr(ErrorCount))
  else
    Status(FarProduct + ': атрибуты изменены у ' + IntToStr(DoneCount));
  Invalidate;
end;

// ---------------------------------------------------------------------------
//  F5 / F6: файл уже есть в папке назначения - окно Warning, как в FAR
//
//  DoCopyMove строит план (CopyPlan): каждое имя - шаг «откуда -> куда».
//  Папка, которой ещё нет в назначении, - один шаг; папка, которая уже
//  есть, разбирается по файлам (её содержимое сливается с той папкой).
//  Файл, который уже есть, - шаг caAsk: о нём спрашивает CopyAskNext.
//  Ответы: Overwrite - заменить, Skip - пропустить, Rename - другое имя,
//  Append - дописать в конец, Cancel / Esc - ничего не делать. Remember
//  choice - тот же ответ для остальных файлов (Rename - свободное имя
//  'имя (2).расш'). Когда вопросов не осталось, CopyRun выполняет план.
// ---------------------------------------------------------------------------

// Размер и время записи файла; False - файла нет
function FarCopyFileInfo(const APath: WideString; var ASize: Int64;
  var ATime: TFileTime): Boolean;
var
  FindHandle: THandle;
  FindData: TFarFindData;
begin
  Result := False;
  ASize := 0;
  ATime.dwLowDateTime := 0;
  ATime.dwHighDateTime := 0;
  FindHandle := FarFindFirst(PWideChar(APath), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
    Exit;
  Windows.FindClose(FindHandle);
  ASize := Int64(FindData.nFileSizeHigh) shl 32 + FindData.nFileSizeLow;
  ATime := FindData.ftLastWriteTime;
  Result := True;
end;

// Строка окна: 'New' слева, размер и время справа (ширина AWidth)
function FarCopyInfoLine(const ACaption, APath: WideString;
  AWidth: Integer): WideString;
var
  FileSize: Int64;
  WriteTime: TFileTime;
  InfoText: WideString;
begin
  if FarCopyFileInfo(APath, FileSize, WriteTime) then
    InfoText := WideString(IntToStr(FileSize)) + ' ' +
      FarFormatFileTime(WriteTime)
  else
    InfoText := '';
  Result := ACaption;
  while Length(Result) + Length(InfoText) < AWidth do
    Result := Result + ' ';
  Result := Result + InfoText;
end;

// Строка по центру ширины AWidth (пробелы слева)
function FarCopyCenter(const AText: WideString; AWidth: Integer): WideString;
var
  PadCount: Integer;
begin
  Result := FarFitName(AText, AWidth);
  PadCount := (AWidth - Length(Result)) div 2;
  while PadCount > 0 do
  begin
    Result := ' ' + Result;
    Dec(PadCount);
  end;
end;

// Свободное имя рядом с APath: 'имя (2).расш', 'имя (3).расш' ...
function FarCopyFreeName(const APath: WideString): WideString;
var
  DirPart, NamePart, BaseName, ExtPart: WideString;
  DotPos, Counter: Integer;
begin
  FarSplitPath(APath, DirPart, NamePart);
  DotPos := Length(NamePart);
  while (DotPos > 1) and (NamePart[DotPos] <> '.') do
    Dec(DotPos);
  if DotPos > 1 then
  begin
    BaseName := Copy(NamePart, 1, DotPos - 1);
    ExtPart := Copy(NamePart, DotPos, MaxInt);
  end
  else
  begin
    BaseName := NamePart;
    ExtPart := '';
  end;
  Counter := 2;
  repeat
    Result := DirPart + BaseName + ' (' + WideString(IntToStr(Counter)) + ')' +
      ExtPart;
    Inc(Counter);
  until FarGetAttributes(PWideChar(Result)) = FarInvalidAttr;
end;

// Append: дописать ASource в конец ADest. '' - удалось, иначе - ошибка
function FarCopyAppendFile(const ASource, ADest: WideString): WideString;
const
  ChunkSize = 1024 * 1024;
var
  SourceHandle, DestHandle: THandle;
  Chunk: array of Byte;
  ReadCount, WrittenCount: DWORD;
begin
  Result := '';
  SourceHandle := FarCreateFile(PWideChar(ASource), GENERIC_READ,
    FILE_SHARE_READ, nil, OPEN_EXISTING, 0, 0);
  if SourceHandle = INVALID_HANDLE_VALUE then
  begin
    Result := SysErrorMessage(GetLastError);
    Exit;
  end;
  try
    DestHandle := FarCreateFile(PWideChar(ADest), GENERIC_WRITE, 0, nil,
      OPEN_EXISTING, 0, 0);
    if DestHandle = INVALID_HANDLE_VALUE then
    begin
      Result := SysErrorMessage(GetLastError);
      Exit;
    end;
    try
      SetFilePointer(DestHandle, 0, nil, FILE_END);
      SetLength(Chunk, ChunkSize);
      repeat
        ReadCount := 0;
        if not ReadFile(SourceHandle, Chunk[0], ChunkSize, ReadCount, nil) then
        begin
          Result := SysErrorMessage(GetLastError);
          Exit;
        end;
        if ReadCount = 0 then
          Break;
        WrittenCount := 0;
        if not WriteFile(DestHandle, Chunk[0], ReadCount, WrittenCount, nil) or
           (WrittenCount <> ReadCount) then
        begin
          Result := SysErrorMessage(GetLastError);
          Exit;
        end;
      until False;
    finally
      CloseHandle(DestHandle);
    end;
  finally
    CloseHandle(SourceHandle);
  end;
end;

procedure TFarView.CopyAddStep(const ASource, ADest: WideString;
  AAction: TFarCopyAction);
var
  StepIndex: Integer;
begin
  StepIndex := Length(FCopySteps);
  SetLength(FCopySteps, StepIndex + 1);
  FCopySteps[StepIndex].Source := ASource;
  FCopySteps[StepIndex].Dest := ADest;
  FCopySteps[StepIndex].Action := AAction;
end;

procedure TFarView.CopyPlan(const ASource, ADest: WideString);
var
  SourceAttr, DestAttr: DWORD;
  SourceIsDir, DestIsDir: Boolean;
  FindHandle: THandle;
  FindData: TFarFindData;
  FoundName: WideString;
begin
  DestAttr := FarGetAttributes(PWideChar(ADest));
  // Назначения нет или это тот же файл (Shift+F6: другой регистр букв)
  if (DestAttr = FarInvalidAttr) or FarSameName(ASource, ADest) then
  begin
    CopyAddStep(ASource, ADest, caCopy);
    Exit;
  end;
  SourceAttr := FarGetAttributes(PWideChar(ASource));
  SourceIsDir := (SourceAttr <> FarInvalidAttr) and
    (SourceAttr and FILE_ATTRIBUTE_DIRECTORY <> 0);
  DestIsDir := DestAttr and FILE_ATTRIBUTE_DIRECTORY <> 0;
  // Файл на месте папки или папка на месте файла - не заменяем
  if SourceIsDir <> DestIsDir then
  begin
    CopyAddStep(ASource, ADest, caSkip);
    Inc(FCopyMismatch);
    Exit;
  end;
  if not SourceIsDir then
  begin
    CopyAddStep(ASource, ADest, caAsk);
    Exit;
  end;
  // Ссылка на папку - одним шагом, внутрь не заходим
  if SourceAttr and FarAttrReparse <> 0 then
  begin
    CopyAddStep(ASource, ADest, caCopy);
    Exit;
  end;
  // Папка уже есть - по файлам
  SetLength(FCopyDirs, Length(FCopyDirs) + 1);
  FCopyDirs[High(FCopyDirs)] := ASource;
  FindHandle := FarFindFirst(PWideChar(ASource + FarSep + '*'), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    repeat
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName <> '.') and (FoundName <> '..') then
        CopyPlan(ASource + FarSep + FoundName, ADest + FarSep + FoundName);
    until not FarFindNext(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;
end;

// Следующий файл, который уже есть: окно Warning (или запомненный ответ);
// вопросов нет - выполнить план
procedure TFarView.CopyAskNext;
var
  Lines: TFarNames;
  LineW: Integer;
begin
  while FCopyAsk <= High(FCopySteps) do
  begin
    if FCopySteps[FCopyAsk].Action <> caAsk then
    begin
      Inc(FCopyAsk);
      Continue;
    end;
    if FCopyRemember < 0 then
      Break;
    // Remember choice: тот же ответ без окна
    case FCopyRemember of
      0: FCopySteps[FCopyAsk].Action := caCopy;
      2:
        begin
          FCopySteps[FCopyAsk].Dest :=
            FarCopyFreeName(FCopySteps[FCopyAsk].Dest);
          FCopySteps[FCopyAsk].Action := caCopy;
        end;
      3: FCopySteps[FCopyAsk].Action := caAppend;
    else
      FCopySteps[FCopyAsk].Action := caSkip;
    end;
    Inc(FCopyAsk);
  end;
  if FCopyAsk > High(FCopySteps) then
  begin
    CopyRun;
    Exit;
  end;
  // Ширина строк - как у DrawDialog (окно 72 клетки, поля по 5)
  LineW := 72;
  if LineW > FCols - 2 then
    LineW := FCols - 2;
  Dec(LineW, 10);
  if LineW < 10 then
    LineW := 10;
  SetLength(Lines, 5);
  Lines[0] := FarCopyCenter('File already exists', LineW);
  Lines[1] := FarCopyCenter(FCopySteps[FCopyAsk].Dest, LineW);
  Lines[2] := '';
  Lines[3] := FarCopyInfoLine('New', FCopySteps[FCopyAsk].Source, LineW);
  Lines[4] := FarCopyInfoLine('Existing', FCopySteps[FCopyAsk].Dest, LineW);
  DlgOpen(fdOverwrite, 'Warning', Lines, False, True, False, '',
    ['Overwrite', 'Skip', 'Rename', 'Append', 'Cancel']);
  DlgAddCheck('Remember choice', False);
  // Фокус - на Overwrite (как в FAR), не на флажке
  FDlgRow := -1;
  FDlgFocus := 0;
  Invalidate;
end;

procedure TFarView.CopyAnswer(AButton: Integer; ARemember: Boolean);
var
  NamePart, DirPart: WideString;
begin
  if (FCopyAsk < 0) or (FCopyAsk > High(FCopySteps)) then
    Exit;
  // Cancel - ничего не копируем
  if (AButton < 0) or (AButton > 3) then
  begin
    FCopySteps := nil;
    FCopyDirs := nil;
    CopyArcDrop;
    Status(FarProduct + ': операция отменена');
    Exit;
  end;
  if ARemember then
    FCopyRemember := AButton;
  case AButton of
    0: FCopySteps[FCopyAsk].Action := caCopy;
    1: FCopySteps[FCopyAsk].Action := caSkip;
    3: FCopySteps[FCopyAsk].Action := caAppend;
    2:
      if ARemember then
      begin
        FCopySteps[FCopyAsk].Dest :=
          FarCopyFreeName(FCopySteps[FCopyAsk].Dest);
        FCopySteps[FCopyAsk].Action := caCopy;
      end
      else
      begin
        // Окно нового имени; в поле - свободное имя
        FarSplitPath(FarCopyFreeName(FCopySteps[FCopyAsk].Dest), DirPart,
          NamePart);
        DlgOpen(fdOverRename, 'Rename', ['New name for ' +
          FarFitName(FCopySteps[FCopyAsk].Dest, 48) + ':'], False, False, True,
          NamePart, ['OK', 'Cancel']);
        Exit;
      end;
  end;
  Inc(FCopyAsk);
  CopyAskNext;
end;

// Окно Rename: OK - новое имя (такой файл тоже есть - снова Warning);
// Cancel - снова Warning об этом файле
procedure TFarView.CopyRenameAnswer(AConfirmed: Boolean;
  const AText: WideString);
var
  NewName, DirPart, NamePart: WideString;
begin
  if (FCopyAsk < 0) or (FCopyAsk > High(FCopySteps)) then
    Exit;
  NewName := FarTrimW(AText);
  if AConfirmed and (NewName <> '') then
  begin
    FarSplitPath(FCopySteps[FCopyAsk].Dest, DirPart, NamePart);
    NewName := FarFullPath(DirPart, NewName);
    FCopySteps[FCopyAsk].Dest := NewName;
    if FarGetAttributes(PWideChar(NewName)) = FarInvalidAttr then
    begin
      FCopySteps[FCopyAsk].Action := caCopy;
      Inc(FCopyAsk);
    end
    else if FarDirExists(NewName) then
    begin
      FCopySteps[FCopyAsk].Action := caSkip;
      Inc(FCopyMismatch);
      Inc(FCopyAsk);
    end;
    // Файл с новым именем тоже есть - шаг остаётся caAsk
  end;
  CopyAskNext;
end;

// Выполнить план: своя операция (FarFileOp) по списку файл -> файл (замена
// без вопросов - ответы уже получены), Append - в той же операции; перенос -
// разобранные папки, которые опустели, удаляются. Идёт по таймеру с окном
// хода, конец - CopyFinish
procedure TFarView.CopyRun;
var
  Job: TFarFileOp;
  StepIndex, NameIndex: Integer;
begin
  FCopySkipCount := 0;
  FCopyWorkCount := 0;
  if FCopyMove then
    Job := TFarFileOp.Create(okMove)
  else
    Job := TFarFileOp.Create(okCopy);
  for StepIndex := 0 to High(FCopySteps) do
    case FCopySteps[StepIndex].Action of
      caCopy, caAppend:
        begin
          Job.AddItem(FCopySteps[StepIndex].Source, FCopySteps[StepIndex].Dest,
            FCopySteps[StepIndex].Action = caAppend);
          Inc(FCopyWorkCount);
        end;
      caSkip:
        Inc(FCopySkipCount);
    end;
  // Перенос: разобранные папки - с конца (сначала вложенные); не пустая
  // (там пропущенные файлы) остаётся
  if FCopyMove then
    for NameIndex := High(FCopyDirs) downto 0 do
      Job.AddRemoveDir(FCopyDirs[NameIndex]);
  OpStart(Job, ouCopy);
end;

// Операция F5 / F6 (или перенос распакованного) закончена или прервана
procedure TFarView.CopyFinish(AJob: TFarFileOp);
var
  Source: TFarPanel;
  DestDir: WideString;
  NameIndex, ItemIndex, PanelIndex, ArcCount, SkipCount: Integer;
  WasArc, ArcClean, Aborted: Boolean;
begin
  Source := ActivePanel;
  WasArc := FCopyArc;
  ArcCount := FCopyArcCount;
  ArcClean := FCopyArcClean;
  Aborted := AJob.Cancelled;
  SkipCount := FCopySkipCount + AJob.Skipped;
  if FCopyArc then
  begin
    // Распаковка: временная папка - удалить, папку назначения - перечитать
    FCopySteps := nil;
    FCopyDirs := nil;
    DestDir := FCopyArcDest;
    CopyArcDrop;
    for PanelIndex := 0 to 1 do
      if not FPanels[PanelIndex].IsArchive and
         FarSameName(FarWithSlash(FPanels[PanelIndex].Path), DestDir) then
      begin
        FPanels[PanelIndex].Reread;
        EnsureVisible(FPanels[PanelIndex]);
      end;
    // F6 из архива: всё распаковано и перенесено без пропусков - удалить
    // из архива; иначе архив не трогаем
    if FCopyArcMoveOut then
    begin
      FCopyArcMoveOut := False;
      if not Aborted and (SkipCount = 0) and ArcClean then
      begin
        ArcDeleteNames(FCopyArcPanel, FCopyArcFile, FCopyArcPrefix,
          FCopyArcPassword, FCopyArcNames);
        Invalidate;
        Exit;
      end;
      Status(FarProduct + ': не всё перенесено - в архиве ничего не удалено');
      Invalidate;
      Exit;
    end;
    Invalidate;
  end
  else
  begin
    // Обработанные - без выделения (так в FAR)
    if not Aborted and (AJob.Skipped = 0) then
      for NameIndex := 0 to High(FDlgNames) do
      begin
        ItemIndex := Source.IndexOfName(FDlgNames[NameIndex]);
        if ItemIndex >= 0 then
          Source.SetSelected(ItemIndex, False);
      end;
    FCopySteps := nil;
    FCopyDirs := nil;
    AfterOperation(FCopyFocus);
  end;
  if Aborted then
    Status(FarProduct + ': операция прервана')
  else if FCopyMismatch > 0 then
    Status(FarProduct + ': пропущено: ' + IntToStr(SkipCount) +
      ', из них файл на месте папки или папка на месте файла: ' +
      IntToStr(FCopyMismatch))
  else if (SkipCount > 0) and (FCopyWorkCount = 0) then
    Status(FarProduct + ': все файлы пропущены, ничего не сделано')
  else if SkipCount > 0 then
    Status(FarProduct + ': пропущено файлов: ' + IntToStr(SkipCount))
  else if WasArc and ArcClean then
    Status(FarProduct + ': распаковано: ' + IntToStr(ArcCount));
end;

// Распаковка закончена или отменена: временная папка архива - удалить
procedure TFarView.CopyArcDrop;
begin
  if FCopyArcTemp <> '' then
    FarDeleteTree(FCopyArcTemp);
  FCopyArc := False;
  FCopyArcTemp := '';
  FCopyArcDest := '';
end;

// ---------------------------------------------------------------------------
//  F8 / Shift+Del: после окна Delete - вопросы, как в FAR: непустая папка
//  (Delete folder: Delete, All, Skip, Cancel) и файл только для чтения
//  (Warning: Delete, All, Skip, Skip all, Cancel). Потом одна операция
//  FarFileOp со своим окном хода (DelRun)
// ---------------------------------------------------------------------------

// Папка не пуста (есть что-то кроме '.' и '..')
function FarDirHasItems(const ADir: WideString): Boolean;
var
  FindHandle: THandle;
  FindData: TFarFindData;
  FoundName: WideString;
begin
  Result := False;
  FindHandle := FarFindFirst(PWideChar(ADir + FarSep + '*'), FindData);
  if FindHandle = INVALID_HANDLE_VALUE then
    Exit;
  try
    repeat
      FoundName := PWideChar(@FindData.cFileName[0]);
      if (FoundName <> '.') and (FoundName <> '..') then
      begin
        Result := True;
        Exit;
      end;
    until not FarFindNext(FindHandle, FindData);
  finally
    Windows.FindClose(FindHandle);
  end;
end;

procedure TFarView.DelAskNext;
var
  ItemPath: WideString;
  ItemAttr: DWORD;
  Lines: TFarNames;
begin
  while FDelAsk <= High(FDlgNames) do
  begin
    ItemPath := ActivePanel.Path + FDlgNames[FDelAsk];
    ItemAttr := FarGetAttributes(PWideChar(ItemPath));
    if ItemAttr = FarInvalidAttr then
    begin
      Inc(FDelAsk);
      Continue;
    end;
    if ItemAttr and FILE_ATTRIBUTE_DIRECTORY <> 0 then
    begin
      // Ссылка на папку удаляется без содержимого - не спрашиваем
      if not FDelFolderAll and (ItemAttr and FarAttrReparse = 0) and
         FarDirHasItems(ItemPath) then
      begin
        SetLength(Lines, 2);
        Lines[0] := 'The following folder will be deleted:';
        Lines[1] := FarFitName(ItemPath, 60);
        DlgOpen(fdDelFolder, 'Delete folder', Lines, True, True, False, '',
          ['Delete', 'All', 'Skip', 'Cancel']);
        Exit;
      end;
    end
    else if ItemAttr and FILE_ATTRIBUTE_READONLY <> 0 then
      case FDelReadOnlyMode of
        1: ;
        2: FDelKeep[FDelAsk] := False;
      else
        SetLength(Lines, 3);
        Lines[0] := 'The following file is read only:';
        Lines[1] := FarFitName(ItemPath, 60);
        Lines[2] := 'Do you wish to delete it?';
        DlgOpen(fdDelReadOnly, 'Warning', Lines, True, True, False, '',
          ['Delete', 'All', 'Skip', 'Skip all', 'Cancel']);
        Exit;
      end;
    Inc(FDelAsk);
  end;
  DelRun;
end;

// Ответ в окне Delete folder / Warning (только для чтения)
procedure TFarView.DelAnswer(AButton: Integer);
var
  IsFolder: Boolean;
begin
  if (FDelAsk < 0) or (FDelAsk > High(FDlgNames)) then
    Exit;
  IsFolder := FDlgKind = fdDelFolder;
  DlgClose;
  // Delete folder: Delete, All, Skip, Cancel;
  // только для чтения: Delete, All, Skip, Skip all, Cancel
  if (AButton < 0) or (IsFolder and (AButton > 2)) or
     (not IsFolder and (AButton > 3)) then
  begin
    FDelKeep := nil;
    FDlgNames := nil;
    Status(FarProduct + ': удаление отменено');
    Invalidate;
    Exit;
  end;
  case AButton of
    1:
      if IsFolder then
        FDelFolderAll := True
      else
        FDelReadOnlyMode := 1;
    2: FDelKeep[FDelAsk] := False;
    3:
      begin
        FDelKeep[FDelAsk] := False;
        FDelReadOnlyMode := 2;
      end;
  end;
  Inc(FDelAsk);
  DelAskNext;
end;

procedure TFarView.DelRun;
var
  Job: TFarFileOp;
  NameIndex: Integer;
begin
  FDelSkipCount := 0;
  if FDlgPermanent then
    Job := TFarFileOp.Create(okDelete)
  else
    Job := TFarFileOp.Create(okRecycle);
  for NameIndex := 0 to High(FDlgNames) do
    if (NameIndex <= High(FDelKeep)) and not FDelKeep[NameIndex] then
      Inc(FDelSkipCount)
    else
      Job.AddDelete(ActivePanel.Path + FDlgNames[NameIndex]);
  FDelKeep := nil;
  OpStart(Job, ouDelete);
end;

procedure TFarView.DelFinish(AJob: TFarFileOp);
var
  SkipCount: Integer;
begin
  SkipCount := FDelSkipCount + AJob.Skipped;
  AfterOperation('');
  if AJob.Cancelled then
    Status(FarProduct + ': удаление прервано')
  else if SkipCount > 0 then
    Status(FarProduct + ': пропущено при удалении: ' + IntToStr(SkipCount));
end;

end.
