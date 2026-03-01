# Классы Click GUI (как раньше работало)

Все эти классы уже есть в проекте. Ниже — кто за что отвечает и как связан с отрисовкой.

## Рендер (прямоугольники и границы)

| Класс | Назначение |
|-------|------------|
| **render/BuiltRectangle** | Скруглённый прямоугольник, шейдер `rectangle`, градиент по углам. Используется для фона панелей. |
| **render/BuiltWhiteRectangle** | Скруглённый прямоугольник, шейдер `white_rectangle` (тень, border внутри шейдера). Параметры: BorderThickness 0.3, BorderSoftness 2.5, BorderColor белый. |
| **render/BuiltBorderOutline** | Только обводка, шейдер `outline`. Рисует границу по контуру (BorderThickness, BorderSoftness, Margin). |
| **gui/br** | Билдер для BuiltRectangle: `.a(w, h).b(radius).a()`. |
| **gui/ewt** | Билдер для BuiltWhiteRectangle (размер, радиус, цвета градиента и т.д.). |
| **gui/pv** | Билдер для BuiltBorderOutline: размер, радиус, толщина/мягкость границы, цвет. |
| **render/RectangleCache** | Кэш BuiltRectangle по (w, h, radius). `RectangleCache.b(w, h, radius)` — взять или создать прямоугольник. |
| **gui/GuiKanaryRender** | Fallback: drawRoundRect / drawRoundRectBorder через шейдер white_rectangle или квады (когда нет оригинальных билдов). |

## Главный экран Click GUI

| Класс | Назначение |
|-------|------------|
| **gui/zj** | Главный экран Click GUI. Строит фон через `br` → BuiltRectangle (Sg), линии через otj (auW, Ei), список компонентов u, панели через im. |
| **gui/im** | Контейнер трёх панелей: oh (сетка модулей), yx (друзья), yd (конфиги). |
| **gui/jsj** | Фабрика компонентов: категории, поиск, кнопки Favourites/Friends/Configs. |

## Кнопки категорий и карточки

| Класс | Назначение |
|-------|------------|
| **gui/q** | Кнопка категории (левая панель: «V All», «S», «C» и т.д.). **Раньше:** фон через BuiltRectangle (GW) из RectangleCache. **Сейчас восстановлено:** GW = RectangleCache.b(qd, aem, 8), отрисовка GW.a(matrix4f, x, y, alpha). |
| **gui/m** | Карточка модуля в шапке (ник, «Q», «local»). **Раньше:** фон через BuiltRectangle (eo). **Сейчас восстановлено:** eo = RectangleCache.b(180, 40, 8), отрисовка eo.a(matrix4f, x, y, alpha). |

## Остальные компоненты GUI

| Класс | Назначение |
|-------|------------|
| **gui/gt** | Поле поиска («Z ...»). |
| **gui/mi** | Верхняя панель с кнопкой «R» (добавить друга/конфиг). |
| **gui/v** | Тултип (подсказки при наведении). |
| **gui/Component** | Базовый класс для интерактивных элементов (drawText, drawRoundRect, анимация Ji). |
| **gui/ct** | Базовый класс модалок: BuiltRectangle (apY) из RectangleCache + vp (BuiltBorderOutline) для обводки. |

## Шейдеры (assets)

- `minecraft:core/rectangle` — градиентный скруглённый прямоугольник (BuiltRectangle).
- `minecraft:core/white_rectangle` — прямоугольник с тенью и border (BuiltWhiteRectangle, GuiKanaryRender).
- `minecraft:core/outline` — только обводка (BuiltBorderOutline).

---

Итог: для кнопок категорий (**q**) и карточек модулей в шапке (**m**) снова используется оригинальный путь: **BuiltRectangle** из **RectangleCache** и шейдер **rectangle**, без замены на GuiKanaryRender.drawRoundRect. Остальные классы не трогались.
