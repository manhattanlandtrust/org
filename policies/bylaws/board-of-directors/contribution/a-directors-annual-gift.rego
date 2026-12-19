# METADATA
# title: "A Director’s annual gift"
# description: >-
#   Every Director makes a meaningful gift to MLT each year,
#   as their means allow.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-directors-annual-gift"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-directors-annual-gift"
#     title: "A Director’s annual gift"
#     comments: "file://./comments.md#a-directors-annual-gift"
#     kind: "permission"
#     topic: "money"
#     subject: "A Director"
#     verb: "is"
#     action: "up to date with their gift"
#     facts:
#       - id: "gave-this-year"
#         type: "yes-no"
#         label: "the Director has made a gift to MLT this fiscal year"
#         negative: "the Director has made no gift this fiscal year"
#       - id: "gave-in-window"
#         type: "yes-no"
#         label: "it was made between May 1 and October 31"
#         negative: "it was made outside May 1 to October 31"
#     requirements:
#       - id: "gave"
#         condition: {match: "all", tests: [{fact: "gave-this-year", is: true}]}
#         reason: "Every Director makes a gift each year."
#       - id: "window"
#         condition: {match: "all", tests: [{fact: "gave-in-window", is: true}]}
#         unless: {match: "all", tests: [{fact: "gave-this-year", is: false}]}
#         reason: "It is made between May 1 and October 31."
#     standard: "donations.fairgarden.org/policies/board-giving"
package handbook.mlt.policies["a-directors-annual-gift"]

import rego.v1

# METADATA
# title: "A Director’s annual gift"
# description: >-
#   A Director is up to date with their gift only if all of these are true:
#
#   (a) the Director has made a gift to MLT this fiscal year;
#
#   (b) it was made between May 1 and October 31,
#   unless the Director has made no gift this fiscal year.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "gave-this-year"
#     - "gave-in-window"
#   standard: "donations.fairgarden.org/policies/board-giving"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# gave-this-year: whether the Director has made a gift to MLT this fiscal year;
# true or false
# gave-in-window: whether it was made between May 1 and October 31;
# true or false
told_fact("gave-this-year") := input.facts["gave-this-year"] if is_boolean(input.facts["gave-this-year"])

told_fact("gave-in-window") := input.facts["gave-in-window"] if is_boolean(input.facts["gave-in-window"])

fact_pairs contains [id, value] if {
	some id in ["gave-this-year", "gave-in-window"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["gave-this-year", "gave-in-window"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Director has made a gift to MLT this fiscal year
met contains "gave" if facts["gave-this-year"] == true

# (b) it was made between May 1 and October 31, unless the Director has made no
#     gift this fiscal year
met contains "window" if facts["gave-in-window"] == true

# When (b) is not asked.
waived contains "window" if facts["gave-this-year"] == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     gave: "Every Director makes a gift each year."
#     window: "It is made between May 1 and October 31."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
