using QuantumOptics, CairoMakie, BenchmarkTools
b_spin = SpinBasis(1//2)
b_fock = FockBasis(5)
b = b_spin ⊗ b_fock
σ⁻ = sigmam(b_spin) ⊗ one(b_fock)  # qubit lowering
σ⁺ = sigmap(b_spin) ⊗ one(b_fock)  # qubit raising
a  = one(b_spin) ⊗ destroy(b_fock) # oscillator annihilation
g = 1.0                      # qubit–oscillator coupling
H = g * (σ⁺ * a + σ⁻ * a')         # resonant Jaynes–Cummings Hamiltonian
ψ₀ = spinup(b_spin) ⊗ fockstate(b_fock, 0)
Pe = σ⁺ * σ⁻
pop(ψ::Ket) = real(expect(Pe, ψ) / norm(ψ)^2)
pop_notnorm(ψ::Ket) = real(expect(Pe, ψ))
pop(ρ::Operator) = real(expect(Pe, ρ))
tspan = range(0, 10, length=201)
_, ψt = timeevolution.schroedinger(tspan, ψ₀, H)
pe_schroedinger = pop.(ψt)
κ = 0.5
J = [sqrt(κ) * a]                  # single collapse operator
@time _, ρt = timeevolution.master(tspan, ψ₀, H, J);
pe_master = pop.(ρt)
Hnh = H - 0.5im * sum(Jᵢ' * Jᵢ for Jᵢ in J)
@time _, ψt_nh = timeevolution.schroedinger(tspan, ψ₀, Hnh);
pe_nonhermitian = pop.(ψt_nh)
pe_nonhermitian_nn = pop_notnorm.(ψt_nh)
norm_nonhermitian = norm.(ψt_nh)
ntraj = 10
pe_traj = [timeevolution.mcwf(tspan, ψ₀, H, J; fout=(t, ψ) -> pop(ψ), seed=seed)[2]
           for seed in 1:ntraj]
pe_mcwf = sum(pe_traj) ./ ntraj
fig = Figure()
ax = Axis(fig[1, 1]; xlabel="time", ylabel="qubit excited population",
          title="Jaynes–Cummings: four simulation approaches")
#lines!(ax, tspan, pe_schroedinger; label="Schrödinger (no loss)")
#lines!(ax, tspan, pe_master; label="Lindblad master eq.", linewidth=3)
#lines!(ax, tspan, pe_nonhermitian; label="non-Hermitian (no-jump)", linestyle=:dash)
#lines!(ax, tspan, pe_nonhermitian_nn; label="non-Hermitian (no-jump, not normed)", linestyle=:dot, color=:black)
#lines!(ax, tspan, norm_nonhermitian; label="non-Hermitian norm", linestyle=:dot, color=:black)
#lines!(ax, tspan, pe_mcwf; label="MCWF (mean of $(ntraj))", linestyle=:dot, linewidth=3)
for (i, pe) in enumerate(pe_traj)  # individual trajectories, faint in the background
    lines!(ax, tspan, pe; color=(:gray, 0.45), label=(i == 1 ? "MCWF trajectories" : nothing))
end
axislegend(ax)
fig