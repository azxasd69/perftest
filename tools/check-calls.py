# -*- coding: utf-8 -*-
'''Гейт «вызов без префикса модуля».

Класс ошибки (19.11.2026): в общем модуле вызвана наша же функция, определённая
в ДРУГОМ общем модуле, без префикса - «ПерфГилевДиаграмма.Модуль(165,18):
Процедура или функция с указанным именем не определена (Экранировать)».
Компилятор платформы ловит это только при обращении к модулю в рантайме, а
BSL LS и /CheckModules ошибку пропускают, поэтому клиент падал на старте.

Правило: если имя вызывается без точки, оно должно быть определено в этом же
модуле. Иначе - дефект (для наших имён; имена платформы не проверяются, так
как список платформенных функций здесь не ведётся).
'''
import pathlib
import re
import sys

SRC = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else r"1c\perf-test\src")

DEF = re.compile(r"^\s*(?:Функция|Процедура)\s+([A-Za-zА-Яа-яЁё_][\wА-Яа-яЁё]*)", re.M)
# Вызов без точки: начало выражения, перед именем нет «.»
CALL = re.compile(r"(?<![.\wА-Яа-яЁё])([A-ZА-ЯЁ][\wА-Яа-яЁё]*)\s*\(")

# Служебные слова и конструкции, которые похожи на вызов.
SKIP = {
    "Если", "ИначеЕсли", "Пока", "Для", "Возврат", "Новый", "НЕ", "И", "Или",
    "Тип", "ТипЗнч", "Метаданные", "Истина", "Ложь", "Неопределено", "Null",
    "Попытка", "КонецПопытки", "ВызватьИсключение", "ДобавитьОбработчик",
    "УдалитьОбработчик", "Выполнить", "Вычислить",
}


def definitions(text):
    return set(DEF.findall(text))


def strip_strings_and_comments(text):
    '''Убирает строки, даты и комментарии: иначе «... (» в тексте даёт шум.'''
    out = []
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch == '"':
            i += 1
            while i < n:
                if text[i] == '"':
                    if i + 1 < n and text[i + 1] == '"':
                        i += 2
                        continue
                    i += 1
                    break
                i += 1
            out.append('""')
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "/":
            while i < n and text[i] not in "\r\n":
                i += 1
            continue
        if ch == "'":
            while i < n and text[i] != "'":
                i += 1
            i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def main():
    modules = {}
    all_defs = set()
    for path in SRC.rglob("*.bsl"):
        text = path.read_text(encoding="utf-8-sig", errors="replace")
        d = definitions(text)
        modules[path] = (text, d)
        all_defs |= d

    problems = []
    for path, (text, own) in sorted(modules.items()):
        clean = strip_strings_and_comments(text)
        seen = set()
        for m in CALL.finditer(clean):
            name = m.group(1)
            if name in SKIP or name in own or name in seen:
                continue
            # Интересуют только имена, которые реально определены у нас:
            # значит это вызов своей функции без префикса модуля.
            if name in all_defs:
                seen.add(name)
                line = clean[:m.start()].count("\n") + 1
                problems.append((str(path.relative_to(SRC)), line, name))

    if problems:
        print(f"Найдено вызовов без префикса модуля: {len(problems)}")
        for rel, line, name in problems:
            print(f"  {rel}:{line}  {name}(...)")
        return 2

    print("Вызовов своих функций без префикса модуля нет.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
