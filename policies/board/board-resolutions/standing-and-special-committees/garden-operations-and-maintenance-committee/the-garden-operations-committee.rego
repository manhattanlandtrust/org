# METADATA
# title: "Garden Operations and Maintenance Committee"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#garden-operations-and-maintenance-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-garden-operations-committee"
#     title: "Garden Operations and Maintenance Committee"
#     comments: "file://./comments.md#garden-operations-and-maintenance-committee"
#     kind: "permission"
#     topic: "spaces"
#     subject: "The Garden Operations and Maintenance Committee"
#     verb: "is"
#     action: "as the Board created it"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-garden-operations-committee"]

import rego.v1

# METADATA
# title: "Garden Operations and Maintenance Committee"
# description: >-
#   The Garden Operations and Maintenance Committee is as the Board created it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts: []
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# It reads no facts, so none can be missing.
missing := []

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# No requirement can stand in the way.
reasons := {}
