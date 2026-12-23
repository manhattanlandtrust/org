# METADATA
# title: "Keeping MLT’s list of gardeners current"
# description: "Every gardener hears of MLT’s meetings and activities."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-mlts-list-of-gardeners-current"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-mlts-list-current"
#     title: "Keeping MLT’s list of gardeners current"
#     comments: "file://./comments.md#keeping-mlts-list-of-gardeners-current"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden group"
#     verb: "is"
#     action: "keeping MLT’s list of its members current"
#     facts:
#       - id: "list-given"
#         type: "yes-no"
#         label: "it gave the Secretary this year’s membership list,
#           if the Board asked for it"
#         negative: "the Board asked for this year’s list, and it gave none"
#       - id: "changes-told"
#         type: "yes-no"
#         label: "it told the Secretary of any change since"
#         negative: "the list changed, and it told nobody"
#     requirements:
#       - id: "list-given"
#         condition: {match: "all", tests: [{fact: "list-given", is: true}]}
#         reason: "Each year, when the MLT Board of Directors asks,
#           the group gives the Secretary its current membership list:
#           full names, mailing and email addresses, and phone numbers."
#       - id: "changes-told"
#         condition: {match: "all", tests: [{fact: "changes-told", is: true}]}
#         reason: "It keeps its membership current throughout the year,
#           by telling the MLT Secretary of any changes."
#     bindsFollowers: true
package handbook.mlt.policies["keeping-mlts-list-current"]

import rego.v1

# METADATA
# title: "Keeping MLT’s list of gardeners current"
# description: >-
#   A garden group is keeping MLT’s list of its members current only
#   if all of these are true:
#
#   (a) it gave the Secretary this year’s membership list,
#   if the Board asked for it;
#
#   (b) it told the Secretary of any change since.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "list-given"
#     - "changes-told"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "keeping-mlts-list-current"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# list-given: whether it gave the Secretary this year’s membership list,
# if the Board asked for it; true or false
# changes-told: whether it told the Secretary of any change since; true or false
told_fact("list-given") := input.facts["list-given"] if is_boolean(input.facts["list-given"])

told_fact("changes-told") := input.facts["changes-told"] if is_boolean(input.facts["changes-told"])

fact_pairs contains [id, value] if {
	some id in ["list-given", "changes-told"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["list-given", "changes-told"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it gave the Secretary this year’s membership list,
#     if the Board asked for it
met contains "list-given" if facts["list-given"] == true

# (b) it told the Secretary of any change since
met contains "changes-told" if facts["changes-told"] == true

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
#     "list-given": "Each year, when the MLT Board of Directors asks,
#       the group gives the Secretary its current membership list:
#       full names, mailing and email addresses, and phone numbers."
#     "changes-told": "It keeps its membership current throughout the year,
#       by telling the MLT Secretary of any changes."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
