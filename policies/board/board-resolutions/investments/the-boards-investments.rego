# METADATA
# title: "Investments"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#investments"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-investments"
#     title: "Investments"
#     comments: "file://./comments.md#investments"
#     kind: "permission"
#     topic: "money"
#     subject: "An investment of MLT’s funds"
#     verb: "is"
#     action: "one the Board decided on"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-investments"]

import rego.v1

# METADATA
# title: "Investments"
# description: "An investment of MLT’s funds is one the Board decided on."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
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
