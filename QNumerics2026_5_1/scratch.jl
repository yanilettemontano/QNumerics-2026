using ResumableFunctions, ConcurrentSim, Plots, Random, Distributions

#create a simulation environment
sim = Simulation() #time 0 - empty

idea = Event(sim) #calls si
state(idea)

ConcurrentSim.schedule(idea, 42.0) #schedule event at time 42.0

state(idea)

f1(evt) = println("The meaning of life is...")

f2(evt) = println("...$(now(environment(evt)))!")

@callback f1(idea)
@callback f2(idea)

run(sim)

##
#acts as a generation function
@resumable function philosopher(env::Environment)
    @yield timeout(env, 42) #callback calls the function philosopher again after 42 time (event)
    println("The meaning of life is...")
    println("...$(now(env))!")
end

sim = Simulation()
@process philosopher(sim)

run(sim)

@resumable function wait_For_multiple_events(env::Environment)
    event_1 = timeout(env, 10)
    event_2 = timeout(env, 20)
    @yield event_1 | event_2 #wait for either event to occur
    println("Time: $(now(env))")
    event_1 = timeout(env, 100)
    event_2 = timeout(env, 200)
    @yield event_1 & event_2 #wait for both events to occur
    println("Time: $(now(env))")
    event_1 = timeout(env, 1000)
    event_2 = timeout(env, 2000)
    event_3 = timeout(env, 3000)
    @yield AnyOf(event_1, event_2, event_3) #wait for all events to occur
    println("Time: $(now(env))")
    event_1 = timeout(env, 10000)
    event_2 = timeout(env, 20000)
    event_3 = timeout(env, 30000)
    @yield AllOf(event_1, event_2, event_3) #wait for all events to occur
    println("Time: $(now(env))")
end

sim = Simulation()
@process wait_For_multiple_events(sim)
run(sim)

##
@resumable function pingPongPlayer(env::Environment, favoriteWord, partner = nothing)
    while true
        accumulatedMessage = favoriteWord
        try
            @yield timeout(env, Inf) #wait for a message to arrive
        catch e 
          isnothing(partner) && (partner = e.by)
          isnothing(e.cause) || (accumulatedMessage = e.cause * favoriteWord)
        end
        println("$(now(env)): $accumulatedMessage")
        @yield timeout(env, 1) #wait for a second before sending the message
        @yield interupt(partner, accumulatedMessage) #send the message to the partner
    end 
end

@resumable function startSim(env::Environment, startPlayer::Process)
    @yield interupt(startPlayer) #send the message to the start player
end

sim = Simulation()
bob = @process pingPongPlayer(sim, "Pong!")
alice = @process pingPongPlayer(sim, "ping!", bob)
starter = @process startSim(sim, alice)
#run(sim, 100)
#nothing ran because we need something to start the process, so we can send a message to bob to start the game

##
mutable struct Beach
    env::Environment
    shovels::Resource
    amountShoveled::Float64
    function Beach(env::Environment, numShovels::Resource)
        new(env, shovels, 0)
    end
end

shovel(beach::Beach) = beach.shovels

@resumable function shoveler(env::Environment, beach::Beach, workTime, restTime)
    while true
        @yield get(shovels(beach), 1)
        @yield timeout(env, workTime)
        beach.amountShoveled += workTime
        @yield put!(shovels(beach), 1)
        @yield timeout(env, restTime)
    end
end