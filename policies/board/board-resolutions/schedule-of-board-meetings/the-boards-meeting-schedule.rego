# METADATA
# title: "Schedule of the Board’s regular meetings"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#schedule-of-the-boards-regular-meetings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-meeting-schedule"
#     title: "Schedule of the Board’s regular meetings"
#     comments: "file://./comments.md#schedule-of-the-boards-regular-meetings"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A regular Board meeting"
#     verb: "is"
#     action: "at a time and place the Board fixed"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-meeting-schedule"]

import rego.v1

# METADATA
# title: "Schedule of the Board’s regular meetings"
# description: "A regular Board meeting is at a time and place the Board fixed."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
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
