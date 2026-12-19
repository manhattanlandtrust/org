# METADATA
# title: "The Vice President standing in"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-vice-president-standing-in"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-vice-president-standing-in"
#     title: "The Vice President standing in"
#     comments: "file://./comments.md#the-vice-president-standing-in"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Vice President"
#     action: "do the President’s duties"
#     facts:
#       - id: "president-present"
#         type: "yes-no"
#         label: "the President is there to do them"
#         negative: "the President is away"
#     requirements:
#       - id: "absent"
#         condition:
#           match: "all"
#           tests: [{fact: "president-present", is: false}]
#         reason: "The Vice President stands in only
#           when the President is away."
package handbook.mlt.policies["the-vice-president-standing-in"]

import rego.v1

# METADATA
# title: "The Vice President standing in"
# description: >-
#   The Vice President may do the President’s duties only
#   if the President is away.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "president-present"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# president-present: whether the President is there to do them; true or false
told_fact("president-present") := input.facts["president-present"] if is_boolean(input.facts["president-present"])

fact_pairs contains ["president-present", value] if value := told_fact("president-present")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["president-present"] if not "president-present" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the President is away
met contains "absent" if facts["president-present"] == false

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
#     absent: "The Vice President stands in only when the President is away."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
