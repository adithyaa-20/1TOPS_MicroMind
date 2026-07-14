class c_13_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_13_5;
    c_13_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0x0x1zxxz0z1z1z101001010xxx110xzzxxxzzxxzzxxxzxzxzxzxzxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
