using QuantumSavory
using QuantumSavory: Tag

#can use a symbol in the tag field
Tag(:entangled_with, 7 , 1)


#can create a struct for the first entry in the tag field
struct EntangledWith 
    node::Int
    slot::Int
end 

Tag(EntangledWith, 7, 1)

reg = Register(2)
tag!(reg[2], Tag(:entangled_with, 7, 1))

# can use the message W or question mark emoji as placeholder in the function
query(reg, :entangled_with, 7, W)

#fixed fields and wild cards
query(reg, :entangled_with, 7, >(15))

#Predicate functions can match fields too
query(reg,:ready, >(15); assigned = true, locked = false) #assigned = true -- a quantum state is assigned

#Predicate functions can match fields too

query(reg,:ready, <(15))

#@yield querywait()

@yield onchange(messagebuffer(reg)) #waits until an incoming message arrives at the register

@yield lock(reg[1]) & lock(reg[2]) #this locks when both register locks