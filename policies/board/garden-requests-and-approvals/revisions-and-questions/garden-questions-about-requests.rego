# METADATA
# title: "Questions about requests"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#questions-about-requests"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-questions-about-requests"
#     title: "Questions about requests"
#     comments: "file://./comments.md#questions-about-requests"
#     kind: "statement"
#     topic: "communications"
#     terms:
#       - id: "contact"
#         label: "Who answers questions"
#         type: "text"
#         value: "[MLT Representative / Title]"
#     bindsFollowers: true
package handbook.mlt.policies["garden-questions-about-requests"]

import rego.v1

# METADATA
# title: "Questions about requests"
# description: >-
#   MLT may update this policy at its discretion.
#   Questions go to [MLT Representative / Title].
# entrypoint: true
# custom:
#   kind: statement
#   topic: "communications"
#   terms:
#     - "contact"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT may update this policy at its discretion.
#   Questions go to [MLT Representative / Title].
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Who answers questions
	"contact": "[MLT Representative / Title]",
}
