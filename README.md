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

## How it's built

| Layer | Stack |
|---|---|
| API | NestJS, TypeScript |
| Database | PostgreSQL, with migrations |
| Seat holds and cache | Redis |
| Background jobs | RabbitMQ |
| Tests | Vitest, Supertest |

## Design decisions

- **The database guards the seats.** Locks and constraints in PostgreSQL stop a double sale, not checks in application code.
- **Holds expire on their own.** A hold is a Redis key with a time limit, so there is no cleanup job.
- **Slow work happens later.** Emails and PDF tickets go through a queue, so paying stays fast.
- **Every payment is idempotent.** A repeated request returns the first result instead of charging again.

## Run it

You need Node 24 and Docker.

```sh
cp .env.example .env
docker compose up -d
npm install
npm run start:dev
```

The API runs on http://localhost:3000.

## Tests

```sh
npm test
npm run test:e2e
```
