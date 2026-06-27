using QuantumOptics
using CairoMakie
# --- The SAT instance -------------------------------------------------------
# Variables x1, x2, x3.  A clause is an OR of literals; a literal is a variable
# (positive) or its negation (negative).  We write each clause as a list of
# (variable_index, is_positive) pairs.  This instance has the unique solution
# x1=1, x2=0, x3=1, i.e. the bit string 101.
clauses = [
    [(1, true),  (2, true)],    #  x1 ∨  x2
    [(1, true),  (3, false)],   #  x1 ∨ ¬x3
    [(2, false), (3, true)],    # ¬x2 ∨  x3
    [(2, true),  (3, true)],    #  x2 ∨  x3
    [(2, false), (3, false)],   # ¬x2 ∨ ¬x3
]
const N = 3
qb = SpinBasis(1//2)
B  = tensor(fill(qb, N)...)     # 3-qubit Hilbert space
# Convention: spin-up = bit 1 (true), spin-down = bit 0 (false).
up(i)   = embed(B, i, projector(spinup(qb)))    # projector onto qubit i = 1
down(i) = embed(B, i, projector(spindown(qb)))  # projector onto qubit i = 0
###
# A clause is violated only when *every* literal is false.  The penalty term is
# the projector onto that single violating assignment: it costs 1 unit of energy
# when the clause is unsatisfied and 0 otherwise.
penalty(clause) = prod((pos ? down(i) : up(i)) for (i, pos) in clause)
H_P = sum(penalty(c) for c in clauses)   # H_P counts violated clauses
# --- Brute-force check: the ground state is the SAT solution ----------------
# Enumerate all 2^N computational basis states and read off how many clauses
# each one violates (the eigenvalue of H_P).
bitket(bits) = tensor((b == 1 ? spinup(qb) : spindown(qb) for b in bits)...)
sol = bitket([1, 0, 1])    # the satisfying assignment |101⟩
println("assignment | violated clauses")
for n in 0:(2^N - 1)
    bits = digits(n; base=2, pad=N) |> reverse        # most-significant bit = x1
    v = round(Int, real(expect(H_P, bitket(bits))))
    println("   ", join(bits), "    |  ", v, v == 0 ? "   <-- solution" : "")
end
##
H_D = sum(embed(B, i, (identityoperator(qb) - sigmax(qb)) / 2) for i in 1:N)
Hf(s) = (1 - s) * H_D + s * H_P     # interpolating Hamiltonian, s ∈ [0,1]
ss = range(0, 1, length=101)
# Spectrum and instantaneous-ground-state overlap along the sweep.
spectrum = [eigenenergies(dense(Hf(s))) for s in ss]
overlap  = map(ss) do s
    gs = eigenstates(dense(Hf(s)))[2][1]            # lowest-energy eigenstate
    abs2(dagger(sol) * gs)                          # |⟨101|ground(s)⟩|²
end
##
ψ0 = tensor(fill(normalize(spinup(qb) + spindown(qb)), N)...)
# |+++⟩ = 000 + 001 + 010 + ... 111
Ts = [1.0, 5.0, 20.0, 100.0]
dynamics = map(Ts) do T
    tspan = range(0, T, length=200)
    f(t, ψ) = Hf(t / T)                              # time-dependent Hamiltonian
    _, ψt = timeevolution.schroedinger_dynamic(tspan, ψ0, f)
    tspan ./ T, [abs2(dagger(sol) * ψ) for ψ in ψt] # success prob. vs s = t/T
end
##
fig = Figure(size=(700, 850))
ax1 = Axis(fig[1, 1]; xlabel="interpolation s", ylabel="energy",
           title="Spectrum of H(s) = (1-s)·H_D + s·H_P")
for k in 1:length(spectrum[1])
    lines!(ax1, ss, [E[k] for E in spectrum];
           color=(k == 1 ? :red : :gray), linewidth=(k == 1 ? 3 : 1))
end
text!(ax1, 0.05, 0.1; text="ground state (red)", color=:red)
ax2 = Axis(fig[2, 1]; xlabel="interpolation s", ylabel="|⟨solution|ground(s)⟩|²",
           title="Instantaneous ground state vs. the SAT solution")
lines!(ax2, ss, overlap; color=:red, linewidth=3)
ax3 = Axis(fig[3, 1]; xlabel="interpolation s = t/T", ylabel="|⟨solution|ψ(t)⟩|²",
           title="Adiabatic sweep at different speeds")
for (T, (s, p)) in zip(Ts, dynamics)
    lines!(ax3, s, p; label="T = $(T)")
end
axislegend(ax3; position=:lt)
fig