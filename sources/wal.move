module wal::wal {
    use std::option::some;
    use sui::coin::{Self, Coin, TreasuryCap, create_currency};
    use sui::transfer::{public_freeze_object, public_transfer};
    use sui::url;
    use sui::url::Url;
    use sui::tx_context::TxContext;

    public struct WAL has drop {}

    fun init(coin: WAL, ctx: &mut TxContext) {
        let url = url::new_unsafe_from_bytes(b"https://bafybeibsuufzmsxxyhu37yy7mdi4rkpr2bzdz2ierq6mevvuxkfphykxlu.ipfs.w3s.link/WAL.webp");
        let pic = some<Url>(url);
        let (mut treasury, metadata) = create_currency(
            coin,
            6,
            b"WAL",
            b"WAL Coin",
            b"this is WAL Coin.",
            pic,
            ctx,
        );
        public_freeze_object(metadata);
        // 先铸造代币，再转移treasury
        mint(&mut treasury, 100000000000000, ctx);
        public_transfer(treasury, ctx.sender());
    }

    public entry fun mint(
        treasure_cap: &mut TreasuryCap<WAL>,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let coin = coin::mint<WAL>(treasure_cap, amount, ctx);
        transfer::public_transfer(coin, tx_context::sender(ctx));
    }

    public fun burn(
        treasure_cap: &mut TreasuryCap<WAL>,
        coin: Coin<WAL>
    ) {
        coin::burn(treasure_cap, coin);
    }
}