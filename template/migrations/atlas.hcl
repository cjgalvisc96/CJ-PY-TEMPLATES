// Atlas configuration for schema migrations (versioned SQL under versions/).
// The Taskfile wraps the common flows: task atlas:migrate | atlas:status | atlas:new | atlas:hash

env "local" {
  url = getenv("ATLAS_DB_URL")
  dev = "docker://postgres/17/dev?search_path=public"
  migration {
    dir = "file://versions"
  }
}
