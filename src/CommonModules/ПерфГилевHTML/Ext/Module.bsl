// Страница «Тест Гилёва»: вся разметка, стили и скрипт в одном HTML.
//
// Как и остальные вкладки (кокпит, журнал обмена), страница живёт в поле HTML
// документа: элементов 1С на форме нет. Клики уходят в 1С через мост PF1C
// (data-pf), состояние приходит обратно вызовом window.PG1C.применить(json).
//
// Что повторяет исходный тест: балл «операций в секунду», пороги <10/<20/<40/<60/<80,
// шкалу этапов 0 -> 1 -> 5…9 -> 20 -> 99 -> 100, таблицу сопоставимых замеров
// и аналитику сервиса. Что сделано иначе: вид (карточки, SVG-инфографика,
// тёмная тема приложения) и то, что диаграммы строятся на сервере, а не
// нативными диаграммами 1С.

#Область Страница

// Страница вместо падения: если сборка данных упала, клиент не должен
// закрываться с «непредвиденной ошибкой» - на экране видно причину.
Функция СтраницаОшибки(Текст) Экспорт

	Части = Новый Массив;
	Части.Добавить("<p class='pg-eyebrow'>тест гилёва · страница не собрана</p>");
	Части.Добавить("<h1 id='pg-h'>Тест Гилёва</h1>");
	Части.Добавить("<div class='pg-card'><h2>Причина</h2><p class='pg-note'>"
		+ Экранировать(Лев(Текст, 600)) + "</p></div>");
	Возврат ПерфUI.Документ("ПерфТестГилева", "Тест Гилёва", СтрСоединить(Части, ""), "", "");

КонецФункции

Функция Страница(Данные) Экспорт

	Данные = Дополнить(Данные);

	Части = Новый Массив;
	Части.Добавить("<div class='pg'>");
	Части.Добавить(Герой(Данные));
	Части.Добавить(ПанельЗапуска(Данные));
	Части.Добавить(ВсеТесты(Данные));
	Части.Добавить(Прогресс(Данные));
	Части.Добавить(Диаграммы(Данные));
	Части.Добавить(Таблица(Данные));
	Части.Добавить(Аналитика(Данные));
	Части.Добавить(ОбменИПаспорт(Данные));
	Части.Добавить(Замечания(Данные));
	Части.Добавить("</div>");

	Возврат ПерфUI.Документ("ПерфТестГилева", "Тест Гилёва", СтрСоединить(Части, ""),
		Стили(), "pg-wrap", "", Данные.Тема, Данные.Настройки);

КонецФункции

Функция Дополнить(Данные)

	Результат = Новый Структура;
	Результат.Вставить("Стенд", "");
	Результат.Вставить("Результат", 0);
	Результат.Вставить("Время", 0);
	Результат.Вставить("Вердикт", Новый Структура("Код, Подпись", "нет", "нет замера"));
	Результат.Вставить("Прогресс", 0);
	Результат.Вставить("Этап", 0);
	Результат.Вставить("Статус", "готов к запуску");
	Результат.Вставить("Комментарий", "");
	Результат.Вставить("Строки", Новый Массив);
	Результат.Вставить("Распределение", Новый Массив);
	Результат.Вставить("История", Новый Массив);
	Результат.Вставить("Аналитика", Новый Массив);
	Результат.Вставить("Обмен", Новый Структура("Адрес, Включен, ВОчереди, ПоследнийКод, ПоследняяОтправка, Текст",
		"", Ложь, 0, 0, "", ""));
	Результат.Вставить("Паспорт", Новый Структура("Процессор, Память, ОС, Платформа, СУБД, Дата",
		"", "", "", "", "", ""));
	Результат.Вставить("Замечания", Новый Массив);
	Результат.Вставить("Тесты", Новый Массив);
	Результат.Вставить("ВерсияТеста", "2.1.1.48");
	Результат.Вставить("Дата", "");
	Результат.Вставить("Тема", "");
	Результат.Вставить("Настройки", Неопределено);

	Если Данные <> Неопределено Тогда
		ЗаполнитьЗначенияСвойств(Результат, Данные);
	КонецЕсли;

	Возврат Результат;

КонецФункции

Функция Герой(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-hero pg-card' aria-labelledby='pg-h'>");
	Части.Добавить("<div class='pg-hero-main'>");
	Части.Добавить("<p class='pg-eyebrow'>тест гилёва · " + Экранировать(Данные.ВерсияТеста) + "</p>");
	Части.Добавить("<h1 id='pg-h'>Тест Гилёва</h1>");
	Части.Добавить("<p class='pg-lead'>5 000 операций записи банковских документов с проведением. Результат - операций в секунду: чем больше, тем быстрее сервер.</p>");
	Части.Добавить("<div class='pg-score-row'>");
	// Без замера число не рисуется: раньше единица «операций/с» висела
	// отдельно от пустого места и читалась как сбой отрисовки.
	Если Данные.Результат > 0 Тогда
		Части.Добавить("<span class='pg-score' id='pg-score'>" + ЧислоСтрокой(Данные.Результат) + "</span>");
		Части.Добавить("<span class='pg-score-unit'>операций/с</span>");
	Иначе
		// Чип рядом уже говорит «нет замера»: в счёте достаточно прочерка,
		// иначе одна и та же фраза стоит дважды подряд.
		Части.Добавить("<span class='pg-score pg-score-none' id='pg-score'>&mdash;</span>");
	КонецЕсли;
	Части.Добавить("<span class='pg-chip pg-" + Экранировать(Данные.Вердикт.Код) + "' id='pg-verdict'>" + Экранировать(Данные.Вердикт.Подпись) + "</span>");
	Части.Добавить("</div>");
	Части.Добавить("<dl class='pg-meta'>");
	Части.Добавить(Пара("время теста", Текст(Данные.Время, " с")));
	Части.Добавить(Пара("стенд", ?(ПустаяСтрока(Данные.Стенд), "по сеансу", Данные.Стенд)));
	Части.Добавить(Пара("замер", ?(ПустаяСтрока(Данные.Дата), "нет", Данные.Дата)));
	Части.Добавить(Пара("порог «хорошо»", "40"));
	Части.Добавить("</dl>");
	Части.Добавить("</div>");

	Части.Добавить("<aside class='pg-hero-side'>");
	Части.Добавить("<p class='pg-side-title'>Как читать балл</p>");
	Части.Добавить("<ul class='pg-scale-legend'>");
	Части.Добавить("<li><i class='pg-dot pg-bad'></i>до 10 - плохо</li>");
	Части.Добавить("<li><i class='pg-dot pg-warn'></i>10-20 - ниже среднего</li>");
	Части.Добавить("<li><i class='pg-dot pg-info'></i>20-40 - удовлетворительно</li>");
	Части.Добавить("<li><i class='pg-dot pg-ok'></i>40-80 - хорошо и выше</li>");
	Части.Добавить("<li><i class='pg-dot pg-top'></i>80+ - отлично</li>");
	Части.Добавить("</ul>");
	Части.Добавить("<p class='pg-note'>Порог не норматив: он показывает, как сервер выглядит на фоне других машин с тем же тестом.</p>");
	Части.Добавить("</aside>");
	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция ПанельЗапуска(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card pg-run'>");
	Части.Добавить("<label class='pg-field'><span>стенд</span><input id='pg-stand' value='" + Экранировать(Данные.Стенд)
		+ "' placeholder='по сеансу' autocomplete='off'></label>");
	Части.Добавить("<label class='pg-field pg-wide'><span>комментарий</span><input id='pg-comment' value='"
		+ Экранировать(Данные.Комментарий) + "' placeholder='например: до включения DFSS' autocomplete='off'></label>");
	Части.Добавить("<div class='pg-actions'>");
	Части.Добавить("<button class='pg-btn pg-primary' data-pf='run'>Запустить тест</button>");
	Части.Добавить("<button class='pg-btn' data-pf='stop'>Стоп</button>");
	Части.Добавить("<button class='pg-btn' data-pf='send'>Отправить в облако</button>");
	Части.Добавить("<button class='pg-btn' data-pf='analytics'>Обновить аналитику</button>");
	Части.Добавить("</div>");
	Части.Добавить("<p class='pg-hint'>Подготовка базы идёт до нагрузки: тест очищает прошлые документы и заполняет справочники. В рабочей базе так делать нельзя.</p>");
	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

// Шесть тестов исходной конфигурации: TPC ведёт своя панель, остальные
// запускаются карточками. Значения берутся из регистра, поэтому видны и после
// перезапуска.
Функция ВсеТесты(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card'><h2>Все тесты Гилёва</h2>");
	Части.Добавить("<p class='pg-sub'>Полный набор исходной конфигурации: TPC, диск G1C, память, процессор, сеть и многопользовательский G1000F.</p>");

	Если Данные.Тесты.Количество() = 0 Тогда
		Части.Добавить("<p class='pg-empty'>Замеров пока нет.</p>");
	Иначе
		Части.Добавить("<div class='pg-grid3'>");
		Для Каждого Тест Из Данные.Тесты Цикл
			Части.Добавить("<article class='pg-tile pg-test'>");
			Части.Добавить("<p class='pg-tile-title'>" + Экранировать(Тест.Подпись) + "</p>");
			// «нет замера МБ/с» читается как ошибка: единица нужна только числу.
			Если ПустаяСтрока(Тест.Значение) Или Тест.Значение = "нет замера" Тогда
				Части.Добавить("<p class='pg-tile-value pg-tile-none'>нет замера</p>");
			Иначе
				Части.Добавить("<p class='pg-tile-value'>" + Экранировать(Тест.Значение) + " <span class='pg-unit'>"
					+ Экранировать(Тест.Единица) + "</span></p>");
			КонецЕсли;
			Если Не ПустаяСтрока(Тест.Когда) Тогда
				Части.Добавить("<p class='pg-tile-note'>" + Экранировать(Тест.Когда) + "</p>");
			КонецЕсли;
			Части.Добавить("<button class='pg-btn' data-pf='runtest:" + Экранировать(Тест.Код) + "'>Запустить</button>");
			Части.Добавить("</article>");
		КонецЦикла;
		Части.Добавить("</div>");
	КонецЕсли;

	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция Прогресс(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card pg-progress-card' aria-live='polite'>");
	Части.Добавить("<div class='pg-progress-head'><span id='pg-stage'>" + Экранировать(Данные.Статус) + "</span>"
		+ "<span class='pg-progress-num' id='pg-progress-num'>" + ЧислоСтрокой(Данные.Прогресс) + " %</span></div>");
	// Ширина заливки задаётся геометрией SVG, а не style: HTML-поле 1С
	// атрибут style не соблюдает, и полоса всегда была залита целиком.
	Процент = ?(Данные.Прогресс > 0 И Данные.Прогресс < 100, Данные.Прогресс, ?(Данные.Прогресс >= 100, 100, 0));
	Части.Добавить("<div class='pg-progress' role='progressbar' aria-valuemin='0' aria-valuemax='100' aria-valuenow='"
		+ ЧислоСтрокой(Данные.Прогресс) + "'>");
	Части.Добавить("<svg class='pg-progress-svg' viewBox='0 0 100 6' preserveAspectRatio='none' aria-hidden='true'>");
	Части.Добавить("<rect x='0' y='0' width='100' height='6' rx='3' fill='var(--pf-sunken)'/>");
	Если Процент > 0 Тогда
		Части.Добавить("<rect id='pg-progress' x='0' y='0' width='" + Формат(Процент, "ЧДЦ=1; ЧРД=.") + "' height='6' rx='3' fill='var(--pf-accent)'/>");
	КонецЕсли;
	Части.Добавить("</svg>");
	Части.Добавить("</div>");
	Части.Добавить("<ol class='pg-steps'>");
	Для Каждого Этап Из МассивЭтапов() Цикл
		Класс = ?(Данные.Прогресс >= Этап.Значение, "pg-step done", "pg-step");
		Части.Добавить("<li class='" + Класс + "'><b>" + Этап.Значение + "</b><span>" + Этап.Подпись + "</span></li>");
	КонецЦикла;
	Части.Добавить("</ol>");
	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция МассивЭтапов()

	Этапы = Новый Массив;
	Этапы.Добавить(Новый Структура("Значение, Подпись", 1, "старт"));
	Этапы.Добавить(Новый Структура("Значение, Подпись", 9, "очистка базы"));
	Этапы.Добавить(Новый Структура("Значение, Подпись", 20, "база готова"));
	Этапы.Добавить(Новый Структура("Значение, Подпись", 60, "нагрузка"));
	Этапы.Добавить(Новый Структура("Значение, Подпись", 99, "нагрузка завершена"));
	Этапы.Добавить(Новый Структура("Значение, Подпись", 100, "готово"));
	Возврат Этапы;

КонецФункции

Функция Диаграммы(Данные)

	Части = Новый Массив;
	Части.Добавить("<div class='pg-grid2'>");

	Части.Добавить("<section class='pg-card'><h2>Шкала порогов</h2>");
	Части.Добавить("<p class='pg-sub'>Ваш балл на фоне зон: где он стоит и сколько до следующей.</p>");
	Части.Добавить(ПерфГилевДиаграмма.ШкалаПорогов(Данные.Результат));
	Части.Добавить("</section>");

	// Имя отличается от карточки-таблицы: раньше две карточки подряд
	// назывались «Сопоставимые замеры», и было непонятно, где что.
	Части.Добавить("<section class='pg-card'><h2>Как распределены результаты</h2>");
	Части.Добавить("<p class='pg-sub'>Тот же тест на других машинах: где ваш балл среди них.</p>");
	Части.Добавить(ПерфГилевДиаграмма.Распределение(Данные.Распределение, Данные.Результат));
	Части.Добавить("</section>");

	Части.Добавить("<section class='pg-card'><h2>История стенда</h2>");
	Части.Добавить("<p class='pg-sub'>Прошлые прогоны этого стенда: видно, помогла ли настройка.</p>");
	Части.Добавить(ПерфГилевДиаграмма.История(Данные.История));
	Части.Добавить("</section>");

	Части.Добавить("</div>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция Таблица(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card'><h2>Сопоставимые замеры</h2>");
	Если Данные.Строки.Количество() = 0 Тогда
		Части.Добавить("<p class='pg-empty'>Данных нет: нажмите «Обновить аналитику», когда сервис доступен.</p>");
	Иначе
		Части.Добавить("<div class='pg-table-wrap'><table class='pg-table'><thead><tr>"
			+ "<th>процессор</th><th>платформа</th><th class='pg-num'>результат</th><th>дата</th>"
			+ "</tr></thead><tbody>");
		Для Каждого Строка Из Данные.Строки Цикл
			Части.Добавить("<tr><td>" + Экранировать(Строка.Процессор) + "</td><td>" + Экранировать(Строка.Платформа)
				+ "</td><td class='pg-num'>" + ЧислоСтрокой(Строка.Результат) + "</td><td>" + Экранировать(Строка.Дата) + "</td></tr>");
		КонецЦикла;
		Части.Добавить("</tbody></table></div>");
	КонецЕсли;
	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция Аналитика(Данные)

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card'><h2>Аналитика сервиса</h2>");
	Части.Добавить("<p class='pg-sub'>Те же срезы, что на закладке «Аналитика» исходного теста.</p>");

	Если Данные.Аналитика.Количество() = 0 Тогда
		Части.Добавить("<p class='pg-empty'>Срезы не загружены. Аналитика приходит из облака Гилёва и требует доступного сервиса.</p>");
	Иначе
		Части.Добавить("<div class='pg-grid3'>");
		Для Каждого Карточка Из Данные.Аналитика Цикл
			Части.Добавить("<article class='pg-tile'><p class='pg-tile-title'>" + Экранировать(Карточка.Заголовок) + "</p>");
			Части.Добавить("<p class='pg-tile-value'>" + Экранировать(Карточка.Значение) + "</p>");
			Если Карточка.Свойство("Процент") И Карточка.Процент > 0 Тогда
				Части.Добавить(ПерфГилевДиаграмма.МиниБар(Карточка.Процент, 100));
			КонецЕсли;
			Части.Добавить("<p class='pg-tile-note'>" + Экранировать(Карточка.Подпись) + "</p></article>");
		КонецЦикла;
		Части.Добавить("</div>");
	КонецЕсли;

	Части.Добавить("</section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

Функция ОбменИПаспорт(Данные)

	Обмен = Данные.Обмен;
	Паспорт = Данные.Паспорт;

	Части = Новый Массив;
	Части.Добавить("<div class='pg-grid2'>");

	Части.Добавить("<section class='pg-card'><h2>Обмен с сервисом Гилёва</h2>");
	Части.Добавить("<p class='pg-sub'>Отдельный обмен: своя очередь и свой адрес, с порталом замеров он не связан.</p>");
	Части.Добавить("<dl class='pg-meta pg-meta-block'>");
	Части.Добавить(Пара("адрес", СократитьАдрес(Обмен.Адрес)));
	Части.Добавить(Пара("отправка", ?(Обмен.Включен, "включена", "выключена")));
	Части.Добавить(Пара("в очереди", ЧислоСтрокой(Обмен.ВОчереди) + " пакетов"));
	Части.Добавить(Пара("последний ответ", ?(Обмен.ПоследнийКод = 0, "нет", Формат(Обмен.ПоследнийКод, "ЧГ=; ЧН=0"))));
	Части.Добавить(Пара("когда", ?(ПустаяСтрока(Обмен.ПоследняяОтправка), "нет", Обмен.ПоследняяОтправка)));
	Части.Добавить("</dl>");
	Если Не ПустаяСтрока(Обмен.Текст) Тогда
		Части.Добавить("<p class='pg-note'>Ответ сервиса: " + Экранировать(Обмен.Текст) + "</p>");
	КонецЕсли;
	Части.Добавить("</section>");

	Части.Добавить("<section class='pg-card'><h2>Паспорт стенда</h2>");
	Части.Добавить("<dl class='pg-meta pg-meta-block'>");
	Части.Добавить(Пара("процессор", Паспорт.Процессор));
	Части.Добавить(Пара("память", Паспорт.Память));
	Части.Добавить(Пара("ОС", Паспорт.ОС));
	Части.Добавить(Пара("платформа", Паспорт.Платформа));
	Части.Добавить(Пара("СУБД", Паспорт.СУБД));
	Части.Добавить(Пара("паспорт снят", Паспорт.Дата));
	Части.Добавить("</dl>");
	Части.Добавить("<p class='pg-note'>Эти поля уходят в пакет обмена: он собирается из регистров ПерфРезультаты и ПерфСтенды.</p>");
	Части.Добавить("</section>");

	Части.Добавить("</div>");
	Возврат СтрСоединить(Части, "");

КонецФункции

// Длинный адрес сервиса не должен ломать сетку блока: в карточке показывается
// хост и хвост пути, полный адрес остаётся в очереди и в настройках.
Функция СократитьАдрес(Адрес)

	Текст = СокрЛП(Адрес);
	Если СтрДлина(Текст) <= 44 Тогда
		Возврат Текст;
	КонецЕсли;
	Возврат Лев(Текст, 30) + "…" + Прав(Текст, 12);

КонецФункции

Функция Замечания(Данные)

	Если Данные.Замечания.Количество() = 0 Тогда
		Возврат "";
	КонецЕсли;

	Части = Новый Массив;
	Части.Добавить("<section class='pg-card'><h2>Замечания подготовки</h2><ul class='pg-list'>");
	Для Каждого Замечание Из Данные.Замечания Цикл
		Части.Добавить("<li>" + Экранировать(Замечание) + "</li>");
	КонецЦикла;
	Части.Добавить("</ul></section>");
	Возврат СтрСоединить(Части, "");

КонецФункции

#КонецОбласти

#Область Представление

Функция Пара(Имя, Значение)

	Возврат "<div><dt>" + Экранировать(Имя) + "</dt><dd>" + Экранировать(?(ПустаяСтрока(Строка(Значение)), "нет данных", Значение)) + "</dd></div>";

КонецФункции

Функция ЧислоСтрокой(Значение)

	Если ТипЗнч(Значение) <> Тип("Число") Тогда
		Возврат "0";
	КонецЕсли;
	Возврат Формат(Значение, "ЧДЦ=1; ЧРД=,; ЧГ=0; ЧН=0");

КонецФункции

Функция Текст(Значение, Суффикс = "")

	Если ТипЗнч(Значение) <> Тип("Число") Или Значение <= 0 Тогда
		Возврат "нет данных";
	КонецЕсли;
	Возврат Формат(Значение, "ЧДЦ=1; ЧРД=,; ЧН=0") + Суффикс;

КонецФункции

Функция Экранировать(Значение)

	Возврат ПерфUI.Экранировать(Значение);

КонецФункции

#КонецОбласти

#Область Стили

Функция Стили() Экспорт

	Возврат "<style>"
		+ ".pg-wrap{max-width:1240px}.pg{display:flex;flex-direction:column;gap:14px}"
		+ ".pg-card{background:var(--pf-surface);border:1px solid var(--pf-line);border-radius:16px;padding:18px 20px;box-shadow:var(--pf-shadow-tile)}"
		+ ".pg-card h2{margin:0 0 4px;font-size:15px;letter-spacing:.01em}"
		+ ".pg-sub{margin:0 0 12px;color:var(--pf-fg-3);font-size:12.5px}"
		+ ".pg-hero{display:flex;gap:24px;justify-content:space-between;flex-wrap:wrap}"
		+ ".pg-hero-main{flex:1 1 460px;min-width:0}"
		+ ".pg-hero-side{flex:0 1 300px;border-left:1px solid var(--pf-line);padding-left:20px}"
		+ ".pg-eyebrow{margin:0;font:600 11px/1.4 Consolas,monospace;letter-spacing:.14em;text-transform:uppercase;color:var(--pf-fg-3)}"
		+ ".pg-hero h1{margin:6px 0 6px;font-size:30px;line-height:1.1;letter-spacing:-.01em}"
		+ ".pg-lead{margin:0 0 14px;color:var(--pf-fg-2);max-width:62ch}"
		+ ".pg-score-row{display:flex;align-items:baseline;gap:12px;flex-wrap:wrap}"
		+ ".pg-score{font-size:56px;line-height:1;font-weight:650;letter-spacing:-.02em;font-variant-numeric:tabular-nums}"
		+ ".pg-score-row>*+*{margin-left:12px}"
		// flex-gap в WebKit 1С не поддерживается: единица прилипала к числу.
		+ ".pg-score-unit{color:var(--pf-fg-3);font-size:14px;white-space:nowrap}"
		+ ".pg-chip{display:inline-flex;align-items:center;gap:6px;padding:5px 11px;border-radius:999px;font-size:12px;font-weight:600;border:1px solid transparent}"
		+ ".pg-chip.pg-bad{background:var(--pf-bad-bg);color:var(--pf-bad);border-color:var(--pf-bad-line)}"
		+ ".pg-chip.pg-low,.pg-chip.pg-mid{background:var(--pf-warn-bg);color:var(--pf-warn)}"
		+ ".pg-chip.pg-good,.pg-chip.pg-great,.pg-chip.pg-top{background:var(--pf-ok-bg);color:var(--pf-ok)}"
		+ ".pg-chip.pg-нет{background:var(--pf-sunken);color:var(--pf-fg-3)}"
		+ ".pg-meta{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px 18px;margin:16px 0 0}"
		+ ".pg-meta dt{margin:0;font:600 10.5px/1.4 Consolas,monospace;letter-spacing:.12em;text-transform:uppercase;color:var(--pf-fg-3)}"
		// Подписи гистограммы: значение читается, дата - вспомогательная.
		+ ".pg-hist{width:100%;height:auto;display:block;font-family:Consolas,monospace}"
		+ ".pg-hist-v{font-size:11px;fill:var(--pf-fg-2)}"
		+ ".pg-hist-d{font-size:10px;fill:var(--pf-fg-3)}"
		+ ".pg-meta dd{margin:2px 0 0;font-size:13.5px;word-break:break-word}"
		+ ".pg-meta-block{margin-top:0}.pg-side-title{margin:0 0 8px;font-size:12px;font-weight:600;color:var(--pf-fg-2)}"
		+ ".pg-scale-legend{list-style:none;margin:0 0 10px;padding:0;display:flex;flex-direction:column;gap:6px;font-size:12.5px;color:var(--pf-fg-2)}"
		+ ".pg-dot{display:inline-block;width:9px;height:9px;border-radius:3px;margin-right:8px}"
		+ ".pg-dot.pg-bad{background:var(--pf-bad)}.pg-dot.pg-warn{background:var(--pf-warn)}.pg-dot.pg-info{background:var(--pf-info)}"
		+ ".pg-dot.pg-ok{background:var(--pf-ok)}.pg-dot.pg-top{background:var(--pf-accent)}"
		+ ".pg-note{margin:10px 0 0;font-size:12px;color:var(--pf-fg-3);max-width:52ch}"
		+ ".pg-run{display:flex;flex-wrap:wrap;align-items:flex-end}"
		// gap во flex этот движок не соблюдает - зазор задаётся полями.
		+ ".pg-run>*{margin:0 12px 0 0}"
		+ ".pg-run>*:last-child{margin-right:0}"
		+ ".pg-field{display:flex;flex-direction:column;gap:4px;font-size:11.5px;color:var(--pf-fg-3);min-width:180px}"
		+ ".pg-field.pg-wide{flex:1 1 280px}"
		+ ".pg-field input{font:14px/1.4 'Segoe UI',Arial,sans-serif;color:var(--pf-fg);background:var(--pf-bg);border:1px solid var(--pf-line-strong);border-radius:10px;padding:8px 10px}"
		+ ".pg-field input:focus{outline:2px solid var(--pf-accent);outline-offset:1px}"
		+ ".pg-actions{display:flex;gap:8px;flex-wrap:wrap}"
		+ ".pg-btn{font:600 13px/1 'Segoe UI',Arial,sans-serif;padding:10px 14px;border-radius:10px;border:1px solid var(--pf-line-strong);background:var(--pf-surface);color:var(--pf-fg);cursor:pointer}"
		+ ".pg-btn:hover{background:var(--pf-hover)}.pg-btn:focus-visible{outline:2px solid var(--pf-accent);outline-offset:2px}"
		+ ".pg-btn.pg-primary{background:var(--pf-accent);border-color:var(--pf-accent);color:var(--pf-on-accent)}"
		+ ".pg-hint{margin:6px 0 0;flex:1 1 100%;font-size:12px;color:var(--pf-fg-3)}"
		+ ".pg-progress-head{display:flex;justify-content:space-between;gap:12px;font-size:13px;margin-bottom:8px}"
		+ ".pg-progress-num{font-variant-numeric:tabular-nums;color:var(--pf-fg-3)}"
		+ ".pg-progress{position:relative;height:6px}"
		+ ".pg-progress-svg{display:block;width:100%;height:6px}"
		+ ".pg-score-none{font-size:26px;color:var(--pf-fg-3);font-weight:600}"
		+ ".pg-steps{list-style:none;margin:12px 0 0;padding:0;display:grid;grid-template-columns:repeat(auto-fit,minmax(96px,1fr));gap:8px}"
		+ ".pg-step{font-size:11.5px;color:var(--pf-fg-3);border-top:2px solid var(--pf-line);padding-top:6px}"
		+ ".pg-step.done{color:var(--pf-fg-2);border-top-color:var(--pf-accent)}.pg-step b{display:block;font-size:13px;color:var(--pf-fg)}"
		+ ".pg-grid2{display:grid;grid-template-columns:1fr 1fr;gap:14px}.pg-grid3{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:12px}"
		+ ".pg-scale,.pg-dist,.pg-hist{width:100%;height:auto;display:block;overflow:visible}"
		+ ".pg-table-wrap{overflow-x:auto}.pg-table{width:100%;border-collapse:collapse;font-size:13px}"
		+ ".pg-table th,.pg-table td{text-align:left;padding:8px 10px;border-bottom:1px solid var(--pf-line)}"
		+ ".pg-table th{font:600 10.5px/1.4 Consolas,monospace;letter-spacing:.1em;text-transform:uppercase;color:var(--pf-fg-3)}"
		+ ".pg-table tr:last-child td{border-bottom:0}.pg-table .pg-num{text-align:right;font-variant-numeric:tabular-nums}"
		+ ".pg-tile{border:1px solid var(--pf-line);border-radius:12px;padding:12px;background:var(--pf-bg)}"
		+ ".pg-tile-title{margin:0;font-size:12px;color:var(--pf-fg-3)}.pg-tile-value{margin:4px 0 8px;font-size:22px;font-weight:650;font-variant-numeric:tabular-nums}"
		+ ".pg-tile-note{margin:6px 0 0;font-size:11.5px;color:var(--pf-fg-3)}"
		+ ".pg-unit{font-size:12px;font-weight:400;color:var(--pf-fg-3)}"
		+ ".pg-tile-none{font-size:15px;font-weight:600;color:var(--pf-fg-3);margin:8px 0 8px}"
		+ ".pg-test .pg-btn{margin-top:8px;width:100%}"
		+ ".pg-mini{display:block;height:6px;border-radius:999px;background:var(--pf-sunken);overflow:hidden}"
		+ ".pg-mini i{display:block;height:100%;background:var(--pf-accent)}"
		+ ".pg-empty{margin:8px 0 0;padding:14px;border:1px dashed var(--pf-line-strong);border-radius:12px;color:var(--pf-fg-3);font-size:12.5px}"
		+ ".pg-list{margin:0;padding-left:18px;font-size:13px;color:var(--pf-fg-2)}"
		+ "@media (max-width:980px){.pg-grid2{grid-template-columns:1fr}.pg-hero-side{border-left:0;padding-left:0;border-top:1px solid var(--pf-line);padding-top:12px}}"
		+ "@media (max-width:640px){.pg-score{font-size:42px}.pg-hero h1{font-size:24px}.pg-card{padding:14px}}"
		+ "</style>" + Скрипт();

КонецФункции

Функция Скрипт()

	// Клики уходят в 1С одной строкой: «команда~аргумент~аргумент».
	// Состояние приходит обратно одной JSON-строкой в PG1C.apply().
	Возврат "<scr" + "ipt>"
		+ "document.addEventListener('click',function(e){"
		+ "var t=e.target.closest('[data-pf]');if(!t){return;}"
		+ "var cmd=t.getAttribute('data-pf');"
		+ "var stand=document.getElementById('pg-stand');"
		+ "var cm=document.getElementById('pg-comment');"
		+ "if(cmd==='run'||cmd==='send'){"
		+ "var sv=stand?stand.value:'';var cv=cm?cm.value:'';"
		+ "sv=sv.replace(/[|~]/g,' ');cv=cv.replace(/[|~]/g,' ');"
		+ "cmd=cmd+'~'+sv+'~'+cv;}"
		+ "window.PF1C.send(cmd);"
		+ "});"
		+ "window.PG1C={apply:function(s){"
		+ "var d=null;"
		+ "try{d=(typeof s==='string')?JSON.parse(s):s;}catch(err){return;}"
		+ "if(!d){return;}"
		+ "var set=function(id,v){var el=document.getElementById(id);if(el&&v!==undefined&&v!==null){el.textContent=v;}};"
		+ "if(d.score!==undefined){set('pg-score',d.score);}"
		+ "if(d.time!==undefined){set('pg-time',d.time);}"
		+ "if(d.status){set('pg-stage',d.status);}else if(d.stage){set('pg-stage',d.stage);}"
		+ "if(d.verdict){var v=document.getElementById('pg-verdict');"
		+ "if(v){v.textContent=d.verdict;if(d.verdictCode){v.className='pg-chip pg-'+d.verdictCode;}}}"
		+ "if(d.progress!==undefined){"
		+ "var p=Math.max(0,Math.min(100,d.progress));"
		+ "var b=document.getElementById('pg-progress');if(b){b.setAttribute('width',Math.round(p));}"
		+ "var n=document.getElementById('pg-progress-num');if(n){n.textContent=Math.round(p)+' %';}"
		+ "var pb=document.querySelector('.pg-progress');if(pb){pb.setAttribute('aria-valuenow',Math.round(p));}"
		+ "}"
		+ "}};"
		+ "</scr" + "ipt>";

КонецФункции

#КонецОбласти
