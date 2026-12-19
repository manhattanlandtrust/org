# METADATA
# title: "A complete request to MLT"
# description: >-
#   MLT can answer a request quickly when it says everything MLT needs to know.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-complete-request-to-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-complete-request-to-mlt"
#     title: "A complete request to MLT"
#     comments: "file://./comments.md#a-complete-request-to-mlt"
#     kind: "permission"
#     topic: "money"
#     subject: "A request for MLT’s approval"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "names-the-member"
#         type: "yes-no"
#         label: "it names the garden"
#         negative: "it does not name the garden"
#       - id: "says-what-kind"
#         type: "yes-no"
#         label: "it says what kind of request it is:
#           an event, a fundraiser, an expense, or something else"
#         negative: "it does not say what kind of request it is"
#       - id: "says-the-cost"
#         type: "yes-no"
#         label: "it gives the estimated cost or revenue, where there is one"
#         negative: "it does not give the estimated cost or revenue"
#       - id: "says-why"
#         type: "yes-no"
#         label: "it says why, and what it is for"
#         negative: "it does not say why"
#       - id: "says-when"
#         type: "yes-no"
#         label: "it says when it is wanted"
#         negative: "it does not say when it is wanted"
#     requirements:
#       - id: "garden"
#         condition:
#           match: "all"
#           tests: [{fact: "names-the-member", is: true}]
#       - id: "kind"
#         condition: {match: "all", tests: [{fact: "says-what-kind", is: true}]}
#       - id: "cost"
#         condition: {match: "all", tests: [{fact: "says-the-cost", is: true}]}
#       - id: "why"
#         condition: {match: "all", tests: [{fact: "says-why", is: true}]}
#       - id: "when"
#         condition: {match: "all", tests: [{fact: "says-when", is: true}]}
#     standard: "finances.fairgarden.org/policies/approval-requests"
#     bindsFollowers: true
package handbook.mlt.policies["garden-complete-request-to-mlt"]

import rego.v1

# METADATA
# title: "A complete request to MLT"
# description: >-
#   A request for MLT’s approval is complete only if all of these are true:
#
#   (a) it names the garden;
#
#   (b) it says what kind of request it is: an event, a fundraiser, an expense,
#   or something else;
#
#   (c) it gives the estimated cost or revenue, where there is one;
#
#   (d) it says why, and what it is for;
#
#   (e) it says when it is wanted.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "names-the-member"
#     - "says-what-kind"
#     - "says-the-cost"
#     - "says-why"
#     - "says-when"
#   standard: "finances.fairgarden.org/policies/approval-requests"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# names-the-member: whether it names the garden; true or false
# says-what-kind: whether it says what kind of request it is:
# an event, a fundraiser, an expense, or something else; true or false
# says-the-cost: whether it gives the estimated cost or revenue,
# where there is one; true or false
# says-why: whether it says why, and what it is for; true or false
# says-when: whether it says when it is wanted; true or false
told_fact("names-the-member") := input.facts["names-the-member"] if is_boolean(input.facts["names-the-member"])

told_fact("says-what-kind") := input.facts["says-what-kind"] if is_boolean(input.facts["says-what-kind"])

told_fact("says-the-cost") := input.facts["says-the-cost"] if is_boolean(input.facts["says-the-cost"])

told_fact("says-why") := input.facts["says-why"] if is_boolean(input.facts["says-why"])

told_fact("says-when") := input.facts["says-when"] if is_boolean(input.facts["says-when"])

fact_pairs contains [id, value] if {
	some id in ["names-the-member", "says-what-kind", "says-the-cost", "says-why", "says-when"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["names-the-member", "says-what-kind", "says-the-cost", "says-why", "says-when"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it names the garden
met contains "garden" if facts["names-the-member"] == true

# (b) it says what kind of request it is: an event, a fundraiser, an expense,
#     or something else
met contains "kind" if facts["says-what-kind"] == true

# (c) it gives the estimated cost or revenue, where there is one
met contains "cost" if facts["says-the-cost"] == true

# (d) it says why, and what it is for
met contains "why" if facts["says-why"] == true

# (e) it says when it is wanted
met contains "when" if facts["says-when"] == true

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
#     garden: "It must be true that it names the garden."
#     kind: "It must be true that it says what kind of request it is:
#       an event, a fundraiser, an expense, or something else."
#     cost: "It must be true that it gives the estimated cost or revenue,
#       where there is one."
#     why: "It must be true that it says why, and what it is for."
#     when: "It must be true that it says when it is wanted."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
