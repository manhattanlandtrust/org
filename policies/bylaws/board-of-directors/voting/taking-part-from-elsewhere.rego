# METADATA
# title: "Taking part from elsewhere"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-part-from-elsewhere"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-part-from-elsewhere"
#     title: "Taking part from elsewhere"
#     comments: "file://./comments.md#taking-part-from-elsewhere"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A Director taking part by phone or video"
#     verb: "is"
#     action: "present"
#     facts:
#       - id: "all-can-hear"
#         type: "yes-no"
#         label: "everyone taking part can hear each other at once,
#           and take part in everything"
#         negative: "not everyone can hear each other"
#     requirements:
#       - id: "hear"
#         condition: {match: "all", tests: [{fact: "all-can-hear", is: true}]}
#         reason: "Everyone taking part has to be able to hear each other
#           at once."
#     standard: "meetings.fairgarden.org/policies/remote-participation"
#     covers: "leading"
package handbook.mlt.policies["taking-part-from-elsewhere"]

import rego.v1

# METADATA
# title: "Taking part from elsewhere"
# description: >-
#   A Director taking part by phone or video is present only
#   if everyone taking part can hear each other at once,
#   and take part in everything.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "all-can-hear"
#   standard: "meetings.fairgarden.org/policies/remote-participation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# all-can-hear: whether everyone taking part can hear each other at once,
# and take part in everything; true or false
told_fact("all-can-hear") := input.facts["all-can-hear"] if is_boolean(input.facts["all-can-hear"])

fact_pairs contains ["all-can-hear", value] if value := told_fact("all-can-hear")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["all-can-hear"] if not "all-can-hear" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) everyone taking part can hear each other at once,
#     and take part in everything
met contains "hear" if facts["all-can-hear"] == true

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
#     hear: "Everyone taking part has to be able to hear each other at once."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
