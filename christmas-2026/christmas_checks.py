# SCRIPT: christmas_checks.py
# Jeromie Beasley, 2026. AI-assisted. Runs on plain Python 3, no packages.
# Each check compares two independent ways of getting the same number,
# so a wrong formula on either side makes it fail.
from fractions import Fraction as F
from math import cos, sin, pi, sqrt, log, tanh, isclose
import random

step = lambda n: F(2*n - 1, n*n + (n - 1)**2)
add = lambda a, b: (a + b) / (1 + a*b)

# 1. rows, fold, triangle, for every number of rows up to 300
total, fold = 1, F(0)
for n in range(2, 301):
    total += 2*n - 1
    fold = add(fold, step(n))
    assert total == n*n
    assert fold == F(n*n - 1, n*n + 1)
    assert (2*n)**2 + (n*n - 1)**2 == (n*n + 1)**2
    assert isclose(float(step(n)), tanh(log(n/(n - 1))), rel_tol=1e-12)
    if n == 12:
        print('12 rows:', total, 'lights, fold', fold, ', triangle', (24, 143, 145))
assert step(1) == 1 and all(add(F(1), step(n)) == 1 for n in range(2, 13))
print('star: step(1) = 1 and no later step moves it')

# 2. the lights are the same distance apart along every row
gaps = {round(2*pi*0.4*(n - 0.5)/(2*n - 1), 12) for n in range(2, 13)}
assert len(gaps) == 1
print('light spacing along every row:', gaps)

# 3. the ribbon curve used on the page is a figure-eight knot
def knot(u):
    t = 2*pi*u
    r, y = 2 + cos(2*t), 5.55 + 2.75*sin(4*t)
    q = 0.4*((11.2 - y)/0.8 + 0.5) + 0.06 + 0.26*(r - 1)
    return q*cos(3*t), y, q*sin(3*t)

def alexander_at(t, view=(0.31, 0.17), M=900):
    P = []
    for i in range(M):
        x, y, z = knot((i + 0.37)/M)
        a, b = view
        x, z = x*cos(a) - z*sin(a), x*sin(a) + z*cos(a)
        y, z = y*cos(b) - z*sin(b), y*sin(b) + z*cos(b)
        P.append((x, y, z))
    X = []
    for i in range(M):
        p, p2 = P[i], P[(i + 1) % M]
        for j in range(i + 2, M):
            if i == 0 and j == M - 1:
                continue
            q, q2 = P[j], P[(j + 1) % M]
            ax, ay = p2[0] - p[0], p2[1] - p[1]
            bx, by = q2[0] - q[0], q2[1] - q[1]
            D = ax*by - ay*bx
            if D == 0:
                continue
            s = ((q[0] - p[0])*by - (q[1] - p[1])*bx)/D
            w = ((q[0] - p[0])*ay - (q[1] - p[1])*ax)/D
            if 0 <= s < 1 and 0 <= w < 1:
                zi, zj = p[2] + s*(p2[2] - p[2]), q[2] + w*(q2[2] - q[2])
                over, under = (i + s, j + w) if zi > zj else (j + w, i + s)
                X.append((over, under, (D > 0) == (zi > zj)))
    cuts = sorted(u for _, u, _ in X)
    n = len(cuts)
    arc = lambda v: sum(c < v for c in cuts) % n
    A = [[F(0)]*n for _ in range(n)]
    for k, (o, u, positive) in enumerate(X):
        i = cuts.index(u)
        inn, out = i, (i + 1) % n
        A[k][arc(o)] += 1 - t
        A[k][inn] += t if positive else -1
        A[k][out] += -1 if positive else t
    B = [row[:-1] for row in A[:-1]]
    det = F(1)
    m = n - 1
    for c in range(m):
        pv = next((r for r in range(c, m) if B[r][c] != 0), None)
        if pv is None:
            return n, F(0)
        if pv != c:
            B[c], B[pv] = B[pv], B[c]
            det = -det
        det *= B[c][c]
        for r in range(c + 1, m):
            f = B[r][c]/B[c][c]
            for k in range(c, m):
                B[r][k] -= f*B[c][k]
    return n, abs(det)

def strip(v, p):                       # Alexander values are known up to powers of t
    while v and v.numerator % p == 0:
        v /= p
    while v and v.denominator % p == 0:
        v *= p
    return v

n, d = alexander_at(F(-1))
a2 = strip(alexander_at(F(2))[1], 2)
a3 = strip(alexander_at(F(3))[1], 3)
print('ribbon:', n, 'crossings in this view, Alexander at -1, 2, 3 =', d, a2, a3)
# figure-eight: -t^2 + 3t - 1 gives 5, 1, 1.  trefoil gives 3, 3, 7.  five-one gives 5, 11, 61.
assert (d, a2, a3) == (5, 1, 1)

# 4. candles and aurora
random.seed(24)
for _ in range(20000):
    x = random.uniform(-10, 10)
    assert isclose(4*(1 - cos(x)) + 4*(1 + cos(x)), 8, rel_tol=1e-12)
    a = [complex(random.gauss(0, 1), random.gauss(0, 1)) for _ in range(2)]
    b = [complex(random.gauss(0, 1), random.gauss(0, 1)) for _ in range(2)]
    q = sum(p.conjugate()*r for p, r in zip(a, b))
    g = sum(abs(p)**2 for p in a)*sum(abs(p)**2 for p in b) - q.real**2
    assert abs(2*q.imag) <= 2*sqrt(g) + 1e-9
print('candles always 8, aurora never crosses: 20000 random cases')
print('ALL CHECKS PASS')
