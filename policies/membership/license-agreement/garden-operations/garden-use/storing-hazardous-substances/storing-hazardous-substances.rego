# METADATA
# title: "Storing hazardous substances"
# description: >-
#   What could hurt people or the land stays out of the garden,
#   but for the little it needs, locked away from children.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#storing-hazardous-substances"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "storing-hazardous-substances"
#     title: "Storing hazardous substances"
#     comments: "file://./comments.md#storing-hazardous-substances"
#     kind: "permission"
#     topic: "safety"
#     subject: "A substance"
#     action: "be stored in the garden"
#     facts:
#       - id: "hazardous"
#         type: "yes-no"
#         label: "it could harm people or the environment if handled,
#           stored or thrown away badly"
#         negative: "it is not hazardous"
#       - id: "small-fuel"
#         type: "yes-no"
#         label: "it is five gallons or less of fuel for a barbecue
#           or a motorized garden tool"
#         negative: "it is not a small amount of fuel for a barbecue
#           or garden tool"
#       - id: "garden-chemical"
#         type: "yes-no"
#         label: "it is a potentially harmful liquid or chemical, such as gas,
#           lighter fluid, fertilizer or pesticide"
#         negative: "it is not a potentially harmful liquid or chemical"
#       - id: "locked-away"
#         type: "yes-no"
#         label: "it is locked away, out of children’s reach"
#         negative: "it is not locked away from children"
#     requirements:
#       - id: "not-hazardous"
#         condition: {match: "all", tests: [{fact: "hazardous", is: false}]}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "small-fuel", is: true}
#             - {fact: "garden-chemical", is: true}
#         reason: "No hazardous substance is stored in the garden,
#           but for a little fuel, and harmful liquids or chemicals such as gas
#           or pesticide."
#       - id: "locked"
#         condition: {match: "all", tests: [{fact: "locked-away", is: true}]}
#         unless: {match: "all", tests: [{fact: "hazardous", is: false}]}
#         reason: "What is stored is locked away, out of children’s reach."
#     standard: "operations.fairgarden.org/policies/hazardous-storage"
#     bindsFollowers: true
package handbook.mlt.policies["storing-hazardous-substances"]

import rego.v1

# METADATA
# title: "Storing hazardous substances"
# description: "A substance may be stored in the garden only
#   if all of these are true:\n(a) it is not hazardous,
#   unless at least one of these is true:\n      (i) it is five gallons
#   or less of fuel for a barbecue or a motorized garden tool;\n      (ii) it is
#   a potentially harmful liquid or chemical, such as gas, lighter fluid,
#   fertilizer or pesticide;\n(b) it is locked away, out of children’s reach,
#   unless it is not hazardous."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "hazardous"
#     - "small-fuel"
#     - "garden-chemical"
#     - "locked-away"
#   standard: "operations.fairgarden.org/policies/hazardous-storage"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/hazardous-storage"
#       - "storing-hazardous-substances"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# hazardous: whether it could harm people or the environment if handled,
# stored or thrown away badly; true or false
# small-fuel: whether it is five gallons or less of fuel for a barbecue
# or a motorized garden tool; true or false
# garden-chemical: whether it is a potentially harmful liquid or chemical,
# such as gas, lighter fluid, fertilizer or pesticide; true or false
# locked-away: whether it is locked away, out of children’s reach; true or false
told_fact("hazardous") := input.facts.hazardous if is_boolean(input.facts.hazardous)

told_fact("small-fuel") := input.facts["small-fuel"] if is_boolean(input.facts["small-fuel"])

told_fact("garden-chemical") := input.facts["garden-chemical"] if is_boolean(input.facts["garden-chemical"])

told_fact("locked-away") := input.facts["locked-away"] if is_boolean(input.facts["locked-away"])

fact_pairs contains [id, value] if {
	some id in ["hazardous", "small-fuel", "garden-chemical", "locked-away"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["hazardous", "small-fuel", "garden-chemical", "locked-away"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is not hazardous, unless at least one of these is true:
#       (i) it is five gallons or less of fuel for a barbecue
#           or a motorized garden tool;
#       (ii) it is a potentially harmful liquid or chemical, such as gas,
#            lighter fluid, fertilizer or pesticide
met contains "not-hazardous" if facts.hazardous == false

# (b) it is locked away, out of children’s reach, unless it is not hazardous
met contains "locked" if facts["locked-away"] == true

# When (a) is not asked.
waived contains "not-hazardous" if facts["small-fuel"] == true

waived contains "not-hazardous" if facts["garden-chemical"] == true

# When (b) is not asked.
waived contains "locked" if facts.hazardous == false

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
#     "not-hazardous": "No hazardous substance is stored in the garden,
#       but for a little fuel, and harmful liquids or chemicals such as gas
#       or pesticide."
#     locked: "What is stored is locked away, out of children’s reach."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
