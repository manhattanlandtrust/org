# METADATA
# title: "The checklist"
# custom:
#   checklist:
#     local:
#       - id: "garden-membership-rules"
#         title: "Who may join, and how"
#         asks: "What are your members responsible for,
#           and how do you accept new members?"
#         place: "bylaws"
#         starter: "who-belongs"
#       - id: "garden-keys"
#         title: "Keys to the garden"
#         asks: "How do you give out keys and combinations,
#           and what happens when one is misused?"
#         place: "pnp"
#         starter: "keys"
#       - id: "garden-petty-cash"
#         title: "Petty cash"
#         asks: "How much petty cash do you keep, what may it be spent on,
#           who keeps it, and how often is it refilled?"
#         place: "pnp"
#       - id: "garden-donation-boxes"
#         title: "Donation boxes"
#         asks: "Do you use fixed or portable donation boxes,
#           and who watches them at events?"
#         place: "pnp"
#       - id: "garden-small-expenses"
#         title: "Small expenses"
#         asks: "What may officers approve without a vote,
#           and what goes to a garden meeting?"
#         place: "pnp"
#         starter: "spending-money"
#       - id: "garden-misused-funds"
#         title: "Spending beyond the budget"
#         asks: "When a member spends more than was budgeted,
#           or on something the garden does not need, who covers it,
#           and who decides?"
#         place: "pnp"
package handbook.mlt.checklist

import rego.v1

# The checklist, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.checklist
}

local := record.local
