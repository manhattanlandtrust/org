# METADATA
# title: "Using the licensed land"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-the-licensed-land"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-the-licensed-land"
#     title: "Using the licensed land"
#     comments: "file://./comments.md#using-the-licensed-land"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A use of the land"
#     verb: "is"
#     action: "within the license"
#     facts:
#       - id: "as-a-community-garden"
#         type: "yes-no"
#         label: "it is as a community garden"
#         negative: "it is not as a community garden"
#       - id: "open-to-the-public"
#         type: "yes-no"
#         label: "the group, its guests and the public may use it"
#         negative: "it keeps the public out"
#     requirements:
#       - id: "garden"
#         condition:
#           match: "all"
#           tests: [{fact: "as-a-community-garden", is: true}]
#         reason: "The land is licensed as a community garden."
#       - id: "public"
#         condition:
#           match: "all"
#           tests: [{fact: "open-to-the-public", is: true}]
#         reason: "It is dedicated for public use."
#     bindsFollowers: true
package handbook.mlt.policies["using-the-licensed-land"]

import rego.v1

# METADATA
# title: "Using the licensed land"
# description: >-
#   A use of the land is within the license only if all of these are true:
#
#   (a) it is as a community garden;
#
#   (b) the group, its guests and the public may use it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "as-a-community-garden"
#     - "open-to-the-public"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "using-the-licensed-land"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# as-a-community-garden: whether it is as a community garden; true or false
# open-to-the-public: whether the group, its guests and the public may use it;
# true or false
told_fact("as-a-community-garden") := input.facts["as-a-community-garden"] if {
	is_boolean(input.facts["as-a-community-garden"])
}

told_fact("open-to-the-public") := input.facts["open-to-the-public"] if is_boolean(input.facts["open-to-the-public"])

fact_pairs contains [id, value] if {
	some id in ["as-a-community-garden", "open-to-the-public"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["as-a-community-garden", "open-to-the-public"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is as a community garden
met contains "garden" if facts["as-a-community-garden"] == true

# (b) the group, its guests and the public may use it
met contains "public" if facts["open-to-the-public"] == true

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
#     garden: "The land is licensed as a community garden."
#     public: "It is dedicated for public use."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
