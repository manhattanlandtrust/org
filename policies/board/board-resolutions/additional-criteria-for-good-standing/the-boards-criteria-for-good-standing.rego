# METADATA
# title: "Additional criteria for good standing"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#additional-criteria-for-good-standing"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-criteria-for-good-standing"
#     title: "Additional criteria for good standing"
#     comments: "file://./comments.md#additional-criteria-for-good-standing"
#     kind: "permission"
#     topic: "membership"
#     subject: "A Member Garden"
#     verb: "is"
#     action: "meeting the Board’s additional criteria for good standing"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-criteria-for-good-standing"]

import rego.v1

# METADATA
# title: "Additional criteria for good standing"
# description: >-
#   A Member Garden is meeting the Board’s additional criteria for
#   good standing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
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
