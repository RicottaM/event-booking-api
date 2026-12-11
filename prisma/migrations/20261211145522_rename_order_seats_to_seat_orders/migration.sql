-- Rename order_seats to seat_orders without losing data.
-- Prisma would generate DROP TABLE + CREATE TABLE for this, so it is written by hand.

ALTER TABLE "order_seats" RENAME TO "seat_orders";

ALTER TABLE "seat_orders" RENAME CONSTRAINT "order_seats_pkey" TO "seat_orders_pkey";
ALTER TABLE "seat_orders" RENAME CONSTRAINT "order_seats_order_id_fkey" TO "seat_orders_order_id_fkey";
ALTER TABLE "seat_orders" RENAME CONSTRAINT "order_seats_seat_id_fkey" TO "seat_orders_seat_id_fkey";

ALTER INDEX "order_seats_seat_id_idx" RENAME TO "seat_orders_seat_id_idx";
ALTER INDEX "order_seats_order_id_seat_id_key" RENAME TO "seat_orders_order_id_seat_id_key";
