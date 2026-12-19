# METADATA
# title: "Reimbursable expenses"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reimbursable-expenses"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-reimbursable-expenses"
#     title: "Reimbursable expenses"
#     comments: "file://./comments.md#reimbursable-expenses"
#     kind: "permission"
#     topic: "money"
#     subject: "An expense of a Director’s or an advisor’s"
#     verb: "is"
#     action: "one the Board reimburses"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-reimbursable-expenses"]

import rego.v1

# METADATA
# title: "Reimbursable expenses"
# description: >-
#   An expense of a Director’s or an advisor’s is one the Board reimburses.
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
