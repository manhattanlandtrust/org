# METADATA
# title: "Revising the petty cash procedures"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#revising-the-petty-cash-procedures"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-revising-the-petty-cash-procedures"
#     title: "Revising the petty cash procedures"
#     comments: "file://./comments.md#revising-the-petty-cash-procedures"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "revise these procedures, at any time"
#     always: true
#     facts: []
#     requirements: []
#     bindsFollowers: true
package handbook.mlt.policies["garden-revising-the-petty-cash-procedures"]

import rego.v1

# METADATA
# title: "Revising the petty cash procedures"
# description: "MLT may revise these procedures, at any time."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts: []
#   binds_followers: true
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
