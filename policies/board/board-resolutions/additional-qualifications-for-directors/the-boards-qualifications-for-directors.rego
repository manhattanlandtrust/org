# METADATA
# title: "Additional qualifications for Directors"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#additional-qualifications-for-directors"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-qualifications-for-directors"
#     title: "Additional qualifications for Directors"
#     comments: "file://./comments.md#additional-qualifications-for-directors"
#     kind: "permission"
#     topic: "officers"
#     subject: "A candidate for Director"
#     verb: "is"
#     action: "meeting the Board’s additional qualifications"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-qualifications-for-directors"]

import rego.v1

# METADATA
# title: "Additional qualifications for Directors"
# description: >-
#   A candidate for Director is meeting the Board’s additional qualifications.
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
