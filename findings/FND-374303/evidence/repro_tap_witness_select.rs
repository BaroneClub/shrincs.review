use std::str::FromStr;

use bitcoin::consensus::Encodable;
use bitcoin::hashes::Hash;
use bitcoin::key::{Keypair, UntweakedPublicKey};
use bitcoin::psbt::Psbt;
use bitcoin::secp256k1::{Message, Secp256k1, SecretKey};
use bitcoin::sighash::{Prevouts, SighashCache, TapSighashType};
use bitcoin::taproot::{LeafVersion, Signature as TapSignature, TapLeafHash};
use bitcoin::{absolute, transaction, Amount, OutPoint, Sequence, Transaction, TxIn, TxOut, Witness, XOnlyPublicKey};
use miniscript::descriptor::Descriptor;
use miniscript::psbt::PsbtExt;

fn keypair_from_byte(secp: &Secp256k1<bitcoin::secp256k1::All>, b: u8) -> (Keypair, XOnlyPublicKey) {
    let mut bytes = [0u8; 32];
    bytes[31] = b;
    let sk = SecretKey::from_slice(&bytes).unwrap();
    let kp = Keypair::from_secret_key(secp, &sk);
    let (xpk, _) = kp.x_only_public_key();
    (kp, xpk)
}

fn varint_len(n: usize) -> usize {
    bitcoin::VarInt(n as u64).size()
}

fn util_witness_size_score(wit: &Witness) -> usize {
    let items: Vec<&[u8]> = wit.iter().collect();
    items.iter().map(|i| i.len()).sum::<usize>() + varint_len(items.len())
}

fn serialized_witness_len(wit: &Witness) -> usize {
    let mut buf = Vec::new();
    wit.consensus_encode(&mut buf).unwrap();
    buf.len()
}

fn run_case(label: &str, sign_l1: bool, sign_l2: bool) -> (Vec<usize>, usize, usize) {
    let secp = Secp256k1::new();
    let (_kp_i, i_pk) = keypair_from_byte(&secp, 1);
    let (kp1, k1) = keypair_from_byte(&secp, 2);
    let (kp2, k2) = keypair_from_byte(&secp, 3);
    let (kp3, k3) = keypair_from_byte(&secp, 4);
    let (_kp4, k4) = keypair_from_byte(&secp, 5);
    let (_kp5, k5) = keypair_from_byte(&secp, 6);
    let (_kp6, k6) = keypair_from_byte(&secp, 7);

    let desc_str = format!(
        "tr({},{{and_v(v:multi_a(2,{},{}),after(100000)),multi_a(1,{},{},{},{})}})",
        i_pk, k1, k2, k3, k4, k5, k6
    );
    let desc = Descriptor::<XOnlyPublicKey>::from_str(&desc_str).unwrap();
    let tr = match &desc {
        Descriptor::Tr(tr) => tr,
        _ => unreachable!(),
    };
    let spend_info = tr.spend_info();
    let spk = desc.script_pubkey();

    let prev_out = TxOut {
        value: Amount::from_sat(100_000),
        script_pubkey: spk.clone(),
    };
    let tx = Transaction {
        version: transaction::Version::TWO,
        lock_time: absolute::LockTime::from_height(100_000).unwrap(),
        input: vec![TxIn {
            previous_output: OutPoint::null(),
            script_sig: bitcoin::ScriptBuf::new(),
            sequence: Sequence::ENABLE_LOCKTIME_NO_RBF,
            witness: Witness::new(),
        }],
        output: vec![TxOut {
            value: Amount::from_sat(99_000),
            script_pubkey: spk,
        }],
    };
    let mut psbt = Psbt::from_unsigned_tx(tx.clone()).unwrap();
    psbt.inputs[0].witness_utxo = Some(prev_out.clone());
    psbt.inputs[0].tap_internal_key = Some(UntweakedPublicKey::from(i_pk));
    psbt.inputs[0].tap_merkle_root = spend_info.merkle_root();

    let mut leaf1_hash = None;
    let mut leaf2_hash = None;
    for (script, ver) in spend_info.script_map().keys() {
        let cb = spend_info.control_block(&(script.clone(), *ver)).unwrap();
        psbt.inputs[0].tap_scripts.insert(cb, (script.clone(), *ver));
        let lh = TapLeafHash::from_script(script, *ver);
        if script.len() < 100 {
            leaf1_hash = Some(lh);
        } else {
            leaf2_hash = Some(lh);
        }
    }
    let lh1 = leaf1_hash.unwrap();
    let lh2 = leaf2_hash.unwrap();

    let mut sighash_cache = SighashCache::new(&tx);
    let prevouts = Prevouts::All(&[prev_out]);

    let sign_leaf = |cache: &mut SighashCache<&Transaction>, kp: &Keypair, lh: TapLeafHash| -> TapSignature {
        let sh = cache
            .taproot_script_spend_signature_hash(0, &prevouts, lh, TapSighashType::Default)
            .unwrap();
        let msg = Message::from_digest_slice(sh.as_byte_array()).unwrap();
        let sig = secp.sign_schnorr_no_aux_rand(&msg, kp);
        TapSignature { signature: sig, sighash_type: TapSighashType::Default }
    };

    if sign_l1 {
        let s1 = sign_leaf(&mut sighash_cache, &kp1, lh1);
        let s2 = sign_leaf(&mut sighash_cache, &kp2, lh1);
        psbt.inputs[0].tap_script_sigs.insert((k1, lh1), s1);
        psbt.inputs[0].tap_script_sigs.insert((k2, lh1), s2);
    }
    if sign_l2 {
        let s3 = sign_leaf(&mut sighash_cache, &kp3, lh2);
        psbt.inputs[0].tap_script_sigs.insert((k3, lh2), s3);
    }

    psbt.finalize_mut(&secp).unwrap();
    let wit = psbt.inputs[0].final_script_witness.as_ref().unwrap();
    let item_lens: Vec<usize> = wit.iter().map(|x| x.len()).collect();
    let score = util_witness_size_score(wit);
    let ser_len = serialized_witness_len(wit);
    println!(
        "{label}: items={item_lens:?} (count={}) | util::witness_size={score} | BIP141_serialized={ser_len}",
        item_lens.len()
    );
    (item_lens, score, ser_len)
}

#[test]
fn repro_construct_tap_witness_picks_heavier_leaf() {
    let (l1_items, l1_score, l1_ser) = run_case("control_K1_K2_only (leaf 1)", true, false);
    let (l2_items, l2_score, l2_ser) = run_case("control_K3_only    (leaf 2)", false, true);
    let (both_items, both_score, both_ser) = run_case("both_K1_K2_K3      (picked)", true, true);

    assert!(l2_score < l1_score, "leaf 2 must score lower under buggy util::witness_size");
    assert!(l2_ser > l1_ser, "leaf 2 must be heavier in BIP 141 serialization");
    assert_eq!(both_items, l2_items, "finalize_mut picked heavier leaf 2");
    assert_eq!(both_score, l2_score);
    assert_eq!(both_ser, l2_ser);
}
