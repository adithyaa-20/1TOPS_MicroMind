class c_67_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_67_5;
    c_67_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zxx1zx0010zx1z101xxz1001zzx0zxxzxxxxxzzxzzzxxxxzzzzxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
