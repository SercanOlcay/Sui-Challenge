module challenge::arena;

use challenge::hero::{Self, Hero};
use sui::event;

// ========= STRUCTS =========

public struct Arena has key, store {
    id: UID,
    warrior: Hero,
    owner: address,
}

// ========= EVENTS =========

public struct ArenaCreated has copy, drop {
    arena_id: ID,
    timestamp: u64,
}

public struct ArenaCompleted has copy, drop {
    winner_hero_id: ID,
    loser_hero_id: ID,
    timestamp: u64,
}

// ========= FUNCTIONS =========

public fun create_arena(hero: Hero, ctx: &mut TxContext) {

    // Arena objesini oluşturuyoruz
    let arena = Arena {
        id: object::new(ctx),
        warrior: hero,
        owner: tx_context::sender(ctx),
    };

    // Arena oluşturulduğuna dair event yayınlıyoruz
    event::emit(ArenaCreated {
        arena_id: object::id(&arena),
        timestamp: tx_context::epoch_timestamp_ms(ctx),
    });

    // Arenayı paylaşılan obje (shared object) yapıyoruz ki başkaları savaşabilsin
    transfer::share_object(arena);
}

#[allow(lint(self_transfer))]
public fun battle(hero: Hero, arena: Arena, ctx: &mut TxContext) {
    
    // Arena objesini parçalara ayırıyoruz (içindeki warrior ve owner lazım)
    let Arena { id, warrior, owner } = arena;

    // Güçleri karşılaştırıyoruz: Meydan okuyan (hero) vs Arenadaki (warrior)
    if (hero::hero_power(&hero) > hero::hero_power(&warrior)) {
        // SEN KAZANDIN! (Meydan okuyan kazanırsa)
        
        let winner_id = object::id(&hero);
        let loser_id = object::id(&warrior);

        // İki kahramanı da kazanana (sana) gönderiyoruz
        // Hero başka modülde tanımlı olduğu için public_transfer kullanıyoruz
        transfer::public_transfer(hero, tx_context::sender(ctx));
        transfer::public_transfer(warrior, tx_context::sender(ctx));

        event::emit(ArenaCompleted {
            winner_hero_id: winner_id,
            loser_hero_id: loser_id,
            timestamp: tx_context::epoch_timestamp_ms(ctx),
        });

    } else {
        // KAYBETTİN! (Arena sahibi/warrior kazanırsa)
        
        let winner_id = object::id(&warrior);
        let loser_id = object::id(&hero);

        // İki kahramanı da arena sahibine gönderiyoruz
        transfer::public_transfer(hero, owner);
        transfer::public_transfer(warrior, owner);

        event::emit(ArenaCompleted {
            winner_hero_id: winner_id,
            loser_hero_id: loser_id,
            timestamp: tx_context::epoch_timestamp_ms(ctx),
        });
    };

    // Savaş bittiği için arenayı siliyoruz
    object::delete(id);
}