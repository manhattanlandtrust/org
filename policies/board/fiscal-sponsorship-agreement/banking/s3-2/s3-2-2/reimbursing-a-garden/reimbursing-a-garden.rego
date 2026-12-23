# METADATA
# title: "Reimbursing a garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reimbursing-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reimbursing-a-garden"
#     title: "Reimbursing a garden"
#     comments: "file://./comments.md#reimbursing-a-garden"
#     kind: "permission"
#     topic: "money"
#     subject: "A reimbursement or purchase for a garden under Option B"
#     action: "be made"
#     facts:
#       - id: "approved"
#         type: "yes-no"
#         label: "it was approved as § 6.3 says"
#         negative: "it was not approved"
#       - id: "receipts-given"
#         type: "yes-no"
#         label: "the garden gave the receipts or documents asked for"
#         negative: "the receipts are missing"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         reason: "Every reimbursement and purchase follows the
#           approval procedure."
#       - id: "receipts"
#         condition: {match: "all", tests: [{fact: "receipts-given", is: true}]}
#         reason: "The garden submits receipts."
#     bindsFollowers: true
package handbook.mlt.policies["reimbursing-a-garden"]

import rego.v1

# METADATA
# title: "Reimbursing a garden"
# description: >-
#   A reimbursement or purchase for a garden under Option B may be made only
#   if all of these are true:
#
#   (a) it was approved as § 6.3 says;
#
#   (b) the garden gave the receipts or documents asked for.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved"
#     - "receipts-given"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "reimbursing-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved: whether it was approved as § 6.3 says; true or false
# receipts-given: whether the garden gave the receipts or documents asked for;
# true or false
told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

told_fact("receipts-given") := input.facts["receipts-given"] if is_boolean(input.facts["receipts-given"])

fact_pairs contains [id, value] if {
	some id in ["approved", "receipts-given"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["approved", "receipts-given"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was approved as § 6.3 says
met contains "approved" if facts.approved == true

# (b) the garden gave the receipts or documents asked for
met contains "receipts" if facts["receipts-given"] == true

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
#     approved: "Every reimbursement and purchase follows the
#       approval procedure."
#     receipts: "The garden submits receipts."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
