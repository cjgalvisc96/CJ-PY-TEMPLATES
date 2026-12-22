-- Baseline schema: items.
-- Every table carries the shared base columns (audit, soft-delete, timestamps)
-- declared by contexts/shared/infrastructure/db/base_model.py.

CREATE TABLE "items" (
    "id"          uuid PRIMARY KEY,
    "name"        varchar(200) NOT NULL,
    "description" text         NOT NULL DEFAULT '',
    "created_at"  timestamptz  NOT NULL DEFAULT now(),
    "updated_at"  timestamptz  NOT NULL DEFAULT now(),
    "deleted_at"  timestamptz,
    "created_by"  uuid,
    "updated_by"  uuid
);
CREATE INDEX "ix_items_deleted_at" ON "items" ("deleted_at");
