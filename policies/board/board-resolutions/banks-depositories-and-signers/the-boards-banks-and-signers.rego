# METADATA
# title: "Banks, depositories and signers"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#banks-depositories-and-signers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-banks-and-signers"
#     title: "Banks, depositories and signers"
#     comments: "file://./comments.md#banks-depositories-and-signers"
#     kind: "permission"
#     topic: "money"
#     subject: "A bank, or a signer for MLT"
#     verb: "is"
#     action: "one the Board selected"
#     always: true
#     facts: []
#     requirements: []
package handbook.mlt.policies["the-boards-banks-and-signers"]

import rego.v1

# METADATA
# title: "Banks, depositories and signers"
# description: "A bank, or a signer for MLT is one the Board selected."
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
