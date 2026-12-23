# METADATA
# title: "Raising money in the garden"
# description: >-
#   Nobody makes money from public land: what a fundraiser brings in goes to the
#   garden, MLT or another charity.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#raising-money-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "raising-money-in-the-garden"
#     title: "Raising money in the garden"
#     comments: "file://./comments.md#raising-money-in-the-garden"
#     kind: "permission"
#     topic: "money"
#     subject: "The garden group"
#     action: "hold a fundraising activity in the garden"
#     facts:
#       - id: "approved"
#         type: "yes-no"
#         label: "MLT approved the activity"
#         negative: "MLT has not approved the activity"
#       - id: "all-to-charity"
#         type: "yes-no"
#         label: "everything it raises, less reasonable costs,
#           goes to the garden group, MLT or another tax-exempt charity"
#         negative: "some of what it raises goes elsewhere"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         reason: "Any fundraising in the garden needs MLT’s approval."
#       - id: "charitable"
#         condition: {match: "all", tests: [{fact: "all-to-charity", is: true}]}
#         reason: "Everything raised, less reasonable costs, goes to the garden,
#           MLT, or another tax-exempt charity."
#     standard: "events.fairgarden.org/policies/fundraising"
#     bindsFollowers: true
package handbook.mlt.policies["raising-money-in-the-garden"]

import rego.v1

# METADATA
# title: "Raising money in the garden"
# description: >-
#   The garden group may hold a fundraising activity in the garden only
#   if all of these are true:
#
#   (a) MLT approved the activity;
#
#   (b) everything it raises, less reasonable costs, goes to the garden group,
#   MLT or another tax-exempt charity.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved"
#     - "all-to-charity"
#   standard: "events.fairgarden.org/policies/fundraising"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "events.fairgarden.org/policies/fundraising"
#       - "raising-money-in-the-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved: whether MLT approved the activity; true or false
# all-to-charity: whether everything it raises, less reasonable costs,
# goes to the garden group, MLT or another tax-exempt charity; true or false
told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

told_fact("all-to-charity") := input.facts["all-to-charity"] if is_boolean(input.facts["all-to-charity"])

fact_pairs contains [id, value] if {
	some id in ["approved", "all-to-charity"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["approved", "all-to-charity"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT approved the activity
met contains "approved" if facts.approved == true

# (b) everything it raises, less reasonable costs, goes to the garden group,
#     MLT or another tax-exempt charity
met contains "charitable" if facts["all-to-charity"] == true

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
#     approved: "Any fundraising in the garden needs MLT’s approval."
#     charitable: "Everything raised, less reasonable costs, goes to the garden,
#       MLT, or another tax-exempt charity."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
