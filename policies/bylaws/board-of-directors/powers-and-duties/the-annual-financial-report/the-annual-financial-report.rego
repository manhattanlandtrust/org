# METADATA
# title: "The annual financial report"
# description: >-
#   The Members and the Board see each year what MLT has, what changed,
#   what came in and what went out.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-annual-financial-report"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-annual-financial-report"
#     title: "The annual financial report"
#     comments: "file://./comments.md#the-annual-financial-report"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT’s annual financial report"
#     verb: "is"
#     action: "in order"
#     facts:
#       - id: "verified-or-certified"
#         type: "yes-no"
#         label: "the President and Treasurer, or a majority of the Directors,
#           verified it, or an accountant certified it"
#         negative: "nobody verified or certified it"
#       - id: "presented-at-annual-meetings"
#         type: "yes-no"
#         label: "it was presented at the Board’s annual meeting
#           and the Annual Membership Meeting"
#         negative: "it was not presented at both annual meetings"
#       - id: "complete"
#         type: "yes-no"
#         label: "it shows the assets and liabilities, how they changed,
#           the revenues, and the expenses, both general and restricted"
#         negative: "something it has to show is missing"
#       - id: "months-since-period-end"
#         type: "number"
#         label: "the time between the end of the twelve months it covers
#           and the meeting"
#         unit: "months"
#     requirements:
#       - id: "verified"
#         condition:
#           match: "all"
#           tests: [{fact: "verified-or-certified", is: true}]
#         reason: "The President and Treasurer, a majority of the Directors,
#           or an accountant verifies or certifies it."
#       - id: "presented"
#         condition:
#           match: "all"
#           tests: [{fact: "presented-at-annual-meetings", is: true}]
#         reason: "It is presented at both annual meetings."
#       - id: "complete"
#         condition: {match: "all", tests: [{fact: "complete", is: true}]}
#         reason: "It shows the assets and liabilities, how they changed,
#           the revenues and the expenses."
#       - id: "recent"
#         condition:
#           match: "all"
#           tests:
#             - fact: "months-since-period-end"
#               compare: "at-most"
#               to: {number: 6}
#         reason: "The twelve months it covers end no more than six months
#           before the meeting."
#     standard: "finances.fairgarden.org/policies/annual-report"
#     covers: "leading"
package handbook.mlt.policies["the-annual-financial-report"]

import rego.v1

# METADATA
# title: "The annual financial report"
# description: >-
#   MLT’s annual financial report is in order only if all of these are true:
#
#   (a) the President and Treasurer, or a majority of the Directors,
#   verified it, or an accountant certified it;
#
#   (b) it was presented at the Board’s annual meeting
#   and the Annual Membership Meeting;
#
#   (c) it shows the assets and liabilities, how they changed, the revenues,
#   and the expenses, both general and restricted;
#
#   (d) the time between the end of the twelve months it covers
#   and the meeting is at most 6 months.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "verified-or-certified"
#     - "presented-at-annual-meetings"
#     - "complete"
#     - "months-since-period-end"
#   standard: "finances.fairgarden.org/policies/annual-report"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# verified-or-certified: whether the President and Treasurer,
# or a majority of the Directors, verified it, or an accountant certified it;
# true or false
# presented-at-annual-meetings: whether it was presented at the Board’s annual
# meeting and the Annual Membership Meeting; true or false
# complete: whether it shows the assets and liabilities, how they changed,
# the revenues, and the expenses, both general and restricted; true or false
# months-since-period-end: the time between the end of the twelve months it
# covers and the meeting; a number of months
told_fact("verified-or-certified") := input.facts["verified-or-certified"] if {
	is_boolean(input.facts["verified-or-certified"])
}

told_fact("presented-at-annual-meetings") := input.facts["presented-at-annual-meetings"] if {
	is_boolean(input.facts["presented-at-annual-meetings"])
}

told_fact("complete") := input.facts.complete if is_boolean(input.facts.complete)

told_fact("months-since-period-end") := input.facts["months-since-period-end"] if {
	is_number(input.facts["months-since-period-end"])
}

fact_pairs contains [id, value] if {
	some id in ["verified-or-certified", "presented-at-annual-meetings", "complete", "months-since-period-end"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["verified-or-certified", "presented-at-annual-meetings", "complete", "months-since-period-end"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the President and Treasurer, or a majority of the Directors, verified it,
#     or an accountant certified it
met contains "verified" if facts["verified-or-certified"] == true

# (b) it was presented at the Board’s annual meeting
#     and the Annual Membership Meeting
met contains "presented" if facts["presented-at-annual-meetings"] == true

# (c) it shows the assets and liabilities, how they changed, the revenues,
#     and the expenses, both general and restricted
met contains "complete" if facts.complete == true

# (d) the time between the end of the twelve months it covers
#     and the meeting is at most 6 months
met contains "recent" if facts["months-since-period-end"] <= 6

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
#     verified: "The President and Treasurer, a majority of the Directors,
#       or an accountant verifies or certifies it."
#     presented: "It is presented at both annual meetings."
#     complete: "It shows the assets and liabilities, how they changed,
#       the revenues and the expenses."
#     recent: "The twelve months it covers end no more than six months before
#       the meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
