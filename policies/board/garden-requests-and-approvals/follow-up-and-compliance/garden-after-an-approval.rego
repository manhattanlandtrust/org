# METADATA
# title: "After an approval"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#after-an-approval"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-after-an-approval"
#     title: "After an approval"
#     comments: "file://./comments.md#after-an-approval"
#     kind: "permission"
#     topic: "money"
#     subject: "An approved request"
#     verb: "is"
#     action: "followed up as it should be"
#     facts:
#       - id: "records-kept"
#         type: "yes-no"
#         label: "the garden keeps its records of expenses,
#           receipts or outcomes"
#         negative: "the garden kept no records"
#       - id: "changed-significantly"
#         type: "yes-no"
#         label: "its scope or cost changed significantly"
#         negative: "it went ahead as approved"
#       - id: "approved-again"
#         type: "yes-no"
#         label: "MLT approved the change"
#         negative: "MLT has not approved the change"
#     requirements:
#       - id: "records"
#         condition: {match: "all", tests: [{fact: "records-kept", is: true}]}
#         reason: "The Garden keeps records, as the FSA’s reporting asks."
#       - id: "again"
#         condition: {match: "all", tests: [{fact: "approved-again", is: true}]}
#         unless:
#           match: "all"
#           tests: [{fact: "changed-significantly", is: false}]
#         reason: "A significant change goes back to MLT."
#     bindsFollowers: true
package handbook.mlt.policies["garden-after-an-approval"]

import rego.v1

# METADATA
# title: "After an approval"
# description: >-
#   An approved request is followed up as it should be only
#   if all of these are true:
#
#   (a) the garden keeps its records of expenses, receipts or outcomes;
#
#   (b) MLT approved the change, unless it went ahead as approved.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "records-kept"
#     - "changed-significantly"
#     - "approved-again"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# records-kept: whether the garden keeps its records of expenses,
# receipts or outcomes; true or false
# changed-significantly: whether its scope or cost changed significantly;
# true or false
# approved-again: whether MLT approved the change; true or false
told_fact("records-kept") := input.facts["records-kept"] if is_boolean(input.facts["records-kept"])

told_fact("changed-significantly") := input.facts["changed-significantly"] if {
	is_boolean(input.facts["changed-significantly"])
}

told_fact("approved-again") := input.facts["approved-again"] if is_boolean(input.facts["approved-again"])

fact_pairs contains [id, value] if {
	some id in ["records-kept", "changed-significantly", "approved-again"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["records-kept", "changed-significantly", "approved-again"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden keeps its records of expenses, receipts or outcomes
met contains "records" if facts["records-kept"] == true

# (b) MLT approved the change, unless it went ahead as approved
met contains "again" if facts["approved-again"] == true

# When (b) is not asked.
waived contains "again" if facts["changed-significantly"] == false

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
#     records: "The Garden keeps records, as the FSA’s reporting asks."
#     again: "A significant change goes back to MLT."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
