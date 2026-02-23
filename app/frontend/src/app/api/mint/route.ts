import { NextResponse } from "next/server";
import { createPublicClient, createWalletClient, http, keccak256, toBytes } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { celoSepolia } from "viem/chains";

function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

function normalizePrivateKey(raw: string): `0x${string}` {
  let pk = raw.trim();

  if (
    (pk.startsWith('"') && pk.endsWith('"')) ||
    (pk.startsWith("'") && pk.endsWith("'"))
  ) {
    pk = pk.slice(1, -1).trim();
  }

  if (!pk.startsWith("0x")) pk = `0x${pk}`;

  if (!/^0x[0-9a-fA-F]{64}$/.test(pk)) {
    throw new Error(
      `MINTER_PRIVATE_KEY invalid. Expected 0x + 64 hex chars. Got length=${pk.length}`
    );
  }

  return pk as `0x${string}`;
}

export async function POST(req: Request) {
  try {
    // 🔐 Basic API key protection
    const apiKey = req.headers.get("x-api-key");
    if (apiKey !== process.env.MINT_API_KEY) {
      return NextResponse.json(
        { error: "Unauthorized" },
        { status: 401 }
      );
    }

    const body = await req.json();
    const { to } = body;

    const rpcUrl = requireEnv("RPC_URL");
    const contractAddress = requireEnv("NEXT_PUBLIC_CONTRACT_ADDRESS") as `0x${string}`;
    const privateKey = normalizePrivateKey(requireEnv("MINTER_PRIVATE_KEY"));

    const account = privateKeyToAccount(privateKey);

    const publicClient = createPublicClient({
      chain: celoSepolia,
      transport: http(rpcUrl),
    });

    const walletClient = createWalletClient({
      account,
      chain: celoSepolia,
      transport: http(rpcUrl),
    });

    // Generate proper bytes32 order hash
    const orderId = crypto.randomUUID();
    const orderHash = keccak256(toBytes(orderId));

    // ABI minimal for mintFromOrder
    const abi = [
      {
        name: "mintFromOrder",
        type: "function",
        stateMutability: "nonpayable",
        inputs: [
          { name: "to", type: "address" },
          { name: "orderIdHash", type: "bytes32" },
        ],
        outputs: [],
      },
    ] as const;

    const { request } = await publicClient.simulateContract({
      address: contractAddress,
      abi,
      functionName: "mintFromOrder",
      args: [to, orderHash],
      account,
    });

    const txHash = await walletClient.writeContract(request);

    return NextResponse.json({
      success: true,
      txHash,
      orderId,
      orderHash,
    });
  } catch (err: any) {
    console.error("Mint API error:", err);
    return NextResponse.json(
      { error: err.message || "Mint failed" },
      { status: 500 }
    );
  }
}