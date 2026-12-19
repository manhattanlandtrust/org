# METADATA
# title: "Standing and Special Committees"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#standing-and-special-committees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-committees"
#     title: "Standing and Special Committees"
#     comments: "file://./comments.md#standing-and-special-committees"
#     kind: "permission"
#     topic: "officers"
#     subject: "A Standing or Special Committee"
#     verb: "is"
#     action: "one the Board created"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-committees"]

import rego.v1

# METADATA
# title: "Standing and Special Committees"
# description: "A Standing or Special Committee is one the Board created."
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
