import { Transaction } from "@mysten/sui/transactions";

export const transferAdminCap = (adminCapId: string, to: string) => {
  const tx = new Transaction();

  // Bu bir moveCall değil, direkt obje transferidir
  tx.transferObjects(
      [tx.object(adminCapId)], // Gönderilecek obje (AdminCap)
      tx.pure.address(to)      // Alıcı adresi
  );

  return tx;
};