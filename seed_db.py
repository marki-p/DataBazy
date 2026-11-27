#!/usr/bin/env python3
import sys
import os

# If launched without a terminal (e.g. double-click in GUI file manager)
if not os.environ.get("IN_TERMINAL") and (not sys.stdin.isatty() or not sys.stdout.isatty()):
    os.environ["IN_TERMINAL"] = "1"
    import shutil
    if shutil.which("ghostty"):
        os.execvp("ghostty", ["ghostty", "-e", "/bin/bash", "-c", f"python3 '{os.path.abspath(__file__)}'; echo ''; read -p 'Натисніть Enter щоб закрити...'"])

# Auto-activate local virtual environment if run directly with system Python
if sys.prefix == getattr(sys, "base_prefix", sys.prefix):
    _project_dir = os.path.dirname(os.path.abspath(__file__))
    _venv_py = os.path.join(_project_dir, "venv", "bin", "python")
    if os.path.isfile(_venv_py):
        os.environ["VIRTUAL_ENV"] = os.path.join(_project_dir, "venv")
        os.environ["PATH"] = f"{os.path.join(_project_dir, 'venv', 'bin')}:{os.environ.get('PATH', '')}"
        os.execv(_venv_py, [_venv_py] + sys.argv)

import os
from my_project import create_app
from my_project.utils.db import db
from my_project.auth.domain.models import (
    Venue, Artist, Event, EventArtist, Seat, Ticket, Customer, Order, OrderItem, Payment
)
from datetime import datetime, time

def seed():
    app = create_app()
    with app.app_context():
        print(f"Connecting to database: {app.config['SQLALCHEMY_DATABASE_URI']}")
        try:
            db.create_all()
            print("Database tables created successfully.")
        except Exception as e:
            print(f"Error creating tables: {e}")
            return

        # Check if already seeded
        if Venue.query.first():
            print("Database already contains data, skipping seed.")
            return

        venues = [
            Venue(venue_id=1, name='НСК "Олімпійський"', city='Київ', address='вул. Велика Васильківська, 55', capacity=70000, contact_phone='+380445906696'),
            Venue(venue_id=2, name='Палац Спорту', city='Київ', address='Спортивна площа, 1', capacity=10000, contact_phone='+380442467405'),
            Venue(venue_id=3, name='Stereo Plaza', city='Київ', address='просп. Валерія Лобановського, 119', capacity=6000, contact_phone='+380442228040'),
            Venue(venue_id=4, name='Malevich Concert Arena', city='Львів', address='просп. В\'ячеслава Чорновола, 2', capacity=1400, contact_phone='+380978107000'),
            Venue(venue_id=5, name='Львівська національна опера', city='Львів', address='просп. Свободи, 28', capacity=1000, contact_phone='+380322356586'),
            Venue(venue_id=6, name='!FESTrepublic', city='Львів', address='вул. Старознесенська, 24-26', capacity=3000, contact_phone='+380673107386'),
            Venue(venue_id=7, name='Одеська національна опера', city='Одеса', address='пров. Чайковського, 1', capacity=1600, contact_phone='+380487801509'),
            Venue(venue_id=8, name='Зелений театр', city='Одеса', address='парк ім. Т. Г. Шевченка', capacity=2000, contact_phone='+380487968635'),
            Venue(venue_id=9, name='Палац Студентів ДНУ', city='Дніпро', address='пл. Шевченка, 1', capacity=1200, contact_phone='+380567448232'),
            Venue(venue_id=10, name='ККЗ "Україна"', city='Харків', address='вул. Сумська, 35', capacity=1780, contact_phone='+380577050821'),
        ]
        db.session.add_all(venues)
        db.session.commit()

        artists = [
            Artist(artist_id=1, name='Океан Ельзи', genre='Рок', country='Україна', description='Культовий український рок-гурт на чолі зі Святославом Вакарчуком'),
            Artist(artist_id=2, name='The Hardkiss', genre='Прогресив-поп / Рок', country='Україна', description='Популярний український рок-гурт Юлії Саніної'),
            Artist(artist_id=3, name='Антитіла', genre='Поп-рок', country='Україна', description='Відомий український поп-рок гурт Тараса Тополі'),
            Artist(artist_id=4, name='Kalush Orchestra', genre='Фолк-хіп-хоп', country='Україна', description='Переможці пісенного конкурсу Євробачення-2022'),
            Artist(artist_id=5, name='Бумбокс', genre='Фанк / Хіп-хоп / Рок', country='Україна', description='Український фанк-рок гурт Андрія Хливнюка'),
            Artist(artist_id=6, name='Жадан і Собаки', genre='Рок / Ска-панк', country='Україна', description='Харківський ска-панк гурт Сергія Жадана'),
            Artist(artist_id=7, name='Jamala', genre='Соул / Джаз / Поп', country='Україна', description='Переможниця Євробачення-2016, народна артистка України'),
            Artist(artist_id=8, name='Jerry Heil', genre='Інді-поп', country='Україна', description='Українська співачка, авторка пісень та фіналістка Євробачення-2024'),
            Artist(artist_id=9, name='Без Обмежень', genre='Рок', country='Україна', description='Український рок-гурт Сергія Танчинця'),
            Artist(artist_id=10, name='Один в каное', genre='Інді-поп', country='Україна', description='Львівський інді-гурт із виразним акустичним звучанням'),
        ]
        db.session.add_all(artists)
        db.session.commit()

        customers = [
            Customer(customer_id=1, first_name='Маркіян', last_name='Пирч', email='markiian.pyrch@gmail.com', phone='+380671112233', created_at=datetime(2026, 9, 1, 10, 0)),
            Customer(customer_id=2, first_name='Олена', last_name='Коваленко', email='o.kovalenko@ukr.net', phone='+380502223344', created_at=datetime(2026, 9, 2, 11, 15)),
            Customer(customer_id=3, first_name='Іван', last_name='Шевченко', email='i.shevchenko@gmail.com', phone='+380933334455', created_at=datetime(2026, 9, 3, 12, 30)),
            Customer(customer_id=4, first_name='Надія', last_name='Бондар', email='nadiya.bondar@meta.ua', phone='+380674445566', created_at=datetime(2026, 9, 5, 14, 0)),
            Customer(customer_id=5, first_name='Андрій', last_name='Мельник', email='andriy.melnyk@gmail.com', phone='+380955556677', created_at=datetime(2026, 9, 6, 15, 20)),
            Customer(customer_id=6, first_name='Софія', last_name='Ткачук', email='s.tkachuk@ukr.net', phone='+380636667788', created_at=datetime(2026, 9, 8, 16, 40)),
            Customer(customer_id=7, first_name='Максим', last_name='Кравченко', email='m.kravchenko@gmail.com', phone='+380977778899', created_at=datetime(2026, 9, 10, 17, 50)),
            Customer(customer_id=8, first_name='Юлія', last_name='Бойко', email='yulia.boyko@icloud.com', phone='+380998889900', created_at=datetime(2026, 9, 12, 18, 10)),
            Customer(customer_id=9, first_name='Денис', last_name='Поліщук', email='denys.polishchuk@gmail.com', phone='+380689990011', created_at=datetime(2026, 9, 15, 19, 0)),
            Customer(customer_id=10, first_name='Вікторія', last_name='Лисенко', email='v.lysenko@ukr.net', phone='+380930001122', created_at=datetime(2026, 9, 18, 20, 30)),
        ]
        db.session.add_all(customers)
        db.session.commit()

        seats = [
            Seat(seat_id=1, venue_id=2, sector_name='Партер', row_num=1, seat_number=1),
            Seat(seat_id=2, venue_id=2, sector_name='Партер', row_num=1, seat_number=2),
            Seat(seat_id=3, venue_id=2, sector_name='Партер', row_num=2, seat_number=1),
            Seat(seat_id=4, venue_id=2, sector_name='Сектор А', row_num=5, seat_number=10),
            Seat(seat_id=5, venue_id=2, sector_name='Фан-зона 1', row_num=None, seat_number=None),
            Seat(seat_id=6, venue_id=3, sector_name='Фан-зона', row_num=None, seat_number=None),
            Seat(seat_id=7, venue_id=3, sector_name='VIP-балкон', row_num=1, seat_number=5),
            Seat(seat_id=8, venue_id=4, sector_name='Фан-зона', row_num=None, seat_number=None),
            Seat(seat_id=9, venue_id=4, sector_name='VIP-стіл', row_num=2, seat_number=4),
            Seat(seat_id=10, venue_id=5, sector_name='Партер', row_num=3, seat_number=12),
            Seat(seat_id=11, venue_id=5, sector_name='Партер', row_num=3, seat_number=13),
            Seat(seat_id=12, venue_id=5, sector_name='Бельєтаж', row_num=1, seat_number=7),
            Seat(seat_id=13, venue_id=6, sector_name='Головний зал', row_num=None, seat_number=None),
            Seat(seat_id=14, venue_id=7, sector_name='Ложа бенуару', row_num=1, seat_number=2),
            Seat(seat_id=15, venue_id=8, sector_name='Амфітеатр', row_num=4, seat_number=15),
        ]
        db.session.add_all(seats)
        db.session.commit()

        events = [
            Event(event_id=1, venue_id=2, title='Океан Ельзи: Великий сольний концерт', event_type='Концерт', start_datetime=datetime(2026, 11, 15, 19, 0), end_datetime=datetime(2026, 11, 15, 22, 30), age_restriction=0, description='Благодійний стадіонний концерт на підтримку ЗСУ'),
            Event(event_id=2, venue_id=3, title='The Hardkiss: Нове шоу "Залізна ластівка"', event_type='Концерт', start_datetime=datetime(2026, 11, 20, 20, 0), end_datetime=datetime(2026, 11, 20, 23, 0), age_restriction=12, description='Презентація нового альбому та світлове рок-шоу'),
            Event(event_id=3, venue_id=4, title='Антитіла: Stand By Ukraine Tour', event_type='Концерт', start_datetime=datetime(2026, 11, 25, 19, 30), end_datetime=datetime(2026, 11, 25, 22, 0), age_restriction=6, description='Великий концерт гурту Антитіла у Львові'),
            Event(event_id=4, venue_id=6, title='Kalush Orchestra: Етно-рейв', event_type='Фестиваль', start_datetime=datetime(2026, 12, 5, 18, 0), end_datetime=datetime(2026, 12, 5, 23, 0), age_restriction=16, description='Фестиваль сучасної етнічної та хіп-хоп музики'),
            Event(event_id=5, venue_id=5, title='Jamala: Симфонічний вечір у Львівській опері', event_type='Концерт', start_datetime=datetime(2026, 12, 10, 19, 0), end_datetime=datetime(2026, 12, 10, 21, 30), age_restriction=0, description='Авторська програма Джамали у супроводі симфонічного оркестру'),
            Event(event_id=6, venue_id=2, title='Бумбокс: Дронопад Tour', event_type='Концерт', start_datetime=datetime(2026, 12, 18, 19, 0), end_datetime=datetime(2026, 12, 18, 22, 0), age_restriction=14, description='Великий благодійний збір та концерт гурту Бумбокс'),
            Event(event_id=7, venue_id=4, title='Жадан і Собаки: Рок-дебош', event_type='Концерт', start_datetime=datetime(2026, 12, 22, 20, 0), end_datetime=datetime(2026, 12, 22, 23, 0), age_restriction=18, description='Енергійний панк-рок концерт Сергія Жадана'),
            Event(event_id=8, venue_id=5, title='Один в каное: Акустичний різдвяний вечір', event_type='Концерт', start_datetime=datetime(2027, 1, 8, 19, 0), end_datetime=datetime(2027, 1, 8, 21, 30), age_restriction=0, description='Затишний камерний акустичний концерт'),
            Event(event_id=9, venue_id=7, title='Без Обмежень: Разом до перемоги', event_type='Концерт', start_datetime=datetime(2027, 1, 15, 19, 0), end_datetime=datetime(2027, 1, 15, 21, 45), age_restriction=0, description='Масштабний сольний виступ гурту в Одесі'),
            Event(event_id=10, venue_id=8, title='Jerry Heil: Вечір української мелодії', event_type='Концерт', start_datetime=datetime(2027, 1, 22, 19, 0), end_datetime=datetime(2027, 1, 22, 21, 30), age_restriction=6, description='Сольний концерт Джеррі Хейл на морському узбережжі'),
        ]
        db.session.add_all(events)
        db.session.commit()

        event_artists = [
            EventArtist(event_id=1, artist_id=1, performance_time=time(19, 30), is_headliner=True),
            EventArtist(event_id=1, artist_id=8, performance_time=time(19, 0), is_headliner=False),
            EventArtist(event_id=2, artist_id=2, performance_time=time(20, 0), is_headliner=True),
            EventArtist(event_id=3, artist_id=3, performance_time=time(19, 30), is_headliner=True),
            EventArtist(event_id=4, artist_id=4, performance_time=time(19, 0), is_headliner=True),
            EventArtist(event_id=4, artist_id=8, performance_time=time(20, 30), is_headliner=False),
            EventArtist(event_id=5, artist_id=7, performance_time=time(19, 0), is_headliner=True),
            EventArtist(event_id=6, artist_id=5, performance_time=time(19, 0), is_headliner=True),
            EventArtist(event_id=7, artist_id=6, performance_time=time(20, 0), is_headliner=True),
            EventArtist(event_id=8, artist_id=10, performance_time=time(19, 0), is_headliner=True),
            EventArtist(event_id=9, artist_id=9, performance_time=time(19, 0), is_headliner=True),
            EventArtist(event_id=10, artist_id=8, performance_time=time(19, 0), is_headliner=True),
        ]
        db.session.add_all(event_artists)
        db.session.commit()

        tickets = [
            Ticket(ticket_id=1, event_id=1, seat_id=1, price=1200.00, status='SOLD', barcode='TCK-OE-2026-001'),
            Ticket(ticket_id=2, event_id=1, seat_id=2, price=1200.00, status='SOLD', barcode='TCK-OE-2026-002'),
            Ticket(ticket_id=3, event_id=1, seat_id=3, price=1100.00, status='SOLD', barcode='TCK-OE-2026-003'),
            Ticket(ticket_id=4, event_id=1, seat_id=4, price=850.00, status='AVAILABLE', barcode='TCK-OE-2026-004'),
            Ticket(ticket_id=5, event_id=1, seat_id=5, price=600.00, status='AVAILABLE', barcode='TCK-OE-2026-005'),
            Ticket(ticket_id=6, event_id=2, seat_id=6, price=750.00, status='SOLD', barcode='TCK-HK-2026-001'),
            Ticket(ticket_id=7, event_id=2, seat_id=7, price=1800.00, status='SOLD', barcode='TCK-HK-2026-002'),
            Ticket(ticket_id=8, event_id=3, seat_id=8, price=700.00, status='SOLD', barcode='TCK-AT-2026-001'),
            Ticket(ticket_id=9, event_id=3, seat_id=9, price=2200.00, status='SOLD', barcode='TCK-AT-2026-002'),
            Ticket(ticket_id=10, event_id=5, seat_id=10, price=1500.00, status='SOLD', barcode='TCK-JM-2026-001'),
            Ticket(ticket_id=11, event_id=5, seat_id=11, price=1500.00, status='SOLD', barcode='TCK-JM-2026-002'),
            Ticket(ticket_id=12, event_id=5, seat_id=12, price=950.00, status='RESERVED', barcode='TCK-JM-2026-003'),
            Ticket(ticket_id=13, event_id=6, seat_id=13, price=800.00, status='SOLD', barcode='TCK-BB-2026-001'),
            Ticket(ticket_id=14, event_id=7, seat_id=14, price=1300.00, status='AVAILABLE', barcode='TCK-JS-2026-001'),
            Ticket(ticket_id=15, event_id=8, seat_id=15, price=650.00, status='AVAILABLE', barcode='TCK-OC-2026-001'),
        ]
        db.session.add_all(tickets)
        db.session.commit()

        orders = [
            Order(order_id=1, customer_id=1, order_date=datetime(2026, 10, 15, 14, 20), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=2400.00, order_status='PAID'),
            Order(order_id=2, customer_id=2, order_date=datetime(2026, 10, 16, 11, 5), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=1100.00, order_status='PAID'),
            Order(order_id=3, customer_id=3, order_date=datetime(2026, 10, 18, 16, 45), delivery_method='COURIER', delivery_cost=120.00, delivery_address='м. Київ, вул. Хрещатик, 15, кв. 42', total_amount=870.00, order_status='PAID'),
            Order(order_id=4, customer_id=4, order_date=datetime(2026, 10, 19, 9, 30), delivery_method='NOVA_POSHTA', delivery_cost=80.00, delivery_address='м. Львів, Відділення №15', total_amount=1880.00, order_status='PAID'),
            Order(order_id=5, customer_id=5, order_date=datetime(2026, 10, 20, 18, 10), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=700.00, order_status='PAID'),
            Order(order_id=6, customer_id=6, order_date=datetime(2026, 10, 21, 12, 15), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=2200.00, order_status='PAID'),
            Order(order_id=7, customer_id=7, order_date=datetime(2026, 10, 22, 15, 50), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=3000.00, order_status='PAID'),
            Order(order_id=8, customer_id=8, order_date=datetime(2026, 10, 23, 20, 0), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=950.00, order_status='PENDING'),
            Order(order_id=9, customer_id=9, order_date=datetime(2026, 10, 24, 10, 40), delivery_method='ELECTRONIC', delivery_cost=0.00, delivery_address=None, total_amount=800.00, order_status='PAID'),
            Order(order_id=10, customer_id=10, order_date=datetime(2026, 10, 25, 17, 25), delivery_method='NOVA_POSHTA', delivery_cost=80.00, delivery_address='м. Одеса, Відділення №4', total_amount=1380.00, order_status='CANCELLED'),
        ]
        db.session.add_all(orders)
        db.session.commit()

        order_items = [
            OrderItem(order_item_id=1, order_id=1, ticket_id=1, unit_price=1200.00),
            OrderItem(order_item_id=2, order_id=1, ticket_id=2, unit_price=1200.00),
            OrderItem(order_item_id=3, order_id=2, ticket_id=3, unit_price=1100.00),
            OrderItem(order_item_id=4, order_id=3, ticket_id=6, unit_price=750.00),
            OrderItem(order_item_id=5, order_id=4, ticket_id=7, unit_price=1800.00),
            OrderItem(order_item_id=6, order_id=5, ticket_id=8, unit_price=700.00),
            OrderItem(order_item_id=7, order_id=6, ticket_id=9, unit_price=2200.00),
            OrderItem(order_item_id=8, order_id=7, ticket_id=10, unit_price=1500.00),
            OrderItem(order_item_id=9, order_id=7, ticket_id=11, unit_price=1500.00),
            OrderItem(order_item_id=10, order_id=8, ticket_id=12, unit_price=950.00),
            OrderItem(order_item_id=11, order_id=9, ticket_id=13, unit_price=800.00),
        ]
        db.session.add_all(order_items)
        db.session.commit()

        payments = [
            Payment(payment_id=1, order_id=1, payment_date=datetime(2026, 10, 15, 14, 22, 10), amount=2400.00, payment_method='CARD', payment_status='SUCCESS', transaction_reference='PAY-20261015-00129'),
            Payment(payment_id=2, order_id=2, payment_date=datetime(2026, 10, 16, 11, 6, 45), amount=1100.00, payment_method='APPLE_PAY', payment_status='SUCCESS', transaction_reference='PAY-20261016-00431'),
            Payment(payment_id=3, order_id=3, payment_date=datetime(2026, 10, 18, 16, 47, 0), amount=870.00, payment_method='PRIVAT24', payment_status='SUCCESS', transaction_reference='PAY-20261018-00912'),
            Payment(payment_id=4, order_id=4, payment_date=datetime(2026, 10, 19, 9, 32, 15), amount=1880.00, payment_method='GOOGLE_PAY', payment_status='SUCCESS', transaction_reference='PAY-20261019-01104'),
            Payment(payment_id=5, order_id=5, payment_date=datetime(2026, 10, 20, 18, 12, 0), amount=700.00, payment_method='CARD', payment_status='SUCCESS', transaction_reference='PAY-20261020-01588'),
            Payment(payment_id=6, order_id=6, payment_date=datetime(2026, 10, 21, 12, 17, 30), amount=2200.00, payment_method='PRIVAT24', payment_status='SUCCESS', transaction_reference='PAY-20261021-02041'),
            Payment(payment_id=7, order_id=7, payment_date=datetime(2026, 10, 22, 15, 52, 10), amount=3000.00, payment_method='CARD', payment_status='SUCCESS', transaction_reference='PAY-20261022-02619'),
            Payment(payment_id=8, order_id=8, payment_date=datetime(2026, 10, 23, 20, 2, 0), amount=950.00, payment_method='CARD', payment_status='PENDING', transaction_reference='PAY-20261023-03102'),
            Payment(payment_id=9, order_id=9, payment_date=datetime(2026, 10, 24, 10, 42, 20), amount=800.00, payment_method='APPLE_PAY', payment_status='SUCCESS', transaction_reference='PAY-20261024-03541'),
            Payment(payment_id=10, order_id=10, payment_date=datetime(2026, 10, 25, 17, 28, 0), amount=1380.00, payment_method='CARD', payment_status='FAILED', transaction_reference='PAY-20261025-03998'),
        ]
        db.session.add_all(payments)
        db.session.commit()

        print("113 test records inserted successfully into database!")

if __name__ == "__main__":
    seed()
