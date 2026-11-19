# -*- coding: utf-8 -*-
'''Гейт обработчиков ожидания.

Дефект (19.11.2026, живой прогон): «Тест Гилёва» не запускался вовсе -
ПодключитьОбработчикОжидания("ШагПрогона", 0.2, Ложь) падал с
«Недоступное значение параметра (параметр номер 2) (Обработчик ожидания
с нулевой задержкой может устанавливаться только для однократного
выполнения)». Платформа принимает только целые секунды, 0.2 усекается до 0.

Правило: дробная задержка допустима только для однократного вызова
(третий параметр Истина). Периодический вызов требует задержку >= 1 с.
'''
import pathlib
import re
import sys

SRC = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else r"1c\perf-test\src")

CALL = re.compile(
    r'ПодключитьОбработчикОжидания\(\s*"([^"]+)"\s*,\s*([0-9]+(?:[.,][0-9]+)?)\s*,\s*(Истина|Ложь)\s*\)'
)


def main():
    problems = []
    checked = 0
    for path in sorted(SRC.rglob("*.bsl")):
        for i, line in enumerate(path.read_text(encoding="utf-8-sig").split("\n"), 1):
            m = CALL.search(line)
            if not m:
                continue
            checked += 1
            name, delay, once = m.group(1), m.group(2).replace(",", "."), m.group(3)
            value = float(delay)
            if once == "Ложь" and value < 1:
                problems.append((str(path.relative_to(SRC)), i, name, delay))

    if problems:
        print(f"Периодических обработчиков с задержкой меньше секунды: {len(problems)}")
        for rel, line, name, delay in problems:
            print(f"  {rel}:{line}  {name} = {delay} с (нужно >= 1 с или однократный вызов)")
        return 2

    print(f"Обработчиков ожидания проверено: {checked}; нарушений нет.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
