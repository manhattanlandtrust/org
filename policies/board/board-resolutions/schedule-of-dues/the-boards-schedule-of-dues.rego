# METADATA
# title: "Schedule of dues"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#schedule-of-dues"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-schedule-of-dues"
#     title: "Schedule of dues"
#     comments: "file://./comments.md#schedule-of-dues"
#     kind: "permission"
#     topic: "money"
#     subject: "A Member Garden"
#     verb: "is"
#     action: "paid up under the Board’s schedule of dues"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-schedule-of-dues"]

import rego.v1

# METADATA
# title: "Schedule of dues"
# description: "A Member Garden is paid up under the Board’s schedule of dues."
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
