# Почему Davanto выгружает только шейдеры и как исправить

## Причина

1. **`findResources("", id -> true)`** — в 1.21 пустой префикс `""` может не отдавать все ресурсы: поиск идёт по **пути** (path) идентификатора. Шейдеры лежат в `shaders/...`, поэтому находятся. Часть текстур/шрифтов может быть в других путях или возвращаться только при явном префиксе.

2. **API возвращает список** — в новых версиях часто есть `findAllResources()`, которая возвращает `Map<Identifier, List<Resource>>`. Если использовать `findResources` и ожидать один `Resource` на id, можно потерять ресурсы из других паков.

3. **Регистрация текстур** — PNG иногда подгружаются как текстуры и могут быть не в общем списке ресурсов по пути, если загрузчик регистрирует их отдельно.

## Что сделать в коде мода

### 1. Обходить несколько префиксов пути

Чтобы гарантированно попадали шрифты и текстуры, обходите явные префиксы:

```java
// Вместо одного findResources("", id -> true) вызывайте для каждого префикса:
private static final String[] RESOURCE_PREFIXES = {
    "",           // корень (все подпапки у части реализаций)
    "fonts",
    "font",
    "textures",
    "textures/block",
    "textures/gui",
    "textures/item",
    "textures/entity",
    "shaders",
    "shaders/core",
    "shaders/program",
    "models",
    "lang",
    "mcmeta"
};

// В exportAllResources:
Set<Identifier> seen = new HashSet<>();
for (String prefix : RESOURCE_PREFIXES) {
    Map<Identifier, Resource> map = resourceManager.findResources(prefix, id -> true);
    for (Map.Entry<Identifier, Resource> entry : map.entrySet()) {
        if (seen.add(entry.getKey())) {
            // копировать entry в exportRoot...
        }
    }
}
```

Так вы соберёте ресурсы и из корня, и из `fonts`, `textures` и т.д., даже если при пустом префиксе что-то не возвращается.

### 2. Учесть findAllResources (если есть в твоей версии)

В 1.21 может быть метод `findAllResources(String, Predicate<Identifier>)`, возвращающий `Map<Identifier, List<Resource>>`. Тогда для каждого id берите первый ресурс из списка:

```java
// Пример для версий, где есть findAllResources:
Map<Identifier, List<Resource>> all = resourceManager.findAllResources(prefix, id -> true);
for (Map.Entry<Identifier, List<Resource>> entry : all.entrySet()) {
    if (entry.getValue().isEmpty()) continue;
    Resource resource = entry.getValue().get(0); // первый пак
    // копировать resource.getInputStream() в targetFile
}
```

Подставь сюда свой цикл по префиксам и экспорт в файл.

### 3. Проверка по типам файлов

Дополнительно можно собирать идентификаторы по расширению (например, только `.png`/`.json` для шрифтов и атласов):

```java
// В предикате или после получения:
id.getPath().endsWith(".png") || id.getPath().endsWith(".json") || ...
```

Так проще отладить, что именно попало в экспорт (шрифты, атласы, шейдеры).

### 4. Когда вызывать экспорт

Экспорт вызывай **после полной загрузки** (например, по кнопке в меню или через несколько секунд после входа в мир), чтобы ResourceManager уже содержал все моды и датапаки. При нажатии K в главном меню часть модов может ещё не зарегистрировать ресурсы.

---

После правок заново нажми K в игре и проверь папку экспорта: должны появиться и `fonts`, и `textures`, и остальные ассеты.
