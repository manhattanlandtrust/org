# METADATA
# title: "A Member Garden’s responsibilities"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-member-gardens-responsibilities"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-member-gardens-responsibilities"
#     title: "A Member Garden’s responsibilities"
#     comments: "file://./comments.md#a-member-gardens-responsibilities"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden group"
#     verb: "is"
#     action: "meeting its responsibilities to MLT"
#     facts:
#       - id: "takes-part"
#         type: "yes-no"
#         label: "it attends and takes part in Membership Body,
#           Committee and other MLT meetings"
#         negative: "it does not take part in MLT’s meetings"
#       - id: "complies"
#         type: "yes-no"
#         label: "it complies fully with this Agreement and MLT’s Bylaws"
#         negative: "it does not comply with this Agreement or the Bylaws"
#     requirements:
#       - id: "takes-part"
#         condition: {match: "all", tests: [{fact: "takes-part", is: true}]}
#         reason: "It takes an active part in leading and managing MLT."
#       - id: "complies"
#         condition: {match: "all", tests: [{fact: "complies", is: true}]}
#         reason: "It complies fully with MLT’s policies and rules."
#     bindsFollowers: true
package handbook.mlt.policies["a-member-gardens-responsibilities"]

import rego.v1

# METADATA
# title: "A Member Garden’s responsibilities"
# description: >-
#   A garden group is meeting its responsibilities to MLT only
#   if all of these are true:
#
#   (a) it attends and takes part in Membership Body,
#   Committee and other MLT meetings;
#
#   (b) it complies fully with this Agreement and MLT’s Bylaws.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "takes-part"
#     - "complies"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "a-member-gardens-responsibilities"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# takes-part: whether it attends and takes part in Membership Body,
# Committee and other MLT meetings; true or false
# complies: whether it complies fully with this Agreement and MLT’s Bylaws;
# true or false
told_fact("takes-part") := input.facts["takes-part"] if is_boolean(input.facts["takes-part"])

told_fact("complies") := input.facts.complies if is_boolean(input.facts.complies)

fact_pairs contains [id, value] if {
	some id in ["takes-part", "complies"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["takes-part", "complies"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it attends and takes part in Membership Body,
#     Committee and other MLT meetings
met contains "takes-part" if facts["takes-part"] == true

# (b) it complies fully with this Agreement and MLT’s Bylaws
met contains "complies" if facts.complies == true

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
#     "takes-part": "It takes an active part in leading and managing MLT."
#     complies: "It complies fully with MLT’s policies and rules."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
