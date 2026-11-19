# -*- coding: utf-8 -*-
'''Гейт «переменная с именем своей функции».

Класс ошибки (19.11.2026): в общем модуле

    Функция Состояние() Экспорт
        Состояние = Новый Структура(...);   // имя совпало с именем функции
        Возврат Состояние;
    КонецФункции

платформа отвечает «Процедура или функция с указанным именем уже определена
(Состояние)» и НЕ ИНИЦИАЛИЗИРУЕТ МОДУЛЬ ЦЕЛИКОМ. Внешне это выглядело как
«в меню ничего не происходит»: страница строится вызовом этого модуля.
Ни BSL LS, ни /CheckModules ошибку не видят.

Правило: внутри функции или процедуры нельзя присваивать значение переменной,
имя которой совпадает с именем любой функции или процедуры этого же модуля.
'''
import pathlib
import re
import sys

SRC = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else r"1c\perf-test\src")

DEF = re.compile(r"^\s*(?:Функция|Процедура)\s+([A-Za-zА-Яа-яЁё_][\wА-Яа-яЁё]*)", re.M | re.I)
END = re.compile(r"^\s*Конец(?:Функции|Процедуры)", re.M | re.I)


def strip_comments_and_strings(text):
    '''Убирает комментарии и строковые литералы, сохраняя номера строк.'''
    out = []
    i, n = 0, len(text)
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
                if text[i] in "\r\n":
                    break
                i += 1
            out.append('""')
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "/":
            while i < n and text[i] not in "\r\n":
                i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def main():
    problems = []
    checked = 0
    for path in sorted(SRC.rglob("*.bsl")):
        text = strip_comments_and_strings(path.read_text(encoding="utf-8-sig", errors="replace"))
        names = set(DEF.findall(text))
        if not names:
            continue
        checked += 1
        # Границы методов: от заголовка до КонецФункции/КонецПроцедуры.
        bounds = []
        for m in DEF.finditer(text):
            end = END.search(text, m.end())
            bounds.append((m.group(1), m.end(), end.start() if end else len(text)))
        for name, start, stop in bounds:
            body = text[start:stop]
            # Присваивание: имя = ... или имя.Поле = ... в начале оператора.
            for am in re.finditer(rf"(?m)^[ \t]*({re.escape(name)})\s*(?:\.\w+\s*)?=(?!=)", body):
                line = text.count("\n", 0, start + am.start()) + 1
                problems.append((str(path.relative_to(SRC)), line, name))
                break

    if problems:
        print(f"Переменных с именем своего метода: {len(problems)}")
        for rel, line, name in problems:
            print(f"  {rel}:{line}  {name} = ... (совпадает с именем метода)")
        return 2

    print(f"Модулей проверено: {checked}; коллизий имён нет.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
