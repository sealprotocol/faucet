#[allow(duplicate_alias)]
module faucet::faucet {
    use sui::coin;
    use sui::balance;
    use sui::clock;
    use sui::tx_context;
    use sui::transfer;
    use sui::object;
    use sui::table;

    // Token type definitions (for local testing)
    use wal::wal::WAL;
    use usdc::usdc::USDC;
    use deep::deep::DEEP;
    use ika::ika::IKA;
    use blue::blue::BLUE;
    use seal::seal::SEAL;

    // Constants
    const CLAIM_AMOUNT: u64 = 100_000_000; // 100 tokens with 6 decimals
    const CLAIM_INTERVAL: u64 = 86_400_000; // 24 hours in milliseconds

    // Errors
    const EInsufficientBalance: u64 = 0;
    const EClaimTooSoon: u64 = 1;

    // Faucet storage
    public struct Faucet has key {
        id: object::UID,
        wal: balance::Balance<WAL>,
        usdc: balance::Balance<USDC>,
        deep: balance::Balance<DEEP>,
        ika: balance::Balance<IKA>,
        blue: balance::Balance<BLUE>,
        seal: balance::Balance<SEAL>,
        last_claim: table::Table<address, u64>,
    }

    // Initialize the faucet
    fun init(ctx: &mut tx_context::TxContext) {
        let faucet = Faucet {
            id: object::new(ctx),
            wal: balance::zero(),
            usdc: balance::zero(),
            deep: balance::zero(),
            ika: balance::zero(),
            blue: balance::zero(),
            seal: balance::zero(),
            last_claim: table::new(ctx),
        };
        transfer::share_object(faucet);
    }

    // Deposit tokens into the faucet
    public entry fun deposit_wal(faucet: &mut Faucet, coin: coin::Coin<WAL>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.wal, balance);
    }

    public entry fun deposit_usdc(faucet: &mut Faucet, coin: coin::Coin<USDC>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.usdc, balance);
    }

    public entry fun deposit_deep(faucet: &mut Faucet, coin: coin::Coin<DEEP>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.deep, balance);
    }

    public entry fun deposit_ika(faucet: &mut Faucet, coin: coin::Coin<IKA>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.ika, balance);
    }

    public entry fun deposit_blue(faucet: &mut Faucet, coin: coin::Coin<BLUE>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.blue, balance);
    }

    public entry fun deposit_seal(faucet: &mut Faucet, coin: coin::Coin<SEAL>) {
        let balance = coin::into_balance(coin);
        balance::join(&mut faucet.seal, balance);
    }

    // Claim tokens
    public entry fun claim(
        faucet: &mut Faucet,
        clock: &clock::Clock,
        ctx: &mut tx_context::TxContext
    ) {
        let sender = tx_context::sender(ctx);
        let current_time = clock::timestamp_ms(clock);

        // Check last claim time
        let can_claim = if (table::contains(&faucet.last_claim, sender)) {
            let last_time = *table::borrow(&faucet.last_claim, sender);
            current_time >= last_time + CLAIM_INTERVAL
        } else {
            true
        };
        assert!(can_claim, EClaimTooSoon);

        // Update last claim time
        if (table::contains(&faucet.last_claim, sender)) {
            *table::borrow_mut(&mut faucet.last_claim, sender) = current_time;
        } else {
            table::add(&mut faucet.last_claim, sender, current_time);
        };

        // Check and transfer WAL
        assert!(balance::value(&faucet.wal) >= CLAIM_AMOUNT, EInsufficientBalance);
        let wal_coin = coin::take(&mut faucet.wal, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(wal_coin, sender);

        // Check and transfer USDC
        assert!(balance::value(&faucet.usdc) >= CLAIM_AMOUNT, EInsufficientBalance);
        let usdc_coin = coin::take(&mut faucet.usdc, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(usdc_coin, sender);

        // Check and transfer DEEP
        assert!(balance::value(&faucet.deep) >= CLAIM_AMOUNT, EInsufficientBalance);
        let deep_coin = coin::take(&mut faucet.deep, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(deep_coin, sender);

        // Check and transfer IKA
        assert!(balance::value(&faucet.ika) >= CLAIM_AMOUNT, EInsufficientBalance);
        let ika_coin = coin::take(&mut faucet.ika, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(ika_coin, sender);

        // Check and transfer BLUE
        assert!(balance::value(&faucet.blue) >= CLAIM_AMOUNT, EInsufficientBalance);
        let blue_coin = coin::take(&mut faucet.blue, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(blue_coin, sender);

        // Check and transfer SEAL
        assert!(balance::value(&faucet.seal) >= CLAIM_AMOUNT, EInsufficientBalance);
        let seal_coin = coin::take(&mut faucet.seal, CLAIM_AMOUNT, ctx);
        transfer::public_transfer(seal_coin, sender);
    }

    // View faucet balances
    public fun get_balances(faucet: &Faucet): (u64, u64, u64, u64, u64, u64) {
        (
            balance::value(&faucet.wal),
            balance::value(&faucet.usdc),
            balance::value(&faucet.deep),
            balance::value(&faucet.ika),
            balance::value(&faucet.blue),
            balance::value(&faucet.seal)
        )
    }
}