// Atlas configuration for schema migrations (versioned SQL under versions/).
// The Taskfile wraps the common flows: task atlas:migrate | atlas:status | atlas:new | atlas:hash

env "local" {
  url = getenv("ATLAS_DB_URL")
  dev = "docker://postgres/17/dev?search_path=public"
  migration {
    dir = "file://versions"
  }
}

// Used by a deployment, inside the API's image: the same settings as the API.
env "deployed" {
  url = "postgres://${urlescape(getenv("DB_USER"))}:${urlescape(getenv("DB_PASSWORD"))}@${getenv("DB_HOST")}:${getenv("DB_PORT")}/${getenv("DB_NAME")}?sslmode=${getenv("DB_TLS") == "true" ? "verify-full" : "disable"}"
  migration {
    dir = "file://migrations/versions"
  }
}
