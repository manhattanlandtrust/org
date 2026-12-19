# METADATA
# title: "Executive Director"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#executive-director"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-executive-director"
#     title: "Executive Director"
#     comments: "file://./comments.md#executive-director"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Executive Director"
#     verb: "is"
#     action: "appointed, and paid, as the Board says"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-executive-director"]

import rego.v1

# METADATA
# title: "Executive Director"
# description: >-
#   The Executive Director is appointed, and paid, as the Board says.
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
