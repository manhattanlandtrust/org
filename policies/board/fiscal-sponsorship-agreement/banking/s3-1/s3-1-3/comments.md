# Comments on [§ 3.1.3 Minimum Balance](./page.md)

> [!NOTE]
> **Not binding.** How a program reads the words, and why.
> Only the words in [page.md](./page.md) are binding,
> and where these comments say otherwise, page.md governs.

## The minimum balance

### How it is read

Money in a garden’s sub-account may be spent only if all of these are true:

- (a) the balance after spending it is at least the bank’s minimum balance;
- (b) it is the garden’s own money.

### Purpose

A sub-account below the bank’s minimum costs fees,
and what MLT puts in to restore it is not the garden’s to spend.

### Notes

From the Fiscal Sponsorship Agreement, [§ 3.1.3](./page.md).

### Examples

- **Spending $200 of $2,000, with a $1,500 minimum**:
  The balance after spending it is $1,800,
  the bank’s minimum balance is $1,500,
  and it is the garden’s own money.
  The answer is yes.
- **Spending $600 of $2,000, with a $1,500 minimum**:
  The balance after spending it is $1,400,
  the bank’s minimum balance is $1,500,
  and it is the garden’s own money.
  The answer is no, because of (a).
- **Spending what MLT put in to restore the minimum**:
  The balance after spending it is $1,500,
  the bank’s minimum balance is $1,500,
  and it is money MLT put in to restore the minimum.
  The answer is no, because of (b).
