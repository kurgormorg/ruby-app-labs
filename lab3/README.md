# Лабораторная 3 — Sequel и GraphQL

Две самостоятельные части по методичкам «API Часть 3 … Postgresql и Sequel» и «API Часть 5 … GraphQL … Rails». Первая использует Sinatra + Sequel и модели вакансий; вторая — Rails + GraphQL и модели Resort/Apartment из примеров. Ruby 3.4, Rails 8.1.3, PostgreSQL.

## Первый запуск

Открыть PowerShell в `lab3`. Нужны Ruby, Bundler и PostgreSQL (`initdb`, `pg_ctl`) в PATH.

```powershell
./setup.ps1
```

Создаётся отдельный локальный кластер `.local-postgres`, роль `sinatra_admin` с учебным паролем `password` и шесть баз. Роль — обычный владелец баз, без SUPERUSER, CREATEDB и CREATEROLE: этот вариант согласован вместо широких прав из методички. Сервер слушает только `127.0.0.1:5435`.

| Компонент | Адрес |
| --- | --- |
| PostgreSQL lab3 | `127.0.0.1:5435` |
| Sinatra + Sequel | `http://localhost:4568` |
| Rails + GraphQL | `http://localhost:3001` |

`setup.ps1` устанавливает гемы, применяет миграции во всех окружениях, загружает Sequel seeds в development/test и Rails seeds в development. Повторный запуск сбрасывает учебные данные **Sequel** в этих двух базах, как требует часть 3. Базы предыдущих лабораторных не используются.

После перезагрузки компьютера достаточно запустить базу, без повторного наполнения:

```powershell
./start_database.ps1
```

Остановить PostgreSQL из `lab3`: `pg_ctl -D .local-postgres stop`.

## Часть 3 — Sinatra, PostgreSQL и Sequel

В отдельном терминале:

```powershell
cd sinatra_pg
./run.ps1
```

Доступны GET `/api/v1/companies`, `/api/v1/jobs`, `/api/v1/geeks`, `/api/v1/applies`. Ответы — JSON-массивы с предметными полями без дат. Определения маршрутов лежат в `routes`, ассоциации и `to_api` — в `models`. Данные: 4 компании, 7 вакансий, 4 соискателя, 4 отклика. Поле `geeks.resume` имеет тип boolean по части 3.

Подключение задаётся в `config/database.yml` и читается `config/database.rb`:

| RACK_ENV | База |
| --- | --- |
| development | sinatra_seq_dev |
| test | sinatra_seq_test |
| production | sinatra_seq_prod |

Можно переопределить `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD` или весь `DATABASE_URL`.

Команды выполняются из `sinatra_pg`:

```powershell
bundle exec rake db:version
bundle exec rake db:migrate --trace
bundle exec rake "db:migrate[3]" RACK_ENV=test
bundle exec rake "db:rollback[2]" RACK_ENV=test
bundle exec rake db:reset RACK_ENV=test
bundle exec rake db:seed RACK_ENV=test
```

`db:rollback` без аргумента откатывает до 0. `db:reset` пересоздаёт четыре таблицы. Для этих упражнений используй test: откат/сброс удаляет данные выбранной базы. Задания определены в `lib/task/db.rb`, подключены через `Rakefile`.

Четыре миграции находятся в `db/migrations`. Используется числовой мигратор: версия хранится в `schema_info` (итоговая версия 4). `schema_migrations` относится к варианту с timestamp-миграциями и здесь не нужна.

Пять файлов в `seeds` выполняются по датированным префиксам: очистка через TRUNCATE с RESTART IDENTITY, затем companies → jobs → geeks → applies. `Sequel::Seeder` из `sequel-seed` записывает имена выполненных файлов в `schema_seeds`. `db:seed` сам очищает эту историю и перезагружает данные в транзакции; production seeds запрещены.

Консоль с подключённым объектом `DB`:

```powershell
./console.ps1
```

Стандартный вариант из методички:

```powershell
bundle exec sequel postgres://sinatra_admin:password@127.0.0.1:5435/sinatra_seq_dev
```

В консоли проверить ленивый dataset и выполнение запроса:

```ruby
dataset = DB[:companies]
dataset2 = dataset.select(:id, :name).order(:name).where { id < 3 }
dataset2.sql
dataset2.all
dataset.count
DB[:jobs].count
```

При создании `dataset2` строится SQL; `.all` выполняет запрос. Автоматический пример: `ruby -E UTF-8:UTF-8 -e "load File.join(Dir.pwd, 'script/dataset_checks.rb')"`.

## Часть 5 — Rails и GraphQL

Во втором терминале из `lab3`:

```powershell
cd graphql_rails
./run.ps1
```

Открыть **http://localhost:3001/graphiql**. Ввести один запрос и нажать ▶ или Ctrl+Enter:

```graphql
{
  resorts: allResorts {
    id
    name
    email
    apts: apartments(size: 15) {
      id
      roomType
      resortId
    }
  }
}
```

Начальные данные — два курорта и пять апартаментов. В `queries.graphql` есть остальные запросы из методички и обе мутации. Поля используют современный camelCase: `allResorts`, `allApartments`, `roomType`, `resortId`. Старые вызовы `GraphQL::ObjectType.define` заменены классами `GraphQL::Schema`.

GET и POST `/graphql` исполняет `GraphqlController`. Типы, корневые запросы и мутации находятся в `app/graphql`. Доступны `testField`, `allResorts(size: 15)`, `resort(id:)`, `allApartments(size: 15)`, `apartment(id:)`, `createResort(name:, email:)`, `createApartment(resortId:, roomType:, description:)`. Списки упорядочены по ID; вложенные апартаменты загружаются заранее.

REST сохранён: GET `/resorts`, `/resorts/:id`, `/apartments`, `/apartments/:id`. GraphiQL подключён через `graphiql-rails` и Sprockets только в development.

Мутации создают реальные записи. Сначала создать Hannila, затем передать возвращённый ID в `createApartment`. В `queries.graphql` ID 3 — только пример: при повторных запусках он может отличаться. После создания проверить курорт с его апартаментами. Ошибки GraphQL обычно возвращаются с HTTP 200 и массивом `errors`; REST для отсутствующей записи возвращает 404.

## Postman и проверка

Импортировать `postman/lab3.postman_collection.json`. Запустить оба приложения, затем Run collection: 16 запросов проверяют четыре ресурса Sequel, REST, GraphQL GET/POST, параметры, ассоциации, две мутации и ошибку Not found. ID нового курорта сохраняется в `new_resort_id`. Для запросов из редактора есть `requests.http` в каждой части.

Из `lab3` запустить:

```powershell
./check.ps1
```

Проверка отката/миграций/seeds использует только `sinatra_seq_test`. Rails-тесты работают в `lab3_graphql_test` с откатом транзакций: REST, выбор полей, аргументы/переменные, вложенные запросы, мутации, ошибки и отсутствие N+1. Команда `zeitwerk:check` проверяет загрузку классов.

В RubyMine открыть `lab3`, выбрать Ruby SDK. Database → PostgreSQL: host `127.0.0.1`, port `5435`, user `sinatra_admin`, password `password`, нужная база из таблицы или `lab3_graphql_development` → Test Connection. Для запуска удобно использовать встроенный терминал и команды выше. Сервер останавливается через Ctrl+C в его терминале.
