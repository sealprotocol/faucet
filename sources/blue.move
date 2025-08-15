module blue::blue {
    use std::option::some;
    use sui::coin::{Self, Coin, TreasuryCap, create_currency};
    use sui::transfer::{public_freeze_object, public_transfer};
    use sui::url;
    use sui::url::Url;
    use sui::tx_context::TxContext;

    public struct BLUE has drop {}

    fun init(coin: BLUE, ctx: &mut TxContext) {
        let url = url::new_unsafe_from_bytes(b"https://bafybeih2dka7qas7k6uyw2upo7xrlhxg4b7djvcg24nriov2glb7tygqc4.ipfs.w3s.link/blue.png");
        let pic = some<Url>(url);
        let (mut treasury, metadata) = create_currency(
            coin,
            6,
            b"BLUE",
            b"BLUE Coin",
            b"this is BLUE Coin.",
            pic,
            ctx,
        );
        public_freeze_object(metadata);
        // 先铸造代币，再转移treasury
        mint(&mut treasury, 100000000000000, ctx);
        public_transfer(treasury, ctx.sender());
    }

    public entry fun mint(
        treasure_cap: &mut TreasuryCap<BLUE>,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let coin = coin::mint<BLUE>(treasure_cap, amount, ctx);
        transfer::public_transfer(coin, tx_context::sender(ctx));
    }

    public fun burn(
        treasure_cap: &mut TreasuryCap<BLUE>,
        coin: Coin<BLUE>
    ) {
        coin::burn(treasure_cap, coin);
    }
}