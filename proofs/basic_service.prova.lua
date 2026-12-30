--- Render-verification suite for the Python basic service archetype: the render lays out a bootable
--- service with no domain, leaves no template marker behind, and its manifests parse.
---
--- Each test covers a claim in docs/design/rendering.md; `prova attest` holds every claim to a proof
--- that ran, and `prova specs backfill` holds every proof here to a claim. The paths are BUILT from
--- the spec's identity, never spelled by hand, so a renamed project moves them with it.
---
--- The BEHAVIORAL bar (the platform env contract, health, metrics, structured logs, CI parity)
--- lives in proofs/standards.prova.lua. Nothing here builds or boots, so it needs no docker.

local p6m = require("p6m")

local DOC = "docs/design/rendering.md#"

-- Two name shapes: casing bugs only show on the multi-word one.
for _, project in ipairs({ "example-service", "user-details-service" }) do
  local s = p6m.spec{
    language = "python", shape = "basic",
    project = project, solution = "acme-platform", registry = "ghcr.io/acme",
  }
  local pkg = "src/" .. s.id.project_snake

  archetect.verify(p6m.render(s), {
    name = s.label .. ":render",
    project_dir = s.project_dir,
    expected_files = {
      "pyproject.toml",
      ".python-version",
      ".env.example",
      "docker-compose.yml",
      "README.md",
      pkg .. "/__init__.py",
      pkg .. "/main.py",
      pkg .. "/management.py",
      pkg .. "/router.py",
      pkg .. "/settings.py",
      "tests/test_health.py",
      ".github/workflows/build.yaml",
      ".platform/docker/local/Dockerfile",
      ".platform/docker/prd/Dockerfile",
    },
    -- A basic service has no domain: no entity scaffold, no persistence, no resource code.
    absent_files = {
      pkg .. "/domain/__init__.py",
      pkg .. "/api/__init__.py",
      pkg .. "/persistence/__init__.py",
      pkg .. "/cache/__init__.py",
      pkg .. "/messaging/__init__.py",
      "alembic.ini",
    },
    yaml_globs = { ".platform/kubernetes/**/*.yaml", ".github/workflows/*.yaml" },
    covers = {
      layout = DOC .. "bootable-layout",
      fully_rendered = DOC .. "fully-rendered",
      yaml = DOC .. "manifests-parse",
    },
  })
end
