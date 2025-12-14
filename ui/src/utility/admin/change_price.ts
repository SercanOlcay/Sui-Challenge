import { Transaction } from "@mysten/sui/transactions";

export const changePrice = (
  packageId: string,
  listHeroId: string,
  newPriceInSui: string,
  adminCapId: string
) => {
  const tx = new Transaction();

  // 1. Fiyatı MIST'e çevir (1 SUI = 1 Milyar MIST)
  const newPriceInMist = BigInt(parseFloat(newPriceInSui) * 1_000_000_000);

  // 2. Move fonksiyonunu çağır
  tx.moveCall({
    target: `${packageId}::marketplace::change_the_price`,
    arguments: [
      tx.object(adminCapId),       // Admin yetkisi
      tx.object(listHeroId),       // Satıştaki ürün
      tx.pure.u64(newPriceInMist), // Yeni fiyat
    ],
  });

  return tx;
};