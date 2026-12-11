# Event Booking API

An API for selling tickets to events. Organizers create events, customers pick seats and pay.

The interesting part is what happens when many people want the same seat at the same moment.

## What it does

-  Organizers create events with a seat map
-  Customers browse events and see which seats are free
-  A chosen seat is held for 10 minutes, then released if unpaid
-  Two people can never buy the same seat
-  Payment webhooks can arrive twice without confirming an order twice
-  The ticket arrives by email after payment, without making the customer wait
-  The seat map updates live when someone else takes a seat

## How it's built

| Layer | Stack |
|---|---|
| API | NestJS, TypeScript |
| Database | PostgreSQL, Prisma, migrations |
| Seat holds, cache, pub/sub | Redis |
| Background jobs | RabbitMQ |
| Live seat map | Server-Sent Events |
| Tests | Vitest, Supertest |

The data model and its diagram: [docs/database.md](docs/database.md).

## How a purchase works

1. The customer picks seats on the map. Nothing is locked yet.
2. They press **Order**. All chosen seats are held in Redis at once, or none are.
3. An order is created as `PENDING` and the customer has 10 minutes to pay.
4. The payment is confirmed, the order becomes `PAID`, and one ticket is issued per seat.
5. The ticket is emailed from a background job.

If the customer does not pay in time, the hold expires, the order becomes `EXPIRED`, and the seats go back on sale.

## Design decisions

### Seats are held at checkout, not on click

Holding a seat the moment someone clicks it means people who are only browsing, or bots, can lock half the hall without buying anything. So choosing seats is free, and the hold starts when the customer presses **Order**. The live seat map makes up for it: a seat someone else is paying for turns grey right away, so a conflict at checkout is rare.

### Two layers stop a double sale

- **Redis rejects conflicts fast.** A hold is `SET seat:<id> <order> NX EX 600`: only the first request gets the key, and the key expires on its own, so there is no cleanup job.
- **PostgreSQL is the final guard.** A ticket's `seat_id` is unique. Even if the code had a bug, the database refuses a second ticket for the same seat.

### Wanting a seat and owning it are different things

`seat_orders` records which seats an order asked for. One seat can appear in many orders over time: expired, cancelled, paid. `tickets` records that a seat was sold, and there is at most one per seat. Only the second can carry the uniqueness rule, so they are separate tables.

### Retries never charge twice

- Creating an order takes an idempotency key, unique per user. Sending the same request again returns the first order.
- A payment is unique per provider and provider payment ID, so a webhook delivered twice is recorded once.

### Money is an integer

Prices are stored in minor units (grosze, cents) as integers. Floating point cannot represent `0.10` exactly, and money must add up. Each order keeps a copy of the price it was sold at, so changing a seat's price later does not change past orders.

### Live updates use SSE, not WebSockets

Seat changes flow one way, from the server to everyone viewing the map. Actions such as ordering go through REST, which already handles auth, validation and idempotency. Server-Sent Events fit that: plain HTTP, built-in reconnect, and missed events can be replayed with `Last-Event-ID`. With several API instances, Redis Pub/Sub carries each change to every instance.

WebSockets are kept for the one feature that needs both directions: showing that someone else is looking at a seat right now.

### Seats belong to an event, not a venue

The same physical seat is sold separately for every event, often at a different price and in a different layout. So each event owns its seats. Venue templates can come later.

### Migrations are read before they run

Prisma turns a rename into `DROP TABLE` plus `CREATE TABLE`, which would delete data in production. Renames are written by hand as `ALTER TABLE ... RENAME`, and every generated migration is reviewed before it is applied.

## Run it

You need Node 24 and Docker.

```sh
cp .env.example .env
docker compose up -d
npm install
npx prisma migrate deploy
npx prisma generate
npm run start:dev
```

The API runs on http://localhost:3000. RabbitMQ's dashboard is at http://localhost:15672.

## Tests

```sh
npm test
npm run test:e2e
```
