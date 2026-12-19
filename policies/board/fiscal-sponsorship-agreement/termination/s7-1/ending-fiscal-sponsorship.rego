# METADATA
# title: "Ending fiscal sponsorship"
# description: >-
#   Money given to MLT for a garden stays with charitable work for community
#   gardening, whatever happens to the agreement.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#ending-fiscal-sponsorship"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "ending-fiscal-sponsorship"
#     title: "Ending fiscal sponsorship"
#     comments: "file://./comments.md#ending-fiscal-sponsorship"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT or a garden"
#     action: "end fiscal sponsorship"
#     facts:
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the written notice and the end"
#         unit: "days"
#       - id: "in-writing"
#         type: "yes-no"
#         label: "the notice was in writing"
#         negative: "the notice was not in writing"
#     requirements:
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "notice-days", compare: "at-least", to: {number: 120}}
#         reason: "Either side gives the other 120 days’ notice."
#       - id: "written"
#         condition: {match: "all", tests: [{fact: "in-writing", is: true}]}
#         reason: "The notice is in writing."
#     standard: "finances.fairgarden.org/policies/sponsorship-ending"
#     bindsFollowers: true
package handbook.mlt.policies["ending-fiscal-sponsorship"]

import rego.v1

# METADATA
# title: "Ending fiscal sponsorship"
# description: >-
#   MLT or a garden may end fiscal sponsorship only if all of these are true:
#
#   (a) the time between the written notice and the end is at least 120 days;
#
#   (b) the notice was in writing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "notice-days"
#     - "in-writing"
#   standard: "finances.fairgarden.org/policies/sponsorship-ending"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/sponsorship-ending"
#       - "ending-fiscal-sponsorship"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# notice-days: the time between the written notice and the end; a number of days
# in-writing: whether the notice was in writing; true or false
told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

fact_pairs contains [id, value] if {
	some id in ["notice-days", "in-writing"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["notice-days", "in-writing"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the written notice and the end is at least 120 days
met contains "notice" if facts["notice-days"] >= 120

# (b) the notice was in writing
met contains "written" if facts["in-writing"] == true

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
#     notice: "Either side gives the other 120 days’ notice."
#     written: "The notice is in writing."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
