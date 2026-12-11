-- Rename order_items to order_seats without losing data.
-- Prisma would generate DROP TABLE + CREATE TABLE for this, so it is written by hand.

ALTER TABLE "order_items" RENAME TO "order_seats";

ALTER TABLE "order_seats" RENAME CONSTRAINT "order_items_pkey" TO "order_seats_pkey";
ALTER TABLE "order_seats" RENAME CONSTRAINT "order_items_order_id_fkey" TO "order_seats_order_id_fkey";
ALTER TABLE "order_seats" RENAME CONSTRAINT "order_items_seat_id_fkey" TO "order_seats_seat_id_fkey";

ALTER INDEX "order_items_seat_id_idx" RENAME TO "order_seats_seat_id_idx";
ALTER INDEX "order_items_order_id_seat_id_key" RENAME TO "order_seats_order_id_seat_id_key";
