module seal::seal {
    use std::option::some;
    use sui::coin::{Self, Coin, TreasuryCap, create_currency};
    use sui::transfer::{public_freeze_object, public_transfer};
    use sui::url;
    use sui::url::Url;
    use sui::tx_context::TxContext;

    public struct SEAL has drop {}

    fun init(coin: SEAL, ctx: &mut TxContext) {
        let url = url::new_unsafe_from_bytes(b"https://i.meee.com.tw/SdliTGK.png");
        let pic = some<Url>(url);
        let (mut treasury, metadata) = create_currency(
            coin,
            6,
            b"SEAL",
            b"SEAL Coin",
            b"this is SEAL Coin.",
            pic,
            ctx,
        );
        public_freeze_object(metadata);
        // 先铸造代币，再转移treasury
        mint(&mut treasury, 100000000000000, ctx);
        public_transfer(treasury, ctx.sender());
    }

    public entry fun mint(
        treasure_cap: &mut TreasuryCap<SEAL>,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let coin = coin::mint<SEAL>(treasure_cap, amount, ctx);
        transfer::public_transfer(coin, tx_context::sender(ctx));
    }

    public fun burn(
        treasure_cap: &mut TreasuryCap<SEAL>,
        coin: Coin<SEAL>
    ) {
        coin::burn(treasure_cap, coin);
    }
}