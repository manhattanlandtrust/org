# METADATA
# title: "The Secretary’s duties"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-secretarys-duties"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-secretarys-duties"
#     title: "The Secretary’s duties"
#     comments: "file://./comments.md#the-secretarys-duties"
#     kind: "permission"
#     topic: "records"
#     subject: "The Secretary’s work"
#     verb: "is"
#     action: "done"
#     facts:
#       - id: "minutes-taken"
#         type: "yes-no"
#         label: "the minutes of every meeting of the Board
#           and the Members were taken"
#         negative: "some minutes were not taken"
#       - id: "notices-given"
#         type: "yes-no"
#         label: "every notice the bylaws ask for was given"
#         negative: "some notice was not given"
#       - id: "statements-received"
#         type: "yes-no"
#         label: "every annual conflict of interest statement was received"
#         negative: "some statements were not received"
#     requirements:
#       - id: "minutes"
#         condition: {match: "all", tests: [{fact: "minutes-taken", is: true}]}
#         reason: "The Secretary takes the minutes."
#       - id: "notices"
#         condition: {match: "all", tests: [{fact: "notices-given", is: true}]}
#         reason: "The Secretary gives MLT’s notices."
#       - id: "statements"
#         condition:
#           match: "all"
#           tests: [{fact: "statements-received", is: true}]
#         reason: "The Secretary receives the annual statements."
package handbook.mlt.policies["the-secretarys-duties"]

import rego.v1

# METADATA
# title: "The Secretary’s duties"
# description: >-
#   The Secretary’s work is done only if all of these are true:
#
#   (a) the minutes of every meeting of the Board and the Members were taken;
#
#   (b) every notice the bylaws ask for was given;
#
#   (c) every annual conflict of interest statement was received.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "minutes-taken"
#     - "notices-given"
#     - "statements-received"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# minutes-taken: whether the minutes of every meeting of the Board
# and the Members were taken; true or false
# notices-given: whether every notice the bylaws ask for was given;
# true or false
# statements-received: whether every annual conflict of interest statement was
# received; true or false
told_fact("minutes-taken") := input.facts["minutes-taken"] if is_boolean(input.facts["minutes-taken"])

told_fact("notices-given") := input.facts["notices-given"] if is_boolean(input.facts["notices-given"])

told_fact("statements-received") := input.facts["statements-received"] if is_boolean(input.facts["statements-received"])

fact_pairs contains [id, value] if {
	some id in ["minutes-taken", "notices-given", "statements-received"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["minutes-taken", "notices-given", "statements-received"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the minutes of every meeting of the Board and the Members were taken
met contains "minutes" if facts["minutes-taken"] == true

# (b) every notice the bylaws ask for was given
met contains "notices" if facts["notices-given"] == true

# (c) every annual conflict of interest statement was received
met contains "statements" if facts["statements-received"] == true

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
#     minutes: "The Secretary takes the minutes."
#     notices: "The Secretary gives MLT’s notices."
#     statements: "The Secretary receives the annual statements."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
