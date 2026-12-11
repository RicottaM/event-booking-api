# Database

Source of truth: [`prisma/schema.prisma`](../prisma/schema.prisma).

```mermaid
erDiagram
    users ||--o{ events : organizes
    users ||--o{ orders : places
    events ||--o{ seats : has
    events ||--o{ orders : "sold through"
    orders ||--o{ seat_orders : contains
    seats ||--o{ seat_orders : "requested in"
    orders ||--o{ payments : "paid by"
    orders ||--o{ tickets : issues
    seats ||--o| tickets : "sold as"

    users {
        uuid id PK
        text email UK
        text password_hash
        text name
        role role
        timestamptz created_at
        timestamptz updated_at
    }

    events {
        uuid id PK
        uuid organizer_id FK
        text title
        text description
        text venue
        timestamptz starts_at
        event_status status
        timestamptz created_at
        timestamptz updated_at
    }

    seats {
        uuid id PK
        uuid event_id FK
        text section
        text row
        int number
        int price_cents
    }

    orders {
        uuid id PK
        uuid user_id FK
        uuid event_id FK
        order_status status
        int total_cents
        char currency
        text idempotency_key "unique per user"
        timestamptz created_at
        timestamptz updated_at
        timestamptz paid_at
    }

    seat_orders {
        uuid id PK
        uuid order_id FK
        uuid seat_id FK
        int price_cents "price snapshot"
    }

    payments {
        uuid id PK
        uuid order_id FK
        text provider
        text provider_payment_id "unique per provider"
        payment_status status
        int amount_cents
        timestamptz created_at
        timestamptz updated_at
    }

    tickets {
        uuid id PK
        uuid order_id FK
        uuid seat_id FK,UK "one ticket per seat"
        text code UK
        timestamptz issued_at
    }
```
