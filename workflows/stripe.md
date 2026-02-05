# Stripe Integration Reference (On-Demand Module)

Load this file when working on payment tasks (Has Payment = yes).

---

## MCP Setup

Configure in `.claude/settings.json`:
```json
{
  "mcpServers": {
    "stripe": {
      "command": "npx",
      "args": ["-y", "@stripe/mcp", "--tools=all", "--api-key=sk_test_..."]
    }
  }
}
```

> ⚠️ **Security Note**: `.claude/settings.json` may contain API keys. Ensure your project's `.gitignore` includes the `.claude/` directory to prevent keys from being committed to git.

Use **test mode keys** during development. Never configure live keys in MCP.

---

## CLI Quick Reference

```bash
brew install stripe/stripe-cli/stripe
stripe login
stripe listen --forward-to localhost:3000/api/webhooks/stripe
stripe trigger payment_intent.succeeded
stripe trigger customer.subscription.created
stripe events list --limit 5
```

---

## MCP → CLI Mapping

| Task | MCP Tool | CLI Fallback |
|---|---|---|
| Create product | `create_product` | `stripe products create` |
| Create price | `create_price` | `stripe prices create` |
| List products | `list_products` | `stripe products list` |
| Checkout session | `create_checkout_session` | `stripe checkout sessions create` |
| Retrieve customer | `retrieve_customer` | `stripe customers retrieve` |
| List subscriptions | `list_subscriptions` | `stripe subscriptions list` |
| Trigger webhook | N/A (CLI) | `stripe trigger <event>` |
| Listen webhooks | N/A (CLI) | `stripe listen --forward-to <url>` |

---

## Webhook Events

**One-time**: `checkout.session.completed`, `payment_intent.payment_failed`
**Subscriptions**: `customer.subscription.{created,updated,deleted}`, `invoice.payment_{succeeded,failed}`
**Account**: `customer.created`, `charge.dispute.created`

---

## PCI DSS Checklist

| # | Requirement | Verification Tool |
|---|---|---|
| 1 | Card data never touches server | Chrome DevTools: network → Stripe API only |
| 2 | Only Stripe.js/Elements for card input | GitHub: search_code for cardNumber |
| 3 | Amounts set server-side | Playwright: tamper price → verify rejection |
| 4 | Webhook signature verified | Code review: constructEvent call |
| 5 | No duplicate charges | Playwright: double-click → 1 charge |
| 6 | No test keys in production | GitHub: search for sk_test_ |
| 7 | Webhook secret not in frontend | GitHub: search STRIPE_WEBHOOK_SECRET in src/ |
| 8 | Refund ≤ original | Test: refund > amount → error |
| 9 | Consistent currency | Verify product/price/session match |
| 10 | Stripe.js from js.stripe.com | Chrome DevTools: network origin check |
