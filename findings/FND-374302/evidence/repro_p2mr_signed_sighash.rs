//! Repro for P2mrSigned omitting sighash_type in SatoshiPortal/bdk-hashcover@30a15c69.

use bdk_wallet::bitcoin::secp256k1::{Keypair, Secp256k1};
use bdk_wallet::bitcoin::{Amount, FeeRate, Psbt, ScriptBuf, TapSighashType};
use bdk_wallet::p2mr;
use bdk_wallet::shrincs::{self, Structure};
use bdk_wallet::test_utils::get_funded_wallet_single;
use bdk_wallet::Wallet;

fn setup_wallet(tag: u8) -> (Wallet, Keypair) {
    let ecc_secret: [u8; 32] = core::array::from_fn(|i| (i as u8).wrapping_mul(29) ^ tag ^ 0x80);
    let shrincs_seed: [u8; 48] = core::array::from_fn(|i| (i as u8).wrapping_mul(17) ^ tag);
    let ecc = Keypair::from_seckey_slice(&Secp256k1::new(), &ecc_secret).unwrap();
    let (shrincs_sk, _) = shrincs::scheme::keygen(&shrincs_seed, Structure::unbalanced(1)).unwrap();
    let desc = p2mr::wallet_descriptor(&ecc.x_only_public_key().0, &shrincs_sk.public_key());
    let (wallet, _) = get_funded_wallet_single(&desc);
    (wallet, ecc)
}

fn build_two_input_ecc_psbt(
    wallet: &mut Wallet,
    sh0: Option<TapSighashType>,
    sh1: Option<TapSighashType>,
) -> Psbt {
    let recipient = ScriptBuf::from_hex("0014c692ecf13534982a9a2834565cbd37add8027140").unwrap();
    let mut builder = wallet.build_tx();
    builder
        .add_recipient(recipient, Amount::from_sat(20_000))
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap())
        .p2mr_ecc_spend();
    let mut psbt = builder.finish().unwrap();

    // Clone input 0 as input 1 with a distinct OutPoint so both inputs share the
    // exact same P2MR leaf and ECC signing key.
    let mut txin1 = psbt.unsigned_tx.input[0].clone();
    txin1.previous_output.vout = txin1.previous_output.vout.wrapping_add(1);
    let psbt_in1 = psbt.inputs[0].clone();
    psbt.unsigned_tx.input.push(txin1);
    psbt.inputs.push(psbt_in1);

    psbt.inputs[0].sighash_type = sh0.map(Into::into);
    psbt.inputs[1].sighash_type = sh1.map(Into::into);
    psbt
}

#[test]
fn repro_p2mr_signed_omits_sighash_type() {
    let (mut wallet, ecc) = setup_wallet(1);

    // 1. Primary case: input 0 = SIGHASH_ALL (0x01), input 1 = SIGHASH_NONE (0x02).
    let mut psbt = build_two_input_ecc_psbt(
        &mut wallet,
        Some(TapSighashType::All),
        Some(TapSighashType::None),
    );
    let signed = p2mr::sign_ecc(&mut psbt, &ecc, &[7; 32]).unwrap();
    assert_eq!(signed.len(), 2);

    let mut s1_same_index = signed[1];
    s1_same_index.input_index = signed[0].input_index;
    let identical_apart_from_index = signed[0] == s1_same_index;

    let key0 = signed[0].key.psbt_sig_key(&signed[0].leaf_hash);
    let key1 = signed[1].key.psbt_sig_key(&signed[1].leaf_hash);
    let sig0 = psbt.inputs[0].proprietary.get(&key0).unwrap().clone();
    let sig1 = psbt.inputs[1].proprietary.get(&key1).unwrap().clone();

    println!(
        "ALL_vs_NONE: signed[0].size={} sig0_last=0x{:02x} | signed[1].size={} sig1_last=0x{:02x} | equal_apart_from_input_index={}",
        signed[0].size,
        sig0[sig0.len() - 1],
        signed[1].size,
        sig1[sig1.len() - 1],
        identical_apart_from_index
    );

    assert_eq!(signed[0].size, 65);
    assert_eq!(signed[1].size, 65);
    assert_eq!(sig0[64], TapSighashType::All as u8);
    assert_eq!(sig1[64], TapSighashType::None as u8);
    assert!(identical_apart_from_index);

    // 2. Post-signing PSBT mutation: overwrite input 1 sighash_type to ALL (0x01).
    psbt.inputs[1].sighash_type = Some(TapSighashType::All.into());
    let reread_sh1 = psbt.inputs[1].sighash_type;
    let sig1_after = psbt.inputs[1].proprietary.get(&key1).unwrap();
    println!(
        "POST_MUTATION: psbt.inputs[1].sighash_type={:?} | stored_sig1_last=0x{:02x}",
        reread_sh1,
        sig1_after[sig1_after.len() - 1]
    );
    assert_eq!(reread_sh1, Some(TapSighashType::All.into()));
    assert_eq!(sig1_after[64], TapSighashType::None as u8);

    // 3. Control pair: input 0 = SIGHASH_DEFAULT (None), input 1 = SIGHASH_ALL (0x01).
    let mut psbt_ctrl = build_two_input_ecc_psbt(&mut wallet, None, Some(TapSighashType::All));
    let signed_ctrl = p2mr::sign_ecc(&mut psbt_ctrl, &ecc, &[7; 32]).unwrap();
    assert_eq!(signed_ctrl.len(), 2);
    let mut ctrl1_same_index = signed_ctrl[1];
    ctrl1_same_index.input_index = signed_ctrl[0].input_index;
    let ctrl_equal = signed_ctrl[0] == ctrl1_same_index;
    println!(
        "CONTROL_DEFAULT_vs_ALL: signed[0].size={} | signed[1].size={} | equal_apart_from_input_index={}",
        signed_ctrl[0].size, signed_ctrl[1].size, ctrl_equal
    );
    assert_eq!(signed_ctrl[0].size, 64);
    assert_eq!(signed_ctrl[1].size, 65);
    assert!(!ctrl_equal);
}
