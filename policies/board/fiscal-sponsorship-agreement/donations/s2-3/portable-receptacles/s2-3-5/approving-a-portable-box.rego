# METADATA
# title: "Approving a portable box"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-portable-box"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-a-portable-box"
#     title: "Approving a portable box"
#     comments: "file://./comments.md#approving-a-portable-box"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     action: "use a portable donation box at an event"
#     facts:
#       - id: "approved-first"
#         type: "yes-no"
#         label: "the Garden Treasurer, or another designated officer,
#           approved it first"
#         negative: "nobody approved it"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved-first", is: true}]}
#         reason: "It is approved first."
#     bindsFollowers: true
package handbook.mlt.policies["approving-a-portable-box"]

import rego.v1

# METADATA
# title: "Approving a portable box"
# description: >-
#   A garden may use a portable donation box at an event only
#   if the Garden Treasurer, or another designated officer, approved it first.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved-first"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "approving-a-portable-box"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved-first: whether the Garden Treasurer, or another designated officer,
# approved it first; true or false
told_fact("approved-first") := input.facts["approved-first"] if is_boolean(input.facts["approved-first"])

fact_pairs contains ["approved-first", value] if value := told_fact("approved-first")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["approved-first"] if not "approved-first" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Garden Treasurer, or another designated officer, approved it first
met contains "approved" if facts["approved-first"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words: {approved: "It is approved first."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
