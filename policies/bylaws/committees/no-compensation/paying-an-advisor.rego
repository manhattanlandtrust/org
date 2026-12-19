# METADATA
# title: "Paying an advisor"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#paying-an-advisor"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "paying-an-advisor"
#     title: "Paying an advisor"
#     comments: "file://./comments.md#paying-an-advisor"
#     kind: "permission"
#     topic: "money"
#     subject: "A payment to a member of a committee"
#     action: "be made"
#     facts:
#       - id: "salary"
#         type: "yes-no"
#         label: "it is a salary or fee for serving"
#         negative: "it is a reimbursement"
#       - id: "reimbursement-authorized"
#         type: "yes-no"
#         label: "the Board authorized it, for what they spent on MLT’s behalf"
#         negative: "the Board has not authorized it"
#     requirements:
#       - id: "no-salary"
#         condition: {match: "all", tests: [{fact: "salary", is: false}]}
#         reason: "Nobody is paid for serving on a committee."
#       - id: "authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "reimbursement-authorized", is: true}]
#         reason: "The Board authorizes any reimbursement."
#     standard: "finances.fairgarden.org/policies/advisor-pay"
#     setBy: ["the-boards-reimbursable-expenses"]
package handbook.mlt.policies["paying-an-advisor"]

import rego.v1

# METADATA
# title: "Paying an advisor"
# description: >-
#   A payment to a member of a committee may be made only
#   if all of these are true:
#
#   (a) it is a reimbursement;
#
#   (b) the Board authorized it, for what they spent on MLT’s behalf.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "salary"
#     - "reimbursement-authorized"
#   standard: "finances.fairgarden.org/policies/advisor-pay"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# salary: whether it is a salary or fee for serving; true or false
# reimbursement-authorized: whether the Board authorized it,
# for what they spent on MLT’s behalf; true or false
told_fact("salary") := input.facts.salary if is_boolean(input.facts.salary)

told_fact("reimbursement-authorized") := input.facts["reimbursement-authorized"] if {
	is_boolean(input.facts["reimbursement-authorized"])
}

fact_pairs contains [id, value] if {
	some id in ["salary", "reimbursement-authorized"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["salary", "reimbursement-authorized"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a reimbursement
met contains "no-salary" if facts.salary == false

# (b) the Board authorized it, for what they spent on MLT’s behalf
met contains "authorized" if facts["reimbursement-authorized"] == true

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
#     "no-salary": "Nobody is paid for serving on a committee."
#     authorized: "The Board authorizes any reimbursement."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
