# Typograf

Нативная Swift-библиотека для типографирования Unicode-текста. Пакет
поддерживает 29 языковых профилей Typograf 7.9.1. Перенесены 93 правила для
обычного текста без HTML.

```swift
import Typograf

let text = Typograf().process("Он сказал... - \"Привет\"")
```

Содержимое URL и адресов электронной почты защищено от типографических
преобразований. Правила можно отключать и явно включать через
`TypografConfiguration` и `RuleID`. Идентификаторы встроенных правил доступны
в перечислении `BuiltInRuleID`. Если идентификатор присутствует одновременно
в обоих наборах конфигурации, отключение правила имеет приоритет.

```swift
var configuration = TypografConfiguration(locale: .englishGB)
configuration.disabledRules.insert(RuleID(.commonSymbolsCopy))
configuration.enabledRules.insert(RuleID(.commonNumberDigitGrouping))

let text = Typograf(configuration: configuration).process(source)
```

## Языки

Поддерживаются исходные языковые коды Typograf:

- be
- bg
- ca
- cs
- da
- de
- el
- en-GB
- en-US
- eo
- es
- et
- fi
- fr
- ga
- hu
- it
- lv
- nl
- no
- pl
- ro
- ru
- sk
- sl
- sr
- sv
- tr
- uk

Региональные алиасы вроде `fr-FR`, `de-DE` и `en-CA` не поддерживаются.

Для смешанного текста можно передать несколько локалей в порядке приоритета:

```swift
let configuration = TypografConfiguration(locales: [.russian, .englishUS])
let text = Typograf(configuration: configuration).process(source)
```

Первая локаль определяет кавычки, словарь коротких слов и locale-specific
правила. Алфавиты всех переданных локалей объединяются для общих правил.
Отдельные языковые правила существуют только для русского, `en-US` и `en-GB`.
Во французской локали узкий неразрывный пробел U+202F ставится только внутри внешних кавычек «…».

Полный список преобразований приведен в [документации по правилам](RULES.md).

Это Swift-порт алгоритмов и тестовых сценариев для обычного текста из
[Typograf](https://github.com/typograf/typograf).

## Лицензия

MIT.
