# Latte Night Starter v0.2.0

Українська локалізація RimWorld Alpha 4 (0.4.460) і перенесені ванільні приклади.

## Що нового

### Українська локалізація

- Перекладено інтерфейс гри (`Keyed`): головне меню, налаштування, дослідження, замовлення, підказки, листи, думки, навички тощо.
- Перекладено назви й описи ванільних дефів Core: будівлі, предмети, зброя, одяг, рослини, тварини, фракції, роботи, місцевість, погода, риси, оповідачі.
- Перекладено контент цього моду та перенесених прикладів.

### Ванільні приклади

- **Royal bed** (`LN_RoyalBed`) — розкішне ліжко 2×2 з прикладу RoyalBed.
- **Blasting charge** (`LN_BlastingCharge`) — керована вибухівка з прикладу BlastingCharges.
- **Blasting charges** (`LN_BlastingCharges`) — дослідження, що відкриває підривний заряд.

Усі defName мають префікс `LN_`, тому мод не конфліктує з оригінальними прикладами.

### Інструменти

- `tools/build-translation-source.ps1` — витягує англійські рядки з установленої гри.
- `tools/validate-translation.ps1` — перевіряє ключі, плейсхолдери, теги та російські літери.
- `tools/validate-mod.ps1` — перевіряє XML, defName, ParentName, текстури й дослідження.
- `docs/uk-translation-glossary.md` — глосарій і правила стилю.

## Встановлення

1. Розпакуйте zip у папку `Mods` гри:
   `C:\Program Files (x86)\Steam\steamapps\common\RimWorld\Mods\`
2. Увімкніть **Latte Night Starter** у `Options` → `Mods`.
3. Виберіть **uk-UA** у `Options` → `Language`.
4. Перезапустіть гру.

## Подяки

- Ludeon Studios — RimWorld і ванільні приклади RoyalBed та BlastingCharges.
- Tynan Sylvester — оригінальні англійські тексти.
