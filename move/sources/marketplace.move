module challenge::marketplace;

use challenge::hero::Hero;
use sui::coin::{Self, Coin};
use sui::event;
use sui::sui::SUI;

// ========= ERRORS =========

const EInvalidPayment: u64 = 1;

// ========= STRUCTS =========

public struct ListHero has key, store {
    id: UID,
    nft: Hero,
    price: u64,
    seller: address,
}

// ========= CAPABILITIES =========

public struct AdminCap has key, store {
    id: UID,
}

// ========= EVENTS =========

public struct HeroListed has copy, drop {
    list_hero_id: ID,
    price: u64,
    seller: address,
    timestamp: u64,
}

public struct HeroBought has copy, drop {
    list_hero_id: ID,
    price: u64,
    buyer: address,
    seller: address,
    timestamp: u64,
}

// ========= FUNCTIONS =========

fun init(ctx: &mut TxContext) {
    // Admin yetkisi (AdminCap) oluşturuyoruz
    let admin_cap = AdminCap {
        id: object::new(ctx)
    };
    
    // AdminCap'i yayınlayan kişiye gönderiyoruz
    transfer::public_transfer(admin_cap, tx_context::sender(ctx));
}

public fun list_hero(nft: Hero, price: u64, ctx: &mut TxContext) {
    // Listeleme objesi için yeni ID
    let id = object::new(ctx);
    let seller = tx_context::sender(ctx);

    // ListHero objesini oluşturuyoruz (Hero'yu içine paketliyoruz)
    let list_hero = ListHero {
        id,
        nft,
        price,
        seller,
    };

    // Satışa çıktı diye Event yayınlıyoruz
    event::emit(HeroListed {
        list_hero_id: object::id(&list_hero),
        price,
        seller,
        timestamp: tx_context::epoch_timestamp_ms(ctx),
    });

    // Herkes görebilsin/alabilsin diye paylaşıyoruz
    transfer::share_object(list_hero);
}

#[allow(lint(self_transfer))]
public fun buy_hero(list_hero: ListHero, coin: Coin<SUI>, ctx: &mut TxContext) {
    
    // ListHero paketini açıyoruz
    let ListHero { id, nft, price, seller } = list_hero;

    // Ödenen para ile fiyat aynı mı kontrol ediyoruz. Değilse hata veriyor.
    assert!(coin::value(&coin) == price, EInvalidPayment);

    // Parayı satıcıya gönderiyoruz
    transfer::public_transfer(coin, seller);

    // Hero'yu (NFT) satın alana (sender) gönderiyoruz
    transfer::public_transfer(nft, tx_context::sender(ctx));

    // Satın alma Event'i yayınlıyoruz
    event::emit(HeroBought {
        list_hero_id: object::uid_to_inner(&id),
        price,
        buyer: tx_context::sender(ctx),
        seller,
        timestamp: tx_context::epoch_timestamp_ms(ctx),
    });

    // Listeleme objesini siliyoruz (çünkü satış bitti)
    object::delete(id);
}

// ========= ADMIN FUNCTIONS =========

public fun delist(_: &AdminCap, list_hero: ListHero) {
    
    // Paketi açıyoruz (fiyat önemli değil)
    let ListHero { id, nft, price: _, seller } = list_hero;

    // Hero'yu orijinal sahibine (satıcıya) geri gönderiyoruz
    transfer::public_transfer(nft, seller);

    // Listeleme objesini siliyoruz
    object::delete(id);
}

public fun change_the_price(_: &AdminCap, list_hero: &mut ListHero, new_price: u64) {
    // Fiyatı güncelliyoruz
    list_hero.price = new_price;
}

// ========= GETTER FUNCTIONS =========

#[test_only]
public fun listing_price(list_hero: &ListHero): u64 {
    list_hero.price
}

// ========= TEST ONLY FUNCTIONS =========

#[test_only]
public fun test_init(ctx: &mut TxContext) {
    let admin_cap = AdminCap {
        id: object::new(ctx),
    };
    transfer::public_transfer(admin_cap, tx_context::sender(ctx));
}