# Latte Night Starter

Стартовий каркас моду для **RimWorld Alpha 4 (0.4.460)**.

Це не просто порожня папка: у репозиторії вже є робочий приклад предмета, дослідження, текстури, локалізація та скрипти пакування. Усе зроблено під старий формат Def-файлів Alpha 4, який помітно відрізняється від сучасного RimWorld.

Мод також містить **повну українську локалізацію** гри, контент ванільних прикладів **RoyalBed** і **BlastingCharges**, перенесений під префіксом `LN_`, та **справжні багатоповерхові будівлі** на окремих картах.

## Що вже працює

- **Multi-storey stairs** — справжні сходи між поверхами. Кожен поверх — окрема карта, яка зберігається разом із колонією.
- **Multi-storey construction** — дослідження, яке відкриває багатоповерхові сходи.
- **Studio banner** — декоративна будівля 1×1 (25 дерева, трохи краси).
- **Studio craftsmanship** — дослідження, яке відкриває банер.
- **Royal bed** — розкішне ліжко 2×2 із ванільного прикладу RoyalBed.
- **Blasting charge** — керована вибухівка із ванільного прикладу BlastingCharges.
- **Blasting charges** — дослідження, яке відкриває підривний заряд.
- Текстури, `Preview.png` для списку модів і C#-реалізація поверхів.
- Локалізація через `Languages/en-US/DefInjected` та повний український переклад у `Languages/uk-UA`.
- Скрипти `tools/build.ps1`, `tools/package.ps1`, `tools/install.ps1`, `tools/make-textures.ps1`.

## Встановлення

1. Завантажте останній zip зі сторінки [Releases](https://github.com/Latte-Night-Studio/RimWorldA4/releases).
2. Розпакуйте його в папку `Mods` гри, наприклад:
   `C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods\`
   Після розпакування має бути `Mods\LatteNightStarter\About\About.xml`.
3. Запустіть гру → `Options` → `Mods` → увімкніть **Latte Night Starter**.
4. Щоб увімкнути українську, зайдіть у `Options` → `Language` (вибір мови) і виберіть **uk-UA**. Мова з'являється в списку, доки мод активний.
5. Сходи з'являться в категорії `Structure` після дослідження **Multi-storey construction**.
   Банер — у категорії `Decoration` після дослідження **Studio craftsmanship**.
   Royal bed — у `Furniture`, підривний заряд — у `Security` після дослідження **Blasting charges**.
   Для швидкої перевірки увімкніть dev mode і дослідіть їх миттєво.

> Якщо папки `Mods` немає — створіть її поруч із `RimWorldWin.exe`.

## Справжні поверхи

1. Дослідіть **Multi-storey construction** і поставте **багатоповерхові сходи** всередині будівлі.
2. Виберіть сходи. У нижній панелі з'являться команди **«Піднятися на поверх вище»** і, на верхніх поверхах, **«Спуститися на поверх нижче»**.
3. Наказ стосується всіх вільних колоністів у радіусі 8 клітинок від сходів. Решта залишається на своєму поверсі.
4. Перший підйом створює новий поверх із копії поточної карти: зберігаються місцевість, дахи, стіни та двері, а меблі, предмети, рослини й інші істоти залишаються внизу.
5. Кожен поверх зберігається окремо у `Saves\LN_Floors\<ланцюг>\f<номер>.rim`, поруч лежить `meta.txt` із журналом змін. Файли поверхів не показуються у звичайному списку збережень.

Важливо:

- Багатоповерховість експериментальна: перед важливою грою зробіть резервну копію збереження.
- У Alpha 4 одночасно ticking тільки одна карта. Колоністи й об'єкти на неактивному поверсі завмирають, доки ви не повернетеся.
- Сходи на верхньому поверсі автоматично належать тому самому ланцюгу поверхів. Нові сходи, побудовані на поверсі, продовжують цей ланцюг.
- Не видаляйте й не перейменовуйте теку `Saves\LN_Floors` під час гри: саме там лежать усі поверхи.
- Якщо зберегти гру, перебуваючи на верхньому поверсі, звичайний файл збереження теж міститиме цей поверх і запам'ятає його ланцюг та номер. Після завантаження такого збереження сходи одразу працюватимуть у правильному ланцюгу; канонічними файлами поверхів залишаються `f0.rim`, `f1.rim` тощо.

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
  uk-UA/                 # повна українська локалізація
Source/
  LatteNightStarter/     # C#-реалізація поверхів
docs/
  uk-translation-glossary.md  # глосарій і правила перекладу
Assemblies/              # LatteNightStarter.dll (компілюється з Source)
tools/
  build.ps1              # компілює Source у Assemblies/LatteNightStarter.dll
  package.ps1            # збирає dist/LatteNightStarter-vX.Y.Z.zip
  install.ps1            # копіює мод у папку Mods
  make-textures.ps1      # перегенеровує текстури й Preview.png
  build-translation-source.ps1  # витягує англійські рядки Core для перекладу
  validate-translation.ps1      # перевіряє uk-UA на пропуски, плейсхолдери й теги
  validate-mod.ps1              # перевіряє XML, defName, ParentName, текстури, дослідження
```

## Українська локалізація

Папка `Languages/uk-UA` перекладає:

- усі рядки інтерфейсу (`Keyed/*.xml`);
- назви й описи ванільних дефів Core (`DefInjected/<DefType>/*.xml`);
- контент цього моду та перенесених прикладів.

Alpha 4 не має вбудованої української, тому мова з'являється у списку лише тоді, коли мод увімкнено. Після вибору `uk-UA` перезапустіть гру.

Переклад звіряється з англійським джерелом, яке можна відновити з установленої гри:

```powershell
powershell -ExecutionPolicy Bypass -File tools/build-translation-source.ps1
powershell -ExecutionPolicy Bypass -File tools/validate-translation.ps1
```

Валідатор перевіряє наявність кожного ключа, порожні значення, збіг плейсхолдерів `{0}`, `{1}`, літеральних `\n`, вкладених тегів, а також ловить російські літери `ы`, `э`, `ё`, `ъ`.

Правила стилю й глосарій — у репозиторії: `docs/uk-translation-glossary.md`. Якщо змінюєте англійський текст дефа, обов'язково оновіть відповідний ключ у `uk-UA`.

## Ванільні приклади

У `Defs/ThingDefs/Buildings_VanillaExamples.xml` та `Defs/ResearchProjectDefs/Research_VanillaExamples.xml` перенесено контент двох прикладів, які постачаються з Alpha 4:

| Оригінал | У цьому моді |
|---|---|
| `Mods/RoyalBed` — Royal bed | `LN_RoyalBed` |
| `Mods/BlastingCharges` — Blasting charge | `LN_BlastingCharge` |
| `Mods/BlastingCharges` — Blasting charges (дослідження) | `LN_BlastingCharges` |

Префікс `LN_` обрано, щоб не конфліктувати з оригінальними `defName`, якщо обидва моди ввімкнено одночасно. Текстури Royal bed узято з прикладу Ludeon Studios; credits — нижче.

## Як додати свій предмет

1. Додайте свій `ThingDef` у `Defs/ThingDefs/Buildings_Starter.xml` поруч із `LN_BuildingBase`. Alpha 4 шукає `ParentName` лише в межах одного XML-файлу, тому батьківський деф має бути в тому самому файлі.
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

Результат: `dist/LatteNightStarter-v0.3.0.zip` з папкою `LatteNightStarter/` всередині — саме те, що треба розпакувати в `Mods`.

Перед пакуванням зберіть DLL:

```powershell
powershell -ExecutionPolicy Bypass -File tools/build.ps1
```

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

## C#

Alpha 4 працює на .NET 3.5 / Unity 4. Реалізація поверхів лежить у `Source/LatteNightStarter/LN_MultiFloor.cs`; збирається скриптом `tools/build.ps1` у `Assemblies/LatteNightStarter.dll`. Скрипт посилається на `Assembly-CSharp.dll` та `UnityEngine.dll` з `RimWorldWin_Data\Managed\`. Деталі — в `Assemblies/README.md`.

Як це працює в Alpha 4:

- Сходи зберігають `floorChainId` і `floorLevel` через `Scribe_Values`.
- `LN_MultiFloorMapComponent` викликається на кожній новій карті; він готує новий поверх, повертає колоністів і визначає поточний ланцюг.
- Перехід зберігає поточну карту через `MapSaver.SaveToFile`, виставляє `MapInitParams.mapToLoad` і викликає `Application.LoadLevel("Gameplay")`.
- Колоністи тимчасово утримуються в статичному списку (він переживає перезавантаження рівня), а після завантаження повертаються через `GenSpawn.Spawn`.

## Автори та подяки

- **Latte Night Studio** — код, текстури банера, переклад.
- **Ludeon Studios** — RimWorld, ванільні приклади RoyalBed і BlastingCharges, текстура Royal bed.
- **Tynan Sylvester** — оригінальні англійські тексти.

## Ліцензія

Файл `LICENSE` навмисно не додано — оберіть ліцензію самостійно перед публікацією.
