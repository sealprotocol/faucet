module deep::deep {
    use std::option::some;
    use sui::coin::{Self, Coin, TreasuryCap, create_currency};
    use sui::transfer::{public_freeze_object, public_transfer};
    use sui::url;
    use sui::url::Url;
    use sui::tx_context::TxContext;

    public struct DEEP has drop {}

    fun init(coin: DEEP, ctx: &mut TxContext) {
        let url = url::new_unsafe_from_bytes(b"https://bafybeiebvgjrlqfo72kxcbkxfq5vrjsx6572k3fuxtbjbbk7onnlncxh5m.ipfs.w3s.link/deep.png");
        let pic = some<Url>(url);
        let (mut treasury, metadata) = create_currency(
            coin,
            6,
            b"DEEP",
            b"DEEP Coin",
            b"this is DEEP Coin.",
            pic,
            ctx,
        );
        public_freeze_object(metadata);
        // 先铸造代币，再转移treasury
        mint(&mut treasury, 100000000000000, ctx);
        public_transfer(treasury, ctx.sender());
    }

    public entry fun mint(
        treasure_cap: &mut TreasuryCap<DEEP>,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let coin = coin::mint<DEEP>(treasure_cap, amount, ctx);
        transfer::public_transfer(coin, tx_context::sender(ctx));
    }

    public fun burn(
        treasure_cap: &mut TreasuryCap<DEEP>,
        coin: Coin<DEEP>
    ) {
        coin::burn(treasure_cap, coin);
    }
}