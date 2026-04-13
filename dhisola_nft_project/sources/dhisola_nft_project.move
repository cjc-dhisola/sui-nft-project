/*
/// Module: dhisola_nft_project
module dhisola_nft_project::dhisola_nft_project;
*/
module nft_project::hero_minter {
    use std::string::{Self, String};
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use sui::clock::{Self, Clock};
    use sui::event;

    // ==========================================
    // STRUCTS & EVENTS
    // ==========================================
    
    /// The NFT Object
    public struct Hero has key, store {
        id: UID,
        name: String,
        trait_class: String,
        birthdate_ms: u64,
    }

    /// Event emitted when a Hero is minted
    public struct HeroMinted has copy, drop {
        hero_id: sui::object::ID,
        trait_class: String,
        minter: address,
    }

    // ==========================================
    // FUNCTIONS
    // ==========================================

    /// Mint a pseudo-random Hero using the system Clock
    public fun mint_hero(clock: &Clock, ctx: &mut TxContext) {
        // 1. Get the current timestamp in milliseconds
        let timestamp = clock::timestamp_ms(clock);
        
        // 2. Generate pseudo-randomness using modulo arithmetic
        // timestamp % 3 will always return 0, 1, or 2
        let random_seed = timestamp % 3;
        
        // 3. Assign a trait based on the seed
        let trait_class = if (random_seed == 0) {
            string::utf8(b"Warrior")
        } else if (random_seed == 1) {
            string::utf8(b"Mage")
        } else {
            string::utf8(b"Rogue")
        };

        // 4. Construct a dynamic name string
        let mut hero_name = string::utf8(b"Temporal ");
        string::append(&mut hero_name, trait_class);

        // 5. Create the NFT object
        let new_hero = Hero {
            id: object::new(ctx),
            name: hero_name,
            trait_class: trait_class,
            birthdate_ms: timestamp,
        };

        // Emit the minting event
        event::emit(HeroMinted {
            hero_id: object::id(&new_hero),
            trait_class: new_hero.trait_class,
            minter: tx_context::sender(ctx),
        });

        // 6. Transfer the NFT to the wallet that called the function
        transfer::public_transfer(new_hero, tx_context::sender(ctx));
    }
}
// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions

