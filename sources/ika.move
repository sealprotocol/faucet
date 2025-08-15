module ika::ika {
    use std::option::some;
    use sui::coin::{Self, Coin, TreasuryCap, create_currency};
    use sui::transfer::{public_freeze_object, public_transfer};
    use sui::url;
    use sui::url::Url;
    use sui::tx_context::TxContext;

    public struct IKA has drop {}

    fun init(coin: IKA, ctx: &mut TxContext) {
        let url = url::new_unsafe_from_bytes(b"https://bafybeidnqru6n6hjm5she3m53jsd6ytphy6lofdvsjqlhlbpvx73nbxr3i.ipfs.w3s.link/ika.png");
        let pic = some<Url>(url);
        let (mut treasury, metadata) = create_currency(
            coin,
            6,
            b"IKA",
            b"IKA Coin",
            b"this is IKA Coin.",
            pic,
            ctx,
        );
        public_freeze_object(metadata);
        // 先铸造代币，再转移treasury
        mint(&mut treasury, 100000000000000, ctx);
        public_transfer(treasury, ctx.sender());
    }

    public entry fun mint(
        treasure_cap: &mut TreasuryCap<IKA>,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let coin = coin::mint<IKA>(treasure_cap, amount, ctx);
        transfer::public_transfer(coin, tx_context::sender(ctx));
    }

    public fun burn(
        treasure_cap: &mut TreasuryCap<IKA>,
        coin: Coin<IKA>
    ) {
        coin::burn(treasure_cap, coin);
    }
}