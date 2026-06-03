# Схемы коллекций
## Заказы
Схема коллекции orders
```
orders:
- id: ObjectId
- user_id: ObjectId
- processed_at: ISODate
- items: [
    {
        product_id: ObjectId
        name: string
        quantity: int
        price: Decimal128
    }
]
- status: string
- total_price: Decimal128
- geo_zone: string
```

Предлагаю использовать стратегию шардирования по user_id:
1. Позволит равномерно распределить нагрузку между шардами
2. Большая часть операций опирается на user_id (поиск заказов пользователя, создание новых заказов), что обеспечит высокую производительность
# { "user_id" : "hashed" }

## Продукты
Схема коллекции products
```
products:
- id: ObjectId
- name: string
- description: string
- category: string
- price: Decimal128
- stock: [
    {
        warehouse_id: ObjectId
        geo_zone: string
        quantity: int
    }
]
```
Предлагаю использовать стратегию шардирования по комбинации category и id:
1. Категория может быть популярным атрибутом для запросов (поиск продуктов по категории), что обеспечит эффективное распределение данных
2. Комбинация с product_id позволит избежать проблем с "горячими" категориями, обеспечив более равномерное распределение данных между шардами
# { category: 1, id: "hashed" }

Так же предлагаю создать индексы:
1. По категории и цене для оптимизации запросов по фильтрации продуктов (category, price)
2. А так же по id для оптимизации запросов по конкретному продукту (id)


## Корзины
Схема коллекции carts
```
carts:
- id: ObjectId
- owner_key: string # "user:user_id" for auth users, "session:session_id" for guests
- user_id: ObjectId
- session_id: string
- items: [
    {
        product_id: ObjectId
        quantity: int
    }
]
- status: string // "active" | "ordered" | "abandoned"
- updated_at: ISODate
- created_at: ISODate
- expires_at: ISODate
```

Предлагаю использовать стратегию шардирования по owner_key:
1. owner_key является уникальным идентификатором для каждой корзины, что обеспечивает равномерное распределение данных между шардами
2. Большая часть операций с корзинами будет основываться на owner_key (поиск корзины по пользователю или сессии), что обеспечит высокую производительность при выполнении запросов
# { "owner_key" : "hashed" }


