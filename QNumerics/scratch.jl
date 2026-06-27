function foo(a, b)
    return a + b
end

function pig_latin(word)
    vowels = "aeiou"
    if word[1] in vowels
        return word * "yay"
    end
    first_letter = word[1]
    rest_of_word = word[2:end]
    return rest_of_word * first_letter * "ay"
end

#-----Introduction to Structs-----#
struct Point
    x::Float64
    y::Float64
end

mutable struct Counter
    n::Int
end

struct Pair2{T}
    x::T
    y::T
end

struct NumberPair{T <: Number}
    x::T
    y::T
end

struct Box{T}
    contents::T
end

#-----Introduction to Abstract Types-----#
abstract type Animal end
struct Dog <: Animal 
    name::String
end 
struct Cat <: Animal 
    name::String
end

speak(a::Dog) = "$(a.name) says woof"
speak(a::Animal) = "$(a.name) makes a sound"

abstract type Vehicle end
struct Car <: Vehicle
    wheels::Int
end
c = Car(4)

struct PosInt
    n::Int
    function PosInt(n::Int)
        if n <= 0
            return ArgumentError("expected positive")
        end 
        new(n)
        end
end

#-----Using Structs and Abstract Types to Model Rock-Paper-Scissors-----#
#-----Using the "play" function to simulate the game of Rock-Paper-Scissors-----#
abstract type Shape end

struct Rock <: Shape end
struct Paper <: Shape end
struct Scissors <: Shape end

play(::Type{Paper}, ::Type{Rock}) = "Paper wins"
play(::Type{Rock}, ::Type{Scissors}) = "Rock wins"
play(::Type{Scissors}, ::Type{Paper}) = "Scissors wins"
play(::Type{T}, ::Type{T}) where {T <: Shape} = "It's a tie"
play(a::Type{<:Shape}, b::Type{<:Shape}) = play(a, b)

struct Well <: Shape end
play(::Type{Well}, ::Type{Rock})     = "Well wins"
play(::Type{Well}, ::Type{Scissors}) = "Well wins"
play(::Type{Well}, ::Type{Paper})    = "Paper wins"
