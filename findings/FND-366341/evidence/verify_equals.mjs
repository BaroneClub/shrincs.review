// Clean-room verification for FND-366341 (TASK-1006472 / ASK-040301)
// Exact JS port of bcgit/bc-java (commit bf18de6ecbe984779609e940abcda8617a58854f):
//  - ECPoint.equals(ECPoint) (ECPoint.java L376-429) & hashCode() (L443-459)
//  - ECPoint.getDetachedPoint() (L85-88), SecP521R1Point.detach() (L20-23), ECPoint.Fp.detach() (L666-669)
//  - ECCurve.importPoint() (ECCurve.java L262-276) & ECCurve.equals() (L603-609)
//  - SecP521R1FieldElement.equals() (SecP521R1FieldElement.java L170-182)
//  - ECFieldElement.Fp.equals() (ECFieldElement.java L479-492)

const Q = 0x01ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffn;
const A = Q - 3n;
const B = 0x0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00n;
const GX = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66n;
const GY = 0x011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650n;

class SecP521R1FieldElement {
  constructor(val) { this.val = val; }
  toBigInteger() { return this.val; }
  equals(other) {
    if (other === this) return true;
    if (!(other instanceof SecP521R1FieldElement)) return false; // SecP521R1FieldElement.java L176-179
    return this.val === other.val;
  }
}

class ECFieldElementFp {
  constructor(q, val) { this.q = q; this.val = val; }
  toBigInteger() { return this.val; }
  equals(other) {
    if (other === this) return true;
    if (!(other instanceof ECFieldElementFp)) return false; // ECFieldElement.java L485-488
    return this.q === other.q && this.val === other.val;
  }
}

class Curve {
  constructor(kind, q, a, b) { this.kind = kind; this.q = q; this.a = a; this.b = b; }
  fromBigInteger(x) {
    return this.kind === 'SecP521R1Curve' ? new SecP521R1FieldElement(x) : new ECFieldElementFp(this.q, x);
  }
  createPoint(x, y) {
    return new Point(this.kind === 'SecP521R1Curve' ? 'SecP521R1Point' : 'ECPoint.Fp', this, this.fromBigInteger(x), this.fromBigInteger(y));
  }
  equals(other) {
    return this === other || (other !== null && this.q === other.q && this.a === other.a && this.b === other.b); // ECCurve.java L603-609
  }
  importPoint(p) {
    if (this === p.curve) return p; // ECCurve.java L264-267
    return this.createPoint(p.x.toBigInteger(), p.y.toBigInteger()); // L275
  }
}

class Point {
  constructor(kind, curve, x, y) { this.kind = kind; this.curve = curve; this.x = x; this.y = y; }
  normalize() { return this; }
  getDetachedPoint() {
    // SecP521R1Point.java L22 / ECPoint.java L668
    return new Point(this.kind, null, this.x, this.y);
  }
  // Exact port of ECPoint.equals(ECPoint) (ECPoint.java L376-429)
  equals(other) {
    if (other === null) return false;
    const c1 = this.curve, c2 = other.curve;
    const n1 = c1 === null, n2 = c2 === null;
    let p1 = this, p2 = other;
    if (n1 && n2) {
      // L394-397: bypasses importPoint
    } else if (n1) {
      p2 = p2.normalize(); // L398-401: bypasses importPoint!
    } else if (n2) {
      p1 = p1.normalize(); // L402-405: bypasses importPoint!
    } else if (!c1.equals(c2)) {
      return false;
    } else {
      p2 = c1.importPoint(p2); // L419
    }
    return p1.x.equals(p2.x) && p1.y.equals(p2.y); // L428
  }
  // Fixed version: import into non-null curve, or compare canonical BigInteger + field size when both detached
  equalsFixed(other) {
    if (other === null) return false;
    const c1 = this.curve, c2 = other.curve;
    const n1 = c1 === null, n2 = c2 === null;
    let p1 = this, p2 = other;
    if (n1 && n2) {
      return p1.x.toBigInteger() === p2.x.toBigInteger() && p1.y.toBigInteger() === p2.y.toBigInteger();
    } else if (n1) {
      p1 = c2.importPoint(p1); p2 = p2.normalize();
    } else if (n2) {
      p2 = c1.importPoint(p2); p1 = p1.normalize();
    } else if (!c1.equals(c2)) {
      return false;
    } else {
      p2 = c1.importPoint(p2);
    }
    return p1.x.equals(p2.x) && p1.y.equals(p2.y);
  }
  hashCodeKey() {
    // ECPoint.java L443-459: curve hash (0 when null) + BigInteger values of x, y
    return `${this.curve ? 'P521' : 'NULL'}|${this.x.toBigInteger().toString(16)}|${this.y.toBigInteger().toString(16)}`;
  }
}

const c1 = new Curve('SecP521R1Curve', Q, A, B);
const c2 = new Curve('ECCurve.Fp', Q, A, B);
const P1 = c1.createPoint(GX, GY);
const P2 = c2.createPoint(GX, GY);
const D1 = P1.getDetachedPoint();
const D2 = P2.getDetachedPoint();

// Verify G is on P-521 curve
const onCurve = (GY * GY) % Q === ((GX * GX * GX + A * GX + B) % Q + Q) % Q;

console.log(JSON.stringify({
  onCurve,
  c1EqualsC2: c1.equals(c2),
  currentBehavior: {
    P1_eq_P2: P1.equals(P2),
    P2_eq_P1: P2.equals(P1),
    D1_eq_P1: D1.equals(P1),
    P1_eq_D1: P1.equals(D1),
    D2_eq_P2: D2.equals(P2),
    D1_eq_P2: D1.equals(P2),
    P2_eq_D1: P2.equals(D1),
    D1_eq_D2: D1.equals(D2),
    D2_eq_D1: D2.equals(D1),
    D2_eq_P1: D2.equals(P1),
    P1_eq_D2: P1.equals(D2),
    transitivityBroken_D1_P1_P2: D1.equals(P1) && P1.equals(P2) && !D1.equals(P2),
    detachedHashEqualButEqualsFalse: (D1.hashCodeKey() === D2.hashCodeKey()) && !D1.equals(D2)
  },
  fixedBehavior: {
    D1_eq_P2: D1.equalsFixed(P2),
    P2_eq_D1: P2.equalsFixed(D1),
    D1_eq_D2: D1.equalsFixed(D2),
    D2_eq_P1: D2.equalsFixed(P1),
    allSixEqual: [
      P1.equalsFixed(P2), D1.equalsFixed(P1), D1.equalsFixed(P2),
      P2.equalsFixed(D1), D1.equalsFixed(D2), D2.equalsFixed(P1)
    ].every(Boolean)
  }
}, null, 2));
