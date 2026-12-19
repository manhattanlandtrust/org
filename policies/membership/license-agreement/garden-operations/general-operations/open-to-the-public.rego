# METADATA
# title: "Open to the public"
# description: >-
#   The land is protected because it is a public resource.
#   The public has to be able to come in, and to know when.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#open-to-the-public"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "open-to-the-public"
#     title: "Open to the public"
#     comments: "file://./comments.md#open-to-the-public"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden"
#     verb: "is"
#     action: "open enough to the public"
#     facts:
#       - id: "weekly-open-hours"
#         type: "number"
#         label: "the time the garden is open to the public each week"
#         unit: "hours"
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is between April and October"
#         negative: "it is between November and March"
#       - id: "bad-weather"
#         type: "yes-no"
#         label: "the garden is closed for bad weather"
#         negative: "the garden is not closed for bad weather"
#       - id: "hours-posted"
#         type: "yes-no"
#         label: "the open hours, and a contact’s name and phone number,
#           are posted where people passing on the sidewalk can read them"
#         negative: "the open hours and a contact are not posted
#           where passers-by can read them"
#     requirements:
#       - id: "ten-hours"
#         condition:
#           match: "all"
#           tests:
#             - fact: "weekly-open-hours"
#               compare: "at-least"
#               to: {number: 10}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "in-season", is: false}
#             - {fact: "bad-weather", is: true}
#         reason: "From April to October a garden is open to the public at least
#           10 hours a week, but in bad weather."
#       - id: "posted"
#         condition: {match: "all", tests: [{fact: "hours-posted", is: true}]}
#         reason: "The hours, and a contact for the garden (or MLT’s number),
#           are posted where people on the sidewalk can read them."
#     standard: "operations.fairgarden.org/policies/public-hours"
#     bindsFollowers: true
package handbook.mlt.policies["open-to-the-public"]

import rego.v1

# METADATA
# title: "Open to the public"
# description: >-
#   A garden is open enough to the public only if all of these are true:
#
#   (a) the time the garden is open to the public each week is at least 10
#   hours, unless at least one of these is true:
#         (i) it is between November and March;
#         (ii) the garden is closed for bad weather;
#   (b) the open hours, and a contact’s name and phone number,
#   are posted where people passing on the sidewalk can read them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "weekly-open-hours"
#     - "in-season"
#     - "bad-weather"
#     - "hours-posted"
#   standard: "operations.fairgarden.org/policies/public-hours"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/public-hours"
#       - "open-to-the-public"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# weekly-open-hours: the time the garden is open to the public each week;
# a number of hours
# in-season: whether it is between April and October; true or false
# bad-weather: whether the garden is closed for bad weather; true or false
# hours-posted: whether the open hours, and a contact’s name and phone number,
# are posted where people passing on the sidewalk can read them; true or false
told_fact("weekly-open-hours") := input.facts["weekly-open-hours"] if is_number(input.facts["weekly-open-hours"])

told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("bad-weather") := input.facts["bad-weather"] if is_boolean(input.facts["bad-weather"])

told_fact("hours-posted") := input.facts["hours-posted"] if is_boolean(input.facts["hours-posted"])

fact_pairs contains [id, value] if {
	some id in ["weekly-open-hours", "in-season", "bad-weather", "hours-posted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["weekly-open-hours", "in-season", "bad-weather", "hours-posted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time the garden is open to the public each week is at least 10 hours,
#     unless at least one of these is true:
#       (i) it is between November and March;
#       (ii) the garden is closed for bad weather
met contains "ten-hours" if facts["weekly-open-hours"] >= 10

# (b) the open hours, and a contact’s name and phone number,
#     are posted where people passing on the sidewalk can read them
met contains "posted" if facts["hours-posted"] == true

# When (a) is not asked.
waived contains "ten-hours" if facts["in-season"] == false

waived contains "ten-hours" if facts["bad-weather"] == true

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
#     "ten-hours": "From April to October a garden is open to the public at
#       least 10 hours a week, but in bad weather."
#     posted: "The hours, and a contact for the garden (or MLT’s number),
#       are posted where people on the sidewalk can read them."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
