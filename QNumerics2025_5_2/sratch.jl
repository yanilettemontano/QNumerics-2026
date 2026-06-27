using QuantumSavory

Ψ = Z1
Φ = X2

X, Y, Z
CNOT
CPHASE

prod_state = Z1 ⊗ X1

bell_Φ = (Z1 ⊗ Z1 + Z2 ⊗Z2) / sqrt(2)

H*Z1
qsimplify(H * Z1)

projector_Ψ = SProjector(Ψ)
MixedState(bell_Φ)

depolarized_pair = 0.8 * SProjector(bell_Φ) + 0.2 * MixedState(bell_Φ)

commutator(X, Y)
dagger(H)
qsimplify(dagger(H))

##

#default state vector
express(Z1, CliffordRepr())


##

one_photon = FockState(1)

N * one_photon
qsimplify(N * one_photon)

express(one_photon)
express(one_photon, QuantumOpticsRepr(cutoff = 6))

express(N)


## Mini Assignment
#Build the state H|0>
state = H * Z1
stateSim = qsimplify(state)
#Simplify it symbolically
#Build a density matrix 75% that is pure state and 25% complete
express(stateSim, QuantumOpticsRepr(cutoff =6))

##
reg = Register(3)
typeof(reg[1])

reg[2:3]

reg = Register([Qubit(), Qumode(), Qubit()])

isassigned(reg[1])
initialize!(reg[1], Z1)

reg2 = Register([Qubit(), Qubit()])
initialize!(reg2[1:2], bell_Φ)

reg1 = Register(1)
reg2 = Register(2)

initialize!((reg1[1], reg2[1]), bell_Φ) # created a bell pair

reg1.staterefs[1].state[]



##
reg_clifford = Register(3, CliffordRepr())

##
gate_reg = Register(2)
initialize!(gate_reg[1:2], X₁ ⊗ X₁)

apply!(gate_reg[1:2], CNOT)

apply!(gate_reg[1], H)
apply!(gate_reg[1:2], CNOT)

observable((gate_reg[1], gate_reg[2]), X ⊗ X)

noisy_reg = Register(3, T1Decay(0.5)) #can represent different decay models 

##
mesReg = Register(2)
initialize!(mesReg[1:2], bell)

observable(mesReg[1:2], Z ⊗ Z)
observable(mesReg[1:2], X ⊗ X)

