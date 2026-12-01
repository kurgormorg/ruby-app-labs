# Лабораторная 2 — Sinatra

Выполнены практические задания из части 2 по Sinatra и файла «API Часть 4 Практическое занятие API Sinatra Endpoints — конечные точки запросов.docx».

## Установка

Открыть терминал в папке `lab2`:

```powershell
bundle install
```

## Классический стиль

Код: `classic/my_sinatra.rb`. Прямой запуск:

```powershell
./run.ps1 classic
```

Или стандартной командой: `bundle exec ruby classic/my_sinatra.rb`.

Запуск того же приложения через `classic/config.ru`:

```powershell
./run.ps1 classic-rack
```

Стандартная команда: `bundle exec rackup -s puma -p 4567 classic/config.ru`.

Проверить GET `http://localhost:4567/`, `/hello/Peter`, `/friends`, `/api/v1/friends`. Приветствие и ответы совпадают с методичкой. Общий маршрут `/*` расположен последним, чтобы не перехватывать остальные запросы.

## Модульный стиль и маршруты

Код: `modular/my_sinatra.rb`, класс `MyAppModule::App < Sinatra::Base`. Расширение namespace зарегистрировано внутри класса. Сборка Rack — в `modular/config.ru`.

```powershell
./run.ps1 modular-rack
```

Прямой запуск: `./run.ps1 modular` или `bundle exec ruby modular/my_sinatra.rb`.

Все адреса начинаются с `http://localhost:4567`:

| GET | Результат |
| --- | --- |
| `/` | `Hello My Sinatra - Easy and Wide world!` |
| `/hello/Peter` | `Sinatra приветствует тебя, Peter!` |
| `/redirect` | HTTP 302 на `/hello/World`; браузер следует автоматически |
| `/players/football` | `football` — именованный параметр |
| `/players/performances/2016` | `["performances"] 2016` — splat и параметр year |
| `/meta/hello/12345/world` | `Hello, 12345!` — регулярное выражение |
| `/meta/hello/world` | `Hello, world!` |
| `/hello/world/1234` | `Hello, world!` |
| `/say/12345*/to/09876*` | `12345*09876*` — две маски |
| `/download/path/to/file.xml` | `["path/to/file", "xml"]` — путь и расширение |
| `/jobs`, `/jobs.json`, `/jobs.xml` | `Да, работает этот маршрут!` — необязательный формат |
| `/api/v1/friends` | `I don't know what is the ["friends"]. It's what you typed.` — namespace |
| `/friends` | Такой же ответ общего маршрута вне namespace |

Для современного Sinatra регулярное выражение содержит `.*` до и после `/hello/(\w+)`, чтобы работали длинные URL из примеров. Для `/hello/Peter` сначала срабатывает именованный маршрут, поскольку он определён раньше регулярного выражения.

## Sinatra + PostgreSQL — часть 4

Основной файл — `api_sinatra_postgres.rb`, классический стиль. Он подключает Sequel, sequel-seed, pg, JSON, namespace и загружает файлы из `helpers`, `controllers`, `models`, `routes`. Корневой маршрут находится в `routes/root.rb`. Контроллеры загружаются раньше маршрутов, как в методичке.

Используется локальный PostgreSQL первой лабораторной на `127.0.0.1:5434`, роль и пароль `api_admin`. Если он остановлен, из папки `lab2` запустить:

```powershell
pg_ctl -D ../api_rails_pg/.local-postgres -l ../api_rails_pg/log/postgres.log -o "-p 5434 -h 127.0.0.1" -w start
```

Создать базу, применить миграцию, добавить данные из примеров и проверить подключение:

```powershell
bundle exec rake db:create db:migrate db:seed db:check
./run.ps1
```

Открыть `http://localhost:4567/`. Ответ:

```text
Hi! I am api_sinatra_postgres!
```

Подключение задаётся в `config/database.rb`; для своего сервера скопировать `.env.example` в `.env` и изменить `DATABASE_URL`. Миграция создаёт `companies`, `jobs`, `geeks`, `applies` с внешними ключами. Начальные данные: 4 компании, 9 вакансий, 4 соискателя, 6 откликов. `db:seed` добавляет недостающие записи по ID, не заменяя существующие данные.

| Метод | Путь | Результат |
| --- | --- | --- |
| GET | `/api/v1/companies` | Список компаний: `id`, `name`, `location` |
| GET | `/api/v1/companies?name=Mo` | Поиск по части имени, без учёта регистра |
| GET | `/api/v1/companies?location=lon` | Компании в London |
| GET | `/api/v1/companies?name=Mo&location=Ne` | MoGo в New York; фильтры объединены через AND |
| GET | `/api/v1/companies?name=Mo;location=Si` | Пустой массив; разделитель `;` из методички тоже поддерживается |
| GET | `/api/v1/company/2` | Одна компания со всеми полями, включая даты |
| GET | `/api/v1/company_jobs?name=Mo` | Вакансии первой найденной по части имени компании |
| POST | `/api/v1/companies` | Создать компанию, HTTP 201 |
| GET | `/api/v1/applies_read` | Прочитанные отклики: ID 1, 3, 6 |
| GET | `/api/v1/applies_unread` | Непрочитанные отклики: ID 2, 4, 5 |
| GET | `/jobs` | Все вакансии |
| GET | `/jobs?place=Remo` | Поиск по части места работы |
| GET | `/jobs?name=React&place=Remote` | Поиск по имени и месту работы |
| GET | `/jobs?company=Mo` | Вакансии компании по части её имени; пустой `company=` возвращает все |
| GET | `/jobs_company/MoGo` | Вакансии компании с точным именем MoGo |
| GET | `/job/11` | Вакансия `'C++'`, включая даты |
| GET | `/job/111` | HTTP 404: `{"message":"Document Not Found","status":404,"params_id":"111"}` |

Маршруты вакансий работают также с префиксом `/api/v1`, например `/api/v1/jobs`. Отсутствующая компания в `/jobs_company/:name` возвращает HTTP 404, отсутствие результатов фильтра — `[]`. Для списков даты не выводятся, для отдельных записей возвращаются все поля; в учебных данных даты равны `null`.

POST принимает `name` и `location` в query-параметрах, форме или JSON. Например, Body → raw → JSON в Postman:

```json
{"name":"Dieter","location":"Ubud"}
```

Пустые обязательные поля возвращают HTTP 422, некорректный JSON — HTTP 400. Лишние поля не записываются. Каждый успешный POST создаёт новую запись.

Перед переключением приложения остановить текущий сервер сочетанием Ctrl+C: все варианты используют порт 4567. Сервер Puma заменяет устаревшие Thin/WEBrick из примеров методички.

## Проверка и RubyMine

```powershell
./check.ps1
```

Проверяются демонстрационные маршруты части 2 и конечные точки части 4: фильтрация, сериализация, POST, обработка ошибок и совместимость разделителей `&` и `;`. API-проверки работают во временной схеме PostgreSQL с откатом транзакции; существующие записи не меняются.

Для запросов из редактора есть `requests.http`. В Postman импортировать `postman/lab2_sinatra.postman_collection.json` и запустить папку **«3. Sinatra + PostgreSQL — часть 4»** после подготовки базы и запуска `./run.ps1`. В ней проверяются HTTP-статусы и содержимое ответов, а ID созданной компании сохраняется для последующего GET. Проверки примеров рассчитаны на исходные учебные данные. Для папок 1 и 2 запускать соответствующие демонстрационные приложения по очереди. Файл `lab2_sinatra_import.postman_collection.json` содержит ту же обновлённую коллекцию.

Для запуска из RubyMine открыть `lab2` как проект, выбрать установленный Ruby SDK. В `.run` сохранены конфигурации Classic и Modular. Если IDE не подхватила их, Run → Edit Configurations → Ruby: Ruby script — `classic/my_sinatra.rb` или `modular/my_sinatra.rb`, Working directory — папка `lab2`, Ruby arguments — `-E UTF-8:UTF-8`. Затем Apply → OK → Run. API запускать в терминале командой `./run.ps1`.
