import { Transaction } from "@mysten/sui/transactions";

export const transferHero = (heroId: string, to: string) => {
  const tx = new Transaction();

  // Direkt obje transferi
  tx.transferObjects(
      [tx.object(heroId)], // Gönderilecek kahraman
      tx.pure.address(to)  // Alıcı adresi
  );

  return tx;
};