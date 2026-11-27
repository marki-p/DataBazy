# Concert.ua — база даних і REST API

Бекенд квиткового сервісу в дусі concert.ua: майданчики, події, артисти, місця, квитки, клієнти, замовлення й оплати. Схема з 10 таблиць живе в MySQL (`concert_ua_db`), поверх неї працює Flask + Flask-SQLAlchemy з шарами `route → controller → service → DAO`. Якщо MySQL не запущений, застосунок мовчки переходить на SQLite, і саме там більшість сюрпризів.

![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-3.x-000000?logo=flask)
![SQLAlchemy](https://img.shields.io/badge/Flask--SQLAlchemy-3.1-D71F00)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-fallback-003B57?logo=sqlite)

[Бекенд](#як-влаштований-бекенд) · [Схема БД](#схема-бд) · [Чому так](#чому-зроблено-саме-так) · [REST API](#rest-api) · [Індекси](#індекси-та-запити) · [Запуск](#запуск-і-тести) · [Крайні випадки](#крайні-випадки) · [Борг](#що-не-робилося-свідомо-і-де-є-борг)

## Як влаштований бекенд

### Шлях запиту

Увесь код API лежить у `my_project/auth/` (попри назву, нічого не автентифікує) і розкладений по папках `route/`, `controller/`, `service/`, `dao/` і `domain/`. `create_app()` читає конфіг, накладає поверх нього `config_override` (так роблять тести), ініціалізує `db` і реєструє два blueprint-и: `ui_bp` з коренем `/` і `api_bp` з префіксом `/api`. У [`routes.py`](my_project/auth/route/routes.py) хелпер `register_crud()` вішає на кожну сутність п'ять стандартних маршрутів. Контролери створюються один раз при імпорті, разом із сервісами й DAO. Стану вони не тримають і працюють через глобальну `db.session`.

Для `GET /api/venues/2` Flask викликає `VenueController.find_by_id(entity_id=2)`, успадкований від `GeneralController`. Той передає id у `VenueService`, сервіс — у `VenueDAO`, а DAO робить `db.session.get(Venue, 2)`. Сервіс перетворює модель на словник через `to_dto()`, контролер віддає `jsonify` з кодом 200 або `{"error": "Resource not found"}` з 404. Контролер знає про HTTP, сервіс про DTO, DAO про сесію.

Перш ніж щось міняти, варто знати три речі. `GeneralService.create` робить `self.dao.model(**data)`, тобто JSON іде прямо в конструктор моделі: зайве поле дасть 400, а типи ніхто не конвертує, тож дата потрапляє в колонку `DateTime` рядком. `GeneralDAO.update` пропускає поля первинного ключа, тому зміна `venue_id` через PUT мовчки ігнорується. А `delete` не обгорнутий у `try`, і `IntegrityError` при видаленні повертається HTML-сторінкою 500.

### DTOModelMixin

[`to_dto()`](my_project/auth/domain/models.py#L8-L18) проходить по `self.__table__.columns`, а не по relationship-ах. Тому в JSON немає вкладених об'єктів, не спрацьовують lazy-завантаження і не буде рекурсії між `Venue.events` і `Event.venue`. Ключі збігаються з назвами колонок, дати йдуть через `isoformat()`, а `Decimal` стає `float`, бо `jsonify` його не серіалізує.

### Як config.py вибирає базу

[`load_config()`](my_project/utils/config.py) бере `config/app.yml` і вибирає базу в такому порядку:

| Умова | `SQLALCHEMY_DATABASE_URI` |
|---|---|
| задано `DATABASE_URL` | цей рядок як є |
| `USE_SQLITE=1` | `sqlite:///concert_ua.db` |
| на `host:port` з `app.yml` щось слухає (таймаут 0,5 с) | `mysql+pymysql://...` |
| інакше | `sqlite:///concert_ua.db` |

Перевірка MySQL — це лише `socket.connect_ex()` на порт. Вона не логіниться і не дивиться, чи існує `concert_ua_db`. Якщо MySQL запущений, а бази немає або пароль не той, застосунок вибере MySQL, стартує і впаде тільки на першому запиті з `1049 Unknown database` чи `1045 Access denied`. На SQLite він тоді вже не перейде, бо рішення ухвалюється один раз у `create_app()`.

Зворотна ситуація підступніша. Коли MySQL вимкнений, фолбек відбувається без попередження: `app.py` друкує адресу сервера, але не URI бази. Можна довго правити дані в Workbench і не розуміти, чому API їх не бачить, а він увесь час працює з SQLite. URI видно тільки у виводі `seed_db.py`.

Сам файл лежить не в корені: Flask-SQLAlchemy 3 рахує відносні шляхи `sqlite:///` від `instance_path`, тож база завжди в `instance/concert_ua.db`. Її схема будується з `models.py` через `db.create_all()`, а не з `data.sql`. І проба порту виконується при кожному `create_app()`, навіть у тестах, бо `config_override` накладається вже після неї.

## Схема БД

```mermaid
erDiagram
  venues ||--o{ events : "проводить"
  venues ||--o{ seats : "має"
  events ||--o{ event_artists : "лайнап"
  artists ||--o{ event_artists : "виступає"
  events ||--o{ tickets : "продає"
  seats ||--o{ tickets : "місце"
  customers ||--o{ orders : "оформлює"
  orders ||--o{ order_items : "містить"
  tickets ||--o| order_items : "продано в"
  orders ||--o{ payments : "оплата"
  event_artists {
    int event_id PK, FK
    int artist_id PK, FK
  }
```

<p align="center">
  <img src="docs/img/eer-diagram.png" alt="EER-діаграма concert_ua_db" width="850"><br>
  <sub>EER-діаграма з MySQL Workbench</sub>
</p>

| Таблиця | Рядків | Що зберігає |
|---|---:|---|
| `venues` / `artists` | 10 / 10 | майданчики, виконавці |
| `events` / `event_artists` | 10 / 12 | афіша і лайнап (M:M) |
| `seats` / `tickets` | 15 / 15 | місця залу і квитки на конкретну подію |
| `customers` / `orders` | 10 / 10 | покупці і замовлення з доставкою |
| `order_items` / `payments` | 11 / 10 | позиції замовлення, оплати |

<details>
<summary><b>Таблиці та поля (типи з data.sql)</b></summary>

Усі поля NOT NULL, крім позначених `?`, а `=` означає DEFAULT. Усі FK мають `ON UPDATE CASCADE`, тут вказано лише поведінку при видаленні.

| Таблиця | Поля | Ключі, індекси, каскади |
|---|---|---|
| `venues` | `venue_id` INT AI, `name` VARCHAR(150), `city` VARCHAR(100), `address` VARCHAR(255), `capacity` INT, `contact_phone` VARCHAR(30)? | PK; `idx_venues_city` |
| `artists` | `artist_id` INT AI, `name` VARCHAR(150), `genre` VARCHAR(100), `country` VARCHAR(100) = 'Україна', `description` TEXT? | PK |
| `events` | `event_id` INT AI, `venue_id` INT, `title` VARCHAR(200), `event_type` VARCHAR(50) = 'Концерт', `start_datetime`, `end_datetime` DATETIME, `age_restriction` INT = 0, `description` TEXT? | FK venue RESTRICT; `idx_events_start_datetime` |
| `event_artists` | `event_id` INT, `artist_id` INT, `performance_time` TIME?, `is_headliner` TINYINT(1) = 0 | PK `(event_id, artist_id)`; FK event CASCADE, artist RESTRICT |
| `seats` | `seat_id` INT AI, `venue_id` INT, `sector_name` VARCHAR(50), `row_num` INT?, `seat_number` INT? | FK venue CASCADE; `uq_seat_location` на всі чотири поля |
| `tickets` | `ticket_id` INT AI, `event_id` INT, `seat_id` INT, `price` DECIMAL(10,2), `status` ENUM(AVAILABLE, RESERVED, SOLD) = AVAILABLE, `barcode` VARCHAR(64) | FK event CASCADE, seat RESTRICT; `uq_ticket_barcode`, `uq_event_seat (event_id, seat_id)`, `idx_tickets_event_status` |
| `customers` | `customer_id` INT AI, `first_name`, `last_name` VARCHAR(50), `email` VARCHAR(120), `phone` VARCHAR(25), `created_at` TIMESTAMP = now | `uq_customer_email` |
| `orders` | `order_id` INT AI, `customer_id` INT, `order_date` DATETIME = now, `delivery_method` ENUM(ELECTRONIC, COURIER, NOVA_POSHTA), `delivery_cost`, `total_amount` DECIMAL(10,2) = 0, `delivery_address` VARCHAR(255)?, `order_status` ENUM(PENDING, PAID, CANCELLED) | FK customer RESTRICT; `idx_orders_customer_date` |
| `order_items` | `order_item_id` INT AI, `order_id` INT, `ticket_id` INT, `unit_price` DECIMAL(10,2) | FK order CASCADE, ticket RESTRICT; `uq_order_item_ticket` |
| `payments` | `payment_id` INT AI, `order_id` INT, `payment_date` DATETIME = now, `amount` DECIMAL(10,2), `payment_method` ENUM(CARD, APPLE_PAY, GOOGLE_PAY, PRIVAT24), `payment_status` ENUM(SUCCESS, FAILED, PENDING) = PENDING, `transaction_reference` VARCHAR(100) | FK order CASCADE; `uq_payment_reference` |

</details>

### Дві схеми: data.sql і models.py

Це найважливіший момент у проєкті. Схему описують два місця, і вони не збігаються: `data.sql` — джерело правди для MySQL, `models.py` — для SQLite і для будь-якої бази, створеної через `db.create_all()`.

| Що | `data.sql` | `models.py` |
|---|---|---|
| статуси, способи оплати й доставки | `ENUM` | `String` |
| `uq_seat_location`, `uq_event_seat` | є | немає |
| `payments.transaction_reference` | NOT NULL, UNIQUE | nullable, без UNIQUE |
| `payments.payment_status` | = 'PENDING' | без дефолту |
| чотири індекси `idx_*` | є | немає |
| дефолтний час створення | `CURRENT_TIMESTAMP` сервера | `utc_now()` у Python |

UNIQUE на `barcode`, `email` і `order_items.ticket_id` в ORM оголошені, тож працюють усюди. Решта обмежень є тільки в MySQL і тільки тоді, коли таблиці створив `data.sql`. А через `utc_now()` записи з API отримують час в UTC, тоді як дефолти MySQL — час сервера, і в змішаних даних можлива різниця на кілька годин.

> [!IMPORTANT]
> Яка схема опиниться в MySQL, залежить від порядку ініціалізації. Якщо спершу імпортувати `data.sql`, `seed_db.py` нічого не змінить: `create_all()` не чіпає наявні таблиці, а seed пропускається, бо `venues` не порожня. Якщо ж запустити `seed_db.py` на порожній `concert_ua_db`, у MySQL з'явиться ORM-схема без `ENUM`, складених UNIQUE та індексів.

## Чому зроблено саме так

### Ціна копіюється в замовлення

`tickets.price` — поточна ціна, і вона може змінитися. Чек має лишатися таким, яким був у момент покупки, тому ціна копіюється в `order_items.unit_price`, а підсумок — у `orders.total_amount`. Формально це денормалізація, але без неї історія замовлень «пливла» б після кожної переоцінки. У `total_amount` входить доставка: замовлення 3 — квиток за 750 плюс кур'єр за 120, разом 870. Скасоване замовлення 10 не має позицій, бо квиток повернувся в продаж, а сума 1380 лишилася для історії. Узгодженість цих чисел зараз ніхто не перевіряє, API прийме будь-який `total_amount`.

### DECIMAL, а не float

Гроші зберігаються як `DECIMAL(10,2)`, щоб `SUM` і порівняння в MySQL рахувалися точно, без `0.1 + 0.2 != 0.3`. Але точність закінчується на межі API: `to_dto()` віддає `float`, і клієнт бачить `1200.0`. Для відображення це нормально, а рахувати суми на клієнті з цих чисел не варто. На SQLite точності немає взагалі, бо десяткового типу там немає, і SQLAlchemy про це попереджає.

### ENUM замість довідників

На початку `data.sql` є `DROP TABLE` для `transfers`, `seat_sectors`, `delivery_methods` і `cities` — залишки ранньої версії, де це були окремі таблиці. Я їх згорнув: місто стало рядком у `venues`, сектор — рядком у `seats`, статуси й способи доставки та оплати — `ENUM`. Значень мало, вони стабільні й без власних атрибутів, тож окрема таблиця давала лише зайвий JOIN. Ціна рішення — новий статус додається через `ALTER TABLE`. В ORM ці поля лишилися `String`, щоб схема створювалася в SQLite, і там проходить будь-яке значення.

### Складений ключ у event_artists

Первинний ключ лайнапу — `(event_id, artist_id)`, без окремого `id`. Так артист не потрапить двічі в одну подію без жодного додаткового UNIQUE, а InnoDB ще й зберігає рядки впорядкованими за `event_id`, тож лайнап події читається одним діапазоном. Мінус у тому, що `GeneralDAO.find_by_id(entity_id)` тут не підходить. Тому є окремі `find_by_composite_id` і `delete_by_composite_id`, а REST для цієї таблиці обмежений `GET`, `POST` і `DELETE /api/event-artists/<event_id>/<artist_id>`.

### RESTRICT у SQL і каскади в ORM

У DDL `RESTRICT` стоїть там, де видалення батька знищило б історію: майданчик з подіями, артист у лайнапі, місце з квитком, клієнт із замовленнями, квиток у замовленні. `CASCADE` — там, де дочірній рядок без батька не має сенсу: місця майданчика, лайнап і квитки події, позиції й оплати замовлення.

В ORM картина інша. Сім зв'язків, зокрема `Venue.events` і `Artist.event_artists`, мають `cascade="all, delete-orphan"`. SQLAlchemy сам видаляє дочірні об'єкти перед батьком, тож база ніколи не бачить батька з дітьми, і `RESTRICT` не спрацьовує. `DELETE /api/artists/8` поверне 200 і прибере артиста з трьох лайнапів, хоча `fk_ea_artist` задуманий саме щоб цьому завадити. Там, де каскаду немає (`Seat.tickets`, `Customer.orders`), SQLAlchemy пробує обнулити FK у дітей, упирається в `NOT NULL` і дає 500, тобто блокує видалення випадково. Правильно було б прибрати каскади там, де в DDL стоїть `RESTRICT`, і відповідати 409 на `IntegrityError`.

## REST API

| Метод | Шлях | Що робить |
|---|---|---|
| `GET`, `POST` | `/api/<resource>` | список, створення |
| `GET`, `PUT`, `DELETE` | `/api/<resource>/<id>` | запис, часткове оновлення, видалення |
| `GET`, `POST` | `/api/event-artists` | лайнапи, додати артиста |
| `DELETE` | `/api/event-artists/<event_id>/<artist_id>` | прибрати артиста з лайнапу |
| `GET` | `/api/venues/<id>/events`, `/api/customers/<id>/orders` | вибірки M:1 |
| `GET` | `/api/events/<id>/artists`, `/api/artists/<id>/events` | вибірки M:M |

`<resource>` — це `venues`, `artists`, `events`, `customers`, `seats`, `tickets`, `orders`, `order-items` або `payments`. Помилки мають вигляд `{"error": "..."}`, при 400 там сирий текст SQLAlchemy. Flask екранує кирилицю в `\uXXXX`, тому вивід нижче пропущено через `jq`. Дані взято з seed.

<details>
<summary><b>Артисти події (M:M)</b></summary>

```bash
curl -s localhost:5000/api/events/1/artists | jq 'map({artist_id, name, genre})'
```

```json
[
  { "artist_id": 1, "name": "Океан Ельзи", "genre": "Рок" },
  { "artist_id": 8, "name": "Jerry Heil", "genre": "Інді-поп" }
]
```

Без фільтра `jq` у кожному об'єкті будуть ще `country` і `description`.

</details>

<details>
<summary><b>Замовлення клієнта (M:1)</b></summary>

```bash
curl -s localhost:5000/api/customers/1/orders | jq
```

```json
[
  {
    "customer_id": 1,
    "delivery_address": null,
    "delivery_cost": 0.0,
    "delivery_method": "ELECTRONIC",
    "order_date": "2026-10-15T14:20:00",
    "order_id": 1,
    "order_status": "PAID",
    "total_amount": 2400.0
  }
]
```

</details>

<details>
<summary><b>Додавання в лайнап: MySQL проти SQLite</b></summary>

```bash
curl -s -X POST localhost:5000/api/event-artists \
  -H 'Content-Type: application/json' \
  -d '{"event_id": 2, "artist_id": 8, "performance_time": "20:30:00"}' | jq
```

На MySQL рядок часу проходить як є. На SQLite це 400 (скорочено):

```json
{
  "error": "(builtins.TypeError) SQLite Time type only accepts Python time objects as input. ..."
}
```

Без `performance_time` запит проходить на обох базах і повертає 201:

```json
{
  "artist_id": 8,
  "event_id": 2,
  "is_headliner": false,
  "performance_time": null
}
```

</details>

## Індекси та запити

Окрім ключів, `data.sql` створює чотири індекси. Зараз код використовує лише один, решта закладені під очевидні сценарії квиткового сервісу:

| Індекс | Під який запит | Хто використовує |
|---|---|---|
| `idx_orders_customer_date (customer_id, order_date DESC)` | історія замовлень, нові першими | `CustomerDAO.get_orders` |
| `idx_tickets_event_status (event_id, status)` | вільні квитки на подію | поки ніхто |
| `idx_events_start_datetime` | афіша за датою | поки ніхто |
| `idx_venues_city` | майданчики міста | поки ніхто |

Решту роблять ключі. InnoDB сам створює індекс під кожен FK без підхожого лівого префікса, тож M:1 `VenueDAO.get_events` (`WHERE venue_id = ?`) іде по індексу `fk_events_venue`. Дві M:M вибірки з [`daos.py`](my_project/auth/dao/daos.py) спираються на різні індекси:

```sql
-- EventDAO.get_artists
SELECT artists.* FROM artists JOIN event_artists USING (artist_id)
WHERE event_artists.event_id = ?;
-- ArtistDAO.get_events
SELECT events.* FROM events JOIN event_artists USING (event_id)
WHERE event_artists.artist_id = ?;
```

Перший фільтрує за `event_id`, першою колонкою PK, і читає діапазон кластерного індексу. Другий фільтрує за `artist_id`, другою колонкою PK, і без автоіндексу під `fk_ea_artist` сканував би всю таблицю зв'язків. У SQLite жодного з цих індексів немає, лише PK і три UNIQUE з ORM.

## Запуск і тести

Потрібні Python 3.10+ і, за бажанням, MySQL 8.

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

> [!WARNING]
> У `data.sql` злиплися частини лексем: `utf8mb4COLLATE`, `IFEXISTS`, `RESTRICTON`, `CASCADEON`, `DEFAULTNULL`, `SELECTtable_name`, дати `'2026-09-0514:00:00'` тощо. У такому вигляді MySQL його не виконає, пробіли треба повернути вручну. `seed_db.py` має ті самі дані й працює одразу.

**MySQL.** Виправте `data.sql`, перевірте доступи в `config/app.yml` і імпортуйте скрипт, він сам створить базу:

```bash
mysql -u root -p < data.sql
```

```bash
python app.py
```

**SQLite.** Змінну краще задати явно, щоб не залежати від того, чи випадково запущений MySQL:

```bash
export USE_SQLITE=1
```

```bash
python seed_db.py
```

```bash
python app.py
```

`seed_db.py` нічого не вставляє, якщо в `venues` вже є дані, тож щоб почати з нуля, видаліть `instance/concert_ua.db`.

**Тести.** Дев'ять тестів піднімають застосунок на `sqlite:///:memory:` з власним мінімальним набором даних і перевіряють CRUD майданчиків та чотири вибірки по зв'язках. Ні MySQL, ні `instance/concert_ua.db` вони не чіпають.

```bash
pytest -v
```

**Postman.** У `concert_ua.postman_collection.json` 13 запитів, `base_url` дорівнює `http://127.0.0.1:5000`. Запускайте по порядку, бо 1.5 видаляє майданчик 11, створений у 1.3. Запит 3.3 на SQLite дасть 400 через `performance_time`.

## Крайні випадки

Колонку SQLite я перевірив запитами до API на копії `instance/concert_ua.db`. Колонка MySQL описує схему з `data.sql` у strict-режимі, дефолтному для MySQL 8.

| Ситуація | MySQL | SQLite |
|---|---|---|
| дубль `customers.email` | 1062 → 400 | 400 |
| другий квиток на те саме місце й подію | 1062 → 400 | проходить |
| дубль фан-зони (`row_num`, `seat_number` = NULL) | проходить, NULL ≠ NULL | проходить |
| `tickets.status = "WHATEVER"` | 400 | проходить |
| від'ємна ціна, кінець події раніше за початок | проходить | проходить |
| оплата без `transaction_reference` | 1048 → 400 | проходить з `null` |
| неіснуючий `venue_id` у `seats` | 1452 → 400 | проходить |
| дата чи час рядком у POST | проходить | 400 |
| видалити артиста з лайнапів | 200 | 200 |
| видалити подію з проданими квитками | 1451 → 500 | 200, позиції замовлень висять |
| видалити майданчик з місцями або клієнта із замовленнями | 500 | 500 |

SQLite не перевіряє зовнішні ключі, бо в `db.py` не вмикається `PRAGMA foreign_keys = ON`. Звідси «висячі» `order_items` після видалення події.

<p align="center">
  <img src="docs/img/populated-tables.png" alt="Заповнені таблиці concert_ua_db" width="850"><br>
  <sub>Заповнені таблиці: 113 рядків у 10 таблицях</sub>
</p>

<p align="center">
  <img src="docs/img/query-verification.png" alt="Перевірка вибірок M:1 і M:M" width="850"><br>
  <sub>Контрольний підрахунок рядків і вибірки M:1 та M:M</sub>
</p>

## Що не робилося свідомо і де є борг

Свідомо за межами лаби лишилися автентифікація, покупка як транзакція (резерв → оплата → `SOLD`), пагінація й фільтри, тригери, представлення та процедури. Фронтенду немає, корінь `/` віддає JSON зі списком ендпоінтів.

Найбільший борг — дві схеми. Їх треба звести до одного джерела: перенести обмеження й індекси в `models.py` через `UniqueConstraint`, `Index` і `db.Enum`, а DDL генерувати міграціями Alembic. Заодно узгодити каскади в ORM з `RESTRICT` у DDL і ввімкнути `PRAGMA foreign_keys` для SQLite.

Валідації немає ні в базі, ні в коді: не перевіряються дати, суми, статуси і те, що місце квитка належить майданчику його події. У seed-даних квитки 13–15 якраз прив'язані до місць з інших майданчиків. Обробку помилок теж треба доробити: `delete` повертає HTML 500, а 400 показує клієнту сирий SQL. З дрібниць: пароль MySQL лежить відкрито в `config/app.yml`, `setup.py` посилається на `app:main`, якого немає, а квитки, замовлення й оплати поки без тестів.
