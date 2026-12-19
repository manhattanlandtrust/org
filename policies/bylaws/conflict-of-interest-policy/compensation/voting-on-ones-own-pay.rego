# METADATA
# title: "Voting on one’s own pay"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#voting-on-ones-own-pay"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "voting-on-ones-own-pay"
#     title: "Voting on one’s own pay"
#     comments: "file://./comments.md#voting-on-ones-own-pay"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Someone"
#     action: "vote on pay"
#     facts:
#       - id: "paid-by-mlt"
#         type: "yes-no"
#         label: "MLT pays them, directly or indirectly"
#         negative: "MLT pays them nothing"
#       - id: "about-their-pay"
#         type: "yes-no"
#         label: "the vote is about their own pay"
#         negative: "the vote is about someone else’s pay"
#     requirements:
#       - id: "not-own-pay"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "paid-by-mlt", is: false}
#             - {fact: "about-their-pay", is: false}
#         reason: "Nobody MLT pays votes on their own pay."
package handbook.mlt.policies["voting-on-ones-own-pay"]

import rego.v1

# METADATA
# title: "Voting on one’s own pay"
# description: >-
#   Someone may vote on pay only if at least one of these is true:
#     (i) MLT pays them nothing;
#     (ii) the vote is about someone else’s pay.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "paid-by-mlt"
#     - "about-their-pay"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# paid-by-mlt: whether MLT pays them, directly or indirectly; true or false
# about-their-pay: whether the vote is about their own pay; true or false
told_fact("paid-by-mlt") := input.facts["paid-by-mlt"] if is_boolean(input.facts["paid-by-mlt"])

told_fact("about-their-pay") := input.facts["about-their-pay"] if is_boolean(input.facts["about-their-pay"])

fact_pairs contains [id, value] if {
	some id in ["paid-by-mlt", "about-their-pay"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["paid-by-mlt", "about-their-pay"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) MLT pays them nothing;
#       (ii) the vote is about someone else’s pay
met contains "not-own-pay" if facts["paid-by-mlt"] == false

met contains "not-own-pay" if facts["about-their-pay"] == false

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
#   reason_words: {"not-own-pay": "Nobody MLT pays votes on their own pay."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
