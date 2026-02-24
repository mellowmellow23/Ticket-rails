"use client";

import { useState } from "react";
import {
  useAccount,
  useChainId,
  useConnect,
  useDisconnect,
  useReadContract,
} from "wagmi";

import { celoSepolia } from "@/lib/wagmi";
import { EVENT_TICKET_ADDRESS, EVENT_TICKET_ABI } from "@/lib/contract";

type MintResult = {
  txHash: string;
  orderId: string;
  orderHash: string;
};

export default function Home() {
  // Wallet
  const { address, isConnected } = useAccount();
  const chainId = useChainId();
  const { connect, connectors, status: connectStatus, error: connectError } = useConnect();
  const { disconnect } = useDisconnect();

  const onCeloSepolia = chainId === celoSepolia.id;

  // Contract reads
  const { data: totalMinted, refetch: refetchTotalMinted } = useReadContract({
    address: EVENT_TICKET_ADDRESS,
    abi: EVENT_TICKET_ABI,
    functionName: "totalMinted",
    query: { enabled: true },
  });

  const { data: maxSupply } = useReadContract({
    address: EVENT_TICKET_ADDRESS,
    abi: EVENT_TICKET_ABI,
    functionName: "maxSupply",
    query: { enabled: true },
  });

  const { data: used1, refetch: refetchUsed1 } = useReadContract({
    address: EVENT_TICKET_ADDRESS,
    abi: EVENT_TICKET_ABI,
    functionName: "used",
    args: [BigInt(1)],
    query: { enabled: true },
  });

  // Mint via backend
  const [minting, setMinting] = useState(false);
  const [mintResult, setMintResult] = useState<MintResult | null>(null);
  const [mintError, setMintError] = useState<string | null>(null);

  async function mintTicket() {
    if (!address) return;

    setMinting(true);
    setMintError(null);
    setMintResult(null);

    try {
      const res = await fetch("/api/mint", {
       method: "POST",
       headers: {
        "content-type": "application/json",
        "x-api-key": process.env.NEXT_PUBLIC_MINT_API_KEY ?? "",
     },
      body: JSON.stringify({ to: address }),
    });

      const data = await res.json();
      if (!res.ok) throw new Error(data?.error || "Mint failed");

      setMintResult(data);

      // After mint, refresh reads (may take a moment for chain to index)
      setTimeout(() => {
        refetchTotalMinted();
        refetchUsed1();
      }, 1500);
    } catch (e: any) {
      setMintError(e?.message ?? "Unknown error");
    } finally {
      setMinting(false);
    }
  }

  return (
    <main className="min-h-screen flex items-center justify-center p-6">
      <div className="w-full max-w-lg rounded-2xl border p-6 space-y-4">
        <h1 className="text-2xl font-semibold">Ticket Rails MVP</h1>

        {/* Wallet Controls */}
        {!isConnected ? (
          <button
            className="rounded-xl border px-4 py-2 w-full"
            onClick={() => connect({ connector: connectors[0] })}
            disabled={connectStatus === "pending"}
          >
            {connectStatus === "pending" ? "Connecting..." : "Connect MetaMask"}
          </button>
        ) : (
          <button
            className="rounded-xl border px-4 py-2 w-full"
            onClick={() => disconnect()}
          >
            Disconnect
          </button>
        )}

        {connectError && (
          <div className="text-sm text-red-600 break-words">
            Wallet error: {connectError.message}
          </div>
        )}

        {/* Connected info */}
        {isConnected && (
          <div className="text-sm space-y-2">
            <div>
              <span className="font-medium">Address:</span> {address}
            </div>
            <div>
              <span className="font-medium">Chain ID:</span> {chainId}{" "}
              {onCeloSepolia ? "✅" : "❌ Switch to Celo Sepolia (11142220)"}
            </div>
          </div>
        )}

        {/* Contract section */}
        {isConnected && onCeloSepolia && (
          <div className="text-sm space-y-2 border-t pt-4">
            <div className="font-medium">Contract</div>
            <div className="break-all">{EVENT_TICKET_ADDRESS}</div>

            <div>Total minted: {totalMinted?.toString() ?? "…"}</div>
            <div>Max supply: {maxSupply?.toString() ?? "…"}</div>
            <div>
              Ticket #1 used:{" "}
              {used1 === undefined ? "…" : used1 ? "true" : "false"}
            </div>

            {/* Mint block */}
            <div className="border-t pt-4 space-y-3">
              <button
                className="rounded-xl border px-4 py-2 w-full"
                onClick={mintTicket}
                disabled={minting}
              >
                {minting ? "Minting..." : "Mint Ticket (server mints)"}
              </button>

              <div className="text-xs text-gray-500">
                Note: this button calls <code>/api/mint</code>. It will only work
                after you create the backend route and set server env vars.
              </div>

              {mintError && (
                <div className="text-sm text-red-600 break-words">
                  Error: {mintError}
                </div>
              )}

              {mintResult && (
                <div className="text-sm space-y-1 break-words">
                  <div className="font-medium">Mint submitted</div>
                  <div>
                    Tx:{" "}
                    <a
                      className="underline"
                      href={`https://celo-sepolia.blockscout.com/tx/${mintResult.txHash}`}
                      target="_blank"
                      rel="noreferrer"
                    >
                      {mintResult.txHash}
                    </a>
                  </div>
                  <div>orderId: {mintResult.orderId}</div>
                  <div>orderHash: {mintResult.orderHash}</div>
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </main>
  );
}