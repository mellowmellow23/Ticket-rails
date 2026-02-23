This is a [Next.js](https://nextjs.org) project bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

You can start editing the page by modifying `app/page.tsx`. The page auto-updates as you edit the file.

This project uses [`next/font`](https://nextjs.org/docs/app/building-your-application/optimizing/fonts) to automatically optimize and load [Geist](https://vercel.com/font), a new font family for Vercel.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.


# Ticket Rails MVP (Celo Sepolia)

NFT ticketing MVP with role-based minting + on-chain check-in.

## What it does
- ERC721 tickets (minted only by `MINTER_ROLE`)
- One-time “order” minting (same order cannot mint twice)
- Check-in marks tickets as used (only `CHECKIN_ROLE`)
- Frontend connects MetaMask + reads contract state
- Backend endpoint mints tickets (server-side signer)

## Network
- Chain: **Celo Sepolia**
- Chain ID: **11142220**
- Explorer: Blockscout

## Deployed Contract
- `EventTicket`: `0xeA16136D325A1764937b9FC402ab21eed043B9fc`
- Verified on Blockscout: https://celo-sepolia.blockscout.com/address/0xea16136d325a1764937b9fc402ab21eed043b9fc

## Architecture
- `contracts/` Foundry project (Solidity + tests + scripts)
- `app/frontend/` Next.js frontend
- `app/frontend/src/app/api/mint` Next.js API route: server-side minting (holds MINTER key)

## Local development

### Contracts
```bash
cd contracts
forge test -vv