-- Baseline schema: dummies.
-- Every table carries the shared base columns (id, timestamps, soft delete) declared by
-- BaseModel in contexts/shared/infrastructure/database.py.

CREATE TABLE "dummies" (
    "id"          varchar(64) PRIMARY KEY,
    "name"        varchar(200) NOT NULL,
    "description" text         NOT NULL,
    "created_at"  timestamptz  NOT NULL DEFAULT now(),
    "updated_at"  timestamptz  NOT NULL DEFAULT now(),
    "deleted_at"  timestamptz
);
CREATE INDEX "ix_dummies_deleted_at" ON "dummies" ("deleted_at");
