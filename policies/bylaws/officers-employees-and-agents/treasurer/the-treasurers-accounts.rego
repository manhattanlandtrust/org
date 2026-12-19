# METADATA
# title: "The Treasurer’s accounts"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-treasurers-accounts"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-treasurers-accounts"
#     title: "The Treasurer’s accounts"
#     comments: "file://./comments.md#the-treasurers-accounts"
#     kind: "permission"
#     topic: "money"
#     subject: "The Treasurer’s accounts"
#     verb: "are"
#     action: "kept as they should be"
#     facts:
#       - id: "accounts-full"
#         type: "yes-no"
#         label: "they are full and accurate accounts of what came in
#           and went out"
#         negative: "they are not full and accurate"
#       - id: "reported-at-annual-meeting"
#         type: "yes-no"
#         label: "the Treasurer reported on them at the annual meeting"
#         negative: "the Treasurer did not report at the annual meeting"
#     requirements:
#       - id: "full"
#         condition: {match: "all", tests: [{fact: "accounts-full", is: true}]}
#         reason: "The Treasurer keeps full and accurate accounts."
#       - id: "reported"
#         condition:
#           match: "all"
#           tests: [{fact: "reported-at-annual-meeting", is: true}]
#         reason: "The Treasurer reports at the annual meeting."
#     setBy: ["the-boards-banks-and-signers"]
package handbook.mlt.policies["the-treasurers-accounts"]

import rego.v1

# METADATA
# title: "The Treasurer’s accounts"
# description: >-
#   The Treasurer’s accounts are kept as they should be only
#   if all of these are true:
#
#   (a) they are full and accurate accounts of what came in and went out;
#
#   (b) the Treasurer reported on them at the annual meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "accounts-full"
#     - "reported-at-annual-meeting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# accounts-full: whether they are full and accurate accounts of what came in
# and went out; true or false
# reported-at-annual-meeting: whether the Treasurer reported on them at the
# annual meeting; true or false
told_fact("accounts-full") := input.facts["accounts-full"] if is_boolean(input.facts["accounts-full"])

told_fact("reported-at-annual-meeting") := input.facts["reported-at-annual-meeting"] if {
	is_boolean(input.facts["reported-at-annual-meeting"])
}

fact_pairs contains [id, value] if {
	some id in ["accounts-full", "reported-at-annual-meeting"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["accounts-full", "reported-at-annual-meeting"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are full and accurate accounts of what came in and went out
met contains "full" if facts["accounts-full"] == true

# (b) the Treasurer reported on them at the annual meeting
met contains "reported" if facts["reported-at-annual-meeting"] == true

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
#   reason_words:
#     full: "The Treasurer keeps full and accurate accounts."
#     reported: "The Treasurer reports at the annual meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
