# Latte Night Starter

Стартовий каркас моду для **RimWorld Alpha 4 (0.4.460)**.

Це не просто порожня папка: у репозиторії вже є робочий приклад предмета, дослідження, текстури, локалізація та скрипти пакування. Усе зроблено під старий формат Def-файлів Alpha 4, який помітно відрізняється від сучасного RimWorld.

## Що вже працює

- **Studio banner** — декоративна будівля 1×1 (25 дерева, трохи краси).
- **Studio craftsmanship** — дослідження, яке відкриває банер.
- Текстура-плейсхолдер і `Preview.png` для списку модів.
- Локалізація через `Languages/en-US/DefInjected`.
- Скрипти `tools/package.ps1` та `tools/install.ps1`.

## Встановлення

1. Завантажте останній zip зі сторінки [Releases](https://github.com/Latte-Night-Studio/RimWorldA4/releases).
2. Розпакуйте його в папку `Mods` гри, наприклад:
   `C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods\`
   Після розпакування має бути `Mods\LatteNightStarter\About\About.xml`.
3. Запустіть гру → `Options` → `Mods` → увімкніть **Latte Night Starter**.
4. Банер з'явиться в категорії `Decoration` після дослідження **Studio craftsmanship**.
   Для швидкої перевірки увімкніть dev mode і дослідіть його миттєво.

> Якщо папки `Mods` немає — створіть її поруч із `RimWorldWin.exe`.

## Структура

```
About/
  About.xml              # назва, автор, targetVersion
  Preview.png            # прев'ю в списку модів
Defs/
  ThingDefs/             # будівлі, предмети, рослини...
  ResearchProjectDefs/   # дослідження
Textures/
  Things/Building/       # 128 px на клітинку
Languages/
  en-US/DefInjected/     # підміна текстів для en-US
Assemblies/              # сюди компілюється C# (не обов'язково)
tools/
  package.ps1            # збирає dist/LatteNightStarter-vX.Y.Z.zip
  install.ps1            # копіює мод у папку Mods
  make-textures.ps1      # перегенеровує плейсхолдер-текстури
```

## Як додати свій предмет

1. Створіть `Defs/ThingDefs/MyThings.xml`.
2. Додайте `ThingDef` з унікальним `defName` (префікс `LN_` — гарна звичка).
3. Покладіть текстуру в `Textures/...` і вкажіть шлях у `<texturePath>` **без** `Textures/` та **без** `.png`.
4. Перезапустіть гру.

Мінімальний приклад:

```xml
<?xml version="1.0" encoding="utf-8" ?>
<ThingDefs>
  <ThingDef ParentName="LN_BuildingBase">
    <defName>LN_MyThing</defName>
    <eType>BuildingComplex</eType>
    <label>My thing</label>
    <thingClass>Building</thingClass>
    <texturePath>Things/Building/LN_MyThing</texturePath>
    <altitudeLayer>Waist</altitudeLayer>
    <useStandardHealth>true</useStandardHealth>
    <maxHealth>100</maxHealth>
    <size>(1,1)</size>
    <workToBuild>60</workToBuild>
    <costList>
      <li><thingDef>WoodPlank</thingDef><count>10</count></li>
    </costList>
    <passability>Impassable</passability>
    <designationCategory>Decoration</designationCategory>
    <rotatable>false</rotatable>
  </ThingDef>
</ThingDefs>
```

## Особливості Alpha 4

| Що | Як |
|---|---|
| Наслідування | `Name="Base"` + `ParentName="Base"` |
| Розмір | `<size>(1,1)</size>` — рядок із дужками |
| Клас | `<thingClass>Building</thingClass>` — коротке ім'я класу |
| Текстура | `<texturePath>Things/Building/Foo</texturePath>` |
| Дослідження | `<researchPrerequisite>LN_MyResearch</researchPrerequisite>` |
| Локалізація | `Languages/en-US/DefInjected/ThingDef/Foo.xml` |
| Версія | `<targetVersion>Alpha 4</targetVersion>` |

Дрібниці:

- Поля XML регістронезалежні (`label`/`Label`), але краще триматися одного стилю.
- Текстури будівель — 128×128 px на клітинку (2×2 = 256×256).
- `beauty`: `Neutral`, `NiceTiny`, `Gorgeous`, `UglyTiny`, `Ugly`, `Horrifying`.
- Щоб прибрати дослідження, видаліть рядок `<researchPrerequisite>`.

## Пакування

```powershell
powershell -ExecutionPolicy Bypass -File tools/package.ps1
```

Результат: `dist/LatteNightStarter-v0.1.0.zip` з папкою `LatteNightStarter/` всередині — саме те, що треба розпакувати в `Mods`.

Встановити локально:

```powershell
powershell -ExecutionPolicy Bypass -File tools/install.ps1
```

Скрипт сам шукає Steam-бібліотеку; шлях можна передати вручну:

```powershell
powershell -ExecutionPolicy Bypass -File tools/install.ps1 -RimWorldPath "D:\Steam\steamapps\common\RimWorld"
```

## Перейменування моду

1. Змініть `<name>` в `About/About.xml`.
2. Змініть `$ModName` у `tools/package.ps1` та `tools/install.ps1`.
3. За бажанням перейменуйте префікс `LN_` у def-файлах. Він має бути унікальним, щоб не конфліктувати з іншими модами.

## C# (опційно)

Alpha 4 працює на .NET 3.5 / Unity 4. Компілюйте бібліотеку під .NET 3.5, посилайтеся на `Assembly-CSharp.dll` та `UnityEngine.dll` з `RimWorldWin_Data\Managed\`, а готовий DLL кладіть у `Assemblies\`. Деталі — в `Assemblies/README.md`.

## Ліцензія

Файл `LICENSE` навмисно не додано — оберіть ліцензію самостійно перед публікацією.
