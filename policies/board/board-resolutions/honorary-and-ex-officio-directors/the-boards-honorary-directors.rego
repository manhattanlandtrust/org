# METADATA
# title: "Honorary and Ex-Officio Directors"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#honorary-and-ex-officio-directors"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-honorary-directors"
#     title: "Honorary and Ex-Officio Directors"
#     comments: "file://./comments.md#honorary-and-ex-officio-directors"
#     kind: "permission"
#     topic: "officers"
#     subject: "An Honorary or Ex-Officio Director"
#     verb: "is"
#     action: "appointed by the Board"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-honorary-directors"]

import rego.v1

# METADATA
# title: "Honorary and Ex-Officio Directors"
# description: "An Honorary or Ex-Officio Director is appointed by the Board."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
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
