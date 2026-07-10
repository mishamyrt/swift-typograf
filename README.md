# Typograf

Нативная Swift-библиотека для типографирования Unicode-текста. Пакет
поддерживает русский, американский и британский английский языки.
Из Typograf 7.7.0 перенесены 93 для обычного текста (не HTML).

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

Это Swift-порт алгоритмов и тестовых сценариев для обычного текста из
[Typograf](https://github.com/typograf/typograf).

## Лицензия

MIT.
