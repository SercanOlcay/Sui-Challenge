import { Transaction } from "@mysten/sui/transactions";

export const delist = (
  packageId: string,
  listHeroId: string,
  adminCapId: string,
) => {
  const tx = new Transaction();

  tx.moveCall({
    target: `${packageId}::marketplace::delist`,
    arguments: [
        tx.object(adminCapId), // Admin yetkisi
        tx.object(listHeroId)  // Kaldırılacak ürün
    ],
  });

  return tx;
};