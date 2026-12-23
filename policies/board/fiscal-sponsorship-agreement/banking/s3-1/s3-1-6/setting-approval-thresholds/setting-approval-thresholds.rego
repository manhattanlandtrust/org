# METADATA
# title: "Setting a garden’s approval thresholds"
# description: >-
#   How much a garden may spend without asking is MLT’s to set,
#   garden by garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#setting-a-gardens-approval-thresholds"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "setting-approval-thresholds"
#     title: "Setting a garden’s approval thresholds"
#     comments: "file://./comments.md#setting-a-gardens-approval-thresholds"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "set a garden’s expense approval thresholds, at its discretion"
#     always: true
#     facts: []
#     requirements: []
#     bindsFollowers: true
package handbook.mlt.policies["setting-approval-thresholds"]

import rego.v1

# METADATA
# title: "Setting a garden’s approval thresholds"
# description: >-
#   MLT may set a garden’s expense approval thresholds, at its discretion.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts: []
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "setting-approval-thresholds"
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
