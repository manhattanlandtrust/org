# METADATA
# title: "When the conflict of interest policy applies"
# description: >-
#   To protect MLT’s interest in any arrangement that might benefit an officer
#   or Director, or be an excess benefit. It adds to the law,
#   and does not replace it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-the-conflict-of-interest-policy-applies"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "when-the-conflict-policy-applies"
#     title: "When the conflict of interest policy applies"
#     comments: "file://./comments.md#when-the-conflict-of-interest-policy-applies"
#     kind: "permission"
#     topic: "conduct"
#     subject: "An arrangement MLT is considering"
#     verb: "is"
#     action: "clear of the conflict of interest policy"
#     facts:
#       - id: "involves-an-officer-or-director"
#         type: "yes-no"
#         label: "it involves an officer or Director"
#         negative: "it involves no officer or Director"
#       - id: "might-benefit-them"
#         type: "yes-no"
#         label: "it might benefit their private interest"
#         negative: "it would benefit no one’s private interest"
#     requirements:
#       - id: "no-benefit"
#         condition:
#           match: "all"
#           tests: [{fact: "might-benefit-them", is: false}]
#         unless:
#           match: "all"
#           tests: [{fact: "involves-an-officer-or-director", is: false}]
#         reason: "It might benefit an officer or Director:
#           follow the conflict of interest procedure."
#     covers: "conflicts-of-interest"
package handbook.mlt.policies["when-the-conflict-policy-applies"]

import rego.v1

# METADATA
# title: "When the conflict of interest policy applies"
# description: >-
#   An arrangement MLT is considering is clear of the conflict of interest
#   policy only if it would benefit no one’s private interest,
#   unless it involves no officer or Director.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "involves-an-officer-or-director"
#     - "might-benefit-them"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# involves-an-officer-or-director: whether it involves an officer or Director;
# true or false
# might-benefit-them: whether it might benefit their private interest;
# true or false
told_fact("involves-an-officer-or-director") := input.facts["involves-an-officer-or-director"] if {
	is_boolean(input.facts["involves-an-officer-or-director"])
}

told_fact("might-benefit-them") := input.facts["might-benefit-them"] if is_boolean(input.facts["might-benefit-them"])

fact_pairs contains [id, value] if {
	some id in ["involves-an-officer-or-director", "might-benefit-them"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["involves-an-officer-or-director", "might-benefit-them"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it would benefit no one’s private interest,
#     unless it involves no officer or Director
met contains "no-benefit" if facts["might-benefit-them"] == false

# When (a) is not asked.
waived contains "no-benefit" if facts["involves-an-officer-or-director"] == false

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
#     "no-benefit": "It might benefit an officer or Director:
#       follow the conflict of interest procedure."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
